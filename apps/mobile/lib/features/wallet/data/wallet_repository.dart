import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import 'wallet_models.dart';

class WalletRepository {
  WalletRepository(this._api);

  final ApiClient _api;

  Future<LedgerResponse> getLedger() async {
    final json = await _api.getJson('/api/wallet/ledger');
    return LedgerResponse.fromJson(json);
  }
}

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => WalletRepository(ref.watch(apiClientProvider)),
);

final walletLedgerProvider = FutureProvider.autoDispose<LedgerResponse>(
  (ref) => ref.watch(walletRepositoryProvider).getLedger(),
);