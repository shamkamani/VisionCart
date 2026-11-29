import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Stripe card sheet works on Android/iOS only (not web).
  if (!kIsWeb) {
    try {
      // Paste your Stripe TEST publishable key here (never share it).
      Stripe.publishableKey = 'pk_test_51UVi8LHTKjgxuYdmjrRVYimB0D7FepflEaLJOGP0mmmpyPjGLB3LamtnhRmnhmc3iR1we5nG22yR9PVXsCrkTePq00P0rsyOU6';
      await Stripe.instance.applySettings();
    } catch (e) {
      debugPrint('Stripe init failed: $e');
    }
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await Hive.initFlutter();
  try {
    await NotificationService.init();
  } catch (e) {
    debugPrint('Notification init failed: $e');
  }

  runApp(
    const ProviderScope(
      child: VisionCartApp(),
    ),
  );
}