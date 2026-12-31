// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'template_models.freezed.dart';
part 'template_models.g.dart';

enum TemplateCategory {
  dislike('DISLIKE', '不喜欢'),
  like('LIKE', '喜欢');

  const TemplateCategory(this.wire, this.label);

  final String wire;
  final String label;

  static TemplateCategory fromWire(String value) => switch (value) {
        'DISLIKE' => TemplateCategory.dislike,
        'LIKE' => TemplateCategory.like,
        _ => throw FormatException('未知事务清单分类: $value'),
      };
}

class TemplateCategoryConverter extends JsonConverter<TemplateCategory, String> {
  const TemplateCategoryConverter();

  @override
  TemplateCategory fromJson(String json) => TemplateCategory.fromWire(json);

  @override
  String toJson(TemplateCategory object) => object.wire;
}

@freezed
class TaskTemplate with _$TaskTemplate {
  const factory TaskTemplate({
    required String id,
    required String ownerId,
    @TemplateCategoryConverter() required TemplateCategory category,
    required String title,
    required String description,
    required int defaultPrice,
    required bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TaskTemplate;

  factory TaskTemplate.fromJson(Map<String, dynamic> json) => _$TaskTemplateFromJson(json);
}

@freezed
class TemplateResponse with _$TemplateResponse {
  const factory TemplateResponse({required TaskTemplate template}) = _TemplateResponse;

  factory TemplateResponse.fromJson(Map<String, dynamic> json) => _$TemplateResponseFromJson(json);
}

@freezed
class TemplateListResponse with _$TemplateListResponse {
  const factory TemplateListResponse({required List<TaskTemplate> templates}) = _TemplateListResponse;

  factory TemplateListResponse.fromJson(Map<String, dynamic> json) => _$TemplateListResponseFromJson(json);
}