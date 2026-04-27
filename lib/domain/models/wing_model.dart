class WingModel {
  final String id;
  final String societyId;
  final String name; 
  double waterLevel; // percentage 0.0 to 100.0
  bool isMotorOn;
  
  // Enterprise predictive parameters
  final double baseDepletionRate; 
  final double refillRate; 
  String motorMode; // 'manual', 'auto', 'smart'

  WingModel({
    required this.id,
    required this.societyId,
    required this.name,
    this.waterLevel = 100.0,
    this.isMotorOn = false,
    this.baseDepletionRate = 2.0,
    this.refillRate = 5.0,
    this.motorMode = 'manual',
  });

  factory WingModel.fromJson(Map<String, dynamic> json) {
    return WingModel(
      id: json['id'],
      societyId: json['societyId'] ?? 'unknown',
      name: json['name'],
      waterLevel: (json['waterLevel'] as num).toDouble(),
      isMotorOn: json['isMotorOn'] ?? false,
      baseDepletionRate: (json['baseDepletionRate'] as num?)?.toDouble() ?? 2.0,
      refillRate: (json['refillRate'] as num?)?.toDouble() ?? 5.0,
      motorMode: json['motorMode'] ?? 'manual',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'societyId': societyId,
      'name': name,
      'waterLevel': waterLevel,
      'isMotorOn': isMotorOn,
      'baseDepletionRate': baseDepletionRate,
      'refillRate': refillRate,
      'motorMode': motorMode,
    };
  }
}
