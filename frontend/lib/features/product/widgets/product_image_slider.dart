import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/product_model.dart';

class ProductImageSlider extends StatelessWidget {
  final ProductModel product;

  const ProductImageSlider({
    super.key,
    required this.product,
  });

  void _openFullscreen(BuildContext context) {
    if (product.imageBytes == null) return;
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (_, __, ___) =>
            _FullscreenImageViewer(product: product),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openFullscreen(context),
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          // Main image — fixed height + BoxFit.cover for a consistent,
          // uniform appearance across all products regardless of source
          // image aspect ratio.
          Container(
            height: 320.h,
            width: double.infinity,
            color: AppColors.primarySurface,
            child: product.imageBytes != null
                ? Hero(
                    tag: 'product_image_${product.id}',
                    child: Image.memory(
                      product.imageBytes!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  )
                : Icon(
                    Icons.image_outlined,
                    size: 80.sp,
                    color: AppColors.primary,
                  ),
          ),

          // Zoom hint icon — only when image exists
          if (product.imageBytes != null)
            Positioned(
              bottom: 24.h,
              right: 16.w,
              child: Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.zoom_out_map_rounded,
                  size: 16.sp,
                  color: Colors.white,
                ),
              ),
            ),

          // Dot indicator
          Positioned(
            bottom: 16.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 20.w,
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(3.r),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Fullscreen pinch-to-zoom viewer ──────────────────────────────────────────

class _FullscreenImageViewer extends StatelessWidget {
  final ProductModel product;
  const _FullscreenImageViewer({required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Dismiss on tap outside image
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(color: Colors.transparent),
          ),

          Center(
            child: Hero(
              tag: 'product_image_${product.id}',
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                // ✅ kept as BoxFit.contain intentionally — when zoomed in,
                // the user should see the entire original image, not a
                // cropped version. Cropping here would hide product detail.
                child: Image.memory(
                  product.imageBytes!,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // Close button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 16,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}