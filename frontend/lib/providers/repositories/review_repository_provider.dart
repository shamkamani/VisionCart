import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/review_api.dart';
import '../../data/repositories/review_repository.dart';
import '../core/dio_provider.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(ReviewApi(ref.watch(dioClientProvider)));
});