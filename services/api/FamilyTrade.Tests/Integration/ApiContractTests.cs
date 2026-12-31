using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.RegularExpressions;
using FamilyTrade.Domain;
using FamilyTrade.Domain.Ledger;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Infrastructure.Contracts;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;

namespace FamilyTrade.Tests.Integration;

[Collection(ApiCollection.Name)]
public class ApiContractTests(ApiFixture fixture)
{
    [Fact]
    public async Task OpenApi_IsAnonymous_Valid31_RefsResolve_AndMatchesActualRoutes()
    {
        var anonymous = fixture.NewClient();
        var response = await anonymous.GetAsync("/openapi.json");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var json = await response.Content.ReadAsStringAsync();
        using var document = JsonDocument.Parse(json);
        var root = document.RootElement;
        Assert.Equal("3.1.0", root.GetProperty("openapi").GetString());
        var securitySchemes = root.GetProperty("components").GetProperty("securitySchemes");
        Assert.True(securitySchemes.TryGetProperty("appBearer", out _));
        Assert.True(securitySchemes.TryGetProperty("personalAccessToken", out _));
        AssertRefsResolve(root);

        var documented = new HashSet<string>(StringComparer.Ordinal);
        foreach (var path in root.GetProperty("paths").EnumerateObject())
        {
            foreach (var operation in path.Value.EnumerateObject())
            {
                if (operation.Name is "get" or "post" or "put" or "patch" or "delete")
                {
                    documented.Add($"{operation.Name.ToUpperInvariant()} {NormalizePath(path.Name)}");
                }
            }
        }

        var actual = new HashSet<string>(StringComparer.Ordinal);
        var endpoints = fixture.Factory.Services.GetRequiredService<EndpointDataSource>().Endpoints.OfType<RouteEndpoint>();
        foreach (var endpoint in endpoints)
        {
            var raw = endpoint.RoutePattern.RawText ?? string.Empty;
            var path = "/" + raw.TrimStart('/');
            var methods = endpoint.Metadata.GetMetadata<HttpMethodMetadata>()?.HttpMethods ?? [];
            foreach (var method in methods)
            {
                actual.Add($"{method.ToUpperInvariant()} {NormalizePath(path)}");
            }
        }

        Assert.Equal(actual.OrderBy(x => x, StringComparer.Ordinal), documented.OrderBy(x => x, StringComparer.Ordinal));
    }

    [Fact]
    public async Task Auth_MissingOrInvalidToken_Returns401Envelope()
    {
        var anonymous = fixture.NewClient();
        await fixture.ReadErrorAsync(await anonymous.GetAsync("/api/sync"), HttpStatusCode.Unauthorized, ErrorCodes.Unauthorized);
        await fixture.ReadErrorAsync(await anonymous.GetAsync("/api/orders"), HttpStatusCode.Unauthorized, ErrorCodes.Unauthorized);

        var invalidClient = fixture.NewClient();
        invalidClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", "not-a-real-token");
        await fixture.ReadErrorAsync(await invalidClient.GetAsync("/api/sync"), HttpStatusCode.Unauthorized, ErrorCodes.Unauthorized);

        var invalidPat = fixture.NewClient();
        invalidPat.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", "jzlm_pat_invalid");
        await fixture.ReadErrorAsync(await invalidPat.GetAsync("/api/orders"), HttpStatusCode.Unauthorized, ErrorCodes.Unauthorized);
    }

    [Fact]
    public async Task Auth_SmsRateLimit_LoginCodeSingleUse_RefreshRotation_AndLogout()
    {
        var phone = fixture.NewPhone();
        var client = fixture.NewClient();
        await fixture.EnsureSuccessAsync(await client.PostAsJsonAsync("/api/auth/sms/send", new { phone }));

        var resend = await client.PostAsJsonAsync("/api/auth/sms/send", new { phone });
        await fixture.ReadErrorAsync(resend, HttpStatusCode.TooManyRequests, ErrorCodes.SmsRateLimited);

        var badPhone = await client.PostAsJsonAsync("/api/auth/sms/send", new { phone = "12345" });
        await fixture.ReadErrorAsync(badPhone, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var wrongCode = await client.PostAsJsonAsync("/api/auth/login", new { phone, code = "000000" });
        await fixture.ReadErrorAsync(wrongCode, HttpStatusCode.BadRequest, ErrorCodes.InvalidVerificationCode);

        var loginResponse = await client.PostAsJsonAsync("/api/auth/login", new { phone, code = "123456" });
        var auth = await fixture.ReadAsync<AuthResponse>(loginResponse);
        Assert.Equal("138****" + phone[^4..], auth.User.PhoneMasked);
        Assert.True(auth.ExpiresInSeconds > 0);

        var reusedCode = await client.PostAsJsonAsync("/api/auth/login", new { phone, code = "123456" });
        await fixture.ReadErrorAsync(reusedCode, HttpStatusCode.BadRequest, ErrorCodes.InvalidVerificationCode);

        var refreshResponse = await client.PostAsJsonAsync("/api/auth/refresh", new { refreshToken = auth.RefreshToken });
        var refreshed = await fixture.ReadAsync<AuthResponse>(refreshResponse);
        Assert.NotEqual(auth.AccessToken, refreshed.AccessToken);
        Assert.NotEqual(auth.RefreshToken, refreshed.RefreshToken);

        var replayOldRefresh = await client.PostAsJsonAsync("/api/auth/refresh", new { refreshToken = auth.RefreshToken });
        await fixture.ReadErrorAsync(replayOldRefresh, HttpStatusCode.Unauthorized, ErrorCodes.Unauthorized);

        var logoutResponse = await client.PostAsJsonAsync("/api/auth/logout", new { refreshToken = refreshed.RefreshToken });
        await fixture.EnsureSuccessAsync(logoutResponse);
        var refreshAfterLogout = await client.PostAsJsonAsync("/api/auth/refresh", new { refreshToken = refreshed.RefreshToken });
        await fixture.ReadErrorAsync(refreshAfterLogout, HttpStatusCode.Unauthorized, ErrorCodes.Unauthorized);
    }

    [Fact]
    public async Task Pat_SurvivesAppRefreshAndLogout_LastUsedTracked_AndRevokeIsImmediate()
    {
        var a = await fixture.LoginAsync();
        var createPat = await a.Client.PostAsync("/api/personal-access-tokens", JsonContent.Create(new { name = "持久令牌" }));
        var created = await fixture.ReadAsync<PatCreateResponse>(createPat);

        var patClient = fixture.NewClient();
        patClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", created.Token);
        await fixture.EnsureSuccessAsync(await patClient.GetAsync("/api/sync"));

        var list = await fixture.ReadAsync<PatListResponse>(await a.Client.GetAsync("/api/personal-access-tokens"));
        Assert.NotNull(list.Items.Single().LastUsedAt);

        var refreshResponse = await a.Client.PostAsJsonAsync("/api/auth/refresh", new { refreshToken = a.Auth.RefreshToken });
        var refreshed = await fixture.ReadAsync<AuthResponse>(refreshResponse);
        await fixture.EnsureSuccessAsync(await a.Client.PostAsJsonAsync("/api/auth/logout", new { refreshToken = refreshed.RefreshToken }));
        await fixture.EnsureSuccessAsync(await patClient.GetAsync("/api/sync"));

        await fixture.EnsureSuccessAsync(await a.Client.DeleteAsync($"/api/personal-access-tokens/{created.PersonalAccessToken.Id}"));
        await fixture.ReadErrorAsync(await patClient.GetAsync("/api/sync"), HttpStatusCode.Unauthorized, ErrorCodes.Unauthorized);
        await fixture.EnsureSuccessAsync(await a.Client.GetAsync("/api/sync"));
    }

    [Fact]
    public async Task Sync_WithoutHousehold_ReturnsEmptySnapshot_AndHouseholdEndpointsRequireMembership()
    {
        var user = await fixture.LoginAsync();
        var sync = await fixture.ReadAsync<SyncResponse>(await user.Client.GetAsync("/api/sync"));
        Assert.Equal(user.UserId, sync.User.Id);
        Assert.Null(sync.Household);
        Assert.Null(sync.Wallet);
        Assert.Empty(sync.Templates);
        Assert.Empty(sync.Orders);
        Assert.Equal(0, sync.Notifications.UnreadCount);

        await fixture.ReadErrorAsync(await user.Client.GetAsync("/api/households/me"), HttpStatusCode.Conflict, ErrorCodes.NotInHousehold);
        await fixture.ReadErrorAsync(await user.Client.GetAsync("/api/orders"), HttpStatusCode.Conflict, ErrorCodes.NotInHousehold);
        await fixture.ReadErrorAsync(await user.Client.GetAsync("/api/wallet"), HttpStatusCode.Conflict, ErrorCodes.NotInHousehold);
        await fixture.ReadErrorAsync(await user.Client.GetAsync("/api/templates"), HttpStatusCode.Conflict, ErrorCodes.NotInHousehold);

        var invalidCreate = await fixture.WriteAsync(user.Client, HttpMethod.Post, "/api/households", new { name = " " });
        await fixture.ReadErrorAsync(invalidCreate, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);
    }

    [Fact]
    public async Task Idempotency_MissingKeyIs400_FailedAttemptDoesNotOccupyKey_ReplayReturnsSameBody()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "幂等测试家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        var missingKey = await fixture.SendAsync(a.Client, HttpMethod.Post, "/api/orders", new { type = "LIKE_BOUNTY", title = "缺 key", price = 10 });
        await fixture.ReadErrorAsync(missingKey, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var key = Guid.NewGuid().ToString();
        var body = new { type = "LIKE_BOUNTY", title = "幂等悬赏", price = 10 };
        var failed = await fixture.SendAsync(a.Client, HttpMethod.Post, "/api/orders", body, key);
        var error = await fixture.ReadErrorAsync(failed, HttpStatusCode.UnprocessableEntity, ErrorCodes.InsufficientBalance);
        Assert.NotNull(error.Error.Details);

        await fixture.MintToAsync(publisher: b, doer: a, price: 10);

        var first = await fixture.SendAsync(a.Client, HttpMethod.Post, "/api/orders", body, key);
        var firstText = await first.Content.ReadAsStringAsync();
        Assert.Equal(HttpStatusCode.Created, first.StatusCode);
        var order = JsonSerializer.Deserialize<OrderMutationResponse>(firstText, ApiJson.Options)!;

        var replay = await fixture.SendAsync(a.Client, HttpMethod.Post, "/api/orders", body, key);
        var replayText = await replay.Content.ReadAsStringAsync();
        Assert.Equal(HttpStatusCode.Created, replay.StatusCode);
        Assert.Equal(firstText, replayText);

        var orderCount = await fixture.WithDbAsync(db => db.TaskOrders.CountAsync(o => o.Title == "幂等悬赏"));
        Assert.Equal(1, orderCount);
        var txnCount = await fixture.WithDbAsync(db => db.LedgerTransactions.CountAsync(t => t.RefId == order.Order.Id));
        Assert.Equal(1, txnCount);
    }

    [Fact]
    public async Task Orders_RoleStateAndVersionErrors_ReturnExpectedCodes()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "错误码测试家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        var created = await fixture.CreateOrderAsync(a, new { type = "DISLIKE_BOUNTY", title = "整理书桌", price = 10 });
        var orderId = created.Order.Id;

        var selfAccept = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/orders/{orderId}/accept", new { expectedVersion = created.Order.Version });
        await fixture.ReadErrorAsync(selfAccept, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);

        var staleAccept = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{orderId}/accept", new { expectedVersion = 99 });
        var conflictError = await fixture.ReadErrorAsync(staleAccept, HttpStatusCode.Conflict, ErrorCodes.VersionConflict);
        Assert.NotNull(conflictError.Error.Details);

        var accepted = await fixture.ActAsync(b, orderId, "accept", created.Order.Version);
        var creatorComplete = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/orders/{orderId}/complete", new { expectedVersion = accepted.Order.Version });
        await fixture.ReadErrorAsync(creatorComplete, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);

        var completed = await fixture.ActAsync(b, orderId, "complete", accepted.Order.Version);
        var doerConfirm = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{orderId}/confirm", new { expectedVersion = completed.Order.Version });
        await fixture.ReadErrorAsync(doerConfirm, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);

        var settled = await fixture.ActAsync(a, orderId, "confirm", completed.Order.Version);
        Assert.Equal(OrderStatus.Settled, settled.Order.Status);

        var completeAgain = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{orderId}/complete", new { expectedVersion = settled.Order.Version });
        await fixture.ReadErrorAsync(completeAgain, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        var acceptAgain = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{orderId}/accept", new { expectedVersion = settled.Order.Version });
        await fixture.ReadErrorAsync(acceptAgain, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        var bountyReject = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{orderId}/reject", new { expectedVersion = settled.Order.Version });
        await fixture.ReadErrorAsync(bountyReject, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        var missingVersion = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{orderId}/accept", new { });
        await fixture.ReadErrorAsync(missingVersion, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);
    }

    [Fact]
    public async Task Templates_Crud_OwnerOnly_SoftDeactivate_AndOrderReferenceRules()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "清单测试家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        var createdResponse = await fixture.WriteAsync(a.Client, HttpMethod.Post, "/api/templates",
            new { category = "DISLIKE", title = "拖地", description = "拖全屋地板", defaultPrice = 12 });
        var t1 = (await fixture.ReadAsync<TemplateResponse>(createdResponse)).Template;
        Assert.True(t1.IsActive);
        Assert.Equal(a.UserId, t1.OwnerId);

        var t2Response = await fixture.WriteAsync(b.Client, HttpMethod.Post, "/api/templates",
            new { category = "DISLIKE", title = "洗碗", description = "洗晚饭碗筷", defaultPrice = 8 });
        var t2 = (await fixture.ReadAsync<TemplateResponse>(t2Response)).Template;

        var list = await fixture.ReadAsync<TemplateListResponse>(await a.Client.GetAsync("/api/templates"));
        Assert.Equal([t1.Id, t2.Id], list.Templates.Select(t => t.Id));

        var forbiddenUpdate = await fixture.WriteAsync(a.Client, HttpMethod.Patch, $"/api/templates/{t2.Id}", new { title = "越权修改" });
        await fixture.ReadErrorAsync(forbiddenUpdate, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);

        var updatedResponse = await fixture.WriteAsync(a.Client, HttpMethod.Patch, $"/api/templates/{t1.Id}",
            new { title = "拖地（全屋）", defaultPrice = 15 });
        var updated = (await fixture.ReadAsync<TemplateResponse>(updatedResponse)).Template;
        Assert.Equal("拖地（全屋）", updated.Title);
        Assert.Equal(15, updated.DefaultPrice);

        var deactivateResponse = await fixture.WriteAsync(a.Client, HttpMethod.Delete, $"/api/templates/{t1.Id}");
        var deactivated = (await fixture.ReadAsync<TemplateResponse>(deactivateResponse)).Template;
        Assert.False(deactivated.IsActive);

        var activeList = await fixture.ReadAsync<TemplateListResponse>(await a.Client.GetAsync("/api/templates"));
        Assert.Equal([t2.Id], activeList.Templates.Select(t => t.Id));
        var allList = await fixture.ReadAsync<TemplateListResponse>(await a.Client.GetAsync("/api/templates?includeInactive=true"));
        Assert.Equal(2, allList.Templates.Count);

        var updateInactive = await fixture.WriteAsync(a.Client, HttpMethod.Patch, $"/api/templates/{t1.Id}", new { title = "停用后修改" });
        await fixture.ReadErrorAsync(updateInactive, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        var inactiveReference = await fixture.WriteAsync(a.Client, HttpMethod.Post, "/api/orders",
            new { type = "DISLIKE_BOUNTY", price = 20, templateId = t1.Id });
        await fixture.ReadErrorAsync(inactiveReference, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        var categoryMismatch = await fixture.WriteAsync(a.Client, HttpMethod.Post, "/api/orders",
            new { type = "LIKE_BOUNTY", price = 5, templateId = t2.Id });
        await fixture.ReadErrorAsync(categoryMismatch, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var claimWithTemplate = await fixture.WriteAsync(a.Client, HttpMethod.Post, "/api/orders",
            new { type = "CLAIM", price = 5, templateId = t2.Id, counterpartyId = b.UserId });
        await fixture.ReadErrorAsync(claimWithTemplate, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var fromTemplate = await fixture.CreateOrderAsync(a, new { type = "DISLIKE_BOUNTY", price = 20, templateId = t2.Id });
        Assert.Equal("洗碗", fromTemplate.Order.Title);
        Assert.Equal("洗晚饭碗筷", fromTemplate.Order.Description);
        Assert.Equal(t2.Id, fromTemplate.Order.TemplateId);
    }

    [Fact]
    public async Task Offers_Decline_Renew_EscrowAdjustUpFailsDownSucceeds_AndConfirmReleases()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "托管改价家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);
        await fixture.MintToAsync(publisher: b, doer: a, price: 10);

        var created = await fixture.CreateOrderAsync(a, new { type = "LIKE_BOUNTY", title = "喜欢：浇花", price = 5 });
        Assert.Equal(5, created.Wallet.AvailableBalance);
        Assert.Equal(5, created.Wallet.EscrowedAmount);
        var orderId = created.Order.Id;

        var offer1Response = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{orderId}/offers",
            new { amount = 12, reason = "花比较多", expectedVersion = created.Order.Version });
        var offer1State = await fixture.ReadAsync<OrderMutationResponse>(offer1Response);
        var offer1 = Assert.Single(offer1State.Order.Offers);
        Assert.Equal(1, offer1.RoundNo);

        var acceptUp = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/offers/{offer1.Id}/accept",
            new { expectedVersion = offer1State.Order.Version });
        var error = await fixture.ReadErrorAsync(acceptUp, HttpStatusCode.UnprocessableEntity, ErrorCodes.InsufficientBalance);
        Assert.NotNull(error.Error.Details);
        var detailText = JsonSerializer.Serialize(error.Error.Details, ApiJson.Options);
        Assert.Contains("5", detailText);
        Assert.Contains("7", detailText);

        var afterFailedAdjust = await fixture.GetOrderAsync(a, orderId);
        Assert.Equal(OrderStatus.Open, afterFailedAdjust.Status);
        Assert.Equal(5, afterFailedAdjust.CurrentPrice);
        Assert.Equal(offer1State.Order.Version, afterFailedAdjust.Version);
        Assert.Equal(OfferStatus.Pending, afterFailedAdjust.Offers.Single().Status);

        var declineResponse = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/offers/{offer1.Id}/decline",
            new { expectedVersion = afterFailedAdjust.Version });
        var afterDecline = await fixture.ReadAsync<OrderMutationResponse>(declineResponse);
        Assert.Equal(OfferStatus.Declined, afterDecline.Order.Offers.Single().Status);
        Assert.Equal(["cancel"], afterDecline.Order.AllowedActions);

        var offer2Response = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{orderId}/offers",
            new { amount = 3, reason = "可以少一点", expectedVersion = afterDecline.Order.Version });
        var offer2State = await fixture.ReadAsync<OrderMutationResponse>(offer2Response);
        var offer2 = Assert.Single(offer2State.Order.Offers, o => o.Status == OfferStatus.Pending);
        Assert.Equal(2, offer2.RoundNo);

        var acceptDownResponse = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/offers/{offer2.Id}/accept",
            new { expectedVersion = offer2State.Order.Version });
        var afterAcceptDown = await fixture.ReadAsync<OrderMutationResponse>(acceptDownResponse);
        Assert.Equal(3, afterAcceptDown.Order.CurrentPrice);
        Assert.Equal(7, afterAcceptDown.Wallet.AvailableBalance);
        Assert.Equal(3, afterAcceptDown.Wallet.EscrowedAmount);

        var accepted = await fixture.ActAsync(b, orderId, "accept", afterAcceptDown.Order.Version);
        Assert.Equal(3, accepted.Order.AcceptedPrice);
        var completed = await fixture.ActAsync(b, orderId, "complete", accepted.Order.Version);
        var confirmed = await fixture.ActAsync(a, orderId, "confirm", completed.Order.Version);
        Assert.Equal(OrderStatus.Settled, confirmed.Order.Status);
        Assert.Equal(7, confirmed.Wallet.AvailableBalance);
        Assert.Equal(0, confirmed.Wallet.EscrowedAmount);
        Assert.Equal(3, (await fixture.ReadAsync<WalletDto>(await b.Client.GetAsync("/api/wallet"))).AvailableBalance);

        var txns = await fixture.WithDbAsync(db => db.LedgerTransactions
            .Where(t => t.RefType == "ORDER" && t.RefId == orderId)
            .OrderBy(t => t.CreatedAt)
            .Select(t => t.Type)
            .ToListAsync());
        Assert.Equal([LedgerTransactionType.EscrowHold, LedgerTransactionType.EscrowAdjust, LedgerTransactionType.EscrowRelease], txns);
        Assert.True((await fixture.ReconcileAsync()).IsHealthy);
    }

    [Fact]
    public async Task Offers_CancelledWhenOrderCanceled_AndTimelineReflectsAllEvents()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "撤单还价家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        var created = await fixture.CreateOrderAsync(a, new { type = "DISLIKE_BOUNTY", title = "擦桌子", price = 10 });
        var offerResponse = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{created.Order.Id}/offers",
            new { amount = 12, reason = "桌子多", expectedVersion = created.Order.Version });
        var withOffer = await fixture.ReadAsync<OrderMutationResponse>(offerResponse);

        var canceled = await fixture.ActAsync(a, created.Order.Id, "cancel", withOffer.Order.Version);
        Assert.Equal(OrderStatus.Canceled, canceled.Order.Status);
        Assert.Equal(OfferStatus.Canceled, canceled.Order.Offers.Single().Status);
        Assert.NotNull(canceled.Order.Offers.Single().ResolvedAt);
        Assert.Equal(["CREATED", "OFFER_SUBMITTED", "CANCELED"], canceled.Order.Events.Select(e => e.EventType));
        await fixture.AssertLedgerTransactionsForOrderAsync_None(canceled.Order.Id);
    }

    [Fact]
    public async Task OrderIsolation_ListFilters_AndWalletLedgerForMember()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "隔离家庭一");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        var c = await fixture.LoginAsync();
        var d = await fixture.LoginAsync();
        var otherHousehold = await fixture.CreateHouseholdAsync(c, "隔离家庭二");
        await fixture.JoinHouseholdAsync(d, otherHousehold.Household.InviteCode);

        var bounty = await fixture.CreateOrderAsync(a, new { type = "DISLIKE_BOUNTY", title = "悬赏一", price = 5 });
        var claim = await fixture.CreateOrderAsync(a, new { type = "CLAIM", title = "讨要一", price = 2, counterpartyId = b.UserId });

        var all = await fixture.ReadAsync<OrderListResponse>(await a.Client.GetAsync("/api/orders"));
        Assert.Equal(2, all.Orders.Count);
        var claims = await fixture.ReadAsync<OrderListResponse>(await a.Client.GetAsync("/api/orders?type=CLAIM"));
        Assert.Equal(claim.Order.Id, Assert.Single(claims.Orders).Id);
        var openBounties = await fixture.ReadAsync<OrderListResponse>(await a.Client.GetAsync("/api/orders?status=OPEN&type=DISLIKE_BOUNTY"));
        Assert.Equal(bounty.Order.Id, Assert.Single(openBounties.Orders).Id);

        var cOrders = await fixture.ReadAsync<OrderListResponse>(await c.Client.GetAsync("/api/orders"));
        Assert.Empty(cOrders.Orders);
        await fixture.ReadErrorAsync(await c.Client.GetAsync($"/api/orders/{bounty.Order.Id}"), HttpStatusCode.NotFound, ErrorCodes.NotFound);
        var crossAccept = await fixture.WriteAsync(c.Client, HttpMethod.Post, $"/api/orders/{bounty.Order.Id}/accept",
            new { expectedVersion = bounty.Order.Version });
        await fixture.ReadErrorAsync(crossAccept, HttpStatusCode.NotFound, ErrorCodes.NotFound);

        var minted = await fixture.MintToAsync(publisher: a, doer: b, price: 7);
        var bLedger = await fixture.ReadAsync<LedgerResponse>(await b.Client.GetAsync("/api/wallet/ledger"));
        var entry = Assert.Single(bLedger.Items);
        Assert.Equal("MINT", entry.TransactionType);
        Assert.Equal(7, entry.Amount);
        Assert.Equal(7, bLedger.Wallet.AvailableBalance);
        Assert.Equal(0, bLedger.Wallet.EscrowedAmount);
        Assert.Equal("铸币任务", entry.OrderTitle);

        var settledDetail = await fixture.GetOrderAsync(a, minted.Order.Id);
        Assert.Equal(OrderStatus.Settled, settledDetail.Status);
        var stillOpen = await fixture.GetOrderAsync(a, bounty.Order.Id);
        Assert.Equal(OrderStatus.Open, stillOpen.Status);
    }

    [Fact]
    public async Task Notifications_ListMarkRead_PushTokenUpsert_AndCrossUserIsolation()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "通知测试家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        var created = await fixture.CreateOrderAsync(a, new { type = "DISLIKE_BOUNTY", title = "通知悬赏", price = 4 });
        var list = await fixture.ReadAsync<NotificationListResponse>(await b.Client.GetAsync("/api/notifications"));
        var notification = Assert.Single(list.Items, n => n.Payload.GetProperty("orderId").GetGuid() == created.Order.Id);
        Assert.Equal(NotificationType.OrderCreated, notification.Type);
        Assert.Null(notification.ReadAt);
        Assert.True(list.UnreadCount >= 1);

        var readResponse = await b.Client.PostAsync($"/api/notifications/{notification.Id}/read", null);
        var read = await fixture.ReadAsync<NotificationReadResponse>(readResponse);
        Assert.NotNull(read.Notification.ReadAt);
        Assert.Equal(list.UnreadCount - 1, read.UnreadCount);

        var readAgain = await fixture.ReadAsync<NotificationReadResponse>(await b.Client.PostAsync($"/api/notifications/{notification.Id}/read", null));
        Assert.Equal(read.UnreadCount, readAgain.UnreadCount);

        await fixture.ReadErrorAsync(await a.Client.PostAsync($"/api/notifications/{notification.Id}/read", null), HttpStatusCode.NotFound, ErrorCodes.NotFound);
        await fixture.ReadErrorAsync(await b.Client.PostAsync($"/api/notifications/{Guid.NewGuid()}/read", null), HttpStatusCode.NotFound, ErrorCodes.NotFound);

        var token1 = await fixture.ReadAsync<PushTokenResponse>(
            await b.Client.PostAsJsonAsync("/api/push-tokens", new { platform = "android", token = "device-token-1" }));
        var token2 = await fixture.ReadAsync<PushTokenResponse>(
            await b.Client.PostAsJsonAsync("/api/push-tokens", new { platform = "android", token = "device-token-1" }));
        Assert.Equal(token1.Id, token2.Id);

        var badPlatform = await b.Client.PostAsJsonAsync("/api/push-tokens", new { platform = "web", token = "x" });
        await fixture.ReadErrorAsync(badPlatform, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);
    }

    [Fact]
    public async Task Validation_MissingParametersAndInvalidValues_ReturnValidationError()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "校验测试家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        var zeroPrice = await fixture.WriteAsync(a.Client, HttpMethod.Post, "/api/orders", new { type = "DISLIKE_BOUNTY", title = "零币", price = 0 });
        await fixture.ReadErrorAsync(zeroPrice, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var emptyTitle = await fixture.WriteAsync(a.Client, HttpMethod.Post, "/api/orders", new { type = "DISLIKE_BOUNTY", title = " ", price = 5 });
        await fixture.ReadErrorAsync(emptyTitle, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var missingCounterparty = await fixture.WriteAsync(a.Client, HttpMethod.Post, "/api/orders", new { type = "CLAIM", title = "没对象", price = 5 });
        await fixture.ReadErrorAsync(missingCounterparty, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var selfCounterparty = await fixture.WriteAsync(a.Client, HttpMethod.Post, "/api/orders",
            new { type = "INVITE", title = "给自己", price = 5, counterpartyId = a.UserId });
        await fixture.ReadErrorAsync(selfCounterparty, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var bountyWithCounterparty = await fixture.WriteAsync(a.Client, HttpMethod.Post, "/api/orders",
            new { type = "DISLIKE_BOUNTY", title = "悬赏带对象", price = 5, counterpartyId = b.UserId });
        await fixture.ReadErrorAsync(bountyWithCounterparty, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var created = await fixture.CreateOrderAsync(a, new { type = "DISLIKE_BOUNTY", title = "还价校验", price = 5 });
        var emptyReason = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{created.Order.Id}/offers",
            new { amount = 5, reason = " ", expectedVersion = created.Order.Version });
        await fixture.ReadErrorAsync(emptyReason, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);
        var zeroOffer = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{created.Order.Id}/offers",
            new { amount = 0, reason = "零", expectedVersion = created.Order.Version });
        await fixture.ReadErrorAsync(zeroOffer, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var malformedRequest = new HttpRequestMessage(HttpMethod.Post, "/api/orders")
        {
            Content = new StringContent("{not-json", System.Text.Encoding.UTF8, "application/json"),
        };
        malformedRequest.Headers.TryAddWithoutValidation("Idempotency-Key", Guid.NewGuid().ToString());
        var malformed = await a.Client.SendAsync(malformedRequest);
        await fixture.ReadErrorAsync(malformed, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);
    }

    [Fact]
    public async Task Database_AppendOnlyTriggers_AndCheckConstraints_RejectIllegalWrites()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "触发器家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);
        var settled = await fixture.MintToAsync(publisher: a, doer: b, price: 5);

        await AssertBlockedAsync($"UPDATE ledger_entries SET amount = 0 WHERE txn_id = (SELECT id FROM ledger_transactions WHERE ref_id = '{settled.Order.Id}' LIMIT 1)");
        await AssertBlockedAsync($"DELETE FROM ledger_entries WHERE txn_id = (SELECT id FROM ledger_transactions WHERE ref_id = '{settled.Order.Id}' LIMIT 1)");
        await AssertBlockedAsync($"UPDATE ledger_transactions SET type = 'MINT' WHERE ref_id = '{settled.Order.Id}'");
        await AssertBlockedAsync($"DELETE FROM ledger_transactions WHERE ref_id = '{settled.Order.Id}'");
        await AssertBlockedAsync($"UPDATE order_events SET event_type = 'X' WHERE order_id = '{settled.Order.Id}'");
        await AssertBlockedAsync($"DELETE FROM order_events WHERE order_id = '{settled.Order.Id}'");

        var negativeBalance = await Assert.ThrowsAsync<PostgresException>(() => fixture.WithDbAsync(db =>
            db.Database.ExecuteSqlInterpolatedAsync(
                $"UPDATE accounts SET balance = -1 WHERE household_id = {household.Household.Id} AND type = 'USER' AND owner_user_id = {b.UserId}")));
        Assert.Equal(PostgresErrorCodes.CheckViolation, negativeBalance.SqlState);
    }

    private async Task AssertBlockedAsync(string sql)
    {
        var exception = await Assert.ThrowsAsync<PostgresException>(() => fixture.WithDbAsync(db => db.Database.ExecuteSqlRawAsync(sql)));
        Assert.Equal(PostgresErrorCodes.RaiseException, exception.SqlState);
    }

    private static string NormalizePath(string path)
    {
        var normalized = Regex.Replace(path, @"\{[^}]+\}", "{id}");
        return normalized.Length > 1 ? normalized.TrimEnd('/') : normalized;
    }

    private static void AssertRefsResolve(JsonElement root)
    {
        var refs = new List<string>();
        CollectRefs(root, refs);
        Assert.NotEmpty(refs);
        foreach (var reference in refs)
        {
            Assert.StartsWith("#/", reference);
            var current = root;
            foreach (var rawToken in reference[2..].Split('/'))
            {
                var token = rawToken.Replace("~1", "/").Replace("~0", "~");
                Assert.True(current.TryGetProperty(token, out var next), $"OpenAPI $ref 无法解析: {reference}");
                current = next;
            }
        }
    }

    private static void CollectRefs(JsonElement element, List<string> refs)
    {
        switch (element.ValueKind)
        {
            case JsonValueKind.Object:
                foreach (var property in element.EnumerateObject())
                {
                    if (property.Name == "$ref" && property.Value.ValueKind == JsonValueKind.String)
                    {
                        refs.Add(property.Value.GetString()!);
                    }
                    else
                    {
                        CollectRefs(property.Value, refs);
                    }
                }

                break;
            case JsonValueKind.Array:
                foreach (var item in element.EnumerateArray())
                {
                    CollectRefs(item, refs);
                }

                break;
        }
    }
}

internal static class ApiFixtureTestExtensions
{
    public static async Task AssertLedgerTransactionsForOrderAsync_None(this ApiFixture fixture, Guid orderId)
    {
        var count = await fixture.WithDbAsync(db => db.LedgerTransactions.CountAsync(t => t.RefType == "ORDER" && t.RefId == orderId));
        Assert.Equal(0, count);
    }
}