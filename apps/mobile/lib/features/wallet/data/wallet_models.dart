// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'wallet_models.freezed.dart';
part 'wallet_models.g.dart';

@freezed
class WalletDto with _$WalletDto {
  const factory WalletDto({
    required int availableBalance,
    required int escrowedAmount,
  }) = _WalletDto;

  factory WalletDto.fromJson(Map<String, dynamic> json) => _$WalletDtoFromJson(json);
}

@freezed
class LedgerEntryDto with _$LedgerEntryDto {
  const factory LedgerEntryDto({
    required String id,
    required String txnId,
    required String transactionType,
    required int amount,
    required int balanceAfter,
    required String refType,
    required String refId,
    String? orderTitle,
    required DateTime createdAt,
  }) = _LedgerEntryDto;

  factory LedgerEntryDto.fromJson(Map<String, dynamic> json) => _$LedgerEntryDtoFromJson(json);
}

@freezed
class LedgerResponse with _$LedgerResponse {
  const factory LedgerResponse({
    required List<LedgerEntryDto> items,
    required WalletDto wallet,
  }) = _LedgerResponse;

  factory LedgerResponse.fromJson(Map<String, dynamic> json) => _$LedgerResponseFromJson(json);
}