// screens/live_navigation_screen.dart

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../models/location_point.dart';
import '../services/storage_service.dart';
import '../services/navigation_service.dart';
import '../widgets/arrow_transition_widget.dart';
import '../step_service.dart';
import '../voice_service.dart';
import 'package:permission_handler/permission_handler.dart';

enum LiveStep { selectFrom, selectTo, navigating }

class LiveNavigationScreen extends StatefulWidget {
  const LiveNavigationScreen({super.key});

  @override
  State<LiveNavigationScreen> createState() => _LiveNavigationScreenState();
}

class _LiveNavigationScreenState extends State<LiveNavigationScreen>
    with TickerProviderStateMixin {

  LiveStep _step = LiveStep.selectFrom;

  List<LocationPoint> _allPoints = [];
  LocationPoint? _fromPoint;
  LocationPoint? _toPoint;

  CameraController? _cameraController;
  bool _cameraReady = false;

  List<PathStep> _navSteps = [];
  int _currentStepIndex = 0;
  bool _navigationDone = false;

  final StepService _stepService = StepService();
  int _initialStep = -1;
  int _lastStepCount = 0;
  bool _isTrackingStarted = false;

  @override
  void initState() {
    super.initState();
    _loadPoints();
    _requestPermission();
  }

  Future<void> _requestPermission() async {
    await Permission.activityRecognition.request();
    await Permission.camera.request();
  }

  Future<void> _loadPoints() async {
    final pts = await StorageService().loadPoints();
    if (mounted) setState(() => _allPoints = pts);
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _stepService.stopListening();
    super.dispose();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _cameraController!.initialize();

    if (mounted) {
      setState(() => _cameraReady = true);
    }
  }

  // ---------- FROM ----------
  void _selectFromDropdown(LocationPoint? p) {
    if (p == null) return;
    setState(() {
      _fromPoint = p;
      _step = LiveStep.selectTo;
    });
  }

  // ---------- TO ----------
  Future<void> _selectToPoint(LocationPoint? p) async {
    if (p == null) return;

    setState(() => _toPoint = p);

    final path = NavigationService.buildPathBetween(_fromPoint!, p);

    await _initCamera();

    setState(() {
      _navSteps = path;
      _currentStepIndex = 0;
      _navigationDone = path.isEmpty;
      _step = LiveStep.navigating;
    });

    if (_navSteps.isNotEmpty) {
      VoiceService.speak(_navSteps[0].direction);
    }

    _initialStep = -1;
    _lastStepCount = 0;

    _startStepTracking();
  }

  // ---------- STEP TRACK ----------
  void _startStepTracking() {
    if (_isTrackingStarted) return;

    _isTrackingStarted = true;

    _stepService.startListening((stepCount) {
      if (!mounted || _navigationDone) return;

      if (_initialStep == -1) {
        _initialStep = stepCount;
        return;
      }

      int currentSteps = stepCount - _initialStep;

      if (currentSteps - _lastStepCount >= 3) {
        _lastStepCount = currentSteps;

        if (_currentStepIndex < _navSteps.length - 1) {
          setState(() => _currentStepIndex++);
          VoiceService.speak(_navSteps[_currentStepIndex].direction);
        } else {
          setState(() => _navigationDone = true);
          VoiceService.speak("You have reached your destination");

          _stepService.stopListening();
          _isTrackingStarted = false;
        }
      }
    });
  }

  // ---------- END ----------
  void _endNavigation() {
    _cameraController?.dispose();
    _cameraController = null;

    _stepService.stopListening();
    _isTrackingStarted = false;

    setState(() {
      _step = LiveStep.selectFrom;
      _fromPoint = null;
      _toPoint = null;
      _navSteps = [];
      _currentStepIndex = 0;
      _navigationDone = false;
      _cameraReady = false;
    });
  }

  // ---------- UI SWITCH ----------
  Widget _buildBody() {
    switch (_step) {
      case LiveStep.selectFrom:
        return _buildSelectFrom();
      case LiveStep.selectTo:
        return _buildSelectTo();
      case LiveStep.navigating:
        return _buildNavigating();
    }
  }

  // ---------- FROM UI ----------
  Widget _buildSelectFrom() {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: DropdownButton<LocationPoint>(
              hint: const Text("Select Start"),
              value: _fromPoint,
              items: _allPoints
                  .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.name),
                      ))
                  .toList(),
              onChanged: _selectFromDropdown,
            ),
          ),
        ),
      ),
    );
  }

  // ---------- TO UI ----------
  Widget _buildSelectTo() {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: DropdownButton<LocationPoint>(
              hint: const Text("Select Destination"),
              value: _toPoint,
              items: _allPoints
                  .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.name),
                      ))
                  .toList(),
              onChanged: (p) {
                if (p != null) _selectToPoint(p);
              },
            ),
          ),
        ),
      ),
    );
  }

  // ---------- NAVIGATION UI ----------
  Widget _buildNavigating() {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          _cameraReady && _cameraController != null
              ? CameraPreview(_cameraController!)
              : Container(color: Colors.black),

          if (!_navigationDone)
            Center(
              child: ArrowTransitionWidget(
                direction: _navSteps.isNotEmpty
                    ? _navSteps[_currentStepIndex].direction
                    : 'none',
                remainingDistance: _navSteps.isEmpty
                    ? 0
                    : NavigationService.calculateTotalDistance(
                        _navSteps.sublist(_currentStepIndex),
                      ),
                nearDestination:
                    (_navSteps.length - _currentStepIndex) <= 3,
              ),
            ),

          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!_navigationDone)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "LIVE NAVIGATION ACTIVE",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: _endNavigation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                  ),
                  child: const Text("END LIVE"),
                ),
              ],
            ),
          ),

          if (_navigationDone)
            const Center(
              child: Text(
                "ARRIVED",
                style: TextStyle(color: Colors.green, fontSize: 30),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _buildBody(),
    );
  }
}