using System.Security.Claims;
using FamilyTrade.Api.Auth;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Services;

namespace FamilyTrade.Api.Endpoints;

public static class TemplateEndpoints
{
    public static void MapTemplateEndpoints(this WebApplication app)
    {
        var group = app.MapGroup("/api/templates").RequireAuthorization();

        group.MapGet("", async (
            string? category,
            Guid? ownerId,
            bool? includeInactive,
            ClaimsPrincipal principal,
            TemplateService templates) =>
            Results.Ok(await templates.ListAsync(
                principal.GetUserId(),
                ApiJson.ParseEnumOrNull<TemplateCategory>(category),
                ownerId,
                includeInactive ?? false)));

        group.MapPost("", async (
            CreateTemplateRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            TemplateService templates) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, "POST /api/templates", async () =>
                (StatusCodes.Status201Created, (object)await templates.CreateAsync(userId, body)));
            return ApiResults.Json(status, json);
        });

        group.MapPatch("/{id:guid}", async (
            Guid id,
            UpdateTemplateRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            TemplateService templates) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, $"PATCH /api/templates/{id}", async () =>
                (StatusCodes.Status200OK, (object)await templates.UpdateAsync(userId, id, body)));
            return ApiResults.Json(status, json);
        });

        group.MapDelete("/{id:guid}", async (
            Guid id,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            TemplateService templates) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, $"DELETE /api/templates/{id}", async () =>
                (StatusCodes.Status200OK, (object)await templates.DeactivateAsync(userId, id)));
            return ApiResults.Json(status, json);
        });
    }
}