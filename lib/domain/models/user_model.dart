class UserModel {
  final String id;
  final String username;
  final String role; // 'super_admin', 'admin', 'user'
  final String? societyId; // Multi-building logic
  final String? assignedWingId; 

  UserModel({
    required this.id,
    required this.username,
    required this.role,
    this.societyId,
    this.assignedWingId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      role: json['role'],
      societyId: json['societyId'],
      assignedWingId: json['assignedWingId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'role': role,
      'societyId': societyId,
      'assignedWingId': assignedWingId,
    };
  }
}
