import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/auth_models.dart';
import '../../data/repositories/auth_repository.dart';

extension AuthUserPermissions on AuthUser {
  bool get isAdmin => role.toLowerCase() == 'admin';

  bool get canManageData => isAdmin;
}

final canManageDataProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.canManageData ?? false;
});

final isAdminProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.isAdmin ?? false;
});

bool isLogWriteRoute(String location) {
  if (location.endsWith('/add')) return true;
  return RegExp(r'/log/[^/]+/\d+/edit$').hasMatch(location);
}

String? logListRouteForWriteRoute(String location) {
  final match = RegExp(r'(/log/[^/]+)').firstMatch(location);
  return match?.group(1);
}
