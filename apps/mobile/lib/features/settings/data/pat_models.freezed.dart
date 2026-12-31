// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pat_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PatDto _$PatDtoFromJson(Map<String, dynamic> json) {
  return _PatDto.fromJson(json);
}

/// @nodoc
mixin _$PatDto {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get tokenPrefix => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get lastUsedAt => throw _privateConstructorUsedError;
  DateTime? get revokedAt => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;

  /// Serializes this PatDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PatDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PatDtoCopyWith<PatDto> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PatDtoCopyWith<$Res> {
  factory $PatDtoCopyWith(PatDto value, $Res Function(PatDto) then) =
      _$PatDtoCopyWithImpl<$Res, PatDto>;
  @useResult
  $Res call(
      {String id,
      String name,
      String tokenPrefix,
      DateTime createdAt,
      DateTime? lastUsedAt,
      DateTime? revokedAt,
      bool isActive});
}

/// @nodoc
class _$PatDtoCopyWithImpl<$Res, $Val extends PatDto>
    implements $PatDtoCopyWith<$Res> {
  _$PatDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PatDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? tokenPrefix = null,
    Object? createdAt = null,
    Object? lastUsedAt = freezed,
    Object? revokedAt = freezed,
    Object? isActive = null,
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
      tokenPrefix: null == tokenPrefix
          ? _value.tokenPrefix
          : tokenPrefix // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastUsedAt: freezed == lastUsedAt
          ? _value.lastUsedAt
          : lastUsedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      revokedAt: freezed == revokedAt
          ? _value.revokedAt
          : revokedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PatDtoImplCopyWith<$Res> implements $PatDtoCopyWith<$Res> {
  factory _$$PatDtoImplCopyWith(
          _$PatDtoImpl value, $Res Function(_$PatDtoImpl) then) =
      __$$PatDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String tokenPrefix,
      DateTime createdAt,
      DateTime? lastUsedAt,
      DateTime? revokedAt,
      bool isActive});
}

/// @nodoc
class __$$PatDtoImplCopyWithImpl<$Res>
    extends _$PatDtoCopyWithImpl<$Res, _$PatDtoImpl>
    implements _$$PatDtoImplCopyWith<$Res> {
  __$$PatDtoImplCopyWithImpl(
      _$PatDtoImpl _value, $Res Function(_$PatDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of PatDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? tokenPrefix = null,
    Object? createdAt = null,
    Object? lastUsedAt = freezed,
    Object? revokedAt = freezed,
    Object? isActive = null,
  }) {
    return _then(_$PatDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      tokenPrefix: null == tokenPrefix
          ? _value.tokenPrefix
          : tokenPrefix // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastUsedAt: freezed == lastUsedAt
          ? _value.lastUsedAt
          : lastUsedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      revokedAt: freezed == revokedAt
          ? _value.revokedAt
          : revokedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PatDtoImpl implements _PatDto {
  const _$PatDtoImpl(
      {required this.id,
      required this.name,
      required this.tokenPrefix,
      required this.createdAt,
      this.lastUsedAt,
      this.revokedAt,
      required this.isActive});

  factory _$PatDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$PatDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String tokenPrefix;
  @override
  final DateTime createdAt;
  @override
  final DateTime? lastUsedAt;
  @override
  final DateTime? revokedAt;
  @override
  final bool isActive;

  @override
  String toString() {
    return 'PatDto(id: $id, name: $name, tokenPrefix: $tokenPrefix, createdAt: $createdAt, lastUsedAt: $lastUsedAt, revokedAt: $revokedAt, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PatDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.tokenPrefix, tokenPrefix) ||
                other.tokenPrefix == tokenPrefix) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.lastUsedAt, lastUsedAt) ||
                other.lastUsedAt == lastUsedAt) &&
            (identical(other.revokedAt, revokedAt) ||
                other.revokedAt == revokedAt) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, tokenPrefix, createdAt,
      lastUsedAt, revokedAt, isActive);

  /// Create a copy of PatDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PatDtoImplCopyWith<_$PatDtoImpl> get copyWith =>
      __$$PatDtoImplCopyWithImpl<_$PatDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PatDtoImplToJson(
      this,
    );
  }
}

abstract class _PatDto implements PatDto {
  const factory _PatDto(
      {required final String id,
      required final String name,
      required final String tokenPrefix,
      required final DateTime createdAt,
      final DateTime? lastUsedAt,
      final DateTime? revokedAt,
      required final bool isActive}) = _$PatDtoImpl;

  factory _PatDto.fromJson(Map<String, dynamic> json) = _$PatDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get tokenPrefix;
  @override
  DateTime get createdAt;
  @override
  DateTime? get lastUsedAt;
  @override
  DateTime? get revokedAt;
  @override
  bool get isActive;

  /// Create a copy of PatDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PatDtoImplCopyWith<_$PatDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PatCreateResponse _$PatCreateResponseFromJson(Map<String, dynamic> json) {
  return _PatCreateResponse.fromJson(json);
}

/// @nodoc
mixin _$PatCreateResponse {
  String get token => throw _privateConstructorUsedError;
  PatDto get personalAccessToken => throw _privateConstructorUsedError;

  /// Serializes this PatCreateResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PatCreateResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PatCreateResponseCopyWith<PatCreateResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PatCreateResponseCopyWith<$Res> {
  factory $PatCreateResponseCopyWith(
          PatCreateResponse value, $Res Function(PatCreateResponse) then) =
      _$PatCreateResponseCopyWithImpl<$Res, PatCreateResponse>;
  @useResult
  $Res call({String token, PatDto personalAccessToken});

  $PatDtoCopyWith<$Res> get personalAccessToken;
}

/// @nodoc
class _$PatCreateResponseCopyWithImpl<$Res, $Val extends PatCreateResponse>
    implements $PatCreateResponseCopyWith<$Res> {
  _$PatCreateResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PatCreateResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? token = null,
    Object? personalAccessToken = null,
  }) {
    return _then(_value.copyWith(
      token: null == token
          ? _value.token
          : token // ignore: cast_nullable_to_non_nullable
              as String,
      personalAccessToken: null == personalAccessToken
          ? _value.personalAccessToken
          : personalAccessToken // ignore: cast_nullable_to_non_nullable
              as PatDto,
    ) as $Val);
  }

  /// Create a copy of PatCreateResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PatDtoCopyWith<$Res> get personalAccessToken {
    return $PatDtoCopyWith<$Res>(_value.personalAccessToken, (value) {
      return _then(_value.copyWith(personalAccessToken: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$PatCreateResponseImplCopyWith<$Res>
    implements $PatCreateResponseCopyWith<$Res> {
  factory _$$PatCreateResponseImplCopyWith(_$PatCreateResponseImpl value,
          $Res Function(_$PatCreateResponseImpl) then) =
      __$$PatCreateResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String token, PatDto personalAccessToken});

  @override
  $PatDtoCopyWith<$Res> get personalAccessToken;
}

/// @nodoc
class __$$PatCreateResponseImplCopyWithImpl<$Res>
    extends _$PatCreateResponseCopyWithImpl<$Res, _$PatCreateResponseImpl>
    implements _$$PatCreateResponseImplCopyWith<$Res> {
  __$$PatCreateResponseImplCopyWithImpl(_$PatCreateResponseImpl _value,
      $Res Function(_$PatCreateResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of PatCreateResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? token = null,
    Object? personalAccessToken = null,
  }) {
    return _then(_$PatCreateResponseImpl(
      token: null == token
          ? _value.token
          : token // ignore: cast_nullable_to_non_nullable
              as String,
      personalAccessToken: null == personalAccessToken
          ? _value.personalAccessToken
          : personalAccessToken // ignore: cast_nullable_to_non_nullable
              as PatDto,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PatCreateResponseImpl implements _PatCreateResponse {
  const _$PatCreateResponseImpl(
      {required this.token, required this.personalAccessToken});

  factory _$PatCreateResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$PatCreateResponseImplFromJson(json);

  @override
  final String token;
  @override
  final PatDto personalAccessToken;

  @override
  String toString() {
    return 'PatCreateResponse(token: $token, personalAccessToken: $personalAccessToken)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PatCreateResponseImpl &&
            (identical(other.token, token) || other.token == token) &&
            (identical(other.personalAccessToken, personalAccessToken) ||
                other.personalAccessToken == personalAccessToken));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, token, personalAccessToken);

  /// Create a copy of PatCreateResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PatCreateResponseImplCopyWith<_$PatCreateResponseImpl> get copyWith =>
      __$$PatCreateResponseImplCopyWithImpl<_$PatCreateResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PatCreateResponseImplToJson(
      this,
    );
  }
}

abstract class _PatCreateResponse implements PatCreateResponse {
  const factory _PatCreateResponse(
      {required final String token,
      required final PatDto personalAccessToken}) = _$PatCreateResponseImpl;

  factory _PatCreateResponse.fromJson(Map<String, dynamic> json) =
      _$PatCreateResponseImpl.fromJson;

  @override
  String get token;
  @override
  PatDto get personalAccessToken;

  /// Create a copy of PatCreateResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PatCreateResponseImplCopyWith<_$PatCreateResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PatListResponse _$PatListResponseFromJson(Map<String, dynamic> json) {
  return _PatListResponse.fromJson(json);
}

/// @nodoc
mixin _$PatListResponse {
  List<PatDto> get items => throw _privateConstructorUsedError;

  /// Serializes this PatListResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PatListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PatListResponseCopyWith<PatListResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PatListResponseCopyWith<$Res> {
  factory $PatListResponseCopyWith(
          PatListResponse value, $Res Function(PatListResponse) then) =
      _$PatListResponseCopyWithImpl<$Res, PatListResponse>;
  @useResult
  $Res call({List<PatDto> items});
}

/// @nodoc
class _$PatListResponseCopyWithImpl<$Res, $Val extends PatListResponse>
    implements $PatListResponseCopyWith<$Res> {
  _$PatListResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PatListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
  }) {
    return _then(_value.copyWith(
      items: null == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<PatDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PatListResponseImplCopyWith<$Res>
    implements $PatListResponseCopyWith<$Res> {
  factory _$$PatListResponseImplCopyWith(_$PatListResponseImpl value,
          $Res Function(_$PatListResponseImpl) then) =
      __$$PatListResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<PatDto> items});
}

/// @nodoc
class __$$PatListResponseImplCopyWithImpl<$Res>
    extends _$PatListResponseCopyWithImpl<$Res, _$PatListResponseImpl>
    implements _$$PatListResponseImplCopyWith<$Res> {
  __$$PatListResponseImplCopyWithImpl(
      _$PatListResponseImpl _value, $Res Function(_$PatListResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of PatListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
  }) {
    return _then(_$PatListResponseImpl(
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<PatDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PatListResponseImpl implements _PatListResponse {
  const _$PatListResponseImpl({required final List<PatDto> items})
      : _items = items;

  factory _$PatListResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$PatListResponseImplFromJson(json);

  final List<PatDto> _items;
  @override
  List<PatDto> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  String toString() {
    return 'PatListResponse(items: $items)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PatListResponseImpl &&
            const DeepCollectionEquality().equals(other._items, _items));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_items));

  /// Create a copy of PatListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PatListResponseImplCopyWith<_$PatListResponseImpl> get copyWith =>
      __$$PatListResponseImplCopyWithImpl<_$PatListResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PatListResponseImplToJson(
      this,
    );
  }
}

abstract class _PatListResponse implements PatListResponse {
  const factory _PatListResponse({required final List<PatDto> items}) =
      _$PatListResponseImpl;

  factory _PatListResponse.fromJson(Map<String, dynamic> json) =
      _$PatListResponseImpl.fromJson;

  @override
  List<PatDto> get items;

  /// Create a copy of PatListResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PatListResponseImplCopyWith<_$PatListResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
