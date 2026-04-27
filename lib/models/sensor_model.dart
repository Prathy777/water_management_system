class SensorModel {
  final String sensorId;
  final String wingId;
  final double tankHeight; // cm
  final double waterHeight; // cm
  final double waterLevelPercentage; // %
  final String timestamp;
  final bool motorStatus;
  final bool isCritical;
  final bool isLow;

  SensorModel({
    required this.sensorId,
    required this.wingId,
    required this.tankHeight,
    required this.waterHeight,
    required this.waterLevelPercentage,
    required this.timestamp,
    required this.motorStatus,
    required this.isCritical,
    required this.isLow,
  });

  factory SensorModel.fromJson(Map<String, dynamic> json) {
    return SensorModel(
      sensorId: json['sensorId'],
      wingId: json['wingId'],
      tankHeight: (json['tankHeight'] as num).toDouble(),
      waterHeight: (json['waterHeight'] as num).toDouble(),
      waterLevelPercentage: (json['waterLevelPercentage'] as num).toDouble(),
      timestamp: json['timestamp'],
      motorStatus: json['motorStatus'] ?? false,
      isCritical: json['isCritical'] ?? false,
      isLow: json['isLow'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sensorId': sensorId,
      'wingId': wingId,
      'tankHeight': tankHeight,
      'waterHeight': waterHeight,
      'waterLevelPercentage': waterLevelPercentage,
      'timestamp': timestamp,
      'motorStatus': motorStatus,
      'isCritical': isCritical,
      'isLow': isLow,
    };
  }
}
