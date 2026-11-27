import '../../features/log_entry/presentation/models/log_category.dart';

class CategoryMapper {
  CategoryMapper._();

  /// Converts API codes like `B_VEH` to app ids like `b_veh`.
  static String toAppId(String apiCategory) => apiCategory.toLowerCase();

  /// Converts app ids like `b_veh` to API codes like `B_VEH`.
  static String toApiCategory(String appCategoryId) => appCategoryId.toUpperCase();

  static String toApiStatus(String status) => status.toUpperCase();

  static LogCategory? toLogCategory(String? value) {
    if (value == null || value.isEmpty) return null;

    final normalized = value.toUpperCase().replaceAll('-', '_');
    return switch (normalized) {
      'B_VEH' || 'VEHICLE' => LogCategory.vehicle,
      'EE_MECH' => LogCategory.eeMech,
      'TCM' => LogCategory.tcm,
      'OPTO' => LogCategory.opto,
      'NSC' => LogCategory.nsc,
      'SMALL_ARMS' => LogCategory.smallArms,
      'GUN' => LogCategory.gun,
      _ => _toLogCategoryFromAppId(value),
    };
  }

  static LogCategory? _toLogCategoryFromAppId(String value) {
    return switch (value.toLowerCase()) {
      'b_veh' => LogCategory.vehicle,
      'ee_mech' => LogCategory.eeMech,
      'tcm' => LogCategory.tcm,
      'opto' => LogCategory.opto,
      'nsc' => LogCategory.nsc,
      'small_arms' => LogCategory.smallArms,
      'gun' => LogCategory.gun,
      _ => null,
    };
  }
}
