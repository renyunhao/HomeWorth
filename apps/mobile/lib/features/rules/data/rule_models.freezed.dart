// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RuleOfferDto _$RuleOfferDtoFromJson(Map<String, dynamic> json) {
  return _RuleOfferDto.fromJson(json);
}

/// @nodoc
mixin _$RuleOfferDto {
  String get id => throw _privateConstructorUsedError;
  String get ruleId => throw _privateConstructorUsedError;
  int get roundNo => throw _privateConstructorUsedError;
  String get proposerId => throw _privateConstructorUsedError;
  int get amount => throw _privateConstructorUsedError;
  String get reason => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get resolvedAt => throw _privateConstructorUsedError;

  /// Serializes this RuleOfferDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RuleOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RuleOfferDtoCopyWith<RuleOfferDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RuleOfferDtoCopyWith<$Res> {
  factory $RuleOfferDtoCopyWith(
          RuleOfferDto value, $Res Function(RuleOfferDto) then) =
      _$RuleOfferDtoCopyWithImpl<$Res, RuleOfferDto>;
  @useResult
  $Res call(
      {String id,
      String ruleId,
      int roundNo,
      String proposerId,
      int amount,
      String reason,
      String status,
      DateTime createdAt,
      DateTime? resolvedAt});
}

/// @nodoc
class _$RuleOfferDtoCopyWithImpl<$Res, $Val extends RuleOfferDto>
    implements $RuleOfferDtoCopyWith<$Res> {
  _$RuleOfferDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RuleOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ruleId = null,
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
      ruleId: null == ruleId
          ? _value.ruleId
          : ruleId // ignore: cast_nullable_to_non_nullable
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
              as String,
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
abstract class _$$RuleOfferDtoImplCopyWith<$Res>
    implements $RuleOfferDtoCopyWith<$Res> {
  factory _$$RuleOfferDtoImplCopyWith(
          _$RuleOfferDtoImpl value, $Res Function(_$RuleOfferDtoImpl) then) =
      __$$RuleOfferDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String ruleId,
      int roundNo,
      String proposerId,
      int amount,
      String reason,
      String status,
      DateTime createdAt,
      DateTime? resolvedAt});
}

/// @nodoc
class __$$RuleOfferDtoImplCopyWithImpl<$Res>
    extends _$RuleOfferDtoCopyWithImpl<$Res, _$RuleOfferDtoImpl>
    implements _$$RuleOfferDtoImplCopyWith<$Res> {
  __$$RuleOfferDtoImplCopyWithImpl(
      _$RuleOfferDtoImpl _value, $Res Function(_$RuleOfferDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of RuleOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ruleId = null,
    Object? roundNo = null,
    Object? proposerId = null,
    Object? amount = null,
    Object? reason = null,
    Object? status = null,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
  }) {
    return _then(_$RuleOfferDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      ruleId: null == ruleId
          ? _value.ruleId
          : ruleId // ignore: cast_nullable_to_non_nullable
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
              as String,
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
class _$RuleOfferDtoImpl implements _RuleOfferDto {
  const _$RuleOfferDtoImpl(
      {required this.id,
      required this.ruleId,
      required this.roundNo,
      required this.proposerId,
      required this.amount,
      required this.reason,
      required this.status,
      required this.createdAt,
      this.resolvedAt});

  factory _$RuleOfferDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$RuleOfferDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String ruleId;
  @override
  final int roundNo;
  @override
  final String proposerId;
  @override
  final int amount;
  @override
  final String reason;
  @override
  final String status;
  @override
  final DateTime createdAt;
  @override
  final DateTime? resolvedAt;

  @override
  String toString() {
    return 'RuleOfferDto(id: $id, ruleId: $ruleId, roundNo: $roundNo, proposerId: $proposerId, amount: $amount, reason: $reason, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RuleOfferDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.ruleId, ruleId) || other.ruleId == ruleId) &&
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
  int get hashCode => Object.hash(runtimeType, id, ruleId, roundNo, proposerId,
      amount, reason, status, createdAt, resolvedAt);

  /// Create a copy of RuleOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RuleOfferDtoImplCopyWith<_$RuleOfferDtoImpl> get copyWith =>
      __$$RuleOfferDtoImplCopyWithImpl<_$RuleOfferDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RuleOfferDtoImplToJson(
      this,
    );
  }
}

abstract class _RuleOfferDto implements RuleOfferDto {
  const factory _RuleOfferDto(
      {required final String id,
      required final String ruleId,
      required final int roundNo,
      required final String proposerId,
      required final int amount,
      required final String reason,
      required final String status,
      required final DateTime createdAt,
      final DateTime? resolvedAt}) = _$RuleOfferDtoImpl;

  factory _RuleOfferDto.fromJson(Map<String, dynamic> json) =
      _$RuleOfferDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get ruleId;
  @override
  int get roundNo;
  @override
  String get proposerId;
  @override
  int get amount;
  @override
  String get reason;
  @override
  String get status;
  @override
  DateTime get createdAt;
  @override
  DateTime? get resolvedAt;

  /// Create a copy of RuleOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RuleOfferDtoImplCopyWith<_$RuleOfferDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RuleViolationDto _$RuleViolationDtoFromJson(Map<String, dynamic> json) {
  return _RuleViolationDto.fromJson(json);
}

/// @nodoc
mixin _$RuleViolationDto {
  String get id => throw _privateConstructorUsedError;
  String get ruleId => throw _privateConstructorUsedError;
  int get sequenceNo => throw _privateConstructorUsedError;
  int get penaltyPrice => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  bool get isWaivable => throw _privateConstructorUsedError;
  int get version => throw _privateConstructorUsedError;
  List<String> get allowedActions => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get resolvedAt => throw _privateConstructorUsedError;

  /// Serializes this RuleViolationDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RuleViolationDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RuleViolationDtoCopyWith<RuleViolationDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RuleViolationDtoCopyWith<$Res> {
  factory $RuleViolationDtoCopyWith(
          RuleViolationDto value, $Res Function(RuleViolationDto) then) =
      _$RuleViolationDtoCopyWithImpl<$Res, RuleViolationDto>;
  @useResult
  $Res call(
      {String id,
      String ruleId,
      int sequenceNo,
      int penaltyPrice,
      String status,
      bool isWaivable,
      int version,
      List<String> allowedActions,
      DateTime createdAt,
      DateTime? resolvedAt});
}

/// @nodoc
class _$RuleViolationDtoCopyWithImpl<$Res, $Val extends RuleViolationDto>
    implements $RuleViolationDtoCopyWith<$Res> {
  _$RuleViolationDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RuleViolationDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ruleId = null,
    Object? sequenceNo = null,
    Object? penaltyPrice = null,
    Object? status = null,
    Object? isWaivable = null,
    Object? version = null,
    Object? allowedActions = null,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      ruleId: null == ruleId
          ? _value.ruleId
          : ruleId // ignore: cast_nullable_to_non_nullable
              as String,
      sequenceNo: null == sequenceNo
          ? _value.sequenceNo
          : sequenceNo // ignore: cast_nullable_to_non_nullable
              as int,
      penaltyPrice: null == penaltyPrice
          ? _value.penaltyPrice
          : penaltyPrice // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      isWaivable: null == isWaivable
          ? _value.isWaivable
          : isWaivable // ignore: cast_nullable_to_non_nullable
              as bool,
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
      resolvedAt: freezed == resolvedAt
          ? _value.resolvedAt
          : resolvedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RuleViolationDtoImplCopyWith<$Res>
    implements $RuleViolationDtoCopyWith<$Res> {
  factory _$$RuleViolationDtoImplCopyWith(_$RuleViolationDtoImpl value,
          $Res Function(_$RuleViolationDtoImpl) then) =
      __$$RuleViolationDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String ruleId,
      int sequenceNo,
      int penaltyPrice,
      String status,
      bool isWaivable,
      int version,
      List<String> allowedActions,
      DateTime createdAt,
      DateTime? resolvedAt});
}

/// @nodoc
class __$$RuleViolationDtoImplCopyWithImpl<$Res>
    extends _$RuleViolationDtoCopyWithImpl<$Res, _$RuleViolationDtoImpl>
    implements _$$RuleViolationDtoImplCopyWith<$Res> {
  __$$RuleViolationDtoImplCopyWithImpl(_$RuleViolationDtoImpl _value,
      $Res Function(_$RuleViolationDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of RuleViolationDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ruleId = null,
    Object? sequenceNo = null,
    Object? penaltyPrice = null,
    Object? status = null,
    Object? isWaivable = null,
    Object? version = null,
    Object? allowedActions = null,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
  }) {
    return _then(_$RuleViolationDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      ruleId: null == ruleId
          ? _value.ruleId
          : ruleId // ignore: cast_nullable_to_non_nullable
              as String,
      sequenceNo: null == sequenceNo
          ? _value.sequenceNo
          : sequenceNo // ignore: cast_nullable_to_non_nullable
              as int,
      penaltyPrice: null == penaltyPrice
          ? _value.penaltyPrice
          : penaltyPrice // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      isWaivable: null == isWaivable
          ? _value.isWaivable
          : isWaivable // ignore: cast_nullable_to_non_nullable
              as bool,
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
      resolvedAt: freezed == resolvedAt
          ? _value.resolvedAt
          : resolvedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RuleViolationDtoImpl implements _RuleViolationDto {
  const _$RuleViolationDtoImpl(
      {required this.id,
      required this.ruleId,
      required this.sequenceNo,
      required this.penaltyPrice,
      required this.status,
      required this.isWaivable,
      required this.version,
      final List<String> allowedActions = const <String>[],
      required this.createdAt,
      this.resolvedAt})
      : _allowedActions = allowedActions;

  factory _$RuleViolationDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$RuleViolationDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String ruleId;
  @override
  final int sequenceNo;
  @override
  final int penaltyPrice;
  @override
  final String status;
  @override
  final bool isWaivable;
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
  final DateTime? resolvedAt;

  @override
  String toString() {
    return 'RuleViolationDto(id: $id, ruleId: $ruleId, sequenceNo: $sequenceNo, penaltyPrice: $penaltyPrice, status: $status, isWaivable: $isWaivable, version: $version, allowedActions: $allowedActions, createdAt: $createdAt, resolvedAt: $resolvedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RuleViolationDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.ruleId, ruleId) || other.ruleId == ruleId) &&
            (identical(other.sequenceNo, sequenceNo) ||
                other.sequenceNo == sequenceNo) &&
            (identical(other.penaltyPrice, penaltyPrice) ||
                other.penaltyPrice == penaltyPrice) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.isWaivable, isWaivable) ||
                other.isWaivable == isWaivable) &&
            (identical(other.version, version) || other.version == version) &&
            const DeepCollectionEquality()
                .equals(other._allowedActions, _allowedActions) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.resolvedAt, resolvedAt) ||
                other.resolvedAt == resolvedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      ruleId,
      sequenceNo,
      penaltyPrice,
      status,
      isWaivable,
      version,
      const DeepCollectionEquality().hash(_allowedActions),
      createdAt,
      resolvedAt);

  /// Create a copy of RuleViolationDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RuleViolationDtoImplCopyWith<_$RuleViolationDtoImpl> get copyWith =>
      __$$RuleViolationDtoImplCopyWithImpl<_$RuleViolationDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RuleViolationDtoImplToJson(
      this,
    );
  }
}

abstract class _RuleViolationDto implements RuleViolationDto {
  const factory _RuleViolationDto(
      {required final String id,
      required final String ruleId,
      required final int sequenceNo,
      required final int penaltyPrice,
      required final String status,
      required final bool isWaivable,
      required final int version,
      final List<String> allowedActions,
      required final DateTime createdAt,
      final DateTime? resolvedAt}) = _$RuleViolationDtoImpl;

  factory _RuleViolationDto.fromJson(Map<String, dynamic> json) =
      _$RuleViolationDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get ruleId;
  @override
  int get sequenceNo;
  @override
  int get penaltyPrice;
  @override
  String get status;
  @override
  bool get isWaivable;
  @override
  int get version;
  @override
  List<String> get allowedActions;
  @override
  DateTime get createdAt;
  @override
  DateTime? get resolvedAt;

  /// Create a copy of RuleViolationDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RuleViolationDtoImplCopyWith<_$RuleViolationDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RuleDto _$RuleDtoFromJson(Map<String, dynamic> json) {
  return _RuleDto.fromJson(json);
}

/// @nodoc
mixin _$RuleDto {
  String get id => throw _privateConstructorUsedError;
  String get householdId => throw _privateConstructorUsedError;
  String get authorId => throw _privateConstructorUsedError;
  String get targetId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  int get penaltyPrice => throw _privateConstructorUsedError;
  int get violationCount => throw _privateConstructorUsedError;
  int get waivableRemaining => throw _privateConstructorUsedError;
  int get waivableLimit => throw _privateConstructorUsedError;
  int get version => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  List<String> get allowedActions => throw _privateConstructorUsedError;
  List<RuleOfferDto> get offers => throw _privateConstructorUsedError;
  List<RuleViolationDto> get violations => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this RuleDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RuleDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RuleDtoCopyWith<RuleDto> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RuleDtoCopyWith<$Res> {
  factory $RuleDtoCopyWith(RuleDto value, $Res Function(RuleDto) then) =
      _$RuleDtoCopyWithImpl<$Res, RuleDto>;
  @useResult
  $Res call(
      {String id,
      String householdId,
      String authorId,
      String targetId,
      String title,
      String description,
      int penaltyPrice,
      int violationCount,
      int waivableRemaining,
      int waivableLimit,
      int version,
      bool isActive,
      List<String> allowedActions,
      List<RuleOfferDto> offers,
      List<RuleViolationDto> violations,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class _$RuleDtoCopyWithImpl<$Res, $Val extends RuleDto>
    implements $RuleDtoCopyWith<$Res> {
  _$RuleDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RuleDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? authorId = null,
    Object? targetId = null,
    Object? title = null,
    Object? description = null,
    Object? penaltyPrice = null,
    Object? violationCount = null,
    Object? waivableRemaining = null,
    Object? waivableLimit = null,
    Object? version = null,
    Object? isActive = null,
    Object? allowedActions = null,
    Object? offers = null,
    Object? violations = null,
    Object? createdAt = null,
    Object? updatedAt = null,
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
      authorId: null == authorId
          ? _value.authorId
          : authorId // ignore: cast_nullable_to_non_nullable
              as String,
      targetId: null == targetId
          ? _value.targetId
          : targetId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      penaltyPrice: null == penaltyPrice
          ? _value.penaltyPrice
          : penaltyPrice // ignore: cast_nullable_to_non_nullable
              as int,
      violationCount: null == violationCount
          ? _value.violationCount
          : violationCount // ignore: cast_nullable_to_non_nullable
              as int,
      waivableRemaining: null == waivableRemaining
          ? _value.waivableRemaining
          : waivableRemaining // ignore: cast_nullable_to_non_nullable
              as int,
      waivableLimit: null == waivableLimit
          ? _value.waivableLimit
          : waivableLimit // ignore: cast_nullable_to_non_nullable
              as int,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      allowedActions: null == allowedActions
          ? _value.allowedActions
          : allowedActions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      offers: null == offers
          ? _value.offers
          : offers // ignore: cast_nullable_to_non_nullable
              as List<RuleOfferDto>,
      violations: null == violations
          ? _value.violations
          : violations // ignore: cast_nullable_to_non_nullable
              as List<RuleViolationDto>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RuleDtoImplCopyWith<$Res> implements $RuleDtoCopyWith<$Res> {
  factory _$$RuleDtoImplCopyWith(
          _$RuleDtoImpl value, $Res Function(_$RuleDtoImpl) then) =
      __$$RuleDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String householdId,
      String authorId,
      String targetId,
      String title,
      String description,
      int penaltyPrice,
      int violationCount,
      int waivableRemaining,
      int waivableLimit,
      int version,
      bool isActive,
      List<String> allowedActions,
      List<RuleOfferDto> offers,
      List<RuleViolationDto> violations,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class __$$RuleDtoImplCopyWithImpl<$Res>
    extends _$RuleDtoCopyWithImpl<$Res, _$RuleDtoImpl>
    implements _$$RuleDtoImplCopyWith<$Res> {
  __$$RuleDtoImplCopyWithImpl(
      _$RuleDtoImpl _value, $Res Function(_$RuleDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of RuleDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? authorId = null,
    Object? targetId = null,
    Object? title = null,
    Object? description = null,
    Object? penaltyPrice = null,
    Object? violationCount = null,
    Object? waivableRemaining = null,
    Object? waivableLimit = null,
    Object? version = null,
    Object? isActive = null,
    Object? allowedActions = null,
    Object? offers = null,
    Object? violations = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$RuleDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      householdId: null == householdId
          ? _value.householdId
          : householdId // ignore: cast_nullable_to_non_nullable
              as String,
      authorId: null == authorId
          ? _value.authorId
          : authorId // ignore: cast_nullable_to_non_nullable
              as String,
      targetId: null == targetId
          ? _value.targetId
          : targetId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      penaltyPrice: null == penaltyPrice
          ? _value.penaltyPrice
          : penaltyPrice // ignore: cast_nullable_to_non_nullable
              as int,
      violationCount: null == violationCount
          ? _value.violationCount
          : violationCount // ignore: cast_nullable_to_non_nullable
              as int,
      waivableRemaining: null == waivableRemaining
          ? _value.waivableRemaining
          : waivableRemaining // ignore: cast_nullable_to_non_nullable
              as int,
      waivableLimit: null == waivableLimit
          ? _value.waivableLimit
          : waivableLimit // ignore: cast_nullable_to_non_nullable
              as int,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      allowedActions: null == allowedActions
          ? _value._allowedActions
          : allowedActions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      offers: null == offers
          ? _value._offers
          : offers // ignore: cast_nullable_to_non_nullable
              as List<RuleOfferDto>,
      violations: null == violations
          ? _value._violations
          : violations // ignore: cast_nullable_to_non_nullable
              as List<RuleViolationDto>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RuleDtoImpl implements _RuleDto {
  const _$RuleDtoImpl(
      {required this.id,
      required this.householdId,
      required this.authorId,
      required this.targetId,
      required this.title,
      required this.description,
      required this.penaltyPrice,
      required this.violationCount,
      required this.waivableRemaining,
      required this.waivableLimit,
      required this.version,
      required this.isActive,
      final List<String> allowedActions = const <String>[],
      final List<RuleOfferDto> offers = const <RuleOfferDto>[],
      final List<RuleViolationDto> violations = const <RuleViolationDto>[],
      required this.createdAt,
      required this.updatedAt})
      : _allowedActions = allowedActions,
        _offers = offers,
        _violations = violations;

  factory _$RuleDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$RuleDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String householdId;
  @override
  final String authorId;
  @override
  final String targetId;
  @override
  final String title;
  @override
  final String description;
  @override
  final int penaltyPrice;
  @override
  final int violationCount;
  @override
  final int waivableRemaining;
  @override
  final int waivableLimit;
  @override
  final int version;
  @override
  final bool isActive;
  final List<String> _allowedActions;
  @override
  @JsonKey()
  List<String> get allowedActions {
    if (_allowedActions is EqualUnmodifiableListView) return _allowedActions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allowedActions);
  }

  final List<RuleOfferDto> _offers;
  @override
  @JsonKey()
  List<RuleOfferDto> get offers {
    if (_offers is EqualUnmodifiableListView) return _offers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_offers);
  }

  final List<RuleViolationDto> _violations;
  @override
  @JsonKey()
  List<RuleViolationDto> get violations {
    if (_violations is EqualUnmodifiableListView) return _violations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_violations);
  }

  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'RuleDto(id: $id, householdId: $householdId, authorId: $authorId, targetId: $targetId, title: $title, description: $description, penaltyPrice: $penaltyPrice, violationCount: $violationCount, waivableRemaining: $waivableRemaining, waivableLimit: $waivableLimit, version: $version, isActive: $isActive, allowedActions: $allowedActions, offers: $offers, violations: $violations, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RuleDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.householdId, householdId) ||
                other.householdId == householdId) &&
            (identical(other.authorId, authorId) ||
                other.authorId == authorId) &&
            (identical(other.targetId, targetId) ||
                other.targetId == targetId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.penaltyPrice, penaltyPrice) ||
                other.penaltyPrice == penaltyPrice) &&
            (identical(other.violationCount, violationCount) ||
                other.violationCount == violationCount) &&
            (identical(other.waivableRemaining, waivableRemaining) ||
                other.waivableRemaining == waivableRemaining) &&
            (identical(other.waivableLimit, waivableLimit) ||
                other.waivableLimit == waivableLimit) &&
            (identical(other.version, version) || other.version == version) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            const DeepCollectionEquality()
                .equals(other._allowedActions, _allowedActions) &&
            const DeepCollectionEquality().equals(other._offers, _offers) &&
            const DeepCollectionEquality()
                .equals(other._violations, _violations) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      householdId,
      authorId,
      targetId,
      title,
      description,
      penaltyPrice,
      violationCount,
      waivableRemaining,
      waivableLimit,
      version,
      isActive,
      const DeepCollectionEquality().hash(_allowedActions),
      const DeepCollectionEquality().hash(_offers),
      const DeepCollectionEquality().hash(_violations),
      createdAt,
      updatedAt);

  /// Create a copy of RuleDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RuleDtoImplCopyWith<_$RuleDtoImpl> get copyWith =>
      __$$RuleDtoImplCopyWithImpl<_$RuleDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RuleDtoImplToJson(
      this,
    );
  }
}

abstract class _RuleDto implements RuleDto {
  const factory _RuleDto(
      {required final String id,
      required final String householdId,
      required final String authorId,
      required final String targetId,
      required final String title,
      required final String description,
      required final int penaltyPrice,
      required final int violationCount,
      required final int waivableRemaining,
      required final int waivableLimit,
      required final int version,
      required final bool isActive,
      final List<String> allowedActions,
      final List<RuleOfferDto> offers,
      final List<RuleViolationDto> violations,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$RuleDtoImpl;

  factory _RuleDto.fromJson(Map<String, dynamic> json) = _$RuleDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get householdId;
  @override
  String get authorId;
  @override
  String get targetId;
  @override
  String get title;
  @override
  String get description;
  @override
  int get penaltyPrice;
  @override
  int get violationCount;
  @override
  int get waivableRemaining;
  @override
  int get waivableLimit;
  @override
  int get version;
  @override
  bool get isActive;
  @override
  List<String> get allowedActions;
  @override
  List<RuleOfferDto> get offers;
  @override
  List<RuleViolationDto> get violations;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of RuleDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RuleDtoImplCopyWith<_$RuleDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RuleSummaryDto _$RuleSummaryDtoFromJson(Map<String, dynamic> json) {
  return _RuleSummaryDto.fromJson(json);
}

/// @nodoc
mixin _$RuleSummaryDto {
  String get id => throw _privateConstructorUsedError;
  String get householdId => throw _privateConstructorUsedError;
  String get authorId => throw _privateConstructorUsedError;
  String get targetId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  int get penaltyPrice => throw _privateConstructorUsedError;
  int get violationCount => throw _privateConstructorUsedError;
  int get waivableRemaining => throw _privateConstructorUsedError;
  int get waivableLimit => throw _privateConstructorUsedError;
  int get version => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  List<String> get allowedActions => throw _privateConstructorUsedError;
  String? get pendingOfferId => throw _privateConstructorUsedError;
  int? get pendingOfferAmount => throw _privateConstructorUsedError;
  String? get pendingViolationId => throw _privateConstructorUsedError;
  int? get pendingViolationSequence => throw _privateConstructorUsedError;
  int? get pendingViolationPrice => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this RuleSummaryDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RuleSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RuleSummaryDtoCopyWith<RuleSummaryDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RuleSummaryDtoCopyWith<$Res> {
  factory $RuleSummaryDtoCopyWith(
          RuleSummaryDto value, $Res Function(RuleSummaryDto) then) =
      _$RuleSummaryDtoCopyWithImpl<$Res, RuleSummaryDto>;
  @useResult
  $Res call(
      {String id,
      String householdId,
      String authorId,
      String targetId,
      String title,
      String description,
      int penaltyPrice,
      int violationCount,
      int waivableRemaining,
      int waivableLimit,
      int version,
      bool isActive,
      List<String> allowedActions,
      String? pendingOfferId,
      int? pendingOfferAmount,
      String? pendingViolationId,
      int? pendingViolationSequence,
      int? pendingViolationPrice,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class _$RuleSummaryDtoCopyWithImpl<$Res, $Val extends RuleSummaryDto>
    implements $RuleSummaryDtoCopyWith<$Res> {
  _$RuleSummaryDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RuleSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? authorId = null,
    Object? targetId = null,
    Object? title = null,
    Object? description = null,
    Object? penaltyPrice = null,
    Object? violationCount = null,
    Object? waivableRemaining = null,
    Object? waivableLimit = null,
    Object? version = null,
    Object? isActive = null,
    Object? allowedActions = null,
    Object? pendingOfferId = freezed,
    Object? pendingOfferAmount = freezed,
    Object? pendingViolationId = freezed,
    Object? pendingViolationSequence = freezed,
    Object? pendingViolationPrice = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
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
      authorId: null == authorId
          ? _value.authorId
          : authorId // ignore: cast_nullable_to_non_nullable
              as String,
      targetId: null == targetId
          ? _value.targetId
          : targetId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      penaltyPrice: null == penaltyPrice
          ? _value.penaltyPrice
          : penaltyPrice // ignore: cast_nullable_to_non_nullable
              as int,
      violationCount: null == violationCount
          ? _value.violationCount
          : violationCount // ignore: cast_nullable_to_non_nullable
              as int,
      waivableRemaining: null == waivableRemaining
          ? _value.waivableRemaining
          : waivableRemaining // ignore: cast_nullable_to_non_nullable
              as int,
      waivableLimit: null == waivableLimit
          ? _value.waivableLimit
          : waivableLimit // ignore: cast_nullable_to_non_nullable
              as int,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      allowedActions: null == allowedActions
          ? _value.allowedActions
          : allowedActions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      pendingOfferId: freezed == pendingOfferId
          ? _value.pendingOfferId
          : pendingOfferId // ignore: cast_nullable_to_non_nullable
              as String?,
      pendingOfferAmount: freezed == pendingOfferAmount
          ? _value.pendingOfferAmount
          : pendingOfferAmount // ignore: cast_nullable_to_non_nullable
              as int?,
      pendingViolationId: freezed == pendingViolationId
          ? _value.pendingViolationId
          : pendingViolationId // ignore: cast_nullable_to_non_nullable
              as String?,
      pendingViolationSequence: freezed == pendingViolationSequence
          ? _value.pendingViolationSequence
          : pendingViolationSequence // ignore: cast_nullable_to_non_nullable
              as int?,
      pendingViolationPrice: freezed == pendingViolationPrice
          ? _value.pendingViolationPrice
          : pendingViolationPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RuleSummaryDtoImplCopyWith<$Res>
    implements $RuleSummaryDtoCopyWith<$Res> {
  factory _$$RuleSummaryDtoImplCopyWith(_$RuleSummaryDtoImpl value,
          $Res Function(_$RuleSummaryDtoImpl) then) =
      __$$RuleSummaryDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String householdId,
      String authorId,
      String targetId,
      String title,
      String description,
      int penaltyPrice,
      int violationCount,
      int waivableRemaining,
      int waivableLimit,
      int version,
      bool isActive,
      List<String> allowedActions,
      String? pendingOfferId,
      int? pendingOfferAmount,
      String? pendingViolationId,
      int? pendingViolationSequence,
      int? pendingViolationPrice,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class __$$RuleSummaryDtoImplCopyWithImpl<$Res>
    extends _$RuleSummaryDtoCopyWithImpl<$Res, _$RuleSummaryDtoImpl>
    implements _$$RuleSummaryDtoImplCopyWith<$Res> {
  __$$RuleSummaryDtoImplCopyWithImpl(
      _$RuleSummaryDtoImpl _value, $Res Function(_$RuleSummaryDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of RuleSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? authorId = null,
    Object? targetId = null,
    Object? title = null,
    Object? description = null,
    Object? penaltyPrice = null,
    Object? violationCount = null,
    Object? waivableRemaining = null,
    Object? waivableLimit = null,
    Object? version = null,
    Object? isActive = null,
    Object? allowedActions = null,
    Object? pendingOfferId = freezed,
    Object? pendingOfferAmount = freezed,
    Object? pendingViolationId = freezed,
    Object? pendingViolationSequence = freezed,
    Object? pendingViolationPrice = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$RuleSummaryDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      householdId: null == householdId
          ? _value.householdId
          : householdId // ignore: cast_nullable_to_non_nullable
              as String,
      authorId: null == authorId
          ? _value.authorId
          : authorId // ignore: cast_nullable_to_non_nullable
              as String,
      targetId: null == targetId
          ? _value.targetId
          : targetId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      penaltyPrice: null == penaltyPrice
          ? _value.penaltyPrice
          : penaltyPrice // ignore: cast_nullable_to_non_nullable
              as int,
      violationCount: null == violationCount
          ? _value.violationCount
          : violationCount // ignore: cast_nullable_to_non_nullable
              as int,
      waivableRemaining: null == waivableRemaining
          ? _value.waivableRemaining
          : waivableRemaining // ignore: cast_nullable_to_non_nullable
              as int,
      waivableLimit: null == waivableLimit
          ? _value.waivableLimit
          : waivableLimit // ignore: cast_nullable_to_non_nullable
              as int,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      allowedActions: null == allowedActions
          ? _value._allowedActions
          : allowedActions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      pendingOfferId: freezed == pendingOfferId
          ? _value.pendingOfferId
          : pendingOfferId // ignore: cast_nullable_to_non_nullable
              as String?,
      pendingOfferAmount: freezed == pendingOfferAmount
          ? _value.pendingOfferAmount
          : pendingOfferAmount // ignore: cast_nullable_to_non_nullable
              as int?,
      pendingViolationId: freezed == pendingViolationId
          ? _value.pendingViolationId
          : pendingViolationId // ignore: cast_nullable_to_non_nullable
              as String?,
      pendingViolationSequence: freezed == pendingViolationSequence
          ? _value.pendingViolationSequence
          : pendingViolationSequence // ignore: cast_nullable_to_non_nullable
              as int?,
      pendingViolationPrice: freezed == pendingViolationPrice
          ? _value.pendingViolationPrice
          : pendingViolationPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RuleSummaryDtoImpl implements _RuleSummaryDto {
  const _$RuleSummaryDtoImpl(
      {required this.id,
      required this.householdId,
      required this.authorId,
      required this.targetId,
      required this.title,
      required this.description,
      required this.penaltyPrice,
      required this.violationCount,
      required this.waivableRemaining,
      required this.waivableLimit,
      required this.version,
      required this.isActive,
      final List<String> allowedActions = const <String>[],
      this.pendingOfferId,
      this.pendingOfferAmount,
      this.pendingViolationId,
      this.pendingViolationSequence,
      this.pendingViolationPrice,
      required this.createdAt,
      required this.updatedAt})
      : _allowedActions = allowedActions;

  factory _$RuleSummaryDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$RuleSummaryDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String householdId;
  @override
  final String authorId;
  @override
  final String targetId;
  @override
  final String title;
  @override
  final String description;
  @override
  final int penaltyPrice;
  @override
  final int violationCount;
  @override
  final int waivableRemaining;
  @override
  final int waivableLimit;
  @override
  final int version;
  @override
  final bool isActive;
  final List<String> _allowedActions;
  @override
  @JsonKey()
  List<String> get allowedActions {
    if (_allowedActions is EqualUnmodifiableListView) return _allowedActions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allowedActions);
  }

  @override
  final String? pendingOfferId;
  @override
  final int? pendingOfferAmount;
  @override
  final String? pendingViolationId;
  @override
  final int? pendingViolationSequence;
  @override
  final int? pendingViolationPrice;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'RuleSummaryDto(id: $id, householdId: $householdId, authorId: $authorId, targetId: $targetId, title: $title, description: $description, penaltyPrice: $penaltyPrice, violationCount: $violationCount, waivableRemaining: $waivableRemaining, waivableLimit: $waivableLimit, version: $version, isActive: $isActive, allowedActions: $allowedActions, pendingOfferId: $pendingOfferId, pendingOfferAmount: $pendingOfferAmount, pendingViolationId: $pendingViolationId, pendingViolationSequence: $pendingViolationSequence, pendingViolationPrice: $pendingViolationPrice, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RuleSummaryDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.householdId, householdId) ||
                other.householdId == householdId) &&
            (identical(other.authorId, authorId) ||
                other.authorId == authorId) &&
            (identical(other.targetId, targetId) ||
                other.targetId == targetId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.penaltyPrice, penaltyPrice) ||
                other.penaltyPrice == penaltyPrice) &&
            (identical(other.violationCount, violationCount) ||
                other.violationCount == violationCount) &&
            (identical(other.waivableRemaining, waivableRemaining) ||
                other.waivableRemaining == waivableRemaining) &&
            (identical(other.waivableLimit, waivableLimit) ||
                other.waivableLimit == waivableLimit) &&
            (identical(other.version, version) || other.version == version) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            const DeepCollectionEquality()
                .equals(other._allowedActions, _allowedActions) &&
            (identical(other.pendingOfferId, pendingOfferId) ||
                other.pendingOfferId == pendingOfferId) &&
            (identical(other.pendingOfferAmount, pendingOfferAmount) ||
                other.pendingOfferAmount == pendingOfferAmount) &&
            (identical(other.pendingViolationId, pendingViolationId) ||
                other.pendingViolationId == pendingViolationId) &&
            (identical(
                    other.pendingViolationSequence, pendingViolationSequence) ||
                other.pendingViolationSequence == pendingViolationSequence) &&
            (identical(other.pendingViolationPrice, pendingViolationPrice) ||
                other.pendingViolationPrice == pendingViolationPrice) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        householdId,
        authorId,
        targetId,
        title,
        description,
        penaltyPrice,
        violationCount,
        waivableRemaining,
        waivableLimit,
        version,
        isActive,
        const DeepCollectionEquality().hash(_allowedActions),
        pendingOfferId,
        pendingOfferAmount,
        pendingViolationId,
        pendingViolationSequence,
        pendingViolationPrice,
        createdAt,
        updatedAt
      ]);

  /// Create a copy of RuleSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RuleSummaryDtoImplCopyWith<_$RuleSummaryDtoImpl> get copyWith =>
      __$$RuleSummaryDtoImplCopyWithImpl<_$RuleSummaryDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RuleSummaryDtoImplToJson(
      this,
    );
  }
}

abstract class _RuleSummaryDto implements RuleSummaryDto {
  const factory _RuleSummaryDto(
      {required final String id,
      required final String householdId,
      required final String authorId,
      required final String targetId,
      required final String title,
      required final String description,
      required final int penaltyPrice,
      required final int violationCount,
      required final int waivableRemaining,
      required final int waivableLimit,
      required final int version,
      required final bool isActive,
      final List<String> allowedActions,
      final String? pendingOfferId,
      final int? pendingOfferAmount,
      final String? pendingViolationId,
      final int? pendingViolationSequence,
      final int? pendingViolationPrice,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$RuleSummaryDtoImpl;

  factory _RuleSummaryDto.fromJson(Map<String, dynamic> json) =
      _$RuleSummaryDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get householdId;
  @override
  String get authorId;
  @override
  String get targetId;
  @override
  String get title;
  @override
  String get description;
  @override
  int get penaltyPrice;
  @override
  int get violationCount;
  @override
  int get waivableRemaining;
  @override
  int get waivableLimit;
  @override
  int get version;
  @override
  bool get isActive;
  @override
  List<String> get allowedActions;
  @override
  String? get pendingOfferId;
  @override
  int? get pendingOfferAmount;
  @override
  String? get pendingViolationId;
  @override
  int? get pendingViolationSequence;
  @override
  int? get pendingViolationPrice;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of RuleSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RuleSummaryDtoImplCopyWith<_$RuleSummaryDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RuleListResponse _$RuleListResponseFromJson(Map<String, dynamic> json) {
  return _RuleListResponse.fromJson(json);
}

/// @nodoc
mixin _$RuleListResponse {
  List<RuleSummaryDto> get rules => throw _privateConstructorUsedError;

  /// Serializes this RuleListResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RuleListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RuleListResponseCopyWith<RuleListResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RuleListResponseCopyWith<$Res> {
  factory $RuleListResponseCopyWith(
          RuleListResponse value, $Res Function(RuleListResponse) then) =
      _$RuleListResponseCopyWithImpl<$Res, RuleListResponse>;
  @useResult
  $Res call({List<RuleSummaryDto> rules});
}

/// @nodoc
class _$RuleListResponseCopyWithImpl<$Res, $Val extends RuleListResponse>
    implements $RuleListResponseCopyWith<$Res> {
  _$RuleListResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RuleListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rules = null,
  }) {
    return _then(_value.copyWith(
      rules: null == rules
          ? _value.rules
          : rules // ignore: cast_nullable_to_non_nullable
              as List<RuleSummaryDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RuleListResponseImplCopyWith<$Res>
    implements $RuleListResponseCopyWith<$Res> {
  factory _$$RuleListResponseImplCopyWith(_$RuleListResponseImpl value,
          $Res Function(_$RuleListResponseImpl) then) =
      __$$RuleListResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<RuleSummaryDto> rules});
}

/// @nodoc
class __$$RuleListResponseImplCopyWithImpl<$Res>
    extends _$RuleListResponseCopyWithImpl<$Res, _$RuleListResponseImpl>
    implements _$$RuleListResponseImplCopyWith<$Res> {
  __$$RuleListResponseImplCopyWithImpl(_$RuleListResponseImpl _value,
      $Res Function(_$RuleListResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of RuleListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rules = null,
  }) {
    return _then(_$RuleListResponseImpl(
      rules: null == rules
          ? _value._rules
          : rules // ignore: cast_nullable_to_non_nullable
              as List<RuleSummaryDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RuleListResponseImpl implements _RuleListResponse {
  const _$RuleListResponseImpl({required final List<RuleSummaryDto> rules})
      : _rules = rules;

  factory _$RuleListResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$RuleListResponseImplFromJson(json);

  final List<RuleSummaryDto> _rules;
  @override
  List<RuleSummaryDto> get rules {
    if (_rules is EqualUnmodifiableListView) return _rules;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_rules);
  }

  @override
  String toString() {
    return 'RuleListResponse(rules: $rules)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RuleListResponseImpl &&
            const DeepCollectionEquality().equals(other._rules, _rules));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_rules));

  /// Create a copy of RuleListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RuleListResponseImplCopyWith<_$RuleListResponseImpl> get copyWith =>
      __$$RuleListResponseImplCopyWithImpl<_$RuleListResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RuleListResponseImplToJson(
      this,
    );
  }
}

abstract class _RuleListResponse implements RuleListResponse {
  const factory _RuleListResponse({required final List<RuleSummaryDto> rules}) =
      _$RuleListResponseImpl;

  factory _RuleListResponse.fromJson(Map<String, dynamic> json) =
      _$RuleListResponseImpl.fromJson;

  @override
  List<RuleSummaryDto> get rules;

  /// Create a copy of RuleListResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RuleListResponseImplCopyWith<_$RuleListResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RuleMutationResponse _$RuleMutationResponseFromJson(Map<String, dynamic> json) {
  return _RuleMutationResponse.fromJson(json);
}

/// @nodoc
mixin _$RuleMutationResponse {
  RuleDto get rule => throw _privateConstructorUsedError;
  WalletDto get wallet => throw _privateConstructorUsedError;
  HouseholdDto get household => throw _privateConstructorUsedError;

  /// Serializes this RuleMutationResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RuleMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RuleMutationResponseCopyWith<RuleMutationResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RuleMutationResponseCopyWith<$Res> {
  factory $RuleMutationResponseCopyWith(RuleMutationResponse value,
          $Res Function(RuleMutationResponse) then) =
      _$RuleMutationResponseCopyWithImpl<$Res, RuleMutationResponse>;
  @useResult
  $Res call({RuleDto rule, WalletDto wallet, HouseholdDto household});

  $RuleDtoCopyWith<$Res> get rule;
  $WalletDtoCopyWith<$Res> get wallet;
  $HouseholdDtoCopyWith<$Res> get household;
}

/// @nodoc
class _$RuleMutationResponseCopyWithImpl<$Res,
        $Val extends RuleMutationResponse>
    implements $RuleMutationResponseCopyWith<$Res> {
  _$RuleMutationResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RuleMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rule = null,
    Object? wallet = null,
    Object? household = null,
  }) {
    return _then(_value.copyWith(
      rule: null == rule
          ? _value.rule
          : rule // ignore: cast_nullable_to_non_nullable
              as RuleDto,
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

  /// Create a copy of RuleMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RuleDtoCopyWith<$Res> get rule {
    return $RuleDtoCopyWith<$Res>(_value.rule, (value) {
      return _then(_value.copyWith(rule: value) as $Val);
    });
  }

  /// Create a copy of RuleMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WalletDtoCopyWith<$Res> get wallet {
    return $WalletDtoCopyWith<$Res>(_value.wallet, (value) {
      return _then(_value.copyWith(wallet: value) as $Val);
    });
  }

  /// Create a copy of RuleMutationResponse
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
abstract class _$$RuleMutationResponseImplCopyWith<$Res>
    implements $RuleMutationResponseCopyWith<$Res> {
  factory _$$RuleMutationResponseImplCopyWith(_$RuleMutationResponseImpl value,
          $Res Function(_$RuleMutationResponseImpl) then) =
      __$$RuleMutationResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({RuleDto rule, WalletDto wallet, HouseholdDto household});

  @override
  $RuleDtoCopyWith<$Res> get rule;
  @override
  $WalletDtoCopyWith<$Res> get wallet;
  @override
  $HouseholdDtoCopyWith<$Res> get household;
}

/// @nodoc
class __$$RuleMutationResponseImplCopyWithImpl<$Res>
    extends _$RuleMutationResponseCopyWithImpl<$Res, _$RuleMutationResponseImpl>
    implements _$$RuleMutationResponseImplCopyWith<$Res> {
  __$$RuleMutationResponseImplCopyWithImpl(_$RuleMutationResponseImpl _value,
      $Res Function(_$RuleMutationResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of RuleMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? rule = null,
    Object? wallet = null,
    Object? household = null,
  }) {
    return _then(_$RuleMutationResponseImpl(
      rule: null == rule
          ? _value.rule
          : rule // ignore: cast_nullable_to_non_nullable
              as RuleDto,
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
class _$RuleMutationResponseImpl implements _RuleMutationResponse {
  const _$RuleMutationResponseImpl(
      {required this.rule, required this.wallet, required this.household});

  factory _$RuleMutationResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$RuleMutationResponseImplFromJson(json);

  @override
  final RuleDto rule;
  @override
  final WalletDto wallet;
  @override
  final HouseholdDto household;

  @override
  String toString() {
    return 'RuleMutationResponse(rule: $rule, wallet: $wallet, household: $household)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RuleMutationResponseImpl &&
            (identical(other.rule, rule) || other.rule == rule) &&
            (identical(other.wallet, wallet) || other.wallet == wallet) &&
            (identical(other.household, household) ||
                other.household == household));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, rule, wallet, household);

  /// Create a copy of RuleMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RuleMutationResponseImplCopyWith<_$RuleMutationResponseImpl>
      get copyWith =>
          __$$RuleMutationResponseImplCopyWithImpl<_$RuleMutationResponseImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RuleMutationResponseImplToJson(
      this,
    );
  }
}

abstract class _RuleMutationResponse implements RuleMutationResponse {
  const factory _RuleMutationResponse(
      {required final RuleDto rule,
      required final WalletDto wallet,
      required final HouseholdDto household}) = _$RuleMutationResponseImpl;

  factory _RuleMutationResponse.fromJson(Map<String, dynamic> json) =
      _$RuleMutationResponseImpl.fromJson;

  @override
  RuleDto get rule;
  @override
  WalletDto get wallet;
  @override
  HouseholdDto get household;

  /// Create a copy of RuleMutationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RuleMutationResponseImplCopyWith<_$RuleMutationResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}
