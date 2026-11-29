import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/user_api.dart';
import '../../data/repositories/user_repository.dart';
import '../core/dio_provider.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(UserApi(ref.watch(dioClientProvider)));
});