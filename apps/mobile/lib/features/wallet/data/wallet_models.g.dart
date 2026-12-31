// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WalletDtoImpl _$$WalletDtoImplFromJson(Map<String, dynamic> json) =>
    _$WalletDtoImpl(
      availableBalance: (json['availableBalance'] as num).toInt(),
      escrowedAmount: (json['escrowedAmount'] as num).toInt(),
    );

Map<String, dynamic> _$$WalletDtoImplToJson(_$WalletDtoImpl instance) =>
    <String, dynamic>{
      'availableBalance': instance.availableBalance,
      'escrowedAmount': instance.escrowedAmount,
    };

_$LedgerEntryDtoImpl _$$LedgerEntryDtoImplFromJson(Map<String, dynamic> json) =>
    _$LedgerEntryDtoImpl(
      id: json['id'] as String,
      txnId: json['txnId'] as String,
      transactionType: json['transactionType'] as String,
      amount: (json['amount'] as num).toInt(),
      balanceAfter: (json['balanceAfter'] as num).toInt(),
      refType: json['refType'] as String,
      refId: json['refId'] as String,
      orderTitle: json['orderTitle'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$LedgerEntryDtoImplToJson(
        _$LedgerEntryDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'txnId': instance.txnId,
      'transactionType': instance.transactionType,
      'amount': instance.amount,
      'balanceAfter': instance.balanceAfter,
      'refType': instance.refType,
      'refId': instance.refId,
      'orderTitle': instance.orderTitle,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_$LedgerResponseImpl _$$LedgerResponseImplFromJson(Map<String, dynamic> json) =>
    _$LedgerResponseImpl(
      items: (json['items'] as List<dynamic>)
          .map((e) => LedgerEntryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      wallet: WalletDto.fromJson(json['wallet'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$LedgerResponseImplToJson(
        _$LedgerResponseImpl instance) =>
    <String, dynamic>{
      'items': instance.items,
      'wallet': instance.wallet,
    };
