// screens/record_track_screen.dart
// Screen for recording a navigation path step by step

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:uuid/uuid.dart';
import '../models/location_point.dart';
import '../services/storage_service.dart';
import '../widgets/camera_preview_widget.dart';
import '../widgets/arrow_3d_widget.dart';
import 'qr_display_screen.dart';

class RecordTrackScreen extends StatefulWidget {
  const RecordTrackScreen({super.key});

  @override
  State<RecordTrackScreen> createState() => _RecordTrackScreenState();
}

class _RecordTrackScreenState extends State<RecordTrackScreen> {
  CameraController? _cameraController;
  bool _isTracking = false;
  bool _cameraReady = false;

  // Recorded path steps
  final List<PathStep> _steps = [];
  double _totalDistance = 0.0;

  // Last arrow direction shown on screen
  String _lastDirection = 'none';

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await _cameraController!.initialize();
      if (mounted) setState(() => _cameraReady = true);
    } catch (_) {
      // Camera unavailable — app still works with placeholder
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  // Start tracking — switches to arrow control mode
  void _startTracking() {
    setState(() {
      _isTracking = true;
      _steps.clear();
      _totalDistance = 0.0;
      _lastDirection = 'forward';
    });
  }

  // Add a directional step to the path
  void _addStep(String direction) {
    const double stepDist = 1.0; // 1 meter per step
    setState(() {
      _steps.add(PathStep(direction: direction, distance: stepDist));
      _totalDistance += stepDist;
      _lastDirection = direction;
    });
  }

  // End tracking and reset
  void _endTracking() {
    setState(() {
      _isTracking = false;
      _lastDirection = 'none';
    });
  }

  // Show dialog to add a named location point
  void _showAddPointDialog() {
    final TextEditingController nameController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1C2733),
            title: const Text(
              'Add Location Point',
              style: TextStyle(color: Colors.white),
            ),
            content: TextField(
              controller: nameController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Enter location name',
                hintStyle: const TextStyle(color: Colors.white38),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFF1A73E8)),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFF1A73E8),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  if (name.isEmpty) return;

                  // Create and save location point
                  final point = LocationPoint(
                    id: const Uuid().v4(),
                    name: name,
                    steps: List.from(_steps),
                    totalDistance: _totalDistance,
                    createdAt: DateTime.now(),
                  );
                  await StorageService().savePoint(point);

                  if (ctx.mounted) Navigator.pop(ctx);

                  // Navigate to QR display screen
                  if (mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QrDisplayScreen(point: point),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A73E8),
                ),
                child: const Text(
                  'Save',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Track'),
        backgroundColor: const Color(0xFF0F1923),
        foregroundColor: Colors.white,
        actions: [
          // Show step count in app bar
          if (_isTracking)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Center(
                child: Text(
                  '${_steps.length} steps',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Camera Preview (top half) ──────────────────────────────
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CameraPreviewWidget(controller: _cameraController),
                // Overlay: 3D arrow + distance while tracking
                if (_isTracking)
                  Positioned(
                    bottom: 80,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Arrow3DWidget(
                        direction:
                            _lastDirection == 'none'
                                ? 'forward'
                                : _lastDirection,
                        nearDestination: false,
                      ),
                    ),
                  ),
                // Distance badge top-center
                if (_isTracking)
                  Positioned(
                    top: 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_totalDistance.toStringAsFixed(1)} m recorded · ${_steps.length} steps',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── Bottom Control Panel ──────────────────────────────────
          Container(
            color: const Color(0xFF1C2733),
            child: _isTracking ? _buildArrowControls() : _buildStartControls(),
          ),
        ],
      ),
    );
  }

  // Controls shown BEFORE tracking starts
  Widget _buildStartControls() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          // Start Button
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _startTracking,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A73E8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Add Point Button
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _showAddPointDialog,
              icon: const Icon(Icons.add_location_alt),
              label: const Text('Add Point', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF34A853),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Controls shown WHILE tracking — directional arrows + end
  Widget _buildArrowControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Distance counter
          Text(
            'Distance: ${_totalDistance.toStringAsFixed(1)} m',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 12),
          // Arrow buttons row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ArrowButton(
                icon: Icons.arrow_back,
                label: 'Left',
                onTap: () => _addStep('left'),
              ),
              _ArrowButton(
                icon: Icons.arrow_upward,
                label: 'Forward',
                onTap: () => _addStep('forward'),
              ),
              _ArrowButton(
                icon: Icons.arrow_forward,
                label: 'Right',
                onTap: () => _addStep('right'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Add Point & End buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showAddPointDialog,
                  icon: const Icon(Icons.add_location_alt, size: 18),
                  label: const Text('Add Point'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF34A853),
                    side: const BorderSide(color: Color(0xFF34A853)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _endTracking,
                  icon: const Icon(Icons.stop, size: 18),
                  label: const Text('End'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Arrow indicator overlay ───────────────────────────────────────────────
class _ArrowIndicator extends StatelessWidget {
  final String direction;
  final double distance;

  const _ArrowIndicator({required this.direction, required this.distance});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    switch (direction) {
      case 'left':
        icon = Icons.arrow_back;
        break;
      case 'right':
        icon = Icons.arrow_forward;
        break;
      default:
        icon = Icons.arrow_upward;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${distance.toStringAsFixed(1)} m recorded',
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFF1A73E8).withOpacity(0.8),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 48, color: Colors.white),
        ),
      ],
    );
  }
}

// ── Arrow button widget ───────────────────────────────────────────────────
class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ArrowButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: const Color(0xFF1A73E8).withOpacity(0.15),
          border: Border.all(color: const Color(0xFF1A73E8), width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF1A73E8), size: 32),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF1A73E8),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
