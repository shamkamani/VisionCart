import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../data/models/user_model.dart';

class AdminUserTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onBan;
  final VoidCallback onUnban;
  final VoidCallback onDelete;

  const AdminUserTile({
    super.key,
    required this.user,
    required this.onBan,
    required this.onUnban,
    required this.onDelete,
  });

  bool get _isBanned => user.status == 'banned';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.glassBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primarySurface,
            border: Border.all(color: AppColors.primaryFixed),
          ),
          child: Center(
            child: Text(
              user.fullName.isNotEmpty
                  ? user.fullName[0].toUpperCase()
                  : '?',
              style: AppTextStyles.labelLarge
                  .copyWith(color: AppColors.primary),
            ),
          ),
        ),
        title: Row(children: [
          Text(user.fullName, style: AppTextStyles.labelLarge),
          if (_isBanned) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.3)),
              ),
              child: Text('Banned',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.error)),
            ),
          ],
        ]),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email, style: AppTextStyles.bodySmall),
            if (user.orderCount > 0)
              Text('${user.orderCount} orders',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.textHint)),
          ],
        ),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          TextButton(
            onPressed: _isBanned ? onUnban : onBan,
            style: TextButton.styleFrom(
              foregroundColor: _isBanned
                  ? AppColors.success
                  : AppColors.warning,
            ),
            child: Text(
              _isBanned ? 'Unban' : 'Ban',
              style: AppTextStyles.labelMedium,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded,
                color: AppColors.error, size: 20),
            onPressed: onDelete,
          ),
        ]),
      ),
    );
  }
}