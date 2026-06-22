// services/navigation_service.dart
// Handles path calculation and navigation logic

import '../models/location_point.dart';

class NavigationService {
  // Simulated step distance in meters (each arrow press = 1 meter)
  static const double stepDistance = 1.0;

  // Calculate remaining steps from current step index to end
  static List<PathStep> getRemainingSteps(
      List<PathStep> allSteps, int currentIndex) {
    if (currentIndex >= allSteps.length) return [];
    return allSteps.sublist(currentIndex);
  }

  // Calculate total distance of a list of steps
  static double calculateTotalDistance(List<PathStep> steps) {
    return steps.fold(0.0, (sum, step) => sum + step.distance);
  }

  // Get the icon name for a direction
  static String getDirectionLabel(String direction) {
    switch (direction) {
      case 'forward':
        return 'Go Straight';
      case 'left':
        return 'Turn Left';
      case 'right':
        return 'Turn Right';
      default:
        return 'Unknown';
    }
  }

  // Build a simple path between two points
  // For simulation: just replays the recorded steps of the "to" point
  static List<PathStep> buildPathBetween(
      LocationPoint from, LocationPoint to) {
    // In a real app this would calculate a route
    // Here we simulate by reversing "from" steps and then doing "to" steps
    // For simplicity, just return "to" point's steps
    return to.steps;
  }
}
