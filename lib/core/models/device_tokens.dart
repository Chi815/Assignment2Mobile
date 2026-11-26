/// FCM device token for push notifications.
class DeviceToken {
  final String id;
  final String profileId;
  final String fcmToken;
  final String platform; // e.g., 'android', 'web'
  final DateTime updatedAt;

  DeviceToken({
    required this.id,
    required this.profileId,
    required this.fcmToken,
    required this.platform,
    required this.updatedAt,
  });

  factory DeviceToken.fromJson(Map<String, dynamic> json) {
    return DeviceToken(
      id: json['id'] as String,
      profileId: json['profile_id'] as String,
      fcmToken: json['fcm_token'] as String,
      platform: json['platform'] as String,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profile_id': profileId,
      'fcm_token': fcmToken,
      'platform': platform,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
