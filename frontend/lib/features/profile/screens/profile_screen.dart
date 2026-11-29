// ── PROFILE SCREEN — visual redesign only, all logic preserved ───────────────
// Changes: glassBackground tiles/dialogs/sheets → white with border,
// AR bottom sheet → white, edit sheet → white, logout dialog → white.
// Fix: logout now uses pre-captured GoRouter to survive async gap in ShellRoute.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../auth/providers/auth_provider.dart';
import '../widgets/profile_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'My Profile', showBack: true),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const ProfileHeader(),
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('GENERAL', style: AppTextStyles.sectionLabel),
                  12.verticalSpace,
                  _SettingsTile(
                    icon: Icons.shopping_bag_outlined,
                    label: 'My Orders',
                    onTap: () => context.push(AppRoutes.orders),
                  ),
                  _SettingsTile(
                    icon: Icons.favorite_border_rounded,
                    label: 'Wishlist',
                    onTap: () => context.push(AppRoutes.wishlist),
                  ),
                  _SettingsTile(
                    icon: Icons.auto_awesome_outlined,
                    label: 'AI Recommendations',
                    onTap: () => context.push(AppRoutes.aiRecommendation),
                  ),
                  _SettingsTile(
                    icon: Icons.view_in_ar_rounded,
                    label: 'AR Try-On',
                    onTap: () => _showArComingSoon(context),
                  ),
                  24.verticalSpace,
                  Text('ACCOUNT', style: AppTextStyles.sectionLabel),
                  12.verticalSpace,
                  _SettingsTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Edit Profile',
                    onTap: () => _showEditProfileSheet(context, ref),
                  ),
                  _SettingsTile(
                    icon: Icons.lock_outline_rounded,
                    label: 'Change Password',
                    onTap: () => context.push(AppRoutes.forgotPassword),
                  ),
                  24.verticalSpace,
                  _LogoutButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showArComingSoon(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        side: const BorderSide(color: AppColors.border),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            20.verticalSpace,
            Container(
              width: 56.w, height: 56.w,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.view_in_ar_rounded,
                  size: 28.sp, color: AppColors.primary),
            ),
            16.verticalSpace,
            Text('AR Try-On', style: AppTextStyles.h3),
            8.verticalSpace,
            Text(
              'Open a product page and tap the AR button to try it on in your space.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        side: const BorderSide(color: AppColors.border),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 24.w, right: 24.w, top: 24.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            16.verticalSpace,
            Text('Edit Profile', style: AppTextStyles.h3),
            16.verticalSpace,
            Text('Profile editing screen coming soon.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary)),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SettingsTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 6)],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              Container(
                width: 36.w, height: 36.w,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, size: 20.sp, color: AppColors.primary),
              ),
              14.horizontalSpace,
              Expanded(child: Text(label, style: AppTextStyles.labelLarge)),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 14.sp, color: AppColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: () async {
        // ✅ Capture router BEFORE any await — survives async gap in ShellRoute
        final router = GoRouter.of(context);

        final confirm = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
              side: const BorderSide(color: AppColors.border),
            ),
            title: Text('Logout?', style: AppTextStyles.h3),
            content: Text(
              'Are you sure you want to logout?',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text('Cancel',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text('Logout',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.error)),
              ),
            ],
          ),
        );

        if (confirm == true) {
          await ref.read(authProvider.notifier).logout();
          // ✅ Use pre-captured router — context.go() can silently fail
          // after an await inside a ShellRoute child
          router.go(AppRoutes.login);
        }
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(Icons.logout_rounded, color: AppColors.error, size: 22.sp),
            14.horizontalSpace,
            Text('Logout',
                style:
                    AppTextStyles.labelLarge.copyWith(color: AppColors.error)),
          ],
        ),
      ),
    );
  }
}