import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/ar_api.dart';
import '../../data/repositories/ar_repository.dart';
import '../core/dio_provider.dart';

final arRepositoryProvider = Provider<ArRepository>((ref) {
  return ArRepository(ArApi(ref.watch(dioClientProvider)));
});