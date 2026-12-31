using FamilyTrade.Domain.Ledger;
using FamilyTrade.Infrastructure.Contracts;
using Microsoft.EntityFrameworkCore;

namespace FamilyTrade.Infrastructure.Services;

public sealed class WalletService(FamilyTradeDbContext db, HouseholdService households)
{
    private const int MaxLedgerEntries = 200;

    public async Task<WalletDto> GetWalletAsync(Guid userId)
    {
        var member = await households.RequireMembershipAsync(userId);
        return await Snapshots.BuildWalletAsync(db, userId, member.HouseholdId);
    }

    public async Task<LedgerResponse> GetLedgerAsync(Guid userId)
    {
        var member = await households.RequireMembershipAsync(userId);
        var account = await db.Accounts.AsNoTracking()
            .FirstOrDefaultAsync(a => a.HouseholdId == member.HouseholdId && a.Type == AccountType.User && a.OwnerUserId == userId)
            ?? throw new InvalidOperationException("成员账户不存在");

        var rows = await (
            from e in db.LedgerEntries.AsNoTracking()
            join t in db.LedgerTransactions.AsNoTracking() on e.TxnId equals t.Id
            where e.AccountId == account.Id
            orderby e.CreatedAt descending
            select new { Entry = e, Txn = t }).Take(MaxLedgerEntries).ToListAsync();

        var orderIds = rows.Where(r => r.Txn.RefType == "ORDER").Select(r => r.Txn.RefId).Distinct().ToList();
        var titles = orderIds.Count == 0
            ? []
            : await db.TaskOrders.AsNoTracking()
                .Where(o => orderIds.Contains(o.Id))
                .ToDictionaryAsync(o => o.Id, o => o.Title);
        var violationIds = rows.Where(r => r.Txn.RefType == "RULE_VIOLATION").Select(r => r.Txn.RefId).Distinct().ToList();
        var ruleTitles = violationIds.Count == 0
            ? []
            : await (
                from v in db.RuleViolations.AsNoTracking()
                join r in db.DislikeRules.AsNoTracking() on v.RuleId equals r.Id
                where violationIds.Contains(v.Id)
                select new { v.Id, r.Title }).ToDictionaryAsync(x => x.Id, x => x.Title);

        var items = rows.Select(r => new LedgerEntryDto(
            r.Entry.Id,
            r.Entry.TxnId,
            ApiJson.ToWire(r.Txn.Type),
            r.Entry.Amount,
            r.Entry.BalanceAfter,
            r.Txn.RefType,
            r.Txn.RefId,
            r.Txn.RefType == "ORDER"
                ? titles.GetValueOrDefault(r.Txn.RefId)
                : r.Txn.RefType == "RULE_VIOLATION"
                    ? ruleTitles.GetValueOrDefault(r.Txn.RefId)
                    : null,
            r.Entry.CreatedAt)).ToList();
        var wallet = await Snapshots.BuildWalletAsync(db, userId, member.HouseholdId);
        return new LedgerResponse(items, wallet);
    }
}