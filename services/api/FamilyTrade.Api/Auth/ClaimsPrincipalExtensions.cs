using System.Security.Claims;
using FamilyTrade.Domain;
using FamilyTrade.Infrastructure.Services;

namespace FamilyTrade.Api.Auth;

public static class ClaimsPrincipalExtensions
{
    public static Guid GetUserId(this ClaimsPrincipal principal)
    {
        var value = principal.FindFirst("sub")?.Value;
        if (!Guid.TryParse(value, out var userId))
        {
            throw new DomainException(ErrorCodes.Unauthorized, "未登录或登录已过期");
        }

        return userId;
    }

    public static bool IsPatSession(this ClaimsPrincipal principal) =>
        principal.FindFirst(TokenService.AuthTypeClaim)?.Value == "pat";

    /// <summary>令牌管理只能由 App 登录态调用，个人访问令牌不能管理自己的令牌。</summary>
    public static void EnsureAppSession(this ClaimsPrincipal principal)
    {
        if (principal.IsPatSession())
        {
            throw new DomainException(ErrorCodes.ForbiddenActor, "个人访问令牌不能调用令牌管理接口");
        }
    }
}