import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/auth_api.dart';
import '../../data/repositories/auth_repository.dart';
import '../core/dio_provider.dart';
import '../core/storage_provider.dart';

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(dioClientProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(authApiProvider),
    ref.watch(secureStorageProvider),
  ),
);