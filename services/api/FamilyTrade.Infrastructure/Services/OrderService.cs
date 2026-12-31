using FamilyTrade.Domain;
using FamilyTrade.Domain.Ledger;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyTrade.Infrastructure.Services;

/// <summary>
/// 订单与还价写模型：所有资金变动都通过双分录账本完成；
/// 并发控制先锁 task_orders 行再按账户 ID 升序锁 accounts 行，写操作携带 expectedVersion 做乐观校验。
/// </summary>
public sealed class OrderService(
    FamilyTradeDbContext db,
    HouseholdService households,
    PushDispatchQueue pushQueue,
    TimeProvider time)
{
    public async Task<OrderMutationResponse> CreateOrderAsync(Guid userId, CreateOrderRequest input, string idempotencyKey)
    {
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();

        if (input.Type is null || !Enum.IsDefined(input.Type.Value))
        {
            throw DomainException.Validation("订单类型不合法");
        }

        var type = input.Type.Value;
        if (input.Price is null or <= 0)
        {
            throw DomainException.Validation("币值必须为正整数");
        }

        var price = input.Price.Value;
        var title = (input.Title ?? string.Empty).Trim();
        var description = (input.Description ?? string.Empty).Trim();

        TaskTemplate? template = null;
        if (input.TemplateId is not null)
        {
            if (type == OrderType.Claim)
            {
                throw DomainException.Validation("主动讨要不能引用事务清单");
            }

            template = await db.TaskTemplates.FirstOrDefaultAsync(t => t.Id == input.TemplateId && t.HouseholdId == member.HouseholdId)
                ?? throw DomainException.NotFound("事务清单项不存在");
            if (!template.IsActive)
            {
                throw DomainException.InvalidState("事务清单项已停用");
            }

            var expectedCategory = type == OrderType.LikeBounty ? TemplateCategory.Like : TemplateCategory.Dislike;
            if (template.Category != expectedCategory)
            {
                throw DomainException.Validation("事务清单分类与订单类型不匹配");
            }

            if (title.Length == 0)
            {
                title = template.Title;
            }

            if (description.Length == 0)
            {
                description = template.Description;
            }
        }

        title = ValidateTitle(title);
        description = ValidateDescription(description);

        Guid? counterpartyId = null;
        if (type is OrderType.Invite or OrderType.Claim)
        {
            if (input.CounterpartyId is null)
            {
                throw DomainException.Validation("邀请与讨要必须指定对方成员");
            }

            if (input.CounterpartyId == userId)
            {
                throw DomainException.Validation("不能向自己发起该订单");
            }

            var isMember = await db.HouseholdMembers.AnyAsync(m => m.HouseholdId == member.HouseholdId && m.UserId == input.CounterpartyId);
            if (!isMember)
            {
                throw DomainException.Validation("对方成员不在当前家庭中");
            }

            counterpartyId = input.CounterpartyId;
        }
        else if (input.CounterpartyId is not null)
        {
            throw DomainException.Validation("悬赏不能指定对方成员");
        }

        var order = new TaskOrder
        {
            Id = Guid.NewGuid(),
            HouseholdId = member.HouseholdId,
            Type = type,
            Status = OrderStatus.Open,
            CreatorId = userId,
            CounterpartyId = counterpartyId,
            DoerId = type == OrderType.Invite ? counterpartyId : type == OrderType.Claim ? userId : null,
            TemplateId = template?.Id,
            Title = title,
            Description = description,
            CurrentPrice = price,
            AcceptedPrice = null,
            Version = 1,
            CreatedAt = now,
            UpdatedAt = now,
        };
        db.TaskOrders.Add(order);

        Account? escrow = null;
        if (OrderStateMachine.IsEscrowed(type))
        {
            escrow = new Account
            {
                Id = Guid.NewGuid(),
                HouseholdId = member.HouseholdId,
                Type = AccountType.Escrow,
                OrderId = order.Id,
                Balance = 0,
                Version = 0,
            };
            order.EscrowAccountId = escrow.Id;
            db.Accounts.Add(escrow);
        }

        if (escrow is not null)
        {
            var creatorAccount = await GetUserAccountAsync(member.HouseholdId, userId);
            var accounts = await LockAccountsAsync([creatorAccount.Id]);
            accounts[escrow.Id] = escrow;
            if (creatorAccount.Balance < price)
            {
                throw DomainException.InsufficientBalance(
                    "可用余额不足，无法发布该订单",
                    new { availableBalance = creatorAccount.Balance, requiredPrice = price });
            }

            ApplyLedger(
                member.HouseholdId,
                LedgerTransactionType.EscrowHold,
                order.Id,
                idempotencyKey,
                now,
                accounts,
                LedgerService.EscrowHold(price, creatorAccount.Id, escrow.Id));
        }

        AddEvent(order.Id, userId, OrderEventType.Created, new { price, counterpartyId, templateId = order.TemplateId }, now);
        switch (type)
        {
            case OrderType.DislikeBounty:
            case OrderType.LikeBounty:
                var otherMembers = await db.HouseholdMembers.AsNoTracking()
                    .Where(m => m.HouseholdId == member.HouseholdId && m.UserId != userId)
                    .Select(m => m.UserId)
                    .ToListAsync();
                foreach (var other in otherMembers)
                {
                    NotificationWriter.Add(db, pushQueue, now, other, NotificationType.OrderCreated, "有新悬赏", "家里发布了新的悬赏，点击查看", order.Id);
                }

                break;
            case OrderType.Invite:
                NotificationWriter.Add(db, pushQueue, now, counterpartyId!.Value, NotificationType.OrderCreated, "你收到一个邀请", "有新的邀请待你回应，点击查看", order.Id);
                break;
            case OrderType.Claim:
                NotificationWriter.Add(db, pushQueue, now, counterpartyId!.Value, NotificationType.OrderCreated, "有人向你发起讨要", "有一笔讨要待你处理，点击查看", order.Id);
                break;
        }

        await db.SaveChangesAsync();
        return await BuildResponseAsync(order, userId);
    }

    public async Task<OrderMutationResponse> ExecuteActionAsync(Guid userId, Guid orderId, string action, int? expectedVersion, string idempotencyKey)
    {
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var order = await LockOrderAsync(member.HouseholdId, orderId);
        EnsureVersionProvided(expectedVersion);
        var state = Snapshots.ToState(order);

        switch (action)
        {
            case AllowedAction.Accept:
                await AcceptAsync(order, state, member.HouseholdId, userId, expectedVersion, idempotencyKey, now);
                break;
            case AllowedAction.Complete:
                Complete(order, state, userId, expectedVersion, now);
                break;
            case AllowedAction.Confirm:
                await ConfirmAsync(order, state, member.HouseholdId, userId, expectedVersion, idempotencyKey, now);
                break;
            case AllowedAction.Cancel:
                await CancelAsync(order, state, member.HouseholdId, userId, expectedVersion, idempotencyKey, now);
                break;
            case AllowedAction.Reject:
                await RejectAsync(order, state, member.HouseholdId, userId, expectedVersion, idempotencyKey, now);
                break;
            default:
                throw DomainException.Validation("不支持的订单操作");
        }

        await db.SaveChangesAsync();
        return await BuildResponseAsync(order, userId);
    }

    public async Task<OrderMutationResponse> SubmitOfferAsync(Guid userId, Guid orderId, SubmitOfferRequest input, string idempotencyKey)
    {
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var order = await LockOrderAsync(member.HouseholdId, orderId);
        EnsureVersionProvided(input.ExpectedVersion);

        var amount = input.Amount ?? 0;
        var reason = (input.Reason ?? string.Empty).Trim();
        var hasPending = await db.PriceOffers.AnyAsync(o => o.OrderId == order.Id && o.Status == OfferStatus.Pending);
        PriceOfferService.EnsureCanSubmitOffer(Snapshots.ToState(order), userId, amount, reason, hasPending);
        EnsureVersion(order, input.ExpectedVersion);
        if (reason.Length > 500)
        {
            throw DomainException.Validation("还价理由不能超过 500 个字符");
        }

        if (order.Type == OrderType.Claim)
        {
            var payerAccount = await GetUserAccountAsync(member.HouseholdId, userId);
            if (amount > payerAccount.Balance)
            {
                throw DomainException.InsufficientBalance(
                    "还价金额不能超过当前可用余额",
                    new { availableBalance = payerAccount.Balance, requiredPrice = amount });
            }
        }

        var maxRound = await db.PriceOffers.Where(o => o.OrderId == order.Id).Select(o => (int?)o.RoundNo).MaxAsync() ?? 0;
        var offer = new PriceOffer
        {
            Id = Guid.NewGuid(),
            OrderId = order.Id,
            RoundNo = maxRound + 1,
            ProposerId = userId,
            Amount = amount,
            Reason = reason,
            Status = OfferStatus.Pending,
            CreatedAt = now,
        };
        db.PriceOffers.Add(offer);
        order.Version++;
        order.UpdatedAt = now;

        AddEvent(order.Id, userId, OrderEventType.OfferSubmitted, new { offerId = offer.Id, amount, reason }, now);
        NotificationWriter.Add(db, pushQueue, now, order.CreatorId, NotificationType.OrderOffered, "收到新的还价", "订单有新的还价待你处理，点击查看", order.Id);
        await db.SaveChangesAsync();
        return await BuildResponseAsync(order, userId);
    }

    public async Task<OrderMutationResponse> ResolveOfferAsync(Guid userId, Guid offerId, bool accept, int? expectedVersion, string idempotencyKey)
    {
        var member = await households.RequireMembershipAsync(userId);
        var now = time.GetUtcNow();
        var offerRef = await db.PriceOffers.AsNoTracking()
            .Where(o => o.Id == offerId)
            .Select(o => new { o.Id, o.OrderId })
            .FirstOrDefaultAsync()
            ?? throw DomainException.NotFound("还价不存在");
        var order = await LockOrderAsync(member.HouseholdId, offerRef.OrderId);
        EnsureVersionProvided(expectedVersion);
        var offer = await db.PriceOffers.FirstOrDefaultAsync(o => o.Id == offerId)
            ?? throw DomainException.NotFound("还价不存在");

        PriceOfferService.EnsureCanResolveOffer(Snapshots.ToState(order), userId, offer.Status);
        EnsureVersion(order, expectedVersion);

        if (!accept)
        {
            offer.Status = OfferStatus.Declined;
            offer.ResolvedAt = now;
            order.Version++;
            order.UpdatedAt = now;
            AddEvent(order.Id, userId, OrderEventType.OfferDeclined, new { offerId, amount = offer.Amount }, now);
            NotificationWriter.Add(db, pushQueue, now, offer.ProposerId, NotificationType.OrderOfferDeclined, "还价被拒绝", "你的还价未被接受，点击查看", order.Id);
            await db.SaveChangesAsync();
            return await BuildResponseAsync(order, userId);
        }

        var oldPrice = order.CurrentPrice;
        var newPrice = offer.Amount;

        if (OrderStateMachine.IsEscrowed(order.Type))
        {
            var escrowId = order.EscrowAccountId ?? throw new InvalidOperationException("托管订单缺少托管账户");
            var creator = await GetUserAccountAsync(member.HouseholdId, order.CreatorId);
            var accounts = await LockAccountsAsync([creator.Id, escrowId]);
            var escrow = accounts[escrowId];
            if (escrow.Balance != oldPrice)
            {
                throw new InvalidOperationException("托管账户余额与当前币价不一致");
            }

            var postings = LedgerService.EscrowAdjust(oldPrice, newPrice, creator.Id, escrowId);
            if (postings.Count > 0)
            {
                if (newPrice > oldPrice && creator.Balance < newPrice - oldPrice)
                {
                    throw DomainException.InsufficientBalance(
                        "可用余额不足，无法接受该还价",
                        new { availableBalance = creator.Balance, requiredPrice = newPrice - oldPrice, currentPrice = oldPrice, offeredPrice = newPrice });
                }

                ApplyLedger(member.HouseholdId, LedgerTransactionType.EscrowAdjust, order.Id, idempotencyKey, now, accounts, postings);
            }

            offer.Status = OfferStatus.Accepted;
            offer.ResolvedAt = now;
            order.CurrentPrice = newPrice;
            order.Version++;
            order.UpdatedAt = now;
            AddEvent(order.Id, userId, OrderEventType.OfferAccepted, new { offerId, oldPrice, newPrice }, now);
            NotificationWriter.Add(db, pushQueue, now, offer.ProposerId, NotificationType.OrderOfferAccepted, "还价已被接受", "对方接受了你的还价，点击查看", order.Id);
        }
        else if (order.Type == OrderType.DislikeBounty)
        {
            offer.Status = OfferStatus.Accepted;
            offer.ResolvedAt = now;
            order.CurrentPrice = newPrice;
            order.Version++;
            order.UpdatedAt = now;
            AddEvent(order.Id, userId, OrderEventType.OfferAccepted, new { offerId, oldPrice, newPrice }, now);
            NotificationWriter.Add(db, pushQueue, now, offer.ProposerId, NotificationType.OrderOfferAccepted, "还价已被接受", "对方接受了你的还价，点击查看", order.Id);
        }
        else if (order.Type == OrderType.Claim)
        {
            var payerAccount = await GetUserAccountAsync(member.HouseholdId, order.CounterpartyId ?? throw new InvalidOperationException("讨要订单缺少付款方"));
            var doerAccount = await GetUserAccountAsync(member.HouseholdId, order.CreatorId);
            var accounts = await LockAccountsAsync([payerAccount.Id, doerAccount.Id]);
            if (payerAccount.Balance < newPrice)
            {
                throw DomainException.InsufficientBalance(
                    "可用余额不足，无法接受该还价",
                    new { availableBalance = payerAccount.Balance, requiredPrice = newPrice, currentPrice = oldPrice, offeredPrice = newPrice });
            }

            ApplyLedger(member.HouseholdId, LedgerTransactionType.Transfer, order.Id, idempotencyKey, now, accounts, LedgerService.Transfer(newPrice, payerAccount.Id, doerAccount.Id));
            await CancelPendingOffersAsync(order.Id, now, keepOfferId: offer.Id);
            offer.Status = OfferStatus.Accepted;
            offer.ResolvedAt = now;
            order.CurrentPrice = newPrice;
            order.AcceptedPrice = newPrice;
            order.Status = OrderStatus.Settled;
            order.SettledAt = now;
            order.Version++;
            order.UpdatedAt = now;
            AddEvent(order.Id, userId, OrderEventType.OfferAccepted, new { offerId, oldPrice, newPrice, settled = true }, now);
            NotificationWriter.Add(db, pushQueue, now, offer.ProposerId, NotificationType.OrderOfferAccepted, "还价已被接受并结算", "对方接受了你的还价，家分已扣除，点击查看", order.Id);
        }
        else
        {
            throw new InvalidOperationException("未知订单类型");
        }

        await db.SaveChangesAsync();
        return await BuildResponseAsync(order, userId);
    }

    public async Task<OrderDto> GetDetailAsync(Guid userId, Guid orderId)
    {
        var member = await households.RequireMembershipAsync(userId);
        var order = await db.TaskOrders.AsNoTracking()
            .FirstOrDefaultAsync(o => o.Id == orderId && o.HouseholdId == member.HouseholdId)
            ?? throw DomainException.NotFound("订单不存在");
        return await Snapshots.BuildOrderDetailAsync(db, order, userId);
    }

    public async Task<OrderListResponse> ListAsync(Guid userId, OrderStatus? status, OrderType? type)
    {
        var member = await households.RequireMembershipAsync(userId);
        var query = db.TaskOrders.AsNoTracking().Where(o => o.HouseholdId == member.HouseholdId);
        if (status is not null)
        {
            query = query.Where(o => o.Status == status);
        }

        if (type is not null)
        {
            query = query.Where(o => o.Type == type);
        }

        var orders = await query.OrderByDescending(o => o.CreatedAt).ToListAsync();
        var orderIds = orders.Select(o => o.Id).ToList();
        var pendingIds = orderIds.Count == 0
            ? []
            : await db.PriceOffers.AsNoTracking()
                .Where(o => orderIds.Contains(o.OrderId) && o.Status == OfferStatus.Pending)
                .Select(o => o.OrderId)
                .Distinct()
                .ToListAsync();
        var pendingSet = pendingIds.ToHashSet();
        return new OrderListResponse(orders.Select(o => Snapshots.ToOrderSummary(o, userId, pendingSet.Contains(o.Id))).ToList());
    }

    private async Task AcceptAsync(TaskOrder order, OrderRuleState state, Guid householdId, Guid userId, int? expectedVersion, string idempotencyKey, DateTimeOffset now)
    {
        OrderStateMachine.EnsureCanAccept(state, userId);
        EnsureVersion(order, expectedVersion);
        if (order.Type == OrderType.Claim)
        {
            var payerAccount = await GetUserAccountAsync(householdId, order.CounterpartyId ?? throw new InvalidOperationException("讨要订单缺少付款方"));
            var doerAccount = await GetUserAccountAsync(householdId, order.CreatorId);
            var accounts = await LockAccountsAsync([payerAccount.Id, doerAccount.Id]);
            var price = order.CurrentPrice;
            if (payerAccount.Balance < price)
            {
                throw DomainException.InsufficientBalance(
                    "可用余额不足，无法同意讨要",
                    new { availableBalance = payerAccount.Balance, requiredPrice = price });
            }

            ApplyLedger(householdId, LedgerTransactionType.Transfer, order.Id, idempotencyKey, now, accounts, LedgerService.Transfer(price, payerAccount.Id, doerAccount.Id));
            await CancelPendingOffersAsync(order.Id, now, keepOfferId: null);
            order.AcceptedPrice = price;
            order.Status = OrderStatus.Settled;
            order.SettledAt = now;
            AddEvent(order.Id, userId, OrderEventType.Accepted, new { acceptedPrice = price, settled = true }, now);
            NotificationWriter.Add(db, pushQueue, now, order.CreatorId, NotificationType.OrderConfirmed, "讨要已被同意", "对方已同意你的讨要，家分已结算，点击查看", order.Id);
        }
        else
        {
            order.DoerId = userId;
            order.AcceptedPrice = order.CurrentPrice;
            order.Status = OrderStatus.Accepted;
            order.AcceptedAt = now;
            await CancelPendingOffersAsync(order.Id, now, keepOfferId: null);
            AddEvent(order.Id, userId, OrderEventType.Accepted, new { doerId = userId, acceptedPrice = order.CurrentPrice }, now);
            var title = order.Type == OrderType.Invite ? "邀请已被接受" : "悬赏已被接取";
            NotificationWriter.Add(db, pushQueue, now, order.CreatorId, NotificationType.OrderAccepted, title, "订单状态有更新，点击查看", order.Id);
        }

        order.Version++;
        order.UpdatedAt = now;
    }

    private void Complete(TaskOrder order, OrderRuleState state, Guid userId, int? expectedVersion, DateTimeOffset now)
    {
        OrderStateMachine.EnsureCanComplete(state, userId);
        EnsureVersion(order, expectedVersion);
        order.Status = OrderStatus.Completed;
        order.CompletedAt = now;
        order.Version++;
        order.UpdatedAt = now;
        AddEvent(order.Id, userId, OrderEventType.Completed, new { doerId = userId }, now);
        NotificationWriter.Add(db, pushQueue, now, order.CreatorId, NotificationType.OrderCompleted, "对方已完成", "对方标记了完成，请确认，点击查看", order.Id);
    }

    private async Task ConfirmAsync(TaskOrder order, OrderRuleState state, Guid householdId, Guid userId, int? expectedVersion, string idempotencyKey, DateTimeOffset now)
    {
        OrderStateMachine.EnsureCanConfirm(state, userId);
        EnsureVersion(order, expectedVersion);
        var price = order.AcceptedPrice ?? throw new InvalidOperationException("已接取订单缺少锁定币价");
        var doerId = order.DoerId ?? throw new InvalidOperationException("待确认订单缺少做事方");

        if (order.Type == OrderType.DislikeBounty)
        {
            var mint = await GetMintAccountAsync(householdId);
            var doer = await GetUserAccountAsync(householdId, doerId);
            var accounts = await LockAccountsAsync([mint.Id, doer.Id]);
            ApplyLedger(householdId, LedgerTransactionType.Mint, order.Id, idempotencyKey, now, accounts, LedgerService.Mint(price, mint.Id, doer.Id));
        }
        else if (OrderStateMachine.IsEscrowed(order.Type))
        {
            var escrowId = order.EscrowAccountId ?? throw new InvalidOperationException("托管订单缺少托管账户");
            var doer = await GetUserAccountAsync(householdId, doerId);
            var accounts = await LockAccountsAsync([escrowId, doer.Id]);
            if (accounts[escrowId].Balance != price)
            {
                throw new InvalidOperationException("托管账户余额与锁定币价不一致");
            }

            ApplyLedger(householdId, LedgerTransactionType.EscrowRelease, order.Id, idempotencyKey, now, accounts, LedgerService.EscrowRelease(price, escrowId, doer.Id));
        }
        else
        {
            throw new InvalidOperationException("讨要订单不会进入待确认状态");
        }

        order.Status = OrderStatus.Settled;
        order.SettledAt = now;
        order.Version++;
        order.UpdatedAt = now;
        AddEvent(order.Id, userId, OrderEventType.Confirmed, new { price }, now);
        NotificationWriter.Add(db, pushQueue, now, doerId, NotificationType.OrderConfirmed, "订单已确认结算", "家分已结算到账，点击查看", order.Id);
    }

    private async Task CancelAsync(TaskOrder order, OrderRuleState state, Guid householdId, Guid userId, int? expectedVersion, string idempotencyKey, DateTimeOffset now)
    {
        OrderStateMachine.EnsureCanCancel(state, userId);
        EnsureVersion(order, expectedVersion);
        if (OrderStateMachine.IsEscrowed(order.Type))
        {
            await RefundEscrowAsync(order, householdId, idempotencyKey, now);
        }

        await CancelPendingOffersAsync(order.Id, now, keepOfferId: null);
        order.Status = OrderStatus.Canceled;
        order.CanceledAt = now;
        order.Version++;
        order.UpdatedAt = now;
        AddEvent(order.Id, userId, OrderEventType.Canceled, new { }, now);
        if (order.Type == OrderType.Invite)
        {
            NotificationWriter.Add(db, pushQueue, now, order.CounterpartyId!.Value, NotificationType.OrderCanceled, "邀请已被撤回", "对方撤回了邀请，点击查看", order.Id);
        }
        else if (order.Type == OrderType.Claim)
        {
            NotificationWriter.Add(db, pushQueue, now, order.CounterpartyId!.Value, NotificationType.OrderCanceled, "讨要已被撤回", "对方撤回了讨要，点击查看", order.Id);
        }
    }

    private async Task RejectAsync(TaskOrder order, OrderRuleState state, Guid householdId, Guid userId, int? expectedVersion, string idempotencyKey, DateTimeOffset now)
    {
        OrderStateMachine.EnsureCanReject(state, userId);
        EnsureVersion(order, expectedVersion);
        if (order.Type == OrderType.Invite)
        {
            await RefundEscrowAsync(order, householdId, idempotencyKey, now);
        }

        await CancelPendingOffersAsync(order.Id, now, keepOfferId: null);
        order.Status = OrderStatus.Canceled;
        order.CanceledAt = now;
        order.Version++;
        order.UpdatedAt = now;
        AddEvent(order.Id, userId, OrderEventType.Rejected, new { }, now);
        var title = order.Type == OrderType.Invite ? "邀请已被拒绝" : "讨要已被拒绝";
        NotificationWriter.Add(db, pushQueue, now, order.CreatorId, NotificationType.OrderRejected, title, "对方已拒绝该订单，点击查看", order.Id);
    }

    private async Task RefundEscrowAsync(TaskOrder order, Guid householdId, string idempotencyKey, DateTimeOffset now)
    {
        var escrowId = order.EscrowAccountId ?? throw new InvalidOperationException("托管订单缺少托管账户");
        var creator = await GetUserAccountAsync(householdId, order.CreatorId);
        var accounts = await LockAccountsAsync([escrowId, creator.Id]);
        if (accounts[escrowId].Balance != order.CurrentPrice)
        {
            throw new InvalidOperationException("托管账户余额与当前币价不一致");
        }

        ApplyLedger(householdId, LedgerTransactionType.EscrowRefund, order.Id, idempotencyKey, now, accounts, LedgerService.EscrowRefund(order.CurrentPrice, escrowId, creator.Id));
    }

    private async Task CancelPendingOffersAsync(Guid orderId, DateTimeOffset now, Guid? keepOfferId)
    {
        var offers = await db.PriceOffers
            .Where(o => o.OrderId == orderId && o.Status == OfferStatus.Pending && (keepOfferId == null || o.Id != keepOfferId))
            .ToListAsync();
        foreach (var offer in offers)
        {
            offer.Status = OfferStatus.Canceled;
            offer.ResolvedAt = now;
        }
    }

    private async Task<TaskOrder> LockOrderAsync(Guid householdId, Guid orderId)
    {
        var rows = await db.TaskOrders
            .FromSqlInterpolated($"SELECT * FROM task_orders WHERE id = {orderId} AND household_id = {householdId} FOR UPDATE")
            .ToListAsync();
        return rows.SingleOrDefault() ?? throw DomainException.NotFound("订单不存在");
    }

    private static void EnsureVersionProvided(int? expectedVersion)
    {
        if (expectedVersion is null)
        {
            throw DomainException.Validation("缺少 expectedVersion");
        }
    }

    private static void EnsureVersion(TaskOrder order, int? expectedVersion)
    {
        EnsureVersionProvided(expectedVersion);
        if (order.Version != expectedVersion)
        {
            throw new DomainException(ErrorCodes.VersionConflict, "订单已被更新，请刷新后重试", new { currentVersion = order.Version });
        }
    }

    private async Task<Account> GetUserAccountAsync(Guid householdId, Guid userId) =>
        await db.Accounts.FirstOrDefaultAsync(a => a.HouseholdId == householdId && a.Type == AccountType.User && a.OwnerUserId == userId)
        ?? throw new InvalidOperationException("成员账户不存在");

    private async Task<Account> GetMintAccountAsync(Guid householdId) =>
        await db.Accounts.FirstOrDefaultAsync(a => a.HouseholdId == householdId && a.Type == AccountType.Mint)
        ?? throw new InvalidOperationException("家庭铸币账户不存在");

    /// <summary>按账户 ID 升序加行锁，保证并发记账时锁顺序一致、避免死锁。</summary>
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

    private void ApplyLedger(
        Guid householdId,
        LedgerTransactionType type,
        Guid orderId,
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
                throw DomainException.InsufficientBalance("可用余额不足", new { availableBalance = account.Balance, requiredAmount = -posting.Amount });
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
            Type = type,
            RefType = "ORDER",
            RefId = orderId,
            IdempotencyKey = idempotencyKey,
            CreatedAt = now,
        });
    }

    private void AddEvent(Guid orderId, Guid actorId, string eventType, object payload, DateTimeOffset now)
    {
        db.OrderEvents.Add(new OrderEvent
        {
            Id = Guid.NewGuid(),
            OrderId = orderId,
            ActorId = actorId,
            EventType = eventType,
            Payload = System.Text.Json.JsonSerializer.Serialize(payload, ApiJson.Options),
            CreatedAt = now,
        });
    }

    private async Task<OrderMutationResponse> BuildResponseAsync(TaskOrder order, Guid viewerId)
    {
        var wallet = await Snapshots.BuildWalletAsync(db, viewerId, order.HouseholdId);
        var household = await Snapshots.BuildHouseholdAsync(db, order.HouseholdId);
        var orderDto = await Snapshots.BuildOrderDetailAsync(db, order, viewerId);
        return new OrderMutationResponse(orderDto, wallet, household);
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
}