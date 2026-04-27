import 'dart:async';
import '../models/sensor_model.dart';
import 'hardware_constants.dart';

/// VIVA MODE EXPLANATION:
/// This service acts as the ESP8266 WiFi module.
/// It reads the formatted JSON from the Arduino (via Serial)
/// and prepares it for the Cloud (API/Firebase).
class SensorService {
  Future<SensorModel> processArduinoData(String wingId, double percentage, bool motorState) async {
    // Simulate slight transmission delay
    await Future.delayed(const Duration(milliseconds: 200));

    // Determine state
    bool isLow = percentage <= HardwareConstants.autoOnPercent;
    bool isCritical = percentage <= HardwareConstants.criticalPercent;

    return SensorModel(
      sensorId: 'SN-${wingId.replaceAll(" ", "")}',
      wingId: wingId,
      tankHeight: HardwareConstants.tankHeightCm,
      waterHeight: (percentage / 100) * HardwareConstants.tankHeightCm,
      waterLevelPercentage: percentage,
      timestamp: DateTime.now().toIso8601String(),
      motorStatus: motorState,
      isCritical: isCritical,
      isLow: isLow,
    );
  }
}
