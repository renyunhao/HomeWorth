using System.Text.Json;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Domain.Rules;

namespace FamilyTrade.Infrastructure.Contracts;

public sealed record SmsSendRequest(string? Phone);

public sealed record LoginRequest(string? Phone, string? Code);

public sealed record RefreshRequest(string? RefreshToken);

public sealed record LogoutRequest(string? RefreshToken);

public sealed record CreateHouseholdRequest(string? Name);

public sealed record JoinHouseholdRequest(string? InviteCode);

public sealed record CreateTemplateRequest(TemplateCategory? Category, string? Title, string? Description, long? DefaultPrice);

public sealed record UpdateTemplateRequest(string? Title, string? Description, long? DefaultPrice, TemplateCategory? Category);

public sealed record CreateOrderRequest(OrderType? Type, string? Title, string? Description, long? Price, Guid? TemplateId, Guid? CounterpartyId);

public sealed record ExpectedVersionRequest(int? ExpectedVersion);

public sealed record SubmitOfferRequest(long? Amount, string? Reason, int? ExpectedVersion);

public sealed record CreateRuleRequest(Guid? TargetId, string? Title, string? Description, long? PenaltyPrice);

public sealed record UpdateRuleRequest(string? Title, string? Description, long? PenaltyPrice, int? ExpectedVersion);

public sealed record CreatePatRequest(string? Name);

public sealed record PushTokenRequest(string? Platform, string? Token);

public sealed record OkResponse(bool Ok = true);

public sealed record SmsSendResponse(int ExpiresInSeconds, int ResendAfterSeconds);

public sealed record UserDto(Guid Id, string PhoneMasked, string Nickname, string? AvatarUrl, DateTimeOffset CreatedAt);

public sealed record AuthResponse(string AccessToken, string RefreshToken, int ExpiresInSeconds, UserDto User);

public sealed record MemberDto(Guid UserId, string Nickname, string Role, long Balance, DateTimeOffset JoinedAt);

public sealed record HouseholdDto(Guid Id, string Name, string InviteCode, DateTimeOffset CreatedAt, IReadOnlyList<MemberDto> Members);

public sealed record WalletDto(long AvailableBalance, long EscrowedAmount);

public sealed record HouseholdResponse(HouseholdDto Household, WalletDto Wallet);

public sealed record TemplateDto(
    Guid Id,
    Guid OwnerId,
    TemplateCategory Category,
    string Title,
    string Description,
    long DefaultPrice,
    bool IsActive,
    DateTimeOffset CreatedAt,
    DateTimeOffset UpdatedAt);

public sealed record TemplateResponse(TemplateDto Template);

public sealed record TemplateListResponse(IReadOnlyList<TemplateDto> Templates);

public sealed record OfferDto(
    Guid Id,
    Guid OrderId,
    int RoundNo,
    Guid ProposerId,
    long Amount,
    string Reason,
    OfferStatus Status,
    DateTimeOffset CreatedAt,
    DateTimeOffset? ResolvedAt);

public sealed record OrderEventDto(
    Guid Id,
    Guid OrderId,
    Guid ActorId,
    string EventType,
    JsonElement Payload,
    DateTimeOffset CreatedAt);

public sealed record OrderDto(
    Guid Id,
    Guid HouseholdId,
    OrderType Type,
    OrderStatus Status,
    Guid CreatorId,
    Guid? DoerId,
    Guid? CounterpartyId,
    Guid? TemplateId,
    string Title,
    string Description,
    long CurrentPrice,
    long? AcceptedPrice,
    int Version,
    IReadOnlyList<string> AllowedActions,
    IReadOnlyList<OfferDto> Offers,
    IReadOnlyList<OrderEventDto> Events,
    DateTimeOffset CreatedAt,
    DateTimeOffset UpdatedAt,
    DateTimeOffset? AcceptedAt,
    DateTimeOffset? CompletedAt,
    DateTimeOffset? SettledAt,
    DateTimeOffset? CanceledAt);

public sealed record OrderSummaryDto(
    Guid Id,
    Guid HouseholdId,
    OrderType Type,
    OrderStatus Status,
    Guid CreatorId,
    Guid? DoerId,
    Guid? CounterpartyId,
    Guid? TemplateId,
    string Title,
    string Description,
    long CurrentPrice,
    long? AcceptedPrice,
    int Version,
    IReadOnlyList<string> AllowedActions,
    DateTimeOffset CreatedAt,
    DateTimeOffset UpdatedAt,
    DateTimeOffset? AcceptedAt,
    DateTimeOffset? CompletedAt,
    DateTimeOffset? SettledAt,
    DateTimeOffset? CanceledAt);

public sealed record OrderListResponse(IReadOnlyList<OrderSummaryDto> Orders);

public sealed record OrderMutationResponse(OrderDto Order, WalletDto Wallet, HouseholdDto Household);

public sealed record RuleOfferDto(
    Guid Id,
    Guid RuleId,
    int RoundNo,
    Guid ProposerId,
    long Amount,
    string Reason,
    OfferStatus Status,
    DateTimeOffset CreatedAt,
    DateTimeOffset? ResolvedAt);

public sealed record RuleViolationDto(
    Guid Id,
    Guid RuleId,
    int SequenceNo,
    long PenaltyPrice,
    RuleViolationStatus Status,
    bool IsWaivable,
    int Version,
    IReadOnlyList<string> AllowedActions,
    DateTimeOffset CreatedAt,
    DateTimeOffset? ResolvedAt);

public sealed record RuleDto(
    Guid Id,
    Guid HouseholdId,
    Guid AuthorId,
    Guid TargetId,
    string Title,
    string Description,
    long PenaltyPrice,
    int ViolationCount,
    int WaivableRemaining,
    int WaivableLimit,
    int Version,
    bool IsActive,
    IReadOnlyList<string> AllowedActions,
    IReadOnlyList<RuleOfferDto> Offers,
    IReadOnlyList<RuleViolationDto> Violations,
    DateTimeOffset CreatedAt,
    DateTimeOffset UpdatedAt);

public sealed record RuleSummaryDto(
    Guid Id,
    Guid HouseholdId,
    Guid AuthorId,
    Guid TargetId,
    string Title,
    string Description,
    long PenaltyPrice,
    int ViolationCount,
    int WaivableRemaining,
    int WaivableLimit,
    int Version,
    bool IsActive,
    IReadOnlyList<string> AllowedActions,
    Guid? PendingOfferId,
    long? PendingOfferAmount,
    Guid? PendingViolationId,
    int? PendingViolationSequence,
    long? PendingViolationPrice,
    DateTimeOffset CreatedAt,
    DateTimeOffset UpdatedAt);

public sealed record RuleListResponse(IReadOnlyList<RuleSummaryDto> Rules);

public sealed record RuleMutationResponse(RuleDto Rule, WalletDto Wallet, HouseholdDto Household);

public sealed record NotificationDto(
    Guid Id,
    string Type,
    string Title,
    string Body,
    JsonElement Payload,
    DateTimeOffset? ReadAt,
    DateTimeOffset CreatedAt);

public sealed record NotificationListResponse(IReadOnlyList<NotificationDto> Items, int UnreadCount);

public sealed record NotificationReadResponse(NotificationDto Notification, int UnreadCount);

public sealed record LedgerEntryDto(
    Guid Id,
    Guid TxnId,
    string TransactionType,
    long Amount,
    long BalanceAfter,
    string RefType,
    Guid RefId,
    string? OrderTitle,
    DateTimeOffset CreatedAt);

public sealed record LedgerResponse(IReadOnlyList<LedgerEntryDto> Items, WalletDto Wallet);

public sealed record PatDto(
    Guid Id,
    string Name,
    string TokenPrefix,
    DateTimeOffset CreatedAt,
    DateTimeOffset? LastUsedAt,
    DateTimeOffset? RevokedAt,
    bool IsActive);

public sealed record PatCreateResponse(string Token, PatDto PersonalAccessToken);

public sealed record PatListResponse(IReadOnlyList<PatDto> Items);

public sealed record PushTokenResponse(Guid Id, string Platform, DateTimeOffset UpdatedAt);

public sealed record SyncResponse(
    DateTimeOffset ServerTimeUtc,
    UserDto User,
    HouseholdDto? Household,
    WalletDto? Wallet,
    IReadOnlyList<TemplateDto> Templates,
    IReadOnlyList<OrderSummaryDto> Orders,
    IReadOnlyList<RuleSummaryDto> Rules,
    NotificationListResponse Notifications);

public sealed record ErrorDetail(string Code, string Message, object? Details = null);

public sealed record ErrorResponse(ErrorDetail Error);