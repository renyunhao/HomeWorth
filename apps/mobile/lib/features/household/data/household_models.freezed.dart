// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'household_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

MemberDto _$MemberDtoFromJson(Map<String, dynamic> json) {
  return _MemberDto.fromJson(json);
}

/// @nodoc
mixin _$MemberDto {
  String get userId => throw _privateConstructorUsedError;
  String get nickname => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  int get balance => throw _privateConstructorUsedError;
  DateTime get joinedAt => throw _privateConstructorUsedError;

  /// Serializes this MemberDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MemberDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemberDtoCopyWith<MemberDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MemberDtoCopyWith<$Res> {
  factory $MemberDtoCopyWith(MemberDto value, $Res Function(MemberDto) then) =
      _$MemberDtoCopyWithImpl<$Res, MemberDto>;
  @useResult
  $Res call(
      {String userId,
      String nickname,
      String role,
      int balance,
      DateTime joinedAt});
}

/// @nodoc
class _$MemberDtoCopyWithImpl<$Res, $Val extends MemberDto>
    implements $MemberDtoCopyWith<$Res> {
  _$MemberDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MemberDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? nickname = null,
    Object? role = null,
    Object? balance = null,
    Object? joinedAt = null,
  }) {
    return _then(_value.copyWith(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      nickname: null == nickname
          ? _value.nickname
          : nickname // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      balance: null == balance
          ? _value.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as int,
      joinedAt: null == joinedAt
          ? _value.joinedAt
          : joinedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MemberDtoImplCopyWith<$Res>
    implements $MemberDtoCopyWith<$Res> {
  factory _$$MemberDtoImplCopyWith(
          _$MemberDtoImpl value, $Res Function(_$MemberDtoImpl) then) =
      __$$MemberDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String userId,
      String nickname,
      String role,
      int balance,
      DateTime joinedAt});
}

/// @nodoc
class __$$MemberDtoImplCopyWithImpl<$Res>
    extends _$MemberDtoCopyWithImpl<$Res, _$MemberDtoImpl>
    implements _$$MemberDtoImplCopyWith<$Res> {
  __$$MemberDtoImplCopyWithImpl(
      _$MemberDtoImpl _value, $Res Function(_$MemberDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of MemberDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? nickname = null,
    Object? role = null,
    Object? balance = null,
    Object? joinedAt = null,
  }) {
    return _then(_$MemberDtoImpl(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      nickname: null == nickname
          ? _value.nickname
          : nickname // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      balance: null == balance
          ? _value.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as int,
      joinedAt: null == joinedAt
          ? _value.joinedAt
          : joinedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MemberDtoImpl implements _MemberDto {
  const _$MemberDtoImpl(
      {required this.userId,
      required this.nickname,
      required this.role,
      required this.balance,
      required this.joinedAt});

  factory _$MemberDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MemberDtoImplFromJson(json);

  @override
  final String userId;
  @override
  final String nickname;
  @override
  final String role;
  @override
  final int balance;
  @override
  final DateTime joinedAt;

  @override
  String toString() {
    return 'MemberDto(userId: $userId, nickname: $nickname, role: $role, balance: $balance, joinedAt: $joinedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemberDtoImpl &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.nickname, nickname) ||
                other.nickname == nickname) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.balance, balance) || other.balance == balance) &&
            (identical(other.joinedAt, joinedAt) ||
                other.joinedAt == joinedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, userId, nickname, role, balance, joinedAt);

  /// Create a copy of MemberDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemberDtoImplCopyWith<_$MemberDtoImpl> get copyWith =>
      __$$MemberDtoImplCopyWithImpl<_$MemberDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MemberDtoImplToJson(
      this,
    );
  }
}

abstract class _MemberDto implements MemberDto {
  const factory _MemberDto(
      {required final String userId,
      required final String nickname,
      required final String role,
      required final int balance,
      required final DateTime joinedAt}) = _$MemberDtoImpl;

  factory _MemberDto.fromJson(Map<String, dynamic> json) =
      _$MemberDtoImpl.fromJson;

  @override
  String get userId;
  @override
  String get nickname;
  @override
  String get role;
  @override
  int get balance;
  @override
  DateTime get joinedAt;

  /// Create a copy of MemberDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemberDtoImplCopyWith<_$MemberDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

HouseholdDto _$HouseholdDtoFromJson(Map<String, dynamic> json) {
  return _HouseholdDto.fromJson(json);
}

/// @nodoc
mixin _$HouseholdDto {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get inviteCode => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  List<MemberDto> get members => throw _privateConstructorUsedError;

  /// Serializes this HouseholdDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HouseholdDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HouseholdDtoCopyWith<HouseholdDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HouseholdDtoCopyWith<$Res> {
  factory $HouseholdDtoCopyWith(
          HouseholdDto value, $Res Function(HouseholdDto) then) =
      _$HouseholdDtoCopyWithImpl<$Res, HouseholdDto>;
  @useResult
  $Res call(
      {String id,
      String name,
      String inviteCode,
      DateTime createdAt,
      List<MemberDto> members});
}

/// @nodoc
class _$HouseholdDtoCopyWithImpl<$Res, $Val extends HouseholdDto>
    implements $HouseholdDtoCopyWith<$Res> {
  _$HouseholdDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HouseholdDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? inviteCode = null,
    Object? createdAt = null,
    Object? members = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      inviteCode: null == inviteCode
          ? _value.inviteCode
          : inviteCode // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      members: null == members
          ? _value.members
          : members // ignore: cast_nullable_to_non_nullable
              as List<MemberDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$HouseholdDtoImplCopyWith<$Res>
    implements $HouseholdDtoCopyWith<$Res> {
  factory _$$HouseholdDtoImplCopyWith(
          _$HouseholdDtoImpl value, $Res Function(_$HouseholdDtoImpl) then) =
      __$$HouseholdDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String inviteCode,
      DateTime createdAt,
      List<MemberDto> members});
}

/// @nodoc
class __$$HouseholdDtoImplCopyWithImpl<$Res>
    extends _$HouseholdDtoCopyWithImpl<$Res, _$HouseholdDtoImpl>
    implements _$$HouseholdDtoImplCopyWith<$Res> {
  __$$HouseholdDtoImplCopyWithImpl(
      _$HouseholdDtoImpl _value, $Res Function(_$HouseholdDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of HouseholdDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? inviteCode = null,
    Object? createdAt = null,
    Object? members = null,
  }) {
    return _then(_$HouseholdDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      inviteCode: null == inviteCode
          ? _value.inviteCode
          : inviteCode // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      members: null == members
          ? _value._members
          : members // ignore: cast_nullable_to_non_nullable
              as List<MemberDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$HouseholdDtoImpl implements _HouseholdDto {
  const _$HouseholdDtoImpl(
      {required this.id,
      required this.name,
      required this.inviteCode,
      required this.createdAt,
      required final List<MemberDto> members})
      : _members = members;

  factory _$HouseholdDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$HouseholdDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String inviteCode;
  @override
  final DateTime createdAt;
  final List<MemberDto> _members;
  @override
  List<MemberDto> get members {
    if (_members is EqualUnmodifiableListView) return _members;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_members);
  }

  @override
  String toString() {
    return 'HouseholdDto(id: $id, name: $name, inviteCode: $inviteCode, createdAt: $createdAt, members: $members)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HouseholdDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.inviteCode, inviteCode) ||
                other.inviteCode == inviteCode) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            const DeepCollectionEquality().equals(other._members, _members));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, inviteCode, createdAt,
      const DeepCollectionEquality().hash(_members));

  /// Create a copy of HouseholdDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HouseholdDtoImplCopyWith<_$HouseholdDtoImpl> get copyWith =>
      __$$HouseholdDtoImplCopyWithImpl<_$HouseholdDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HouseholdDtoImplToJson(
      this,
    );
  }
}

abstract class _HouseholdDto implements HouseholdDto {
  const factory _HouseholdDto(
      {required final String id,
      required final String name,
      required final String inviteCode,
      required final DateTime createdAt,
      required final List<MemberDto> members}) = _$HouseholdDtoImpl;

  factory _HouseholdDto.fromJson(Map<String, dynamic> json) =
      _$HouseholdDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get inviteCode;
  @override
  DateTime get createdAt;
  @override
  List<MemberDto> get members;

  /// Create a copy of HouseholdDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HouseholdDtoImplCopyWith<_$HouseholdDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

HouseholdResponse _$HouseholdResponseFromJson(Map<String, dynamic> json) {
  return _HouseholdResponse.fromJson(json);
}

/// @nodoc
mixin _$HouseholdResponse {
  HouseholdDto get household => throw _privateConstructorUsedError;
  WalletDto get wallet => throw _privateConstructorUsedError;

  /// Serializes this HouseholdResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HouseholdResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HouseholdResponseCopyWith<HouseholdResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HouseholdResponseCopyWith<$Res> {
  factory $HouseholdResponseCopyWith(
          HouseholdResponse value, $Res Function(HouseholdResponse) then) =
      _$HouseholdResponseCopyWithImpl<$Res, HouseholdResponse>;
  @useResult
  $Res call({HouseholdDto household, WalletDto wallet});

  $HouseholdDtoCopyWith<$Res> get household;
  $WalletDtoCopyWith<$Res> get wallet;
}

/// @nodoc
class _$HouseholdResponseCopyWithImpl<$Res, $Val extends HouseholdResponse>
    implements $HouseholdResponseCopyWith<$Res> {
  _$HouseholdResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HouseholdResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? household = null,
    Object? wallet = null,
  }) {
    return _then(_value.copyWith(
      household: null == household
          ? _value.household
          : household // ignore: cast_nullable_to_non_nullable
              as HouseholdDto,
      wallet: null == wallet
          ? _value.wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as WalletDto,
    ) as $Val);
  }

  /// Create a copy of HouseholdResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HouseholdDtoCopyWith<$Res> get household {
    return $HouseholdDtoCopyWith<$Res>(_value.household, (value) {
      return _then(_value.copyWith(household: value) as $Val);
    });
  }

  /// Create a copy of HouseholdResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WalletDtoCopyWith<$Res> get wallet {
    return $WalletDtoCopyWith<$Res>(_value.wallet, (value) {
      return _then(_value.copyWith(wallet: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$HouseholdResponseImplCopyWith<$Res>
    implements $HouseholdResponseCopyWith<$Res> {
  factory _$$HouseholdResponseImplCopyWith(_$HouseholdResponseImpl value,
          $Res Function(_$HouseholdResponseImpl) then) =
      __$$HouseholdResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({HouseholdDto household, WalletDto wallet});

  @override
  $HouseholdDtoCopyWith<$Res> get household;
  @override
  $WalletDtoCopyWith<$Res> get wallet;
}

/// @nodoc
class __$$HouseholdResponseImplCopyWithImpl<$Res>
    extends _$HouseholdResponseCopyWithImpl<$Res, _$HouseholdResponseImpl>
    implements _$$HouseholdResponseImplCopyWith<$Res> {
  __$$HouseholdResponseImplCopyWithImpl(_$HouseholdResponseImpl _value,
      $Res Function(_$HouseholdResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of HouseholdResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? household = null,
    Object? wallet = null,
  }) {
    return _then(_$HouseholdResponseImpl(
      household: null == household
          ? _value.household
          : household // ignore: cast_nullable_to_non_nullable
              as HouseholdDto,
      wallet: null == wallet
          ? _value.wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as WalletDto,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$HouseholdResponseImpl implements _HouseholdResponse {
  const _$HouseholdResponseImpl(
      {required this.household, required this.wallet});

  factory _$HouseholdResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$HouseholdResponseImplFromJson(json);

  @override
  final HouseholdDto household;
  @override
  final WalletDto wallet;

  @override
  String toString() {
    return 'HouseholdResponse(household: $household, wallet: $wallet)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HouseholdResponseImpl &&
            (identical(other.household, household) ||
                other.household == household) &&
            (identical(other.wallet, wallet) || other.wallet == wallet));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, household, wallet);

  /// Create a copy of HouseholdResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HouseholdResponseImplCopyWith<_$HouseholdResponseImpl> get copyWith =>
      __$$HouseholdResponseImplCopyWithImpl<_$HouseholdResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HouseholdResponseImplToJson(
      this,
    );
  }
}

abstract class _HouseholdResponse implements HouseholdResponse {
  const factory _HouseholdResponse(
      {required final HouseholdDto household,
      required final WalletDto wallet}) = _$HouseholdResponseImpl;

  factory _HouseholdResponse.fromJson(Map<String, dynamic> json) =
      _$HouseholdResponseImpl.fromJson;

  @override
  HouseholdDto get household;
  @override
  WalletDto get wallet;

  /// Create a copy of HouseholdResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HouseholdResponseImplCopyWith<_$HouseholdResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
