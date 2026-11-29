import 'dart:io';
import 'package:flutter/foundation.dart';

class PlatformUtils {
  PlatformUtils._();

  static bool get isAndroid => !kIsWeb && Platform.isAndroid;
  static bool get isIOS     => !kIsWeb && Platform.isIOS;
  static bool get isWeb     => kIsWeb;

  static bool get supportsAr => isAndroid || isIOS;

  static String get platformName {
    if (kIsWeb)          return 'Web';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS)     return 'iOS';
    return 'Unknown';
  }
}