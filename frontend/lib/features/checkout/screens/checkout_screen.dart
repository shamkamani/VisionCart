import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../cart/widgets/cart_summary.dart';
import '../providers/checkout_provider.dart';
import '../widgets/payment_method_tile.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _firstCtrl   = TextEditingController();
  final _lastCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl    = TextEditingController();
  final _stateCtrl   = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Fresh checkout every time (clears previous order / error).
    Future.microtask(() => ref.read(checkoutProvider.notifier).reset());
  }

  @override
  void dispose() {
    for (final c in [_firstCtrl, _lastCtrl, _emailCtrl, _phoneCtrl,
        _addressCtrl, _cityCtrl, _stateCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(checkoutProvider.notifier);
    notifier.updateAddress(
      firstName: _firstCtrl.text.trim(),
      lastName:  _lastCtrl.text.trim(),
      email:     _emailCtrl.text.trim(),
      phone:     _phoneCtrl.text.trim(),
      address:   _addressCtrl.text.trim(),
      city:      _cityCtrl.text.trim(),
      state:     _stateCtrl.text.trim(),
    );

    // true only when the server confirmed the order
    final ok = await notifier.placeOrder();
    if (ok && mounted) context.pushReplacement(AppRoutes.orderSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(checkoutProvider);
    final isCard = state.paymentType == 'Stripe';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Padding(
          padding: EdgeInsets.all(8.w),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.hardEdge,
            child: InkWell(
              onTap: () => context.pop(),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 18.sp, color: AppColors.textPrimary),
              ),
            ),
          ),
        ),
        title: Text('Checkout', style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Shipping Address ─────────────────────────────────────
              _sectionLabel('Shipping Address',
                  icon: Icons.local_shipping_outlined),
              16.verticalSpace,

              _WhiteCard(
                child: Column(children: [
                  Row(children: [
                    Expanded(
                      child: _Field(
                        ctrl: _firstCtrl,
                        hint: 'First Name',
                        validator: (v) => Validators.required(v, 'First name'),
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: _Field(
                        ctrl: _lastCtrl,
                        hint: 'Last Name',
                        validator: (v) => Validators.required(v, 'Last name'),
                      ),
                    ),
                  ]),
                  12.verticalSpace,
                  _Field(
                    ctrl: _emailCtrl,
                    hint: 'Email',
                    type: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  12.verticalSpace,
                  _Field(
                    ctrl: _phoneCtrl,
                    hint: 'Phone (03XXXXXXXXX)',
                    type: TextInputType.phone,
                    validator: Validators.phone,
                  ),
                  12.verticalSpace,
                  _Field(
                    ctrl: _addressCtrl,
                    hint: 'Street Address',
                    validator: (v) => Validators.required(v, 'Address'),
                  ),
                  12.verticalSpace,
                  Row(children: [
                    Expanded(
                      child: _Field(
                        ctrl: _cityCtrl,
                        hint: 'City',
                        validator: (v) => Validators.required(v, 'City'),
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: _Field(
                        ctrl: _stateCtrl,
                        hint: 'Province',
                        validator: (v) => Validators.required(v, 'Province'),
                      ),
                    ),
                  ]),
                ]),
              ),

              24.verticalSpace,

              // ── Payment Method ───────────────────────────────────────
              _sectionLabel('Payment Method', icon: Icons.payment_rounded),
              14.verticalSpace,

              _WhiteCard(
                child: Column(children: [
                  PaymentMethodTile(
                    label: 'Cash on Delivery',
                    icon: Icons.money_rounded,
                    selected: state.paymentType == 'COD',
                    onTap: () => ref
                        .read(checkoutProvider.notifier)
                        .setPaymentType('COD'),
                  ),
                  Divider(color: AppColors.border, height: 1),
                  PaymentMethodTile(
                    label: 'Credit / Debit Card',
                    icon: Icons.credit_card_rounded,
                    selected: isCard,
                    onTap: () => ref
                        .read(checkoutProvider.notifier)
                        .setPaymentType('Stripe'),
                  ),
                ]),
              ),

              24.verticalSpace,

              // ── Order Summary ────────────────────────────────────────
              _sectionLabel('Order Summary', icon: Icons.receipt_long_outlined),
              14.verticalSpace,
              const CartSummary(),
              24.verticalSpace,

              // ── Error ────────────────────────────────────────────────
              if (state.error != null)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.2)),
                  ),
                  child: Text(state.error!,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.error)),
                ),

              // ── Place Order ──────────────────────────────────────────
              CustomButton(
                text: isCard ? 'Pay & Place Order' : 'Place Order',
                loading: state.loading,
                icon: isCard
                    ? Icons.lock_outline_rounded
                    : Icons.check_circle_outline_rounded,
                onTap: _placeOrder,
              ),

              32.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label, {required IconData icon}) => Row(
        children: [
          Container(
            width: 30.w, height: 30.w,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, size: 16.sp, color: AppColors.primary),
          ),
          10.horizontalSpace,
          Text(label, style: AppTextStyles.h3),
        ],
      );
}

class _WhiteCard extends StatelessWidget {
  final Widget child;
  const _WhiteCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final TextInputType type;
  final String? Function(String?)? validator;

  const _Field({
    required this.ctrl,
    required this.hint,
    this.type = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: type,
      style: AppTextStyles.bodyMedium,
      validator: validator,
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.surfaceVariant,
        contentPadding:
            EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }
}