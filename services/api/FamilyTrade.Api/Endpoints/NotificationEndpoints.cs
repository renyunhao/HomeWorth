using System.Security.Claims;
using FamilyTrade.Api.Auth;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Services;

namespace FamilyTrade.Api.Endpoints;

public static class NotificationEndpoints
{
    public static void MapNotificationEndpoints(this WebApplication app)
    {
        var group = app.MapGroup("/api/notifications").RequireAuthorization();

        group.MapGet("", async (ClaimsPrincipal principal, NotificationService notifications) =>
            Results.Ok(await notifications.ListAsync(principal.GetUserId())));

        group.MapPost("/{id:guid}/read", async (Guid id, ClaimsPrincipal principal, NotificationService notifications) =>
            Results.Ok(await notifications.MarkReadAsync(principal.GetUserId(), id)));

        app.MapPost("/api/push-tokens", async (PushTokenRequest body, ClaimsPrincipal principal, NotificationService notifications) =>
            Results.Ok(await notifications.RegisterPushTokenAsync(principal.GetUserId(), body))).RequireAuthorization();
    }
}