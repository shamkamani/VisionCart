import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/user_model.dart';
import '../../../../providers/repositories/admin_repository_provider.dart';

class AdminUsersNotifier extends AsyncNotifier<List<UserModel>> {
  @override
  Future<List<UserModel>> build() =>
      ref.read(adminRepositoryProvider).getAllUsers();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(adminRepositoryProvider).getAllUsers());
  }

  Future<void> updateStatus(int userId, String status) async {
    final updated = await ref
        .read(adminRepositoryProvider)
        .updateUserStatus(userId, status);
    state = AsyncData(
      (state.asData?.value ?? <UserModel>[])
          .map((u) => u.id == userId ? updated : u)
          .toList(),
    );
  }

  Future<void> deleteUser(int userId) async {
    await ref.read(adminRepositoryProvider).deleteUser(userId);
    state = AsyncData(
        (state.asData?.value ?? <UserModel>[])
            .where((u) => u.id != userId)
            .toList());
  }
}

final adminUsersProvider =
    AsyncNotifierProvider<AdminUsersNotifier, List<UserModel>>(
        AdminUsersNotifier.new);