import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/admin_users_provider.dart';
import '../widgets/admin_user_tile.dart';

class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(adminUsersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Users', style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(adminUsersProvider.notifier).refresh(),
          ),
        ],
      ),
      body: usersAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text(e.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () =>
                    ref.read(adminUsersProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (users) {
          // ✅ FIX: capture stable Scaffold context here — same fix as
          // admin_categories_screen.dart. The itemBuilder ctx goes stale
          // causing "_ElementLifecycle.inactive" and GoRouter pop crashes.
          final stableCtx = context;
          return users.isEmpty
              ? const Center(child: Text('No users found.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => AdminUserTile(
                    user: users[i],
                    onBan: () => ref
                        .read(adminUsersProvider.notifier)
                        .updateStatus(users[i].id, 'banned'),
                    onUnban: () => ref
                        .read(adminUsersProvider.notifier)
                        .updateStatus(users[i].id, 'active'),
                    onDelete: () async {
                      final ok = await _confirmDelete(
                          stableCtx, users[i].fullName);
                      if (ok) {
                        ref
                            .read(adminUsersProvider.notifier)
                            .deleteUser(users[i].id);
                      }
                    },
                  ),
                );
        },
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext ctx, String name) async {
    return await showDialog<bool>(
          context: ctx,
          // ✅ FIX: use dialogCtx for Navigator.pop, not outer ctx.
          // Using ctx (Scaffold context) for pop crashes because the dialog
          // route isn't on the Scaffold's Navigator stack.
          builder: (dialogCtx) => AlertDialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: AppColors.border),
            ),
            title: Text('Delete User', style: AppTextStyles.h3),
            content: Text(
              'Delete "$name"? This cannot be undone.',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx, false),
                child: Text('Cancel',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx, true),
                child: Text('Delete',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.error)),
              ),
            ],
          ),
        ) ??
        false;
  }
}