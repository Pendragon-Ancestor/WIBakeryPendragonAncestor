class UserModel {
  /// uid Firebase Authentication. Null untuk data SQLite lama.
  final String? firebaseUid;

  /// userId integer SQLite lama (FK cart/orders lokal). Dipertahankan
  /// agar fitur lama tetap jalan; identitas utama sekarang firebaseUid.
  final int? userId;
  final String name;
  final String email;
  final String? phone;
  final String password;
  final String role;
  final String? photo;
  final String createdAt;
  final String updatedAt;

  const UserModel({
    this.firebaseUid,
    this.userId,
    required this.name,
    required this.email,
    this.phone,
    this.password = '',
    this.role = 'customer',
    this.photo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromFirestore(String uid, Map<String, dynamic> map) {
    return UserModel(
      firebaseUid: uid,
      name: map['name'] as String? ?? '(tanpa nama)',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String?,
      role: map['role'] as String? ?? 'customer',
      photo: map['photo'] as String?,
      createdAt: map['created_at'] as String? ??
          DateTime.now().toIso8601String(),
      updatedAt: map['updated_at'] as String? ??
          DateTime.now().toIso8601String(),
    );
  }

  /// password TIDAK pernah ditulis ke Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'photo': photo,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['user_id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String?,
      password: map['password'] as String,
      role: map['role'] as String,
      photo: map['photo'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (userId != null) 'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'role': role,
      'photo': photo,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  bool get isAdmin => role == 'admin';

  UserModel copyWith({
    String? firebaseUid,
    int? userId,
    String? name,
    String? email,
    String? phone,
    String? password,
    String? role,
    String? photo,
  }) {
    final now = DateTime.now().toIso8601String();
    return UserModel(
      firebaseUid: firebaseUid ?? this.firebaseUid,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      role: role ?? this.role,
      photo: photo ?? this.photo,
      createdAt: createdAt,
      updatedAt: now,
    );
  }
}
