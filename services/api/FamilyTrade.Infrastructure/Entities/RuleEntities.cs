using FamilyTrade.Domain.Orders;
using FamilyTrade.Domain.Rules;

namespace FamilyTrade.Infrastructure.Entities;

public sealed class DislikeRule
{
    public Guid Id { get; set; }
    public Guid HouseholdId { get; set; }
    public Guid AuthorId { get; set; }
    public Guid TargetId { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public long PenaltyPrice { get; set; }
    public int ViolationCount { get; set; }
    public int Version { get; set; }
    public bool IsActive { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset UpdatedAt { get; set; }
}

public sealed class RuleOffer
{
    public Guid Id { get; set; }
    public Guid RuleId { get; set; }
    public int RoundNo { get; set; }
    public Guid ProposerId { get; set; }
    public long Amount { get; set; }
    public string Reason { get; set; } = string.Empty;
    public OfferStatus Status { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset? ResolvedAt { get; set; }
}

public sealed class RuleViolation
{
    public Guid Id { get; set; }
    public Guid HouseholdId { get; set; }
    public Guid RuleId { get; set; }
    public int SequenceNo { get; set; }
    public long PenaltyPrice { get; set; }
    public RuleViolationStatus Status { get; set; }
    public int Version { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset? ResolvedAt { get; set; }
}
