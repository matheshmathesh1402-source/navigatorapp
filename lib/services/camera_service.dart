// services/camera_service.dart
// Helper for initializing the camera

import 'package:camera/camera.dart';

class CameraService {
  static CameraController? _controller;

  // Initialize the first available camera
  static Future<CameraController?> initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return null;

      _controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      return _controller;
    } catch (e) {
      return null;
    }
  }

  static void dispose() {
    _controller?.dispose();
    _controller = null;
  }
}
