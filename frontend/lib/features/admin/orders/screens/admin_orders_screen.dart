import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../routes/app_routes.dart';
import '../providers/admin_orders_provider.dart';
import '../widgets/admin_order_tile.dart';

const _statuses = [
  'all', 'pending', 'processing', 'shipped', 'delivered', 'cancelled'
];

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});
  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _statuses.length, vsync: this);
    _tab.addListener(() {
      if (!_tab.indexIsChanging) {
        final filter = _statuses[_tab.index] == 'all' ? null : _statuses[_tab.index];
        ref.read(adminOrdersProvider.notifier).setFilter(filter);
      }
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(adminOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Orders', style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(adminOrdersProvider.notifier).refresh(),
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.secondary,
          indicatorWeight: 2,
          labelStyle: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
          tabs: _statuses.map((s) => Tab(text: s[0].toUpperCase() + s.substring(1))).toList(),
        ),
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text(e.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.read(adminOrdersProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (orders) {
          // ✅ FIX: client-side filter by current tab status
          final currentStatus = _statuses[_tab.index];
          final filtered = currentStatus == 'all'
              ? orders
              : orders.where((o) => o.status.toLowerCase() == currentStatus).toList();

          final stableCtx = context;
          return filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_rounded, size: 48, color: AppColors.textHint),
                      const SizedBox(height: 12),
                      Text('No $currentStatus orders', style: AppTextStyles.bodyMedium),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => AdminOrderTile(
                    order: filtered[i],
                    onTap: () => stableCtx.push(AppRoutes.adminOrderDetail(filtered[i].id)),
                    onStatusChange: (newStatus) => ref
                        .read(adminOrdersProvider.notifier)
                        .updateStatus(filtered[i].id, newStatus),
                  ),
                );
        },
      ),
    );
  }
}