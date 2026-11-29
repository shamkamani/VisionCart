import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/payment_api.dart';
import '../../data/repositories/payment_repository.dart';
import '../core/dio_provider.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(PaymentApi(ref.watch(dioClientProvider)));
});