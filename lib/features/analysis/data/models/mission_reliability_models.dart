class MissionReliabilityMetric {
  const MissionReliabilityMetric({
    required this.count,
    required this.percentage,
  });

  final int count;
  final double percentage;

  factory MissionReliabilityMetric.fromJson(Map<String, dynamic> json) {
    return MissionReliabilityMetric(
      count: (json['count'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
    );
  }
}

class SpareConsumptionItem {
  const SpareConsumptionItem({
    required this.name,
    required this.count,
  });

  final String name;
  final int count;

  factory SpareConsumptionItem.fromJson(Map<String, dynamic> json) {
    return SpareConsumptionItem(
      name: json['name'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class MissionReliabilityReport {
  const MissionReliabilityReport({
    required this.category,
    this.subCategory,
    this.fromDate,
    this.toDate,
    required this.total,
    required this.fmc,
    required this.pmc,
    required this.nmc,
    required this.spareConsumption,
  });

  final String category;
  final String? subCategory;
  final String? fromDate;
  final String? toDate;
  final int total;
  final MissionReliabilityMetric fmc;
  final MissionReliabilityMetric pmc;
  final MissionReliabilityMetric nmc;
  final List<SpareConsumptionItem> spareConsumption;

  factory MissionReliabilityReport.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final reliability =
        data['missionReliability'] as Map<String, dynamic>? ?? const {};

    return MissionReliabilityReport(
      category: data['category'] as String? ?? '',
      subCategory: data['subCategory'] as String?,
      fromDate: data['fromDate'] as String?,
      toDate: data['toDate'] as String?,
      total: (reliability['total'] as num?)?.toInt() ?? 0,
      fmc: MissionReliabilityMetric.fromJson(
        Map<String, dynamic>.from(reliability['FMC'] as Map? ?? const {}),
      ),
      pmc: MissionReliabilityMetric.fromJson(
        Map<String, dynamic>.from(reliability['PMC'] as Map? ?? const {}),
      ),
      nmc: MissionReliabilityMetric.fromJson(
        Map<String, dynamic>.from(reliability['NMC'] as Map? ?? const {}),
      ),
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
