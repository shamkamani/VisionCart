// ── REGISTER SCREEN — visual redesign only, all logic/validators preserved ───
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
import '../widgets/password_strength_indicator.dart';
import '../../../shared/widgets/app_link.dart';
import 'otp_verification_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _firstCtrl   = TextEditingController();
  final _lastCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _firstCtrl.dispose(); _lastCtrl.dispose();
    _emailCtrl.dispose(); _phoneCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailCtrl.text.trim();

    final ok = await ref.read(authProvider.notifier).register(
      firstName: _firstCtrl.text.trim(),
      lastName: _lastCtrl.text.trim(),
      email: email,
      phone: _phoneCtrl.text.trim(),
      password: _passCtrl.text,
    );

    // Account created: a code was emailed, so go verify it
    if (ok && mounted) {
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
        title: Text('Create Account', style: AppTextStyles.h2),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Stack(
        children: [
          // Subtle ambient tints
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

          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 40.h),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PERSONAL INFO', style: AppTextStyles.sectionLabel),
                  12.verticalSpace,

                  Row(
                    children: [
                      Expanded(
                        child: AuthTextField(
                          label: 'First Name',
                          hint: 'Ali',
                          controller: _firstCtrl,
                          validator: (v) => Validators.required(v, 'First name'),
                        ),
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: AuthTextField(
                          label: 'Last Name',
                          hint: 'Khan',
                          controller: _lastCtrl,
                          validator: (v) => Validators.required(v, 'Last name'),
                        ),
                      ),
                    ],
                  ),
                  20.verticalSpace,
                  Text('CONTACT DETAILS', style: AppTextStyles.sectionLabel),
                  12.verticalSpace,

                  AuthTextField(
                    label: 'Email',
                    hint: 'hello@visioncart.com',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.alternate_email_rounded,
                    validator: Validators.email,
                  ),
                  12.verticalSpace,

                  AuthTextField(
                    label: 'Phone (optional)',
                    hint: '03001234567',
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone_outlined,
                  ),
                  20.verticalSpace,
                  Text('SECURITY', style: AppTextStyles.sectionLabel),
                  12.verticalSpace,

                  AuthTextField(
                    label: 'Password',
                    hint: '••••••••',
                    controller: _passCtrl,
                    isPassword: true,
                    prefixIcon: Icons.lock_outline_rounded,
                    onChanged: (_) => setState(() {}),
                    validator: Validators.password,
                  ),

                  PasswordStrengthIndicator(password: _passCtrl.text),
                  12.verticalSpace,

                  AuthTextField(
                    label: 'Confirm Password',
                    hint: '••••••••',
                    controller: _confirmCtrl,
                    isPassword: true,
                    prefixIcon: Icons.lock_outline_rounded,
                    textInputAction: TextInputAction.done,
                    validator: (v) =>
                        Validators.confirmPassword(v, _passCtrl.text),
                  ),

                  20.verticalSpace,

                  if (auth.status == AuthStatus.error && auth.error != null) ...[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.2)),
                      ),
                      child: Text(auth.error!,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.error)),
                    ),
                    16.verticalSpace,
                  ],

                  AppButton(
                    text: 'Create Account',
                    loading: loading,
                    onTap: _submit,
                  ),

                  20.verticalSpace,

                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Already have an account? ',
                            style: AppTextStyles.bodySmall),
                        AppLink(
                          text: 'Sign In',
                          onTap: () => context.go(AppRoutes.login),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}