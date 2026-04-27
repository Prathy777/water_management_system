class UserModel {
  final String id;
  final String username;
  final String password;
  final String role; // 'admin' or 'user'
  final String? assignedWing;

  UserModel({
    required this.id,
    required this.username,
    required this.password,
    required this.role,
    this.assignedWing,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      password: json['password'],
      role: json['role'],
      assignedWing: json['assignedWing'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'role': role,
      'assignedWing': assignedWing,
    };
  }
}
