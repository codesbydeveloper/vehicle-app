import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../datasources/auth_local_datasource.dart';
import '../models/auth_models.dart';

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return const AuthLocalDataSource();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    local: ref.watch(authLocalDataSourceProvider),
    sessionStorage: ref.watch(sessionStorageProvider),
  );
});

final currentUserProvider = StateProvider<AuthUser?>((ref) => null);

class AuthRepository {
  const AuthRepository({
    required this.local,
    required this.sessionStorage,
  });

  final AuthLocalDataSource local;
  final SessionStorage sessionStorage;

  Future<LoginResponse> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    final response = await local.login(
      LoginRequest(
        identifier: identifier,
        password: password,
        rememberMe: rememberMe,
      ),
    );

    await sessionStorage.saveToken(response.token);
    await sessionStorage.saveUser(response.user);

    return response;
  }

  Future<AuthUser?> loadSavedUser() => sessionStorage.readUser();

  Future<void> logout() async {
    await local.logout();
    await sessionStorage.clear();
  }

  Future<bool> isLoggedIn() async {
    final token = await sessionStorage.readToken();
    if (token == null || token.isEmpty) return false;

    final user = await sessionStorage.readUser();
    return user != null;
  }
}
