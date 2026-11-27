import '../../../../core/local/app_database.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../auth/data/models/auth_models.dart';
import '../models/profile_models.dart';

class ProfileLocalDataSource {
  const ProfileLocalDataSource(this._sessionStorage);

  final SessionStorage _sessionStorage;

  Future<Map<String, dynamic>> _currentUserRow() async {
    final user = await _sessionStorage.readUser();
    if (user == null) {
      throw const ApiException(message: 'Please login again.');
    }
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [user.id],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const ApiException(message: 'User not found.');
    }
    return Map<String, dynamic>.from(rows.first);
  }

  Future<ProfileItem> fetchProfile() async {
    return _toProfile(await _currentUserRow());
  }

  Future<ProfileItem> updateProfile(UpdateProfileRequest request) async {
    final row = await _currentUserRow();
    final now = DateTime.now().toUtc().toIso8601String();
    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      {
        'name': request.fullName,
        'rank': request.rank,
        'service_number': request.serviceNumber,
        'unit': request.unit,
        'designation': request.designation,
        'email': request.email,
        'phone_number': request.phoneNumber,
        'updated_at': now,
      },
      where: 'id = ?',
      whereArgs: [row['id']],
    );

    final updated = await fetchProfile();
    await _sessionStorage.saveUser(_toAuthUser(await _currentUserRow()));
    return updated;
  }

  Future<ProfileSettingsResult> updateSettings(ProfileSettingsRequest request) async {
    final row = await _currentUserRow();
    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      {
        'push_notifications': request.pushNotifications ? 1 : 0,
        'offline_sync': request.offlineSync ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [row['id']],
    );
    await _sessionStorage.saveUser(_toAuthUser(await _currentUserRow()));
    return ProfileSettingsResult(
      pushNotifications: request.pushNotifications,
      offlineSync: request.offlineSync,
    );
  }

  Future<void> changePassword(ChangePasswordRequest request) async {
    if (request.newPassword != request.confirmPassword) {
      throw const ApiException(message: 'New password and confirm password do not match.');
    }
    final row = await _currentUserRow();
    if (row['password'] != request.currentPassword) {
      throw const ApiException(message: 'Current password is incorrect.');
    }
    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      {
        'password': request.newPassword,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [row['id']],
    );
  }

  ProfileItem _toProfile(Map<String, dynamic> row) {
    return ProfileItem(
      id: (row['id'] as num).toInt(),
      fullName: row['name'] as String? ?? '',
      rank: row['rank'] as String?,
      serviceNumber: row['service_number'] as String?,
      unit: row['unit'] as String?,
      designation: row['designation'] as String?,
      username: row['username'] as String? ?? '',
      email: row['email'] as String? ?? '',
      phoneNumber: row['phone_number'] as String?,
      profilePhoto: row['profile_photo'] as String?,
      pushNotifications: (row['push_notifications'] as num?)?.toInt() == 1,
      offlineSync: (row['offline_sync'] as num?)?.toInt() == 1,
      role: row['role'] as String? ?? 'user',
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );
  }

  AuthUser _toAuthUser(Map<String, dynamic> row) => AuthUser.fromJson(row);
}
