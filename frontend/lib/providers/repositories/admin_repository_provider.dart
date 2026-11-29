import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/dio_provider.dart';
import '../../data/datasources/remote/admin_api.dart';
import '../../data/repositories/admin_repository.dart';

final adminApiProvider = Provider<AdminApi>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AdminApi(dioClient); // ✅ no .dio needed anymore
});

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  final api = ref.watch(adminApiProvider);
  return AdminRepository(api);
});