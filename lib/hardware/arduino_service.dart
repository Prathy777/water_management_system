import 'dart:math';
import 'hardware_constants.dart';

/// VIVA MODE EXPLANATION:
/// This service mimics the actual Arduino Uno C++ code.
/// It "reads" an analog pin conceptually and returns a raw 0-1023 value.
class ArduinoService {
  final Random _random = Random();

  /// Simulates `Serial.begin(9600);`
  void initSerial() {
    print("Arduino Serial.begin(9600) initialized.");
  }

  /// Simulates `analogRead(A0)` based on a known water percentage.
  /// Converts the % back to an analog value (0-1023) and adds slight hardware noise.
  int readAnalogSensor(double actualWaterLevelPercent) {
    // Map 0-100% to 0-1023 analog value
    double rawValue = (actualWaterLevelPercent / 100.0) * HardwareConstants.analogMax;
    
    // Add realistic hardware noise (+/- 5 ADC units)
    int noise = _random.nextInt(10) - 5;
    int finalValue = rawValue.toInt() + noise;
    
    // Constrain to 0-1023
    return finalValue.clamp(HardwareConstants.analogMin, HardwareConstants.analogMax);
  }

  /// Converts the raw analog value back to a percentage.
  /// Formula: (sensorValue / 1023) * 100
  double convertAnalogToPercentage(int analogValue) {
    double percentage = (analogValue / HardwareConstants.analogMax) * 100.0;
    return percentage.clamp(0.0, 100.0);
  }
}
