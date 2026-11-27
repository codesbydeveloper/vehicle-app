import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../data/repositories/auth_repository.dart';
import '../providers/auth_controller.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.delayed(AppConstants.splashDuration);
    if (!mounted) return;

    final isLoggedIn = await ref.read(authRepositoryProvider).isLoggedIn();
    if (!mounted) return;

    if (isLoggedIn) {
      await ref.read(authControllerProvider.notifier).restoreSession();
      if (!mounted) return;

      final user = ref.read(currentUserProvider);
      if (user != null) {
        context.go(AppRoutes.dashboard);
      } else {
        await ref.read(authRepositoryProvider).logout();
        if (mounted) context.go(AppRoutes.login);
      }
      return;
    }

    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
