import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../../core/config/env.dart';
import '../../../data/models/product_model.dart';

/// Camera "preview in room": live camera behind a transparent 3D viewer.
/// Not true AR: the model is not anchored to the floor and does not stay in
/// place when the phone moves. For real AR use the AR icon in the 3D viewer
/// (Google Scene Viewer, needs an ARCore phone).
class RoomPreviewScreen extends StatefulWidget {
  final ProductModel product;
  const RoomPreviewScreen({super.key, required this.product});

  @override
  State<RoomPreviewScreen> createState() => _RoomPreviewScreenState();
}

class _RoomPreviewScreenState extends State<RoomPreviewScreen> {
  CameraController? _cam;
  String? _error;

  double _size = 340;
  double _baseSize = 340;
  Offset? _offset; // top-left of the model box

  /// true  = drag to move / pinch to resize (touches go to Flutter overlay)
  /// false = drag rotates the model (touches go to the model viewer)
  bool _moveMode = true;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        setState(() => _error = 'No camera found on this device.');
        return;
      }
      final back = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cams.first,
      );
      final ctrl = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() => _cam = ctrl);
    } on CameraException catch (e) {
      setState(() => _error = 'Camera unavailable (${e.code}). '
          'Please allow camera permission and try again.');
    } catch (e) {
      setState(() => _error = 'Camera error: $e');
    }
  }

  @override
  void dispose() {
    _cam?.dispose();
    super.dispose();
  }

  String get _modelUrl =>
      '${Env.uploadsBase}/models/${widget.product.modelPath}';

  void _onScaleUpdate(ScaleUpdateDetails d, Size screen) {
    setState(() {
      final oldSize = _size;
      _size = (_baseSize * d.scale).clamp(140.0, 720.0);
      // keep the box centred while resizing, then apply the drag
      final grow = (_size - oldSize) / 2;
      var o = _offset! + d.focalPointDelta - Offset(grow, grow);
      o = Offset(
        o.dx.clamp(-_size / 2, screen.width - _size / 2),
        o.dy.clamp(-_size / 2, screen.height - _size / 2),
      );
      _offset = o;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    _offset ??= Offset((screen.width - _size) / 2, screen.height * 0.30);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Live camera ─────────────────────────────────────────────
          if (_cam != null && _cam!.value.isInitialized)
            Positioned.fill(child: _cameraCover())
          else
            Center(
              child: _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70)),
                    )
                  : const CircularProgressIndicator(color: Colors.white),
            ),

          // ── Transparent 3D model ────────────────────────────────────
          // Zoom is locked and the camera stays at a standing angle so the
          // model always fits inside its box (no more clipped edges).
          if (_cam != null)
            Positioned(
              left: _offset!.dx,
              top: _offset!.dy,
              width: _size,
              height: _size,
              child: ModelViewer(
                key: ValueKey('$_modelUrl-room'),
                src: _modelUrl,
                alt: widget.product.title,
                autoRotate: false,
                cameraControls: true,
                disableZoom: true,
                cameraOrbit: '25deg 80deg 105%',
                minCameraOrbit: 'auto 70deg 105%',
                maxCameraOrbit: 'auto 90deg 105%',
                shadowIntensity: 1,
                environmentImage: 'neutral',
                backgroundColor: Colors.transparent,
              ),
            ),

          // ── Move layer: sits above the viewer, captures drag + pinch ─
          if (_cam != null && _moveMode)
            Positioned(
              left: _offset!.dx,
              top: _offset!.dy,
              width: _size,
              height: _size,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onScaleStart: (_) => _baseSize = _size,
                onScaleUpdate: (d) => _onScaleUpdate(d, screen),
                child: const SizedBox.expand(),
              ),
            ),

          // ── Close button ────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _circleBtn(
                    Icons.close_rounded, () => Navigator.of(context).pop()),
              ),
            ),
          ),

          // ── Move / Rotate toggle + size buttons ─────────────────────
          if (_cam != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _moveMode = !_moveMode),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white54),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _moveMode
                                    ? Icons.open_with_rounded
                                    : Icons.threed_rotation_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _moveMode
                                    ? 'Move  (tap to rotate)'
                                    : 'Rotate  (tap to move)',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      _circleBtn(Icons.remove_rounded, () {
                        setState(() => _resizeBy(1 / 1.15));
                      }),
                      const SizedBox(width: 12),
                      _circleBtn(Icons.add_rounded, () {
                        setState(() => _resizeBy(1.15));
                      }),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _resizeBy(double factor) {
    final old = _size;
    _size = (_size * factor).clamp(140.0, 720.0);
    final grow = (_size - old) / 2;
    _offset = _offset! - Offset(grow, grow);
  }

  Widget _cameraCover() {
    final preview = _cam!.value.previewSize;
    if (preview == null) return CameraPreview(_cam!);
    // previewSize is landscape; swap for portrait and fill the screen (cover).
    return ClipRect(
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: preview.height,
            height: preview.width,
            child: CameraPreview(_cam!),
          ),
        ),
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.black54,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white54),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      );
}