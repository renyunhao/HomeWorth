// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wallet_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WalletDto _$WalletDtoFromJson(Map<String, dynamic> json) {
  return _WalletDto.fromJson(json);
}

/// @nodoc
mixin _$WalletDto {
  int get availableBalance => throw _privateConstructorUsedError;
  int get escrowedAmount => throw _privateConstructorUsedError;

  /// Serializes this WalletDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WalletDtoCopyWith<WalletDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WalletDtoCopyWith<$Res> {
  factory $WalletDtoCopyWith(WalletDto value, $Res Function(WalletDto) then) =
      _$WalletDtoCopyWithImpl<$Res, WalletDto>;
  @useResult
  $Res call({int availableBalance, int escrowedAmount});
}

/// @nodoc
class _$WalletDtoCopyWithImpl<$Res, $Val extends WalletDto>
    implements $WalletDtoCopyWith<$Res> {
  _$WalletDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? availableBalance = null,
    Object? escrowedAmount = null,
  }) {
    return _then(_value.copyWith(
      availableBalance: null == availableBalance
          ? _value.availableBalance
          : availableBalance // ignore: cast_nullable_to_non_nullable
              as int,
      escrowedAmount: null == escrowedAmount
          ? _value.escrowedAmount
          : escrowedAmount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WalletDtoImplCopyWith<$Res>
    implements $WalletDtoCopyWith<$Res> {
  factory _$$WalletDtoImplCopyWith(
          _$WalletDtoImpl value, $Res Function(_$WalletDtoImpl) then) =
      __$$WalletDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int availableBalance, int escrowedAmount});
}

/// @nodoc
class __$$WalletDtoImplCopyWithImpl<$Res>
    extends _$WalletDtoCopyWithImpl<$Res, _$WalletDtoImpl>
    implements _$$WalletDtoImplCopyWith<$Res> {
  __$$WalletDtoImplCopyWithImpl(
      _$WalletDtoImpl _value, $Res Function(_$WalletDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? availableBalance = null,
    Object? escrowedAmount = null,
  }) {
    return _then(_$WalletDtoImpl(
      availableBalance: null == availableBalance
          ? _value.availableBalance
          : availableBalance // ignore: cast_nullable_to_non_nullable
              as int,
      escrowedAmount: null == escrowedAmount
          ? _value.escrowedAmount
          : escrowedAmount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WalletDtoImpl implements _WalletDto {
  const _$WalletDtoImpl(
      {required this.availableBalance, required this.escrowedAmount});

  factory _$WalletDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$WalletDtoImplFromJson(json);

  @override
  final int availableBalance;
  @override
  final int escrowedAmount;

  @override
  String toString() {
    return 'WalletDto(availableBalance: $availableBalance, escrowedAmount: $escrowedAmount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WalletDtoImpl &&
            (identical(other.availableBalance, availableBalance) ||
                other.availableBalance == availableBalance) &&
            (identical(other.escrowedAmount, escrowedAmount) ||
                other.escrowedAmount == escrowedAmount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, availableBalance, escrowedAmount);

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WalletDtoImplCopyWith<_$WalletDtoImpl> get copyWith =>
      __$$WalletDtoImplCopyWithImpl<_$WalletDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WalletDtoImplToJson(
      this,
    );
  }
}

abstract class _WalletDto implements WalletDto {
  const factory _WalletDto(
      {required final int availableBalance,
      required final int escrowedAmount}) = _$WalletDtoImpl;

  factory _WalletDto.fromJson(Map<String, dynamic> json) =
      _$WalletDtoImpl.fromJson;

  @override
  int get availableBalance;
  @override
  int get escrowedAmount;

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WalletDtoImplCopyWith<_$WalletDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

LedgerEntryDto _$LedgerEntryDtoFromJson(Map<String, dynamic> json) {
  return _LedgerEntryDto.fromJson(json);
}

/// @nodoc
mixin _$LedgerEntryDto {
  String get id => throw _privateConstructorUsedError;
  String get txnId => throw _privateConstructorUsedError;
  String get transactionType => throw _privateConstructorUsedError;
  int get amount => throw _privateConstructorUsedError;
  int get balanceAfter => throw _privateConstructorUsedError;
  String get refType => throw _privateConstructorUsedError;
  String get refId => throw _privateConstructorUsedError;
  String? get orderTitle => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this LedgerEntryDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LedgerEntryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LedgerEntryDtoCopyWith<LedgerEntryDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LedgerEntryDtoCopyWith<$Res> {
  factory $LedgerEntryDtoCopyWith(
          LedgerEntryDto value, $Res Function(LedgerEntryDto) then) =
      _$LedgerEntryDtoCopyWithImpl<$Res, LedgerEntryDto>;
  @useResult
  $Res call(
      {String id,
      String txnId,
      String transactionType,
      int amount,
      int balanceAfter,
      String refType,
      String refId,
      String? orderTitle,
      DateTime createdAt});
}

/// @nodoc
class _$LedgerEntryDtoCopyWithImpl<$Res, $Val extends LedgerEntryDto>
    implements $LedgerEntryDtoCopyWith<$Res> {
  _$LedgerEntryDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LedgerEntryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? txnId = null,
    Object? transactionType = null,
    Object? amount = null,
    Object? balanceAfter = null,
    Object? refType = null,
    Object? refId = null,
    Object? orderTitle = freezed,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      txnId: null == txnId
          ? _value.txnId
          : txnId // ignore: cast_nullable_to_non_nullable
              as String,
      transactionType: null == transactionType
          ? _value.transactionType
          : transactionType // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as int,
      balanceAfter: null == balanceAfter
          ? _value.balanceAfter
          : balanceAfter // ignore: cast_nullable_to_non_nullable
              as int,
      refType: null == refType
          ? _value.refType
          : refType // ignore: cast_nullable_to_non_nullable
              as String,
      refId: null == refId
          ? _value.refId
          : refId // ignore: cast_nullable_to_non_nullable
              as String,
      orderTitle: freezed == orderTitle
          ? _value.orderTitle
          : orderTitle // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LedgerEntryDtoImplCopyWith<$Res>
    implements $LedgerEntryDtoCopyWith<$Res> {
  factory _$$LedgerEntryDtoImplCopyWith(_$LedgerEntryDtoImpl value,
          $Res Function(_$LedgerEntryDtoImpl) then) =
      __$$LedgerEntryDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String txnId,
      String transactionType,
      int amount,
      int balanceAfter,
      String refType,
      String refId,
      String? orderTitle,
      DateTime createdAt});
}

/// @nodoc
class __$$LedgerEntryDtoImplCopyWithImpl<$Res>
    extends _$LedgerEntryDtoCopyWithImpl<$Res, _$LedgerEntryDtoImpl>
    implements _$$LedgerEntryDtoImplCopyWith<$Res> {
  __$$LedgerEntryDtoImplCopyWithImpl(
      _$LedgerEntryDtoImpl _value, $Res Function(_$LedgerEntryDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of LedgerEntryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? txnId = null,
    Object? transactionType = null,
    Object? amount = null,
    Object? balanceAfter = null,
    Object? refType = null,
    Object? refId = null,
    Object? orderTitle = freezed,
    Object? createdAt = null,
  }) {
    return _then(_$LedgerEntryDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      txnId: null == txnId
          ? _value.txnId
          : txnId // ignore: cast_nullable_to_non_nullable
              as String,
      transactionType: null == transactionType
          ? _value.transactionType
          : transactionType // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as int,
      balanceAfter: null == balanceAfter
          ? _value.balanceAfter
          : balanceAfter // ignore: cast_nullable_to_non_nullable
              as int,
      refType: null == refType
          ? _value.refType
          : refType // ignore: cast_nullable_to_non_nullable
              as String,
      refId: null == refId
          ? _value.refId
          : refId // ignore: cast_nullable_to_non_nullable
              as String,
      orderTitle: freezed == orderTitle
          ? _value.orderTitle
          : orderTitle // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LedgerEntryDtoImpl implements _LedgerEntryDto {
  const _$LedgerEntryDtoImpl(
      {required this.id,
      required this.txnId,
      required this.transactionType,
      required this.amount,
      required this.balanceAfter,
      required this.refType,
      required this.refId,
      this.orderTitle,
      required this.createdAt});

  factory _$LedgerEntryDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$LedgerEntryDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String txnId;
  @override
  final String transactionType;
  @override
  final int amount;
  @override
  final int balanceAfter;
  @override
  final String refType;
  @override
  final String refId;
  @override
  final String? orderTitle;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'LedgerEntryDto(id: $id, txnId: $txnId, transactionType: $transactionType, amount: $amount, balanceAfter: $balanceAfter, refType: $refType, refId: $refId, orderTitle: $orderTitle, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LedgerEntryDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.txnId, txnId) || other.txnId == txnId) &&
            (identical(other.transactionType, transactionType) ||
                other.transactionType == transactionType) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.balanceAfter, balanceAfter) ||
                other.balanceAfter == balanceAfter) &&
            (identical(other.refType, refType) || other.refType == refType) &&
            (identical(other.refId, refId) || other.refId == refId) &&
            (identical(other.orderTitle, orderTitle) ||
                other.orderTitle == orderTitle) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, txnId, transactionType,
      amount, balanceAfter, refType, refId, orderTitle, createdAt);

  /// Create a copy of LedgerEntryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LedgerEntryDtoImplCopyWith<_$LedgerEntryDtoImpl> get copyWith =>
      __$$LedgerEntryDtoImplCopyWithImpl<_$LedgerEntryDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LedgerEntryDtoImplToJson(
      this,
    );
  }
}

abstract class _LedgerEntryDto implements LedgerEntryDto {
  const factory _LedgerEntryDto(
      {required final String id,
      required final String txnId,
      required final String transactionType,
      required final int amount,
      required final int balanceAfter,
      required final String refType,
      required final String refId,
      final String? orderTitle,
      required final DateTime createdAt}) = _$LedgerEntryDtoImpl;

  factory _LedgerEntryDto.fromJson(Map<String, dynamic> json) =
      _$LedgerEntryDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get txnId;
  @override
  String get transactionType;
  @override
  int get amount;
  @override
  int get balanceAfter;
  @override
  String get refType;
  @override
  String get refId;
  @override
  String? get orderTitle;
  @override
  DateTime get createdAt;

  /// Create a copy of LedgerEntryDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LedgerEntryDtoImplCopyWith<_$LedgerEntryDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

LedgerResponse _$LedgerResponseFromJson(Map<String, dynamic> json) {
  return _LedgerResponse.fromJson(json);
}

/// @nodoc
mixin _$LedgerResponse {
  List<LedgerEntryDto> get items => throw _privateConstructorUsedError;
  WalletDto get wallet => throw _privateConstructorUsedError;

  /// Serializes this LedgerResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LedgerResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LedgerResponseCopyWith<LedgerResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LedgerResponseCopyWith<$Res> {
  factory $LedgerResponseCopyWith(
          LedgerResponse value, $Res Function(LedgerResponse) then) =
      _$LedgerResponseCopyWithImpl<$Res, LedgerResponse>;
  @useResult
  $Res call({List<LedgerEntryDto> items, WalletDto wallet});

  $WalletDtoCopyWith<$Res> get wallet;
}

/// @nodoc
class _$LedgerResponseCopyWithImpl<$Res, $Val extends LedgerResponse>
    implements $LedgerResponseCopyWith<$Res> {
  _$LedgerResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LedgerResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? wallet = null,
  }) {
    return _then(_value.copyWith(
      items: null == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<LedgerEntryDto>,
      wallet: null == wallet
          ? _value.wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as WalletDto,
    ) as $Val);
  }

  /// Create a copy of LedgerResponse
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
abstract class _$$LedgerResponseImplCopyWith<$Res>
    implements $LedgerResponseCopyWith<$Res> {
  factory _$$LedgerResponseImplCopyWith(_$LedgerResponseImpl value,
          $Res Function(_$LedgerResponseImpl) then) =
      __$$LedgerResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<LedgerEntryDto> items, WalletDto wallet});

  @override
  $WalletDtoCopyWith<$Res> get wallet;
}

/// @nodoc
class __$$LedgerResponseImplCopyWithImpl<$Res>
    extends _$LedgerResponseCopyWithImpl<$Res, _$LedgerResponseImpl>
    implements _$$LedgerResponseImplCopyWith<$Res> {
  __$$LedgerResponseImplCopyWithImpl(
      _$LedgerResponseImpl _value, $Res Function(_$LedgerResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of LedgerResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? wallet = null,
  }) {
    return _then(_$LedgerResponseImpl(
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<LedgerEntryDto>,
      wallet: null == wallet
          ? _value.wallet
          : wallet // ignore: cast_nullable_to_non_nullable
              as WalletDto,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LedgerResponseImpl implements _LedgerResponse {
  const _$LedgerResponseImpl(
      {required final List<LedgerEntryDto> items, required this.wallet})
      : _items = items;

  factory _$LedgerResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$LedgerResponseImplFromJson(json);

  final List<LedgerEntryDto> _items;
  @override
  List<LedgerEntryDto> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final WalletDto wallet;

  @override
  String toString() {
    return 'LedgerResponse(items: $items, wallet: $wallet)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LedgerResponseImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.wallet, wallet) || other.wallet == wallet));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(_items), wallet);

  /// Create a copy of LedgerResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LedgerResponseImplCopyWith<_$LedgerResponseImpl> get copyWith =>
      __$$LedgerResponseImplCopyWithImpl<_$LedgerResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LedgerResponseImplToJson(
      this,
    );
  }
}

abstract class _LedgerResponse implements LedgerResponse {
  const factory _LedgerResponse(
      {required final List<LedgerEntryDto> items,
      required final WalletDto wallet}) = _$LedgerResponseImpl;

  factory _LedgerResponse.fromJson(Map<String, dynamic> json) =
      _$LedgerResponseImpl.fromJson;

  @override
  List<LedgerEntryDto> get items;
  @override
  WalletDto get wallet;

  /// Create a copy of LedgerResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LedgerResponseImplCopyWith<_$LedgerResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
