import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../core/network/dio_client.dart';
import 'storage_provider.dart';

// ✅ A plain StateProvider<String?> that AuthNotifier writes to after
// login/logout. Kept separate from authProvider to avoid the circular
// dependency: dioClientProvider → authProvider → authRepositoryProvider
// → authApiProvider → dioClientProvider.
final authTokenProvider = StateProvider<String?>((ref) => null);

// ✅ FIX: DioClient is created ONCE and never rebuilt.
// We use ref.listen (side-effect) instead of ref.watch (rebuild trigger)
// so that token changes call setToken()/clearToken() imperatively on the
// same stable instance — instead of destroying and recreating DioClient
// (which invalidated adminCategoriesProvider mid-dialog and caused the
// _ElementLifecycle.inactive crash when the widget tree rebuilt while
// the dialog was still mounted).
final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.read(secureStorageProvider);
  final client  = DioClient(storage);

  // Set initial token if already available (e.g. app restart with cached token)
  final initialToken = ref.read(authTokenProvider);
  if (initialToken != null) client.setToken(initialToken);

  // Listen for future token changes without rebuilding this provider
  ref.listen<String?>(authTokenProvider, (_, token) {
    if (token != null) {
      client.setToken(token);
    } else {
      client.clearToken();
    }
  });

  return client;
});