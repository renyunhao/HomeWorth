using FamilyTrade.Domain;
using FamilyTrade.Domain.Orders;

namespace FamilyTrade.Tests.Domain;

public class OrderStateMachineTests
{
    private static readonly Guid Creator = Guid.Parse("00000000-0000-0000-0000-000000000001");
    private static readonly Guid Doer = Guid.Parse("00000000-0000-0000-0000-000000000002");
    private static readonly Guid Payer = Guid.Parse("00000000-0000-0000-0000-000000000003");
    private static readonly Guid Outsider = Guid.Parse("00000000-0000-0000-0000-000000000004");

    private static OrderRuleState Bounty(OrderType type, OrderStatus status, long price = 20) =>
        new(Guid.NewGuid(), type, status, price, status is OrderStatus.Accepted or OrderStatus.Completed or OrderStatus.Settled ? price : null,
            Creator, status is OrderStatus.Accepted or OrderStatus.Completed or OrderStatus.Settled ? Doer : null, null);

    private static OrderRuleState Invite(OrderStatus status, long price = 20) =>
        new(Guid.NewGuid(), OrderType.Invite, status, price,
            status is OrderStatus.Accepted or OrderStatus.Completed or OrderStatus.Settled ? price : null,
            Creator, Doer, Doer);

    private static OrderRuleState Claim(OrderStatus status, long price = 10) =>
        new(Guid.NewGuid(), OrderType.Claim, status, price, status == OrderStatus.Settled ? price : null,
            Creator, Creator, Payer);

    public static TheoryData<OrderType> BountyTypes => new() { OrderType.DislikeBounty, OrderType.LikeBounty };

    [Theory]
    [MemberData(nameof(BountyTypes))]
    public void Accept_Bounty_Open_OtherMember_Allowed(OrderType type)
    {
        OrderStateMachine.EnsureCanAccept(Bounty(type, OrderStatus.Open), Outsider);
        Assert.Equal(OrderStatus.Accepted, OrderStateMachine.StatusAfterAccept(type));
    }

    [Fact]
    public void Accept_Invite_Open_Invitee_Allowed()
    {
        OrderStateMachine.EnsureCanAccept(Invite(OrderStatus.Open), Doer);
        Assert.Equal(OrderStatus.Accepted, OrderStateMachine.StatusAfterAccept(OrderType.Invite));
    }

    [Fact]
    public void Accept_Claim_Open_Payer_Allowed_AndSettlesImmediately()
    {
        OrderStateMachine.EnsureCanAccept(Claim(OrderStatus.Open), Payer);
        Assert.Equal(OrderStatus.Settled, OrderStateMachine.StatusAfterAccept(OrderType.Claim));
    }

    [Theory]
    [MemberData(nameof(BountyTypes))]
    public void Accept_Bounty_Open_Creator_Forbidden(OrderType type)
    {
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanAccept(Bounty(type, OrderStatus.Open), Creator));
    }

    [Fact]
    public void Accept_Invite_Open_NonInvitee_Forbidden()
    {
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanAccept(Invite(OrderStatus.Open), Outsider));
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanAccept(Invite(OrderStatus.Open), Creator));
    }

    [Fact]
    public void Accept_Claim_Open_NonPayer_Forbidden()
    {
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanAccept(Claim(OrderStatus.Open), Outsider));
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanAccept(Claim(OrderStatus.Open), Creator));
    }

    [Theory]
    [InlineData(OrderStatus.Accepted)]
    [InlineData(OrderStatus.Completed)]
    [InlineData(OrderStatus.Settled)]
    [InlineData(OrderStatus.Canceled)]
    public void Accept_NonOpen_InvalidState(OrderStatus status)
    {
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanAccept(Bounty(OrderType.DislikeBounty, status), Doer));
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanAccept(Invite(status), Doer));
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanAccept(Claim(status), Payer));
    }

    [Theory]
    [MemberData(nameof(BountyTypes))]
    public void Complete_Bounty_Accepted_Doer_Allowed(OrderType type)
    {
        OrderStateMachine.EnsureCanComplete(Bounty(type, OrderStatus.Accepted), Doer);
    }

    [Fact]
    public void Complete_Accepted_CreatorOrOther_Forbidden()
    {
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanComplete(Invite(OrderStatus.Accepted), Creator));
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanComplete(Invite(OrderStatus.Accepted), Outsider));
    }

    [Theory]
    [InlineData(OrderStatus.Open)]
    [InlineData(OrderStatus.Completed)]
    [InlineData(OrderStatus.Settled)]
    [InlineData(OrderStatus.Canceled)]
    public void Complete_NonAccepted_InvalidState(OrderStatus status)
    {
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanComplete(Bounty(OrderType.LikeBounty, status), Doer));
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanComplete(Invite(status), Doer));
    }

    [Theory]
    [MemberData(nameof(BountyTypes))]
    public void Confirm_Completed_Creator_Allowed(OrderType type)
    {
        OrderStateMachine.EnsureCanConfirm(Bounty(type, OrderStatus.Completed), Creator);
    }

    [Fact]
    public void Confirm_Completed_NonCreator_Forbidden()
    {
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanConfirm(Bounty(OrderType.DislikeBounty, OrderStatus.Completed), Doer));
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanConfirm(Invite(OrderStatus.Completed), Outsider));
    }

    [Theory]
    [InlineData(OrderStatus.Open)]
    [InlineData(OrderStatus.Accepted)]
    [InlineData(OrderStatus.Settled)]
    [InlineData(OrderStatus.Canceled)]
    public void Confirm_NonCompleted_InvalidState(OrderStatus status)
    {
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanConfirm(Bounty(OrderType.DislikeBounty, status), Creator));
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanConfirm(Invite(status), Creator));
    }

    [Theory]
    [InlineData(OrderType.DislikeBounty)]
    [InlineData(OrderType.LikeBounty)]
    [InlineData(OrderType.Invite)]
    public void Cancel_Open_Creator_Allowed(OrderType type)
    {
        var order = type == OrderType.Invite ? Invite(OrderStatus.Open) : Bounty(type, OrderStatus.Open);
        OrderStateMachine.EnsureCanCancel(order, Creator);
    }

    [Fact]
    public void Cancel_Claim_Open_Creator_Allowed()
    {
        OrderStateMachine.EnsureCanCancel(Claim(OrderStatus.Open), Creator);
    }

    [Theory]
    [InlineData(OrderStatus.Accepted)]
    [InlineData(OrderStatus.Completed)]
    [InlineData(OrderStatus.Settled)]
    [InlineData(OrderStatus.Canceled)]
    public void Cancel_NonOpen_InvalidState(OrderStatus status)
    {
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanCancel(Bounty(OrderType.LikeBounty, status), Creator));
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanCancel(Invite(status), Creator));
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanCancel(Claim(status), Creator));
    }

    [Fact]
    public void Cancel_Open_NonCreator_Forbidden()
    {
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanCancel(Bounty(OrderType.LikeBounty, OrderStatus.Open), Outsider));
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanCancel(Invite(OrderStatus.Open), Doer));
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanCancel(Claim(OrderStatus.Open), Payer));
    }

    [Fact]
    public void Reject_InviteAndClaim_Open_Counterparty_Allowed()
    {
        OrderStateMachine.EnsureCanReject(Invite(OrderStatus.Open), Doer);
        OrderStateMachine.EnsureCanReject(Claim(OrderStatus.Open), Payer);
    }

    [Theory]
    [MemberData(nameof(BountyTypes))]
    public void Reject_Bounty_NotSupported(OrderType type)
    {
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanReject(Bounty(type, OrderStatus.Open), Outsider));
    }

    [Theory]
    [InlineData(OrderStatus.Accepted)]
    [InlineData(OrderStatus.Completed)]
    [InlineData(OrderStatus.Settled)]
    [InlineData(OrderStatus.Canceled)]
    public void Reject_NonOpen_InvalidState(OrderStatus status)
    {
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanReject(Invite(status), Doer));
        AssertError(ErrorCodes.InvalidState, () => OrderStateMachine.EnsureCanReject(Claim(status), Payer));
    }

    [Fact]
    public void Reject_WrongActor_Forbidden()
    {
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanReject(Invite(OrderStatus.Open), Creator));
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanReject(Invite(OrderStatus.Open), Outsider));
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanReject(Claim(OrderStatus.Open), Creator));
        AssertError(ErrorCodes.ForbiddenActor, () => OrderStateMachine.EnsureCanReject(Claim(OrderStatus.Open), Outsider));
    }

    [Fact]
    public void AllowedActions_Open_Creator_CanCancelAndRespondToPendingOffer()
    {
        var order = Invite(OrderStatus.Open);
        Assert.Equal(new[] { AllowedAction.Cancel }, OrderStateMachine.GetAllowedActions(order, Creator, hasPendingOffer: false));
        Assert.Equal(new[] { AllowedAction.Cancel, AllowedAction.AcceptOffer, AllowedAction.DeclineOffer },
            OrderStateMachine.GetAllowedActions(order, Creator, hasPendingOffer: true));
    }

    [Fact]
    public void AllowedActions_Open_BountyCounterparty_AcceptAndCounterOffer()
    {
        var order = Bounty(OrderType.DislikeBounty, OrderStatus.Open);
        Assert.Equal(new[] { AllowedAction.Accept, AllowedAction.CounterOffer },
            OrderStateMachine.GetAllowedActions(order, Outsider, hasPendingOffer: false));
        Assert.Equal(new[] { AllowedAction.Accept },
            OrderStateMachine.GetAllowedActions(order, Outsider, hasPendingOffer: true));
    }

    [Fact]
    public void AllowedActions_Open_InviteAndClaimCounterparty_AcceptRejectCounterOffer()
    {
        var invite = Invite(OrderStatus.Open);
        Assert.Equal(new[] { AllowedAction.Accept, AllowedAction.Reject, AllowedAction.CounterOffer },
            OrderStateMachine.GetAllowedActions(invite, Doer, hasPendingOffer: false));
        Assert.Equal(new[] { AllowedAction.Accept, AllowedAction.Reject },
            OrderStateMachine.GetAllowedActions(invite, Doer, hasPendingOffer: true));
        Assert.Empty(OrderStateMachine.GetAllowedActions(invite, Outsider, hasPendingOffer: false));

        var claim = Claim(OrderStatus.Open);
        Assert.Equal(new[] { AllowedAction.Accept, AllowedAction.Reject, AllowedAction.CounterOffer },
            OrderStateMachine.GetAllowedActions(claim, Payer, hasPendingOffer: false));
        Assert.Empty(OrderStateMachine.GetAllowedActions(claim, Outsider, hasPendingOffer: false));
    }

    [Fact]
    public void AllowedActions_Accepted_OnlyDoerCanComplete()
    {
        var order = Bounty(OrderType.LikeBounty, OrderStatus.Accepted);
        Assert.Equal(new[] { AllowedAction.Complete }, OrderStateMachine.GetAllowedActions(order, Doer, false));
        Assert.Empty(OrderStateMachine.GetAllowedActions(order, Creator, false));
        Assert.Empty(OrderStateMachine.GetAllowedActions(order, Outsider, false));
    }

    [Fact]
    public void AllowedActions_Completed_OnlyCreatorCanConfirm()
    {
        var order = Invite(OrderStatus.Completed);
        Assert.Equal(new[] { AllowedAction.Confirm }, OrderStateMachine.GetAllowedActions(order, Creator, false));
        Assert.Empty(OrderStateMachine.GetAllowedActions(order, Doer, false));
        Assert.Empty(OrderStateMachine.GetAllowedActions(order, Outsider, false));
    }

    [Theory]
    [InlineData(OrderStatus.Settled)]
    [InlineData(OrderStatus.Canceled)]
    public void AllowedActions_TerminalState_Empty(OrderStatus status)
    {
        Assert.Empty(OrderStateMachine.GetAllowedActions(Bounty(OrderType.LikeBounty, status), Creator, true));
        Assert.Empty(OrderStateMachine.GetAllowedActions(Bounty(OrderType.LikeBounty, status), Doer, true));
        Assert.Empty(OrderStateMachine.GetAllowedActions(Invite(status), Creator, true));
        Assert.Empty(OrderStateMachine.GetAllowedActions(Invite(status), Doer, true));
        Assert.Empty(OrderStateMachine.GetAllowedActions(Claim(status), Creator, true));
        Assert.Empty(OrderStateMachine.GetAllowedActions(Claim(status), Payer, true));
    }

    private static void AssertError(string code, Action action)
    {
        var ex = Assert.Throws<DomainException>(action);
        Assert.Equal(code, ex.Code);
    }
}