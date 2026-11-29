import 'package:flutter/material.dart';

import '../datasources/remote/auth_api.dart';
import '../models/user_model.dart';
import '../../core/services/secure_storage_service.dart';
import '../../core/network/error_handler.dart';

class AuthRepository {
  final AuthApi _authApi;
  final SecureStorageService _storage;

  AuthRepository(this._authApi, this._storage);

  Future<UserModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final res = await _authApi.register(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
    );

    if (res['code'] != 201) {
      throw AppException(res['message']?.toString() ?? 'Registration failed');
    }

    return UserModel.fromJson(res['object'] as Map<String, dynamic>);
  }

  // Saves the token and user so the session survives an app restart
  Future<({UserModel user, String token})> _saveSession(
    Map<String, dynamic> res,
  ) async {
    final token = res['object'] as String;
    final user = UserModel.fromJson(res['user'] as Map<String, dynamic>);

    await _storage.saveToken(token);
    await _storage.saveUserId(user.id);
    await _storage.saveString('user_json', user.toJsonString());

    return (user: user, token: token);
  }

  Future<({UserModel user, String token})> login({
    required String email,
    required String password,
  }) async {
    final res = await _authApi.login(email: email, password: password);

    if (res['code'] != 200) {
      throw AppException(res['message']?.toString() ?? 'Login failed');
    }

    return _saveSession(res);
  }

  // Confirms the signup OTP; the backend returns a token, so the user is
  // signed in right away (same result as login).
  Future<({UserModel user, String token})> verifySignupOtp(
    String email,
    String otp,
  ) async {
    final res = await _authApi.verifySignupOtp(email, otp);

    if (res['code'] != 200) {
      throw AppException(res['message']?.toString() ?? 'Verification failed');
    }

    return _saveSession(res);
  }

  Future<void> resendSignupOtp(String email) async {
    final res = await _authApi.resendSignupOtp(email);

    if (res['code'] != 200) {
      throw AppException(res['message']?.toString() ?? 'Could not resend code');
    }
  }

  Future<({String token, Map<String, dynamic> admin})> adminLogin({
    required String email,
    required String password,
  }) async {
    final res = await _authApi.adminLogin(email: email, password: password);
    debugPrint('LOGIN RESPONSE: $res');

    if (res['code'] != 200 && res['code'] != 201) {
      throw AppException(res['message']?.toString() ?? 'Admin login failed');
    }

    final token = res['object'] as String;
    final admin = res['admin'] as Map<String, dynamic>;

    // ✅ saveToken() now also caches in _memoryToken so the Dio interceptor
    // reads it immediately on the next request without any async delay.
    await _storage.saveToken(token);
    await _storage.saveString('is_admin', 'true');

    return (token: token, admin: admin);
  }

  // The backend can answer HTTP 200 with a non-200 `code` in the body
  // (e.g. "No account found"), so check it instead of assuming success.
  void _ensureOk(Map<String, dynamic> res, String fallback) {
    if (res['code'] != 200) {
      throw AppException(res['message']?.toString() ?? fallback);
    }
  }

  Future<void> sendOtp(String email) async {
    _ensureOk(await _authApi.sendOtp(email), 'Could not send code');
  }

  Future<void> verifyOtp(String email, String otp) async {
    _ensureOk(await _authApi.verifyOtp(email, otp), 'Invalid code');
  }

  Future<void> resetPassword(String email, String newPassword) async {
    _ensureOk(
      await _authApi.resetPassword(email, newPassword),
      'Could not reset password',
    );
  }

  Future<void> logout() async {
    // ✅ clearAll() also clears _memoryToken so no stale token lingers
    await _storage.clearAll();
  }

  Future<UserModel?> getCachedUser() async {
    final json = await _storage.getString('user_json');
    if (json == null) return null;
    return UserModel.fromJsonString(json);
  }

  Future<String?> getCachedToken() => _storage.getToken();

  Future<bool> isLoggedIn() => _storage.hasToken();
}