import 'dart:convert';
import '../../../core/services/storage_service.dart';

class CacheManager {
  final StorageService _storage;
  static const int _ttlMinutes = 15;

  CacheManager(this._storage);

  Future<void> set(String key, dynamic data) async {
    final entry = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    await _storage.setString(key, jsonEncode(entry));
  }

  dynamic get(String key) {
    try {
      final raw = _storage.getString(key);
      if (raw == null) return null;

      final entry = jsonDecode(raw) as Map<String, dynamic>;
      final ts = entry['timestamp'] as int;

      final age = DateTime.now().millisecondsSinceEpoch - ts;

      if (age > _ttlMinutes * 60 * 1000) {
        _storage.remove(key);
        return null;
      }

      return entry['data'];
    } catch (_) {
      return null;
    }
  }

  void invalidate(String key) => _storage.remove(key);

  Future<void> clear() => _storage.clear();
}