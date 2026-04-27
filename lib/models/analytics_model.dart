class AnalyticsModel {
  final Map<String, int> weeklyConsumption;
  final Map<String, double> motorRuntime;
  final Map<String, int> refillCounts;
  final Map<String, int> averageLevels;
  final Map<String, String> predictions;

  final int monthlyConsumption;
  final int waterSaved;
  final int overflowPrevented;
  final int leakageReports;
  final int emergencyAlerts;

  final double autoModePercentage;
  final double smartModePercentage;
  final double manualModePercentage;

  AnalyticsModel({
    required this.weeklyConsumption,
    required this.motorRuntime,
    required this.refillCounts,
    required this.averageLevels,
    required this.predictions,
    required this.monthlyConsumption,
    required this.waterSaved,
    required this.overflowPrevented,
    required this.leakageReports,
    required this.emergencyAlerts,
    required this.autoModePercentage,
    required this.smartModePercentage,
    required this.manualModePercentage,
  });
}
