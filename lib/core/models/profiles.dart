/// User profile linked to Firebase Auth.
class Profile {
  final String id;
  final String firebaseUid;
  final String email;
  final String displayName;
  final String? role; // 'customer' | 'owner'
  final String? bakeryName;
  final String? avatarUrl;
  final DateTime createdAt;

  Profile({
    required this.id,
    required this.firebaseUid,
    required this.email,
    required this.displayName,
    required this.role,
    this.bakeryName,
    this.avatarUrl,
    required this.createdAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      firebaseUid: json['firebase_uid'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String,
      role: json['role'] as String,
      bakeryName: json['bakery_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firebase_uid': firebaseUid,
      'email': email,
      'display_name': displayName,
      'role': role,
      'bakery_name': bakeryName,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isCustomer => role == 'customer';
  bool get isOwner => role == 'owner';

  Profile copyWith({
    String? id,
    String? firebaseUid,
    String? email,
    String? displayName,
    String? role,
    String? bakeryName,
    String? avatarUrl,
    DateTime? createdAt,
  }) {
    return Profile(
      id: id ?? this.id,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      bakeryName: bakeryName ?? this.bakeryName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
