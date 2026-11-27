import '../utils/log_field_builder.dart';

enum LogCategory {
  vehicle('vehicle', 'B Veh', 'B Veh Logs'),
  eeMech('ee-mech', 'EE Mech', 'EE Mech Logs'),
  tcm('tcm', 'TCM', 'TCM Logs'),
  opto('opto', 'OPTO', 'OPTO Logs'),
  nsc('nsc', 'NSC', 'NSC Logs'),
  smallArms('small-arms', 'Small Arms', 'Small Arms Logs'),
  gun('gun', 'Gun', 'Gun Logs');

  const LogCategory(this.path, this.label, this.listTitle);

  final String path;
  final String label;
  final String listTitle;

  String get listRoute => '/log/$path';
  String get addRoute => '/log/$path/add';
  String detailRoute(int id) => '/log/$path/$id';
  String editRoute(int id) => '/log/$path/$id/edit';

  static LogCategory? fromPath(String? value) {
    if (value == null) return null;
    for (final category in LogCategory.values) {
      if (category.path == value) return category;
    }
    return null;
  }

  static bool matchesRoute(String route) {
    return values.any(
      (category) =>
          route == category.listRoute ||
          route.startsWith('${category.listRoute}/'),
    );
  }
}

class LogListEntry {
  const LogListEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    this.photoUrl,
  });

  final int id;
  final String title;
  final String subtitle;
  final String? photoUrl;
}

class LogDetailData {
  const LogDetailData({
    required this.fields,
    required this.photoUrls,
    this.issueVoucherPath,
    this.issueVoucherFileName,
  });

  final List<LogField> fields;
  final List<String> photoUrls;
  final String? issueVoucherPath;
  final String? issueVoucherFileName;
}

class CategoryLogDetailArgs {
  const CategoryLogDetailArgs({required this.category, required this.id});

  final LogCategory category;
  final int id;

  @override
  bool operator ==(Object other) {
    return other is CategoryLogDetailArgs &&
        other.category == category &&
        other.id == id;
  }

  @override
  int get hashCode => Object.hash(category, id);
}
