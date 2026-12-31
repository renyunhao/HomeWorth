// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MemberDtoImpl _$$MemberDtoImplFromJson(Map<String, dynamic> json) =>
    _$MemberDtoImpl(
      userId: json['userId'] as String,
      nickname: json['nickname'] as String,
      role: json['role'] as String,
      balance: (json['balance'] as num).toInt(),
      joinedAt: DateTime.parse(json['joinedAt'] as String),
    );

Map<String, dynamic> _$$MemberDtoImplToJson(_$MemberDtoImpl instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'nickname': instance.nickname,
      'role': instance.role,
      'balance': instance.balance,
      'joinedAt': instance.joinedAt.toIso8601String(),
    };

_$HouseholdDtoImpl _$$HouseholdDtoImplFromJson(Map<String, dynamic> json) =>
    _$HouseholdDtoImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      inviteCode: json['inviteCode'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      members: (json['members'] as List<dynamic>)
          .map((e) => MemberDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$HouseholdDtoImplToJson(_$HouseholdDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'inviteCode': instance.inviteCode,
      'createdAt': instance.createdAt.toIso8601String(),
      'members': instance.members,
    };

_$HouseholdResponseImpl _$$HouseholdResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$HouseholdResponseImpl(
      household:
          HouseholdDto.fromJson(json['household'] as Map<String, dynamic>),
      wallet: WalletDto.fromJson(json['wallet'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$HouseholdResponseImplToJson(
        _$HouseholdResponseImpl instance) =>
    <String, dynamic>{
      'household': instance.household,
      'wallet': instance.wallet,
    };
