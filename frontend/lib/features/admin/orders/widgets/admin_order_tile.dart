import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../data/models/order_model.dart';

const _statuses = [
  'pending', 'processing', 'shipped', 'delivered', 'cancelled'
];

class AdminOrderTile extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;
  final ValueChanged<String> onStatusChange;

  const AdminOrderTile({
    super.key,
    required this.order,
    required this.onTap,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          // ✅ glass card
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // ✅ order ID chip — glass style
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.primaryFixed, width: 1),
              ),
              alignment: Alignment.center,
              child: Text(
                '#${order.id}',
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.fullName,
                      style: AppTextStyles.labelLarge),
                  const SizedBox(height: 2),
                  Text(
                    '${order.products.length} item(s) • '
                    '\$${order.totalAmount.toStringAsFixed(2)}',
                    style: AppTextStyles.bodySmall,
                  ),
                  if (order.createdAt != null)
                    Text(
                      '${order.createdAt!.day}/${order.createdAt!.month}/${order.createdAt!.year}',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textHint),
                    ),
                ],
              ),
            ),

            // ✅ status pill badge + dropdown
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: order.statusColor
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: order.statusColor
                            .withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    order.statusLabel,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: order.statusColor),
                  ),
                ),
                const SizedBox(height: 4),
                DropdownButton<String>(
                  value: order.status,
                  underline: const SizedBox(),
                  isDense: true,
                  dropdownColor: AppColors.white,
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.primary),
                  items: _statuses
                      .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s,
                              style: AppTextStyles.labelSmall)))
                      .toList(),
                  onChanged: (s) {
                    if (s != null && s != order.status) {
                      onStatusChange(s);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}