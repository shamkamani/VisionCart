import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/order_model.dart';
import '../../../providers/app_providers.dart';
import '../../../providers/repositories/order_repository_provider.dart';

/// All orders (admin use).
final allOrdersProvider = FutureProvider<List<OrderModel>>(
    (ref) => ref.watch(orderRepositoryProvider).getAllOrders());

/// Orders of the logged-in customer, newest first.
final userOrdersProvider =
    FutureProvider.autoDispose<List<OrderModel>>((ref) async {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return [];
  final list = await ref.watch(orderRepositoryProvider).getUserOrders(uid);
  list.sort((a, b) {
    final x = a.createdAt, y = b.createdAt;
    if (x == null || y == null) return b.id.compareTo(a.id);
    return y.compareTo(x);
  });
  return list;
});

final orderDetailProvider =
    FutureProvider.autoDispose.family<OrderModel, int>((ref, id) =>
        ref.watch(orderRepositoryProvider).getOrderById(id));

final orderTrackingProvider =
    FutureProvider.autoDispose.family<OrderTrackingModel, int>((ref, id) =>
        ref.watch(orderRepositoryProvider).getTracking(id));