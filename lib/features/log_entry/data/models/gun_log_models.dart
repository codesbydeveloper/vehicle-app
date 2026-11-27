import 'package:file_picker/file_picker.dart';

import '../utils/log_photo_parser.dart';

class GunLogRequest {
  const GunLogRequest({
    required this.gunType,
    required this.regdNo,
    this.horizontalWear = '',
    this.verticalWear = '',
    required this.dateOfInduction,
    required this.unit,
    required this.systemName,
    required this.parts,
    required this.mttr,
    required this.efc,
    required this.quarterOfLife,
    required this.lastStripInspection,
    required this.nextStripInspectionDueDate,
    required this.dateIn,
    required this.dateOut,
    required this.equipmentStatus,
    required this.missionReliability,
    this.notesRemarks,
    this.photos = const [],
    this.issueVoucher,
  });

  final String gunType;
  final String regdNo;
  final String horizontalWear;
  final String verticalWear;
  final DateTime dateOfInduction;
  final String unit;
  final String systemName;
  final String parts;
  final String mttr;
  final String efc;
  final String quarterOfLife;
  final DateTime lastStripInspection;
  final DateTime nextStripInspectionDueDate;
  final DateTime dateIn;
  final DateTime dateOut;
  final String equipmentStatus;
  final String missionReliability;
  final String? notesRemarks;
  final List<PlatformFile> photos;
  final PlatformFile? issueVoucher;
}

class GunLogItem {
  const GunLogItem({
    required this.id,
    required this.gunType,
    required this.regdNo,
    this.horizontalWear = '',
    this.verticalWear = '',
    required this.dateOfInduction,
    required this.unit,
    required this.systemName,
    required this.parts,
    required this.mttr,
    required this.efc,
    required this.quarterOfLife,
    required this.lastStripInspection,
    required this.nextStripInspectionDueDate,
    required this.dateIn,
    required this.dateOut,
    required this.equipmentStatus,
    required this.missionReliability,
    required this.photos,
    required this.issueVoucher,
    required this.issueVoucherUrl,
    required this.issueVoucherDownloadUrl,
    required this.notesRemarks,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String gunType;
  final String regdNo;
  final String horizontalWear;
  final String verticalWear;
  final String dateOfInduction;
  final String unit;
  final String systemName;
  final String parts;
  final String mttr;
  final String efc;
  final String quarterOfLife;
  final String lastStripInspection;
  final String nextStripInspectionDueDate;
  final String dateIn;
  final String dateOut;
  final String equipmentStatus;
  final String missionReliability;
  final List<String> photos;
  final String? issueVoucher;
  final String? issueVoucherUrl;
  final String? issueVoucherDownloadUrl;
  final String? notesRemarks;
  final int? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory GunLogItem.fromJson(Map<String, dynamic> json) {
    return GunLogItem(
      id: (json['id'] as num).toInt(),
      gunType: json['gunType'] as String? ?? '',
      regdNo: json['regdNo'] as String? ?? '',
      horizontalWear: json['horizontalWear'] as String? ?? '',
      verticalWear: json['verticalWear'] as String? ?? '',
      dateOfInduction: json['dateOfInduction'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      systemName: json['systemName'] as String? ?? '',
      parts: json['parts'] as String? ?? '',
      mttr: json['mttr'] as String? ?? '',
      efc: json['efc'] as String? ?? '',
      quarterOfLife: json['quarterOfLife'] as String? ?? '',
      lastStripInspection: json['lastStripInspection'] as String? ?? '',
      nextStripInspectionDueDate: json['nextStripInspectionDueDate'] as String? ?? '',
      dateIn: json['dateIn'] as String? ?? '',
      dateOut: json['dateOut'] as String? ?? '',
      equipmentStatus: json['equipmentStatus'] as String? ?? '',
      missionReliability: json['missionReliability'] as String? ?? '',
      photos: parsePhotosFromJson(json['photos']),
      issueVoucher: json['issueVoucher'] as String?,
      issueVoucherUrl: json['issueVoucherUrl'] as String?,
      issueVoucherDownloadUrl: json['issueVoucherDownloadUrl'] as String?,
      notesRemarks: json['notesRemarks'] as String?,
      createdBy: (json['createdBy'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

class GunLogsResult {
  const GunLogsResult({
    required this.gunLogs,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<GunLogItem> gunLogs;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory GunLogsResult.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final pagination = data['pagination'] as Map<String, dynamic>? ?? const {};

    return GunLogsResult(
      gunLogs: (data['gunLogs'] as List? ?? [])
          .whereType<Map>()
          .map((item) => GunLogItem.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      page: (pagination['page'] as num?)?.toInt() ?? 1,
      limit: (pagination['limit'] as num?)?.toInt() ?? 10,
      total: (pagination['total'] as num?)?.toInt() ?? 0,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
