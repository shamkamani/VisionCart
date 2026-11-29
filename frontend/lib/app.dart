import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'routes/router.dart';

class VisionCartApp extends ConsumerWidget {
  const VisionCartApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ FIX: Eagerly initialize authProvider so loadCachedUser() runs
    // immediately on app start. Without this, authProvider is lazy and
    // only builds when first accessed (e.g. on the login screen), so
    // loadCachedUser() never runs on restart — leaving currentUserIdProvider
    // as null, cartProvider loading empty, and addItem() failing silently.
    ref.watch(authProvider);

    final router = ref.watch(routerProvider);
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          title: 'VisionCart',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          routerConfig: router,
        );
      },
    );
  }
}