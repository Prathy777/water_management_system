import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/wing_model.dart';
import '../models/alert_model.dart';
import 'alert_provider.dart';
import '../hardware/iot_provider.dart';

class WingProvider extends ChangeNotifier {
  List<WingModel> _wings = [];
  AlertProvider? _alertProvider;
  IotProvider? _iotProvider;

  List<WingModel> get wings => _wings;

  WingProvider() {
    _initWings();
  }

  void setDependencies(AlertProvider alertProvider, IotProvider iotProvider) {
    _alertProvider = alertProvider;
    
    // If IotProvider changes (new instance), update listener
    if (_iotProvider != iotProvider) {
      _iotProvider?.removeListener(_onHardwareUpdate);
      _iotProvider = iotProvider;
      _iotProvider!.addListener(_onHardwareUpdate);
    }
  }

  void _initWings() {
    _wings = [
      WingModel(id: '1', name: 'Wing A', waterLevel: 76.0),
      WingModel(id: '2', name: 'Wing B', waterLevel: 45.0),
      WingModel(id: '3', name: 'Wing C', waterLevel: 30.0),
      WingModel(id: '4', name: 'Wing D', waterLevel: 18.0),
      WingModel(id: '5', name: 'Wing E', waterLevel: 88.0),
      WingModel(id: '6', name: 'Wing F', waterLevel: 62.0),
    ];
    notifyListeners();
  }

  /// VIVA MODE EXPLANATION:
  /// Instead of a basic timer, we now listen to the IotProvider.
  /// When the simulated Arduino pushes data to the Cloud, this listener grabs it.
  void _onHardwareUpdate() {
    if (_iotProvider == null || !_iotProvider!.isDemoMode) return;

    bool hasChanges = false;
    
    // Sync UI Wings with IoT Sensor Data
    for (var wing in _wings) {
      final sensorData = _iotProvider!.latestSensorData[wing.name];
      if (sensorData != null) {
        wing.waterLevel = sensorData.waterLevelPercentage;
        
        // Auto/Smart modes are handled by hardware auto logic,
        // Manual mode can be overridden.
        if (wing.motorMode != 'Manual') {
          wing.isMotorOn = sensorData.motorStatus;
        }

        // Update estimated time (mock logic based on current level)
        if (wing.isMotorOn) {
           wing.estimatedTime = ((100.0 - wing.waterLevel) / 5.0 * 2).toInt();
        } else {
           wing.estimatedTime = (wing.waterLevel / 2.0 * 2).toInt();
        }

        // ── Fix Alert Bug ──
        if (wing.waterLevel <= wing.criticalWaterThreshold && !wing.isCriticalAlertSent) {
          if (_alertProvider != null) {
            _alertProvider!.addAlert(AlertModel(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              wing: wing.name,
              issueType: 'CRITICAL WATER',
              description: 'Hardware Sensor detected critical level (${wing.waterLevel.toStringAsFixed(1)}%)',
              urgency: 'High',
              timestamp: DateTime.now().toIso8601String(),
            ));
          }
          wing.isCriticalAlertSent = true;
        }
        
        if (wing.waterLevel > wing.criticalWaterThreshold) {
          wing.isCriticalAlertSent = false;
        }

        hasChanges = true;
      }
    }

    if (hasChanges) {
      notifyListeners();
    }
  }

  void toggleMotor(String wingId, bool state) {
    final wing = _wings.firstWhere((w) => w.id == wingId);
    if (wing.motorMode == 'Manual') {
      wing.isMotorOn = state;
      // Tell the hardware simulator to force motor ON/OFF
      _iotProvider?.forceMotorState(wing.name, state);
      notifyListeners();
    }
  }

  void setMotorMode(String wingId, String mode) {
    final wing = _wings.firstWhere((w) => w.id == wingId);
    wing.motorMode = mode;
    notifyListeners();
  }

  WingModel? getWingByName(String name) {
    try {
      return _wings.firstWhere((w) => w.name == name);
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _iotProvider?.removeListener(_onHardwareUpdate);
    super.dispose();
  }
}
