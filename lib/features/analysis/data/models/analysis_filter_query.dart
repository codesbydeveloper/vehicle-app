import '../../../../core/helpers/category_mapper.dart';

class AnalysisFilterQuery {
  const AnalysisFilterQuery({
    this.categoryId,
    this.subCategory,
    this.fromDate,
    this.toDate,
  });

  final String? categoryId;
  final String? subCategory;
  final DateTime? fromDate;
  final DateTime? toDate;

  static const empty = AnalysisFilterQuery();

  bool get isComplete => categoryId != null && categoryId!.isNotEmpty;

  AnalysisFilterQuery copyWith({
    String? categoryId,
    String? subCategory,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearCategory = false,
    bool clearSubCategory = false,
    bool clearFromDate = false,
    bool clearToDate = false,
  }) {
    return AnalysisFilterQuery(
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      subCategory: clearSubCategory ? null : (subCategory ?? this.subCategory),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
    );
  }

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{
      'category': _toApiCategory(categoryId!),
    };

    if (subCategory != null && subCategory!.isNotEmpty) {
      params['subCategory'] = subCategory;
    }
    if (fromDate != null) {
      params['fromDate'] = _formatDate(fromDate!);
    }
    if (toDate != null) {
      params['toDate'] = _formatDate(toDate!);
    }

    return params;
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static String _toApiCategory(String categoryId) {
    return switch (categoryId) {
      'b_veh' => 'B_VEH',
      'ee_mech' => 'EE_MECH',
      'tcm' => 'TCM',
      'opto' => 'OPTO',
      'nsc' => 'NSC',
      'small_arms' => 'SMALL_ARMS',
      'gun' => 'GUN',
      _ => CategoryMapper.toApiCategory(categoryId),
    };
  }

  @override
  bool operator ==(Object other) {
    return other is AnalysisFilterQuery &&
        other.categoryId == categoryId &&
        other.subCategory == subCategory &&
        other.fromDate == fromDate &&
        other.toDate == toDate;
  }

  @override
  int get hashCode => Object.hash(categoryId, subCategory, fromDate, toDate);
}
