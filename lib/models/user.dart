class User {
  final String id;
  final String name;
  final String email;
  final DateTime createdAt;
  final String? profileImagePath;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.profileImagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'createdAt': createdAt.toIso8601String(),
      'profileImagePath': profileImagePath,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      createdAt: DateTime.parse(map['createdAt']),
      profileImagePath: map['profileImagePath'] as String?,
    );
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? createdAt,
    String? profileImagePath,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      profileImagePath: profileImagePath ?? this.profileImagePath,
    );
  }
}
