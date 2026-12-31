namespace FamilyTrade.Domain;

/// <summary>统一错误码，与 API 响应的 error.code 一致。</summary>
public static class ErrorCodes
{
    public const string ValidationError = "VALIDATION_ERROR";
    public const string Unauthorized = "UNAUTHORIZED";
    public const string ForbiddenActor = "FORBIDDEN_ACTOR";
    public const string InvalidState = "INVALID_STATE";
    public const string VersionConflict = "VERSION_CONFLICT";
    public const string OfferPendingExists = "OFFER_PENDING_EXISTS";
    public const string InsufficientBalance = "INSUFFICIENT_BALANCE";
    public const string NotFound = "NOT_FOUND";

    // 认证与家庭绑定需要的补充错误码。
    public const string InvalidVerificationCode = "INVALID_VERIFICATION_CODE";
    public const string SmsRateLimited = "SMS_RATE_LIMITED";
    public const string AlreadyInHousehold = "ALREADY_IN_HOUSEHOLD";
    public const string NotInHousehold = "NOT_IN_HOUSEHOLD";
    public const string InternalError = "INTERNAL_ERROR";
}

public sealed class DomainException : Exception
{
    public DomainException(string code, string message, object? details = null) : base(message)
    {
        Code = code;
        Details = details;
    }

    public string Code { get; }

    public object? Details { get; }

    public static DomainException Validation(string message, object? details = null) =>
        new(ErrorCodes.ValidationError, message, details);

    public static DomainException ForbiddenActor(string message) =>
        new(ErrorCodes.ForbiddenActor, message);

    public static DomainException InvalidState(string message) =>
        new(ErrorCodes.InvalidState, message);

    public static DomainException NotFound(string message) =>
        new(ErrorCodes.NotFound, message);

    public static DomainException InsufficientBalance(string message, object? details = null) =>
        new(ErrorCodes.InsufficientBalance, message, details);
}