using FamilyTrade.Domain;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyTrade.Infrastructure.Services;

public sealed class NotificationService(FamilyTradeDbContext db, TimeProvider time)
{
    public async Task<NotificationListResponse> ListAsync(Guid userId) =>
        await Snapshots.BuildNotificationListAsync(db, userId);

    public async Task<NotificationReadResponse> MarkReadAsync(Guid userId, Guid notificationId)
    {
        var notification = await db.Notifications.FirstOrDefaultAsync(n => n.Id == notificationId && n.UserId == userId)
            ?? throw DomainException.NotFound("通知不存在");
        if (notification.ReadAt is null)
        {
            notification.ReadAt = time.GetUtcNow();
            await db.SaveChangesAsync();
        }

        var unread = await db.Notifications.AsNoTracking().CountAsync(n => n.UserId == userId && n.ReadAt == null);
        return new NotificationReadResponse(Snapshots.ToNotificationDto(notification), unread);
    }

    public async Task<PushTokenResponse> RegisterPushTokenAsync(Guid userId, PushTokenRequest input)
    {
        var platform = (input.Platform ?? string.Empty).Trim().ToLowerInvariant();
        if (platform is not ("android" or "ios"))
        {
            throw DomainException.Validation("推送平台仅支持 android 或 ios");
        }

        var token = (input.Token ?? string.Empty).Trim();
        if (token.Length is < 1 or > 500)
        {
            throw DomainException.Validation("推送 token 长度需为 1-500 个字符");
        }

        var now = time.GetUtcNow();
        var existing = await db.PushTokens.FirstOrDefaultAsync(p => p.UserId == userId && p.Platform == platform && p.Token == token);
        if (existing is null)
        {
            existing = new PushToken
            {
                Id = Guid.NewGuid(),
                UserId = userId,
                Platform = platform,
                Token = token,
                UpdatedAt = now,
            };
            db.PushTokens.Add(existing);
        }
        else
        {
            existing.UpdatedAt = now;
        }

        await db.SaveChangesAsync();
        return new PushTokenResponse(existing.Id, existing.Platform, existing.UpdatedAt);
    }
}