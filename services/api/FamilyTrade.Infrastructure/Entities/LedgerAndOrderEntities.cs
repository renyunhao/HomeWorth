using FamilyTrade.Domain.Ledger;
using FamilyTrade.Domain.Orders;

namespace FamilyTrade.Infrastructure.Entities;

public sealed class Account
{
    public Guid Id { get; set; }
    public Guid HouseholdId { get; set; }
    public AccountType Type { get; set; }
    public Guid? OwnerUserId { get; set; }
    public Guid? OrderId { get; set; }
    public long Balance { get; set; }
    public int Version { get; set; }
}

public sealed class LedgerTransaction
{
    public Guid Id { get; set; }
    public Guid HouseholdId { get; set; }
    public LedgerTransactionType Type { get; set; }
    public string RefType { get; set; } = string.Empty;
    public Guid RefId { get; set; }
    public string IdempotencyKey { get; set; } = string.Empty;
    public DateTimeOffset CreatedAt { get; set; }
}

public sealed class LedgerEntry
{
    public Guid Id { get; set; }
    public Guid TxnId { get; set; }
    public Guid AccountId { get; set; }
    public long Amount { get; set; }
    public long BalanceAfter { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
}

public sealed class TaskOrder
{
    public Guid Id { get; set; }
    public Guid HouseholdId { get; set; }
    public OrderType Type { get; set; }
    public OrderStatus Status { get; set; }
    public Guid CreatorId { get; set; }
    public Guid? DoerId { get; set; }

    /// <summary>邀请单为被邀请人，讨要单为付款方；悬赏为空。</summary>
    public Guid? CounterpartyId { get; set; }

    public Guid? TemplateId { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public long CurrentPrice { get; set; }
    public long? AcceptedPrice { get; set; }
    public int Version { get; set; }
    public Guid? EscrowAccountId { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset UpdatedAt { get; set; }
    public DateTimeOffset? AcceptedAt { get; set; }
    public DateTimeOffset? CompletedAt { get; set; }
    public DateTimeOffset? SettledAt { get; set; }
    public DateTimeOffset? CanceledAt { get; set; }
}

public sealed class PriceOffer
{
    public Guid Id { get; set; }
    public Guid OrderId { get; set; }
    public int RoundNo { get; set; }
    public Guid ProposerId { get; set; }
    public long Amount { get; set; }
    public string Reason { get; set; } = string.Empty;
    public OfferStatus Status { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset? ResolvedAt { get; set; }
}

public sealed class OrderEvent
{
    public Guid Id { get; set; }
    public Guid OrderId { get; set; }
    public Guid ActorId { get; set; }
    public string EventType { get; set; } = string.Empty;
    public string Payload { get; set; } = "{}";
    public DateTimeOffset CreatedAt { get; set; }
}

public sealed class Notification
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string Type { get; set; } = string.Empty;
    public string Title { get; set; } = string.Empty;
    public string Body { get; set; } = string.Empty;
    public string Payload { get; set; } = "{}";
    public DateTimeOffset? ReadAt { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
}

public sealed class IdempotencyRecord
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string Key { get; set; } = string.Empty;
    public string Endpoint { get; set; } = string.Empty;
    public int StatusCode { get; set; }
    public string ResponseJson { get; set; } = string.Empty;
    public DateTimeOffset CreatedAt { get; set; }
}