// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TaskTemplateImpl _$$TaskTemplateImplFromJson(Map<String, dynamic> json) =>
    _$TaskTemplateImpl(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      category: const TemplateCategoryConverter()
          .fromJson(json['category'] as String),
      title: json['title'] as String,
      description: json['description'] as String,
      defaultPrice: (json['defaultPrice'] as num).toInt(),
      isActive: json['isActive'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$TaskTemplateImplToJson(_$TaskTemplateImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ownerId': instance.ownerId,
      'category': const TemplateCategoryConverter().toJson(instance.category),
      'title': instance.title,
      'description': instance.description,
      'defaultPrice': instance.defaultPrice,
      'isActive': instance.isActive,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

_$TemplateResponseImpl _$$TemplateResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$TemplateResponseImpl(
      template: TaskTemplate.fromJson(json['template'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$TemplateResponseImplToJson(
        _$TemplateResponseImpl instance) =>
    <String, dynamic>{
      'template': instance.template,
    };

_$TemplateListResponseImpl _$$TemplateListResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$TemplateListResponseImpl(
      templates: (json['templates'] as List<dynamic>)
          .map((e) => TaskTemplate.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$TemplateListResponseImplToJson(
        _$TemplateListResponseImpl instance) =>
    <String, dynamic>{
      'templates': instance.templates,
    };
