import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/order_model.dart';
import '../../../../providers/repositories/admin_repository_provider.dart';

class AdminOrdersNotifier extends AsyncNotifier<List<OrderModel>> {
  String? _statusFilter;

  @override
  Future<List<OrderModel>> build() => _fetch();

  Future<List<OrderModel>> _fetch() =>
      ref.read(adminRepositoryProvider).getAllOrders(status: _statusFilter);

  Future<void> setFilter(String? status) async {
    _statusFilter = status;
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  /// Changes the status on the server (history, restock and refund happen
  /// there), then reloads the list. Throws if the server rejects the change.
  Future<void> updateStatus(int orderId, String newStatus) async {
    await ref
        .read(adminRepositoryProvider)
        .updateOrderStatus(orderId, newStatus);
    state = AsyncData(await _fetch());
  }
}

final adminOrdersProvider =
    AsyncNotifierProvider<AdminOrdersNotifier, List<OrderModel>>(
        AdminOrdersNotifier.new);