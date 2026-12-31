using System.Net;
using System.Text.Json;
using FamilyTrade.Domain;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Domain.Rules;
using FamilyTrade.Infrastructure.Contracts;

namespace FamilyTrade.Tests.Integration;

[Collection(ApiCollection.Name)]
public sealed class RuleScenarioTests(ApiFixture fixture)
{
    [Fact]
    public async Task Rule_FullFlow_NegotiateThenWaivePayAndFourthDeductsIdempotently()
    {
        var author = await fixture.LoginAsync();
        var target = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(author);
        await fixture.JoinHouseholdAsync(target, household.Household.InviteCode);
        await fixture.MintToAsync(author, target, 100);

        const string title = "脏袜子乱扔";
        var createdResponse = await fixture.WriteAsync(author.Client, HttpMethod.Post, "/api/rules", new
        {
            targetId = target.UserId,
            title,
            description = "换下来的袜子放进脏衣篮",
            penaltyPrice = 20,
        });
        var created = await fixture.ReadAsync<RuleMutationResponse>(createdResponse);
        var rule = created.Rule;
        Assert.Equal(author.UserId, rule.AuthorId);
        Assert.Equal(target.UserId, rule.TargetId);
        Assert.Equal(20, rule.PenaltyPrice);
        Assert.Equal(0, rule.ViolationCount);
        Assert.Equal(3, rule.WaivableRemaining);
        Assert.Equal(3, rule.WaivableLimit);
        Assert.Contains("trigger", rule.AllowedActions);
        Assert.Contains("edit", rule.AllowedActions);
        Assert.Contains("deactivate", rule.AllowedActions);

        var targetNotifications = await GetNotificationsAsync(target);
        Assert.Contains(targetNotifications.Items, n =>
            n.Type == NotificationType.RuleCreated
            && n.Payload.TryGetProperty("ruleId", out var ruleId)
            && ruleId.GetGuid() == rule.Id);

        var targetDetail = await GetRuleAsync(target, rule.Id);
        Assert.Equal(["counter_offer"], targetDetail.AllowedActions);
        var targetSync = await GetSyncAsync(target);
        Assert.Contains(targetSync.Rules, r => r.Id == rule.Id && r.AllowedActions.Contains("counter_offer"));

        // 对方事先议价，当事人接受后更新惩罚值。
        var offerResponse = await fixture.WriteAsync(target.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/offers", new
        {
            amount = 12,
            reason = "零花钱不多，降一点",
            expectedVersion = rule.Version,
        });
        var offered = await fixture.ReadAsync<RuleMutationResponse>(offerResponse);
        var offer = Assert.Single(offered.Rule.Offers);
        Assert.Equal(12, offer.Amount);
        Assert.Equal(OfferStatus.Pending, offer.Status);
        Assert.Empty(offered.Rule.AllowedActions);
        Assert.Equal(rule.Version + 1, offered.Rule.Version);

        var authorNotifications = await GetNotificationsAsync(author);
        Assert.Contains(authorNotifications.Items, n => n.Type == NotificationType.RuleOffered);
        var authorDetail = await GetRuleAsync(author, rule.Id);
        Assert.Contains("accept_offer", authorDetail.AllowedActions);
        Assert.Contains("decline_offer", authorDetail.AllowedActions);
        Assert.DoesNotContain("trigger", authorDetail.AllowedActions);

        var acceptResponse = await fixture.WriteAsync(
            author.Client,
            HttpMethod.Post,
            $"/api/rule-offers/{offer.Id}/accept",
            new { expectedVersion = authorDetail.Version });
        var accepted = await fixture.ReadAsync<RuleMutationResponse>(acceptResponse);
        rule = accepted.Rule;
        Assert.Equal(12, rule.PenaltyPrice);
        Assert.Equal(OfferStatus.Accepted, Assert.Single(rule.Offers).Status);
        Assert.Contains("trigger", rule.AllowedActions);
        Assert.Equal(3, rule.Version);

        targetNotifications = await GetNotificationsAsync(target);
        Assert.Contains(targetNotifications.Items, n => n.Type == NotificationType.RuleOfferAccepted);

        // 前三次：生成待处理提醒，不立即扣分；第 1、3 次学习免除，第 2 次接受扣分。
        var targetBalanceBefore = (await GetWalletAsync(target)).AvailableBalance;
        var authorBalanceBefore = (await GetWalletAsync(author)).AvailableBalance;
        for (var sequence = 1; sequence <= 3; sequence++)
        {
            var triggered = await TriggerAsync(author, rule.Id, rule.Version);
            rule = triggered.Rule;
            var violation = rule.Violations.Single(v => v.SequenceNo == sequence);
            Assert.Equal(RuleViolationStatus.Pending, violation.Status);
            Assert.True(violation.IsWaivable);
            Assert.Equal(12, violation.PenaltyPrice);
            Assert.Equal(sequence, rule.ViolationCount);
            Assert.Equal(3 - sequence, rule.WaivableRemaining);
            Assert.Empty(rule.AllowedActions);

            var currentTargetBalance = (await GetWalletAsync(target)).AvailableBalance;
            Assert.Equal(targetBalanceBefore, currentTargetBalance);

            targetNotifications = await GetNotificationsAsync(target);
            Assert.Contains(targetNotifications.Items, n =>
                n.Type == NotificationType.RulePenaltyWarning
                && n.Payload.TryGetProperty("violationId", out var violationId)
                && violationId.GetGuid() == violation.Id);

            var targetDetailWithPending = await GetRuleAsync(target, rule.Id);
            Assert.Contains("learn", targetDetailWithPending.AllowedActions);
            Assert.Contains("pay", targetDetailWithPending.AllowedActions);
            Assert.Equal(["learn", "pay"], targetDetailWithPending.Violations.Single(v => v.Id == violation.Id).AllowedActions);

            if (sequence == 2)
            {
                var payResponse = await fixture.WriteAsync(
                    target.Client,
                    HttpMethod.Post,
                    $"/api/rule-violations/{violation.Id}/pay",
                    new { expectedVersion = violation.Version });
                var paid = await fixture.ReadAsync<RuleMutationResponse>(payResponse);
                rule = paid.Rule;
                Assert.Equal(RuleViolationStatus.Deducted, rule.Violations.Single(v => v.Id == violation.Id).Status);
                targetBalanceBefore -= 12;
                authorBalanceBefore += 12;
                Assert.Equal(targetBalanceBefore, paid.Wallet.AvailableBalance);
                Assert.Equal(authorBalanceBefore, (await GetWalletAsync(author)).AvailableBalance);
                Assert.Contains((await GetNotificationsAsync(author)).Items, n => n.Type == NotificationType.RulePenaltyDeducted);
            }
            else
            {
                var learnResponse = await fixture.WriteAsync(
                    target.Client,
                    HttpMethod.Post,
                    $"/api/rule-violations/{violation.Id}/learn",
                    new { expectedVersion = violation.Version });
                var waived = await fixture.ReadAsync<RuleMutationResponse>(learnResponse);
                rule = waived.Rule;
                Assert.Equal(RuleViolationStatus.Waived, rule.Violations.Single(v => v.Id == violation.Id).Status);
                Assert.Equal(targetBalanceBefore, waived.Wallet.AvailableBalance);
                Assert.Contains((await GetNotificationsAsync(author)).Items, n => n.Type == NotificationType.RulePenaltyWaived);
            }
        }

        Assert.Equal(targetBalanceBefore, (await GetWalletAsync(target)).AvailableBalance);
        Assert.Equal(authorBalanceBefore, (await GetWalletAsync(author)).AvailableBalance);

        // 第 4 次起必定扣除；同一幂等键重放不重复扣款。
        var fourthKey = Guid.NewGuid().ToString();
        var fourthResponse = await fixture.WriteAsync(
            author.Client,
            HttpMethod.Post,
            $"/api/rules/{rule.Id}/violations",
            new { expectedVersion = rule.Version },
            fourthKey);
        var fourth = await fixture.ReadAsync<RuleMutationResponse>(fourthResponse);
        rule = fourth.Rule;
        var fourthViolation = rule.Violations.Single(v => v.SequenceNo == 4);
        Assert.Equal(RuleViolationStatus.Deducted, fourthViolation.Status);
        Assert.False(fourthViolation.IsWaivable);
        Assert.NotNull(fourthViolation.ResolvedAt);
        Assert.Empty(fourthViolation.AllowedActions);
        Assert.Equal(4, rule.ViolationCount);
        Assert.Equal(0, rule.WaivableRemaining);
        Assert.Equal(authorBalanceBefore + 12, fourth.Wallet.AvailableBalance);
        Assert.Equal(targetBalanceBefore - 12, (await GetWalletAsync(target)).AvailableBalance);

        targetNotifications = await GetNotificationsAsync(target);
        Assert.Contains(targetNotifications.Items, n =>
            n.Type == NotificationType.RulePenaltyDeducted
            && n.Payload.TryGetProperty("violationId", out var violationId)
            && violationId.GetGuid() == fourthViolation.Id);

        var replayResponse = await fixture.WriteAsync(
            author.Client,
            HttpMethod.Post,
            $"/api/rules/{rule.Id}/violations",
            new { expectedVersion = rule.Version - 1 },
            fourthKey);
        var replay = await fixture.ReadAsync<RuleMutationResponse>(replayResponse);
        Assert.Equal(fourthViolation.Id, replay.Rule.Violations.Single(v => v.SequenceNo == 4).Id);
        Assert.Equal(targetBalanceBefore - 12, (await GetWalletAsync(target)).AvailableBalance);
        Assert.Equal(authorBalanceBefore + 12, (await GetWalletAsync(author)).AvailableBalance);

        var ledger = await fixture.ReadAsync<LedgerResponse>(await target.Client.GetAsync("/api/wallet/ledger"));
        var penaltyEntries = ledger.Items.Where(i => i.TransactionType == "PENALTY_TRANSFER").ToList();
        Assert.Equal(2, penaltyEntries.Count);
        Assert.All(penaltyEntries, e => Assert.Equal(title, e.OrderTitle));
        Assert.Contains(penaltyEntries, e => e.Amount == -12);
        Assert.All(penaltyEntries, e => Assert.Equal("RULE_VIOLATION", e.RefType));

        var report = await fixture.ReconcileAsync();
        Assert.True(report.IsHealthy);
    }

    [Fact]
    public async Task Rule_FourthDeductionWithoutBalance_RollsBackAndCanRetryWithSameKey()
    {
        var author = await fixture.LoginAsync();
        var target = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(author);
        await fixture.JoinHouseholdAsync(target, household.Household.InviteCode);

        var created = await fixture.ReadAsync<RuleMutationResponse>(
            await fixture.WriteAsync(author.Client, HttpMethod.Post, "/api/rules", new
            {
                targetId = target.UserId,
                title = "答应的事一直拖着",
                penaltyPrice = 30,
            }));
        var rule = created.Rule;

        for (var sequence = 1; sequence <= 3; sequence++)
        {
            var triggered = await TriggerAsync(author, rule.Id, rule.Version);
            rule = triggered.Rule;
            var violation = rule.Violations.Single(v => v.SequenceNo == sequence);
            var waived = await fixture.ReadAsync<RuleMutationResponse>(
                await fixture.WriteAsync(
                    target.Client,
                    HttpMethod.Post,
                    $"/api/rule-violations/{violation.Id}/learn",
                    new { expectedVersion = violation.Version }));
            rule = waived.Rule;
        }

        Assert.Equal(0, (await GetWalletAsync(target)).AvailableBalance);
        var retryKey = Guid.NewGuid().ToString();
        var failedResponse = await fixture.WriteAsync(
            author.Client,
            HttpMethod.Post,
            $"/api/rules/{rule.Id}/violations",
            new { expectedVersion = rule.Version },
            retryKey);
        var error = await fixture.ReadErrorAsync(failedResponse, HttpStatusCode.UnprocessableEntity, ErrorCodes.InsufficientBalance);
        Assert.NotNull(error.Error.Details);

        var afterFailure = await GetRuleAsync(author, rule.Id);
        Assert.Equal(3, afterFailure.ViolationCount);
        Assert.Equal(3, afterFailure.Violations.Count);
        Assert.Equal(0, afterFailure.WaivableRemaining);
        Assert.Equal(rule.Version, afterFailure.Version);

        await fixture.MintToAsync(author, target, 30);
        var successResponse = await fixture.WriteAsync(
            author.Client,
            HttpMethod.Post,
            $"/api/rules/{rule.Id}/violations",
            new { expectedVersion = rule.Version },
            retryKey);
        Assert.Equal(HttpStatusCode.Created, successResponse.StatusCode);
        var success = await fixture.ReadAsync<RuleMutationResponse>(successResponse);
        Assert.Equal(4, success.Rule.ViolationCount);
        Assert.Equal(RuleViolationStatus.Deducted, success.Rule.Violations.Single(v => v.SequenceNo == 4).Status);
        Assert.Equal(0, (await GetWalletAsync(target)).AvailableBalance);
        Assert.Equal(30, (await GetWalletAsync(author)).AvailableBalance);
        Assert.True((await fixture.ReconcileAsync()).IsHealthy);
    }

    [Fact]
    public async Task Rule_AuthorizationValidationDeclineAndDeactivate()
    {
        var author = await fixture.LoginAsync();
        var target = await fixture.LoginAsync();
        var other = await fixture.LoginAsync();
        var household = await fixture.CreateHouseholdAsync(author);
        await fixture.JoinHouseholdAsync(target, household.Household.InviteCode);
        await fixture.JoinHouseholdAsync(other, household.Household.InviteCode);

        var selfResponse = await fixture.WriteAsync(author.Client, HttpMethod.Post, "/api/rules", new
        {
            targetId = author.UserId,
            title = "对自己提要求",
            penaltyPrice = 5,
        });
        await fixture.ReadErrorAsync(selfResponse, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var outsiderResponse = await fixture.WriteAsync(author.Client, HttpMethod.Post, "/api/rules", new
        {
            targetId = Guid.NewGuid(),
            title = "陌生人",
            penaltyPrice = 5,
        });
        await fixture.ReadErrorAsync(outsiderResponse, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var zeroPriceResponse = await fixture.WriteAsync(author.Client, HttpMethod.Post, "/api/rules", new
        {
            targetId = target.UserId,
            title = "乱放遥控器",
            penaltyPrice = 0,
        });
        await fixture.ReadErrorAsync(zeroPriceResponse, HttpStatusCode.BadRequest, ErrorCodes.ValidationError);

        var created = await fixture.ReadAsync<RuleMutationResponse>(
            await fixture.WriteAsync(author.Client, HttpMethod.Post, "/api/rules", new
            {
                targetId = target.UserId,
                title = "打断别人说话",
                description = "等对方说完再回应",
                penaltyPrice = 10,
            }));
        var rule = created.Rule;

        var otherDetail = await GetRuleAsync(other, rule.Id);
        Assert.Empty(otherDetail.AllowedActions);
        var otherTrigger = await fixture.WriteAsync(other.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/violations", new { expectedVersion = rule.Version });
        await fixture.ReadErrorAsync(otherTrigger, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);
        var targetTrigger = await fixture.WriteAsync(target.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/violations", new { expectedVersion = rule.Version });
        await fixture.ReadErrorAsync(targetTrigger, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);
        var targetPatch = await fixture.WriteAsync(target.Client, HttpMethod.Patch, $"/api/rules/{rule.Id}", new { penaltyPrice = 1, expectedVersion = rule.Version });
        await fixture.ReadErrorAsync(targetPatch, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);
        var authorOffer = await fixture.WriteAsync(author.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/offers", new { amount = 5, reason = "自己议价", expectedVersion = rule.Version });
        await fixture.ReadErrorAsync(authorOffer, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);

        var wrongVersion = await fixture.WriteAsync(author.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/violations", new { expectedVersion = rule.Version + 5 });
        await fixture.ReadErrorAsync(wrongVersion, HttpStatusCode.Conflict, ErrorCodes.VersionConflict);

        var offer = await fixture.ReadAsync<RuleMutationResponse>(
            await fixture.WriteAsync(target.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/offers", new
            {
                amount = 6,
                reason = "希望降一点",
                expectedVersion = rule.Version,
            }));
        rule = offer.Rule;
        var pendingOffer = Assert.Single(rule.Offers);

        var duplicateOffer = await fixture.WriteAsync(target.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/offers", new
        {
            amount = 4,
            reason = "再试一次",
            expectedVersion = rule.Version,
        });
        await fixture.ReadErrorAsync(duplicateOffer, HttpStatusCode.Conflict, ErrorCodes.OfferPendingExists);

        var patchWhileOffer = await fixture.WriteAsync(author.Client, HttpMethod.Patch, $"/api/rules/{rule.Id}", new { title = "边议价边改", expectedVersion = rule.Version });
        await fixture.ReadErrorAsync(patchWhileOffer, HttpStatusCode.Conflict, ErrorCodes.InvalidState);
        var triggerWhileOffer = await fixture.WriteAsync(author.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/violations", new { expectedVersion = rule.Version });
        await fixture.ReadErrorAsync(triggerWhileOffer, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        var declined = await fixture.ReadAsync<RuleMutationResponse>(
            await fixture.WriteAsync(author.Client, HttpMethod.Post, $"/api/rule-offers/{pendingOffer.Id}/decline", new { expectedVersion = rule.Version }));
        rule = declined.Rule;
        Assert.Equal(10, rule.PenaltyPrice);
        Assert.Equal(OfferStatus.Declined, Assert.Single(rule.Offers).Status);
        Assert.Contains("trigger", rule.AllowedActions);

        var first = await TriggerAsync(author, rule.Id, rule.Version);
        rule = first.Rule;
        var pendingViolation = Assert.Single(rule.Violations);
        Assert.Empty(rule.AllowedActions);

        var authorWaive = await fixture.WriteAsync(author.Client, HttpMethod.Post, $"/api/rule-violations/{pendingViolation.Id}/learn", new { expectedVersion = pendingViolation.Version });
        await fixture.ReadErrorAsync(authorWaive, HttpStatusCode.Forbidden, ErrorCodes.ForbiddenActor);
        var duplicateTrigger = await fixture.WriteAsync(author.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/violations", new { expectedVersion = rule.Version });
        await fixture.ReadErrorAsync(duplicateTrigger, HttpStatusCode.Conflict, ErrorCodes.InvalidState);
        var deactivatePending = await fixture.WriteAsync(author.Client, HttpMethod.Delete, $"/api/rules/{rule.Id}");
        await fixture.ReadErrorAsync(deactivatePending, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        var waived = await fixture.ReadAsync<RuleMutationResponse>(
            await fixture.WriteAsync(target.Client, HttpMethod.Post, $"/api/rule-violations/{pendingViolation.Id}/learn", new { expectedVersion = pendingViolation.Version }));
        rule = waived.Rule;
        Assert.Equal(RuleViolationStatus.Waived, Assert.Single(rule.Violations).Status);
        var latestViolation = Assert.Single(rule.Violations);
        var duplicateLearn = await fixture.WriteAsync(target.Client, HttpMethod.Post, $"/api/rule-violations/{pendingViolation.Id}/learn", new { expectedVersion = latestViolation.Version });
        await fixture.ReadErrorAsync(duplicateLearn, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        var deactivated = await fixture.ReadAsync<RuleMutationResponse>(
            await fixture.WriteAsync(author.Client, HttpMethod.Delete, $"/api/rules/{rule.Id}"));
        Assert.False(deactivated.Rule.IsActive);
        Assert.Empty(deactivated.Rule.AllowedActions);
        var targetSync = await GetSyncAsync(target);
        Assert.DoesNotContain(targetSync.Rules, r => r.Id == rule.Id);

        var triggerInactive = await fixture.WriteAsync(author.Client, HttpMethod.Post, $"/api/rules/{rule.Id}/violations", new { expectedVersion = deactivated.Rule.Version });
        await fixture.ReadErrorAsync(triggerInactive, HttpStatusCode.Conflict, ErrorCodes.InvalidState);

        // 停用会作废待处理议价。
        var second = await fixture.ReadAsync<RuleMutationResponse>(
            await fixture.WriteAsync(author.Client, HttpMethod.Post, "/api/rules", new
            {
                targetId = target.UserId,
                title = "吃饭一直刷手机",
                penaltyPrice = 8,
            }));
        var secondOffer = await fixture.ReadAsync<RuleMutationResponse>(
            await fixture.WriteAsync(target.Client, HttpMethod.Post, $"/api/rules/{second.Rule.Id}/offers", new
            {
                amount = 4,
                reason = "意思一下",
                expectedVersion = second.Rule.Version,
            }));
        var secondDeactivated = await fixture.ReadAsync<RuleMutationResponse>(
            await fixture.WriteAsync(author.Client, HttpMethod.Delete, $"/api/rules/{second.Rule.Id}"));
        Assert.Equal(OfferStatus.Canceled, Assert.Single(secondDeactivated.Rule.Offers).Status);
        Assert.Equal(0, secondOffer.Rule.PenaltyPrice - 8);
    }

    private async Task<RuleMutationResponse> TriggerAsync(TestSession author, Guid ruleId, int expectedVersion)
    {
        var response = await fixture.WriteAsync(
            author.Client,
            HttpMethod.Post,
            $"/api/rules/{ruleId}/violations",
            new { expectedVersion });
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return await fixture.ReadAsync<RuleMutationResponse>(response);
    }

    private async Task<RuleDto> GetRuleAsync(TestSession session, Guid ruleId) =>
        await fixture.ReadAsync<RuleDto>(await session.Client.GetAsync($"/api/rules/{ruleId}"));

    private async Task<WalletDto> GetWalletAsync(TestSession session) =>
        await fixture.ReadAsync<WalletDto>(await session.Client.GetAsync("/api/wallet"));

    private async Task<NotificationListResponse> GetNotificationsAsync(TestSession session) =>
        await fixture.ReadAsync<NotificationListResponse>(await session.Client.GetAsync("/api/notifications"));

    private async Task<SyncResponse> GetSyncAsync(TestSession session) =>
        await fixture.ReadAsync<SyncResponse>(await session.Client.GetAsync("/api/sync"));
}
