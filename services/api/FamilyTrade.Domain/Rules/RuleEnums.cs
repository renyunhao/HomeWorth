namespace FamilyTrade.Domain.Rules;

public enum RuleViolationStatus
{
    Pending,
    Waived,
    Deducted,
}

/// <summary>雷区 DTO 中 allowedActions 的取值。</summary>
public static class RuleAllowedAction
{
    public const string Trigger = "trigger";
    public const string CounterOffer = "counter_offer";
    public const string AcceptOffer = "accept_offer";
    public const string DeclineOffer = "decline_offer";
    public const string Learn = "learn";
    public const string Pay = "pay";
    public const string Edit = "edit";
    public const string Deactivate = "deactivate";
}

/// <summary>
/// 雷区规则：每条约定绑定一对家庭成员；前三次触发先提醒，对方可学习免除或接受扣分，第四次起直接扣除。
/// </summary>
public static class RulePolicy
{
    public const int WaivableLimit = 3;

    public static bool IsWaivable(int sequenceNo) => sequenceNo is > 0 and <= WaivableLimit;

    public static int WaivableRemaining(int violationCount) => Math.Max(0, WaivableLimit - violationCount);

    public static IReadOnlyList<string> GetAllowedActions(
        Guid authorId,
        Guid targetId,
        bool isActive,
        Guid viewerId,
        bool hasPendingOffer,
        bool hasPendingViolation)
    {
        if (!isActive)
        {
            return [];
        }

        var actions = new List<string>();
        if (viewerId == authorId)
        {
            if (hasPendingViolation)
            {
                return actions;
            }

            if (hasPendingOffer)
            {
                actions.Add(RuleAllowedAction.AcceptOffer);
                actions.Add(RuleAllowedAction.DeclineOffer);
                return actions;
            }

            actions.Add(RuleAllowedAction.Trigger);
            actions.Add(RuleAllowedAction.Edit);
            actions.Add(RuleAllowedAction.Deactivate);
            return actions;
        }

        if (viewerId == targetId)
        {
            if (hasPendingViolation)
            {
                actions.Add(RuleAllowedAction.Learn);
                actions.Add(RuleAllowedAction.Pay);
                return actions;
            }

            if (!hasPendingOffer)
            {
                actions.Add(RuleAllowedAction.CounterOffer);
            }
        }

        return actions;
    }
}
