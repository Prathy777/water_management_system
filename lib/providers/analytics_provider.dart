import 'package:flutter/foundation.dart';
import '../models/analytics_model.dart';

class AnalyticsProvider extends ChangeNotifier {
  late AnalyticsModel _analyticsData;

  AnalyticsModel get analyticsData => _analyticsData;
  AnalyticsModel get data => _analyticsData; // Alias for backward compatibility if needed

  AnalyticsProvider() {
    _loadRealisticData();
  }

  void _loadRealisticData() {
    _analyticsData = AnalyticsModel(
      weeklyConsumption: {
        'Mon': 5200,
        'Tue': 4800,
        'Wed': 6100,
        'Thu': 4300,
        'Fri': 5500,
        'Sat': 6400,
        'Sun': 4700,
      },
      motorRuntime: {
        'Wing A': 2.8,
        'Wing B': 3.2,
        'Wing C': 4.1,
        'Wing D': 5.0,
        'Wing E': 2.1,
        'Wing F': 3.5,
      },
      refillCounts: {
        'Wing A': 3,
        'Wing B': 4,
        'Wing C': 2,
        'Wing D': 5,
        'Wing E': 2,
        'Wing F': 3,
      },
      averageLevels: {
        'Wing A': 76,
        'Wing B': 45,
        'Wing C': 30,
        'Wing D': 18,
        'Wing E': 88,
        'Wing F': 62,
      },
      predictions: {
        'Wing A': 'empty in 3.2 hrs',
        'Wing B': 'empty in 2.1 hrs',
        'Wing C': 'empty in 1.4 hrs',
        'Wing D': 'critical in 45 min',
        'Wing E': 'healthy for 5.6 hrs',
        'Wing F': 'empty in 2.8 hrs',
      },
      monthlyConsumption: 165000,
      waterSaved: 2300,
      overflowPrevented: 14,
      leakageReports: 6,
      emergencyAlerts: 3,
      autoModePercentage: 45.0,
      smartModePercentage: 35.0,
      manualModePercentage: 20.0,
    );
  }
}
