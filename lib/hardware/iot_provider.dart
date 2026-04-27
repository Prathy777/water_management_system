import 'dart:async';
import 'package:flutter/foundation.dart';
import 'hardware_constants.dart';
import 'water_simulator.dart';
import 'arduino_service.dart';
import 'sensor_service.dart';
import '../models/sensor_model.dart';
import '../services/api_service.dart';
import '../services/firebase_service.dart';

/// VIVA MODE EXPLANATION:
/// IotProvider is the brain of the hardware simulation.
/// Data Flow: WaterSimulator (Physical world) -> ArduinoService (A0 pin) -> SensorService (ESP8266) -> ApiService (Cloud) -> WingProvider (UI)
class IotProvider extends ChangeNotifier {
  final ArduinoService _arduino = ArduinoService();
  final SensorService _sensor = SensorService();
  final ApiService _api = ApiService();
  final FirebaseService _firebase = FirebaseService();

  // Hardware Status Flags
  bool _isDemoMode = false;
  bool _isSensorConnected = false;
  bool _isArduinoConnected = false;
  bool _isWifiConnected = false;
  bool _isCloudConnected = false;

  bool get isDemoMode => _isDemoMode;
  bool get isSensorConnected => _isSensorConnected;
  bool get isArduinoConnected => _isArduinoConnected;
  bool get isWifiConnected => _isWifiConnected;
  bool get isCloudConnected => _isCloudConnected;

  // Physical world simulation for 6 wings
  final Map<String, WaterSimulator> _physicalTanks = {
    'Wing A': WaterSimulator(initialLevel: 76.0),
    'Wing B': WaterSimulator(initialLevel: 45.0),
    'Wing C': WaterSimulator(initialLevel: 30.0),
    'Wing D': WaterSimulator(initialLevel: 18.0),
    'Wing E': WaterSimulator(initialLevel: 88.0),
    'Wing F': WaterSimulator(initialLevel: 62.0),
  };

  Timer? _hardwareTimer;

  // Map to hold the latest fully processed sensor data
  final Map<String, SensorModel> _latestSensorData = {};
  
  Map<String, SensorModel> get latestSensorData => _latestSensorData;

  IotProvider() {
    // Initial state: Hardware disconnected
  }

  /// Toggles the Demo Mode.
  /// When ON, it simulates the hardware powering up, connecting to WiFi, and starting the Arduino loop.
  void toggleDemoMode(bool value) async {
    _isDemoMode = value;
    notifyListeners();

    if (_isDemoMode) {
      await _simulateHardwareBootUp();
    } else {
      _shutdownHardware();
    }
  }

  Future<void> _simulateHardwareBootUp() async {
    // Power on Arduino
    _arduino.initSerial();
    _isArduinoConnected = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));

    // Connect Sensors
    _isSensorConnected = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));

    // Connect WiFi (ESP8266)
    _isWifiConnected = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));

    // Connect Cloud
    _isCloudConnected = true;
    notifyListeners();

    // Start Arduino Loop
    _startHardwareLoop();
  }

  void _shutdownHardware() {
    _hardwareTimer?.cancel();
    _isArduinoConnected = false;
    _isSensorConnected = false;
    _isWifiConnected = false;
    _isCloudConnected = false;
    notifyListeners();
  }

  void _startHardwareLoop() {
    _hardwareTimer?.cancel();
    _hardwareTimer = Timer.periodic(
      const Duration(milliseconds: HardwareConstants.sensorUpdateIntervalMs), 
      (_) => _runArduinoLoopTick()
    );
  }

  Future<void> _runArduinoLoopTick() async {
    if (!_isDemoMode) return;

    for (var wing in _physicalTanks.keys) {
      var tank = _physicalTanks[wing]!;
      
      // 1. Simulate Physical World Tick (Water draining/filling)
      tank.simulateTick();

      // 2. Arduino reads analog pin A0
      int rawAnalog = _arduino.readAnalogSensor(tank.waterLevel);

      // 3. Arduino converts raw value to percentage
      double calculatedPercent = _arduino.convertAnalogToPercentage(rawAnalog);

      // 4. Arduino Relay Logic (Auto Control)
      if (calculatedPercent <= HardwareConstants.autoOnPercent && !tank.isMotorOn) {
         tank.setMotorState(true);
      } else if (calculatedPercent >= HardwareConstants.autoOffPercent && tank.isMotorOn) {
         tank.setMotorState(false);
      }

      // 5. ESP8266 processes data to JSON model
      SensorModel data = await _sensor.processArduinoData(wing, calculatedPercent, tank.isMotorOn);

      // 6. Send to API & Firebase
      bool success = await _api.sendSensorData(data);
      if (success) {
        await _firebase.logWaterLevel(data);
        _latestSensorData[wing] = data;
      }
    }

    notifyListeners();
  }

  /// Called by WingProvider (Manual Override)
  void forceMotorState(String wingId, bool state) {
    if (_physicalTanks.containsKey(wingId)) {
      _physicalTanks[wingId]!.setMotorState(state);
      notifyListeners();
    }
  }
}
