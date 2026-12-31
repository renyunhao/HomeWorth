namespace FamilyTrade.Domain.Ledger;

public enum AccountType
{
    User,
    Escrow,
    Mint,
}

public enum LedgerTransactionType
{
    Mint,
    EscrowHold,
    EscrowRelease,
    EscrowRefund,
    EscrowAdjust,
    Transfer,
    PenaltyTransfer,
}

/// <summary>一条账本分录：Amount 正数为贷方（余额增加），负数为借方（余额减少）。</summary>
public sealed record LedgerPosting(Guid AccountId, long Amount);

/// <summary>
/// 双分录账本规则：每笔交易至少两条分录、金额之和为 0；USER 和 ESCROW 账户余额不能为负；MINT 账户余额为负且绝对值等于累计铸币量。
/// </summary>
public static class LedgerService
{
    public static IReadOnlyList<LedgerPosting> Mint(long price, Guid mintAccountId, Guid doerAccountId)
    {
        EnsurePositivePrice(price);
        return [new LedgerPosting(mintAccountId, -price), new LedgerPosting(doerAccountId, price)];
    }

    public static IReadOnlyList<LedgerPosting> EscrowHold(long price, Guid creatorAccountId, Guid escrowAccountId)
    {
        EnsurePositivePrice(price);
        return [new LedgerPosting(creatorAccountId, -price), new LedgerPosting(escrowAccountId, price)];
    }

    public static IReadOnlyList<LedgerPosting> EscrowRelease(long price, Guid escrowAccountId, Guid doerAccountId)
    {
        EnsurePositivePrice(price);
        return [new LedgerPosting(escrowAccountId, -price), new LedgerPosting(doerAccountId, price)];
    }

    public static IReadOnlyList<LedgerPosting> EscrowRefund(long price, Guid escrowAccountId, Guid creatorAccountId)
    {
        EnsurePositivePrice(price);
        return [new LedgerPosting(escrowAccountId, -price), new LedgerPosting(creatorAccountId, price)];
    }

    /// <summary>托管订单改价：新价高于原价由发布方补扣差额，低于原价退回差额；价格不变时没有分录。</summary>
    public static IReadOnlyList<LedgerPosting> EscrowAdjust(long oldPrice, long newPrice, Guid creatorAccountId, Guid escrowAccountId)
    {
        if (oldPrice <= 0 || newPrice <= 0)
        {
            throw new ArgumentOutOfRangeException(nameof(newPrice), "币值必须为正整数");
        }

        var diff = newPrice - oldPrice;
        if (diff == 0)
        {
            return [];
        }

        return diff > 0
            ? [new LedgerPosting(creatorAccountId, -diff), new LedgerPosting(escrowAccountId, diff)]
            : [new LedgerPosting(escrowAccountId, diff), new LedgerPosting(creatorAccountId, -diff)];
    }

    public static IReadOnlyList<LedgerPosting> Transfer(long price, Guid payerAccountId, Guid doerAccountId)
    {
        EnsurePositivePrice(price);
        return [new LedgerPosting(payerAccountId, -price), new LedgerPosting(doerAccountId, price)];
    }

    /// <summary>雷区扣分：从对方账户扣除惩罚值并转给当事人，双方都在同一家庭内。</summary>
    public static IReadOnlyList<LedgerPosting> PenaltyTransfer(long price, Guid payerAccountId, Guid payeeAccountId)
    {
        EnsurePositivePrice(price);
        return [new LedgerPosting(payerAccountId, -price), new LedgerPosting(payeeAccountId, price)];
    }

    public static void EnsureBalanced(IReadOnlyCollection<LedgerPosting> postings)
    {
        if (postings.Count < 2)
        {
            throw new InvalidOperationException("每笔交易至少需要两条分录");
        }

        if (postings.Sum(p => p.Amount) != 0)
        {
            throw new InvalidOperationException("每笔交易的分录金额之和必须为 0");
        }
    }

    private static void EnsurePositivePrice(long price)
    {
        if (price <= 0)
        {
            throw new ArgumentOutOfRangeException(nameof(price), "币值必须为正整数");
        }
    }
}