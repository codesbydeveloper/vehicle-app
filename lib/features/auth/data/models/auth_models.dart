import '../../../shared/models/user_profile.dart';
import '../../../../core/config/app_constants.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.role,
    required this.pushNotifications,
    required this.offlineSync,
    this.rank,
    this.serviceNumber,
    this.unit,
    this.designation,
    this.phoneNumber,
    this.profilePhoto,
  });

  final int id;
  final String name;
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

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      rank: json['rank'] as String?,
      serviceNumber: json['service_number'] as String?,
      unit: json['unit'] as String?,
      designation: json['designation'] as String?,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phone_number'] as String?,
      profilePhoto: json['profile_photo'] as String?,
      pushNotifications: _toBool(json['push_notifications']),
      offlineSync: _toBool(json['offline_sync']),
      role: json['role'] as String? ?? 'user',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'rank': rank,
        'service_number': serviceNumber,
        'unit': unit,
        'designation': designation,
        'username': username,
        'email': email,
        'phone_number': phoneNumber,
        'profile_photo': profilePhoto,
        'push_notifications': pushNotifications ? 1 : 0,
        'offline_sync': offlineSync ? 1 : 0,
        'role': role,
      };

  UserProfile toProfile() {
    return UserProfile(
      name: name,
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

class LoginRequest {
  const LoginRequest({
    required this.identifier,
    required this.password,
    required this.rememberMe,
  });

  final String identifier;
  final String password;
  final bool rememberMe;

  Map<String, dynamic> toJson() => {
        'identifier': identifier,
        'password': password,
        'rememberMe': rememberMe,
      };
}

class LoginResponse {
  const LoginResponse({
    required this.user,
    required this.token,
    required this.rememberMe,
  });

  final AuthUser user;
  final String token;
  final bool rememberMe;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return LoginResponse(
      user: AuthUser.fromJson(data['user'] as Map<String, dynamic>),
      token: data['token'] as String,
      rememberMe: data['rememberMe'] as bool? ?? false,
    );
  }
}
