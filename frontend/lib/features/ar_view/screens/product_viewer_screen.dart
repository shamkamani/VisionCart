import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../../core/config/env.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/product_model.dart';
import 'room_preview_screen.dart';

/// 3D viewer for a product's .glb model.
/// - Works on every phone (rotate / zoom).
/// - The built-in AR button opens Google Scene Viewer: real AR on ARCore
///   phones, plain 3D fallback on phones without ARCore.
/// - "Preview in room" shows the model over the live camera (not anchored).
class ProductViewerScreen extends StatelessWidget {
  final ProductModel product;
  const ProductViewerScreen({super.key, required this.product});

  String? get _modelUrl {
    final p = product.modelPath;
    if (p == null || p.isEmpty) return null;
    return '${Env.uploadsBase}/models/$p';
  }

  @override
  Widget build(BuildContext context) {
    final url = _modelUrl;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(product.title, style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: url == null
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Text(
                  'No 3D model has been uploaded for this product yet.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ModelViewer(
                    key: ValueKey(url),
                    src: url,
                    alt: product.title,
                    ar: true,
                    arModes: const ['scene-viewer', 'webxr'],
                    autoRotate: true,
                    cameraControls: true,
                    shadowIntensity: 1,
                    environmentImage: 'neutral',
                    backgroundColor: const Color(0xFFF2F2F2),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Drag to rotate, pinch to zoom. Tap the AR icon in '
                          'the viewer to place it in your room (needs an '
                          'ARCore phone).',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.textHint),
                        ),
                        12.verticalSpace,
                        SizedBox(
                          width: double.infinity,
                          height: 48.h,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14.r)),
                            ),
                            icon: const Icon(Icons.camera_alt_rounded),
                            label: const Text('Preview in room (camera)'),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    RoomPreviewScreen(product: product),
                              ),
                            ),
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