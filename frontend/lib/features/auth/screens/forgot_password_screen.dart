// ── FORGOT PASSWORD — visual redesign only, all logic preserved ──────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/app_button.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_textfield.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ctrl    = TextEditingController();

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _ctrl.text.trim();
    await ref.read(authProvider.notifier).sendOtp(email);
    if (mounted) context.push(AppRoutes.otpVerification, extra: {'email': email});
  }

  @override
  Widget build(BuildContext context) {
    final auth    = ref.watch(authProvider);
    final loading = auth.status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        leading: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.pop(),
            child: Container(
              margin: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 18.sp, color: AppColors.textPrimary),
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: -60, right: -60,
            child: Container(
              width: 220.w, height: 220.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primarySurface.withValues(alpha: 0.4),
              ),
            ),
          ),
          Positioned(
            bottom: -80, left: -60,
            child: Container(
              width: 260.w, height: 260.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceVariant.withValues(alpha: 0.9),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    40.verticalSpace,
                    // Icon box — white card with navy icon
                    Container(
                      width: 72.w, height: 72.w,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 12)],
                      ),
                      child: Icon(Icons.lock_reset_rounded,
                          size: 34.sp, color: AppColors.primary),
                    ),
                    24.verticalSpace,
                    Text('Forgot Password?', style: AppTextStyles.h1),
                    10.verticalSpace,
                    Text(
                      "Enter your email and we'll send a 6-digit OTP.",
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ),
                    32.verticalSpace,
                    AuthTextField(
                      label: 'Email Address',
                      hint: 'hello@visioncart.com',
                      controller: _ctrl,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.alternate_email_rounded,
                      validator: Validators.email,
                      onEditingComplete: _send,
                    ),
                    if (auth.status == AuthStatus.error && auth.error != null) ...[
                      12.verticalSpace,
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
                        ),
                        child: Text(auth.error!,
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.error)),
                      ),
                    ],
                    24.verticalSpace,
                    AppButton(text: 'Send OTP', loading: loading, onTap: _send),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
