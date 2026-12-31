using System.Security.Claims;
using FamilyTrade.Api.Auth;
using FamilyTrade.Infrastructure.Services;

namespace FamilyTrade.Api.Endpoints;

public static class WalletEndpoints
{
    public static void MapWalletEndpoints(this WebApplication app)
    {
        var group = app.MapGroup("/api/wallet").RequireAuthorization();
        group.MapGet("", async (ClaimsPrincipal principal, WalletService walletService) =>
            Results.Ok(await walletService.GetWalletAsync(principal.GetUserId())));
        group.MapGet("/ledger", async (ClaimsPrincipal principal, WalletService walletService) =>
            Results.Ok(await walletService.GetLedgerAsync(principal.GetUserId())));
    }
}