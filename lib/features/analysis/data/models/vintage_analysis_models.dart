class VintageAlertMetric {
  const VintageAlertMetric({
    required this.label,
    required this.count,
  });

  final String label;
  final int count;

  factory VintageAlertMetric.fromJson(Map<String, dynamic> json) {
    return VintageAlertMetric(
      label: json['label'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class VintageAlertClassV {
  const VintageAlertClassV({
    required this.message,
    required this.vintage,
    required this.mileage,
    required this.count,
  });

  final String message;
  final VintageAlertMetric vintage;
  final VintageAlertMetric mileage;
  final int count;

  static const empty = VintageAlertClassV(
    message: '',
    vintage: VintageAlertMetric(label: '', count: 0),
    mileage: VintageAlertMetric(label: '', count: 0),
    count: 0,
  );

  factory VintageAlertClassV.fromJson(dynamic json) {
    if (json is num) {
      return VintageAlertClassV(
        message: '',
        vintage: const VintageAlertMetric(label: '', count: 0),
        mileage: const VintageAlertMetric(label: '', count: 0),
        count: json.toInt(),
      );
    }

    if (json is! Map) {
      return VintageAlertClassV.empty;
    }

    final data = Map<String, dynamic>.from(json);
    return VintageAlertClassV(
      message: data['message'] as String? ?? '',
      vintage: VintageAlertMetric.fromJson(
        Map<String, dynamic>.from(data['vintage'] as Map? ?? const {}),
      ),
      mileage: VintageAlertMetric.fromJson(
        Map<String, dynamic>.from(data['mileage'] as Map? ?? const {}),
      ),
      count: (data['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class VintageYearCount {
  const VintageYearCount({
    required this.year,
    required this.count,
  });

  final int year;
  final int count;

  factory VintageYearCount.fromJson(Map<String, dynamic> json) {
    return VintageYearCount(
      year: (json['year'] as num?)?.toInt() ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class VintageEquipmentItem {
  const VintageEquipmentItem({
    required this.registrationNo,
    required this.equipmentName,
    required this.year,
    required this.status,
  });

  final String registrationNo;
  final String equipmentName;
  final int year;
  final String status;

  factory VintageEquipmentItem.fromJson(Map<String, dynamic> json) {
    return VintageEquipmentItem(
      registrationNo:
          json['regdNo'] as String? ?? json['baNumber'] as String? ?? '',
      equipmentName: json['equipmentName'] as String? ?? '',
      year: (json['year'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? '',
    );
  }
}

class VintageAnalysisReport {
  const VintageAnalysisReport({
    required this.category,
    this.subCategory,
    this.fromDate,
    this.toDate,
    required this.vintageAnalysis,
    required this.alertClassV,
    required this.totalBER,
    required this.equipmentList,
  });

  final String category;
  final String? subCategory;
  final String? fromDate;
  final String? toDate;
  final List<VintageYearCount> vintageAnalysis;
  final VintageAlertClassV alertClassV;
  final int totalBER;
  final List<VintageEquipmentItem> equipmentList;

  bool get isBVehCategory => category.toUpperCase() == 'B_VEH';

  bool get hasAlertClassV =>
      alertClassV.message.isNotEmpty ||
      alertClassV.vintage.label.isNotEmpty ||
      alertClassV.mileage.label.isNotEmpty;

  String get chartTitle {
    return switch (category.toUpperCase()) {
      'B_VEH' => 'Veh',
      'EE_MECH' => 'EE Mech',
      'TCM' => 'TCM',
      'OPTO' => 'Opto',
      'NSC' => 'NSC',
      'SMALL_ARMS' => 'Small Arms',
      'GUN' => 'Gun',
      _ => category,
    };
  }

  factory VintageAnalysisReport.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;

    return VintageAnalysisReport(
      category: data['category'] as String? ?? '',
      subCategory: data['subCategory'] as String?,
      fromDate: data['fromDate'] as String?,
      toDate: data['toDate'] as String?,
      vintageAnalysis: (data['vintageAnalysis'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => VintageYearCount.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList()
        ..sort((a, b) => a.year.compareTo(b.year)),
      alertClassV: VintageAlertClassV.fromJson(data['alertClassV']),
      totalBER: (data['totalBER'] as num?)?.toInt() ?? 0,
      equipmentList: (data['equipmentList'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => VintageEquipmentItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }
}
