class LocalCategory {
  const LocalCategory({
    required this.api,
    required this.appId,
    required this.label,
    required this.logType,
  });

  final String api;
  final String appId;
  final String label;
  final String logType;
}

class LocalCatalog {
  LocalCatalog._();

  static const serviceIntervalKm = 5000;
  static const serviceIntervalMonths = 6;
  static const vintageDiscardYears = 10;

  static const categories = [
    LocalCategory(
      api: 'B_VEH',
      appId: 'b_veh',
      label: 'B Veh',
      logType: 'Vehicle Log',
    ),
    LocalCategory(
      api: 'EE_MECH',
      appId: 'ee_mech',
      label: 'EE Mech',
      logType: 'EE Mech Log',
    ),
    LocalCategory(
      api: 'TCM',
      appId: 'tcm',
      label: 'TCM',
      logType: 'TCM Log',
    ),
    LocalCategory(
      api: 'OPTO',
      appId: 'opto',
      label: 'Opto',
      logType: 'Opto Log',
    ),
    LocalCategory(
      api: 'NSC',
      appId: 'nsc',
      label: 'NSC',
      logType: 'NSC Log',
    ),
    LocalCategory(
      api: 'SMALL_ARMS',
      appId: 'small_arms',
      label: 'Small Arms',
      logType: 'Small Arms Log',
    ),
    LocalCategory(
      api: 'GUN',
      appId: 'gun',
      label: 'Gun',
      logType: 'Gun Log',
    ),
  ];

  static LocalCategory byApi(String value) {
    final normalized = normalizeCategory(value);
    return categories.firstWhere(
      (item) => item.api == normalized,
      orElse: () => categories.first,
    );
  }

  static String normalizeCategory(String value) {
    final normalized = value.trim().toUpperCase().replaceAll('-', '_');
    return switch (normalized) {
      'VEHICLE' || 'B_VEH' || 'B VEH' => 'B_VEH',
      'EE_MECH' || 'EE MECH' => 'EE_MECH',
      'TCM' => 'TCM',
      'OPTO' => 'OPTO',
      'NSC' => 'NSC',
      'SMALL_ARMS' || 'SMALL ARMS' => 'SMALL_ARMS',
      'GUN' => 'GUN',
      _ => normalized,
    };
  }

  static String formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static DateTime? parseDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return DateTime.tryParse(value.trim());
  }

  static DateTime addMonths(DateTime date, int months) {
    final totalMonths = date.month + months;
    final year = date.year + ((totalMonths - 1) ~/ 12);
    final month = ((totalMonths - 1) % 12) + 1;
    final day = date.day;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day > lastDay ? lastDay : day);
  }

  static String nextServiceDueDate(DateTime lastService) {
    return formatDate(addMonths(lastService, serviceIntervalMonths));
  }

  static String? asString(dynamic value) {
    if (value == null) return null;
    if (value is List) {
      return value.map((item) => item.toString().trim()).where((item) => item.isNotEmpty).join(', ');
    }
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
