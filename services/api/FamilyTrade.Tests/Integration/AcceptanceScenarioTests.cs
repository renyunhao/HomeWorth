using System.Net;
using System.Net.Http.Headers;
using FamilyTrade.Domain;
using FamilyTrade.Domain.Ledger;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Infrastructure.Contracts;
using Microsoft.EntityFrameworkCore;

namespace FamilyTrade.Tests.Integration;

[Collection(ApiCollection.Name)]
public class AcceptanceScenarioTests(ApiFixture fixture)
{
    [Fact]
    public async Task Scenario1_DislikeBounty_OfferRaised_Confirmed_MintsToDoer()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var createdHousehold = await fixture.CreateHouseholdAsync(a, "场景一家庭");
        await fixture.JoinHouseholdAsync(b, createdHousehold.Household.InviteCode);

        var created = await fixture.CreateOrderAsync(a, new
        {
            type = "DISLIKE_BOUNTY",
            title = "洗碗",
            description = "今天晚饭后洗碗",
            price = 20,
        });
        Assert.Equal(OrderStatus.Open, created.Order.Status);
        Assert.Equal(20, created.Order.CurrentPrice);
        Assert.Equal(["cancel"], created.Order.AllowedActions);
        Assert.Equal(0, created.Wallet.AvailableBalance);
        Assert.Equal(0, created.Wallet.EscrowedAmount);

        var bView = await fixture.GetOrderAsync(b, created.Order.Id);
        Assert.Equal(["accept", "counter_offer"], bView.AllowedActions);

        var offerResponse = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{created.Order.Id}/offers",
            new { amount = 30, reason = "碗比较多，加价", expectedVersion = created.Order.Version });
        var afterOffer = await fixture.ReadAsync<OrderMutationResponse>(offerResponse);
        var offer = Assert.Single(afterOffer.Order.Offers);
        Assert.Equal(30, offer.Amount);
        Assert.Equal(OfferStatus.Pending, offer.Status);
        Assert.Equal(2, afterOffer.Order.Version);
        Assert.Equal(["accept"], afterOffer.Order.AllowedActions);
        var aViewWithPending = await fixture.GetOrderAsync(a, created.Order.Id);
        Assert.Equal(["cancel", "accept_offer", "decline_offer"], aViewWithPending.AllowedActions);

        var secondOffer = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/orders/{created.Order.Id}/offers",
            new { amount = 40, reason = "再加价", expectedVersion = afterOffer.Order.Version });
        await fixture.ReadErrorAsync(secondOffer, HttpStatusCode.Conflict, ErrorCodes.OfferPendingExists);

        var acceptOfferResponse = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/offers/{offer.Id}/accept",
            new { expectedVersion = afterOffer.Order.Version });
        var afterAcceptOffer = await fixture.ReadAsync<OrderMutationResponse>(acceptOfferResponse);
        Assert.Equal(30, afterAcceptOffer.Order.CurrentPrice);
        Assert.Equal(OfferStatus.Accepted, afterAcceptOffer.Order.Offers[0].Status);
        Assert.Equal(0, afterAcceptOffer.Wallet.AvailableBalance);
        Assert.Equal(0, afterAcceptOffer.Wallet.EscrowedAmount);

        var accepted = await fixture.ActAsync(b, created.Order.Id, "accept", afterAcceptOffer.Order.Version);
        Assert.Equal(OrderStatus.Accepted, accepted.Order.Status);
        Assert.Equal(30, accepted.Order.AcceptedPrice);
        Assert.Equal(b.UserId, accepted.Order.DoerId);

        var completed = await fixture.ActAsync(b, created.Order.Id, "complete", accepted.Order.Version);
        Assert.Equal(OrderStatus.Completed, completed.Order.Status);
        Assert.Empty(completed.Order.AllowedActions);
        var aCompletedView = await fixture.GetOrderAsync(a, created.Order.Id);
        Assert.Equal(["confirm"], aCompletedView.AllowedActions);

        var confirmed = await fixture.ActAsync(a, created.Order.Id, "confirm", completed.Order.Version);
        Assert.Equal(OrderStatus.Settled, confirmed.Order.Status);
        Assert.Empty(confirmed.Order.AllowedActions);
        Assert.Equal(0, confirmed.Wallet.AvailableBalance);
        Assert.Equal(30, confirmed.Household.Members.Single(m => m.UserId == b.UserId).Balance);
        Assert.Equal(
            ["CREATED", "OFFER_SUBMITTED", "OFFER_ACCEPTED", "ACCEPTED", "COMPLETED", "CONFIRMED"],
            confirmed.Order.Events.Select(e => e.EventType));

        var bLedger = await fixture.ReadAsync<LedgerResponse>(await b.Client.GetAsync("/api/wallet/ledger"));
        var entry = Assert.Single(bLedger.Items);
        Assert.Equal("MINT", entry.TransactionType);
        Assert.Equal(30, entry.Amount);
        Assert.Equal(30, entry.BalanceAfter);
        var aLedger = await fixture.ReadAsync<LedgerResponse>(await a.Client.GetAsync("/api/wallet/ledger"));
        Assert.Empty(aLedger.Items);
        await AssertLedgerTransactionsForOrderAsync(created.Order.Id, 1);
        Assert.True((await fixture.ReconcileAsync()).IsHealthy);
    }

    [Fact]
    public async Task Scenario2_LikeBounty_Cancel_RefundsEscrow()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "场景二家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        await fixture.MintToAsync(publisher: b, doer: a, price: 30);
        var walletBefore = await fixture.ReadAsync<WalletDto>(await a.Client.GetAsync("/api/wallet"));
        Assert.Equal(30, walletBefore.AvailableBalance);
        Assert.Equal(0, walletBefore.EscrowedAmount);

        var created = await fixture.CreateOrderAsync(a, new { type = "LIKE_BOUNTY", title = "喜欢：收衣服", price = 15 });
        Assert.Equal(OrderStatus.Open, created.Order.Status);
        Assert.Equal(15, created.Wallet.AvailableBalance);
        Assert.Equal(15, created.Wallet.EscrowedAmount);

        var canceled = await fixture.ActAsync(a, created.Order.Id, "cancel", created.Order.Version);
        Assert.Equal(OrderStatus.Canceled, canceled.Order.Status);
        Assert.Equal(30, canceled.Wallet.AvailableBalance);
        Assert.Equal(0, canceled.Wallet.EscrowedAmount);
        Assert.Empty(canceled.Order.AllowedActions);

        var escrowBalance = await fixture.WithDbAsync(db => db.Accounts
            .Where(acc => acc.OrderId == created.Order.Id && acc.Type == AccountType.Escrow)
            .Select(acc => acc.Balance)
            .SingleAsync());
        Assert.Equal(0, escrowBalance);

        var ledger = await fixture.ReadAsync<LedgerResponse>(await a.Client.GetAsync("/api/wallet/ledger"));
        var entries = ledger.Items.Where(i => i.RefId == created.Order.Id).OrderBy(i => i.CreatedAt).ToList();
        Assert.Equal(2, entries.Count);
        Assert.Equal("ESCROW_HOLD", entries[0].TransactionType);
        Assert.Equal(-15, entries[0].Amount);
        Assert.Equal(15, entries[0].BalanceAfter);
        Assert.Equal("ESCROW_REFUND", entries[1].TransactionType);
        Assert.Equal(15, entries[1].Amount);
        Assert.Equal(30, entries[1].BalanceAfter);
        await AssertLedgerTransactionsForOrderAsync(created.Order.Id, 2);
        Assert.True((await fixture.ReconcileAsync()).IsHealthy);
    }

    [Fact]
    public async Task Scenario3_Invite_RejectThenComplete()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "场景三家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        await fixture.MintToAsync(publisher: a, doer: b, price: 30);
        Assert.Equal(30, (await fixture.ReadAsync<WalletDto>(await b.Client.GetAsync("/api/wallet"))).AvailableBalance);

        var firstInvite = await fixture.CreateOrderAsync(b, new
        {
            type = "INVITE",
            title = "擦窗",
            price = 20,
            counterpartyId = a.UserId,
        });
        Assert.Equal(10, firstInvite.Wallet.AvailableBalance);
        Assert.Equal(20, firstInvite.Wallet.EscrowedAmount);
        Assert.Equal(a.UserId, firstInvite.Order.DoerId);

        var aView = await fixture.GetOrderAsync(a, firstInvite.Order.Id);
        Assert.Equal(["accept", "reject", "counter_offer"], aView.AllowedActions);

        var rejected = await fixture.ActAsync(a, firstInvite.Order.Id, "reject", firstInvite.Order.Version);
        Assert.Equal(OrderStatus.Canceled, rejected.Order.Status);
        Assert.Equal(30, rejected.Household.Members.Single(m => m.UserId == b.UserId).Balance);
        var bWalletAfterReject = await fixture.ReadAsync<WalletDto>(await b.Client.GetAsync("/api/wallet"));
        Assert.Equal(30, bWalletAfterReject.AvailableBalance);
        Assert.Equal(0, bWalletAfterReject.EscrowedAmount);

        var secondInvite = await fixture.CreateOrderAsync(b, new
        {
            type = "INVITE",
            title = "擦窗（重新发起）",
            price = 15,
            counterpartyId = a.UserId,
        });
        Assert.Equal(15, secondInvite.Wallet.AvailableBalance);
        Assert.Equal(15, secondInvite.Wallet.EscrowedAmount);

        var accepted = await fixture.ActAsync(a, secondInvite.Order.Id, "accept", secondInvite.Order.Version);
        Assert.Equal(OrderStatus.Accepted, accepted.Order.Status);
        Assert.Equal(15, accepted.Order.AcceptedPrice);

        var completed = await fixture.ActAsync(a, secondInvite.Order.Id, "complete", accepted.Order.Version);
        Assert.Equal(OrderStatus.Completed, completed.Order.Status);

        var confirmed = await fixture.ActAsync(b, secondInvite.Order.Id, "confirm", completed.Order.Version);
        Assert.Equal(OrderStatus.Settled, confirmed.Order.Status);
        Assert.Equal(15, confirmed.Wallet.AvailableBalance);
        Assert.Equal(0, confirmed.Wallet.EscrowedAmount);

        var aWallet = await fixture.ReadAsync<WalletDto>(await a.Client.GetAsync("/api/wallet"));
        Assert.Equal(15, aWallet.AvailableBalance);
        Assert.Equal(0, aWallet.EscrowedAmount);

        var bLedger = await fixture.ReadAsync<LedgerResponse>(await b.Client.GetAsync("/api/wallet/ledger"));
        var bInviteEntry = Assert.Single(bLedger.Items, i => i.RefId == secondInvite.Order.Id);
        Assert.Equal(-15, bInviteEntry.Amount);
        Assert.Equal("ESCROW_HOLD", bInviteEntry.TransactionType);
        var bFirstInviteEntries = bLedger.Items.Where(i => i.RefId == firstInvite.Order.Id).OrderBy(i => i.CreatedAt).ToList();
        Assert.Equal(2, bFirstInviteEntries.Count);
        Assert.Equal("ESCROW_HOLD", bFirstInviteEntries[0].TransactionType);
        Assert.Equal("ESCROW_REFUND", bFirstInviteEntries[1].TransactionType);
        Assert.Equal(20, bFirstInviteEntries[1].Amount);

        var aLedger = await fixture.ReadAsync<LedgerResponse>(await a.Client.GetAsync("/api/wallet/ledger"));
        var aEntry = Assert.Single(aLedger.Items, i => i.RefId == secondInvite.Order.Id);
        Assert.Equal("ESCROW_RELEASE", aEntry.TransactionType);
        Assert.Equal(15, aEntry.Amount);
        Assert.Equal(15, aEntry.BalanceAfter);
        Assert.True((await fixture.ReconcileAsync()).IsHealthy);
    }

    [Fact]
    public async Task Scenario4_Claim_InsufficientBalance_ThenOfferAccepted()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "场景四家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        await fixture.MintToAsync(publisher: b, doer: a, price: 3);
        Assert.Equal(3, (await fixture.ReadAsync<WalletDto>(await a.Client.GetAsync("/api/wallet"))).AvailableBalance);

        var created = await fixture.CreateOrderAsync(b, new
        {
            type = "CLAIM",
            title = "擦窗讨要",
            price = 10,
            counterpartyId = a.UserId,
        });
        Assert.Equal(OrderStatus.Open, created.Order.Status);
        Assert.Equal(b.UserId, created.Order.CreatorId);
        Assert.Equal(b.UserId, created.Order.DoerId);
        Assert.Equal(a.UserId, created.Order.CounterpartyId);
        Assert.Equal(0, created.Wallet.AvailableBalance);

        var aView = await fixture.GetOrderAsync(a, created.Order.Id);
        Assert.Equal(["accept", "reject", "counter_offer"], aView.AllowedActions);

        var failedAccept = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/orders/{created.Order.Id}/accept",
            new { expectedVersion = created.Order.Version });
        var error = await fixture.ReadErrorAsync(failedAccept, HttpStatusCode.UnprocessableEntity, ErrorCodes.InsufficientBalance);
        Assert.NotNull(error.Error.Details);

        var unchanged = await fixture.GetOrderAsync(a, created.Order.Id);
        Assert.Equal(OrderStatus.Open, unchanged.Status);
        Assert.Equal(created.Order.Version, unchanged.Version);
        var txnCount = await fixture.WithDbAsync(db => db.LedgerTransactions.CountAsync(t => t.RefId == created.Order.Id));
        Assert.Equal(0, txnCount);

        var overOffer = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/orders/{created.Order.Id}/offers",
            new { amount = 4, reason = "超出余额", expectedVersion = unchanged.Version });
        await fixture.ReadErrorAsync(overOffer, HttpStatusCode.UnprocessableEntity, ErrorCodes.InsufficientBalance);

        var offerResponse = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/orders/{created.Order.Id}/offers",
            new { amount = 3, reason = "只有 3 家分", expectedVersion = unchanged.Version });
        var afterOffer = await fixture.ReadAsync<OrderMutationResponse>(offerResponse);
        var offer = Assert.Single(afterOffer.Order.Offers);
        Assert.Equal(3, offer.Amount);
        Assert.Equal(OfferStatus.Pending, offer.Status);

        var bView = await fixture.GetOrderAsync(b, created.Order.Id);
        Assert.Contains("accept_offer", bView.AllowedActions);
        Assert.Contains("decline_offer", bView.AllowedActions);

        var resolveResponse = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/offers/{offer.Id}/accept",
            new { expectedVersion = afterOffer.Order.Version });
        var settled = await fixture.ReadAsync<OrderMutationResponse>(resolveResponse);
        Assert.Equal(OrderStatus.Settled, settled.Order.Status);
        Assert.Equal(3, settled.Order.CurrentPrice);
        Assert.Equal(3, settled.Order.AcceptedPrice);
        Assert.Equal(3, settled.Wallet.AvailableBalance);

        var aWallet = await fixture.ReadAsync<WalletDto>(await a.Client.GetAsync("/api/wallet"));
        Assert.Equal(0, aWallet.AvailableBalance);
        var aLedger = await fixture.ReadAsync<LedgerResponse>(await a.Client.GetAsync("/api/wallet/ledger"));
        var transfer = Assert.Single(aLedger.Items, i => i.RefId == created.Order.Id);
        Assert.Equal("TRANSFER", transfer.TransactionType);
        Assert.Equal(-3, transfer.Amount);
        Assert.Equal(0, transfer.BalanceAfter);
        Assert.True((await fixture.ReconcileAsync()).IsHealthy);
    }

    [Fact]
    public async Task Scenario4b_Claim_AcceptOffer_SecondBalanceCheckKeepsOrderOpenAndOfferPending()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "场景四补充家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);
        await fixture.MintToAsync(publisher: b, doer: a, price: 3);

        var claimWithOffer = await fixture.CreateOrderAsync(b, new
        {
            type = "CLAIM",
            title = "擦窗讨要",
            price = 5,
            counterpartyId = a.UserId,
        });
        var offerResponse = await fixture.WriteAsync(a.Client, HttpMethod.Post, $"/api/orders/{claimWithOffer.Order.Id}/offers",
            new { amount = 3, reason = "我只有 3 家分", expectedVersion = claimWithOffer.Order.Version });
        var afterOffer = await fixture.ReadAsync<OrderMutationResponse>(offerResponse);
        var offer = Assert.Single(afterOffer.Order.Offers);

        // A 先把 3 家分用于另一笔讨要，余额归零后再让 B 接受原还价，第二次余额校验应失败。
        var secondClaim = await fixture.CreateOrderAsync(b, new
        {
            type = "CLAIM",
            title = "倒垃圾讨要",
            price = 3,
            counterpartyId = a.UserId,
        });
        var paid = await fixture.ActAsync(a, secondClaim.Order.Id, "accept", secondClaim.Order.Version);
        Assert.Equal(OrderStatus.Settled, paid.Order.Status);
        Assert.Equal(0, (await fixture.ReadAsync<WalletDto>(await a.Client.GetAsync("/api/wallet"))).AvailableBalance);

        var failed = await fixture.WriteAsync(b.Client, HttpMethod.Post, $"/api/offers/{offer.Id}/accept",
            new { expectedVersion = afterOffer.Order.Version });
        await fixture.ReadErrorAsync(failed, HttpStatusCode.UnprocessableEntity, ErrorCodes.InsufficientBalance);

        var detail = await fixture.GetOrderAsync(b, claimWithOffer.Order.Id);
        Assert.Equal(OrderStatus.Open, detail.Status);
        Assert.Equal(afterOffer.Order.Version, detail.Version);
        Assert.Equal(OfferStatus.Pending, detail.Offers.Single().Status);
        await AssertLedgerTransactionsForOrderAsync(claimWithOffer.Order.Id, 0);
        Assert.True((await fixture.ReconcileAsync()).IsHealthy);
    }

    [Fact]
    public async Task Scenario5_ConcurrentDuplicateConfirm_WithSameIdempotencyKey_SettlesOnce()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "场景五家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);

        var created = await fixture.CreateOrderAsync(a, new { type = "DISLIKE_BOUNTY", title = "拖地", price = 20 });
        var accepted = await fixture.ActAsync(b, created.Order.Id, "accept", created.Order.Version);
        var completed = await fixture.ActAsync(b, created.Order.Id, "complete", accepted.Order.Version);

        var key = Guid.NewGuid().ToString();
        var body = new { expectedVersion = completed.Order.Version };
        var url = $"/api/orders/{created.Order.Id}/confirm";
        var firstClient = fixture.ClientFor(a.Auth);
        var secondClient = fixture.ClientFor(a.Auth);

        var responses = await Task.WhenAll(
            fixture.SendAsync(firstClient, HttpMethod.Post, url, body, key),
            fixture.SendAsync(secondClient, HttpMethod.Post, url, body, key));

        var bodies = new List<string>();
        foreach (var response in responses)
        {
            Assert.Equal(HttpStatusCode.OK, response.StatusCode);
            bodies.Add(await response.Content.ReadAsStringAsync());
        }

        Assert.Equal(bodies[0], bodies[1]);
        var final = await fixture.GetOrderAsync(a, created.Order.Id);
        Assert.Equal(OrderStatus.Settled, final.Status);
        Assert.Equal(completed.Order.Version + 1, final.Version);
        Assert.Equal(20, (await fixture.ReadAsync<WalletDto>(await b.Client.GetAsync("/api/wallet"))).AvailableBalance);
        await AssertLedgerTransactionsForOrderAsync(created.Order.Id, 1);
        var entryCount = await fixture.WithDbAsync(db => db.LedgerEntries.CountAsync(e =>
            db.LedgerTransactions.Where(t => t.RefId == created.Order.Id).Select(t => t.Id).Contains(e.TxnId)));
        Assert.Equal(2, entryCount);

        var notifications = await fixture.ReadAsync<NotificationListResponse>(await b.Client.GetAsync("/api/notifications"));
        Assert.Single(notifications.Items, n =>
            n.Type == NotificationType.OrderConfirmed && n.Payload.GetProperty("orderId").GetGuid() == created.Order.Id);
    }

    [Fact]
    public async Task Scenario6_ConcurrentCancelAndAccept_OnlyOneTransitionSucceeds()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "场景六家庭");
        await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);
        await fixture.MintToAsync(publisher: b, doer: a, price: 15);

        var created = await fixture.CreateOrderAsync(a, new { type = "LIKE_BOUNTY", title = "取快递", price = 15 });
        var version = created.Order.Version;
        var responses = await Task.WhenAll(
            fixture.SendAsync(fixture.ClientFor(a.Auth), HttpMethod.Post, $"/api/orders/{created.Order.Id}/cancel",
                new { expectedVersion = version }, Guid.NewGuid().ToString()),
            fixture.SendAsync(fixture.ClientFor(b.Auth), HttpMethod.Post, $"/api/orders/{created.Order.Id}/accept",
                new { expectedVersion = version }, Guid.NewGuid().ToString()));

        var success = Assert.Single(responses, r => r.StatusCode == HttpStatusCode.OK);
        var conflict = Assert.Single(responses, r => r.StatusCode == HttpStatusCode.Conflict);
        await fixture.ReadErrorAsync(conflict, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        var final = await fixture.GetOrderAsync(a, created.Order.Id);
        var aWallet = await fixture.ReadAsync<WalletDto>(await a.Client.GetAsync("/api/wallet"));
        if (final.Status == OrderStatus.Canceled)
        {
            Assert.Equal(15, aWallet.AvailableBalance);
            Assert.Equal(0, aWallet.EscrowedAmount);
            await AssertLedgerTransactionsForOrderAsync(created.Order.Id, 2);
        }
        else
        {
            Assert.Equal(OrderStatus.Accepted, final.Status);
            Assert.Equal(0, aWallet.AvailableBalance);
            Assert.Equal(15, aWallet.EscrowedAmount);
            await AssertLedgerTransactionsForOrderAsync(created.Order.Id, 1);
        }

        Assert.True((await fixture.ReconcileAsync()).IsHealthy);
        await fixture.EnsureSuccessAsync(success);
    }

    [Fact]
    public async Task Scenario7_MultiMemberJoin_NoMemberLimit()
    {
        var a = await fixture.LoginAsync();
        var b = await fixture.LoginAsync();
        var c = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "场景七家庭");

        var joinedB = await fixture.JoinHouseholdAsync(b, household.Household.InviteCode);
        Assert.Equal(2, joinedB.Household.Members.Count);
        var joinedC = await fixture.JoinHouseholdAsync(c, household.Household.InviteCode);
        Assert.Equal(3, joinedC.Household.Members.Count);

        var me = await fixture.ReadAsync<HouseholdDto>(await a.Client.GetAsync("/api/households/me"));
        Assert.Equal(3, me.Members.Count);
        Assert.Equal("OWNER", me.Members.Single(m => m.UserId == a.UserId).Role);
        Assert.Equal("MEMBER", me.Members.Single(m => m.UserId == b.UserId).Role);
        Assert.Equal("MEMBER", me.Members.Single(m => m.UserId == c.UserId).Role);
        Assert.All(me.Members, m => Assert.Equal(0, m.Balance));

        var secondCreate = await fixture.WriteAsync(b.Client, HttpMethod.Post, "/api/households", new { name = "第二个家庭" });
        await fixture.ReadErrorAsync(secondCreate, HttpStatusCode.Conflict, ErrorCodes.AlreadyInHousehold);

        var outsider = await fixture.LoginAsync();
        var badJoin = await fixture.WriteAsync(outsider.Client, HttpMethod.Post, "/api/households/join", new { inviteCode = "NOTEXIST" });
        await fixture.ReadErrorAsync(badJoin, HttpStatusCode.NotFound, ErrorCodes.NotFound);
    }

    [Fact]
    public async Task Scenario8_PersonalAccessToken_CreateUseRevoke()
    {
        var a = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(a, "场景八家庭");

        var createResponse = await a.Client.PostAsync(
            "/api/personal-access-tokens",
            System.Net.Http.Json.JsonContent.Create(new { name = "外部工具" }));
        var created = await fixture.ReadAsync<PatCreateResponse>(createResponse);
        Assert.StartsWith("jzlm_pat_", created.Token);
        Assert.True(created.Token.Length > 40);
        Assert.Equal(created.Token[..16], created.PersonalAccessToken.TokenPrefix);
        Assert.True(created.PersonalAccessToken.IsActive);

        var listResponse = await a.Client.GetAsync("/api/personal-access-tokens");
        var listText = await listResponse.Content.ReadAsStringAsync();
        Assert.DoesNotContain(created.Token, listText);
        var list = await fixture.ReadAsync<PatListResponse>(listResponse);
        Assert.Single(list.Items);
        Assert.Equal(created.PersonalAccessToken.Id, list.Items[0].Id);

        var patClient = fixture.NewClient();
        patClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", created.Token);

        var sync1 = await fixture.ReadAsync<SyncResponse>(await patClient.GetAsync("/api/sync"));
        Assert.Equal(a.UserId, sync1.User.Id);
        Assert.Equal(household.Household.Id, sync1.Household!.Id);

        var patOrderResponse = await fixture.WriteAsync(patClient, HttpMethod.Post, "/api/orders", new
        {
            type = "DISLIKE_BOUNTY",
            title = "用令牌发的悬赏",
            price = 5,
        });
        var patOrder = await fixture.ReadAsync<OrderMutationResponse>(patOrderResponse);
        Assert.Equal(OrderStatus.Open, patOrder.Order.Status);

        var patManage = await patClient.GetAsync("/api/personal-access-tokens");
        await fixture.ReadErrorAsync(patManage, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);

        var revokeResponse = await a.Client.DeleteAsync($"/api/personal-access-tokens/{created.PersonalAccessToken.Id}");
        var revoked = await fixture.ReadAsync<PatDto>(revokeResponse);
        Assert.False(revoked.IsActive);
        Assert.NotNull(revoked.RevokedAt);

        var syncAfterRevoke = await patClient.GetAsync("/api/sync");
        await fixture.ReadErrorAsync(syncAfterRevoke, HttpStatusCode.Unauthorized, ErrorCodes.Unauthorized);

        var appSync = await a.Client.GetAsync("/api/sync");
        await fixture.EnsureSuccessAsync(appSync);
    }

    private async Task AssertLedgerTransactionsForOrderAsync(Guid orderId, int expectedCount)
    {
        var count = await fixture.WithDbAsync(db =>
            db.LedgerTransactions.CountAsync(t => t.RefType == "ORDER" && t.RefId == orderId));
        Assert.Equal(expectedCount, count);
    }
}