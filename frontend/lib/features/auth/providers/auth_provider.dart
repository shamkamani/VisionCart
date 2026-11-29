import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../providers/repositories/auth_repository_provider.dart';
import '../../../providers/app_providers.dart';
import '../../../providers/core/dio_provider.dart';
import '../../cart/providers/cart_provider.dart';

enum AuthStatus { idle, loading, success, error }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? error;

  const AuthState({this.status = AuthStatus.idle, this.user, this.error});

  AuthState copyWith({AuthStatus? status, UserModel? user, String? error}) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        error: error,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  final Ref _ref;

  AuthNotifier(this._repo, this._ref) : super(const AuthState()) {
    loadCachedUser();
  }

  void _setToken(String? token) {
    _ref.read(authTokenProvider.notifier).state = token;
  }

  Future<void> loadCachedUser() async {
    final user  = await _repo.getCachedUser();
    final token = await _repo.getCachedToken();

    if (user != null && token != null) {
      _setToken(token);
      _ref.read(currentUserProvider.notifier).state = user;
      state = state.copyWith(status: AuthStatus.success, user: user);

      await _ref.read(cartProvider.notifier).loadCart();
    }
  }

  void _loading() =>
      state = state.copyWith(status: AuthStatus.loading, error: null);

  void _success([UserModel? user]) {
    state = state.copyWith(status: AuthStatus.success, user: user, error: null);
    if (user != null) _ref.read(currentUserProvider.notifier).state = user;
  }

  void _error(Object e) => state = state.copyWith(
    status: AuthStatus.error,
    error: e.toString().replaceAll('Exception: ', ''),
  );

  Future<bool> login(String email, String password) async {
    _loading();
    try {
      final result = await _repo.login(email: email, password: password);
      _setToken(result.token);
      _success(result.user);
      return true;
    } catch (e) {
      _error(e);
      return false;
    }
  }

  Future<bool> adminLogin(String email, String password) async {
    _loading();
    try {
      final result = await _repo.adminLogin(email: email, password: password);
      _setToken(result.token);
      state = state.copyWith(status: AuthStatus.success);
      return true;
    } catch (e) {
      _error(e);
      return false;
    }
  }

  // Creates the account and triggers the signup OTP email.
  // The user is NOT logged in here; they log in after verifying the OTP.
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
  }) async {
    _loading();
    try {
      await _repo.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        phone: phone,
      );
      state = state.copyWith(status: AuthStatus.success);
      return true;
    } catch (e) {
      _error(e);
      return false;
    }
  }

  // Verifies the signup OTP. On success the backend returns a token
  // (same shape as login), so the user is signed in straight away.
  Future<bool> verifySignupOtp(String email, String otp) async {
    _loading();
    try {
      final result = await _repo.verifySignupOtp(email, otp);
      _setToken(result.token);
      _success(result.user);
      return true;
    } catch (e) {
      _error(e);
      return false;
    }
  }

  Future<bool> resendSignupOtp(String email) async {
    _loading();
    try {
      await _repo.resendSignupOtp(email);
      state = state.copyWith(status: AuthStatus.success);
      return true;
    } catch (e) {
      _error(e);
      return false;
    }
  }

  Future<bool> sendOtp(String email) async {
    _loading();
    try {
      await _repo.sendOtp(email);
      state = state.copyWith(status: AuthStatus.success);
      return true;
    } catch (e) {
      _error(e);
      return false;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    _loading();
    try {
      await _repo.verifyOtp(email, otp);
      state = state.copyWith(status: AuthStatus.success);
      return true;
    } catch (e) {
      _error(e);
      return false;
    }
  }

  Future<bool> resetPassword(String email, String pw) async {
    _loading();
    try {
      await _repo.resetPassword(email, pw);
      state = state.copyWith(status: AuthStatus.success);
      return true;
    } catch (e) {
      _error(e);
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    _setToken(null);
    _ref.read(currentUserProvider.notifier).state = null;
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.watch(authRepositoryProvider), ref),
);