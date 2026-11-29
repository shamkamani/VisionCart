import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/admin_dashboard_provider.dart';
import '../widgets/admin_stat_card.dart';
import '../widgets/revenue_chart.dart';
import '../widgets/order_status_pie.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminDashboardProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Dashboard', style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(adminDashboardProvider.notifier).refresh(),
          ),
        ],
      ),
      body: statsAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text(e.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () =>
                    ref.read(adminDashboardProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (stats) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () =>
              ref.read(adminDashboardProvider.notifier).refresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GridView.count(
                  crossAxisCount:
                      MediaQuery.of(context).size.width > 600 ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    AdminStatCard(label: 'Total Revenue',
                        value: '\$${stats.totalRevenue.toStringAsFixed(0)}',
                        icon: Icons.attach_money_rounded,
                        color: AppColors.success),
                    AdminStatCard(label: 'Total Orders',
                        value: '${stats.totalOrders}',
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.primary),
                    AdminStatCard(label: 'Total Users',
                        value: '${stats.totalUsers}',
                        icon: Icons.people_rounded,
                        color: AppColors.secondary),
                    AdminStatCard(label: 'Products',
                        value: '${stats.totalProducts}',
                        icon: Icons.inventory_2_rounded,
                        color: AppColors.warning),
                    AdminStatCard(label: 'Pending',
                        value: '${stats.pendingOrders}',
                        icon: Icons.hourglass_top_rounded,
                        color: AppColors.warning),
                    AdminStatCard(label: 'Delivered',
                        value: '${stats.deliveredOrders}',
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success),
                    AdminStatCard(label: 'Cancelled',
                        value: '${stats.cancelledOrders}',
                        icon: Icons.cancel_rounded,
                        color: AppColors.error),
                    AdminStatCard(label: 'AR Sessions',
                        value: '${stats.arSessionCount}',
                        icon: Icons.view_in_ar_rounded,
                        color: AppColors.primaryDark),
                  ],
                ),
                const SizedBox(height: 24),
                _SectionTitle('Revenue (last 7 days)'),
                const SizedBox(height: 12),
                RevenueChart(points: stats.revenueChart),
                const SizedBox(height: 24),
                _SectionTitle('Order Breakdown'),
                const SizedBox(height: 12),
                OrderStatusPie(
                  pending:   stats.pendingOrders,
                  delivered: stats.deliveredOrders,
                  cancelled: stats.cancelledOrders,
                  other:     stats.totalOrders -
                      stats.pendingOrders -
                      stats.deliveredOrders -
                      stats.cancelledOrders,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.h3);
}