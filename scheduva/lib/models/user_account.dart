class UserAccount {
  final String id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String passwordHash;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.passwordHash,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'phone': phone,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      passwordHash: json['passwordHash'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
