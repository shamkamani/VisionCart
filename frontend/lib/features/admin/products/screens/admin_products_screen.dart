import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../routes/app_routes.dart';
import '../providers/admin_products_provider.dart';
import '../widgets/admin_product_tile.dart';

class AdminProductsScreen extends ConsumerWidget {
  const AdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(adminProductsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Products', style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(adminProductsProvider.notifier).refresh(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.adminAddProduct),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: productsAsync.when(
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
                    ref.read(adminProductsProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        // ✅ FIX: capture stable context before itemBuilder
        data: (products) {
          final stableCtx = context;
          return products.isEmpty
              ? const Center(child: Text('No products yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => AdminProductTile(
                    product: products[i],
                    onEdit: () => stableCtx
                        .push(AppRoutes.adminEditProduct(products[i].id)),
                    onDelete: () async {
                      final ok = await _confirmDelete(
                          stableCtx, products[i].title);
                      if (ok) {
                        ref
                            .read(adminProductsProvider.notifier)
                            .deleteProduct(products[i].id);
                      }
                    },
                    onToggle: (v) => ref
                        .read(adminProductsProvider.notifier)
                        .toggleVisibility(products[i].id, v),
                  ),
                );
        },
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext ctx, String name) async {
    return await showDialog<bool>(
          context: ctx,
          // ✅ FIX: use dialogCtx for Navigator.pop
          builder: (dialogCtx) => AlertDialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: AppColors.border),
            ),
            title: Text('Delete Product', style: AppTextStyles.h3),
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