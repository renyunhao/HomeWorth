using System.Security.Claims;
using FamilyTrade.Api.Auth;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Services;

namespace FamilyTrade.Api.Endpoints;

public static class HouseholdEndpoints
{
    public static void MapHouseholdEndpoints(this WebApplication app)
    {
        var group = app.MapGroup("/api/households").RequireAuthorization();

        group.MapPost("", async (
            CreateHouseholdRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            HouseholdService households) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, "POST /api/households", async () =>
                (StatusCodes.Status201Created, (object)await households.CreateAsync(userId, body.Name)));
            return ApiResults.Json(status, json);
        });

        group.MapPost("/join", async (
            JoinHouseholdRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            HouseholdService households) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, "POST /api/households/join", async () =>
                (StatusCodes.Status200OK, (object)await households.JoinAsync(userId, body.InviteCode)));
            return ApiResults.Json(status, json);
        });

        group.MapGet("/me", async (ClaimsPrincipal principal, HouseholdService households) =>
            Results.Ok(await households.GetMeAsync(principal.GetUserId())));
    }
}