import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/shared/providers/app_providers.dart';
import '../bottom_navigation/custom_bottom_navigation.dart';
import '../drawer/custom_drawer.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = ref.watch(mainScaffoldKeyProvider);

    return Scaffold(
      key: scaffoldKey,
      drawer: const CustomDrawer(),
      body: child,
      bottomNavigationBar: const CustomBottomNavigation(),
    );
  }
}
