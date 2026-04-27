import 'dart:math';

/// VIVA MODE EXPLANATION:
/// This class represents the physical fluid dynamics of the real world.
/// Since we don't have real tanks draining/filling, this simulator provides
/// the underlying physical state that the Arduino will "read".
class WaterSimulator {
  final Random _random = Random();
  
  // Base physical values
  double _waterLevel;
  bool _motorOn = false;

  WaterSimulator({double initialLevel = 100.0}) : _waterLevel = initialLevel;

  double get waterLevel => _waterLevel;
  bool get isMotorOn => _motorOn;

  void setMotorState(bool state) {
    _motorOn = state;
  }

  /// Called every physical "tick" (e.g. 5 seconds)
  void simulateTick() {
    // Random fluctuation: ±2%
    double noise = (_random.nextDouble() * 4) - 2;

    if (_motorOn) {
      // Tank fills gradually
      _waterLevel += 4.0 + noise; // Fills ~4% per tick
    } else {
      // Tank drains gradually over time
      _waterLevel -= 1.5 + noise; // Drains ~1.5% per tick
    }

    // Physical constraints
    _waterLevel = _waterLevel.clamp(0.0, 100.0);
  }
}
