class AppRoutes {
  AppRoutes._();

  // ── Auth ──
  static const splash          = '/splash';
  static const login           = '/login';
  static const register        = '/register';
  static const forgotPassword  = '/forgot-password';
  static const otpVerification = '/otp-verification';

  // ── Main ──
  static const home             = '/home';
  static const search           = '/search';
  static const categories       = '/categories';
  static const cart             = '/cart';
  static const wishlist         = '/wishlist';
  static const profile          = '/profile';
  static const orders           = '/orders';
  static const aiRecommendation = '/ai-recommendation';

  // ── Checkout / orders ──
  static const orderTracking   = '/order-tracking';
  static const checkout        = '/checkout';
  static const shippingAddress = '/shipping-address';
  static const payment         = '/payment';
  static const orderSuccess    = '/order-success';
  static const arView          = '/ar-view';

  // ── Admin ──
  static const adminDashboard  = '/admin/dashboard';
  static const adminUsers      = '/admin/users';
  static const adminProducts   = '/admin/products';
  static const adminAddProduct = '/admin/products/add';
  static const adminCategories = '/admin/categories';
  static const adminOrders     = '/admin/orders';
  static const adminReviews    = '/admin/reviews';

  // ── Parameterised (match the paths in router.dart) ──
  static String productDetail(int id) => '/product/$id';
  static String categoryProducts(int id, String name) =>
      '/category/$id?name=${Uri.encodeComponent(name)}';
  static String orderDetail(int id)      => '/order/$id';
  static String adminEditProduct(int id) => '/admin/products/$id/edit';
  static String adminOrderDetail(int id) => '/admin/orders/$id';
}