namespace FamilyTrade.Domain.Orders;

public enum OrderType
{
    DislikeBounty,
    LikeBounty,
    Invite,
    Claim,
}

public enum OrderStatus
{
    Open,
    Accepted,
    Completed,
    Settled,
    Canceled,
}

public enum OfferStatus
{
    Pending,
    Accepted,
    Declined,
    Canceled,
}

public enum TemplateCategory
{
    Dislike,
    Like,
}

/// <summary>订单 DTO 中 allowedActions 的取值。</summary>
public static class AllowedAction
{
    public const string Accept = "accept";
    public const string Complete = "complete";
    public const string Confirm = "confirm";
    public const string Cancel = "cancel";
    public const string Reject = "reject";
    public const string CounterOffer = "counter_offer";
    public const string AcceptOffer = "accept_offer";
    public const string DeclineOffer = "decline_offer";
}

/// <summary>订单时间线的 eventType 取值。</summary>
public static class OrderEventType
{
    public const string Created = "CREATED";
    public const string Accepted = "ACCEPTED";
    public const string Completed = "COMPLETED";
    public const string Confirmed = "CONFIRMED";
    public const string Canceled = "CANCELED";
    public const string Rejected = "REJECTED";
    public const string OfferSubmitted = "OFFER_SUBMITTED";
    public const string OfferAccepted = "OFFER_ACCEPTED";
    public const string OfferDeclined = "OFFER_DECLINED";
}

/// <summary>站内通知 type 取值；推送 payload 只带 type、orderId、notificationId。</summary>
public static class NotificationType
{
    public const string OrderCreated = "ORDER_CREATED";
    public const string OrderOffered = "ORDER_OFFERED";
    public const string OrderOfferAccepted = "ORDER_OFFER_ACCEPTED";
    public const string OrderOfferDeclined = "ORDER_OFFER_DECLINED";
    public const string OrderAccepted = "ORDER_ACCEPTED";
    public const string OrderCompleted = "ORDER_COMPLETED";
    public const string OrderConfirmed = "ORDER_CONFIRMED";
    public const string OrderCanceled = "ORDER_CANCELED";
    public const string OrderRejected = "ORDER_REJECTED";
    public const string RuleCreated = "RULE_CREATED";
    public const string RuleUpdated = "RULE_UPDATED";
    public const string RuleOffered = "RULE_OFFERED";
    public const string RuleOfferAccepted = "RULE_OFFER_ACCEPTED";
    public const string RuleOfferDeclined = "RULE_OFFER_DECLINED";
    public const string RulePenaltyWarning = "RULE_PENALTY_WARNING";
    public const string RulePenaltyWaived = "RULE_PENALTY_WAIVED";
    public const string RulePenaltyDeducted = "RULE_PENALTY_DEDUCTED";
}