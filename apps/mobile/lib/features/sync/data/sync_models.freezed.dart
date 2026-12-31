// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SyncSnapshot _$SyncSnapshotFromJson(Map<String, dynamic> json) {
  return _SyncSnapshot.fromJson(json);
}

/// @nodoc
mixin _$SyncSnapshot {
  DateTime get serverTimeUtc => throw _privateConstructorUsedError;
  UserDto get user => throw _privateConstructorUsedError;
  HouseholdDto? get household => throw _privateConstructorUsedError;
  WalletDto? get wallet => throw _privateConstructorUsedError;
  List<TaskTemplate> get templates => throw _privateConstructorUsedError;
  List<OrderSummaryDto> get orders => throw _privateConstructorUsedError;
  List<RuleSummaryDto> get rules => throw _privateConstructorUsedError;
  NotificationListResponse get notifications =>
      throw _privateConstructorUsedError;

  /// Serializes this SyncSnapshot to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SyncSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SyncSnapshotCopyWith<SyncSnapshot> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SyncSnapshotCopyWith<$Res> {
  factory $SyncSnapshotCopyWith(
          SyncSnapshot value, $Res Function(SyncSnapshot) then) =
      _$SyncSnapshotCopyWithImpl<$Res, SyncSnapshot>;
  @useResult
  $Res call(
      {DateTime serverTimeUtc,
      UserDto user,
      HouseholdDto? household,
      WalletDto? wallet,
      List<TaskTemplate> templates,
      List<OrderSummaryDto> orders,
      List<RuleSummaryDto> rules,
      NotificationListResponse notifications});

  $UserDtoCopyWith<$Res> get user;
  $HouseholdDtoCopyWith<$Res>? get household;
  $WalletDtoCopyWith<$Res>? get wallet;
  $NotificationListResponseCopyWith<$Res> get notifications;
}

/// @nodoc
class _$SyncSnapshotCopyWithImpl<$Res, $Val extends SyncSnapshot>
    implements $SyncSnapshotCopyWith<$Res> {
  _$SyncSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SyncSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? serverTimeUtc = null,
    Object? user = null,
    Object? household = freezed,
    Object? wallet = freezed,
    Object? templates = null,
    Object? orders = null,
    Object? rules = null,
    Object? notifications = null,
  }) {
    return _then(_value.copyWith(
      serverTimeUtc: null == serverTimeUtc
          ? _value.serverTimeUtc
          : serverTimeUtc // ignore: cast_nullable_to_non_nullable
              as DateTime,
      user: null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserDto,
      household: freezed == household
          ? _value.household
          : household // ignore: cast_nullable_to_non_nullable
              as HouseholdDto?,
      wallet: freezed == wallet
          ? _value.wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as WalletDto?,
      templates: null == templates
          ? _value.templates
          : templates // ignore: cast_nullable_to_non_nullable
              as List<TaskTemplate>,
      orders: null == orders
          ? _value.orders
          : orders // ignore: cast_nullable_to_non_nullable
              as List<OrderSummaryDto>,
      rules: null == rules
          ? _value.rules
          : rules // ignore: cast_nullable_to_non_nullable
              as List<RuleSummaryDto>,
      notifications: null == notifications
          ? _value.notifications
          : notifications // ignore: cast_nullable_to_non_nullable
              as NotificationListResponse,
    ) as $Val);
  }

  /// Create a copy of SyncSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserDtoCopyWith<$Res> get user {
    return $UserDtoCopyWith<$Res>(_value.user, (value) {
      return _then(_value.copyWith(user: value) as $Val);
    });
  }

  /// Create a copy of SyncSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HouseholdDtoCopyWith<$Res>? get household {
    if (_value.household == null) {
      return null;
    }

    return $HouseholdDtoCopyWith<$Res>(_value.household!, (value) {
      return _then(_value.copyWith(household: value) as $Val);
    });
  }

  /// Create a copy of SyncSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WalletDtoCopyWith<$Res>? get wallet {
    if (_value.wallet == null) {
      return null;
    }

    return $WalletDtoCopyWith<$Res>(_value.wallet!, (value) {
      return _then(_value.copyWith(wallet: value) as $Val);
    });
  }

  /// Create a copy of SyncSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $NotificationListResponseCopyWith<$Res> get notifications {
    return $NotificationListResponseCopyWith<$Res>(_value.notifications,
        (value) {
      return _then(_value.copyWith(notifications: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$SyncSnapshotImplCopyWith<$Res>
    implements $SyncSnapshotCopyWith<$Res> {
  factory _$$SyncSnapshotImplCopyWith(
          _$SyncSnapshotImpl value, $Res Function(_$SyncSnapshotImpl) then) =
      __$$SyncSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DateTime serverTimeUtc,
      UserDto user,
      HouseholdDto? household,
      WalletDto? wallet,
      List<TaskTemplate> templates,
      List<OrderSummaryDto> orders,
      List<RuleSummaryDto> rules,
      NotificationListResponse notifications});

  @override
  $UserDtoCopyWith<$Res> get user;
  @override
  $HouseholdDtoCopyWith<$Res>? get household;
  @override
  $WalletDtoCopyWith<$Res>? get wallet;
  @override
  $NotificationListResponseCopyWith<$Res> get notifications;
}

/// @nodoc
class __$$SyncSnapshotImplCopyWithImpl<$Res>
    extends _$SyncSnapshotCopyWithImpl<$Res, _$SyncSnapshotImpl>
    implements _$$SyncSnapshotImplCopyWith<$Res> {
  __$$SyncSnapshotImplCopyWithImpl(
      _$SyncSnapshotImpl _value, $Res Function(_$SyncSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of SyncSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? serverTimeUtc = null,
    Object? user = null,
    Object? household = freezed,
    Object? wallet = freezed,
    Object? templates = null,
    Object? orders = null,
    Object? rules = null,
    Object? notifications = null,
  }) {
    return _then(_$SyncSnapshotImpl(
      serverTimeUtc: null == serverTimeUtc
          ? _value.serverTimeUtc
          : serverTimeUtc // ignore: cast_nullable_to_non_nullable
              as DateTime,
      user: null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserDto,
      household: freezed == household
          ? _value.household
          : household // ignore: cast_nullable_to_non_nullable
              as HouseholdDto?,
      wallet: freezed == wallet
          ? _value.wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as WalletDto?,
      templates: null == templates
          ? _value._templates
          : templates // ignore: cast_nullable_to_non_nullable
              as List<TaskTemplate>,
      orders: null == orders
          ? _value._orders
          : orders // ignore: cast_nullable_to_non_nullable
              as List<OrderSummaryDto>,
      rules: null == rules
          ? _value._rules
          : rules // ignore: cast_nullable_to_non_nullable
              as List<RuleSummaryDto>,
      notifications: null == notifications
          ? _value.notifications
          : notifications // ignore: cast_nullable_to_non_nullable
              as NotificationListResponse,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SyncSnapshotImpl implements _SyncSnapshot {
  const _$SyncSnapshotImpl(
      {required this.serverTimeUtc,
      required this.user,
      this.household,
      this.wallet,
      final List<TaskTemplate> templates = const <TaskTemplate>[],
      final List<OrderSummaryDto> orders = const <OrderSummaryDto>[],
      final List<RuleSummaryDto> rules = const <RuleSummaryDto>[],
      required this.notifications})
      : _templates = templates,
        _orders = orders,
        _rules = rules;

  factory _$SyncSnapshotImpl.fromJson(Map<String, dynamic> json) =>
      _$$SyncSnapshotImplFromJson(json);

  @override
  final DateTime serverTimeUtc;
  @override
  final UserDto user;
  @override
  final HouseholdDto? household;
  @override
  final WalletDto? wallet;
  final List<TaskTemplate> _templates;
  @override
  @JsonKey()
  List<TaskTemplate> get templates {
    if (_templates is EqualUnmodifiableListView) return _templates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_templates);
  }

  final List<OrderSummaryDto> _orders;
  @override
  @JsonKey()
  List<OrderSummaryDto> get orders {
    if (_orders is EqualUnmodifiableListView) return _orders;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_orders);
  }

  final List<RuleSummaryDto> _rules;
  @override
  @JsonKey()
  List<RuleSummaryDto> get rules {
    if (_rules is EqualUnmodifiableListView) return _rules;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_rules);
  }

  @override
  final NotificationListResponse notifications;

  @override
  String toString() {
    return 'SyncSnapshot(serverTimeUtc: $serverTimeUtc, user: $user, household: $household, wallet: $wallet, templates: $templates, orders: $orders, rules: $rules, notifications: $notifications)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SyncSnapshotImpl &&
            (identical(other.serverTimeUtc, serverTimeUtc) ||
                other.serverTimeUtc == serverTimeUtc) &&
            (identical(other.user, user) || other.user == user) &&
            (identical(other.household, household) ||
                other.household == household) &&
            (identical(other.wallet, wallet) || other.wallet == wallet) &&
            const DeepCollectionEquality()
                .equals(other._templates, _templates) &&
            const DeepCollectionEquality().equals(other._orders, _orders) &&
            const DeepCollectionEquality().equals(other._rules, _rules) &&
            (identical(other.notifications, notifications) ||
                other.notifications == notifications));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      serverTimeUtc,
      user,
      household,
      wallet,
      const DeepCollectionEquality().hash(_templates),
      const DeepCollectionEquality().hash(_orders),
      const DeepCollectionEquality().hash(_rules),
      notifications);

  /// Create a copy of SyncSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SyncSnapshotImplCopyWith<_$SyncSnapshotImpl> get copyWith =>
      __$$SyncSnapshotImplCopyWithImpl<_$SyncSnapshotImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SyncSnapshotImplToJson(
      this,
    );
  }
}

abstract class _SyncSnapshot implements SyncSnapshot {
  const factory _SyncSnapshot(
          {required final DateTime serverTimeUtc,
          required final UserDto user,
          final HouseholdDto? household,
          final WalletDto? wallet,
          final List<TaskTemplate> templates,
          final List<OrderSummaryDto> orders,
          final List<RuleSummaryDto> rules,
          required final NotificationListResponse notifications}) =
      _$SyncSnapshotImpl;

  factory _SyncSnapshot.fromJson(Map<String, dynamic> json) =
      _$SyncSnapshotImpl.fromJson;

  @override
  DateTime get serverTimeUtc;
  @override
  UserDto get user;
  @override
  HouseholdDto? get household;
  @override
  WalletDto? get wallet;
  @override
  List<TaskTemplate> get templates;
  @override
  List<OrderSummaryDto> get orders;
  @override
  List<RuleSummaryDto> get rules;
  @override
  NotificationListResponse get notifications;

  /// Create a copy of SyncSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SyncSnapshotImplCopyWith<_$SyncSnapshotImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
