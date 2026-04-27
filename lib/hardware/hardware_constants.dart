class HardwareConstants {
  // Tank Dimensions (cm)
  static const double tankHeightCm = 100.0;
  static const double tankEmptyThresholdCm = 5.0; // below 5cm is considered 0% realistically

  // Arduino Pin Simulation
  static const String analogSensorPin = "A0";
  static const String relayMotorPin = "D7";
  static const String buzzerPin = "D8";

  // Analog value limits (Simulated 10-bit ADC)
  static const int analogMin = 0;    // 0V
  static const int analogMax = 1023; // 5V

  // Thresholds
  static const double autoOnPercent = 30.0;
  static const double autoOffPercent = 80.0;
  static const double criticalPercent = 20.0;

  // Timings
  static const int sensorUpdateIntervalMs = 5000; // 5 seconds
}
