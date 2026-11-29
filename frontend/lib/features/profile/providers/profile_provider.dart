import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../providers/repositories/user_repository_provider.dart';
import '../../../providers/app_providers.dart';

class ProfileNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final UserRepository _repo;
  final Ref _ref;

  ProfileNotifier(this._repo, this._ref) : super(const AsyncValue.loading()) {
    // initialize state after super is done
    state = AsyncValue.data(_ref.read(currentUserProvider));
  }

  Future<bool> update(Map<String, dynamic> updates) async {
    final uid = _ref.read(currentUserIdProvider);
    if (uid == null) return false;
    try {
      final user = await _repo.updateUser(uid, updates);
      _ref.read(currentUserProvider.notifier).state = user;
      state = AsyncValue.data(user);
      return true;
    } catch (e, s) {
      state = AsyncValue.error(e, s);
      return false;
    }
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, AsyncValue<UserModel?>>(
        (ref) => ProfileNotifier(ref.watch(userRepositoryProvider), ref));