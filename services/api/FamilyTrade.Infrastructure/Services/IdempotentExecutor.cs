using System.Text.Json;
using FamilyTrade.Domain;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Npgsql;

namespace FamilyTrade.Infrastructure.Services;

public sealed record PushMessage(
    Guid UserId,
    string Type,
    Guid? OrderId,
    Guid NotificationId,
    Guid? RuleId = null,
    Guid? ViolationId = null);

public interface IPushSender
{
    Task SendAsync(PushMessage message, CancellationToken ct = default);
}

/// <summary>推送服务商尚未接入前的占位实现：只记录结构化日志，不对外发请求。</summary>
public sealed class LoggingPushSender(ILogger<LoggingPushSender> logger) : IPushSender
{
    public Task SendAsync(PushMessage message, CancellationToken ct = default)
    {
        logger.LogInformation(
            "推送占位发送：userId={UserId} type={Type} orderId={OrderId} ruleId={RuleId} violationId={ViolationId} notificationId={NotificationId}",
            message.UserId,
            message.Type,
            message.OrderId,
            message.RuleId,
            message.ViolationId,
            message.NotificationId);
        return Task.CompletedTask;
    }
}

/// <summary>事务提交后才真正发送的推送队列，避免通知在事务回滚后仍被发出。</summary>
public sealed class PushDispatchQueue
{
    private readonly List<PushMessage> _items = [];

    public void Enqueue(PushMessage message) => _items.Add(message);

    public void Clear() => _items.Clear();

    public IReadOnlyList<PushMessage> Drain()
    {
        var copy = _items.ToList();
        _items.Clear();
        return copy;
    }
}

/// <summary>站内通知写入：通知只携带类型与订单入口，不在正文里暴露金额等敏感内容。</summary>
public static class NotificationWriter
{
    public static void Add(
        FamilyTradeDbContext db,
        PushDispatchQueue pushQueue,
        DateTimeOffset now,
        Guid userId,
        string type,
        string title,
        string body,
        Guid orderId)
    {
        var notificationId = Guid.NewGuid();
        var payload = JsonSerializer.Serialize(new { type, orderId, notificationId }, ApiJson.Options);
        db.Notifications.Add(new Notification
        {
            Id = notificationId,
            UserId = userId,
            Type = type,
            Title = title,
            Body = body,
            Payload = payload,
            CreatedAt = now,
        });
        pushQueue.Enqueue(new PushMessage(userId, type, orderId, notificationId));
    }

    /// <summary>雷区通知只携带规则入口，不在推送里暴露惩罚值或触发次数。</summary>
    public static void AddRule(
        FamilyTradeDbContext db,
        PushDispatchQueue pushQueue,
        DateTimeOffset now,
        Guid userId,
        string type,
        string title,
        string body,
        Guid ruleId,
        Guid? violationId = null)
    {
        var notificationId = Guid.NewGuid();
        var payload = JsonSerializer.Serialize(new { type, ruleId, violationId, notificationId }, ApiJson.Options);
        db.Notifications.Add(new Notification
        {
            Id = notificationId,
            UserId = userId,
            Type = type,
            Title = title,
            Body = body,
            Payload = payload,
            CreatedAt = now,
        });
        pushQueue.Enqueue(new PushMessage(userId, type, null, notificationId, ruleId, violationId));
    }
}

/// <summary>
/// 写接口幂等执行器：只有成功响应才写入 idempotency_records；同一用户同一 Idempotency-Key 重放首次成功响应。
/// 业务失败会回滚整个事务且不占用该 key。
/// </summary>
public sealed class IdempotentExecutor(
    FamilyTradeDbContext db,
    TimeProvider time,
    PushDispatchQueue pushQueue,
    IPushSender pushSender,
    ILogger<IdempotentExecutor> logger)
{
    public async Task<(int StatusCode, string Json)> ExecuteAsync(
        Guid userId,
        string? rawKey,
        string endpoint,
        Func<Task<(int StatusCode, object Body)>> action)
    {
        var key = rawKey?.Trim();
        if (string.IsNullOrEmpty(key))
        {
            throw DomainException.Validation("缺少 Idempotency-Key 请求头");
        }

        if (key.Length > 200)
        {
            throw DomainException.Validation("Idempotency-Key 长度不能超过 200");
        }

        var existing = await db.IdempotencyRecords.AsNoTracking()
            .FirstOrDefaultAsync(r => r.UserId == userId && r.Key == key);
        if (existing is not null)
        {
            return (existing.StatusCode, existing.ResponseJson);
        }

        var record = new IdempotencyRecord
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            Key = key,
            Endpoint = endpoint,
            StatusCode = 0,
            ResponseJson = "{}",
            CreatedAt = time.GetUtcNow(),
        };

        await using var tx = await db.Database.BeginTransactionAsync();
        db.IdempotencyRecords.Add(record);
        try
        {
            await db.SaveChangesAsync();
        }
        catch (DbUpdateException ex) when (IsIdempotencyUniqueViolation(ex))
        {
            // 并发同 key 请求在唯一索引上冲突：回滚后重放先提交的那次成功响应。
            await tx.RollbackAsync();
            db.ChangeTracker.Clear();
            var replay = await db.IdempotencyRecords.AsNoTracking()
                .FirstOrDefaultAsync(r => r.UserId == userId && r.Key == key);
            if (replay is null)
            {
                throw;
            }

            return (replay.StatusCode, replay.ResponseJson);
        }

        try
        {
            var (status, body) = await action();
            var json = JsonSerializer.Serialize(body, ApiJson.Options);
            record.Endpoint = endpoint;
            record.StatusCode = status;
            record.ResponseJson = json;
            await db.SaveChangesAsync();
            await tx.CommitAsync();
        }
        catch
        {
            await tx.RollbackAsync();
            db.ChangeTracker.Clear();
            pushQueue.Clear();
            throw;
        }

        await FlushPushAsync();
        return (record.StatusCode, record.ResponseJson);
    }

    private async Task FlushPushAsync()
    {
        foreach (var message in pushQueue.Drain())
        {
            try
            {
                await pushSender.SendAsync(message);
            }
            catch (Exception ex)
            {
                logger.LogWarning(ex, "推送发送失败，不影响已提交的业务结果：notificationId={NotificationId}", message.NotificationId);
            }
        }
    }

    private static bool IsIdempotencyUniqueViolation(DbUpdateException ex) =>
        ex.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation } pg
        && pg.ConstraintName == "IX_idempotency_records_user_id_key";
}