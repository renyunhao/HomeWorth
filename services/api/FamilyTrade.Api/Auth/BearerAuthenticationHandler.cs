using System.Security.Claims;
using System.Text.Encodings.Web;
using System.Text.Json;
using FamilyTrade.Domain;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Services;
using Microsoft.AspNetCore.Authentication;
using Microsoft.Extensions.Options;

namespace FamilyTrade.Api.Auth;

/// <summary>统一 Bearer 鉴权：按前缀区分 App 的 JWT 与个人访问令牌，二者都以 sub 声明作为当前用户。</summary>
public sealed class BearerAuthenticationHandler : AuthenticationHandler<AuthenticationSchemeOptions>
{
    private readonly TokenService _tokens;

    public BearerAuthenticationHandler(
        IOptionsMonitor<AuthenticationSchemeOptions> options,
        ILoggerFactory logger,
        UrlEncoder encoder,
        TokenService tokens)
        : base(options, logger, encoder)
    {
        _tokens = tokens;
    }

    protected override async Task<AuthenticateResult> HandleAuthenticateAsync()
    {
        if (!Request.Headers.TryGetValue("Authorization", out var values))
        {
            return AuthenticateResult.NoResult();
        }

        var header = values.ToString();
        if (!header.StartsWith("Bearer ", StringComparison.OrdinalIgnoreCase))
        {
            return AuthenticateResult.NoResult();
        }

        var token = header["Bearer ".Length..].Trim();
        if (token.Length == 0)
        {
            return AuthenticateResult.NoResult();
        }

        if (token.StartsWith(TokenService.PatTokenPrefix, StringComparison.Ordinal))
        {
            var pat = await _tokens.ValidatePersonalAccessTokenAsync(token);
            if (pat is null)
            {
                return AuthenticateResult.Fail("invalid personal access token");
            }

            var patIdentity = new ClaimsIdentity(
                [
                    new Claim("sub", pat.Value.UserId.ToString()),
                    new Claim(TokenService.AuthTypeClaim, "pat"),
                    new Claim("pat_id", pat.Value.TokenId.ToString()),
                ],
                Scheme.Name);
            return AuthenticateResult.Success(new AuthenticationTicket(new ClaimsPrincipal(patIdentity), Scheme.Name));
        }

        var principal = _tokens.ValidateAccessToken(token);
        if (principal is null)
        {
            return AuthenticateResult.Fail("invalid access token");
        }

        var identity = new ClaimsIdentity(principal.Claims, Scheme.Name);
        return AuthenticateResult.Success(new AuthenticationTicket(new ClaimsPrincipal(identity), Scheme.Name));
    }

    protected override async Task HandleChallengeAsync(AuthenticationProperties properties)
    {
        Response.StatusCode = StatusCodes.Status401Unauthorized;
        await WriteErrorAsync(ErrorCodes.Unauthorized, "未登录或登录已过期");
    }

    protected override async Task HandleForbiddenAsync(AuthenticationProperties properties)
    {
        Response.StatusCode = StatusCodes.Status403Forbidden;
        await WriteErrorAsync(ErrorCodes.ForbiddenActor, "无权访问该资源");
    }

    private async Task WriteErrorAsync(string code, string message)
    {
        Response.ContentType = "application/json; charset=utf-8";
        var body = new ErrorResponse(new ErrorDetail(code, message));
        await Response.WriteAsync(JsonSerializer.Serialize(body, ApiJson.Options));
    }
}