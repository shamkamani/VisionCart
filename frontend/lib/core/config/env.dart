import 'package:flutter/foundation.dart';

class Env {
  Env._();

  // Default is your PC's address on the Wi-Fi network.
  // Override it with: flutter run --dart-define=API_BASE=http://<PC-IPv4>:3000
  static const String _apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'http://192.168.100.68:3000',
  );

  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:3000';
    return _apiBase;
  }

  static String get uploadsBase => '$baseUrl/uploads';

  static const String currency = 'PKR';
  static const String currencySymbol = 'Rs.';
}