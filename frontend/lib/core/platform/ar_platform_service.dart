import 'dart:io';

/// Abstract bridge for ARCore (Android) / ARKit (iOS)
abstract class ArPlatformService {
  Future<bool> isSupported();
  Future<void> initialize();
  Future<void> loadModel(String modelPath);
  Future<void> dispose();
}

class ArPlatformServiceImpl implements ArPlatformService {
  bool _initialized = false;

  @override
  Future<bool> isSupported() async {
    // ARCore requires Android 7+, ARKit requires iOS 11+
    if (Platform.isAndroid) return true;
    if (Platform.isIOS) return true;
    return false;
  }

  @override
  Future<void> initialize() async {
    _initialized = true;
  }

  @override
  Future<void> loadModel(String modelPath) async {
    if (!_initialized) await initialize();
    // Model path from backend: uploads/models/filename.glb
  }

  @override
  Future<void> dispose() async {
    _initialized = false;
  }
}