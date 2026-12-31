import 'package:family_trade/core/storage/snapshot_cache.dart';
import 'package:family_trade/core/storage/token_storage.dart';

class InMemoryTokenStore implements TokenStore {
  InMemoryTokenStore({this.refreshToken});

  String? refreshToken;

  @override
  Future<void> clear() async {
    refreshToken = null;
  }

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> writeRefreshToken(String token) async {
    refreshToken = token;
  }
}

class InMemorySnapshotCache implements SnapshotCache {
  String? json;
  int saveCount = 0;

  @override
  Future<String?> load() async => json;

  @override
  Future<void> save(String json) async {
    this.json = json;
    saveCount += 1;
  }
}

Map<String, dynamic> userJson({
  String id = 'u1',
  String nickname = '小林',
  String phoneMasked = '138****0001',
}) {
  return {
    'id': id,
    'phoneMasked': phoneMasked,
    'nickname': nickname,
    'avatarUrl': null,
    'createdAt': '2026-12-01T08:00:00Z',
  };
}

Map<String, dynamic> authJson({
  String accessToken = 'access-1',
  String refreshToken = 'refresh-1',
  Map<String, dynamic>? user,
}) {
  return {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'expiresInSeconds': 900,
    'user': user ?? userJson(),
  };
}

Map<String, dynamic> walletJson({int available = 30, int escrowed = 0}) {
  return {
    'availableBalance': available,
    'escrowedAmount': escrowed,
  };
}

Map<String, dynamic> memberJson({
  required String userId,
  required String nickname,
  String role = 'member',
  required int balance,
}) {
  return {
    'userId': userId,
    'nickname': nickname,
    'role': role,
    'balance': balance,
    'joinedAt': '2026-12-01T08:00:00Z',
  };
}

Map<String, dynamic> householdJson({
  String id = 'h1',
  String name = '幸福一家人',
  String inviteCode = 'ABCD2345',
  List<Map<String, dynamic>>? members,
}) {
  return {
    'id': id,
    'name': name,
    'inviteCode': inviteCode,
    'createdAt': '2026-12-01T08:00:00Z',
    'members': members ??
        [
          memberJson(userId: 'u1', nickname: '小林', role: 'owner', balance: 30),
          memberJson(userId: 'u2', nickname: '小周', balance: 20),
        ],
  };
}

Map<String, dynamic> templateJson({
  String id = 't1',
  String ownerId = 'u1',
  String category = 'DISLIKE',
  String title = '洗碗',
  String description = '今晚的碗筷',
  int defaultPrice = 5,
  bool isActive = true,
}) {
  return {
    'id': id,
    'ownerId': ownerId,
    'category': category,
    'title': title,
    'description': description,
    'defaultPrice': defaultPrice,
    'isActive': isActive,
    'createdAt': '2026-12-01T08:00:00Z',
    'updatedAt': '2026-12-01T08:00:00Z',
  };
}

Map<String, dynamic> offerJson({
  String id = 'offer-1',
  String orderId = 'o1',
  int roundNo = 1,
  String proposerId = 'u2',
  int amount = 4,
  String reason = '便宜一点',
  String status = 'PENDING',
  String? resolvedAt,
}) {
  return {
    'id': id,
    'orderId': orderId,
    'roundNo': roundNo,
    'proposerId': proposerId,
    'amount': amount,
    'reason': reason,
    'status': status,
    'createdAt': '2026-12-30T08:30:00Z',
    'resolvedAt': resolvedAt,
  };
}

Map<String, dynamic> orderBaseJson({
  String id = 'o1',
  String type = 'DISLIKE_BOUNTY',
  String status = 'OPEN',
  String creatorId = 'u1',
  String? doerId,
  String? counterpartyId,
  String? templateId,
  String title = '洗碗小事',
  String description = '晚饭后的碗筷',
  int currentPrice = 5,
  int? acceptedPrice,
  int version = 1,
  List<String> allowedActions = const [],
  String? acceptedAt,
  String? completedAt,
  String? settledAt,
  String? canceledAt,
}) {
  return {
    'id': id,
    'householdId': 'h1',
    'type': type,
    'status': status,
    'creatorId': creatorId,
    'doerId': doerId,
    'counterpartyId': counterpartyId,
    'templateId': templateId,
    'title': title,
    'description': description,
    'currentPrice': currentPrice,
    'acceptedPrice': acceptedPrice,
    'version': version,
    'allowedActions': allowedActions,
    'createdAt': '2026-12-30T08:00:00Z',
    'updatedAt': '2026-12-30T08:00:00Z',
    'acceptedAt': acceptedAt,
    'completedAt': completedAt,
    'settledAt': settledAt,
    'canceledAt': canceledAt,
  };
}

Map<String, dynamic> orderSummaryJson({
  String id = 'o1',
  String type = 'DISLIKE_BOUNTY',
  String status = 'OPEN',
  String creatorId = 'u1',
  String? doerId,
  String? counterpartyId,
  String? templateId,
  String title = '洗碗小事',
  String description = '晚饭后的碗筷',
  int currentPrice = 5,
  int? acceptedPrice,
  int version = 1,
  List<String> allowedActions = const [],
}) {
  return orderBaseJson(
    id: id,
    type: type,
    status: status,
    creatorId: creatorId,
    doerId: doerId,
    counterpartyId: counterpartyId,
    templateId: templateId,
    title: title,
    description: description,
    currentPrice: currentPrice,
    acceptedPrice: acceptedPrice,
    version: version,
    allowedActions: allowedActions,
  );
}

Map<String, dynamic> orderEventJson({
  String id = 'e1',
  String orderId = 'o1',
  String actorId = 'u1',
  String eventType = 'CREATED',
  Map<String, dynamic> payload = const {},
}) {
  return {
    'id': id,
    'orderId': orderId,
    'actorId': actorId,
    'eventType': eventType,
    'payload': payload,
    'createdAt': '2026-12-30T08:00:00Z',
  };
}

Map<String, dynamic> orderDetailJson({
  String id = 'o1',
  String type = 'DISLIKE_BOUNTY',
  String status = 'OPEN',
  String creatorId = 'u1',
  String? doerId,
  String? counterpartyId,
  String? templateId,
  String title = '洗碗小事',
  String description = '晚饭后的碗筷',
  int currentPrice = 5,
  int? acceptedPrice,
  int version = 1,
  List<String> allowedActions = const [],
  List<Map<String, dynamic>> offers = const [],
  List<Map<String, dynamic>>? events,
  String? acceptedAt,
  String? completedAt,
  String? settledAt,
  String? canceledAt,
}) {
  return {
    ...orderBaseJson(
      id: id,
      type: type,
      status: status,
      creatorId: creatorId,
      doerId: doerId,
      counterpartyId: counterpartyId,
      templateId: templateId,
      title: title,
      description: description,
      currentPrice: currentPrice,
      acceptedPrice: acceptedPrice,
      version: version,
      allowedActions: allowedActions,
      acceptedAt: acceptedAt,
      completedAt: completedAt,
      settledAt: settledAt,
      canceledAt: canceledAt,
    ),
    'offers': offers,
    'events': events ?? [orderEventJson(orderId: id, actorId: creatorId)],
  };
}

Map<String, dynamic> orderMutationJson({
  required Map<String, dynamic> order,
  Map<String, dynamic>? wallet,
  Map<String, dynamic>? household,
}) {
  return {
    'order': order,
    'wallet': wallet ?? walletJson(),
    'household': household ?? householdJson(),
  };
}

Map<String, dynamic> ruleOfferJson({
  String id = 'ro1',
  String ruleId = 'r1',
  int roundNo = 1,
  String proposerId = 'u2',
  int amount = 4,
  String reason = '少做一点',
  String status = 'PENDING',
  String? resolvedAt,
}) {
  return {
    'id': id,
    'ruleId': ruleId,
    'roundNo': roundNo,
    'proposerId': proposerId,
    'amount': amount,
    'reason': reason,
    'status': status,
    'createdAt': '2026-12-30T08:30:00Z',
    'resolvedAt': resolvedAt,
  };
}

Map<String, dynamic> ruleViolationJson({
  String id = 'v1',
  String ruleId = 'r1',
  int sequenceNo = 1,
  int penaltyPrice = 5,
  String status = 'PENDING',
  bool isWaivable = true,
  int version = 1,
  List<String> allowedActions = const ['learn', 'pay'],
  String? resolvedAt,
}) {
  return {
    'id': id,
    'ruleId': ruleId,
    'sequenceNo': sequenceNo,
    'penaltyPrice': penaltyPrice,
    'status': status,
    'isWaivable': isWaivable,
    'version': version,
    'allowedActions': allowedActions,
    'createdAt': '2026-12-30T08:30:00Z',
    'resolvedAt': resolvedAt,
  };
}

Map<String, dynamic> ruleDetailJson({
  String id = 'r1',
  String authorId = 'u1',
  String targetId = 'u2',
  String title = '洗完碗不擦灶台',
  String description = '灶台要保持干爽',
  int penaltyPrice = 5,
  int violationCount = 0,
  int waivableRemaining = 3,
  int waivableLimit = 3,
  int version = 1,
  bool isActive = true,
  List<String> allowedActions = const ['trigger', 'edit', 'deactivate'],
  List<Map<String, dynamic>> offers = const [],
  List<Map<String, dynamic>> violations = const [],
}) {
  return {
    'id': id,
    'householdId': 'h1',
    'authorId': authorId,
    'targetId': targetId,
    'title': title,
    'description': description,
    'penaltyPrice': penaltyPrice,
    'violationCount': violationCount,
    'waivableRemaining': waivableRemaining,
    'waivableLimit': waivableLimit,
    'version': version,
    'isActive': isActive,
    'allowedActions': allowedActions,
    'offers': offers,
    'violations': violations,
    'createdAt': '2026-12-30T08:00:00Z',
    'updatedAt': '2026-12-30T08:00:00Z',
  };
}

Map<String, dynamic> ruleSummaryJson({
  String id = 'r1',
  String authorId = 'u1',
  String targetId = 'u2',
  String title = '洗完碗不擦灶台',
  String description = '灶台要保持干爽',
  int penaltyPrice = 5,
  int violationCount = 0,
  int waivableRemaining = 3,
  int waivableLimit = 3,
  int version = 1,
  bool isActive = true,
  List<String> allowedActions = const ['trigger', 'edit', 'deactivate'],
  String? pendingOfferId,
  int? pendingOfferAmount,
  String? pendingViolationId,
  int? pendingViolationSequence,
  int? pendingViolationPrice,
}) {
  return {
    'id': id,
    'householdId': 'h1',
    'authorId': authorId,
    'targetId': targetId,
    'title': title,
    'description': description,
    'penaltyPrice': penaltyPrice,
    'violationCount': violationCount,
    'waivableRemaining': waivableRemaining,
    'waivableLimit': waivableLimit,
    'version': version,
    'isActive': isActive,
    'allowedActions': allowedActions,
    'pendingOfferId': pendingOfferId,
    'pendingOfferAmount': pendingOfferAmount,
    'pendingViolationId': pendingViolationId,
    'pendingViolationSequence': pendingViolationSequence,
    'pendingViolationPrice': pendingViolationPrice,
    'createdAt': '2026-12-30T08:00:00Z',
    'updatedAt': '2026-12-30T08:00:00Z',
  };
}

Map<String, dynamic> ruleMutationJson({
  required Map<String, dynamic> rule,
  Map<String, dynamic>? wallet,
  Map<String, dynamic>? household,
}) {
  return {
    'rule': rule,
    'wallet': wallet ?? walletJson(),
    'household': household ?? householdJson(),
  };
}

Map<String, dynamic> notificationJson({
  String id = 'n1',
  String type = 'ORDER_CREATED',
  String title = '有新订单',
  String body = '小林发布了新悬赏',
  String? orderId = 'o1',
  String? readAt,
}) {
  return {
    'id': id,
    'type': type,
    'title': title,
    'body': body,
    'payload': {
      'type': type,
      'orderId': orderId,
      'notificationId': id,
    },
    'readAt': readAt,
    'createdAt': '2026-12-30T09:00:00Z',
  };
}

Map<String, dynamic> notificationsJson({
  List<Map<String, dynamic>>? items,
  int unreadCount = 0,
}) {
  return {
    'items': items ?? const [],
    'unreadCount': unreadCount,
  };
}

Map<String, dynamic> syncJson({
  Map<String, dynamic>? user,
  Map<String, dynamic>? household,
  Map<String, dynamic>? wallet,
  List<Map<String, dynamic>> templates = const [],
  List<Map<String, dynamic>> orders = const [],
  List<Map<String, dynamic>> rules = const [],
  Map<String, dynamic>? notifications,
  bool withHousehold = true,
}) {
  return {
    'serverTimeUtc': '2026-12-30T09:00:00Z',
    'user': user ?? userJson(),
    'household': withHousehold ? (household ?? householdJson()) : null,
    'wallet': withHousehold ? (wallet ?? walletJson()) : null,
    'templates': templates,
    'orders': orders,
    'rules': rules,
    'notifications': notifications ?? notificationsJson(),
  };
}