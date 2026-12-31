using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using FamilyTrade.Infrastructure;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Services;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using Testcontainers.PostgreSql;
using Xunit.Sdk;

namespace FamilyTrade.Tests.Integration;

[CollectionDefinition(Name)]
public sealed class ApiCollection : ICollectionFixture<ApiFixture>
{
    public const string Name = "api-postgres";
}

/// <summary>
/// 集成测试环境：优先使用环境变量 JZLM_TEST_POSTGRES 指向的 PostgreSQL 管理连接，否则用 Testcontainers 启动 postgres:16。
/// 每次测试运行创建独立数据库并执行真实 EF 迁移。
/// </summary>
public sealed class ApiFixture : IAsyncLifetime
{
    private const string TestSigningKey = "integration-test-signing-key-0123456789-abcdef";
    private PostgreSqlContainer? _container;
    private string _adminConnectionString = string.Empty;
    private string _databaseName = string.Empty;
    private int _phoneCounter;

    public WebApplicationFactory<Program> Factory { get; private set; } = null!;

    public string ConnectionString { get; private set; } = string.Empty;

    public async Task InitializeAsync()
    {
        // 环境变量在默认配置源中优先级高于 appsettings，用于测试进程内放宽短信 IP 限流并关闭后台维护任务。
        Environment.SetEnvironmentVariable("Auth__SmsIpHourlyLimit", "1000000");
        Environment.SetEnvironmentVariable("Maintenance__Enabled", "false");
        var overrideConnection = Environment.GetEnvironmentVariable("JZLM_TEST_POSTGRES");
        string baseConnection;
        if (!string.IsNullOrWhiteSpace(overrideConnection))
        {
            baseConnection = overrideConnection;
        }
        else
        {
            _container = new PostgreSqlBuilder().WithImage("postgres:16-alpine").Build();
            await _container.StartAsync();
            baseConnection = _container.GetConnectionString();
        }

        var adminBuilder = new NpgsqlConnectionStringBuilder(baseConnection) { Database = "postgres" };
        _adminConnectionString = adminBuilder.ConnectionString;
        _databaseName = "jzlm_test_" + Guid.NewGuid().ToString("N")[..12];
        await using (var admin = new NpgsqlConnection(_adminConnectionString))
        {
            await admin.OpenAsync();
            await using var create = new NpgsqlCommand($"CREATE DATABASE \"{_databaseName}\"", admin);
            await create.ExecuteNonQueryAsync();
        }

        adminBuilder.Database = _databaseName;
        ConnectionString = adminBuilder.ConnectionString;

        Factory = new WebApplicationFactory<Program>().WithWebHostBuilder(web =>
        {
            web.UseEnvironment("Development");
            web.ConfigureAppConfiguration((_, configuration) =>
            {
                configuration.AddInMemoryCollection(new Dictionary<string, string?>
                {
                    ["ConnectionStrings:Postgres"] = ConnectionString,
                    ["Jwt:Issuer"] = "family-trade-test",
                    ["Jwt:SigningKey"] = TestSigningKey,
                    ["Auth:DevFixedCode"] = "123456",
                    ["Maintenance:Enabled"] = "false",
                });
            });
            web.ConfigureServices(services =>
            {
                // 直接替换测试 DbContext 连接，避免 appsettings.Development.json 的本地连接串覆盖测试配置。
                var toRemove = services.Where(d =>
                    d.ServiceType == typeof(FamilyTradeDbContext)
                    || d.ServiceType == typeof(DbContextOptions<FamilyTradeDbContext>)
                    || d.ServiceType == typeof(DbContextOptions)
                    || (d.ServiceType.IsGenericType
                        && d.ServiceType.GetGenericTypeDefinition().Name.StartsWith("IDbContextOptionsConfiguration", StringComparison.Ordinal))).ToList();
                foreach (var descriptor in toRemove)
                {
                    services.Remove(descriptor);
                }

                services.AddDbContext<FamilyTradeDbContext>(options => options.UseNpgsql(ConnectionString));
            });
        });

        using var scope = Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<FamilyTradeDbContext>();
        await db.Database.MigrateAsync();
    }

    public async Task DisposeAsync()
    {
        if (Factory is not null)
        {
            await Factory.DisposeAsync();
        }

        if (_adminConnectionString.Length > 0)
        {
            await using var admin = new NpgsqlConnection(_adminConnectionString);
            await admin.OpenAsync();
            await using var drop = new NpgsqlCommand($"DROP DATABASE IF EXISTS \"{_databaseName}\" WITH (FORCE)", admin);
            await drop.ExecuteNonQueryAsync();
        }

        if (_container is not null)
        {
            await _container.DisposeAsync();
        }
    }

    public HttpClient NewClient() => Factory.CreateClient();

    public HttpClient ClientFor(AuthResponse auth)
    {
        var client = NewClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        return client;
    }

    public string NewPhone() => "138" + Interlocked.Increment(ref _phoneCounter).ToString("D8");

    public async Task<TestSession> LoginAsync(string? phone = null)
    {
        phone ??= NewPhone();
        var client = NewClient();
        var send = await client.PostAsJsonAsync("/api/auth/sms/send", new { phone });
        await EnsureSuccessAsync(send);
        var login = await client.PostAsJsonAsync("/api/auth/login", new { phone, code = "123456" });
        var auth = await ReadAsync<AuthResponse>(login);
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        return new TestSession(client, phone, auth);
    }

    public async Task<HttpResponseMessage> SendAsync(
        HttpClient client,
        HttpMethod method,
        string url,
        object? body = null,
        string? idempotencyKey = null)
    {
        var request = new HttpRequestMessage(method, url);
        if (body is not null)
        {
            request.Content = JsonContent.Create(body, body.GetType(), options: ApiJson.Options);
        }

        if (idempotencyKey is not null)
        {
            request.Headers.TryAddWithoutValidation("Idempotency-Key", idempotencyKey);
        }

        return await client.SendAsync(request);
    }

    public Task<HttpResponseMessage> WriteAsync(HttpClient client, HttpMethod method, string url, object? body = null, string? key = null) =>
        SendAsync(client, method, url, body, key ?? Guid.NewGuid().ToString());

    public async Task<T> ReadAsync<T>(HttpResponseMessage response)
    {
        var text = await response.Content.ReadAsStringAsync();
        if (!response.IsSuccessStatusCode)
        {
            throw new XunitException($"期望成功，实际 HTTP {(int)response.StatusCode} {response.StatusCode}: {text}");
        }

        var value = JsonSerializer.Deserialize<T>(text, ApiJson.Options);
        if (value is null)
        {
            throw new XunitException($"响应无法反序列化为 {typeof(T).Name}: {text}");
        }

        return value;
    }

    public async Task EnsureSuccessAsync(HttpResponseMessage response)
    {
        var text = await response.Content.ReadAsStringAsync();
        if (!response.IsSuccessStatusCode)
        {
            throw new XunitException($"期望成功，实际 HTTP {(int)response.StatusCode} {response.StatusCode}: {text}");
        }
    }

    public async Task<ErrorResponse> ReadErrorAsync(HttpResponseMessage response, HttpStatusCode expectedStatus, string expectedCode)
    {
        var text = await response.Content.ReadAsStringAsync();
        Assert.True(
            response.StatusCode == expectedStatus,
            $"期望 HTTP {(int)expectedStatus}，实际 {(int)response.StatusCode}: {text}");
        var error = JsonSerializer.Deserialize<ErrorResponse>(text, ApiJson.Options);
        Assert.NotNull(error);
        Assert.Equal(expectedCode, error!.Error.Code);
        return error;
    }

    public async Task<HouseholdResponse> CreateHouseholdAsync(TestSession session, string name = "测试家庭")
    {
        var response = await WriteAsync(session.Client, HttpMethod.Post, "/api/households", new { name });
        return await ReadAsync<HouseholdResponse>(response);
    }

    public async Task<HouseholdResponse> JoinHouseholdAsync(TestSession session, string inviteCode)
    {
        var response = await WriteAsync(session.Client, HttpMethod.Post, "/api/households/join", new { inviteCode });
        return await ReadAsync<HouseholdResponse>(response);
    }

    public async Task<OrderDto> GetOrderAsync(TestSession session, Guid orderId)
    {
        var response = await session.Client.GetAsync($"/api/orders/{orderId}");
        return await ReadAsync<OrderDto>(response);
    }

    public async Task<OrderMutationResponse> ActAsync(TestSession session, Guid orderId, string action, int expectedVersion, string? key = null)
    {
        var response = await WriteAsync(
            session.Client,
            HttpMethod.Post,
            $"/api/orders/{orderId}/{action}",
            new { expectedVersion },
            key);
        return await ReadAsync<OrderMutationResponse>(response);
    }

    public async Task<OrderMutationResponse> CreateOrderAsync(TestSession session, object body)
    {
        var response = await WriteAsync(session.Client, HttpMethod.Post, "/api/orders", body);
        return await ReadAsync<OrderMutationResponse>(response);
    }

    /// <summary>通过完整的悬赏确认流程给目标成员铸币，用于准备测试前置余额。</summary>
    public async Task<OrderMutationResponse> MintToAsync(TestSession publisher, TestSession doer, long price)
    {
        var created = await CreateOrderAsync(publisher, new
        {
            type = "DISLIKE_BOUNTY",
            title = "铸币任务",
            description = "测试准备余额",
            price,
        });
        var accepted = await ActAsync(doer, created.Order.Id, "accept", created.Order.Version);
        var completed = await ActAsync(doer, created.Order.Id, "complete", accepted.Order.Version);
        return await ActAsync(publisher, created.Order.Id, "confirm", completed.Order.Version);
    }

    public async Task<T> WithDbAsync<T>(Func<FamilyTradeDbContext, Task<T>> action)
    {
        using var scope = Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<FamilyTradeDbContext>();
        return await action(db);
    }

    public async Task<ReconciliationReport> ReconcileAsync()
    {
        using var scope = Factory.Services.CreateScope();
        return await scope.ServiceProvider.GetRequiredService<ReconciliationService>().CheckAsync();
    }
}

public sealed record TestSession(HttpClient Client, string Phone, AuthResponse Auth)
{
    public Guid UserId => Auth.User.Id;
}