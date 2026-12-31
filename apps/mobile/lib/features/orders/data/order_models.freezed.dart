// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

OfferDto _$OfferDtoFromJson(Map<String, dynamic> json) {
  return _OfferDto.fromJson(json);
}

/// @nodoc
mixin _$OfferDto {
  String get id => throw _privateConstructorUsedError;
  String get orderId => throw _privateConstructorUsedError;
  int get roundNo => throw _privateConstructorUsedError;
  String get proposerId => throw _privateConstructorUsedError;
  int get amount => throw _privateConstructorUsedError;
  String get reason => throw _privateConstructorUsedError;
  @OfferStatusConverter()
  OfferStatus get status => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get resolvedAt => throw _privateConstructorUsedError;

  /// Serializes this OfferDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OfferDtoCopyWith<OfferDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OfferDtoCopyWith<$Res> {
  factory $OfferDtoCopyWith(OfferDto value, $Res Function(OfferDto) then) =
      _$OfferDtoCopyWithImpl<$Res, OfferDto>;
  @useResult
  $Res call(
      {String id,
      String orderId,
      int roundNo,
      String proposerId,
      int amount,
      String reason,
      @OfferStatusConverter() OfferStatus status,
      DateTime createdAt,
      DateTime? resolvedAt});
}

/// @nodoc
class _$OfferDtoCopyWithImpl<$Res, $Val extends OfferDto>
    implements $OfferDtoCopyWith<$Res> {
  _$OfferDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? orderId = null,
    Object? roundNo = null,
    Object? proposerId = null,
    Object? amount = null,
    Object? reason = null,
    Object? status = null,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      orderId: null == orderId
          ? _value.orderId
          : orderId // ignore: cast_nullable_to_non_nullable
              as String,
      roundNo: null == roundNo
          ? _value.roundNo
          : roundNo // ignore: cast_nullable_to_non_nullable
              as int,
      proposerId: null == proposerId
          ? _value.proposerId
          : proposerId // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as int,
      reason: null == reason
          ? _value.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as OfferStatus,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      resolvedAt: freezed == resolvedAt
          ? _value.resolvedAt
          : resolvedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OfferDtoImplCopyWith<$Res>
    implements $OfferDtoCopyWith<$Res> {
  factory _$$OfferDtoImplCopyWith(
          _$OfferDtoImpl value, $Res Function(_$OfferDtoImpl) then) =
      __$$OfferDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String orderId,
      int roundNo,
      String proposerId,
      int amount,
      String reason,
      @OfferStatusConverter() OfferStatus status,
      DateTime createdAt,
      DateTime? resolvedAt});
}

/// @nodoc
class __$$OfferDtoImplCopyWithImpl<$Res>
    extends _$OfferDtoCopyWithImpl<$Res, _$OfferDtoImpl>
    implements _$$OfferDtoImplCopyWith<$Res> {
  __$$OfferDtoImplCopyWithImpl(
      _$OfferDtoImpl _value, $Res Function(_$OfferDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? orderId = null,
    Object? roundNo = null,
    Object? proposerId = null,
    Object? amount = null,
    Object? reason = null,
    Object? status = null,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
  }) {
    return _then(_$OfferDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      orderId: null == orderId
          ? _value.orderId
          : orderId // ignore: cast_nullable_to_non_nullable
              as String,
      roundNo: null == roundNo
          ? _value.roundNo
          : roundNo // ignore: cast_nullable_to_non_nullable
              as int,
      proposerId: null == proposerId
          ? _value.proposerId
          : proposerId // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as int,
      reason: null == reason
          ? _value.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as OfferStatus,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      resolvedAt: freezed == resolvedAt
          ? _value.resolvedAt
          : resolvedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$OfferDtoImpl implements _OfferDto {
  const _$OfferDtoImpl(
      {required this.id,
      required this.orderId,
      required this.roundNo,
      required this.proposerId,
      required this.amount,
      required this.reason,
      @OfferStatusConverter() required this.status,
      required this.createdAt,
      this.resolvedAt});

  factory _$OfferDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$OfferDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String orderId;
  @override
  final int roundNo;
  @override
  final String proposerId;
  @override
  final int amount;
  @override
  final String reason;
  @override
  @OfferStatusConverter()
  final OfferStatus status;
  @override
  final DateTime createdAt;
  @override
  final DateTime? resolvedAt;

  @override
  String toString() {
    return 'OfferDto(id: $id, orderId: $orderId, roundNo: $roundNo, proposerId: $proposerId, amount: $amount, reason: $reason, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OfferDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.orderId, orderId) || other.orderId == orderId) &&
            (identical(other.roundNo, roundNo) || other.roundNo == roundNo) &&
            (identical(other.proposerId, proposerId) ||
                other.proposerId == proposerId) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.reason, reason) || other.reason == reason) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.resolvedAt, resolvedAt) ||
                other.resolvedAt == resolvedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, orderId, roundNo, proposerId,
      amount, reason, status, createdAt, resolvedAt);

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OfferDtoImplCopyWith<_$OfferDtoImpl> get copyWith =>
      __$$OfferDtoImplCopyWithImpl<_$OfferDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OfferDtoImplToJson(
      this,
    );
  }
}

abstract class _OfferDto implements OfferDto {
  const factory _OfferDto(
      {required final String id,
      required final String orderId,
      required final int roundNo,
      required final String proposerId,
      required final int amount,
      required final String reason,
      @OfferStatusConverter() required final OfferStatus status,
      required final DateTime createdAt,
      final DateTime? resolvedAt}) = _$OfferDtoImpl;

  factory _OfferDto.fromJson(Map<String, dynamic> json) =
      _$OfferDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get orderId;
  @override
  int get roundNo;
  @override
  String get proposerId;
  @override
  int get amount;
  @override
  String get reason;
  @override
  @OfferStatusConverter()
  OfferStatus get status;
  @override
  DateTime get createdAt;
  @override
  DateTime? get resolvedAt;

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OfferDtoImplCopyWith<_$OfferDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

OrderEventDto _$OrderEventDtoFromJson(Map<String, dynamic> json) {
  return _OrderEventDto.fromJson(json);
}

/// @nodoc
mixin _$OrderEventDto {
  String get id => throw _privateConstructorUsedError;
  String get orderId => throw _privateConstructorUsedError;
  String get actorId => throw _privateConstructorUsedError;
  String get eventType => throw _privateConstructorUsedError;
  Map<String, dynamic> get payload => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this OrderEventDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of OrderEventDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderEventDtoCopyWith<OrderEventDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderEventDtoCopyWith<$Res> {
  factory $OrderEventDtoCopyWith(
          OrderEventDto value, $Res Function(OrderEventDto) then) =
      _$OrderEventDtoCopyWithImpl<$Res, OrderEventDto>;
  @useResult
  $Res call(
      {String id,
      String orderId,
      String actorId,
      String eventType,
      Map<String, dynamic> payload,
      DateTime createdAt});
}

/// @nodoc
class _$OrderEventDtoCopyWithImpl<$Res, $Val extends OrderEventDto>
    implements $OrderEventDtoCopyWith<$Res> {
  _$OrderEventDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrderEventDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? orderId = null,
    Object? actorId = null,
    Object? eventType = null,
    Object? payload = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      orderId: null == orderId
          ? _value.orderId
          : orderId // ignore: cast_nullable_to_non_nullable
              as String,
      actorId: null == actorId
          ? _value.actorId
          : actorId // ignore: cast_nullable_to_non_nullable
              as String,
      eventType: null == eventType
          ? _value.eventType
          : eventType // ignore: cast_nullable_to_non_nullable
              as String,
      payload: null == payload
          ? _value.payload
          : payload // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OrderEventDtoImplCopyWith<$Res>
    implements $OrderEventDtoCopyWith<$Res> {
  factory _$$OrderEventDtoImplCopyWith(
          _$OrderEventDtoImpl value, $Res Function(_$OrderEventDtoImpl) then) =
      __$$OrderEventDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String orderId,
      String actorId,
      String eventType,
      Map<String, dynamic> payload,
      DateTime createdAt});
}

/// @nodoc
class __$$OrderEventDtoImplCopyWithImpl<$Res>
    extends _$OrderEventDtoCopyWithImpl<$Res, _$OrderEventDtoImpl>
    implements _$$OrderEventDtoImplCopyWith<$Res> {
  __$$OrderEventDtoImplCopyWithImpl(
      _$OrderEventDtoImpl _value, $Res Function(_$OrderEventDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of OrderEventDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? orderId = null,
    Object? actorId = null,
    Object? eventType = null,
    Object? payload = null,
    Object? createdAt = null,
  }) {
    return _then(_$OrderEventDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      orderId: null == orderId
          ? _value.orderId
          : orderId // ignore: cast_nullable_to_non_nullable
              as String,
      actorId: null == actorId
          ? _value.actorId
          : actorId // ignore: cast_nullable_to_non_nullable
              as String,
      eventType: null == eventType
          ? _value.eventType
          : eventType // ignore: cast_nullable_to_non_nullable
              as String,
      payload: null == payload
          ? _value._payload
          : payload // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$OrderEventDtoImpl implements _OrderEventDto {
  const _$OrderEventDtoImpl(
      {required this.id,
      required this.orderId,
      required this.actorId,
      required this.eventType,
      final Map<String, dynamic> payload = const <String, dynamic>{},
      required this.createdAt})
      : _payload = payload;

  factory _$OrderEventDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$OrderEventDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String orderId;
  @override
  final String actorId;
  @override
  final String eventType;
  final Map<String, dynamic> _payload;
  @override
  @JsonKey()
  Map<String, dynamic> get payload {
    if (_payload is EqualUnmodifiableMapView) return _payload;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_payload);
  }

  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'OrderEventDto(id: $id, orderId: $orderId, actorId: $actorId, eventType: $eventType, payload: $payload, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderEventDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.orderId, orderId) || other.orderId == orderId) &&
            (identical(other.actorId, actorId) || other.actorId == actorId) &&
            (identical(other.eventType, eventType) ||
                other.eventType == eventType) &&
            const DeepCollectionEquality().equals(other._payload, _payload) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, orderId, actorId, eventType,
      const DeepCollectionEquality().hash(_payload), createdAt);

  /// Create a copy of OrderEventDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderEventDtoImplCopyWith<_$OrderEventDtoImpl> get copyWith =>
      __$$OrderEventDtoImplCopyWithImpl<_$OrderEventDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OrderEventDtoImplToJson(
      this,
    );
  }
}

abstract class _OrderEventDto implements OrderEventDto {
  const factory _OrderEventDto(
      {required final String id,
      required final String orderId,
      required final String actorId,
      required final String eventType,
      final Map<String, dynamic> payload,
      required final DateTime createdAt}) = _$OrderEventDtoImpl;

  factory _OrderEventDto.fromJson(Map<String, dynamic> json) =
      _$OrderEventDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get orderId;
  @override
  String get actorId;
  @override
  String get eventType;
  @override
  Map<String, dynamic> get payload;
  @override
  DateTime get createdAt;

  /// Create a copy of OrderEventDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderEventDtoImplCopyWith<_$OrderEventDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

OrderDto _$OrderDtoFromJson(Map<String, dynamic> json) {
  return _OrderDto.fromJson(json);
}

/// @nodoc
mixin _$OrderDto {
  String get id => throw _privateConstructorUsedError;
  String get householdId => throw _privateConstructorUsedError;
  @OrderTypeConverter()
  OrderType get type => throw _privateConstructorUsedError;
  @OrderStatusConverter()
  OrderStatus get status => throw _privateConstructorUsedError;
  String get creatorId => throw _privateConstructorUsedError;
  String? get doerId => throw _privateConstructorUsedError;
  String? get counterpartyId => throw _privateConstructorUsedError;
  String? get templateId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  int get currentPrice => throw _privateConstructorUsedError;
  int? get acceptedPrice => throw _privateConstructorUsedError;
  int get version => throw _privateConstructorUsedError;
  List<String> get allowedActions => throw _privateConstructorUsedError;
  List<OfferDto> get offers => throw _privateConstructorUsedError;
  List<OrderEventDto> get events => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  DateTime? get acceptedAt => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  DateTime? get settledAt => throw _privateConstructorUsedError;
  DateTime? get canceledAt => throw _privateConstructorUsedError;

  /// Serializes this OrderDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of OrderDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderDtoCopyWith<OrderDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderDtoCopyWith<$Res> {
  factory $OrderDtoCopyWith(OrderDto value, $Res Function(OrderDto) then) =
      _$OrderDtoCopyWithImpl<$Res, OrderDto>;
  @useResult
  $Res call(
      {String id,
      String householdId,
      @OrderTypeConverter() OrderType type,
      @OrderStatusConverter() OrderStatus status,
      String creatorId,
      String? doerId,
      String? counterpartyId,
      String? templateId,
      String title,
      String description,
      int currentPrice,
      int? acceptedPrice,
      int version,
      List<String> allowedActions,
      List<OfferDto> offers,
      List<OrderEventDto> events,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? acceptedAt,
      DateTime? completedAt,
      DateTime? settledAt,
      DateTime? canceledAt});
}

/// @nodoc
class _$OrderDtoCopyWithImpl<$Res, $Val extends OrderDto>
    implements $OrderDtoCopyWith<$Res> {
  _$OrderDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrderDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? type = null,
    Object? status = null,
    Object? creatorId = null,
    Object? doerId = freezed,
    Object? counterpartyId = freezed,
    Object? templateId = freezed,
    Object? title = null,
    Object? description = null,
    Object? currentPrice = null,
    Object? acceptedPrice = freezed,
    Object? version = null,
    Object? allowedActions = null,
    Object? offers = null,
    Object? events = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? acceptedAt = freezed,
    Object? completedAt = freezed,
    Object? settledAt = freezed,
    Object? canceledAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      householdId: null == householdId
          ? _value.householdId
          : householdId // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as OrderType,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as OrderStatus,
      creatorId: null == creatorId
          ? _value.creatorId
          : creatorId // ignore: cast_nullable_to_non_nullable
              as String,
      doerId: freezed == doerId
          ? _value.doerId
          : doerId // ignore: cast_nullable_to_non_nullable
              as String?,
      counterpartyId: freezed == counterpartyId
          ? _value.counterpartyId
          : counterpartyId // ignore: cast_nullable_to_non_nullable
              as String?,
      templateId: freezed == templateId
          ? _value.templateId
          : templateId // ignore: cast_nullable_to_non_nullable
              as String?,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      currentPrice: null == currentPrice
          ? _value.currentPrice
          : currentPrice // ignore: cast_nullable_to_non_nullable
              as int,
      acceptedPrice: freezed == acceptedPrice
          ? _value.acceptedPrice
          : acceptedPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      allowedActions: null == allowedActions
          ? _value.allowedActions
          : allowedActions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      offers: null == offers
          ? _value.offers
          : offers // ignore: cast_nullable_to_non_nullable
              as List<OfferDto>,
      events: null == events
          ? _value.events
          : events // ignore: cast_nullable_to_non_nullable
              as List<OrderEventDto>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      acceptedAt: freezed == acceptedAt
          ? _value.acceptedAt
          : acceptedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      settledAt: freezed == settledAt
          ? _value.settledAt
          : settledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      canceledAt: freezed == canceledAt
          ? _value.canceledAt
          : canceledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OrderDtoImplCopyWith<$Res>
    implements $OrderDtoCopyWith<$Res> {
  factory _$$OrderDtoImplCopyWith(
          _$OrderDtoImpl value, $Res Function(_$OrderDtoImpl) then) =
      __$$OrderDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String householdId,
      @OrderTypeConverter() OrderType type,
      @OrderStatusConverter() OrderStatus status,
      String creatorId,
      String? doerId,
      String? counterpartyId,
      String? templateId,
      String title,
      String description,
      int currentPrice,
      int? acceptedPrice,
      int version,
      List<String> allowedActions,
      List<OfferDto> offers,
      List<OrderEventDto> events,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? acceptedAt,
      DateTime? completedAt,
      DateTime? settledAt,
      DateTime? canceledAt});
}

/// @nodoc
class __$$OrderDtoImplCopyWithImpl<$Res>
    extends _$OrderDtoCopyWithImpl<$Res, _$OrderDtoImpl>
    implements _$$OrderDtoImplCopyWith<$Res> {
  __$$OrderDtoImplCopyWithImpl(
      _$OrderDtoImpl _value, $Res Function(_$OrderDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of OrderDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? type = null,
    Object? status = null,
    Object? creatorId = null,
    Object? doerId = freezed,
    Object? counterpartyId = freezed,
    Object? templateId = freezed,
    Object? title = null,
    Object? description = null,
    Object? currentPrice = null,
    Object? acceptedPrice = freezed,
    Object? version = null,
    Object? allowedActions = null,
    Object? offers = null,
    Object? events = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? acceptedAt = freezed,
    Object? completedAt = freezed,
    Object? settledAt = freezed,
    Object? canceledAt = freezed,
  }) {
    return _then(_$OrderDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      householdId: null == householdId
          ? _value.householdId
          : householdId // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as OrderType,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as OrderStatus,
      creatorId: null == creatorId
          ? _value.creatorId
          : creatorId // ignore: cast_nullable_to_non_nullable
              as String,
      doerId: freezed == doerId
          ? _value.doerId
          : doerId // ignore: cast_nullable_to_non_nullable
              as String?,
      counterpartyId: freezed == counterpartyId
          ? _value.counterpartyId
          : counterpartyId // ignore: cast_nullable_to_non_nullable
              as String?,
      templateId: freezed == templateId
          ? _value.templateId
          : templateId // ignore: cast_nullable_to_non_nullable
              as String?,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      currentPrice: null == currentPrice
          ? _value.currentPrice
          : currentPrice // ignore: cast_nullable_to_non_nullable
              as int,
      acceptedPrice: freezed == acceptedPrice
          ? _value.acceptedPrice
          : acceptedPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      allowedActions: null == allowedActions
          ? _value._allowedActions
          : allowedActions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      offers: null == offers
          ? _value._offers
          : offers // ignore: cast_nullable_to_non_nullable
              as List<OfferDto>,
      events: null == events
          ? _value._events
          : events // ignore: cast_nullable_to_non_nullable
              as List<OrderEventDto>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      acceptedAt: freezed == acceptedAt
          ? _value.acceptedAt
          : acceptedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      settledAt: freezed == settledAt
          ? _value.settledAt
          : settledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      canceledAt: freezed == canceledAt
          ? _value.canceledAt
          : canceledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$OrderDtoImpl implements _OrderDto {
  const _$OrderDtoImpl(
      {required this.id,
      required this.householdId,
      @OrderTypeConverter() required this.type,
      @OrderStatusConverter() required this.status,
      required this.creatorId,
      this.doerId,
      this.counterpartyId,
      this.templateId,
      required this.title,
      required this.description,
      required this.currentPrice,
      this.acceptedPrice,
      required this.version,
      final List<String> allowedActions = const <String>[],
      final List<OfferDto> offers = const <OfferDto>[],
      final List<OrderEventDto> events = const <OrderEventDto>[],
      required this.createdAt,
      required this.updatedAt,
      this.acceptedAt,
      this.completedAt,
      this.settledAt,
      this.canceledAt})
      : _allowedActions = allowedActions,
        _offers = offers,
        _events = events;

  factory _$OrderDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$OrderDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String householdId;
  @override
  @OrderTypeConverter()
  final OrderType type;
  @override
  @OrderStatusConverter()
  final OrderStatus status;
  @override
  final String creatorId;
  @override
  final String? doerId;
  @override
  final String? counterpartyId;
  @override
  final String? templateId;
  @override
  final String title;
  @override
  final String description;
  @override
  final int currentPrice;
  @override
  final int? acceptedPrice;
  @override
  final int version;
  final List<String> _allowedActions;
  @override
  @JsonKey()
  List<String> get allowedActions {
    if (_allowedActions is EqualUnmodifiableListView) return _allowedActions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allowedActions);
  }

  final List<OfferDto> _offers;
  @override
  @JsonKey()
  List<OfferDto> get offers {
    if (_offers is EqualUnmodifiableListView) return _offers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_offers);
  }

  final List<OrderEventDto> _events;
  @override
  @JsonKey()
  List<OrderEventDto> get events {
    if (_events is EqualUnmodifiableListView) return _events;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_events);
  }

  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? acceptedAt;
  @override
  final DateTime? completedAt;
  @override
  final DateTime? settledAt;
  @override
  final DateTime? canceledAt;

  @override
  String toString() {
    return 'OrderDto(id: $id, householdId: $householdId, type: $type, status: $status, creatorId: $creatorId, doerId: $doerId, counterpartyId: $counterpartyId, templateId: $templateId, title: $title, description: $description, currentPrice: $currentPrice, acceptedPrice: $acceptedPrice, version: $version, allowedActions: $allowedActions, offers: $offers, events: $events, createdAt: $createdAt, updatedAt: $updatedAt, acceptedAt: $acceptedAt, completedAt: $completedAt, settledAt: $settledAt, canceledAt: $canceledAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.householdId, householdId) ||
                other.householdId == householdId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.creatorId, creatorId) ||
                other.creatorId == creatorId) &&
            (identical(other.doerId, doerId) || other.doerId == doerId) &&
            (identical(other.counterpartyId, counterpartyId) ||
                other.counterpartyId == counterpartyId) &&
            (identical(other.templateId, templateId) ||
                other.templateId == templateId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.currentPrice, currentPrice) ||
                other.currentPrice == currentPrice) &&
            (identical(other.acceptedPrice, acceptedPrice) ||
                other.acceptedPrice == acceptedPrice) &&
            (identical(other.version, version) || other.version == version) &&
            const DeepCollectionEquality()
                .equals(other._allowedActions, _allowedActions) &&
            const DeepCollectionEquality().equals(other._offers, _offers) &&
            const DeepCollectionEquality().equals(other._events, _events) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.acceptedAt, acceptedAt) ||
                other.acceptedAt == acceptedAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.settledAt, settledAt) ||
                other.settledAt == settledAt) &&
            (identical(other.canceledAt, canceledAt) ||
                other.canceledAt == canceledAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        householdId,
        type,
        status,
        creatorId,
        doerId,
        counterpartyId,
        templateId,
        title,
        description,
        currentPrice,
        acceptedPrice,
        version,
        const DeepCollectionEquality().hash(_allowedActions),
        const DeepCollectionEquality().hash(_offers),
        const DeepCollectionEquality().hash(_events),
        createdAt,
        updatedAt,
        acceptedAt,
        completedAt,
        settledAt,
        canceledAt
      ]);

  /// Create a copy of OrderDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderDtoImplCopyWith<_$OrderDtoImpl> get copyWith =>
      __$$OrderDtoImplCopyWithImpl<_$OrderDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OrderDtoImplToJson(
      this,
    );
  }
}

abstract class _OrderDto implements OrderDto {
  const factory _OrderDto(
      {required final String id,
      required final String householdId,
      @OrderTypeConverter() required final OrderType type,
      @OrderStatusConverter() required final OrderStatus status,
      required final String creatorId,
      final String? doerId,
      final String? counterpartyId,
      final String? templateId,
      required final String title,
      required final String description,
      required final int currentPrice,
      final int? acceptedPrice,
      required final int version,
      final List<String> allowedActions,
      final List<OfferDto> offers,
      final List<OrderEventDto> events,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final DateTime? acceptedAt,
      final DateTime? completedAt,
      final DateTime? settledAt,
      final DateTime? canceledAt}) = _$OrderDtoImpl;

  factory _OrderDto.fromJson(Map<String, dynamic> json) =
      _$OrderDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get householdId;
  @override
  @OrderTypeConverter()
  OrderType get type;
  @override
  @OrderStatusConverter()
  OrderStatus get status;
  @override
  String get creatorId;
  @override
  String? get doerId;
  @override
  String? get counterpartyId;
  @override
  String? get templateId;
  @override
  String get title;
  @override
  String get description;
  @override
  int get currentPrice;
  @override
  int? get acceptedPrice;
  @override
  int get version;
  @override
  List<String> get allowedActions;
  @override
  List<OfferDto> get offers;
  @override
  List<OrderEventDto> get events;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  DateTime? get acceptedAt;
  @override
  DateTime? get completedAt;
  @override
  DateTime? get settledAt;
  @override
  DateTime? get canceledAt;

  /// Create a copy of OrderDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderDtoImplCopyWith<_$OrderDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

OrderSummaryDto _$OrderSummaryDtoFromJson(Map<String, dynamic> json) {
  return _OrderSummaryDto.fromJson(json);
}

/// @nodoc
mixin _$OrderSummaryDto {
  String get id => throw _privateConstructorUsedError;
  String get householdId => throw _privateConstructorUsedError;
  @OrderTypeConverter()
  OrderType get type => throw _privateConstructorUsedError;
  @OrderStatusConverter()
  OrderStatus get status => throw _privateConstructorUsedError;
  String get creatorId => throw _privateConstructorUsedError;
  String? get doerId => throw _privateConstructorUsedError;
  String? get counterpartyId => throw _privateConstructorUsedError;
  String? get templateId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  int get currentPrice => throw _privateConstructorUsedError;
  int? get acceptedPrice => throw _privateConstructorUsedError;
  int get version => throw _privateConstructorUsedError;
  List<String> get allowedActions => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  DateTime? get acceptedAt => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  DateTime? get settledAt => throw _privateConstructorUsedError;
  DateTime? get canceledAt => throw _privateConstructorUsedError;

  /// Serializes this OrderSummaryDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of OrderSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderSummaryDtoCopyWith<OrderSummaryDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderSummaryDtoCopyWith<$Res> {
  factory $OrderSummaryDtoCopyWith(
          OrderSummaryDto value, $Res Function(OrderSummaryDto) then) =
      _$OrderSummaryDtoCopyWithImpl<$Res, OrderSummaryDto>;
  @useResult
  $Res call(
      {String id,
      String householdId,
      @OrderTypeConverter() OrderType type,
      @OrderStatusConverter() OrderStatus status,
      String creatorId,
      String? doerId,
      String? counterpartyId,
      String? templateId,
      String title,
      String description,
      int currentPrice,
      int? acceptedPrice,
      int version,
      List<String> allowedActions,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? acceptedAt,
      DateTime? completedAt,
      DateTime? settledAt,
      DateTime? canceledAt});
}

/// @nodoc
class _$OrderSummaryDtoCopyWithImpl<$Res, $Val extends OrderSummaryDto>
    implements $OrderSummaryDtoCopyWith<$Res> {
  _$OrderSummaryDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrderSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? type = null,
    Object? status = null,
    Object? creatorId = null,
    Object? doerId = freezed,
    Object? counterpartyId = freezed,
    Object? templateId = freezed,
    Object? title = null,
    Object? description = null,
    Object? currentPrice = null,
    Object? acceptedPrice = freezed,
    Object? version = null,
    Object? allowedActions = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? acceptedAt = freezed,
    Object? completedAt = freezed,
    Object? settledAt = freezed,
    Object? canceledAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      householdId: null == householdId
          ? _value.householdId
          : householdId // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as OrderType,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as OrderStatus,
      creatorId: null == creatorId
          ? _value.creatorId
          : creatorId // ignore: cast_nullable_to_non_nullable
              as String,
      doerId: freezed == doerId
          ? _value.doerId
          : doerId // ignore: cast_nullable_to_non_nullable
              as String?,
      counterpartyId: freezed == counterpartyId
          ? _value.counterpartyId
          : counterpartyId // ignore: cast_nullable_to_non_nullable
              as String?,
      templateId: freezed == templateId
          ? _value.templateId
          : templateId // ignore: cast_nullable_to_non_nullable
              as String?,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      currentPrice: null == currentPrice
          ? _value.currentPrice
          : currentPrice // ignore: cast_nullable_to_non_nullable
              as int,
      acceptedPrice: freezed == acceptedPrice
          ? _value.acceptedPrice
          : acceptedPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      allowedActions: null == allowedActions
          ? _value.allowedActions
          : allowedActions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      acceptedAt: freezed == acceptedAt
          ? _value.acceptedAt
          : acceptedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      settledAt: freezed == settledAt
          ? _value.settledAt
          : settledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      canceledAt: freezed == canceledAt
          ? _value.canceledAt
          : canceledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OrderSummaryDtoImplCopyWith<$Res>
    implements $OrderSummaryDtoCopyWith<$Res> {
  factory _$$OrderSummaryDtoImplCopyWith(_$OrderSummaryDtoImpl value,
          $Res Function(_$OrderSummaryDtoImpl) then) =
      __$$OrderSummaryDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String householdId,
      @OrderTypeConverter() OrderType type,
      @OrderStatusConverter() OrderStatus status,
      String creatorId,
      String? doerId,
      String? counterpartyId,
      String? templateId,
      String title,
      String description,
      int currentPrice,
      int? acceptedPrice,
      int version,
      List<String> allowedActions,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? acceptedAt,
      DateTime? completedAt,
      DateTime? settledAt,
      DateTime? canceledAt});
}

/// @nodoc
class __$$OrderSummaryDtoImplCopyWithImpl<$Res>
    extends _$OrderSummaryDtoCopyWithImpl<$Res, _$OrderSummaryDtoImpl>
    implements _$$OrderSummaryDtoImplCopyWith<$Res> {
  __$$OrderSummaryDtoImplCopyWithImpl(
      _$OrderSummaryDtoImpl _value, $Res Function(_$OrderSummaryDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of OrderSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? type = null,
    Object? status = null,
    Object? creatorId = null,
    Object? doerId = freezed,
    Object? counterpartyId = freezed,
    Object? templateId = freezed,
    Object? title = null,
    Object? description = null,
    Object? currentPrice = null,
    Object? acceptedPrice = freezed,
    Object? version = null,
    Object? allowedActions = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? acceptedAt = freezed,
    Object? completedAt = freezed,
    Object? settledAt = freezed,
    Object? canceledAt = freezed,
  }) {
    return _then(_$OrderSummaryDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      householdId: null == householdId
          ? _value.householdId
          : householdId // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as OrderType,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as OrderStatus,
      creatorId: null == creatorId
          ? _value.creatorId
          : creatorId // ignore: cast_nullable_to_non_nullable
              as String,
      doerId: freezed == doerId
          ? _value.doerId
          : doerId // ignore: cast_nullable_to_non_nullable
              as String?,
      counterpartyId: freezed == counterpartyId
          ? _value.counterpartyId
          : counterpartyId // ignore: cast_nullable_to_non_nullable
              as String?,
      templateId: freezed == templateId
          ? _value.templateId
          : templateId // ignore: cast_nullable_to_non_nullable
              as String?,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      currentPrice: null == currentPrice
          ? _value.currentPrice
          : currentPrice // ignore: cast_nullable_to_non_nullable
              as int,
      acceptedPrice: freezed == acceptedPrice
          ? _value.acceptedPrice
          : acceptedPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      allowedActions: null == allowedActions
          ? _value._allowedActions
          : allowedActions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      acceptedAt: freezed == acceptedAt
          ? _value.acceptedAt
          : acceptedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      settledAt: freezed == settledAt
          ? _value.settledAt
          : settledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      canceledAt: freezed == canceledAt
          ? _value.canceledAt
          : canceledAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$OrderSummaryDtoImpl implements _OrderSummaryDto {
  const _$OrderSummaryDtoImpl(
      {required this.id,
      required this.householdId,
      @OrderTypeConverter() required this.type,
      @OrderStatusConverter() required this.status,
      required this.creatorId,
      this.doerId,
      this.counterpartyId,
      this.templateId,
      required this.title,
      required this.description,
      required this.currentPrice,
      this.acceptedPrice,
      required this.version,
      final List<String> allowedActions = const <String>[],
      required this.createdAt,
      required this.updatedAt,
      this.acceptedAt,
      this.completedAt,
      this.settledAt,
      this.canceledAt})
      : _allowedActions = allowedActions;

  factory _$OrderSummaryDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$OrderSummaryDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String householdId;
  @override
  @OrderTypeConverter()
  final OrderType type;
  @override
  @OrderStatusConverter()
  final OrderStatus status;
  @override
  final String creatorId;
  @override
  final String? doerId;
  @override
  final String? counterpartyId;
  @override
  final String? templateId;
  @override
  final String title;
  @override
  final String description;
  @override
  final int currentPrice;
  @override
  final int? acceptedPrice;
  @override
  final int version;
  final List<String> _allowedActions;
  @override
  @JsonKey()
  List<String> get allowedActions {
    if (_allowedActions is EqualUnmodifiableListView) return _allowedActions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allowedActions);
  }

  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? acceptedAt;
  @override
  final DateTime? completedAt;
  @override
  final DateTime? settledAt;
  @override
  final DateTime? canceledAt;

  @override
  String toString() {
    return 'OrderSummaryDto(id: $id, householdId: $householdId, type: $type, status: $status, creatorId: $creatorId, doerId: $doerId, counterpartyId: $counterpartyId, templateId: $templateId, title: $title, description: $description, currentPrice: $currentPrice, acceptedPrice: $acceptedPrice, version: $version, allowedActions: $allowedActions, createdAt: $createdAt, updatedAt: $updatedAt, acceptedAt: $acceptedAt, completedAt: $completedAt, settledAt: $settledAt, canceledAt: $canceledAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderSummaryDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.householdId, householdId) ||
                other.householdId == householdId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.creatorId, creatorId) ||
                other.creatorId == creatorId) &&
            (identical(other.doerId, doerId) || other.doerId == doerId) &&
            (identical(other.counterpartyId, counterpartyId) ||
                other.counterpartyId == counterpartyId) &&
            (identical(other.templateId, templateId) ||
                other.templateId == templateId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.currentPrice, currentPrice) ||
                other.currentPrice == currentPrice) &&
            (identical(other.acceptedPrice, acceptedPrice) ||
                other.acceptedPrice == acceptedPrice) &&
            (identical(other.version, version) || other.version == version) &&
            const DeepCollectionEquality()
                .equals(other._allowedActions, _allowedActions) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.acceptedAt, acceptedAt) ||
                other.acceptedAt == acceptedAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.settledAt, settledAt) ||
                other.settledAt == settledAt) &&
            (identical(other.canceledAt, canceledAt) ||
                other.canceledAt == canceledAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        householdId,
        type,
        status,
        creatorId,
        doerId,
        counterpartyId,
        templateId,
        title,
        description,
        currentPrice,
        acceptedPrice,
        version,
        const DeepCollectionEquality().hash(_allowedActions),
        createdAt,
        updatedAt,
        acceptedAt,
        completedAt,
        settledAt,
        canceledAt
      ]);

  /// Create a copy of OrderSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderSummaryDtoImplCopyWith<_$OrderSummaryDtoImpl> get copyWith =>
      __$$OrderSummaryDtoImplCopyWithImpl<_$OrderSummaryDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OrderSummaryDtoImplToJson(
      this,
    );
  }
}

abstract class _OrderSummaryDto implements OrderSummaryDto {
  const factory _OrderSummaryDto(
      {required final String id,
      required final String householdId,
      @OrderTypeConverter() required final OrderType type,
      @OrderStatusConverter() required final OrderStatus status,
      required final String creatorId,
      final String? doerId,
      final String? counterpartyId,
      final String? templateId,
      required final String title,
      required final String description,
      required final int currentPrice,
      final int? acceptedPrice,
      required final int version,
      final List<String> allowedActions,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final DateTime? acceptedAt,
      final DateTime? completedAt,
      final DateTime? settledAt,
      final DateTime? canceledAt}) = _$OrderSummaryDtoImpl;

  factory _OrderSummaryDto.fromJson(Map<String, dynamic> json) =
      _$OrderSummaryDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get householdId;
  @override
  @OrderTypeConverter()
  OrderType get type;
  @override
  @OrderStatusConverter()
  OrderStatus get status;
  @override
  String get creatorId;
  @override
  String? get doerId;
  @override
  String? get counterpartyId;
  @override
  String? get templateId;
  @override
  String get title;
  @override
  String get description;
  @override
  int get currentPrice;
  @override
  int? get acceptedPrice;
  @override
  int get version;
  @override
  List<String> get allowedActions;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  DateTime? get acceptedAt;
  @override
  DateTime? get completedAt;
  @override
  DateTime? get settledAt;
  @override
  DateTime? get canceledAt;

  /// Create a copy of OrderSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderSummaryDtoImplCopyWith<_$OrderSummaryDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

OrderListResponse _$OrderListResponseFromJson(Map<String, dynamic> json) {
  return _OrderListResponse.fromJson(json);
}

/// @nodoc
mixin _$OrderListResponse {
  List<OrderSummaryDto> get orders => throw _privateConstructorUsedError;

  /// Serializes this OrderListResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of OrderListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderListResponseCopyWith<OrderListResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderListResponseCopyWith<$Res> {
  factory $OrderListResponseCopyWith(
          OrderListResponse value, $Res Function(OrderListResponse) then) =
      _$OrderListResponseCopyWithImpl<$Res, OrderListResponse>;
  @useResult
  $Res call({List<OrderSummaryDto> orders});
}

/// @nodoc
class _$OrderListResponseCopyWithImpl<$Res, $Val extends OrderListResponse>
    implements $OrderListResponseCopyWith<$Res> {
  _$OrderListResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrderListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orders = null,
  }) {
    return _then(_value.copyWith(
      orders: null == orders
          ? _value.orders
          : orders // ignore: cast_nullable_to_non_nullable
              as List<OrderSummaryDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OrderListResponseImplCopyWith<$Res>
    implements $OrderListResponseCopyWith<$Res> {
  factory _$$OrderListResponseImplCopyWith(_$OrderListResponseImpl value,
          $Res Function(_$OrderListResponseImpl) then) =
      __$$OrderListResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<OrderSummaryDto> orders});
}

/// @nodoc
class __$$OrderListResponseImplCopyWithImpl<$Res>
    extends _$OrderListResponseCopyWithImpl<$Res, _$OrderListResponseImpl>
    implements _$$OrderListResponseImplCopyWith<$Res> {
  __$$OrderListResponseImplCopyWithImpl(_$OrderListResponseImpl _value,
      $Res Function(_$OrderListResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of OrderListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orders = null,
  }) {
    return _then(_$OrderListResponseImpl(
      orders: null == orders
          ? _value._orders
          : orders // ignore: cast_nullable_to_non_nullable
              as List<OrderSummaryDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$OrderListResponseImpl implements _OrderListResponse {
  const _$OrderListResponseImpl({required final List<OrderSummaryDto> orders})
      : _orders = orders;

  factory _$OrderListResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$OrderListResponseImplFromJson(json);

  final List<OrderSummaryDto> _orders;
  @override
  List<OrderSummaryDto> get orders {
    if (_orders is EqualUnmodifiableListView) return _orders;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_orders);
  }

  @override
  String toString() {
    return 'OrderListResponse(orders: $orders)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderListResponseImpl &&
            const DeepCollectionEquality().equals(other._orders, _orders));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_orders));

  /// Create a copy of OrderListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderListResponseImplCopyWith<_$OrderListResponseImpl> get copyWith =>
      __$$OrderListResponseImplCopyWithImpl<_$OrderListResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OrderListResponseImplToJson(
      this,
    );
  }
}

abstract class _OrderListResponse implements OrderListResponse {
  const factory _OrderListResponse(
      {required final List<OrderSummaryDto> orders}) = _$OrderListResponseImpl;

  factory _OrderListResponse.fromJson(Map<String, dynamic> json) =
      _$OrderListResponseImpl.fromJson;

  @override
  List<OrderSummaryDto> get orders;

  /// Create a copy of OrderListResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderListResponseImplCopyWith<_$OrderListResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

OrderMutationResponse _$OrderMutationResponseFromJson(
    Map<String, dynamic> json) {
  return _OrderMutationResponse.fromJson(json);
}

/// @nodoc
mixin _$OrderMutationResponse {
  OrderDto get order => throw _privateConstructorUsedError;
  WalletDto get wallet => throw _privateConstructorUsedError;
  HouseholdDto get household => throw _privateConstructorUsedError;

  /// Serializes this OrderMutationResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of OrderMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderMutationResponseCopyWith<OrderMutationResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderMutationResponseCopyWith<$Res> {
  factory $OrderMutationResponseCopyWith(OrderMutationResponse value,
          $Res Function(OrderMutationResponse) then) =
      _$OrderMutationResponseCopyWithImpl<$Res, OrderMutationResponse>;
  @useResult
  $Res call({OrderDto order, WalletDto wallet, HouseholdDto household});

  $OrderDtoCopyWith<$Res> get order;
  $WalletDtoCopyWith<$Res> get wallet;
  $HouseholdDtoCopyWith<$Res> get household;
}

/// @nodoc
class _$OrderMutationResponseCopyWithImpl<$Res,
        $Val extends OrderMutationResponse>
    implements $OrderMutationResponseCopyWith<$Res> {
  _$OrderMutationResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrderMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? order = null,
    Object? wallet = null,
    Object? household = null,
  }) {
    return _then(_value.copyWith(
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as OrderDto,
      wallet: null == wallet
          ? _value.wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as WalletDto,
      household: null == household
          ? _value.household
          : household // ignore: cast_nullable_to_non_nullable
              as HouseholdDto,
    ) as $Val);
  }

  /// Create a copy of OrderMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $OrderDtoCopyWith<$Res> get order {
    return $OrderDtoCopyWith<$Res>(_value.order, (value) {
      return _then(_value.copyWith(order: value) as $Val);
    });
  }

  /// Create a copy of OrderMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WalletDtoCopyWith<$Res> get wallet {
    return $WalletDtoCopyWith<$Res>(_value.wallet, (value) {
      return _then(_value.copyWith(wallet: value) as $Val);
    });
  }

  /// Create a copy of OrderMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HouseholdDtoCopyWith<$Res> get household {
    return $HouseholdDtoCopyWith<$Res>(_value.household, (value) {
      return _then(_value.copyWith(household: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$OrderMutationResponseImplCopyWith<$Res>
    implements $OrderMutationResponseCopyWith<$Res> {
  factory _$$OrderMutationResponseImplCopyWith(
          _$OrderMutationResponseImpl value,
          $Res Function(_$OrderMutationResponseImpl) then) =
      __$$OrderMutationResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({OrderDto order, WalletDto wallet, HouseholdDto household});

  @override
  $OrderDtoCopyWith<$Res> get order;
  @override
  $WalletDtoCopyWith<$Res> get wallet;
  @override
  $HouseholdDtoCopyWith<$Res> get household;
}

/// @nodoc
class __$$OrderMutationResponseImplCopyWithImpl<$Res>
    extends _$OrderMutationResponseCopyWithImpl<$Res,
        _$OrderMutationResponseImpl>
    implements _$$OrderMutationResponseImplCopyWith<$Res> {
  __$$OrderMutationResponseImplCopyWithImpl(_$OrderMutationResponseImpl _value,
      $Res Function(_$OrderMutationResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of OrderMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? order = null,
    Object? wallet = null,
    Object? household = null,
  }) {
    return _then(_$OrderMutationResponseImpl(
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as OrderDto,
      wallet: null == wallet
          ? _value.wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as WalletDto,
      household: null == household
          ? _value.household
          : household // ignore: cast_nullable_to_non_nullable
              as HouseholdDto,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$OrderMutationResponseImpl implements _OrderMutationResponse {
  const _$OrderMutationResponseImpl(
      {required this.order, required this.wallet, required this.household});

  factory _$OrderMutationResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$OrderMutationResponseImplFromJson(json);

  @override
  final OrderDto order;
  @override
  final WalletDto wallet;
  @override
  final HouseholdDto household;

  @override
  String toString() {
    return 'OrderMutationResponse(order: $order, wallet: $wallet, household: $household)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderMutationResponseImpl &&
            (identical(other.order, order) || other.order == order) &&
            (identical(other.wallet, wallet) || other.wallet == wallet) &&
            (identical(other.household, household) ||
                other.household == household));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, order, wallet, household);

  /// Create a copy of OrderMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderMutationResponseImplCopyWith<_$OrderMutationResponseImpl>
      get copyWith => __$$OrderMutationResponseImplCopyWithImpl<
          _$OrderMutationResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OrderMutationResponseImplToJson(
      this,
    );
  }
}

abstract class _OrderMutationResponse implements OrderMutationResponse {
  const factory _OrderMutationResponse(
      {required final OrderDto order,
      required final WalletDto wallet,
      required final HouseholdDto household}) = _$OrderMutationResponseImpl;

  factory _OrderMutationResponse.fromJson(Map<String, dynamic> json) =
      _$OrderMutationResponseImpl.fromJson;

  @override
  OrderDto get order;
  @override
  WalletDto get wallet;
  @override
  HouseholdDto get household;

  /// Create a copy of OrderMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderMutationResponseImplCopyWith<_$OrderMutationResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}
