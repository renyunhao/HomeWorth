// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'pat_models.freezed.dart';
part 'pat_models.g.dart';

@freezed
class PatDto with _$PatDto {
  const factory PatDto({
    required String id,
    required String name,
    required String tokenPrefix,
    required DateTime createdAt,
    DateTime? lastUsedAt,
    DateTime? revokedAt,
    required bool isActive,
  }) = _PatDto;

  factory PatDto.fromJson(Map<String, dynamic> json) => _$PatDtoFromJson(json);
}

@freezed
class PatCreateResponse with _$PatCreateResponse {
  const factory PatCreateResponse({
    required String token,
    required PatDto personalAccessToken,
  }) = _PatCreateResponse;

  factory PatCreateResponse.fromJson(Map<String, dynamic> json) => _$PatCreateResponseFromJson(json);
}

@freezed
class PatListResponse with _$PatListResponse {
  const factory PatListResponse({required List<PatDto> items}) = _PatListResponse;

  factory PatListResponse.fromJson(Map<String, dynamic> json) => _$PatListResponseFromJson(json);
}