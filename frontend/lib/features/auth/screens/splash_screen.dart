import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/core/storage_provider.dart';
import '../../../providers/app_providers.dart';
import '../../../data/models/user_model.dart';
import '../../../routes/app_routes.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);

    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );

    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final storage = ref.read(secureStorageProvider);
    final hasToken = await storage.hasToken();
    if (!mounted) return;

    if (hasToken) {
      final stored = await storage.getString('user_json');
      if (stored != null) {
        final user = UserModel.fromJsonString(stored);
        ref.read(currentUserProvider.notifier).state = user;
        ref.read(authProvider.notifier).loadCachedUser();
      }
      if (!mounted) return;
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Warm off-white background — clean and airy
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Subtle ambient blobs — very light, barely visible ────────
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300.w,
              height: 300.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primarySurface.withValues(alpha: 0.5),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            right: -80,
            child: Container(
              width: 350.w,
              height: 350.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceVariant.withValues(alpha: 0.8),
              ),
            ),
          ),

          // ── Main content ─────────────────────────────────────────────
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Logo card — white with soft shadow ────────────
                    Container(
                      width: 110.w,
                      height: 110.w,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(28.r),
                        border: Border.all(
                            color: AppColors.border, width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.view_in_ar_rounded,
                        size: 50.sp,
                        color: AppColors.primary,
                      ),
                    ),

                    28.verticalSpace,

                    // ── Brand name — Outfit bold navy ──────────────────
                    Text(
                      'VisionCart',
                      style: AppTextStyles.displayLarge,
                    ),

                    8.verticalSpace,

                    // ── Tagline ───────────────────────────────────────
                    Text(
                      'AI-Powered AR Shopping',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),

                    52.verticalSpace,

                    // ── Loading indicator — navy ───────────────────────
                    SizedBox(
                      width: 36.w,
                      height: 36.w,
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        backgroundColor: AppColors.primarySurface,
                        strokeWidth: 2.5,
                      ),
                    ),

                    16.verticalSpace,

                    // ── Initializing label ────────────────────────────
                    Text(
                      'INITIALIZING',
                      style: AppTextStyles.labelSmall.copyWith(
                        letterSpacing: 2,
                      ),
                    ),

                    12.verticalSpace,

                    // ── Progress bar ──────────────────────────────────
                    Container(
                      width: 120.w,
                      height: 2,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 0.75,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom powered-by label ──────────────────────────────────
          Positioned(
            bottom: 40.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome_rounded,
                    size: 14.sp,
                    color: AppColors.textHint),
                6.horizontalSpace,
                Text(
                  'Powered by Vision Engine',
                  style: AppTextStyles.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
