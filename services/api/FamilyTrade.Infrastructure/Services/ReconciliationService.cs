using FamilyTrade.Domain.Ledger;
using FamilyTrade.Domain.Orders;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace FamilyTrade.Infrastructure.Services;

public sealed record ReconciliationReport(
    IReadOnlyList<Guid> UnbalancedHouseholds,
    IReadOnlyList<Guid> UnbalancedTransactions,
    IReadOnlyList<Guid> NegativeAccounts,
    IReadOnlyList<Guid> EscrowPriceMismatchOrders)
{
    public bool IsHealthy => UnbalancedHouseholds.Count == 0
        && UnbalancedTransactions.Count == 0
        && NegativeAccounts.Count == 0
        && EscrowPriceMismatchOrders.Count == 0;
}

/// <summary>账本不变量对账：家庭余额合计为 0、每笔交易分录合计为 0、USER/ESCROW 不为负、托管余额等于当前币价。</summary>
public sealed class ReconciliationService(FamilyTradeDbContext db)
{
    public async Task<ReconciliationReport> CheckAsync(CancellationToken ct = default)
    {
        var unbalancedHouseholds = await db.Accounts.AsNoTracking()
            .GroupBy(a => a.HouseholdId)
            .Where(g => g.Sum(a => a.Balance) != 0)
            .Select(g => g.Key)
            .ToListAsync(ct);
        var unbalancedTxns = await db.LedgerEntries.AsNoTracking()
            .GroupBy(e => e.TxnId)
            .Where(g => g.Sum(e => e.Amount) != 0)
            .Select(g => g.Key)
            .ToListAsync(ct);
        var negativeAccounts = await db.Accounts.AsNoTracking()
            .Where(a => a.Type != AccountType.Mint && a.Balance < 0)
            .Select(a => a.Id)
            .ToListAsync(ct);
        var openStatuses = new[] { OrderStatus.Open, OrderStatus.Accepted, OrderStatus.Completed };
        var escrowMismatches = await (
            from o in db.TaskOrders.AsNoTracking()
            join a in db.Accounts.AsNoTracking() on o.EscrowAccountId equals a.Id
            where openStatuses.Contains(o.Status) && a.Balance != (o.AcceptedPrice ?? o.CurrentPrice)
            select o.Id).ToListAsync(ct);

        return new ReconciliationReport(unbalancedHouseholds, unbalancedTxns, negativeAccounts, escrowMismatches);
    }
}

/// <summary>每日后台维护：跑账本对账并清理长期未刷新的推送 token；发现不变量破坏只记录错误日志，不改动数据。</summary>
public sealed class DailyMaintenanceService(
    IServiceScopeFactory scopeFactory,
    IConfiguration configuration,
    TimeProvider time,
    ILogger<DailyMaintenanceService> logger) : BackgroundService
{
    private const int PushTokenStaleDays = 90;

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        if (!bool.TryParse(configuration["Maintenance:Enabled"] ?? "true", out var enabled) || !enabled)
        {
            return;
        }

        var interval = int.TryParse(configuration["Maintenance:IntervalSeconds"], out var intervalSeconds) && intervalSeconds > 0
            ? TimeSpan.FromSeconds(intervalSeconds)
            : TimeSpan.FromHours(24);

        try
        {
            await Task.Delay(TimeSpan.FromSeconds(30), stoppingToken);
            using var timer = new PeriodicTimer(interval);
            do
            {
                await RunOnceAsync(stoppingToken);
            }
            while (await timer.WaitForNextTickAsync(stoppingToken));
        }
        catch (OperationCanceledException)
        {
            // 应用停止时正常退出后台循环。
        }
    }

    public async Task RunOnceAsync(CancellationToken ct = default)
    {
        try
        {
            using var scope = scopeFactory.CreateScope();
            var db = scope.ServiceProvider.GetRequiredService<FamilyTradeDbContext>();
            var report = await scope.ServiceProvider.GetRequiredService<ReconciliationService>().CheckAsync(ct);
            if (!report.IsHealthy)
            {
                logger.LogError(
                    "账本对账发现异常：unbalancedHouseholds={Households} unbalancedTransactions={Txns} negativeAccounts={Accounts} escrowMismatchOrders={Orders}",
                    string.Join(',', report.UnbalancedHouseholds),
                    string.Join(',', report.UnbalancedTransactions),
                    string.Join(',', report.NegativeAccounts),
                    string.Join(',', report.EscrowPriceMismatchOrders));
            }

            var cutoff = time.GetUtcNow().AddDays(-PushTokenStaleDays);
            var removed = await db.PushTokens.Where(p => p.UpdatedAt < cutoff).ExecuteDeleteAsync(ct);
            if (removed > 0)
            {
                logger.LogInformation("已清理 {Count} 个超过 {Days} 天未刷新的推送 token", removed, PushTokenStaleDays);
            }
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger.LogError(ex, "每日维护任务执行失败");
        }
    }
}