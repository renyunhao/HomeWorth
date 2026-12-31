// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'template_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

TaskTemplate _$TaskTemplateFromJson(Map<String, dynamic> json) {
  return _TaskTemplate.fromJson(json);
}

/// @nodoc
mixin _$TaskTemplate {
  String get id => throw _privateConstructorUsedError;
  String get ownerId => throw _privateConstructorUsedError;
  @TemplateCategoryConverter()
  TemplateCategory get category => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  int get defaultPrice => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this TaskTemplate to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskTemplate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskTemplateCopyWith<TaskTemplate> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskTemplateCopyWith<$Res> {
  factory $TaskTemplateCopyWith(
          TaskTemplate value, $Res Function(TaskTemplate) then) =
      _$TaskTemplateCopyWithImpl<$Res, TaskTemplate>;
  @useResult
  $Res call(
      {String id,
      String ownerId,
      @TemplateCategoryConverter() TemplateCategory category,
      String title,
      String description,
      int defaultPrice,
      bool isActive,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class _$TaskTemplateCopyWithImpl<$Res, $Val extends TaskTemplate>
    implements $TaskTemplateCopyWith<$Res> {
  _$TaskTemplateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskTemplate
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ownerId = null,
    Object? category = null,
    Object? title = null,
    Object? description = null,
    Object? defaultPrice = null,
    Object? isActive = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      ownerId: null == ownerId
          ? _value.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as TemplateCategory,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      defaultPrice: null == defaultPrice
          ? _value.defaultPrice
          : defaultPrice // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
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
abstract class _$$TaskTemplateImplCopyWith<$Res>
    implements $TaskTemplateCopyWith<$Res> {
  factory _$$TaskTemplateImplCopyWith(
          _$TaskTemplateImpl value, $Res Function(_$TaskTemplateImpl) then) =
      __$$TaskTemplateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String ownerId,
      @TemplateCategoryConverter() TemplateCategory category,
      String title,
      String description,
      int defaultPrice,
      bool isActive,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class __$$TaskTemplateImplCopyWithImpl<$Res>
    extends _$TaskTemplateCopyWithImpl<$Res, _$TaskTemplateImpl>
    implements _$$TaskTemplateImplCopyWith<$Res> {
  __$$TaskTemplateImplCopyWithImpl(
      _$TaskTemplateImpl _value, $Res Function(_$TaskTemplateImpl) _then)
      : super(_value, _then);

  /// Create a copy of TaskTemplate
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ownerId = null,
    Object? category = null,
    Object? title = null,
    Object? description = null,
    Object? defaultPrice = null,
    Object? isActive = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$TaskTemplateImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      ownerId: null == ownerId
          ? _value.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as TemplateCategory,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      defaultPrice: null == defaultPrice
          ? _value.defaultPrice
          : defaultPrice // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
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
class _$TaskTemplateImpl implements _TaskTemplate {
  const _$TaskTemplateImpl(
      {required this.id,
      required this.ownerId,
      @TemplateCategoryConverter() required this.category,
      required this.title,
      required this.description,
      required this.defaultPrice,
      required this.isActive,
      required this.createdAt,
      required this.updatedAt});

  factory _$TaskTemplateImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskTemplateImplFromJson(json);

  @override
  final String id;
  @override
  final String ownerId;
  @override
  @TemplateCategoryConverter()
  final TemplateCategory category;
  @override
  final String title;
  @override
  final String description;
  @override
  final int defaultPrice;
  @override
  final bool isActive;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'TaskTemplate(id: $id, ownerId: $ownerId, category: $category, title: $title, description: $description, defaultPrice: $defaultPrice, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskTemplateImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.ownerId, ownerId) || other.ownerId == ownerId) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.defaultPrice, defaultPrice) ||
                other.defaultPrice == defaultPrice) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, ownerId, category, title,
      description, defaultPrice, isActive, createdAt, updatedAt);

  /// Create a copy of TaskTemplate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskTemplateImplCopyWith<_$TaskTemplateImpl> get copyWith =>
      __$$TaskTemplateImplCopyWithImpl<_$TaskTemplateImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskTemplateImplToJson(
      this,
    );
  }
}

abstract class _TaskTemplate implements TaskTemplate {
  const factory _TaskTemplate(
      {required final String id,
      required final String ownerId,
      @TemplateCategoryConverter() required final TemplateCategory category,
      required final String title,
      required final String description,
      required final int defaultPrice,
      required final bool isActive,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$TaskTemplateImpl;

  factory _TaskTemplate.fromJson(Map<String, dynamic> json) =
      _$TaskTemplateImpl.fromJson;

  @override
  String get id;
  @override
  String get ownerId;
  @override
  @TemplateCategoryConverter()
  TemplateCategory get category;
  @override
  String get title;
  @override
  String get description;
  @override
  int get defaultPrice;
  @override
  bool get isActive;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of TaskTemplate
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskTemplateImplCopyWith<_$TaskTemplateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TemplateResponse _$TemplateResponseFromJson(Map<String, dynamic> json) {
  return _TemplateResponse.fromJson(json);
}

/// @nodoc
mixin _$TemplateResponse {
  TaskTemplate get template => throw _privateConstructorUsedError;

  /// Serializes this TemplateResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TemplateResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TemplateResponseCopyWith<TemplateResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TemplateResponseCopyWith<$Res> {
  factory $TemplateResponseCopyWith(
          TemplateResponse value, $Res Function(TemplateResponse) then) =
      _$TemplateResponseCopyWithImpl<$Res, TemplateResponse>;
  @useResult
  $Res call({TaskTemplate template});

  $TaskTemplateCopyWith<$Res> get template;
}

/// @nodoc
class _$TemplateResponseCopyWithImpl<$Res, $Val extends TemplateResponse>
    implements $TemplateResponseCopyWith<$Res> {
  _$TemplateResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TemplateResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? template = null,
  }) {
    return _then(_value.copyWith(
      template: null == template
          ? _value.template
          : template // ignore: cast_nullable_to_non_nullable
              as TaskTemplate,
    ) as $Val);
  }

  /// Create a copy of TemplateResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TaskTemplateCopyWith<$Res> get template {
    return $TaskTemplateCopyWith<$Res>(_value.template, (value) {
      return _then(_value.copyWith(template: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TemplateResponseImplCopyWith<$Res>
    implements $TemplateResponseCopyWith<$Res> {
  factory _$$TemplateResponseImplCopyWith(_$TemplateResponseImpl value,
          $Res Function(_$TemplateResponseImpl) then) =
      __$$TemplateResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({TaskTemplate template});

  @override
  $TaskTemplateCopyWith<$Res> get template;
}

/// @nodoc
class __$$TemplateResponseImplCopyWithImpl<$Res>
    extends _$TemplateResponseCopyWithImpl<$Res, _$TemplateResponseImpl>
    implements _$$TemplateResponseImplCopyWith<$Res> {
  __$$TemplateResponseImplCopyWithImpl(_$TemplateResponseImpl _value,
      $Res Function(_$TemplateResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of TemplateResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? template = null,
  }) {
    return _then(_$TemplateResponseImpl(
      template: null == template
          ? _value.template
          : template // ignore: cast_nullable_to_non_nullable
              as TaskTemplate,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TemplateResponseImpl implements _TemplateResponse {
  const _$TemplateResponseImpl({required this.template});

  factory _$TemplateResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$TemplateResponseImplFromJson(json);

  @override
  final TaskTemplate template;

  @override
  String toString() {
    return 'TemplateResponse(template: $template)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TemplateResponseImpl &&
            (identical(other.template, template) ||
                other.template == template));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, template);

  /// Create a copy of TemplateResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TemplateResponseImplCopyWith<_$TemplateResponseImpl> get copyWith =>
      __$$TemplateResponseImplCopyWithImpl<_$TemplateResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TemplateResponseImplToJson(
      this,
    );
  }
}

abstract class _TemplateResponse implements TemplateResponse {
  const factory _TemplateResponse({required final TaskTemplate template}) =
      _$TemplateResponseImpl;

  factory _TemplateResponse.fromJson(Map<String, dynamic> json) =
      _$TemplateResponseImpl.fromJson;

  @override
  TaskTemplate get template;

  /// Create a copy of TemplateResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TemplateResponseImplCopyWith<_$TemplateResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TemplateListResponse _$TemplateListResponseFromJson(Map<String, dynamic> json) {
  return _TemplateListResponse.fromJson(json);
}

/// @nodoc
mixin _$TemplateListResponse {
  List<TaskTemplate> get templates => throw _privateConstructorUsedError;

  /// Serializes this TemplateListResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TemplateListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TemplateListResponseCopyWith<TemplateListResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TemplateListResponseCopyWith<$Res> {
  factory $TemplateListResponseCopyWith(TemplateListResponse value,
          $Res Function(TemplateListResponse) then) =
      _$TemplateListResponseCopyWithImpl<$Res, TemplateListResponse>;
  @useResult
  $Res call({List<TaskTemplate> templates});
}

/// @nodoc
class _$TemplateListResponseCopyWithImpl<$Res,
        $Val extends TemplateListResponse>
    implements $TemplateListResponseCopyWith<$Res> {
  _$TemplateListResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TemplateListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? templates = null,
  }) {
    return _then(_value.copyWith(
      templates: null == templates
          ? _value.templates
          : templates // ignore: cast_nullable_to_non_nullable
              as List<TaskTemplate>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TemplateListResponseImplCopyWith<$Res>
    implements $TemplateListResponseCopyWith<$Res> {
  factory _$$TemplateListResponseImplCopyWith(_$TemplateListResponseImpl value,
          $Res Function(_$TemplateListResponseImpl) then) =
      __$$TemplateListResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<TaskTemplate> templates});
}

/// @nodoc
class __$$TemplateListResponseImplCopyWithImpl<$Res>
    extends _$TemplateListResponseCopyWithImpl<$Res, _$TemplateListResponseImpl>
    implements _$$TemplateListResponseImplCopyWith<$Res> {
  __$$TemplateListResponseImplCopyWithImpl(_$TemplateListResponseImpl _value,
      $Res Function(_$TemplateListResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of TemplateListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? templates = null,
  }) {
    return _then(_$TemplateListResponseImpl(
      templates: null == templates
          ? _value._templates
          : templates // ignore: cast_nullable_to_non_nullable
              as List<TaskTemplate>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TemplateListResponseImpl implements _TemplateListResponse {
  const _$TemplateListResponseImpl(
      {required final List<TaskTemplate> templates})
      : _templates = templates;

  factory _$TemplateListResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$TemplateListResponseImplFromJson(json);

  final List<TaskTemplate> _templates;
  @override
  List<TaskTemplate> get templates {
    if (_templates is EqualUnmodifiableListView) return _templates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_templates);
  }

  @override
  String toString() {
    return 'TemplateListResponse(templates: $templates)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TemplateListResponseImpl &&
            const DeepCollectionEquality()
                .equals(other._templates, _templates));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_templates));

  /// Create a copy of TemplateListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TemplateListResponseImplCopyWith<_$TemplateListResponseImpl>
      get copyWith =>
          __$$TemplateListResponseImplCopyWithImpl<_$TemplateListResponseImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TemplateListResponseImplToJson(
      this,
    );
  }
}

abstract class _TemplateListResponse implements TemplateListResponse {
  const factory _TemplateListResponse(
          {required final List<TaskTemplate> templates}) =
      _$TemplateListResponseImpl;

  factory _TemplateListResponse.fromJson(Map<String, dynamic> json) =
      _$TemplateListResponseImpl.fromJson;

  @override
  List<TaskTemplate> get templates;

  /// Create a copy of TemplateListResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TemplateListResponseImplCopyWith<_$TemplateListResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}
