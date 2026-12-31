using System.Security.Claims;
using FamilyTrade.Api.Auth;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Services;

namespace FamilyTrade.Api.Endpoints;

public static class RuleEndpoints
{
    public static void MapRuleEndpoints(this WebApplication app)
    {
        var rules = app.MapGroup("/api/rules").RequireAuthorization();

        rules.MapGet("", async (ClaimsPrincipal principal, DislikeRuleService ruleService) =>
            Results.Ok(await ruleService.ListAsync(principal.GetUserId())));

        rules.MapGet("/{id:guid}", async (Guid id, ClaimsPrincipal principal, DislikeRuleService ruleService) =>
            Results.Ok(await ruleService.GetAsync(principal.GetUserId(), id)));

        rules.MapPost("", async (
            CreateRuleRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            DislikeRuleService ruleService) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, "POST /api/rules", async () =>
                (StatusCodes.Status201Created, (object)await ruleService.CreateAsync(userId, body)));
            return ApiResults.Json(status, json);
        });

        rules.MapPatch("/{id:guid}", async (
            Guid id,
            UpdateRuleRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            DislikeRuleService ruleService) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, $"PATCH /api/rules/{id}", async () =>
                (StatusCodes.Status200OK, (object)await ruleService.UpdateAsync(userId, id, body, key)));
            return ApiResults.Json(status, json);
        });

        rules.MapDelete("/{id:guid}", async (
            Guid id,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            DislikeRuleService ruleService) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, $"DELETE /api/rules/{id}", async () =>
                (StatusCodes.Status200OK, (object)await ruleService.DeactivateAsync(userId, id, key)));
            return ApiResults.Json(status, json);
        });

        rules.MapPost("/{id:guid}/violations", async (
            Guid id,
            ExpectedVersionRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            DislikeRuleService ruleService) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, $"POST /api/rules/{id}/violations", async () =>
                (StatusCodes.Status201Created, (object)await ruleService.TriggerViolationAsync(userId, id, body.ExpectedVersion, key)));
            return ApiResults.Json(status, json);
        });

        rules.MapPost("/{id:guid}/offers", async (
            Guid id,
            SubmitOfferRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            DislikeRuleService ruleService) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, $"POST /api/rules/{id}/offers", async () =>
                (StatusCodes.Status201Created, (object)await ruleService.SubmitOfferAsync(userId, id, body, key)));
            return ApiResults.Json(status, json);
        });

        var offers = app.MapGroup("/api/rule-offers").RequireAuthorization();
        offers.MapPost("/{id:guid}/accept", (Guid id, ExpectedVersionRequest body, ClaimsPrincipal principal, HttpRequest http, IdempotentExecutor executor, DislikeRuleService ruleService) =>
            ResolveOfferAsync(id, accept: true, body, principal, http, executor, ruleService));
        offers.MapPost("/{id:guid}/decline", (Guid id, ExpectedVersionRequest body, ClaimsPrincipal principal, HttpRequest http, IdempotentExecutor executor, DislikeRuleService ruleService) =>
            ResolveOfferAsync(id, accept: false, body, principal, http, executor, ruleService));

        var violations = app.MapGroup("/api/rule-violations").RequireAuthorization();
        violations.MapPost("/{id:guid}/learn", async (
            Guid id,
            ExpectedVersionRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            DislikeRuleService ruleService) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, $"POST /api/rule-violations/{id}/learn", async () =>
                (StatusCodes.Status200OK, (object)await ruleService.WaiveViolationAsync(userId, id, body.ExpectedVersion, key)));
            return ApiResults.Json(status, json);
        });
        violations.MapPost("/{id:guid}/pay", async (
            Guid id,
            ExpectedVersionRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            DislikeRuleService ruleService) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, $"POST /api/rule-violations/{id}/pay", async () =>
                (StatusCodes.Status200OK, (object)await ruleService.PayViolationAsync(userId, id, body.ExpectedVersion, key)));
            return ApiResults.Json(status, json);
        });
    }

    private static async Task<IResult> ResolveOfferAsync(
        Guid offerId,
        bool accept,
        ExpectedVersionRequest body,
        ClaimsPrincipal principal,
        HttpRequest http,
        IdempotentExecutor executor,
        DislikeRuleService ruleService)
    {
        var userId = principal.GetUserId();
        var key = ApiResults.IdempotencyKey(http);
        var endpoint = $"POST /api/rule-offers/{offerId}/{(accept ? "accept" : "decline")}";
        var (status, json) = await executor.ExecuteAsync(userId, key, endpoint, async () =>
            (StatusCodes.Status200OK, (object)await ruleService.ResolveOfferAsync(userId, offerId, accept, body.ExpectedVersion, key)));
        return ApiResults.Json(status, json);
    }
}
