class WingModel {
  final String id;
  final String name;
  double waterLevel; // percentage 0.0 to 100.0
  bool isMotorOn;
  String motorMode; // 'Auto', 'Smart', 'Manual'
  double lowWaterThreshold;
  double criticalWaterThreshold;
  bool isCriticalAlertSent;
  int estimatedTime; // in minutes

  WingModel({
    required this.id,
    required this.name,
    this.waterLevel = 100.0,
    this.isMotorOn = false,
    this.motorMode = 'Auto',
    this.lowWaterThreshold = 25.0,
    this.criticalWaterThreshold = 10.0,
    this.isCriticalAlertSent = false,
    this.estimatedTime = 120,
  });

  factory WingModel.fromJson(Map<String, dynamic> json) {
    return WingModel(
      id: json['id'],
      name: json['name'],
      waterLevel: (json['waterLevel'] as num).toDouble(),
      isMotorOn: json['isMotorOn'] ?? false,
      motorMode: json['motorMode'] ?? 'Auto',
      lowWaterThreshold: (json['lowWaterThreshold'] as num?)?.toDouble() ?? 25.0,
      criticalWaterThreshold: (json['criticalWaterThreshold'] as num?)?.toDouble() ?? 10.0,
      isCriticalAlertSent: json['isCriticalAlertSent'] ?? false,
      estimatedTime: json['estimatedTime'] ?? 120,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'waterLevel': waterLevel,
      'isMotorOn': isMotorOn,
      'motorMode': motorMode,
      'lowWaterThreshold': lowWaterThreshold,
      'criticalWaterThreshold': criticalWaterThreshold,
      'isCriticalAlertSent': isCriticalAlertSent,
      'estimatedTime': estimatedTime,
    };
  }
}
