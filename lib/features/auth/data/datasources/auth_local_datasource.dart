import '../../../../core/local/app_database.dart';
import '../../../../core/network/api_exception.dart';
import '../models/auth_models.dart';

class AuthLocalDataSource {
  const AuthLocalDataSource();

  Future<LoginResponse> login(LoginRequest request) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'users',
      where: 'LOWER(username) = ?',
      whereArgs: [request.identifier.trim().toLowerCase()],
      limit: 1,
    );

    if (rows.isEmpty || rows.first['password'] != request.password) {
      throw const ApiException(message: 'Invalid username or password.');
    }

    final user = AuthUser.fromJson(Map<String, dynamic>.from(rows.first));
    return LoginResponse(
      user: user,
      token: 'local-${user.id}',
      rememberMe: request.rememberMe,
    );
  }

  Future<void> logout() async {}
}
