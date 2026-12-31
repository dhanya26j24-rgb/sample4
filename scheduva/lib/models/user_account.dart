class UserAccount {
  final String id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String passwordHash;
  final String passwordSalt;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.passwordHash,
    required this.passwordSalt,
    required this.createdAt,
  });

  UserAccount copyWith({
    String? name,
    String? username,
    String? email,
    String? phone,
    String? passwordHash,
    String? passwordSalt,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      createdAt: createdAt,
    );
  }

  /// Serializes this user for SQLite storage.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'phone': phone,
      'password_hash': passwordHash,
      'password_salt': passwordSalt,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Deserializes a SQLite row into a [UserAccount].
  factory UserAccount.fromMap(Map<String, Object?> map) {
    return UserAccount(
      id: map['id'] as String,
      name: map['name'] as String,
      username: map['username'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      passwordHash: map['password_hash'] as String,
      passwordSalt: map['password_salt'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'phone': phone,
      'passwordHash': passwordHash,
      'passwordSalt': passwordSalt,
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
      passwordSalt: (json['passwordSalt'] as String?) ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
