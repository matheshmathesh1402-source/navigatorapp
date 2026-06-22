// widgets/camera_preview_widget.dart
// Shows camera feed or a placeholder if camera unavailable

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class CameraPreviewWidget extends StatelessWidget {
  final CameraController? controller;

  const CameraPreviewWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      // Fallback placeholder when camera is unavailable
      return Container(
        color: const Color(0xFF1C2733),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.videocam_off, size: 64, color: Colors.white38),
              SizedBox(height: 12),
              Text(
                'Camera not available',
                style: TextStyle(color: Colors.white38, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return CameraPreview(controller!);
  }
}
