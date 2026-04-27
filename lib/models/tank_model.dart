/// ============================================================
/// File: lib/models/tank_model.dart
/// Description: Data model representing a single water tank
///              for one wing of the apartment complex.
/// ============================================================

class WaterTank {
  /// The name of the wing (e.g., "Wing A", "Wing B", etc.)
  final String wingName;

  /// Current water level as a percentage (0.0 to 100.0)
  double waterLevel;

  /// Whether the water pump motor is currently running
  bool isMotorOn;

  /// Whether automatic mode is enabled.
  /// In auto-mode, the motor turns ON when water drops below 20%
  /// and turns OFF when it reaches 100%.
  bool isAutoMode;

  WaterTank({
    required this.wingName,
    this.waterLevel = 70.0,
    this.isMotorOn = false,
    this.isAutoMode = false,
  });

  /// Returns a human-readable status string for the motor
  String get motorStatusText => isMotorOn ? 'ON' : 'OFF';

  /// Returns true if the water level is critically low (below 20%)
  bool get isCritical => waterLevel < 20.0;

  /// Returns true if the water level is low (below 40%)
  bool get isLow => waterLevel < 40.0;

  /// Returns a short label like "A" from "Wing A"
  String get wingLetter => wingName.replaceAll('Wing ', '');
}
