import 'env.dart';

class AppConfig {
  AppConfig._();

  static const String appName = 'VisionCart';
  static const String appVersion = '1.0.0';
  static const String currency = 'PKR';
  static const String currencySymbol = 'Rs.';

  // Network timeouts
  static const int connectTimeout = 30000; // ms
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  // Pagination
  static const int defaultPageSize = 10;

  // Cache
  static const String tokenKey = 'auth_token';
  static const String userKey = 'current_user';
  static const String themeKey = 'app_theme';

  // Image quality
  static const int imageQuality = 85;
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB

  static String get baseUrl => Env.baseUrl;
  static String get uploadsBase => Env.uploadsBase;
}