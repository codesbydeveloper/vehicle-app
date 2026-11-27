class DrawerMenuItem {
  const DrawerMenuItem({
    required this.id,
    required this.label,
    required this.route,
    this.children = const [],
  });

  final String id;
  final String label;
  final String? route;
  final List<DrawerSubMenuItem> children;
}

class DrawerSubMenuItem {
  const DrawerSubMenuItem({
    required this.id,
    required this.label,
    required this.route,
  });

  final String id;
  final String label;
  final String route;
}
