import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alert_model.dart';

class AlertProvider extends ChangeNotifier {
  static const String _alertsKey = 'system_alerts';
  List<AlertModel> _alerts = [];

  List<AlertModel> get alerts => _alerts;
  List<AlertModel> get pendingAlerts => _alerts.where((a) => !a.isResolved).toList();
  List<AlertModel> get resolvedAlerts => _alerts.where((a) => a.isResolved).toList();

  AlertProvider() {
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_alertsKey);
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _alerts = decoded.map((json) => AlertModel.fromJson(json)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_alerts.map((a) => a.toJson()).toList());
    await prefs.setString(_alertsKey, encoded);
  }

  Future<void> addAlert(AlertModel alert) async {
    // Prevent duplicate critical alerts by checking recent unresolved alerts
    if (alert.issueType == 'CRITICAL WATER') {
      bool exists = pendingAlerts.any((a) => a.issueType == alert.issueType && a.wing == alert.wing);
      if (exists) return; // Don't add duplicate
    }
    
    _alerts.insert(0, alert);
    await _saveAlerts();
    notifyListeners();
  }

  Future<void> markResolved(String id) async {
    final index = _alerts.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alerts[index].isResolved = true;
      await _saveAlerts();
      notifyListeners();
    }
  }
}
