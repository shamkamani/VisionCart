import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/ai_api.dart';
import '../../data/repositories/ai_repository.dart';
import '../core/dio_provider.dart';

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return AiRepository(AiApi(ref.watch(dioClientProvider)));
});