class User {
  final int? id;
  final String namaLengkap;
  final String nisNip;
  final String username;
  final String password;
  final String role; 
  final DateTime? createdAt;

  User({
    this.id,
    required this.namaLengkap,
    required this.nisNip,
    required this.username,
    required this.password,
    required this.role,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_lengkap': namaLengkap,
      'nis_nip': nisNip,
      'username': username,
      'password': password,
      'role': role,
      'created_at': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      namaLengkap: map['nama_lengkap'] ?? '',
      nisNip: map['nis_nip'] ?? '',
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      role: map['role'] ?? '',
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : null,
    );
  }

  User copyWith({
    int? id,
    String? namaLengkap,
    String? nisNip,
    String? username,
    String? password,
    String? role,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      nisNip: nisNip ?? this.nisNip,
      username: username ?? this.username,
      password: password ?? this.password,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'User{id: $id, namaLengkap: $namaLengkap, nisNip: $nisNip, username: $username, role: $role, createdAt: $createdAt}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.namaLengkap == namaLengkap &&
        other.nisNip == nisNip &&
        other.username == username &&
        other.password == password &&
        other.role == role &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        namaLengkap.hashCode ^
        nisNip.hashCode ^
        username.hashCode ^
        password.hashCode ^
        role.hashCode ^
        createdAt.hashCode;
  }
}