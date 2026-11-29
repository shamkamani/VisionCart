import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart'; // ✅ needed here for StateProvider
import '../data/models/user_model.dart';
import 'core/storage_provider.dart';

final currentUserProvider = StateProvider<UserModel?>((ref) => null);

final currentUserIdProvider = Provider<int?>(
    (ref) => ref.watch(currentUserProvider)?.id);

final isAuthenticatedProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  return storage.hasToken();
});