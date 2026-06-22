import 'package:pedometer/pedometer.dart';

class StepService {
  Stream<StepCount>? _stepCountStream;

  void startListening(Function(int) onStep) {
    _stepCountStream = Pedometer.stepCountStream;

    _stepCountStream!.listen((event) {
      onStep(event.steps);
    });
  }

  void stopListening() {
    // optional: you can enhance later
  }
}