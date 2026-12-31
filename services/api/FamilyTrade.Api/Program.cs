using System.Text.Json;
using System.Text.Json.Serialization;
using FamilyTrade.Api.Auth;
using FamilyTrade.Api.Endpoints;
using FamilyTrade.Api.Middleware;
using FamilyTrade.Infrastructure;
using FamilyTrade.Infrastructure.Contracts;
using Microsoft.AspNetCore.Authentication;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

var connectionString = builder.Configuration.GetConnectionString("Postgres")
    ?? throw new InvalidOperationException("缺少数据库连接字符串 ConnectionStrings:Postgres。");
if (string.IsNullOrWhiteSpace(builder.Configuration["Jwt:SigningKey"]))
{
    throw new InvalidOperationException("缺少配置 Jwt:SigningKey。");
}

builder.Services.AddDbContext<FamilyTradeDbContext>(options => options.UseNpgsql(connectionString));
builder.Services.AddFamilyTradeServices();

builder.Services.ConfigureHttpJsonOptions(options =>
{
    options.SerializerOptions.Converters.Add(new JsonStringEnumConverter(JsonNamingPolicy.SnakeCaseUpper));
});

builder.Services.AddAuthentication("Bearer")
    .AddScheme<AuthenticationSchemeOptions, BearerAuthenticationHandler>("Bearer", null, _ => { });
builder.Services.AddAuthorization();

var app = builder.Build();

// 启动时应用未执行的迁移，保证本地拉起服务即可直接联调；数据库不可用时启动即失败。
var autoMigrate = builder.Configuration.GetValue<bool?>("Database:AutoMigrate") ?? true;
if (autoMigrate)
{
    using var scope = app.Services.CreateScope();
    var db = scope.ServiceProvider.GetRequiredService<FamilyTradeDbContext>();
    await db.Database.MigrateAsync();
}

app.UseMiddleware<ErrorHandlingMiddleware>();

app.MapGet("/health", () => Results.Ok(new HealthResponse("ok", "family-trade-api", DateTimeOffset.UtcNow))).AllowAnonymous();
app.MapAuthEndpoints();
app.MapHouseholdEndpoints();
app.MapTemplateEndpoints();
app.MapOrderEndpoints();
app.MapRuleEndpoints();
app.MapWalletEndpoints();
app.MapSyncEndpoints();
app.MapNotificationEndpoints();
app.MapOpenApiEndpoints();

app.Run();

public sealed record HealthResponse(string Status, string Service, DateTimeOffset TimeUtc);

// 供集成测试通过 WebApplicationFactory<Program> 启动应用。
public partial class Program;