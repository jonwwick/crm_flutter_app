class UserModel {
  final int id;
  final String name;
  final String email;
  final String role; // 'admin', 'sale', 'manager'
  final String status; // 'active', 'inactive'

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'] ?? 'employee',
      status: json['status'] ?? 'active',
    );
  }
}
