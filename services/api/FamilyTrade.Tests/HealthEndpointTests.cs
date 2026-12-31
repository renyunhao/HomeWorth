using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;

namespace FamilyTrade.Tests;

public class HealthEndpointTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client;

    public HealthEndpointTests(WebApplicationFactory<Program> factory)
    {
        // 健康检查测试不依赖数据库：显式关闭启动迁移。
        _client = factory
            .WithWebHostBuilder(builder => builder.UseSetting("Database:AutoMigrate", "false"))
            .CreateClient();
    }

    [Fact]
    public async Task GetHealth_ReturnsOkPayload()
    {
        var response = await _client.GetAsync("/health");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var payload = await response.Content.ReadFromJsonAsync<HealthPayload>();
        Assert.NotNull(payload);
        Assert.Equal("ok", payload.Status);
        Assert.Equal("family-trade-api", payload.Service);
    }

    private sealed record HealthPayload(string Status, string Service, DateTimeOffset TimeUtc);
}