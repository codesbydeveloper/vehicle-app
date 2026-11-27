class MaintenanceAnalysisKpi {
  const MaintenanceAnalysisKpi({
    required this.totalEquipment,
    required this.totalFailures,
    required this.failureRate,
    this.mkbf,
    required this.mttr,
    this.vehiclesDueForServicing,
  });

  final int totalEquipment;
  final int totalFailures;
  final double failureRate;
  final double? mkbf;
  final double mttr;
  final int? vehiclesDueForServicing;

  factory MaintenanceAnalysisKpi.fromJson(Map<String, dynamic> json) {
    return MaintenanceAnalysisKpi(
      totalEquipment: (json['totalEquipment'] as num?)?.toInt() ?? 0,
      totalFailures: (json['totalFailures'] as num?)?.toInt() ?? 0,
      failureRate: (json['failureRate'] as num?)?.toDouble() ?? 0,
      mkbf: (json['mkbf'] as num?)?.toDouble(),
      mttr: (json['mttr'] as num?)?.toDouble() ?? 0,
      vehiclesDueForServicing:
          (json['vehiclesDueForServicing'] as num?)?.toInt(),
    );
  }
}

class StripInspectionItem {
  const StripInspectionItem({
    required this.year,
    required this.count,
  });

  final int year;
  final int count;

  factory StripInspectionItem.fromJson(Map<String, dynamic> json) {
    return StripInspectionItem(
      year: (json['year'] as num?)?.toInt() ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class QuarterOfLifeItem {
  const QuarterOfLifeItem({
    required this.quarter,
    required this.count,
  });

  final String quarter;
  final int count;

  factory QuarterOfLifeItem.fromJson(Map<String, dynamic> json) {
    return QuarterOfLifeItem(
      quarter: json['quarter'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }

  String get displayLabel {
    return switch (quarter.toLowerCase()) {
      '1st' => '1st Quarter',
      '2nd' => '2nd Quarter',
      '3rd' => '3rd Quarter',
      '4th' => '4th Quarter',
      _ => quarter,
    };
  }

  int get sortOrder {
    return switch (quarter.toLowerCase()) {
      '1st' => 1,
      '2nd' => 2,
      '3rd' => 3,
      '4th' => 4,
      _ => 99,
    };
  }
}

class BarrelReplacementDueItem {
  const BarrelReplacementDueItem({
    required this.regdNo,
    required this.gun,
    required this.dueOn,
  });

  final String regdNo;
  final String gun;
  final String dueOn;

  factory BarrelReplacementDueItem.fromJson(Map<String, dynamic> json) {
    return BarrelReplacementDueItem(
      regdNo: json['regdNo'] as String? ?? '',
      gun: json['gun'] as String? ?? '',
      dueOn: json['dueOn'] as String? ?? '',
    );
  }
}

class VehicleDueForServicingItem {
  const VehicleDueForServicingItem({
    required this.regdNo,
    required this.vehicle,
    required this.dueOn,
  });

  final String regdNo;
  final String vehicle;
  final String dueOn;

  factory VehicleDueForServicingItem.fromJson(Map<String, dynamic> json) {
    return VehicleDueForServicingItem(
      regdNo: json['regdNo'] as String? ??
          json['baVehicleNumber'] as String? ??
          '',
      vehicle: json['vehicle'] as String? ??
          json['equipmentName'] as String? ??
          '',
      dueOn: json['dueOn'] as String? ??
          json['nextServiceDueDate'] as String? ??
          json['dueDate'] as String? ??
          '',
    );
  }
}

class MaintenanceAnalysisReport {
  const MaintenanceAnalysisReport({
    required this.kpi,
    required this.stripInspection,
    required this.quarterOfLife,
    required this.barrelReplacementDue,
    required this.vehiclesDueForServicing,
  });

  final MaintenanceAnalysisKpi kpi;
  final List<StripInspectionItem> stripInspection;
  final List<QuarterOfLifeItem> quarterOfLife;
  final List<BarrelReplacementDueItem> barrelReplacementDue;
  final List<VehicleDueForServicingItem> vehiclesDueForServicing;

  factory MaintenanceAnalysisReport.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;

    return MaintenanceAnalysisReport(
      kpi: MaintenanceAnalysisKpi.fromJson(
        Map<String, dynamic>.from(data['kpi'] as Map? ?? const {}),
      ),
      stripInspection: (data['stripInspectionDue'] as List? ??
              data['stripInspection'] as List? ??
              [])
          .whereType<Map>()
          .map(
            (item) => StripInspectionItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList()
        ..sort((a, b) => a.year.compareTo(b.year)),
      quarterOfLife: (data['quarterOfLife'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => QuarterOfLifeItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
      barrelReplacementDue: (data['barrelReplacementDue'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => BarrelReplacementDueItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      vehiclesDueForServicing: (data['vehiclesDueForServicing'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => VehicleDueForServicingItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }
}

class MaintenanceAnalysisQuery {
  const MaintenanceAnalysisQuery({
    required this.category,
    this.subCategory,
    this.fromDate,
    this.toDate,
  });

  final String category;
  final String? subCategory;
  final DateTime? fromDate;
  final DateTime? toDate;

  bool get isComplete => category.isNotEmpty;

  MaintenanceAnalysisQuery copyWith({
    String? category,
    String? subCategory,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearSubCategory = false,
    bool clearFromDate = false,
    bool clearToDate = false,
  }) {
    return MaintenanceAnalysisQuery(
      category: category ?? this.category,
      subCategory: clearSubCategory ? null : (subCategory ?? this.subCategory),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
    );
  }

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{'category': category};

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

  @override
  bool operator ==(Object other) {
    return other is MaintenanceAnalysisQuery &&
        other.category == category &&
        other.subCategory == subCategory &&
        other.fromDate == fromDate &&
        other.toDate == toDate;
  }

  @override
  int get hashCode => Object.hash(category, subCategory, fromDate, toDate);
}
