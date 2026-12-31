using FamilyTrade.Domain;
using FamilyTrade.Domain.Orders;

namespace FamilyTrade.Tests.Domain;

public class PriceOfferServiceTests
{
    private static readonly Guid Creator = Guid.NewGuid();
    private static readonly Guid Counterparty = Guid.NewGuid();
    private static readonly Guid Other = Guid.NewGuid();

    private static OrderRuleState Order(OrderType type, OrderStatus status = OrderStatus.Open) =>
        new(Guid.NewGuid(), type, status, 20, null, Creator,
            type is OrderType.Invite ? Counterparty : type is OrderType.Claim ? Creator : null,
            type is OrderType.Invite or OrderType.Claim ? Counterparty : null);

    [Theory]
    [InlineData(OrderType.DislikeBounty)]
    [InlineData(OrderType.LikeBounty)]
    public void SubmitOffer_BountyByOtherMember_Allowed(OrderType type)
    {
        PriceOfferService.EnsureCanSubmitOffer(Order(type), Other, 30, "太低了", hasPendingOffer: false);
    }

    [Theory]
    [InlineData(OrderType.Invite)]
    [InlineData(OrderType.Claim)]
    public void SubmitOffer_InviteOrClaimByCounterparty_Allowed(OrderType type)
    {
        PriceOfferService.EnsureCanSubmitOffer(Order(type), Counterparty, 15, "价格调整", hasPendingOffer: false);
    }

    [Fact]
    public void SubmitOffer_InvalidAmount_ValidationError()
    {
        AssertError(ErrorCodes.ValidationError, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.DislikeBounty), Other, 0, "理由", false));
        AssertError(ErrorCodes.ValidationError, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.DislikeBounty), Other, -5, "理由", false));
    }

    [Fact]
    public void SubmitOffer_BlankReason_ValidationError()
    {
        AssertError(ErrorCodes.ValidationError, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.DislikeBounty), Other, 30, "  ", false));
        AssertError(ErrorCodes.ValidationError, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.DislikeBounty), Other, 30, null, false));
    }

    [Fact]
    public void SubmitOffer_NonOpen_InvalidState()
    {
        foreach (var status in new[] { OrderStatus.Accepted, OrderStatus.Completed, OrderStatus.Settled, OrderStatus.Canceled })
        {
            AssertError(ErrorCodes.InvalidState, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.DislikeBounty, status), Other, 30, "理由", false));
        }
    }

    [Fact]
    public void SubmitOffer_WrongActor_Forbidden()
    {
        AssertError(ErrorCodes.ForbiddenActor, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.DislikeBounty), Creator, 30, "理由", false));
        AssertError(ErrorCodes.ForbiddenActor, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.Invite), Creator, 30, "理由", false));
        AssertError(ErrorCodes.ForbiddenActor, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.Invite), Other, 30, "理由", false));
        AssertError(ErrorCodes.ForbiddenActor, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.Claim), Creator, 30, "理由", false));
        AssertError(ErrorCodes.ForbiddenActor, () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.Claim), Other, 30, "理由", false));
    }

    [Fact]
    public void SubmitOffer_PendingExists_OfferPendingExists()
    {
        AssertError(ErrorCodes.OfferPendingExists,
            () => PriceOfferService.EnsureCanSubmitOffer(Order(OrderType.LikeBounty), Other, 25, "理由", hasPendingOffer: true));
    }

    [Fact]
    public void ResolveOffer_CreatorPendingOpen_Allowed()
    {
        PriceOfferService.EnsureCanResolveOffer(Order(OrderType.LikeBounty), Creator, OfferStatus.Pending);
        PriceOfferService.EnsureCanResolveOffer(Order(OrderType.Claim), Creator, OfferStatus.Pending);
    }

    [Fact]
    public void ResolveOffer_NotCreator_Forbidden()
    {
        AssertError(ErrorCodes.ForbiddenActor, () => PriceOfferService.EnsureCanResolveOffer(Order(OrderType.LikeBounty), Other, OfferStatus.Pending));
        AssertError(ErrorCodes.ForbiddenActor, () => PriceOfferService.EnsureCanResolveOffer(Order(OrderType.Claim), Counterparty, OfferStatus.Pending));
    }

    [Fact]
    public void ResolveOffer_AlreadyResolved_InvalidState()
    {
        foreach (var status in new[] { OfferStatus.Accepted, OfferStatus.Declined, OfferStatus.Canceled })
        {
            AssertError(ErrorCodes.InvalidState, () => PriceOfferService.EnsureCanResolveOffer(Order(OrderType.Invite), Creator, status));
        }
    }

    [Fact]
    public void ResolveOffer_OrderNotOpen_InvalidState()
    {
        foreach (var status in new[] { OrderStatus.Accepted, OrderStatus.Completed, OrderStatus.Settled, OrderStatus.Canceled })
        {
            AssertError(ErrorCodes.InvalidState, () => PriceOfferService.EnsureCanResolveOffer(Order(OrderType.Invite, status), Creator, OfferStatus.Pending));
        }
    }

    private static void AssertError(string code, Action action)
    {
        var ex = Assert.Throws<DomainException>(action);
        Assert.Equal(code, ex.Code);
    }
}