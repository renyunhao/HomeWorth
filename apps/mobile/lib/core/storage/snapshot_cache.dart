import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 只缓存最近一次成功拉取的只读快照 JSON，不存任何令牌或敏感信息。
abstract class SnapshotCache {
  Future<void> save(String json);

  Future<String?> load();
}

class SharedPrefsSnapshotCache implements SnapshotCache {
  static const String _snapshotKey = 'jzlm_last_sync_snapshot';

  @override
  Future<void> save(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_snapshotKey, json);
  }

  @override
  Future<String?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_snapshotKey);
  }
}

final snapshotCacheProvider =
    Provider<SnapshotCache>((ref) => SharedPrefsSnapshotCache());