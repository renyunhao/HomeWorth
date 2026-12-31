using System.Security.Claims;
using FamilyTrade.Api.Auth;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Services;

namespace FamilyTrade.Api.Endpoints;

public static class AuthEndpoints
{
    public static void MapAuthEndpoints(this WebApplication app)
    {
        var auth = app.MapGroup("/api/auth");

        auth.MapPost("/sms/send", async (SmsSendRequest body, HttpContext context, AuthService authService) =>
        {
            var response = await authService.SendSmsAsync(body.Phone, ApiResults.RemoteIp(context));
            return Results.Ok(response);
        }).AllowAnonymous();

        auth.MapPost("/login", async (LoginRequest body, AuthService authService) =>
            Results.Ok(await authService.LoginAsync(body.Phone, body.Code))).AllowAnonymous();

        auth.MapPost("/refresh", async (RefreshRequest body, AuthService authService) =>
            Results.Ok(await authService.RefreshAsync(body.RefreshToken))).AllowAnonymous();

        auth.MapPost("/logout", async (LogoutRequest body, AuthService authService) =>
        {
            await authService.LogoutAsync(body.RefreshToken);
            return Results.Ok(new OkResponse());
        }).AllowAnonymous();

        var tokens = app.MapGroup("/api/personal-access-tokens").RequireAuthorization();

        tokens.MapGet("", async (ClaimsPrincipal principal, PatService patService) =>
        {
            principal.EnsureAppSession();
            return Results.Ok(await patService.ListAsync(principal.GetUserId()));
        });

        tokens.MapPost("", async (CreatePatRequest body, ClaimsPrincipal principal, PatService patService) =>
        {
            principal.EnsureAppSession();
            var response = await patService.CreateAsync(principal.GetUserId(), body.Name);
            return Results.Json(response, ApiJson.Options, statusCode: StatusCodes.Status201Created);
        });

        tokens.MapDelete("/{id:guid}", async (Guid id, ClaimsPrincipal principal, PatService patService) =>
        {
            principal.EnsureAppSession();
            return Results.Ok(await patService.RevokeAsync(principal.GetUserId(), id));
        });
    }
}