// user_model.dart
class User {
  final int id;
  final String name;
  final String email;
  final String? emailVerifiedAt;
  final String role;
  final String? settings;
  final String? createdAt;
  final String? updatedAt;
  final dynamic parent;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.emailVerifiedAt,
    required this.role,
    this.settings,
    this.createdAt,
    this.updatedAt,
    this.parent,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    print('🔍 Parsing user JSON: $json');

    return User(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? 'Nama tidak tersedia',
      email: json['email']?.toString() ?? 'Email tidak tersedia',
      emailVerifiedAt: json['email_verified_at']?.toString(),
      role: json['role']?.toString() ?? 'User',
      settings: json['settings']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      parent: json['parent'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'email_verified_at': emailVerifiedAt,
      'role': role,
      'settings': settings,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'parent': parent,
    };
  }
}
