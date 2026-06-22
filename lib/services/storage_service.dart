// services/storage_service.dart
// Handles reading/writing location data to a local JSON file

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/location_point.dart';

class StorageService {
  static const String _fileName = 'indoor_nav_data.json';

  // Singleton pattern
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  // Get the local file path
  Future<File> get _localFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  // Load all saved location points
  Future<List<LocationPoint>> loadPoints() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) return [];

      final contents = await file.readAsString();
      final List<dynamic> jsonList = jsonDecode(contents);
      return jsonList.map((j) => LocationPoint.fromJson(j)).toList();
    } catch (e) {
      // Return empty list if file doesn't exist or is corrupted
      return [];
    }
  }

  // Save a new location point
  Future<void> savePoint(LocationPoint point) async {
    final points = await loadPoints();
    points.add(point);
    await _writePoints(points);
  }

  // Delete a point by ID
  Future<void> deletePoint(String id) async {
    final points = await loadPoints();
    points.removeWhere((p) => p.id == id);
    await _writePoints(points);
  }

  // Find a point by ID
  Future<LocationPoint?> findPointById(String id) async {
    final points = await loadPoints();
    try {
      return points.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // Write list to file
  Future<void> _writePoints(List<LocationPoint> points) async {
    final file = await _localFile;
    final jsonString = jsonEncode(points.map((p) => p.toJson()).toList());
    await file.writeAsString(jsonString);
  }

  // Clear all saved data
  Future<void> clearAll() async {
    await _writePoints([]);
  }
}
