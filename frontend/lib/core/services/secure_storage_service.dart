import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

/// On mobile: uses FlutterSecureStorage (encrypted keychain/keystore).
/// On web: falls back to SharedPreferences (localStorage) because
/// flutter_secure_storage is not supported on Flutter Web.
class SecureStorageService {
  final FlutterSecureStorage? _storage;

  // ✅ FIX: In-memory token cache so the Dio interceptor can read the token
  // synchronously without waiting for SharedPreferences on web. Without this,
  // SharedPreferences.getInstance() is async and may not return in time for
  // the interceptor, causing 401 on every request immediately after login.
  static String? _memoryToken;

  SecureStorageService()
      : _storage = kIsWeb
            ? null
            : const FlutterSecureStorage(
                aOptions: AndroidOptions(encryptedSharedPreferences: true),
                iOptions: IOSOptions(
                  accessibility: KeychainAccessibility.first_unlock,
                ),
              );

  // ─── WRITE ───────────────────────────────────────────────

  Future<void> _write(String key, String value) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } else {
      await _storage!.write(key: key, value: value);
    }
  }

  // ─── READ ────────────────────────────────────────────────

  Future<String?> _read(String key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    }
    return _storage!.read(key: key);
  }

  // ─── DELETE ──────────────────────────────────────────────

  Future<void> _delete(String key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } else {
      await _storage!.delete(key: key);
    }
  }

  // ─── DELETE ALL ──────────────────────────────────────────

  Future<void> _deleteAll() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } else {
      await _storage!.deleteAll();
    }
  }

  // ─── PUBLIC API ──────────────────────────────────────────

  Future<void> saveToken(String token) async {
    _memoryToken = token; // ✅ cache immediately so interceptor reads it sync
    return _write(AppConfig.tokenKey, token);
  }

  Future<String?> getToken() async {
    // ✅ Return from memory first — avoids async SharedPreferences round-trip
    // on web which caused 401s because the interceptor got null before
    // SharedPreferences finished flushing the saved token.
    if (_memoryToken != null) return _memoryToken;
    final token = await _read(AppConfig.tokenKey);
    _memoryToken = token; // warm the cache for next call
    return token;
  }

  Future<void> deleteToken() async {
    _memoryToken = null; // ✅ clear memory cache on logout
    return _delete(AppConfig.tokenKey);
  }

  Future<void> saveUserId(int id) =>
      _write('user_id', id.toString());

  Future<int?> getUserId() async {
    final val = await _read('user_id');
    return val != null ? int.tryParse(val) : null;
  }

  Future<void> saveString(String key, String value) =>
      _write(key, value);

  Future<String?> getString(String key) =>
      _read(key);

  Future<void> clearAll() async {
    _memoryToken = null; // ✅ clear memory cache on full clear
    return _deleteAll();
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}