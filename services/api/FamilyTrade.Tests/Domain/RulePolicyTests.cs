using FamilyTrade.Domain.Rules;

namespace FamilyTrade.Tests.Domain;

public sealed class RulePolicyTests
{
    private static readonly Guid AuthorId = Guid.NewGuid();
    private static readonly Guid TargetId = Guid.NewGuid();
    private static readonly Guid OtherId = Guid.NewGuid();

    [Fact]
    public void OnlyFirstThreeViolations_AreWaivable()
    {
        Assert.True(RulePolicy.IsWaivable(1));
        Assert.True(RulePolicy.IsWaivable(2));
        Assert.True(RulePolicy.IsWaivable(3));
        Assert.False(RulePolicy.IsWaivable(4));
        Assert.False(RulePolicy.IsWaivable(0));
        Assert.Equal(3, RulePolicy.WaivableRemaining(0));
        Assert.Equal(1, RulePolicy.WaivableRemaining(2));
        Assert.Equal(0, RulePolicy.WaivableRemaining(3));
        Assert.Equal(0, RulePolicy.WaivableRemaining(8));
    }

    [Fact]
    public void AuthorActions_FollowRuleState()
    {
        Assert.Equal(
            [RuleAllowedAction.Trigger, RuleAllowedAction.Edit, RuleAllowedAction.Deactivate],
            RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: true, AuthorId, hasPendingOffer: false, hasPendingViolation: false));
        Assert.Equal(
            [RuleAllowedAction.AcceptOffer, RuleAllowedAction.DeclineOffer],
            RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: true, AuthorId, hasPendingOffer: true, hasPendingViolation: false));
        Assert.Empty(RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: true, AuthorId, hasPendingOffer: false, hasPendingViolation: true));
        Assert.Empty(RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: false, AuthorId, hasPendingOffer: false, hasPendingViolation: false));
    }

    [Fact]
    public void TargetActions_FollowRuleState()
    {
        Assert.Equal(
            [RuleAllowedAction.CounterOffer],
            RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: true, TargetId, hasPendingOffer: false, hasPendingViolation: false));
        Assert.Empty(RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: true, TargetId, hasPendingOffer: true, hasPendingViolation: false));
        Assert.Equal(
            [RuleAllowedAction.Learn, RuleAllowedAction.Pay],
            RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: true, TargetId, hasPendingOffer: false, hasPendingViolation: true));
        Assert.Empty(RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: false, TargetId, hasPendingOffer: false, hasPendingViolation: false));
    }

    [Fact]
    public void OtherMembers_HaveNoActions()
    {
        Assert.Empty(RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: true, OtherId, hasPendingOffer: false, hasPendingViolation: false));
        Assert.Empty(RulePolicy.GetAllowedActions(AuthorId, TargetId, isActive: true, OtherId, hasPendingOffer: true, hasPendingViolation: true));
    }
}
