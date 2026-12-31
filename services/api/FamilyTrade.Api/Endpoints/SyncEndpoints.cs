using System.Security.Claims;
using FamilyTrade.Api.Auth;
using FamilyTrade.Infrastructure.Services;

namespace FamilyTrade.Api.Endpoints;

public static class SyncEndpoints
{
    public static void MapSyncEndpoints(this WebApplication app)
    {
        app.MapGet("/api/sync", async (ClaimsPrincipal principal, SyncService syncService) =>
            Results.Ok(await syncService.SyncAsync(principal.GetUserId()))).RequireAuthorization();
    }
}