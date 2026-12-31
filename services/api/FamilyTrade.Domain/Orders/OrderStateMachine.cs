namespace FamilyTrade.Domain.Orders;

/// <summary>
/// 四类订单（悬赏·不喜欢 / 悬赏·喜欢 / 邀请 / 主动讨要）的状态转移与角色权限规则。
/// 状态流转：悬赏与邀请为 OPEN → ACCEPTED → COMPLETED → SETTLED，或 OPEN → CANCELED；
/// 主动讨要为 OPEN → SETTLED（付款方同意或接受还价）或 OPEN → CANCELED（付款方拒绝、做事方撤回）。
/// </summary>
public static class OrderStateMachine
{
    /// <summary>发布时就要把币扣进托管账户的订单类型。</summary>
    public static bool IsEscrowed(OrderType type) => type is OrderType.LikeBounty or OrderType.Invite;

    public static bool IsBounty(OrderType type) => type is OrderType.DislikeBounty or OrderType.LikeBounty;

    public static OrderStatus StatusAfterAccept(OrderType type) =>
        type == OrderType.Claim ? OrderStatus.Settled : OrderStatus.Accepted;

    public static IReadOnlyList<string> GetAllowedActions(OrderRuleState order, Guid userId, bool hasPendingOffer)
    {
        var actions = new List<string>();
        switch (order.Status)
        {
            case OrderStatus.Open:
                if (userId == order.CreatorId)
                {
                    actions.Add(AllowedAction.Cancel);
                    if (hasPendingOffer)
                    {
                        actions.Add(AllowedAction.AcceptOffer);
                        actions.Add(AllowedAction.DeclineOffer);
                    }
                }
                else if (CanAcceptAsOtherParty(order, userId))
                {
                    actions.Add(AllowedAction.Accept);
                    if (CanRejectOrder(order.Type))
                    {
                        actions.Add(AllowedAction.Reject);
                    }

                    if (!hasPendingOffer && CanSubmitOffer(order, userId))
                    {
                        actions.Add(AllowedAction.CounterOffer);
                    }
                }

                break;
            case OrderStatus.Accepted:
                if (order.DoerId == userId)
                {
                    actions.Add(AllowedAction.Complete);
                }

                break;
            case OrderStatus.Completed:
                if (userId == order.CreatorId)
                {
                    actions.Add(AllowedAction.Confirm);
                }

                break;
        }

        return actions;
    }

    public static void EnsureCanAccept(OrderRuleState order, Guid userId)
    {
        if (order.Status != OrderStatus.Open)
        {
            throw DomainException.InvalidState("当前状态不允许接取或同意");
        }

        if (userId == order.CreatorId || !CanAcceptAsOtherParty(order, userId))
        {
            throw DomainException.ForbiddenActor("当前用户不能接取或同意该订单");
        }
    }

    public static void EnsureCanComplete(OrderRuleState order, Guid userId)
    {
        if (order.Status != OrderStatus.Accepted)
        {
            throw DomainException.InvalidState("当前状态不允许标记完成");
        }

        if (order.DoerId != userId)
        {
            throw DomainException.ForbiddenActor("只有做事方可以标记完成");
        }
    }

    public static void EnsureCanConfirm(OrderRuleState order, Guid userId)
    {
        if (order.Status != OrderStatus.Completed)
        {
            throw DomainException.InvalidState("当前状态不允许确认");
        }

        if (userId != order.CreatorId)
        {
            throw DomainException.ForbiddenActor("只有发布方或发起方可以确认");
        }
    }

    public static void EnsureCanCancel(OrderRuleState order, Guid userId)
    {
        if (order.Status != OrderStatus.Open)
        {
            throw DomainException.InvalidState("仅待处理状态可以撤单");
        }

        if (userId != order.CreatorId)
        {
            throw DomainException.ForbiddenActor("只有发布方或发起方可以撤单");
        }
    }

    public static void EnsureCanReject(OrderRuleState order, Guid userId)
    {
        if (!CanRejectOrder(order.Type))
        {
            throw DomainException.InvalidState("悬赏订单不支持拒绝");
        }

        if (order.Status != OrderStatus.Open)
        {
            throw DomainException.InvalidState("仅待处理状态可以拒绝");
        }

        if (userId != order.CounterpartyId)
        {
            throw DomainException.ForbiddenActor("只有被邀请人或付款方可以拒绝");
        }
    }

    private static bool CanRejectOrder(OrderType type) => type is OrderType.Invite or OrderType.Claim;

    private static bool CanAcceptAsOtherParty(OrderRuleState order, Guid userId)
    {
        if (userId == order.CreatorId)
        {
            return false;
        }

        return order.Type switch
        {
            OrderType.DislikeBounty or OrderType.LikeBounty => true,
            OrderType.Invite or OrderType.Claim => userId == order.CounterpartyId,
            _ => false,
        };
    }

    private static bool CanSubmitOffer(OrderRuleState order, Guid userId)
    {
        if (userId == order.CreatorId)
        {
            return false;
        }

        return order.Type switch
        {
            OrderType.DislikeBounty or OrderType.LikeBounty => true,
            OrderType.Invite or OrderType.Claim => userId == order.CounterpartyId,
            _ => false,
        };
    }
}