// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

@freezed
class UserDto with _$UserDto {
  const factory UserDto({
    required String id,
    required String phoneMasked,
    required String nickname,
    String? avatarUrl,
    required DateTime createdAt,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);
}

@freezed
class AuthResponse with _$AuthResponse {
  const factory AuthResponse({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
    required UserDto user,
  }) = _AuthResponse;

  factory AuthResponse.fromJson(Map<String, dynamic> json) => _$AuthResponseFromJson(json);
}

@freezed
class SmsSendResponse with _$SmsSendResponse {
  const factory SmsSendResponse({
    required int expiresInSeconds,
    required int resendAfterSeconds,
  }) = _SmsSendResponse;

  factory SmsSendResponse.fromJson(Map<String, dynamic> json) => _$SmsSendResponseFromJson(json);
}