import 'mission_reliability_models.dart';

class SpareAnalysisReport {
  const SpareAnalysisReport({
    required this.category,
    this.subCategory,
    this.fromDate,
    this.toDate,
    required this.spareConsumption,
  });

  final String category;
  final String? subCategory;
  final String? fromDate;
  final String? toDate;
  final List<SpareConsumptionItem> spareConsumption;

  factory SpareAnalysisReport.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;

    return SpareAnalysisReport(
      category: data['category'] as String? ?? '',
      subCategory: data['subCategory'] as String?,
      fromDate: data['fromDate'] as String?,
      toDate: data['toDate'] as String?,
      spareConsumption: (data['spareConsumption'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => SpareConsumptionItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }
}
