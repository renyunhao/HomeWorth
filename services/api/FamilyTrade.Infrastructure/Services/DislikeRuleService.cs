using FamilyTrade.Domain;
using FamilyTrade.Domain.Ledger;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Domain.Rules;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyTrade.Infrastructure.Services;

/// <summary>
/// 雷区规则与扣分：每条约定绑定一名当事人和一名对方；前三次触发先发提醒，对方可学习免除或接受扣分，
/// 第四次起在触发时直接通过双分录账本把惩罚值从对方转给当事人。并发控制先锁规则行，再按账户 ID 升序锁账户。
/// </summary>
public sealed class DislikeRuleService(
    FamilyTradeDbContext db,
    HouseholdService households,
    PushDispatchQueue pushQueue,
    TimeProvider time)
{
    public async Task<RuleListResponse> ListAsync(Guid userId)
    {
        var member = await households.RequireMembershipAsync(userId);
        var rules = await Snapshots.BuildRuleSummariesAsync(db, member.HouseholdId, userId);
        return new RuleListResponse(rules);
    }

    public async Task<RuleDto> GetAsync(Guid userId, Guid ruleId)
    {
        var member = await households.RequireMembershipAsync(userId);
        var rule = await db.DislikeRules.AsNoTracking()
            .FirstOrDefaultAsync(r => r.Id == ruleId && r.HouseholdId == member.HouseholdId)
            ?? throw DomainException.NotFound("雷区规则不存在");
        return await Snapshots.BuildRuleDetailAsync(db, rule, userId);
    }

    public async Task<RuleMutationResponse> CreateAsync(Guid userId, CreateRuleRequest input)
    {
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();

        if (input.TargetId is null)
        {
            throw DomainException.Validation("请选择对方成员");
        }

        if (input.TargetId == userId)
        {
            throw DomainException.Validation("不能针对自己创建雷区");
        }

        var targetId = input.TargetId.Value;
        var isMember = await db.HouseholdMembers.AnyAsync(m => m.HouseholdId == member.HouseholdId && m.UserId == targetId);
        if (!isMember)
        {
            throw DomainException.Validation("对方成员不在当前家庭中");
        }

        var title = ValidateTitle((input.Title ?? string.Empty).Trim());
        var description = ValidateDescription((input.Description ?? string.Empty).Trim());
        var price = ValidatePrice(input.PenaltyPrice);

        var rule = new DislikeRule
        {
            Id = Guid.NewGuid(),
            HouseholdId = member.HouseholdId,
            AuthorId = userId,
            TargetId = targetId,
            Title = title,
            Description = description,
            PenaltyPrice = price,
            ViolationCount = 0,
            Version = 1,
            IsActive = true,
            CreatedAt = now,
            UpdatedAt = now,
        };
        db.DislikeRules.Add(rule);
        NotificationWriter.AddRule(
            db,
            pushQueue,
            now,
            targetId,
            NotificationType.RuleCreated,
            "你有一条新的雷区约定",
            "对方写下了希望你避免做的事情，点击查看并可以议价",
            rule.Id);
        await db.SaveChangesAsync();
        return await BuildResponseAsync(rule, userId);
    }

    public async Task<RuleMutationResponse> UpdateAsync(
        Guid userId,
        Guid ruleId,
        UpdateRuleRequest input,
        string idempotencyKey)
    {
        _ = idempotencyKey;
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var rule = await LockRuleAsync(member.HouseholdId, ruleId);
        if (rule.AuthorId != userId)
        {
            throw DomainException.ForbiddenActor("只有当事人可以修改雷区规则");
        }

        EnsureVersion(rule, input.ExpectedVersion);
        if (!rule.IsActive)
        {
            throw DomainException.InvalidState("雷区规则已停用");
        }

        if (await db.RuleViolations.AnyAsync(v => v.RuleId == rule.Id && v.Status == RuleViolationStatus.Pending))
        {
            throw DomainException.InvalidState("有未处理的扣分提醒，暂时不能修改");
        }

        if (await db.RuleOffers.AnyAsync(o => o.RuleId == rule.Id && o.Status == OfferStatus.Pending))
        {
            throw DomainException.InvalidState("有议价待处理，暂时不能修改");
        }

        var title = input.Title is null ? rule.Title : ValidateTitle(input.Title.Trim());
        var description = input.Description is null ? rule.Description : ValidateDescription(input.Description.Trim());
        var price = input.PenaltyPrice is null ? rule.PenaltyPrice : ValidatePrice(input.PenaltyPrice);

        var changed = title != rule.Title || description != rule.Description || price != rule.PenaltyPrice;
        rule.Title = title;
        rule.Description = description;
        rule.PenaltyPrice = price;
        rule.Version++;
        rule.UpdatedAt = now;

        if (changed)
        {
            NotificationWriter.AddRule(
                db,
                pushQueue,
                now,
                rule.TargetId,
                NotificationType.RuleUpdated,
                "雷区约定已更新",
                "对方调整了雷区约定，点击查看",
                rule.Id);
        }

        await db.SaveChangesAsync();
        return await BuildResponseAsync(rule, userId);
    }

    public async Task<RuleMutationResponse> DeactivateAsync(Guid userId, Guid ruleId, string idempotencyKey)
    {
        _ = idempotencyKey;
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var rule = await LockRuleAsync(member.HouseholdId, ruleId);
        if (rule.AuthorId != userId)
        {
            throw DomainException.ForbiddenActor("只有当事人可以停用雷区规则");
        }

        if (!rule.IsActive)
        {
            throw DomainException.InvalidState("雷区规则已停用");
        }

        if (await db.RuleViolations.AnyAsync(v => v.RuleId == rule.Id && v.Status == RuleViolationStatus.Pending))
        {
            throw DomainException.InvalidState("有未处理的扣分提醒，暂时不能停用");
        }

        var pendingOffers = await db.RuleOffers
            .Where(o => o.RuleId == rule.Id && o.Status == OfferStatus.Pending)
            .ToListAsync();
        foreach (var offer in pendingOffers)
        {
            offer.Status = OfferStatus.Canceled;
            offer.ResolvedAt = now;
        }

        rule.IsActive = false;
        rule.Version++;
        rule.UpdatedAt = now;
        NotificationWriter.AddRule(
            db,
            pushQueue,
            now,
            rule.TargetId,
            NotificationType.RuleUpdated,
            "雷区约定已停用",
            "对方停用了这条雷区约定，点击查看",
            rule.Id);
        await db.SaveChangesAsync();
        return await BuildResponseAsync(rule, userId);
    }

    public async Task<RuleMutationResponse> SubmitOfferAsync(
        Guid userId,
        Guid ruleId,
        SubmitOfferRequest input,
        string idempotencyKey)
    {
        _ = idempotencyKey;
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var rule = await LockRuleAsync(member.HouseholdId, ruleId);

        if (!rule.IsActive)
        {
            throw DomainException.InvalidState("雷区规则已停用");
        }

        if (rule.TargetId != userId)
        {
            throw DomainException.ForbiddenActor("只有对方可以对该雷区议价");
        }

        EnsureVersionProvided(input.ExpectedVersion);
        var amount = input.Amount ?? 0;
        if (amount <= 0)
        {
            throw DomainException.Validation("议价金额必须为正整数");
        }

        var reason = (input.Reason ?? string.Empty).Trim();
        if (reason.Length == 0)
        {
            throw DomainException.Validation("请填写议价理由");
        }

        if (reason.Length > 500)
        {
            throw DomainException.Validation("议价理由不能超过 500 个字符");
        }

        EnsureVersion(rule, input.ExpectedVersion);
        if (await db.RuleOffers.AnyAsync(o => o.RuleId == rule.Id && o.Status == OfferStatus.Pending))
        {
            throw new DomainException(ErrorCodes.OfferPendingExists, "已有待处理的议价");
        }

        if (await db.RuleViolations.AnyAsync(v => v.RuleId == rule.Id && v.Status == RuleViolationStatus.Pending))
        {
            throw DomainException.InvalidState("有未处理的扣分提醒，暂时不能议价");
        }

        var maxRound = await db.RuleOffers
            .Where(o => o.RuleId == rule.Id)
            .Select(o => (int?)o.RoundNo)
            .MaxAsync() ?? 0;
        var offer = new RuleOffer
        {
            Id = Guid.NewGuid(),
            RuleId = rule.Id,
            RoundNo = maxRound + 1,
            ProposerId = userId,
            Amount = amount,
            Reason = reason,
            Status = OfferStatus.Pending,
            CreatedAt = now,
        };
        db.RuleOffers.Add(offer);
        rule.Version++;
        rule.UpdatedAt = now;
        NotificationWriter.AddRule(
            db,
            pushQueue,
            now,
            rule.AuthorId,
            NotificationType.RuleOffered,
            "收到新的雷区议价",
            "对方对雷区惩罚值提出了议价，点击查看处理",
            rule.Id);
        await db.SaveChangesAsync();
        return await BuildResponseAsync(rule, userId);
    }

    public async Task<RuleMutationResponse> ResolveOfferAsync(
        Guid userId,
        Guid offerId,
        bool accept,
        int? expectedVersion,
        string idempotencyKey)
    {
        _ = idempotencyKey;
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var offerRef = await db.RuleOffers.AsNoTracking()
            .Where(o => o.Id == offerId)
            .Select(o => new { o.Id, o.RuleId })
            .FirstOrDefaultAsync()
            ?? throw DomainException.NotFound("议价不存在");
        var rule = await LockRuleAsync(member.HouseholdId, offerRef.RuleId);
        if (rule.AuthorId != userId)
        {
            throw DomainException.ForbiddenActor("只有当事人可以处理雷区议价");
        }

        EnsureVersion(rule, expectedVersion);
        if (!rule.IsActive)
        {
            throw DomainException.InvalidState("雷区规则已停用");
        }

        var offer = await db.RuleOffers.FirstOrDefaultAsync(o => o.Id == offerId)
            ?? throw DomainException.NotFound("议价不存在");
        if (offer.Status != OfferStatus.Pending)
        {
            throw DomainException.InvalidState("议价已处理");
        }

        if (accept)
        {
            offer.Status = OfferStatus.Accepted;
            rule.PenaltyPrice = offer.Amount;
        }
        else
        {
            offer.Status = OfferStatus.Declined;
        }

        offer.ResolvedAt = now;
        rule.Version++;
        rule.UpdatedAt = now;
        NotificationWriter.AddRule(
            db,
            pushQueue,
            now,
            offer.ProposerId,
            accept ? NotificationType.RuleOfferAccepted : NotificationType.RuleOfferDeclined,
            accept ? "还价已被接受" : "还价被拒绝",
            accept ? "对方接受了你的雷区议价，点击查看" : "你的雷区议价未被接受，点击查看",
            rule.Id);
        await db.SaveChangesAsync();
        return await BuildResponseAsync(rule, userId);
    }

    public async Task<RuleMutationResponse> TriggerViolationAsync(
        Guid userId,
        Guid ruleId,
        int? expectedVersion,
        string idempotencyKey)
    {
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var rule = await LockRuleAsync(member.HouseholdId, ruleId);
        if (rule.AuthorId != userId)
        {
            throw DomainException.ForbiddenActor("只有当事人可以发起扣分");
        }

        EnsureVersion(rule, expectedVersion);
        if (!rule.IsActive)
        {
            throw DomainException.InvalidState("雷区规则已停用");
        }

        if (await db.RuleOffers.AnyAsync(o => o.RuleId == rule.Id && o.Status == OfferStatus.Pending))
        {
            throw DomainException.InvalidState("有议价待处理，暂时不能发起扣分");
        }

        if (await db.RuleViolations.AnyAsync(v => v.RuleId == rule.Id && v.Status == RuleViolationStatus.Pending))
        {
            throw DomainException.InvalidState("上一笔扣分提醒尚未处理");
        }

        var sequenceNo = rule.ViolationCount + 1;
        var violation = new RuleViolation
        {
            Id = Guid.NewGuid(),
            HouseholdId = rule.HouseholdId,
            RuleId = rule.Id,
            SequenceNo = sequenceNo,
            PenaltyPrice = rule.PenaltyPrice,
            Status = RuleViolationStatus.Pending,
            Version = 1,
            CreatedAt = now,
        };
        rule.ViolationCount = sequenceNo;
        rule.Version++;
        rule.UpdatedAt = now;
        db.RuleViolations.Add(violation);

        if (RulePolicy.IsWaivable(sequenceNo))
        {
            NotificationWriter.AddRule(
                db,
                pushQueue,
                now,
                rule.TargetId,
                NotificationType.RulePenaltyWarning,
                "你有一条扣分提醒",
                "有一项雷区被触发，前三次可学习免除，点击查看处理",
                rule.Id,
                violation.Id);
            await db.SaveChangesAsync();
            return await BuildResponseAsync(rule, userId);
        }

        // 第四次起不可学习免除，触发即扣分；余额不足时直接抛出并回滚，不留下待处理记录。
        violation.Status = RuleViolationStatus.Deducted;
        violation.ResolvedAt = now;
        var targetAccount = await GetUserAccountAsync(rule.HouseholdId, rule.TargetId);
        var authorAccount = await GetUserAccountAsync(rule.HouseholdId, rule.AuthorId);
        var accounts = await LockAccountsAsync([targetAccount.Id, authorAccount.Id]);
        ApplyPenaltyLedger(
            rule.HouseholdId,
            violation.Id,
            idempotencyKey,
            now,
            accounts,
            LedgerService.PenaltyTransfer(violation.PenaltyPrice, targetAccount.Id, authorAccount.Id));

        NotificationWriter.AddRule(
            db,
            pushQueue,
            now,
            rule.TargetId,
            NotificationType.RulePenaltyDeducted,
            "雷区扣分已执行",
            "本次雷区触发已达到必扣次数，家分已按约定扣除，点击查看",
            rule.Id,
            violation.Id);
        NotificationWriter.AddRule(
            db,
            pushQueue,
            now,
            rule.AuthorId,
            NotificationType.RulePenaltyDeducted,
            "雷区扣分已到账",
            "对方再次触发了雷区，家分已按约定扣除到账，点击查看",
            rule.Id,
            violation.Id);
        await db.SaveChangesAsync();
        return await BuildResponseAsync(rule, userId);
    }

    public async Task<RuleMutationResponse> WaiveViolationAsync(
        Guid userId,
        Guid violationId,
        int? expectedVersion,
        string idempotencyKey)
    {
        _ = idempotencyKey;
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var violationContext = await LoadViolationContextAsync(member.HouseholdId, violationId);
        var violation = await LockViolationAsync(violationId);

        if (violationContext.Rule.TargetId != userId)
        {
            throw DomainException.ForbiddenActor("只有对方可以处理这条扣分提醒");
        }

        EnsureViolationPending(violation, expectedVersion);
        violation.Status = RuleViolationStatus.Waived;
        violation.ResolvedAt = now;
        violation.Version++;
        NotificationWriter.AddRule(
            db,
            pushQueue,
            now,
            violationContext.Rule.AuthorId,
            NotificationType.RulePenaltyWaived,
            "对方已学习免除扣分",
            "对方完成了学习，本次雷区扣分已免除，点击查看",
            violationContext.Rule.Id,
            violation.Id);
        await db.SaveChangesAsync();
        return await BuildResponseAsync(violationContext.Rule, userId);
    }

    public async Task<RuleMutationResponse> PayViolationAsync(
        Guid userId,
        Guid violationId,
        int? expectedVersion,
        string idempotencyKey)
    {
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var violationContext = await LoadViolationContextAsync(member.HouseholdId, violationId);
        var violation = await LockViolationAsync(violationId);

        if (violationContext.Rule.TargetId != userId)
        {
            throw DomainException.ForbiddenActor("只有对方可以处理这条扣分提醒");
        }

        EnsureViolationPending(violation, expectedVersion);
        var targetAccount = await GetUserAccountAsync(violationContext.Rule.HouseholdId, violationContext.Rule.TargetId);
        var authorAccount = await GetUserAccountAsync(violationContext.Rule.HouseholdId, violationContext.Rule.AuthorId);
        var accounts = await LockAccountsAsync([targetAccount.Id, authorAccount.Id]);
        ApplyPenaltyLedger(
            violationContext.Rule.HouseholdId,
            violation.Id,
            idempotencyKey,
            now,
            accounts,
            LedgerService.PenaltyTransfer(violation.PenaltyPrice, targetAccount.Id, authorAccount.Id));

        violation.Status = RuleViolationStatus.Deducted;
        violation.ResolvedAt = now;
        violation.Version++;
        NotificationWriter.AddRule(
            db,
            pushQueue,
            now,
            violationContext.Rule.AuthorId,
            NotificationType.RulePenaltyDeducted,
            "对方已接受扣分",
            "对方接受了本次雷区扣分，家分已到账，点击查看",
            violationContext.Rule.Id,
            violation.Id);
        await db.SaveChangesAsync();
        return await BuildResponseAsync(violationContext.Rule, userId);
    }

    private async Task<(DislikeRule Rule, RuleViolation Violation)> LoadViolationContextAsync(Guid householdId, Guid violationId)
    {
        var context = await (
            from v in db.RuleViolations.AsNoTracking()
            join r in db.DislikeRules.AsNoTracking() on v.RuleId equals r.Id
            where v.Id == violationId && r.HouseholdId == householdId
            select new { Rule = r, Violation = v }).FirstOrDefaultAsync()
            ?? throw DomainException.NotFound("扣分提醒不存在");
        return (context.Rule, context.Violation);
    }

    private async Task<RuleViolation> LockViolationAsync(Guid violationId)
    {
        var rows = await db.RuleViolations
            .FromSqlInterpolated($"SELECT * FROM rule_violations WHERE id = {violationId} FOR UPDATE")
            .ToListAsync();
        return rows.SingleOrDefault() ?? throw DomainException.NotFound("扣分提醒不存在");
    }

    private static void EnsureViolationPending(RuleViolation violation, int? expectedVersion)
    {
        EnsureVersionProvided(expectedVersion);
        if (violation.Version != expectedVersion)
        {
            throw new DomainException(ErrorCodes.VersionConflict, "扣分提醒已被更新，请刷新后重试", new { currentVersion = violation.Version });
        }

        if (violation.Status != RuleViolationStatus.Pending)
        {
            throw DomainException.InvalidState("扣分提醒已处理");
        }
    }

    private async Task<DislikeRule> LockRuleAsync(Guid householdId, Guid ruleId)
    {
        var rows = await db.DislikeRules
            .FromSqlInterpolated($"SELECT * FROM dislike_rules WHERE id = {ruleId} AND household_id = {householdId} FOR UPDATE")
            .ToListAsync();
        return rows.SingleOrDefault() ?? throw DomainException.NotFound("雷区规则不存在");
    }

    private static void EnsureVersionProvided(int? expectedVersion)
    {
        if (expectedVersion is null)
        {
            throw DomainException.Validation("缺少 expectedVersion");
        }
    }

    private static void EnsureVersion(DislikeRule rule, int? expectedVersion)
    {
        EnsureVersionProvided(expectedVersion);
        if (rule.Version != expectedVersion)
        {
            throw new DomainException(ErrorCodes.VersionConflict, "雷区规则已被更新，请刷新后重试", new { currentVersion = rule.Version });
        }
    }

    private static string ValidateTitle(string title)
    {
        if (title.Length is < 1 or > 100)
        {
            throw DomainException.Validation("标题长度需为 1-100 个字符");
        }

        return title;
    }

    private static string ValidateDescription(string description)
    {
        if (description.Length > 1000)
        {
            throw DomainException.Validation("描述不能超过 1000 个字符");
        }

        return description;
    }

    private static long ValidatePrice(long? price)
    {
        if (price is null or <= 0)
        {
            throw DomainException.Validation("惩罚值必须为正整数");
        }

        return price.Value;
    }

    private async Task<Account> GetUserAccountAsync(Guid householdId, Guid userId) =>
        await db.Accounts.FirstOrDefaultAsync(a => a.HouseholdId == householdId && a.Type == AccountType.User && a.OwnerUserId == userId)
        ?? throw new InvalidOperationException("成员账户不存在");

    private async Task<Dictionary<Guid, Account>> LockAccountsAsync(IEnumerable<Guid> accountIds)
    {
        var ordered = accountIds.Distinct().OrderBy(id => id.ToString("D"), StringComparer.Ordinal).ToList();
        var map = new Dictionary<Guid, Account>();
        foreach (var id in ordered)
        {
            var rows = await db.Accounts
                .FromSqlInterpolated($"SELECT * FROM accounts WHERE id = {id} FOR UPDATE")
                .ToListAsync();
            map[id] = rows.SingleOrDefault() ?? throw new InvalidOperationException("账户不存在");
        }

        return map;
    }

    private void ApplyPenaltyLedger(
        Guid householdId,
        Guid violationId,
        string idempotencyKey,
        DateTimeOffset now,
        IReadOnlyDictionary<Guid, Account> accounts,
        IReadOnlyList<LedgerPosting> postings)
    {
        LedgerService.EnsureBalanced(postings);
        var txnId = Guid.NewGuid();
        foreach (var posting in postings)
        {
            if (!accounts.TryGetValue(posting.AccountId, out var account))
            {
                throw new InvalidOperationException("账本分录引用了未加锁的账户");
            }

            var newBalance = account.Balance + posting.Amount;
            if (account.Type != AccountType.Mint && newBalance < 0)
            {
                throw DomainException.InsufficientBalance("对方可用余额不足", new { availableBalance = account.Balance, requiredAmount = -posting.Amount });
            }

            account.Balance = newBalance;
            account.Version++;
            db.LedgerEntries.Add(new LedgerEntry
            {
                Id = Guid.NewGuid(),
                TxnId = txnId,
                AccountId = account.Id,
                Amount = posting.Amount,
                BalanceAfter = newBalance,
                CreatedAt = now,
            });
        }

        db.LedgerTransactions.Add(new LedgerTransaction
        {
            Id = txnId,
            HouseholdId = householdId,
            Type = LedgerTransactionType.PenaltyTransfer,
            RefType = "RULE_VIOLATION",
            RefId = violationId,
            IdempotencyKey = idempotencyKey,
            CreatedAt = now,
        });
    }

    private async Task<RuleMutationResponse> BuildResponseAsync(DislikeRule rule, Guid viewerId)
    {
        var detail = await Snapshots.BuildRuleDetailAsync(db, rule, viewerId);
        var wallet = await Snapshots.BuildWalletAsync(db, viewerId, rule.HouseholdId);
        var household = await Snapshots.BuildHouseholdAsync(db, rule.HouseholdId);
        return new RuleMutationResponse(detail, wallet, household);
    }
}
