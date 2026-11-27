import '../../../shared/models/user_profile.dart';
import '../../../../core/config/app_constants.dart';

class ProfileItem {
  const ProfileItem({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.role,
    required this.pushNotifications,
    required this.offlineSync,
    required this.createdAt,
    required this.updatedAt,
    this.rank,
    this.serviceNumber,
    this.unit,
    this.designation,
    this.phoneNumber,
    this.profilePhoto,
  });

  final int id;
  final String fullName;
  final String? rank;
  final String? serviceNumber;
  final String? unit;
  final String? designation;
  final String username;
  final String email;
  final String? phoneNumber;
  final String? profilePhoto;
  final bool pushNotifications;
  final bool offlineSync;
  final String role;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ProfileItem.fromJson(Map<String, dynamic> json) {
    return ProfileItem(
      id: (json['id'] as num).toInt(),
      fullName: json['fullName'] as String? ?? '',
      rank: json['rank'] as String?,
      serviceNumber: json['serviceNumber'] as String?,
      unit: json['unit'] as String?,
      designation: json['designation'] as String?,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String?,
      profilePhoto: json['profilePhoto'] as String?,
      pushNotifications: _toBool(json['pushNotifications']),
      offlineSync: _toBool(json['offlineSync']),
      role: json['role'] as String? ?? 'user',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  ProfileItem copyWith({
    String? fullName,
    String? rank,
    String? serviceNumber,
    String? unit,
    String? designation,
    String? email,
    String? phoneNumber,
    bool? pushNotifications,
    bool? offlineSync,
  }) {
    return ProfileItem(
      id: id,
      fullName: fullName ?? this.fullName,
      rank: rank ?? this.rank,
      serviceNumber: serviceNumber ?? this.serviceNumber,
      unit: unit ?? this.unit,
      designation: designation ?? this.designation,
      username: username,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePhoto: profilePhoto,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      offlineSync: offlineSync ?? this.offlineSync,
      role: role,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  UserProfile toUserProfile() {
    return UserProfile(
      name: fullName,
      rank: rank?.isNotEmpty == true ? rank! : username,
      unit: unit?.isNotEmpty == true ? unit! : AppConstants.battalion,
      email: email,
      phone: phoneNumber?.isNotEmpty == true ? phoneNumber! : '—',
      serviceNumber: serviceNumber?.isNotEmpty == true ? serviceNumber! : '—',
      role: designation?.isNotEmpty == true ? designation! : role,
    );
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) return value == '1' || value.toLowerCase() == 'true';
    return false;
  }
}

class UpdateProfileRequest {
  const UpdateProfileRequest({
    required this.fullName,
    required this.rank,
    required this.serviceNumber,
    required this.unit,
    required this.designation,
    required this.email,
    required this.phoneNumber,
  });

  final String fullName;
  final String rank;
  final String serviceNumber;
  final String unit;
  final String designation;
  final String email;
  final String phoneNumber;

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'rank': rank,
        'serviceNumber': serviceNumber,
        'unit': unit,
        'designation': designation,
        'email': email,
        'phoneNumber': phoneNumber,
      };
}

class ProfileSettingsRequest {
  const ProfileSettingsRequest({
    required this.pushNotifications,
    required this.offlineSync,
  });

  final bool pushNotifications;
  final bool offlineSync;

  Map<String, dynamic> toJson() => {
        'pushNotifications': pushNotifications,
        'offlineSync': offlineSync,
      };
}

class ChangePasswordRequest {
  const ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  Map<String, dynamic> toJson() => {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      };
}

class ProfileSettingsResult {
  const ProfileSettingsResult({
    required this.pushNotifications,
    required this.offlineSync,
  });

  final bool pushNotifications;
  final bool offlineSync;

  factory ProfileSettingsResult.fromJson(Map<String, dynamic> json) {
    return ProfileSettingsResult(
      pushNotifications: ProfileItem._toBool(json['pushNotifications']),
      offlineSync: ProfileItem._toBool(json['offlineSync']),
    );
  }
}
