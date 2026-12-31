namespace FamilyTrade.Domain.Orders;

/// <summary>订单状态机需要的订单字段快照，不依赖持久化。</summary>
public sealed record OrderRuleState(
    Guid Id,
    OrderType Type,
    OrderStatus Status,
    long CurrentPrice,
    long? AcceptedPrice,
    Guid CreatorId,
    Guid? DoerId,
    Guid? CounterpartyId);
