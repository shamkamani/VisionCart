import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin/datatypes/node_types.dart';
import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin/models/ar_anchor.dart';
import 'package:ar_flutter_plugin/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin/models/ar_node.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import '../../../core/config/env.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/product_model.dart';
import '../providers/ar_providers.dart';
import '../widgets/ar_object_overlay.dart';
import '../widgets/measurement_widget.dart';
import '../widgets/surface_indicator.dart';

class ArViewScreen extends ConsumerStatefulWidget {
  final ProductModel product;
  const ArViewScreen({super.key, required this.product});

  @override
  ConsumerState<ArViewScreen> createState() => _ArViewScreenState();
}

class _ArViewScreenState extends ConsumerState<ArViewScreen> {
  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARAnchorManager? _arAnchorManager;
  ARNode? _placedNode;
  ARPlaneAnchor? _placedAnchor;
  bool _modelPlaced = false;
  bool _surfaceLocked = false;
  bool _lightingSynced = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) Permission.camera.request();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(arProvider.notifier).startSession(widget.product);
    });
  }

  @override
  void dispose() {
    _arSessionManager?.dispose();
    ref.read(arProvider.notifier).endSession();
    super.dispose();
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  void _onARViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) {
    _arSessionManager = sessionManager;
    _arObjectManager = objectManager;
    _arAnchorManager = anchorManager;

    _arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      customPlaneTexturePath: null,
      showWorldOrigin: false,
      handleTaps: true,
    );
    _arObjectManager!.onInitialize();

    _arSessionManager!.onPlaneOrPointTap = (hits) async {
      if (hits.isEmpty) return;
      await _placeModel(hits.first);
    };
  }

  Future<void> _placeModel(ARHitTestResult hit) async {
    if (_arObjectManager == null || _arAnchorManager == null) return;

    final path = widget.product.modelPath;
    if (path == null || path.isEmpty) {
      _toast('This product has no 3D model yet.');
      return;
    }
    final modelUrl = '${Env.uploadsBase}/models/${Uri.encodeComponent(path)}';
    debugPrint('AR model URL: $modelUrl');

    if (_placedNode != null) {
      _arObjectManager!.removeNode(_placedNode!);
      _placedNode = null;
    }
    if (_placedAnchor != null) {
      _arAnchorManager!.removeAnchor(_placedAnchor!);
      _placedAnchor = null;
    }

    final anchor = ARPlaneAnchor(transformation: hit.worldTransform);
    final didAdd = await _arAnchorManager!.addAnchor(anchor);
    if (didAdd != true) {
      _toast('Could not anchor to this surface. Try another spot.');
      return;
    }

    final node = ARNode(
      type: NodeType.webGLB,
      uri: modelUrl,
      scale: vm.Vector3(0.2, 0.2, 0.2),
      position: vm.Vector3(0, 0, 0),
      rotation: vm.Vector4(1, 0, 0, 0),
    );

    final didAddNode =
        await _arObjectManager!.addNode(node, planeAnchor: anchor);
    if (didAddNode == true) {
      _placedAnchor = anchor;
      _placedNode = node;
      if (!mounted) return;
      setState(() {
        _modelPlaced = true;
        _surfaceLocked = true;
        _lightingSynced = true;
      });
    } else {
      _toast('Model failed to load. Check the .glb URL and file size.');
    }
  }

  void _rotateModel() {
    if (_placedNode == null) return;
    final current = _placedNode!.eulerAngles;
    _placedNode!.eulerAngles = vm.Vector3(
      current.x,
      current.y + 0.3,
      current.z,
    );
  }

  void _scaleModel(double factor) {
    if (_placedNode == null) return;
    final current = _placedNode!.scale;
    _placedNode!.scale = vm.Vector3(
      current.x * factor,
      current.y * factor,
      current.z * factor,
    );
  }

  void _resetModel() {
    if (_placedNode == null) return;
    _placedNode!.scale = vm.Vector3(0.2, 0.2, 0.2);
    _placedNode!.eulerAngles = vm.Vector3(0, 0, 0);
  }

  @override
  Widget build(BuildContext context) {
    // ── Web: not supported ─────────────────────────────────────────
    if (kIsWeb) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 100.w,
                      height: 100.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primarySurface.withValues(alpha: 0.15),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 30,
                              spreadRadius: 5),
                        ],
                      ),
                      child: Icon(Icons.phone_android_rounded,
                          size: 48.sp, color: AppColors.white),
                    ),
                    24.verticalSpace,
                    Text('AR is available on the',
                        style: AppTextStyles.h3.copyWith(color: AppColors.white)),
                    6.verticalSpace,
                    Text('VisionCart mobile app',
                        style: AppTextStyles.h2.copyWith(color: AppColors.white)),
                    16.verticalSpace,
                    Text(
                      'Download the app to try ${widget.product.title}\nin augmented reality',
                      style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.white.withValues(alpha: 0.6)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 12.h,
                left: 16.w,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 42.w,
                      height: 42.w,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.3)),
                      ),
                      child: Icon(Icons.close_rounded,
                          color: AppColors.white, size: 20.sp),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ── Mobile: real AR ────────────────────────────────────────────
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── AR camera view ───────────────────────────────────────
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
          ),

          // ── Status chips ─────────────────────────────────────────
          if (_modelPlaced)
            Positioned(
              top: 100.h,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_surfaceLocked)
                      _StatusChip(
                        icon: Icons.lock_rounded,
                        label: 'Surface Locked',
                        color: AppColors.primary,
                      ),
                    if (_surfaceLocked && _lightingSynced) 12.horizontalSpace,
                    if (_lightingSynced)
                      _StatusChip(
                        icon: Icons.wb_sunny_rounded,
                        label: 'Lighting Synced',
                        color: AppColors.secondary,
                      ),
                  ],
                ),
              ),
            ),

          // ── Surface hint (Positioned is a direct child of the Stack) ──
          Positioned(
            bottom: 160.h,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: SurfaceIndicator(found: _modelPlaced),
            ),
          ),

          // ── Placeholder frame before placement (taps pass through) ──
          if (!_modelPlaced) IgnorePointer(child: ArObjectOverlay()),

          // ── Measurement widget ───────────────────────────────────
          if (_modelPlaced) MeasurementWidget(),

          // ── Right-side controls ──────────────────────────────────
          if (_modelPlaced)
            Positioned(
              right: 16.w,
              top: MediaQuery.of(context).size.height * 0.35,
              child: Column(
                children: [
                  _ControlButton(
                    icon: Icons.rotate_left_rounded,
                    label: 'Rotate',
                    onTap: _rotateModel,
                  ),
                  12.verticalSpace,
                  _ControlButton(
                    icon: Icons.zoom_in_rounded,
                    label: 'Scale +',
                    onTap: () => _scaleModel(1.2),
                  ),
                  12.verticalSpace,
                  _ControlButton(
                    icon: Icons.zoom_out_rounded,
                    label: 'Scale -',
                    onTap: () => _scaleModel(0.8),
                  ),
                  12.verticalSpace,
                  _ControlButton(
                    icon: Icons.restart_alt_rounded,
                    label: 'Reset',
                    onTap: _resetModel,
                  ),
                  12.verticalSpace,
                  _ControlButton(
                    icon: Icons.check_rounded,
                    label: 'Finish',
                    onTap: () => context.pop(),
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),

          // ── Top bar ──────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 42.w,
                      height: 42.w,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.3)),
                      ),
                      child: Icon(Icons.close_rounded,
                          color: AppColors.white, size: 20.sp),
                    ),
                  ),
                  const Spacer(),
                  IgnorePointer(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 14.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.4)),
                        boxShadow: [
                          BoxShadow(color: AppColors.shadow, blurRadius: 10),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.view_in_ar_rounded,
                              size: 14.sp, color: AppColors.white),
                          6.horizontalSpace,
                          Text('AR Mode',
                              style: AppTextStyles.labelSmall
                                  .copyWith(color: AppColors.white)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom product info ──────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 40.h),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10.r),
                        child: SizedBox(
                          width: 52.w,
                          height: 52.w,
                          child: widget.product.imageBytes != null
                              ? Image.memory(widget.product.imageBytes!,
                                  fit: BoxFit.cover)
                              : Container(color: AppColors.primarySurface),
                        ),
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.product.title,
                                style: AppTextStyles.labelLarge
                                    .copyWith(color: AppColors.white),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            4.verticalSpace,
                            Text(
                              'Rs. ${widget.product.effectivePrice.toStringAsFixed(0)}',
                              style: AppTextStyles.priceSmall
                                  .copyWith(color: AppColors.white),
                            ),
                          ],
                        ),
                      ),
                      if (!_modelPlaced)
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            'Tap surface to place',
                            style: AppTextStyles.labelSmall
                                .copyWith(color: AppColors.white),
                          ),
                        ),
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

// ── Status chip ──────────────────────────────────────────────────────────────
class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _StatusChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.sp, color: color),
          6.horizontalSpace,
          Text(label,
              style: AppTextStyles.labelSmall
                  .copyWith(color: AppColors.white, fontSize: 11.sp)),
        ],
      ),
    );
  }
}

// ── Control button ───────────────────────────────────────────────────────────
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  const _ControlButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final active = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52.w,
        height: 52.w,
        decoration: BoxDecoration(
          color: active ? Colors.black54 : Colors.black26,
          shape: BoxShape.circle,
          border: Border.all(
            color: active
                ? (color ?? AppColors.primary).withValues(alpha: 0.6)
                : Colors.white24,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: active ? (color ?? AppColors.white) : Colors.white38,
                size: 18.sp),
            2.verticalSpace,
            Text(label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: active ? AppColors.white : Colors.white38,
                  fontSize: 8.sp,
                )),
          ],
        ),
      ),
    );
  }
}