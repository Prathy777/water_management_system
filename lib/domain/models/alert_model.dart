class AlertModel {
  final String id;
  final String societyId;
  final String wing;
  final String issueType;
  final String description;
  final String urgency;
  final String timestamp;
  bool isResolved;

  AlertModel({
    required this.id,
    required this.societyId,
    required this.wing,
    required this.issueType,
    required this.description,
    required this.urgency,
    required this.timestamp,
    this.isResolved = false,
  });

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: json['id'],
      societyId: json['societyId'] ?? 'unknown',
      wing: json['wing'],
      issueType: json['issueType'],
      description: json['description'],
      urgency: json['urgency'],
      timestamp: json['timestamp'],
      isResolved: json['isResolved'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'societyId': societyId,
      'wing': wing,
      'issueType': issueType,
      'description': description,
      'urgency': urgency,
      'timestamp': timestamp,
      'isResolved': isResolved,
    };
  }
}
