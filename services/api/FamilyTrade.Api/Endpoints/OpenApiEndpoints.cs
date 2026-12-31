using FamilyTrade.Api.OpenApi;

namespace FamilyTrade.Api.Endpoints;

public static class OpenApiEndpoints
{
    public static void MapOpenApiEndpoints(this WebApplication app)
    {
        app.MapGet("/openapi.json", () => Results.Text(OpenApiDocument.Json, "application/json; charset=utf-8"))
            .AllowAnonymous();
    }
}