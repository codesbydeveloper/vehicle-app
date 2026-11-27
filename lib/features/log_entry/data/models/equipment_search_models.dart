import '../utils/log_field_parser.dart';

class EquipmentRecord {
  const EquipmentRecord({
    required this.id,
    required this.category,
    required this.regdNo,
    required this.equipmentName,
    this.makeAndType,
    this.engineNo,
    this.chassisNo,
    this.unit,
    this.dateOfIssue,
    this.notesRemarks,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String category;
  final String regdNo;
  final String equipmentName;
  final String? makeAndType;
  final String? engineNo;
  final String? chassisNo;
  final String? unit;
  final String? dateOfIssue;
  final String? notesRemarks;
  final int? createdBy;
  final String? createdAt;
  final String? updatedAt;

  factory EquipmentRecord.fromJson(Map<String, dynamic> json) {
    return EquipmentRecord(
      id: (json['id'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? '',
      regdNo: json['regdNo'] as String? ?? '',
      equipmentName: json['equipmentName'] as String? ?? '',
      makeAndType: json['makeAndType'] as String?,
      engineNo: json['engineNo'] as String?,
      chassisNo: json['chassisNo'] as String?,
      unit: json['unit'] as String?,
      dateOfIssue: json['dateOfIssue'] as String?,
      notesRemarks: json['notesRemarks'] as String?,
      createdBy: (json['createdBy'] as num?)?.toInt(),
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }
}

class EquipmentVisit {
  const EquipmentVisit({
    required this.visitNo,
    required this.logId,
    required this.regdNo,
    required this.equipmentName,
    this.id,
    this.makeAndType,
    this.engineNo,
    this.chassisNo,
    this.rotaryPumpNo,
    this.unit,
    this.grantType,
    this.dateOfIssue,
    this.kmIn,
    this.mkbf,
    this.mtbf,
    this.mttr,
    this.hoursRun,
    this.systemName,
    this.partsUsed,
    this.defect,
    this.ttr,
    this.dateIn,
    this.dateOut,
    this.nextServiceDueDate,
    this.lastServiceDate,
    this.lastStripInspection,
    this.nextStripInspectionDueDate,
    this.horizontalWear,
    this.verticalWear,
    this.efc,
    this.quarterOfLife,
    this.store,
    this.weSector,
    this.equipmentStatus,
    this.missionReliability,
    this.notesRemarks,
    this.createdAt,
  });

  final int visitNo;
  final int logId;
  final int? id;
  final String regdNo;
  final String equipmentName;
  final String? makeAndType;
  final String? engineNo;
  final String? chassisNo;
  final String? rotaryPumpNo;
  final String? unit;
  final String? grantType;
  final String? dateOfIssue;
  final int? kmIn;
  final String? mkbf;
  final String? mtbf;
  final String? mttr;
  final String? hoursRun;
  final String? systemName;
  final String? partsUsed;
  final String? defect;
  final String? ttr;
  final String? dateIn;
  final String? dateOut;
  final String? nextServiceDueDate;
  final String? lastServiceDate;
  final String? lastStripInspection;
  final String? nextStripInspectionDueDate;
  final String? horizontalWear;
  final String? verticalWear;
  final String? efc;
  final String? quarterOfLife;
  final String? store;
  final String? weSector;
  final String? equipmentStatus;
  final String? missionReliability;
  final String? notesRemarks;
  final String? createdAt;

  factory EquipmentVisit.fromJson(Map<String, dynamic> json) {
    return EquipmentVisit(
      visitNo: (json['visitNo'] as num?)?.toInt() ?? 0,
      logId: (json['logId'] as num?)?.toInt() ??
          (json['id'] as num?)?.toInt() ??
          0,
      id: (json['id'] as num?)?.toInt(),
      regdNo: json['regdNo'] as String? ??
          json['baVehicleNumber'] as String? ??
          json['registrationNo'] as String? ??
          '',
      equipmentName: json['equipmentName'] as String? ??
          json['vehicle'] as String? ??
          json['nomenclature'] as String? ??
          json['gunType'] as String? ??
          '',
      makeAndType: json['makeAndType'] as String?,
      engineNo: json['engineNo'] as String?,
      chassisNo: json['chassisNo'] as String?,
      rotaryPumpNo: json['rotaryPumpNo'] as String?,
      unit: json['unit'] as String?,
      grantType: json['grantType'] as String?,
      dateOfIssue: json['dateOfIssue'] as String?,
      kmIn: (json['kmIn'] as num?)?.toInt(),
      mkbf: json['mkbf']?.toString(),
      mtbf: json['mtbf']?.toString(),
      mttr: json['mttr']?.toString(),
      hoursRun: json['hoursRun']?.toString(),
      systemName: _optionalSearchString(json['systemName']),
      partsUsed: _optionalSearchString(json['partsUsed']),
      defect: _optionalSearchString(json['defect']),
      ttr: json['ttr']?.toString(),
      dateIn: json['dateIn'] as String?,
      dateOut: json['dateOut'] as String?,
      nextServiceDueDate: json['nextServiceDueDate'] as String?,
      lastServiceDate: json['lastServiceDate'] as String?,
      lastStripInspection: json['lastStripInspection'] as String?,
      nextStripInspectionDueDate: json['nextStripInspectionDueDate'] as String?,
      horizontalWear: json['horizontalWear']?.toString(),
      verticalWear: json['verticalWear']?.toString(),
      efc: json['efc']?.toString(),
      quarterOfLife: json['quarterOfLife']?.toString(),
      store: json['store'] as String?,
      weSector: json['weSector'] as String?,
      equipmentStatus: json['equipmentStatus'] as String?,
      missionReliability: json['missionReliability'] as String?,
      notesRemarks: _optionalSearchString(json['notesRemarks']),
      createdAt: json['createdAt'] as String?,
    );
  }
}

class EquipmentSearchResult {
  const EquipmentSearchResult({
    required this.found,
    required this.category,
    required this.regdNo,
    this.equipment,
    required this.visitCount,
    this.lastVisit,
    required this.visits,
    this.message,
  });

  final bool found;
  final String category;
  final String regdNo;
  final EquipmentRecord? equipment;
  final int visitCount;
  final EquipmentVisit? lastVisit;
  final List<EquipmentVisit> visits;
  final String? message;

  factory EquipmentSearchResult.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final equipmentJson = data['equipment'] as Map<String, dynamic>?;
    final lastVisitJson = data['lastVisit'] as Map<String, dynamic>?;

    return EquipmentSearchResult(
      found: data['found'] as bool? ?? false,
      category: data['category'] as String? ?? '',
      regdNo: data['regdNo'] as String? ?? '',
      equipment: equipmentJson == null
          ? null
          : EquipmentRecord.fromJson(equipmentJson),
      visitCount: (data['visitCount'] as num?)?.toInt() ?? 0,
      lastVisit: lastVisitJson == null
          ? null
          : EquipmentVisit.fromJson(lastVisitJson),
      visits: (data['visits'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => EquipmentVisit.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      message: json['message'] as String?,
    );
  }
}

String? _optionalSearchString(dynamic value) {
  final parsed = parseStringOrStringListFromJson(value);
  return parsed.isEmpty ? null : parsed;
}
