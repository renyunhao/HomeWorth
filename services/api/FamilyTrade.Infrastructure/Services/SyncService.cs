using FamilyTrade.Domain;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Infrastructure.Contracts;
using Microsoft.EntityFrameworkCore;

namespace FamilyTrade.Infrastructure.Services;

/// <summary>同步接口返回用户当前家庭相关的全量快照，客户端一次性覆盖本地缓存。</summary>
public sealed class SyncService(FamilyTradeDbContext db, TimeProvider time)
{
    public async Task<SyncResponse> SyncAsync(Guid userId)
    {
        var now = time.GetUtcNow();
        var user = await db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Id == userId)
            ?? throw new DomainException(ErrorCodes.Unauthorized, "用户不存在");
        var member = await db.HouseholdMembers.AsNoTracking().FirstOrDefaultAsync(m => m.UserId == userId);
        var notifications = await Snapshots.BuildNotificationListAsync(db, userId);
        if (member is null)
        {
            return new SyncResponse(now, DtoMapper.ToUserDto(user), null, null, [], [], [], notifications);
        }

        var household = await Snapshots.BuildHouseholdAsync(db, member.HouseholdId);
        var wallet = await Snapshots.BuildWalletAsync(db, userId, member.HouseholdId);
        var templates = await db.TaskTemplates.AsNoTracking()
            .Where(t => t.HouseholdId == member.HouseholdId && t.IsActive)
            .OrderBy(t => t.CreatedAt)
            .ToListAsync();
        var orders = await db.TaskOrders.AsNoTracking()
            .Where(o => o.HouseholdId == member.HouseholdId)
            .OrderByDescending(o => o.CreatedAt)
            .ToListAsync();
        var orderIds = orders.Select(o => o.Id).ToList();
        var pendingIds = orderIds.Count == 0
            ? []
            : await db.PriceOffers.AsNoTracking()
                .Where(o => orderIds.Contains(o.OrderId) && o.Status == OfferStatus.Pending)
                .Select(o => o.OrderId)
                .Distinct()
                .ToListAsync();
        var pendingSet = pendingIds.ToHashSet();
        var summaries = orders.Select(o => Snapshots.ToOrderSummary(o, userId, pendingSet.Contains(o.Id))).ToList();
        var rules = await Snapshots.BuildRuleSummariesAsync(db, member.HouseholdId, userId);

        return new SyncResponse(
            now,
            DtoMapper.ToUserDto(user),
            household,
            wallet,
            templates.Select(Snapshots.ToTemplateDto).ToList(),
            summaries,
            rules,
            notifications);
    }
}