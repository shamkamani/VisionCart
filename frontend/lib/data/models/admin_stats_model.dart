/// lib/data/models/admin_stats_model.dart
///
/// Holds all KPIs returned by GET /admin/stats
class AdminStatsModel {
  final int totalUsers;
  final int totalProducts;
  final int totalOrders;
  final int totalCategories;
  final double totalRevenue;
  final int pendingOrders;
  final int deliveredOrders;
  final int cancelledOrders;
  final int arSessionCount;
  final List<RevenuePoint> revenueChart; // last 7 days

  const AdminStatsModel({
    required this.totalUsers,
    required this.totalProducts,
    required this.totalOrders,
    required this.totalCategories,
    required this.totalRevenue,
    required this.pendingOrders,
    required this.deliveredOrders,
    required this.cancelledOrders,
    required this.arSessionCount,
    required this.revenueChart,
  });

  factory AdminStatsModel.fromJson(Map<String, dynamic> j) => AdminStatsModel(
        totalUsers: (j['totalUsers'] as num?)?.toInt() ?? 0,
        totalProducts: (j['totalProducts'] as num?)?.toInt() ?? 0,
        totalOrders: (j['totalOrders'] as num?)?.toInt() ?? 0,
        totalCategories: (j['totalCategories'] as num?)?.toInt() ?? 0,
        totalRevenue: (j['totalRevenue'] as num?)?.toDouble() ?? 0,
        pendingOrders: (j['pendingOrders'] as num?)?.toInt() ?? 0,
        deliveredOrders: (j['deliveredOrders'] as num?)?.toInt() ?? 0,
        cancelledOrders: (j['cancelledOrders'] as num?)?.toInt() ?? 0,
        arSessionCount: (j['arSessionCount'] as num?)?.toInt() ?? 0,
        revenueChart: (j['revenueChart'] as List<dynamic>?)
                ?.map((e) => RevenuePoint.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class RevenuePoint {
  final String label; // e.g. "Mon", "2024-05-13"
  final double revenue;

  const RevenuePoint({required this.label, required this.revenue});

  factory RevenuePoint.fromJson(Map<String, dynamic> j) => RevenuePoint(
        label: j['label'] as String? ?? '',
        revenue: (j['revenue'] as num?)?.toDouble() ?? 0,
      );
}