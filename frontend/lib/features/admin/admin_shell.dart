import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_routes.dart';

class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  static const _items = [
    _NavItem(icon: Icons.dashboard_rounded,    label: 'Dashboard',  route: AppRoutes.adminDashboard),
    _NavItem(icon: Icons.inventory_2_rounded,  label: 'Products',   route: AppRoutes.adminProducts),
    _NavItem(icon: Icons.category_rounded,     label: 'Categories', route: AppRoutes.adminCategories),
    _NavItem(icon: Icons.receipt_long_rounded, label: 'Orders',     route: AppRoutes.adminOrders),
    _NavItem(icon: Icons.people_rounded,       label: 'Users',      route: AppRoutes.adminUsers),
    _NavItem(icon: Icons.star_rounded,         label: 'Reviews',    route: AppRoutes.adminReviews),
  ];

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    // ✅ FIX: exact match first, then prefix — prevents /admin matching all routes
    for (int i = 0; i < _items.length; i++) {
      if (location == _items[i].route) return i;
    }
    for (int i = _items.length - 1; i >= 0; i--) {
      if (location.startsWith(_items[i].route) && _items[i].route != AppRoutes.adminDashboard) return i;
    }
    // dashboard is the fallback
    if (location.startsWith(AppRoutes.adminDashboard)) return 0;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _selectedIndex(context);
    final isWide = MediaQuery.of(context).size.width >= 800;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: idx,
              onDestinationSelected: (i) => context.go(_items[i].route),
              extended: true,
              minExtendedWidth: 200,
              backgroundColor: AppColors.surface,
              selectedIconTheme: const IconThemeData(color: AppColors.primary),
              selectedLabelTextStyle: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
              unselectedIconTheme: const IconThemeData(color: AppColors.textSecondary),
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('VisionCart\nAdmin', textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              destinations: _items.map((e) => NavigationRailDestination(icon: Icon(e.icon), label: Text(e.label))).toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => context.go(_items[i].route),
        destinations: _items.map((e) => NavigationDestination(icon: Icon(e.icon), label: e.label)).toList(),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;
  const _NavItem({required this.icon, required this.label, required this.route});
}