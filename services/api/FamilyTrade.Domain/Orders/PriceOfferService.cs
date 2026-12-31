namespace FamilyTrade.Domain.Orders;

/// <summary>还价规则：OPEN 状态可还价，同一订单同一时间只允许一条 PENDING 还价，由发布方或发起方接受/拒绝。</summary>
public static class PriceOfferService
{
    public static void EnsureCanSubmitOffer(OrderRuleState order, Guid userId, long amount, string? reason, bool hasPendingOffer)
    {
        if (amount <= 0)
        {
            throw DomainException.Validation("还价金额必须为正整数");
        }

        if (string.IsNullOrWhiteSpace(reason))
        {
            throw DomainException.Validation("还价理由不能为空");
        }

        if (order.Status != OrderStatus.Open)
        {
            throw DomainException.InvalidState("仅待处理状态下可以还价");
        }

        var eligible = order.Type switch
        {
            OrderType.DislikeBounty or OrderType.LikeBounty => userId != order.CreatorId,
            OrderType.Invite or OrderType.Claim => userId == order.CounterpartyId,
            _ => false,
        };
        if (!eligible)
        {
            throw DomainException.ForbiddenActor("当前用户不能对该订单还价");
        }

        if (hasPendingOffer)
        {
            throw new DomainException(ErrorCodes.OfferPendingExists, "订单已有待处理还价，请等待对方回应");
        }
    }

    public static void EnsureCanResolveOffer(OrderRuleState order, Guid userId, OfferStatus offerStatus)
    {
        if (order.Status != OrderStatus.Open)
        {
            throw DomainException.InvalidState("仅待处理状态下可以处理还价");
        }

        if (userId != order.CreatorId)
        {
            throw DomainException.ForbiddenActor("只有发布方或发起方可以处理还价");
        }

        if (offerStatus != OfferStatus.Pending)
        {
            throw DomainException.InvalidState("该还价已处理");
        }
    }
}