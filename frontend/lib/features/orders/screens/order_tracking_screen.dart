import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/order_model.dart';
import '../../../providers/app_providers.dart';
import '../../../providers/repositories/order_repository_provider.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../providers/order_provider.dart';

String _fmt(DateTime? d) {
  if (d == null) return '';
  final l = d.toLocal();
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  final h12 = l.hour % 12 == 0 ? 12 : l.hour % 12;
  final mm = l.minute.toString().padLeft(2, '0');
  final ap = l.hour >= 12 ? 'PM' : 'AM';
  return '${l.day} ${m[l.month - 1]} ${l.year}, $h12:$mm $ap';
}

String _cap(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

class OrderTrackingScreen extends ConsumerStatefulWidget {
  final int orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  bool _busy = false;

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _cancel(OrderTrackingModel t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: Text(t.paymentStatus == 'paid'
            ? 'Your card payment will be refunded.'
            : 'This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep order')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Cancel order')),
        ],
      ),
    );
    if (ok != true) return;

    final uid = ref.read(currentUserIdProvider);
    if (uid == null) return;

    setState(() => _busy = true);
    try {
      await ref.read(orderRepositoryProvider).cancelOrder(widget.orderId, uid);
      ref.invalidate(orderTrackingProvider(widget.orderId));
      ref.invalidate(orderDetailProvider(widget.orderId));
      ref.invalidate(userOrdersProvider);
      _snack(t.paymentStatus == 'paid'
          ? 'Order cancelled. Refund issued.'
          : 'Order cancelled.');
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(orderTrackingProvider(widget.orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Track Order #${widget.orderId}'),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(e.toString().replaceFirst('Exception: ', ''),
                    textAlign: TextAlign.center),
                12.verticalSpace,
                TextButton(
                  onPressed: () =>
                      ref.invalidate(orderTrackingProvider(widget.orderId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (t) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(orderTrackingProvider(widget.orderId));
            await ref.read(orderTrackingProvider(widget.orderId).future);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(t),
                16.verticalSpace,
                if (t.isCancelled) _cancelledBanner(t) else _stepper(t),
                16.verticalSpace,
                _payment(t),
                if (t.history.isNotEmpty) ...[
                  16.verticalSpace,
                  _timeline(t),
                ],
                if (t.canCancel) ...[
                  24.verticalSpace,
                  CustomButton(
                    text: 'Cancel Order',
                    outlined: true,
                    loading: _busy,
                    onTap: () => _cancel(t),
                  ),
                ],
                24.verticalSpace,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s.toLowerCase()) {
      case 'delivered':  return const Color(0xFF4CAF50);
      case 'cancelled':  return const Color(0xFFE53935);
      case 'shipped':    return const Color(0xFF5B9BD5);
      case 'processing': return const Color(0xFFFF9800);
      default:           return const Color(0xFF7C83FD);
    }
  }

  Widget _card(Widget child) => Container(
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

  Widget _header(OrderTrackingModel t) {
    final c = _statusColor(t.status);
    return _card(Row(children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order #${t.id}', style: AppTextStyles.h3),
            4.verticalSpace,
            Text('Placed ${_fmt(t.createdAt)}',
                style: AppTextStyles.bodySmall),
          ],
        ),
      ),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Text(_cap(t.status),
            style: AppTextStyles.labelMedium.copyWith(color: c)),
      ),
    ]));
  }

  Widget _cancelledBanner(OrderTrackingModel t) {
    final refunded = t.paymentStatus == 'refunded';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
      ),
      child: Row(children: [
        Icon(Icons.cancel_outlined, color: AppColors.error, size: 26.sp),
        12.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order cancelled',
                  style: AppTextStyles.labelLarge
                      .copyWith(color: AppColors.error)),
              if (refunded) ...[
                4.verticalSpace,
                Text('Your payment has been refunded.',
                    style: AppTextStyles.bodySmall),
              ],
            ],
          ),
        ),
      ]),
    );
  }

  Widget _stepper(OrderTrackingModel t) {
    final steps = t.steps;
    // current = first step that is not done
    final currentIdx = steps.indexWhere((s) => !s.done);
    return _card(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Progress', style: AppTextStyles.h3),
        16.verticalSpace,
        for (var i = 0; i < steps.length; i++)
          _stepRow(
            steps[i],
            isLast: i == steps.length - 1,
            isCurrent: i == currentIdx,
          ),
      ],
    ));
  }

  Widget _stepRow(TrackingStep s,
      {required bool isLast, required bool isCurrent}) {
    final done = s.done;
    final active = done || isCurrent;
    final dot = done ? AppColors.success : AppColors.border;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(children: [
            Container(
              width: 26.w,
              height: 26.w,
              decoration: BoxDecoration(
                color: done ? AppColors.success : AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(
                    color: isCurrent ? AppColors.primary : dot, width: 2),
              ),
              child: done
                  ? Icon(Icons.check_rounded,
                      size: 15.sp, color: AppColors.white)
                  : null,
            ),
            if (!isLast)
              Expanded(
                child: Container(
                  width: 2,
                  color: done ? AppColors.success : AppColors.border,
                ),
              ),
          ]),
          12.horizontalSpace,
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.label,
                      style: AppTextStyles.labelLarge.copyWith(
                          color: active
                              ? AppColors.textPrimary
                              : AppColors.textHint)),
                  if (s.at != null) ...[
                    2.verticalSpace,
                    Text(_fmt(s.at), style: AppTextStyles.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _payment(OrderTrackingModel t) {
    final isCard = t.paymentType.toLowerCase() == 'stripe';
    Widget row(String l, String v) => Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l, style: AppTextStyles.bodySmall),
              Text(v,
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.textPrimary)),
            ],
          ),
        );
    return _card(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment', style: AppTextStyles.h3),
        14.verticalSpace,
        row('Method', isCard ? 'Card' : 'Cash on Delivery'),
        row('Status', _cap(t.paymentStatus)),
        row('Total', Helpers.formatPrice(t.total)),
      ],
    ));
  }

  Widget _timeline(OrderTrackingModel t) {
    final events = t.history.reversed.toList(); // newest first
    return _card(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Activity', style: AppTextStyles.h3),
        14.verticalSpace,
        for (final e in events)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 5.h),
                  child: Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                  ),
                ),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.label, style: AppTextStyles.labelMedium),
                      if (e.note != null && e.note!.isNotEmpty) ...[
                        2.verticalSpace,
                        Text(e.note!, style: AppTextStyles.bodySmall),
                      ],
                      2.verticalSpace,
                      Text(_fmt(e.at), style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ));
  }
}