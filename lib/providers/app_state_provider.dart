/// ============================================================
/// File: lib/providers/app_state_provider.dart
/// Description: Central state manager handling authentication,
///              tank data, water simulation, and motor controls.
/// ============================================================

import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tank_model.dart';

class AppStateProvider extends ChangeNotifier {
  // ──────────────────────────────────────────────
  //  Authentication State
  // ──────────────────────────────────────────────

  /// Current logged-in user's role: "Admin" or "User"
  String? _currentUserRole;
  String? get currentUserRole => _currentUserRole;

  /// Current logged-in user's wing: "Wing A" through "Wing F"
  String? _currentWing;
  String? get currentWing => _currentWing;

  /// Whether the app is still loading saved preferences
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  /// Whether a user session is active
  bool get isLoggedIn => _currentUserRole != null && _currentWing != null;

  /// Whether the current user is an Admin
  bool get isAdmin => _currentUserRole == 'Admin';

  // ──────────────────────────────────────────────
  //  Tank State
  // ──────────────────────────────────────────────

  /// List of all 6 water tanks, one per wing
  final List<WaterTank> _tanks = [
    WaterTank(wingName: 'Wing A', waterLevel: 85.0),
    WaterTank(wingName: 'Wing B', waterLevel: 62.0),
    WaterTank(wingName: 'Wing C', waterLevel: 45.0),
    WaterTank(wingName: 'Wing D', waterLevel: 30.0),
    WaterTank(wingName: 'Wing E', waterLevel: 18.0),
    WaterTank(wingName: 'Wing F', waterLevel: 73.0),
  ];

  List<WaterTank> get tanks => List.unmodifiable(_tanks);

  /// Timer for the water usage simulation
  Timer? _simulationTimer;

  /// Random generator for varied drain/fill rates
  final Random _random = Random();

  // ──────────────────────────────────────────────
  //  Initialization
  // ──────────────────────────────────────────────

  AppStateProvider() {
    _loadSavedSession();
  }

  /// Load any previously saved login session from SharedPreferences
  Future<void> _loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentUserRole = prefs.getString('userRole');
      _currentWing = prefs.getString('userWing');
    } catch (e) {
      // If preferences fail, just start fresh
      debugPrint('Error loading preferences: $e');
    }
    _isLoading = false;
    notifyListeners();

    // Start simulation if logged in
    if (isLoggedIn) {
      _startSimulation();
    }
  }

  // ──────────────────────────────────────────────
  //  Authentication Methods
  // ──────────────────────────────────────────────

  /// Logs in a user, saving their role and wing to SharedPreferences
  Future<void> login(String role, String wing) async {
    _currentUserRole = role;
    _currentWing = wing;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userRole', role);
      await prefs.setString('userWing', wing);
    } catch (e) {
      debugPrint('Error saving preferences: $e');
    }

    _startSimulation();
    notifyListeners();
  }

  /// Logs out the current user and clears saved preferences
  Future<void> logout() async {
    _currentUserRole = null;
    _currentWing = null;
    _stopSimulation();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('userRole');
      await prefs.remove('userWing');
    } catch (e) {
      debugPrint('Error clearing preferences: $e');
    }

    notifyListeners();
  }

  // ──────────────────────────────────────────────
  //  Water Simulation
  // ──────────────────────────────────────────────

  /// Starts the periodic water simulation timer.
  /// Every 2 seconds, water drains or fills based on motor state.
  void _startSimulation() {
    _stopSimulation(); // Prevent duplicate timers
    _simulationTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _simulateWaterUsage(),
    );
  }

  /// Stops the water simulation timer
  void _stopSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
  }

  /// Core simulation logic:
  /// - If motor is OFF → water slowly drains (simulating usage)
  /// - If motor is ON  → water slowly fills
  /// - Auto-mode logic: turn motor ON if water < 20%, OFF if water >= 95%
  void _simulateWaterUsage() {
    for (final tank in _tanks) {
      if (tank.isMotorOn) {
        // Motor is ON → fill the tank (2.0 - 5.0% per tick)
        final fillRate = 2.0 + _random.nextDouble() * 3.0;
        tank.waterLevel = min(100.0, tank.waterLevel + fillRate);

        // If tank is full, turn off the motor
        if (tank.waterLevel >= 100.0) {
          tank.isMotorOn = false;
        }
      } else {
        // Motor is OFF → drain the tank (0.5 - 2.0% per tick)
        final drainRate = 0.5 + _random.nextDouble() * 1.5;
        tank.waterLevel = max(0.0, tank.waterLevel - drainRate);
      }

      // ── Auto-Mode Logic ──
      if (tank.isAutoMode) {
        if (tank.waterLevel < 20.0 && !tank.isMotorOn) {
          // Water critically low → turn motor ON
          tank.isMotorOn = true;
        } else if (tank.waterLevel >= 95.0 && tank.isMotorOn) {
          // Tank nearly full → turn motor OFF
          tank.isMotorOn = false;
        }
      }
    }
    notifyListeners();
  }

  // ──────────────────────────────────────────────
  //  Tank Control Methods
  // ──────────────────────────────────────────────

  /// Toggles the motor ON/OFF for a specific wing
  void toggleMotor(String wingName) {
    final tank = _tanks.firstWhere((t) => t.wingName == wingName);
    tank.isMotorOn = !tank.isMotorOn;
    notifyListeners();
  }

  /// Toggles auto-mode ON/OFF for a specific wing
  void toggleAutoMode(String wingName) {
    final tank = _tanks.firstWhere((t) => t.wingName == wingName);
    tank.isAutoMode = !tank.isAutoMode;

    // If turning on auto-mode and water is already critical, start motor
    if (tank.isAutoMode && tank.isCritical && !tank.isMotorOn) {
      tank.isMotorOn = true;
    }
    notifyListeners();
  }

  /// Returns the tank data for a specific wing
  WaterTank getTankForWing(String wingName) {
    return _tanks.firstWhere((t) => t.wingName == wingName);
  }

  /// Returns a list of tanks that are in critical state (< 20%)
  List<WaterTank> get criticalTanks =>
      _tanks.where((t) => t.isCritical).toList();

  // ──────────────────────────────────────────────
  //  Cleanup
  // ──────────────────────────────────────────────

  @override
  void dispose() {
    _stopSimulation();
    super.dispose();
  }
}
