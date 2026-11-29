import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visioncart/data/models/order_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../providers/repositories/admin_repository_provider.dart';
import '../providers/admin_orders_provider.dart';

final _orderDetailProvider =
    FutureProvider.autoDispose.family<OrderModel, int>((ref, id) =>
        ref.read(adminRepositoryProvider).getOrderById(id));

const _statuses = [
  'pending', 'processing', 'shipped', 'delivered', 'cancelled'
];

String _cap(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

String _fmt(DateTime? d) {
  if (d == null) return '';
  final l = d.toLocal();
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  final h12 = l.hour % 12 == 0 ? 12 : l.hour % 12;
  final mm = l.minute.toString().padLeft(2, '0');
  return '${l.day} ${m[l.month - 1]} ${l.year}, $h12:$mm ${l.hour >= 12 ? 'PM' : 'AM'}';
}

class AdminOrderDetailScreen extends ConsumerWidget {
  final int orderId;
  const AdminOrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(_orderDetailProvider(orderId));

    return orderAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
          appBar: AppBar(title: Text('Order #$orderId')),
          body: Center(child: Text(e.toString()))),
      data: (order) => _buildScreen(context, ref, order),
    );
  }

  Future<void> _changeStatus(
      BuildContext context, WidgetRef ref, OrderModel order, String s) async {
    if (s == order.status) return;

    if (s == 'cancelled') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cancel this order?'),
          content: Text(order.isPaid
              ? 'Stock will be restored and the card payment refunded.'
              : 'Stock will be restored.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('No')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Yes, cancel')),
          ],
        ),
      );
      if (ok != true) return;
    }

    try {
      await ref.read(adminOrdersProvider.notifier).updateStatus(order.id, s);
      ref.invalidate(_orderDetailProvider(order.id));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', ''))));
      }
    }
  }

  Widget _buildScreen(BuildContext context, WidgetRef ref, OrderModel order) {
    final isCard = order.paymentType.toLowerCase() == 'stripe';
    final current = _statuses.contains(order.status.toLowerCase())
        ? order.status.toLowerCase()
        : 'pending';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Order #${order.id}', style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Status badge ─────────────────────────────────────────
            _card(Row(children: [
              Text('Status: ', style: AppTextStyles.labelLarge),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: order.statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: order.statusColor.withValues(alpha: 0.3)),
                ),
                child: Text(order.statusLabel,
                    style: TextStyle(
                        color: order.statusColor,
                        fontWeight: FontWeight.w600)),
              ),
            ])),
            const SizedBox(height: 16),

            // ── Update status dropdown ───────────────────────────────
            _card(DropdownButtonFormField<String>(
              value: current,
              dropdownColor: AppColors.white,
              decoration: InputDecoration(
                labelText: 'Update Status',
                labelStyle: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.primary),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: AppColors.primary, width: 1.5)),
              ),
              items: _statuses
                  .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(_cap(s), style: AppTextStyles.bodyMedium)))
                  .toList(),
              onChanged: (s) {
                if (s != null) _changeStatus(context, ref, order, s);
              },
            )),
            const SizedBox(height: 20),

            // ── Customer + shipping ──────────────────────────────────
            _InfoSection('Customer', Icons.person_outline_rounded, [
              'Name: ${order.fullName}',
              'Email: ${order.email}',
              'Phone: ${order.mobileNo}',
            ]),
            const SizedBox(height: 12),
            _InfoSection('Shipping', Icons.local_shipping_outlined, [
              '${order.address}, ${order.city}, ${order.state}',
            ]),
            const SizedBox(height: 12),
            _InfoSection('Payment', Icons.payment_rounded, [
              'Method: ${isCard ? 'Card' : 'Cash on Delivery'}',
              'Status: ${_cap(order.paymentStatus)}',
              'Total: ${Helpers.formatPrice(order.totalAmount)}',
            ]),
            const SizedBox(height: 20),

            // ── Items ────────────────────────────────────────────────
            Text('Items', style: AppTextStyles.h3),
            const SizedBox(height: 10),
            if (order.items.isNotEmpty)
              ...order.items.map((it) => _itemTile(
                    it.title,
                    '${it.quantity} x ${Helpers.formatPrice(it.unitPrice)}',
                    Helpers.formatPrice(it.lineTotal),
                  ))
            else
              ...order.products.map((p) => _itemTile(
                    p.title,
                    '',
                    Helpers.formatPrice(p.effectivePrice),
                  )),

            // ── History ──────────────────────────────────────────────
            if (order.history.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Status History', style: AppTextStyles.h3),
              const SizedBox(height: 10),
              _card(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final e in order.history.reversed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_cap(e.label), style: AppTextStyles.labelMedium),
                          if (e.note != null && e.note!.isNotEmpty)
                            Text(e.note!, style: AppTextStyles.bodySmall),
                          Text(_fmt(e.at), style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                ],
              )),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8)],
        ),
        child: child,
      );

  Widget _itemTile(String title, String sub, String total) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                if (sub.isNotEmpty) Text(sub, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Text(total, style: AppTextStyles.priceSmall),
        ]),
      );
}

class _InfoSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> lines;
  const _InfoSection(this.title, this.icon, this.lines);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(title,
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.primary)),
          ]),
          const SizedBox(height: 10),
          ...lines.map((l) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(l,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary)),
              )),
        ],
      ),
    );
  }
}