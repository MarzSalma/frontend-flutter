// models/user.dart
class User {
  final int? id;
  final String username;
  final String email;
  final String? fullName;
  final String? role;

  User({
    this.id,
    required this.username,
    required this.email,
    this.fullName,
    this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int?,
      username: json['username'] as String,
      email: json['email'] as String,
      fullName: json['fullName'] as String? ?? json['full_name'] as String?,
      role: json['role'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'fullName': fullName,
      'role': role,
    };
  }
}

