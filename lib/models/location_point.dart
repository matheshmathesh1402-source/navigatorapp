// models/location_point.dart
// Represents a saved location point with its path data

class LocationPoint {
  final String id;
  final String name;
  final List<PathStep> steps; // Steps to reach this point from start
  final double totalDistance;
  final DateTime createdAt;

  LocationPoint({
    required this.id,
    required this.name,
    required this.steps,
    required this.totalDistance,
    required this.createdAt,
  });

  // Convert to JSON for local storage
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'steps': steps.map((s) => s.toJson()).toList(),
        'totalDistance': totalDistance,
        'createdAt': createdAt.toIso8601String(),
      };

  // Create from JSON
  factory LocationPoint.fromJson(Map<String, dynamic> json) => LocationPoint(
        id: json['id'],
        name: json['name'],
        steps: (json['steps'] as List)
            .map((s) => PathStep.fromJson(s))
            .toList(),
        totalDistance: (json['totalDistance'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt']),
      );
}

// Represents a single directional step in a path
class PathStep {
  final String direction; // 'forward', 'left', 'right'
  final double distance;  // distance in meters for this step

  PathStep({required this.direction, required this.distance});

  Map<String, dynamic> toJson() => {
        'direction': direction,
        'distance': distance,
      };

  factory PathStep.fromJson(Map<String, dynamic> json) => PathStep(
        direction: json['direction'],
        distance: (json['distance'] as num).toDouble(),
      );
}
