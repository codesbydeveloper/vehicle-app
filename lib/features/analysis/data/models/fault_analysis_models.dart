class FaultAnalysisCountItem {
  const FaultAnalysisCountItem({
    required this.name,
    required this.count,
  });

  final String name;
  final int count;

  factory FaultAnalysisCountItem.fromJson(Map<String, dynamic> json) {
    return FaultAnalysisCountItem(
      name: json['name'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class FaultAnalysisKpi {
  const FaultAnalysisKpi({
    this.failOffRate,
    this.mtbf,
    this.mttr,
  });

  final double? failOffRate;
  final double? mtbf;
  final double? mttr;

  factory FaultAnalysisKpi.fromJson(Map<String, dynamic> json) {
    return FaultAnalysisKpi(
      failOffRate: (json['failOffRate'] as num?)?.toDouble(),
      mtbf: (json['mtbf'] as num?)?.toDouble(),
      mttr: (json['mttr'] as num?)?.toDouble(),
    );
  }
}

class FaultAnalysisReport {
  const FaultAnalysisReport({
    required this.category,
    this.subCategory,
    this.fromDate,
    this.toDate,
    required this.equipmentHeld,
    required this.equipmentFailure,
    required this.systemFailures,
    required this.sparePartsUtilization,
    this.equipmentHeldLabel,
    this.equipmentFailureLabel,
    this.kpi,
  });

  final String category;
  final String? subCategory;
  final String? fromDate;
  final String? toDate;
  final int equipmentHeld;
  final int equipmentFailure;
  final String? equipmentHeldLabel;
  final String? equipmentFailureLabel;
  final List<FaultAnalysisCountItem> systemFailures;
  final List<FaultAnalysisCountItem> sparePartsUtilization;
  final FaultAnalysisKpi? kpi;

  FaultAnalysisKpi get resolvedKpi {
    if (kpi != null &&
        (kpi!.failOffRate != null ||
            kpi!.mtbf != null ||
            kpi!.mttr != null)) {
      return kpi!;
    }

    final days = _daysBetween(fromDate, toDate);
    final failOffRate = equipmentHeld > 0 && days > 0
        ? (equipmentFailure / (equipmentHeld * days)) * 100
        : null;

    return FaultAnalysisKpi(
      failOffRate: failOffRate,
      mtbf: kpi?.mtbf,
      mttr: kpi?.mttr,
    );
  }

  factory FaultAnalysisReport.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final kpiJson = data['kpi'] as Map<String, dynamic>?;

    return FaultAnalysisReport(
      category: data['category'] as String? ?? '',
      subCategory: data['subCategory'] as String?,
      fromDate: data['fromDate'] as String?,
      toDate: data['toDate'] as String?,
      equipmentHeld: (data['equipmentHeld'] as num?)?.toInt() ?? 0,
      equipmentFailure: (data['equipmentFailure'] as num?)?.toInt() ?? 0,
      equipmentHeldLabel: data['equipmentHeldLabel'] as String?,
      equipmentFailureLabel: data['equipmentFailureLabel'] as String?,
      systemFailures: (data['systemFailures'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => FaultAnalysisCountItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      sparePartsUtilization: (data['sparePartsUtilization'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => FaultAnalysisCountItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      kpi: kpiJson == null ? null : FaultAnalysisKpi.fromJson(kpiJson),
    );
  }

  static int _daysBetween(String? from, String? to) {
    if (from == null || to == null) return 0;
    final fromDate = DateTime.tryParse(from);
    final toDate = DateTime.tryParse(to);
    if (fromDate == null || toDate == null) return 0;
    return toDate.difference(fromDate).inDays.abs() + 1;
  }
}
