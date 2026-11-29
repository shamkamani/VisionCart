import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../../routes/app_routes.dart';

final navIndexProvider = StateProvider<int>((ref) => 0);

class BottomNavBar extends ConsumerWidget {
  const BottomNavBar({super.key});

  // Fixed logical sizes (not .h / .sp) to avoid "BOTTOM OVERFLOWED".
  static const double _barHeight   = 64;
  static const double _iconSize    = 22;
  static const double _iconPadding = 4;
  static const double _labelSize   = 10;

  static const int _arIndex = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idx       = ref.watch(navIndexProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    final routes = [
      AppRoutes.home,
      AppRoutes.search,
      AppRoutes.search, // AR: pick a product that has a 3D model
      AppRoutes.cart,
      AppRoutes.profile,
    ];

    final items = [
      _NavItem(Icons.home_rounded,          Icons.home_outlined,          'Home'),
      _NavItem(Icons.search_rounded,        Icons.search_outlined,        'Search'),
      _NavItem(Icons.view_in_ar_rounded,    Icons.view_in_ar_rounded,     'AR'),
      _NavItem(Icons.shopping_cart_rounded, Icons.shopping_cart_outlined, 'Cart',
          badge: cartCount),
      _NavItem(Icons.person_rounded,        Icons.person_outline_rounded, 'Profile'),
    ];

    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        height: _barHeight + bottomInset,
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Row(
            children: List.generate(items.length, (i) {
              final item     = items[i];
              final selected = idx == i;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    ref.read(navIndexProvider.notifier).state = i;

                    if (i == _arIndex) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Open a product with the AR badge, then tap "View in AR".',
                            ),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                    }

                    context.go(routes[i]);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.all(_iconPadding),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primarySurface
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              selected ? item.activeIcon : item.icon,
                              size: _iconSize,
                              color: selected
                                  ? AppColors.navActive
                                  : AppColors.navInactive,
                            ),
                          ),
                          if (item.badge != null && item.badge! > 0)
                            Positioned(
                              top: -2,
                              right: -4,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: const BoxDecoration(
                                  color: AppColors.discountBadge,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    item.badge! > 9 ? '9+' : '${item.badge}',
                                    textScaler: TextScaler.noScaling,
                                    style: AppTextStyles.badge
                                        .copyWith(fontSize: 8),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        textScaler: TextScaler.noScaling,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: _labelSize,
                          height: 1.1,
                          color: selected
                              ? AppColors.navActive
                              : AppColors.navInactive,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData activeIcon, icon;
  final String label;
  final int? badge;
  const _NavItem(this.activeIcon, this.icon, this.label, {this.badge});
}