// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pat_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PatDtoImpl _$$PatDtoImplFromJson(Map<String, dynamic> json) => _$PatDtoImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      tokenPrefix: json['tokenPrefix'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastUsedAt: json['lastUsedAt'] == null
          ? null
          : DateTime.parse(json['lastUsedAt'] as String),
      revokedAt: json['revokedAt'] == null
          ? null
          : DateTime.parse(json['revokedAt'] as String),
      isActive: json['isActive'] as bool,
    );

Map<String, dynamic> _$$PatDtoImplToJson(_$PatDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'tokenPrefix': instance.tokenPrefix,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastUsedAt': instance.lastUsedAt?.toIso8601String(),
      'revokedAt': instance.revokedAt?.toIso8601String(),
      'isActive': instance.isActive,
    };

_$PatCreateResponseImpl _$$PatCreateResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$PatCreateResponseImpl(
      token: json['token'] as String,
      personalAccessToken:
          PatDto.fromJson(json['personalAccessToken'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$PatCreateResponseImplToJson(
        _$PatCreateResponseImpl instance) =>
    <String, dynamic>{
      'token': instance.token,
      'personalAccessToken': instance.personalAccessToken,
    };

_$PatListResponseImpl _$$PatListResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$PatListResponseImpl(
      items: (json['items'] as List<dynamic>)
          .map((e) => PatDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$PatListResponseImplToJson(
        _$PatListResponseImpl instance) =>
    <String, dynamic>{
      'items': instance.items,
    };
