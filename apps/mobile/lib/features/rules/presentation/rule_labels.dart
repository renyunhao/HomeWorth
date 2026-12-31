import '../../household/data/household_models.dart';
import '../data/rule_models.dart';

String ruleMemberName(HouseholdDto household, String? userId) {
  if (userId == null) {
    return '成员';
  }
  for (final member in household.members) {
    if (member.userId == userId) {
      return member.nickname;
    }
  }
  return '成员';
}

String rulePersonLabel(
  HouseholdDto household,
  String? userId,
  String currentUserId,
) {
  final name = ruleMemberName(household, userId);
  return userId == currentUserId ? '$name（我）' : name;
}

String violationStatusLabel(String status) {
  switch (status) {
    case RuleViolationStatuses.pending:
      return '待处理';
    case RuleViolationStatuses.waived:
      return '已学习免除';
    case RuleViolationStatuses.deducted:
      return '已扣除';
    default:
      return status;
  }
}

String offerStatusLabel(String status) {
  switch (status) {
    case RuleOfferStatuses.pending:
      return '议价中';
    case RuleOfferStatuses.accepted:
      return '已接受';
    case RuleOfferStatuses.declined:
      return '已拒绝';
    case RuleOfferStatuses.canceled:
      return '已取消';
    default:
      return status;
  }
}
