// ── LOGIN SCREEN — visual redesign only, all logic preserved ────────────────
// Changes: background → warm white, logo card → white with border + shadow,
// blobs → very subtle navy tints, text fields → surfaceVariant fill,
// forgot-password link → amber, error container → coral tint, OR divider cleaned.
// ALL providers, validators, routing, and admin-login sheet are untouched.
// Added: unverified accounts are sent to the OTP screen with a fresh code.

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
import '../../../shared/widgets/app_link.dart';
import 'otp_verification_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _emailFN   = FocusNode();
  final _passFN    = FocusNode();

  int _tapCount = 0;
  DateTime? _lastTap;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _emailFN.dispose();
    _passFN.dispose();
    super.dispose();
  }

  void _onLogoTap() {
    final now = DateTime.now();
    if (_lastTap == null ||
        now.difference(_lastTap!) > const Duration(seconds: 2)) {
      _tapCount = 1;
    } else {
      _tapCount++;
    }
    _lastTap = now;
    if (_tapCount >= 3) {
      _tapCount = 0;
      _showAdminLoginSheet();
    }
  }

  void _showAdminLoginSheet() {
    final emailCtrl = TextEditingController(); // ✅ empty — admin enters manually
    final passCtrl  = TextEditingController(); // ✅ empty — admin enters manually
    final formKey   = GlobalKey<FormState>();
    bool loading    = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 36.h),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24.r)),
                border: Border(
                    top: BorderSide(color: AppColors.border)),
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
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
                    Text('Admin Login', style: AppTextStyles.h2),
                    20.verticalSpace,
                    AuthTextField(
                      label: 'Email',
                      hint: 'admin@example.com',
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.alternate_email_rounded,
                      validator: Validators.email,
                    ),
                    14.verticalSpace,
                    AuthTextField(
                      label: 'Password',
                      hint: '••••••••',
                      controller: passCtrl,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline_rounded,
                      textInputAction: TextInputAction.done,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Password is required'
                          : null,
                    ),
                    24.verticalSpace,
                    AppButton(
                      text: 'Login as Admin',
                      loading: loading,
                      onTap: () async {
                        if (!formKey.currentState!.validate()) return;
                        setModalState(() => loading = true);
                        final router = GoRouter.of(context);
                        final success = await ref
                            .read(authProvider.notifier)
                            .adminLogin(
                              emailCtrl.text.trim(),
                              passCtrl.text.trim(),
                            );
                        setModalState(() => loading = false);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (success) router.go(AppRoutes.adminDashboard);
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final email    = _emailCtrl.text.trim();
    final notifier = ref.read(authProvider.notifier);

    final success = await notifier.login(email, _passCtrl.text.trim());
    if (!mounted) return;

    if (success) {
      context.go(AppRoutes.home);
      return;
    }

    // Account exists but the email was never verified:
    // send a fresh code and open the OTP screen.
    final error = ref.read(authProvider).error ?? '';
    if (error.contains('verify your email')) {
      await notifier.resendSignupOtp(email);
      if (!mounted) return;
      context.push(
        AppRoutes.otpVerification,
        extra: {'email': email, 'purpose': OtpPurpose.signup},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth    = ref.watch(authProvider);
    final loading = auth.status == AuthStatus.loading;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Very subtle ambient blobs
          Positioned(
            top: -80, left: -80,
            child: Container(
              width: 280.w, height: 280.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primarySurface.withValues(alpha: 0.4),
              ),
            ),
          ),
          Positioned(
            bottom: -100, right: -60,
            child: Container(
              width: 320.w, height: 320.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceVariant.withValues(alpha: 0.8),
              ),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        40.verticalSpace,

                        // Logo card — triple tap = admin
                        Center(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _onLogoTap,
                            child: Container(
                              width: 280.w,
                              padding: EdgeInsets.symmetric(
                                  vertical: 28.h, horizontal: 24.w),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20.r),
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
                              child: Column(
                                children: [
                                  Container(
                                    width: 64.w, height: 64.w,
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySurface,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.visibility_rounded,
                                      size: 30.sp,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  14.verticalSpace,
                                  Text('VisionCart',
                                      style: AppTextStyles.displayLarge),
                                  6.verticalSpace,
                                  Text(
                                    'Experience the future of\npremium AR shopping.',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        32.verticalSpace,

                        AuthTextField(
                          label: 'Email',
                          hint: 'hello@visioncart.com',
                          controller: _emailCtrl,
                          focusNode: _emailFN,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.alternate_email_rounded,
                          validator: Validators.email,
                          onEditingComplete: () =>
                              FocusScope.of(context).requestFocus(_passFN),
                        ),

                        16.verticalSpace,

                        AuthTextField(
                          label: 'Password',
                          hint: '••••••••',
                          controller: _passCtrl,
                          focusNode: _passFN,
                          isPassword: true,
                          prefixIcon: Icons.lock_outline_rounded,
                          textInputAction: TextInputAction.done,
                          validator: (v) => v == null || v.isEmpty
                              ? 'Password is required'
                              : null,
                          onEditingComplete: _submit,
                        ),

                        6.verticalSpace,

                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.h),
                            child: AppLink(
                              text: 'Forgot Password?',
                              onTap: () =>
                                  context.push(AppRoutes.forgotPassword),
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: AppColors.secondaryLight),
                            ),
                          ),
                        ),

                        if (auth.status == AuthStatus.error &&
                            auth.error != null) ...[
                          10.verticalSpace,
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                  color: AppColors.error
                                      .withValues(alpha: 0.2)),
                            ),
                            child: Text(auth.error!,
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.error)),
                          ),
                        ],

                        22.verticalSpace,

                        AppButton(
                          text: 'Login',
                          loading: loading,
                          onTap: _submit,
                        ),

                        24.verticalSpace,

                        Row(
                          children: [
                            Expanded(
                                child: Divider(color: AppColors.border)),
                            Padding(
                              padding:
                                  EdgeInsets.symmetric(horizontal: 12.w),
                              child: Text('OR',
                                  style: AppTextStyles.labelSmall),
                            ),
                            Expanded(
                                child: Divider(color: AppColors.border)),
                          ],
                        ),

                        20.verticalSpace,

                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("Don't have an account? ",
                                  style: AppTextStyles.bodySmall),
                              AppLink(
                                text: 'Sign Up',
                                onTap: () =>
                                    context.push(AppRoutes.register),
                                style: AppTextStyles.labelMedium
                                    .copyWith(color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),

                        32.verticalSpace,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}