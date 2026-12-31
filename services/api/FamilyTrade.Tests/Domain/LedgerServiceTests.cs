using FamilyTrade.Domain.Ledger;

namespace FamilyTrade.Tests.Domain;

public class LedgerServiceTests
{
    private static readonly Guid A = Guid.NewGuid();
    private static readonly Guid B = Guid.NewGuid();
    private static readonly Guid C = Guid.NewGuid();

    [Fact]
    public void Mint_FromMintToDoer_Balanced()
    {
        var postings = LedgerService.Mint(30, A, B);
        LedgerService.EnsureBalanced(postings);
        Assert.Equal(-30, postings.Single(p => p.AccountId == A).Amount);
        Assert.Equal(30, postings.Single(p => p.AccountId == B).Amount);
    }

    [Fact]
    public void EscrowHold_Release_Refund_BalancedAndDirectional()
    {
        var hold = LedgerService.EscrowHold(15, A, C);
        LedgerService.EnsureBalanced(hold);
        Assert.Equal(-15, hold.Single(p => p.AccountId == A).Amount);
        Assert.Equal(15, hold.Single(p => p.AccountId == C).Amount);

        var release = LedgerService.EscrowRelease(15, C, B);
        LedgerService.EnsureBalanced(release);
        Assert.Equal(-15, release.Single(p => p.AccountId == C).Amount);
        Assert.Equal(15, release.Single(p => p.AccountId == B).Amount);

        var refund = LedgerService.EscrowRefund(15, C, A);
        LedgerService.EnsureBalanced(refund);
        Assert.Equal(-15, refund.Single(p => p.AccountId == C).Amount);
        Assert.Equal(15, refund.Single(p => p.AccountId == A).Amount);
    }

    [Fact]
    public void Transfer_PayerToDoer_Balanced()
    {
        var postings = LedgerService.Transfer(10, A, B);
        LedgerService.EnsureBalanced(postings);
        Assert.Equal(-10, postings.Single(p => p.AccountId == A).Amount);
        Assert.Equal(10, postings.Single(p => p.AccountId == B).Amount);
    }

    [Fact]
    public void EscrowAdjust_PriceRaised_CreatorPaysDifference()
    {
        var postings = LedgerService.EscrowAdjust(20, 30, A, C);
        LedgerService.EnsureBalanced(postings);
        Assert.Equal(-10, postings.Single(p => p.AccountId == A).Amount);
        Assert.Equal(10, postings.Single(p => p.AccountId == C).Amount);
    }

    [Fact]
    public void EscrowAdjust_PriceLowered_RefundsDifference()
    {
        var postings = LedgerService.EscrowAdjust(30, 20, A, C);
        LedgerService.EnsureBalanced(postings);
        Assert.Equal(10, postings.Single(p => p.AccountId == A).Amount);
        Assert.Equal(-10, postings.Single(p => p.AccountId == C).Amount);
    }

    [Fact]
    public void EscrowAdjust_SamePrice_NoPostings()
    {
        Assert.Empty(LedgerService.EscrowAdjust(20, 20, A, C));
    }

    [Theory]
    [InlineData(0)]
    [InlineData(-1)]
    public void Builders_NonPositivePrice_Throw(long price)
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => LedgerService.Mint(price, A, B));
        Assert.Throws<ArgumentOutOfRangeException>(() => LedgerService.EscrowHold(price, A, B));
        Assert.Throws<ArgumentOutOfRangeException>(() => LedgerService.EscrowRelease(price, A, B));
        Assert.Throws<ArgumentOutOfRangeException>(() => LedgerService.EscrowRefund(price, A, B));
        Assert.Throws<ArgumentOutOfRangeException>(() => LedgerService.Transfer(price, A, B));
        Assert.Throws<ArgumentOutOfRangeException>(() => LedgerService.EscrowAdjust(10, price, A, B));
    }

    [Fact]
    public void EnsureBalanced_UnbalancedOrSingleEntry_Throws()
    {
        Assert.Throws<InvalidOperationException>(() => LedgerService.EnsureBalanced([new LedgerPosting(A, -5), new LedgerPosting(B, 4)]));
        Assert.Throws<InvalidOperationException>(() => LedgerService.EnsureBalanced([new LedgerPosting(A, 0)]));
    }

    [Fact]
    public void SimulatedFlows_PreserveZeroSumAndEscrowEqualsPrice()
    {
        // 计划示例：A 有 30 家分（由 MINT 铸出），发布喜欢悬赏 15，B 完成，A 确认；A 再发布不喜欢悬赏 30，确认后铸币给 B。
        var mint = Guid.NewGuid();
        var escrow = Guid.NewGuid();
        var balances = new Dictionary<Guid, long> { [mint] = 0, [A] = 0, [B] = 0, [escrow] = 0 };
        void Apply(IReadOnlyList<LedgerPosting> postings)
        {
            LedgerService.EnsureBalanced(postings);
            foreach (var p in postings)
            {
                balances[p.AccountId] = balances.GetValueOrDefault(p.AccountId) + p.Amount;
            }
        }

        Apply(LedgerService.Mint(30, mint, A));
        Assert.Equal(30, balances[A]);
        Assert.Equal(-30, balances[mint]);

        Apply(LedgerService.EscrowHold(15, A, escrow));
        Assert.Equal(15, balances[A]);
        Assert.Equal(15, balances[escrow]);
        Apply(LedgerService.EscrowRelease(15, escrow, B));
        Assert.Equal(0, balances[escrow]);
        Assert.Equal(15, balances[B]);

        Apply(LedgerService.Mint(30, mint, B));
        Assert.Equal(45, balances[B]);
        Assert.Equal(-60, balances[mint]);
        Assert.Equal(0, balances.Values.Sum());
    }
}