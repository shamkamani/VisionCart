import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/order_api.dart';
import '../../data/repositories/order_repository.dart';
import '../core/dio_provider.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(OrderApi(ref.watch(dioClientProvider)));
});