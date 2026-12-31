// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../wallet/data/wallet_models.dart';

part 'household_models.freezed.dart';
part 'household_models.g.dart';

@freezed
class MemberDto with _$MemberDto {
  const factory MemberDto({
    required String userId,
    required String nickname,
    required String role,
    required int balance,
    required DateTime joinedAt,
  }) = _MemberDto;

  factory MemberDto.fromJson(Map<String, dynamic> json) => _$MemberDtoFromJson(json);
}

@freezed
class HouseholdDto with _$HouseholdDto {
  const factory HouseholdDto({
    required String id,
    required String name,
    required String inviteCode,
    required DateTime createdAt,
    required List<MemberDto> members,
  }) = _HouseholdDto;

  factory HouseholdDto.fromJson(Map<String, dynamic> json) => _$HouseholdDtoFromJson(json);
}

@freezed
class HouseholdResponse with _$HouseholdResponse {
  const factory HouseholdResponse({
    required HouseholdDto household,
    required WalletDto wallet,
  }) = _HouseholdResponse;

  factory HouseholdResponse.fromJson(Map<String, dynamic> json) => _$HouseholdResponseFromJson(json);
}