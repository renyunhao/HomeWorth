using FamilyTrade.Domain.Ledger;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Domain.Rules;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyTrade.Infrastructure.Services;

public static class DtoMapper
{
    public static UserDto ToUserDto(User user) =>
        new(user.Id, MaskPhone(user.Phone), user.Nickname, user.AvatarUrl, user.CreatedAt);

    public static string MaskPhone(string phone) =>
        phone.Length == 11 ? $"{phone[..3]}****{phone[^4..]}" : "***";
}

/// <summary>把数据库实体组装成接口 DTO 快照的公共查询。</summary>
public static class Snapshots
{
    public static OrderRuleState ToState(TaskOrder order) => new(
        order.Id,
        order.Type,
        order.Status,
        order.CurrentPrice,
        order.AcceptedPrice,
        order.CreatorId,
        order.DoerId,
        order.CounterpartyId);

    public static async Task<WalletDto> BuildWalletAsync(FamilyTradeDbContext db, Guid userId, Guid householdId, CancellationToken ct = default)
    {
        var available = await db.Accounts.AsNoTracking()
            .Where(a => a.HouseholdId == householdId && a.Type == AccountType.User && a.OwnerUserId == userId)
            .Select(a => a.Balance)
            .FirstOrDefaultAsync(ct);

        var openStatuses = new[] { OrderStatus.Open, OrderStatus.Accepted, OrderStatus.Completed };
        var escrowed = await (
            from a in db.Accounts.AsNoTracking()
            join o in db.TaskOrders.AsNoTracking() on a.OrderId equals o.Id
            where a.HouseholdId == householdId && a.Type == AccountType.Escrow && o.CreatorId == userId && openStatuses.Contains(o.Status)
            select a.Balance).SumAsync(ct);

        return new WalletDto(available, escrowed);
    }

    public static async Task<HouseholdDto> BuildHouseholdAsync(FamilyTradeDbContext db, Guid householdId, CancellationToken ct = default)
    {
        var household = await db.Households.AsNoTracking().FirstOrDefaultAsync(h => h.Id == householdId, ct)
            ?? throw new InvalidOperationException("家庭不存在");
        var memberRows = await (
            from m in db.HouseholdMembers.AsNoTracking()
            join u in db.Users.AsNoTracking() on m.UserId equals u.Id
            where m.HouseholdId == householdId
            orderby m.JoinedAt
            select new { m.UserId, u.Nickname, m.Role, m.JoinedAt }).ToListAsync(ct);
        var balances = await db.Accounts.AsNoTracking()
            .Where(a => a.HouseholdId == householdId && a.Type == AccountType.User)
            .ToDictionaryAsync(a => a.OwnerUserId!.Value, a => a.Balance, ct);
        var members = memberRows
            .Select(r => new MemberDto(r.UserId, r.Nickname, r.Role, balances.GetValueOrDefault(r.UserId), r.JoinedAt))
            .ToList();
        return new HouseholdDto(household.Id, household.Name, household.InviteCode, household.CreatedAt, members);
    }

    public static TemplateDto ToTemplateDto(TaskTemplate template) => new(
        template.Id,
        template.OwnerId,
        template.Category,
        template.Title,
        template.Description,
        template.DefaultPrice,
        template.IsActive,
        template.CreatedAt,
        template.UpdatedAt);

    public static async Task<OrderDto> BuildOrderDetailAsync(FamilyTradeDbContext db, TaskOrder order, Guid viewerId, CancellationToken ct = default)
    {
        var offers = await db.PriceOffers.AsNoTracking()
            .Where(o => o.OrderId == order.Id)
            .OrderBy(o => o.RoundNo)
            .ToListAsync(ct);
        var events = await db.OrderEvents.AsNoTracking()
            .Where(e => e.OrderId == order.Id)
            .OrderBy(e => e.CreatedAt)
            .ToListAsync(ct);
        var hasPending = offers.Any(o => o.Status == OfferStatus.Pending);
        var actions = OrderStateMachine.GetAllowedActions(ToState(order), viewerId, hasPending);
        return new OrderDto(
            order.Id,
            order.HouseholdId,
            order.Type,
            order.Status,
            order.CreatorId,
            order.DoerId,
            order.CounterpartyId,
            order.TemplateId,
            order.Title,
            order.Description,
            order.CurrentPrice,
            order.AcceptedPrice,
            order.Version,
            actions,
            offers.Select(ToOfferDto).ToList(),
            events.Select(ToEventDto).ToList(),
            order.CreatedAt,
            order.UpdatedAt,
            order.AcceptedAt,
            order.CompletedAt,
            order.SettledAt,
            order.CanceledAt);
    }

    public static OrderSummaryDto ToOrderSummary(TaskOrder order, Guid viewerId, bool hasPendingOffer)
    {
        var actions = OrderStateMachine.GetAllowedActions(ToState(order), viewerId, hasPendingOffer);
        return new OrderSummaryDto(
            order.Id,
            order.HouseholdId,
            order.Type,
            order.Status,
            order.CreatorId,
            order.DoerId,
            order.CounterpartyId,
            order.TemplateId,
            order.Title,
            order.Description,
            order.CurrentPrice,
            order.AcceptedPrice,
            order.Version,
            actions,
            order.CreatedAt,
            order.UpdatedAt,
            order.AcceptedAt,
            order.CompletedAt,
            order.SettledAt,
            order.CanceledAt);
    }

    public static OfferDto ToOfferDto(PriceOffer offer) => new(
        offer.Id,
        offer.OrderId,
        offer.RoundNo,
        offer.ProposerId,
        offer.Amount,
        offer.Reason,
        offer.Status,
        offer.CreatedAt,
        offer.ResolvedAt);

    public static OrderEventDto ToEventDto(OrderEvent e) => new(
        e.Id,
        e.OrderId,
        e.ActorId,
        e.EventType,
        ApiJson.ParsePayload(e.Payload),
        e.CreatedAt);

    public static async Task<RuleDto> BuildRuleDetailAsync(
        FamilyTradeDbContext db,
        DislikeRule rule,
        Guid viewerId,
        CancellationToken ct = default)
    {
        var offers = await db.RuleOffers.AsNoTracking()
            .Where(o => o.RuleId == rule.Id)
            .OrderBy(o => o.RoundNo)
            .ToListAsync(ct);
        var violations = await db.RuleViolations.AsNoTracking()
            .Where(v => v.RuleId == rule.Id)
            .OrderByDescending(v => v.SequenceNo)
            .ToListAsync(ct);
        return ToRuleDto(rule, offers, violations, viewerId);
    }

    public static RuleDto ToRuleDto(
        DislikeRule rule,
        IReadOnlyList<RuleOffer> offers,
        IReadOnlyList<RuleViolation> violations,
        Guid viewerId)
    {
        var hasPendingOffer = offers.Any(o => o.Status == OfferStatus.Pending);
        var pendingViolation = violations.FirstOrDefault(v => v.Status == RuleViolationStatus.Pending);
        var actions = RulePolicy.GetAllowedActions(
            rule.AuthorId,
            rule.TargetId,
            rule.IsActive,
            viewerId,
            hasPendingOffer,
            pendingViolation is not null);
        return new RuleDto(
            rule.Id,
            rule.HouseholdId,
            rule.AuthorId,
            rule.TargetId,
            rule.Title,
            rule.Description,
            rule.PenaltyPrice,
            rule.ViolationCount,
            RulePolicy.WaivableRemaining(rule.ViolationCount),
            RulePolicy.WaivableLimit,
            rule.Version,
            rule.IsActive,
            actions,
            offers.Select(ToRuleOfferDto).ToList(),
            violations.Select(v => ToRuleViolationDto(v, viewerId, rule.TargetId)).ToList(),
            rule.CreatedAt,
            rule.UpdatedAt);
    }

    public static async Task<IReadOnlyList<RuleSummaryDto>> BuildRuleSummariesAsync(
        FamilyTradeDbContext db,
        Guid householdId,
        Guid viewerId,
        CancellationToken ct = default)
    {
        var rules = await db.DislikeRules.AsNoTracking()
            .Where(r => r.HouseholdId == householdId && r.IsActive)
            .OrderByDescending(r => r.CreatedAt)
            .ToListAsync(ct);
        if (rules.Count == 0)
        {
            return [];
        }

        var ruleIds = rules.Select(r => r.Id).ToList();
        var pendingOffers = await db.RuleOffers.AsNoTracking()
            .Where(o => ruleIds.Contains(o.RuleId) && o.Status == OfferStatus.Pending)
            .ToListAsync(ct);
        var pendingOfferByRule = pendingOffers
            .GroupBy(o => o.RuleId)
            .ToDictionary(g => g.Key, g => g.OrderByDescending(o => o.RoundNo).First());
        var pendingViolations = await db.RuleViolations.AsNoTracking()
            .Where(v => ruleIds.Contains(v.RuleId) && v.Status == RuleViolationStatus.Pending)
            .ToListAsync(ct);
        var pendingViolationByRule = pendingViolations.ToDictionary(v => v.RuleId);

        return rules.Select(rule =>
        {
            var offer = pendingOfferByRule.GetValueOrDefault(rule.Id);
            var violation = pendingViolationByRule.GetValueOrDefault(rule.Id);
            var actions = RulePolicy.GetAllowedActions(
                rule.AuthorId,
                rule.TargetId,
                rule.IsActive,
                viewerId,
                offer is not null,
                violation is not null);
            return new RuleSummaryDto(
                rule.Id,
                rule.HouseholdId,
                rule.AuthorId,
                rule.TargetId,
                rule.Title,
                rule.Description,
                rule.PenaltyPrice,
                rule.ViolationCount,
                RulePolicy.WaivableRemaining(rule.ViolationCount),
                RulePolicy.WaivableLimit,
                rule.Version,
                rule.IsActive,
                actions,
                offer?.Id,
                offer?.Amount,
                violation?.Id,
                violation?.SequenceNo,
                violation?.PenaltyPrice,
                rule.CreatedAt,
                rule.UpdatedAt);
        }).ToList();
    }

    public static RuleOfferDto ToRuleOfferDto(RuleOffer offer) => new(
        offer.Id,
        offer.RuleId,
        offer.RoundNo,
        offer.ProposerId,
        offer.Amount,
        offer.Reason,
        offer.Status,
        offer.CreatedAt,
        offer.ResolvedAt);

    public static RuleViolationDto ToRuleViolationDto(RuleViolation violation, Guid viewerId, Guid targetId)
    {
        IReadOnlyList<string> actions = violation.Status == RuleViolationStatus.Pending && viewerId == targetId
            ? [RuleAllowedAction.Learn, RuleAllowedAction.Pay]
            : [];
        return new RuleViolationDto(
            violation.Id,
            violation.RuleId,
            violation.SequenceNo,
            violation.PenaltyPrice,
            violation.Status,
            RulePolicy.IsWaivable(violation.SequenceNo),
            violation.Version,
            actions,
            violation.CreatedAt,
            violation.ResolvedAt);
    }

    public static NotificationDto ToNotificationDto(Notification n) => new(
        n.Id,
        n.Type,
        n.Title,
        n.Body,
        ApiJson.ParsePayload(n.Payload),
        n.ReadAt,
        n.CreatedAt);

    public static async Task<NotificationListResponse> BuildNotificationListAsync(FamilyTradeDbContext db, Guid userId, CancellationToken ct = default)
    {
        var items = await db.Notifications.AsNoTracking()
            .Where(n => n.UserId == userId)
            .OrderByDescending(n => n.CreatedAt)
            .Take(50)
            .ToListAsync(ct);
        var unread = await db.Notifications.AsNoTracking().CountAsync(n => n.UserId == userId && n.ReadAt == null, ct);
        return new NotificationListResponse(items.Select(ToNotificationDto).ToList(), unread);
    }
}