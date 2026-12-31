using System.Text;

namespace FamilyTrade.Api.Endpoints;

internal static class ApiResults
{
    public static IResult Json(int statusCode, string json) =>
        Results.Text(json, "application/json; charset=utf-8", Encoding.UTF8, statusCode);

    public static string IdempotencyKey(HttpRequest request) =>
        request.Headers["Idempotency-Key"].ToString().Trim();

    public static string RemoteIp(HttpContext context) =>
        context.Connection.RemoteIpAddress?.ToString() ?? "unknown";
}