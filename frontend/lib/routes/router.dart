import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visioncart/shared/widgets/bottom_navbar.dart';

import '../routes/app_routes.dart';
import '../data/models/product_model.dart';

import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/otp_verification_screen.dart';

import '../features/home/screens/home_screen.dart';
import '../features/search/screens/search_screen.dart';
import '../features/cart/screens/cart_screens.dart';
import '../features/wishlist/screens/wishlist_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/orders/screens/orders_screen.dart';
import '../features/orders/screens/order_detail_screen.dart';
import '../features/orders/screens/order_tracking_screen.dart';
import '../features/checkout/screens/checkout_screen.dart';
import '../features/checkout/screens/shipping_address_screen.dart';
import '../features/checkout/screens/payment_screen.dart' hide ShippingAddressScreen;
import '../features/checkout/screens/order_success_screen.dart';
import '../features/product/screens/product_detail_screen.dart';
import '../features/ai_recommendation/screens/ai_recommendation_screen.dart';
import '../features/ar_view/screens/product_viewer_screen.dart';
import '../features/categories/screens/categories_screen.dart';
import '../features/categories/screens/category_products_screen.dart';
import '../features/admin/dashboard/screens/admin_dashboard_screen.dart';
import '../features/admin/users/screens/admin_users_screen.dart';
import '../features/admin/products/screens/admin_products_screen.dart';
import '../features/admin/products/screens/admin_product_form_screen.dart';
import '../features/admin/categories/screens/admin_categories_screen.dart';
import '../features/admin/orders/screens/admin_orders_screen.dart';
import '../features/admin/orders/screens/admin_order_detail_screen.dart';
import '../features/admin/reviews/screens/admin_reviews_screen.dart';
import '../features/admin/admin_shell.dart';


// ── Main shell scaffold — holds BottomNavBar for all main routes ──────────────
class _MainShell extends StatelessWidget {
  final Widget child;
  const _MainShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: child,
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No route found for: ${state.uri}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
    routes: [

      /// ─── AUTH (no bottom nav) ─────────────────────────────────────────────

      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerification,
        builder: (context, state) {
          final extra   = state.extra as Map<String, dynamic>?;
          final email   = extra?['email'] as String? ?? '';
          // Defaults to password reset so the existing forgot-password flow is unchanged
          final purpose =
              extra?['purpose'] as OtpPurpose? ?? OtpPurpose.resetPassword;
          return OtpVerificationScreen(email: email, purpose: purpose);
        },
      ),

      /// ─── MAIN SHELL (with BottomNavBar) ──────────────────────────────────

      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.search,
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: AppRoutes.categories,
            builder: (context, state) => const CategoriesScreen(),
          ),
          GoRoute(
            path: '/category/:id',
            builder: (context, state) {
              final id   = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              final name = state.uri.queryParameters['name'] ?? 'Category';
              return CategoryProductsScreen(categoryId: id, categoryName: name);
            },
          ),
          GoRoute(
            path: AppRoutes.cart,
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: AppRoutes.wishlist,
            builder: (context, state) => const WishlistScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => const OrdersScreen(),
          ),
          GoRoute(
            path: '/order/:id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              if (id == null) {
                return const Scaffold(
                  body: Center(child: Text('Invalid order ID')),
                );
              }
              return OrderDetailScreen(orderId: id);
            },
          ),
          GoRoute(
            path: AppRoutes.aiRecommendation,
            builder: (context, state) => const AiRecommendationScreen(),
          ),
        ],
      ),

      /// ─── FULL-SCREEN routes (no bottom nav) ──────────────────────────────

      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) {
            return const Scaffold(
              body: Center(child: Text('Invalid product ID')),
            );
          }
          return ProductDetailScreen(productId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.orderTracking,
        builder: (context, state) {
          final extra   = state.extra as Map<String, dynamic>?;
          final orderId = extra?['orderId'] as int? ?? 0;
          return OrderTrackingScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: AppRoutes.shippingAddress,
        builder: (context, state) => const ShippingAddressScreen(),
      ),
      GoRoute(
        path: AppRoutes.payment,
        builder: (context, state) => const PaymentScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderSuccess,
        builder: (context, state) => const OrderSuccessScreen(),
      ),
      GoRoute(
        path: AppRoutes.arView,
        builder: (context, state) {
          final product = state.extra as ProductModel;
          // 3D viewer (+ real AR via Scene Viewer on ARCore phones)
          return ProductViewerScreen(product: product);
        },
      ),

      /// ─── ADMIN SHELL ──────────────────────────────────────────────────────

      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.adminDashboard,
            builder: (_, __) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminUsers,
            builder: (_, __) => const AdminUsersScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminProducts,
            builder: (_, __) => const AdminProductsScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminAddProduct,
            builder: (_, __) => const AdminProductFormScreen(),
          ),
          GoRoute(
            path: '/admin/products/:id/edit',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              return AdminProductFormScreen(productId: id);
            },
          ),
          GoRoute(
            path: AppRoutes.adminCategories,
            builder: (_, __) => const AdminCategoriesScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminOrders,
            builder: (_, __) => const AdminOrdersScreen(),
          ),
          GoRoute(
            path: '/admin/orders/:id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              return AdminOrderDetailScreen(orderId: id ?? 0);
            },
          ),
          GoRoute(
            path: AppRoutes.adminReviews,
            builder: (_, __) => const AdminReviewsScreen(),
          ),
        ],
      ),

    ],
  );
});