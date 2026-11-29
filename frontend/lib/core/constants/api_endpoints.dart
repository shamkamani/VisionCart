class ApiEndpoints {
  ApiEndpoints._();

  // AUTH
  static const String register        = '/auth/register';
  static const String login           = '/auth/login';
  static const String adminLogin      = '/auth/admin/login';
  static const String sendOtp         = '/auth/sendOtp';
  static const String verifyOtp       = '/auth/verifyOtp';
  static const String resetPassword   = '/auth/resetPassword';
  static const String verifySignupOtp = '/auth/verifySignupOtp';
  static const String resendSignupOtp = '/auth/resendSignupOtp';

  // USERS
  static const String createUser   = '/user/create';
  static const String allUsers     = '/user';
  static const String checkEmail   = '/user/checkEmail';
  static String userById(int id)   => '/user/$id';
  static String updateUser(int id) => '/user/$id';
  static String deleteUser(int id) => '/user/$id';
  static String resetUserPassword(int id) => '/user/resetPassword/$id';

  // PRODUCTS
  static const String allProducts    = '/products';
  static const String createProduct  = '/products/create';
  static const String searchProducts = '/products/search';
  static String productById(int id)         => '/products/$id';
  static String productsByCategory(int id)  => '/products/category/$id';
  static String updateProduct(int id)       => '/products/update/$id';
  static String deleteProduct(int id)       => '/products/$id';

  // CATEGORIES
  static const String allCategories    = '/categories';
  static const String createCategory   = '/categories/create';
  static String categoryById(int id)   => '/categories/$id';
  static String updateCategory(int id) => '/categories/update/$id';
  static String deleteCategory(int id) => '/categories/$id';

  // CART
  static const String addToCart       = '/cart/add';
  static const String allCart         = '/cart';
  static String cartById(int id)      => '/cart/$id';
  static String cartByUser(int uid)   => '/cart/user/$uid';
  static String increaseQty(int id)   => '/cart/$id/increase';
  static String decreaseQty(int id)   => '/cart/$id/decrease';
  static String removeCart(int cartId) => '/cart/$cartId';
  static String clearCart(int userId)  => '/cart/user/$userId/clear';

  // WISHLIST
  static String addWishlist(int pid)    => '/wishlist/add/$pid';
  static const String myWishlist        = '/wishlist';
  static String removeWishlist(int pid) => '/wishlist/remove/$pid';
  static String checkWishlist(int pid)  => '/wishlist/check/$pid';

  // ORDERS
  static const String createOrder   = '/order';
  static const String allOrders     = '/order';
  static String orderById(int id)   => '/order/$id';
  static String updateOrder(int id) => '/order/$id';
  static String deleteOrder(int id) => '/order/$id';

  // REVIEWS
  static const String createReview        = '/reviews/create';
  static String reviewsByProduct(int pid) => '/reviews/product/$pid';
  static String reviewsByUser(int uid)    => '/reviews/user/$uid';

  // PAYMENT
  static const String allPayments         = '/payment-gateway';
  static const String createPaymentIntent = '/payment-gateway/create-intent';
  static const String paymentWebhook      = '/payment-gateway/webhook';

  // AR
  static const String logArSession   = '/ar/session/log';
  static const String arTopProducts  = '/ar/top-products';
  static const String arSessionCount = '/ar/count';

  // AI
  static const String aiRecommendations = '/ai/recommendations';
  static const String aiPreferences     = '/ai/preferences';
  static const String aiRules           = '/ai/rules';

  // ADMIN
  static const String adminStats           = '/admin/stats';
  static const String adminAllUsers        = '/admin/users';
  static String adminUpdateUser(int id)    => '/admin/users/$id';
  static String adminDeleteUser(int id)    => '/admin/users/$id';
  static const String adminCreateProduct   = '/admin/products';
  static String adminUpdateProduct(int id) => '/admin/products/$id';
  static String adminDeleteProduct(int id) => '/admin/products/$id';
  static const String adminCreateCategory  = '/admin/categories';
  static String adminUpdateCategory(int id) => '/admin/categories/$id';
  static String adminDeleteCategory(int id) => '/admin/categories/$id';
  static const String adminAllOrders       = '/admin/orders';
  static String adminUpdateOrder(int id)   => '/admin/orders/$id';
  static const String adminAllReviews      = '/admin/reviews';
  static String adminDeleteReview(int id)  => '/admin/reviews/$id';
}