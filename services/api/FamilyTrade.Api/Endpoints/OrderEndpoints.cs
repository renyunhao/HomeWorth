using System.Security.Claims;
using FamilyTrade.Api.Auth;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Services;

namespace FamilyTrade.Api.Endpoints;

public static class OrderEndpoints
{
    public static void MapOrderEndpoints(this WebApplication app)
    {
        var orders = app.MapGroup("/api/orders").RequireAuthorization();

        orders.MapGet("", async (string? status, string? type, ClaimsPrincipal principal, OrderService orderService) =>
        {
            var statusFilter = ApiJson.ParseEnumOrNull<OrderStatus>(status);
            var typeFilter = ApiJson.ParseEnumOrNull<OrderType>(type);
            return Results.Ok(await orderService.ListAsync(principal.GetUserId(), statusFilter, typeFilter));
        });

        orders.MapGet("/{id:guid}", async (Guid id, ClaimsPrincipal principal, OrderService orderService) =>
            Results.Ok(await orderService.GetDetailAsync(principal.GetUserId(), id)));

        orders.MapPost("", async (
            CreateOrderRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            OrderService orderService) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, "POST /api/orders", async () =>
                (StatusCodes.Status201Created, (object)await orderService.CreateOrderAsync(userId, body, key)));
            return ApiResults.Json(status, json);
        });

        orders.MapPost("/{id:guid}/accept", (Guid id, ExpectedVersionRequest body, ClaimsPrincipal principal, HttpRequest http, IdempotentExecutor executor, OrderService orderService) =>
            ExecuteActionAsync(id, AllowedAction.Accept, body, principal, http, executor, orderService));
        orders.MapPost("/{id:guid}/complete", (Guid id, ExpectedVersionRequest body, ClaimsPrincipal principal, HttpRequest http, IdempotentExecutor executor, OrderService orderService) =>
            ExecuteActionAsync(id, AllowedAction.Complete, body, principal, http, executor, orderService));
        orders.MapPost("/{id:guid}/confirm", (Guid id, ExpectedVersionRequest body, ClaimsPrincipal principal, HttpRequest http, IdempotentExecutor executor, OrderService orderService) =>
            ExecuteActionAsync(id, AllowedAction.Confirm, body, principal, http, executor, orderService));
        orders.MapPost("/{id:guid}/cancel", (Guid id, ExpectedVersionRequest body, ClaimsPrincipal principal, HttpRequest http, IdempotentExecutor executor, OrderService orderService) =>
            ExecuteActionAsync(id, AllowedAction.Cancel, body, principal, http, executor, orderService));
        orders.MapPost("/{id:guid}/reject", (Guid id, ExpectedVersionRequest body, ClaimsPrincipal principal, HttpRequest http, IdempotentExecutor executor, OrderService orderService) =>
            ExecuteActionAsync(id, AllowedAction.Reject, body, principal, http, executor, orderService));

        orders.MapPost("/{id:guid}/offers", async (
            Guid id,
            SubmitOfferRequest body,
            ClaimsPrincipal principal,
            HttpRequest http,
            IdempotentExecutor executor,
            OrderService orderService) =>
        {
            var userId = principal.GetUserId();
            var key = ApiResults.IdempotencyKey(http);
            var (status, json) = await executor.ExecuteAsync(userId, key, $"POST /api/orders/{id}/offers", async () =>
                (StatusCodes.Status201Created, (object)await orderService.SubmitOfferAsync(userId, id, body, key)));
            return ApiResults.Json(status, json);
        });

        var offers = app.MapGroup("/api/offers").RequireAuthorization();
        offers.MapPost("/{id:guid}/accept", (Guid id, ExpectedVersionRequest body, ClaimsPrincipal principal, HttpRequest http, IdempotentExecutor executor, OrderService orderService) =>
            ResolveOfferAsync(id, accept: true, body, principal, http, executor, orderService));
        offers.MapPost("/{id:guid}/decline", (Guid id, ExpectedVersionRequest body, ClaimsPrincipal principal, HttpRequest http, IdempotentExecutor executor, OrderService orderService) =>
            ResolveOfferAsync(id, accept: false, body, principal, http, executor, orderService));
    }

    private static async Task<IResult> ExecuteActionAsync(
        Guid orderId,
        string action,
        ExpectedVersionRequest body,
        ClaimsPrincipal principal,
        HttpRequest http,
        IdempotentExecutor executor,
        OrderService orderService)
    {
        var userId = principal.GetUserId();
        var key = ApiResults.IdempotencyKey(http);
        var (status, json) = await executor.ExecuteAsync(userId, key, $"POST /api/orders/{orderId}/{action}", async () =>
            (StatusCodes.Status200OK, (object)await orderService.ExecuteActionAsync(userId, orderId, action, body.ExpectedVersion, key)));
        return ApiResults.Json(status, json);
    }

    private static async Task<IResult> ResolveOfferAsync(
        Guid offerId,
        bool accept,
        ExpectedVersionRequest body,
        ClaimsPrincipal principal,
        HttpRequest http,
        IdempotentExecutor executor,
        OrderService orderService)
    {
        var userId = principal.GetUserId();
        var key = ApiResults.IdempotencyKey(http);
        var endpoint = $"POST /api/offers/{offerId}/{(accept ? "accept" : "decline")}";
        var (status, json) = await executor.ExecuteAsync(userId, key, endpoint, async () =>
            (StatusCodes.Status200OK, (object)await orderService.ResolveOfferAsync(userId, offerId, accept, body.ExpectedVersion, key)));
        return ApiResults.Json(status, json);
    }
}