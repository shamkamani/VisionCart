// ── OTP VERIFICATION — used for both signup verification and password reset ──
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

enum OtpPurpose { signup, resetPassword }

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String email;
  final OtpPurpose purpose;
  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.purpose = OtpPurpose.resetPassword,
  });
  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  static const _resendSeconds = 30;

  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focusNodes  = List.generate(6, (_) => FocusNode());
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _verified     = false;

  Timer? _timer;
  int _cooldown = _resendSeconds;

  bool get _isSignup => widget.purpose == OtpPurpose.signup;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes)  f.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    _cooldown = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  String get _otp => _controllers.map((c) => c.text).join();

  Future<void> _verifyOtp() async {
    if (_otp.length < 6) return;
    final notifier = ref.read(authProvider.notifier);

    if (_isSignup) {
      final ok = await notifier.verifySignupOtp(widget.email, _otp);
      if (ok && mounted) context.go(AppRoutes.home);
    } else {
      final ok = await notifier.verifyOtp(widget.email, _otp);
      if (ok && mounted) setState(() => _verified = true);
    }
  }

  Future<void> _resend() async {
    if (_cooldown > 0) return;
    final notifier = ref.read(authProvider.notifier);

    final ok = _isSignup
        ? await notifier.resendSignupOtp(widget.email)
        : await notifier.sendOtp(widget.email);

    if (!mounted || !ok) return;

    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes[0].requestFocus();
    setState(_startCooldown);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('A new code was sent to your email')),
    );
  }

  Future<void> _resetPassword() async {
    if (_passCtrl.text != _confirmCtrl.text) return;
    final ok = await ref.read(authProvider.notifier).resetPassword(
          widget.email,
          _passCtrl.text,
        );
    if (ok && mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final auth    = ref.watch(authProvider);
    final loading = auth.status == AuthStatus.loading;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              size: 18.sp, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: -60, left: -60,
            child: Container(
              width: 220.w, height: 220.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primarySurface.withValues(alpha: 0.4),
              ),
            ),
          ),
          Positioned(
            bottom: -80, right: -60,
            child: Container(
              width: 260.w, height: 260.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceVariant.withValues(alpha: 0.9),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      40.verticalSpace,
                      // White card icon box
                      Container(
                        width: 72.w, height: 72.w,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 12)],
                        ),
                        child: Icon(
                          _verified
                              ? Icons.lock_open_rounded
                              : (_isSignup
                                  ? Icons.mark_email_unread_outlined
                                  : Icons.sms_outlined),
                          size: 34.sp, color: AppColors.primary,
                        ),
                      ),
                      24.verticalSpace,
                      Text(
                        _verified
                            ? 'New Password'
                            : (_isSignup ? 'Verify Email' : 'Enter OTP'),
                        style: AppTextStyles.h1,
                      ),
                      10.verticalSpace,
                      Text(
                        _verified
                            ? 'Create a strong new password'
                            : 'Enter the 6-digit code sent to ${widget.email}',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                      ),
                      32.verticalSpace,

                      if (!_verified) ...[
                        // OTP digit boxes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (i) {
                            return SizedBox(
                              width: 46.w,
                              height: 56.h,
                              child: TextFormField(
                                controller: _controllers[i],
                                focusNode: _focusNodes[i],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                textAlignVertical: TextAlignVertical.center,
                                cursorColor: AppColors.primary,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(1),
                                ],
                                style: AppTextStyles.h2.copyWith(
                                  fontSize: 22.sp,
                                  height: 1.0,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  counterText: '',
                                  contentPadding: EdgeInsets.zero,
                                  filled: true,
                                  fillColor: AppColors.surfaceVariant,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: const BorderSide(
                                        color: AppColors.primary, width: 2),
                                  ),
                                ),
                                onChanged: (v) {
                                  if (v.isNotEmpty && i < 5) {
                                    _focusNodes[i + 1].requestFocus();
                                  } else if (v.isEmpty && i > 0) {
                                    _focusNodes[i - 1].requestFocus();
                                  }
                                  setState(() {});
                                },
                              ),
                            );
                          }),
                        ),
                        28.verticalSpace,
                        AppButton(
                          text: _isSignup ? 'Verify Email' : 'Verify OTP',
                          loading: loading,
                          onTap: _otp.length == 6 ? _verifyOtp : null,
                        ),
                        12.verticalSpace,
                        Center(
                          child: TextButton(
                            onPressed: (_cooldown > 0 || loading) ? null : _resend,
                            child: Text(
                              _cooldown > 0
                                  ? 'Resend code in ${_cooldown}s'
                                  : 'Resend code',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: _cooldown > 0
                                    ? AppColors.textSecondary
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        // New password fields
                        AuthTextField(
                          label: 'New Password',
                          hint: '••••••••',
                          controller: _passCtrl,
                          isPassword: true,
                          prefixIcon: Icons.lock_outline_rounded,
                          validator: Validators.password,
                        ),
                        14.verticalSpace,
                        AuthTextField(
                          label: 'Confirm Password',
                          hint: '••••••••',
                          controller: _confirmCtrl,
                          isPassword: true,
                          prefixIcon: Icons.lock_outline_rounded,
                          textInputAction: TextInputAction.done,
                          validator: (v) => Validators.confirmPassword(v, _passCtrl.text),
                        ),
                        24.verticalSpace,
                        AppButton(
                          text: 'Reset Password',
                          loading: loading,
                          onTap: _resetPassword,
                        ),
                      ],

                      if (auth.status == AuthStatus.error && auth.error != null) ...[
                        16.verticalSpace,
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
                    ],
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