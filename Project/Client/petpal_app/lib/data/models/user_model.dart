class UserModel {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final DateTime? createdAt;
  final List<String> roles;
  final String? image;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.createdAt,
    this.roles = const [],
    this.image,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    List<String> roleNames = [];
    if (rawRoles is List) {
      roleNames = rawRoles
          .map((r) => r is Map ? (r['name'] as String? ?? '') : r.toString())
          .where((r) => r.isNotEmpty)
          .toList();
    }

    return UserModel(
      id: (json['id'] as num).toInt(),
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      roles: roleNames,
      image: json['image'] as String?,
    );
  }

  bool get isAdmin => roles.contains('ROLE_ADMIN');
  String get fullName => '$firstName $lastName'.trim();
}
