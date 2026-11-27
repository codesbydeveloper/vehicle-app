import 'package:file_picker/file_picker.dart';

import '../utils/log_photo_parser.dart';

class EeMechLogRequest {
  const EeMechLogRequest({
    required this.nomenclature,
    required this.regdNo,
    required this.engineNo,
    required this.rotaryPumpNo,
    required this.grantType,
    required this.dateOfIssue,
    required this.systemName,
    required this.partsUsed,
    required this.mtbf,
    required this.dateIn,
    required this.dateOut,
    required this.ttr,
    required this.hoursRun,
    required this.lastServiceDate,
    required this.equipmentStatus,
    required this.missionReliability,
    this.notesRemarks,
    this.photos = const [],
    this.issueVoucher,
  });

  final String nomenclature;
  final String regdNo;
  final String engineNo;
  final String rotaryPumpNo;
  final String grantType;
  final DateTime dateOfIssue;
  final String systemName;
  final String partsUsed;
  final String mtbf;
  final DateTime dateIn;
  final DateTime dateOut;
  final String ttr;
  final String hoursRun;
  final DateTime lastServiceDate;
  final String equipmentStatus;
  final String missionReliability;
  final String? notesRemarks;
  final List<PlatformFile> photos;
  final PlatformFile? issueVoucher;
}

class EeMechLogItem {
  const EeMechLogItem({
    required this.id,
    required this.nomenclature,
    required this.regdNo,
    required this.engineNo,
    required this.rotaryPumpNo,
    required this.grantType,
    required this.dateOfIssue,
    required this.systemName,
    required this.partsUsed,
    required this.mtbf,
    required this.dateIn,
    required this.dateOut,
    required this.ttr,
    required this.hoursRun,
    required this.lastServiceDate,
    required this.nextServiceDueDate,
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
  final String nomenclature;
  final String regdNo;
  final String engineNo;
  final String rotaryPumpNo;
  final String grantType;
  final String dateOfIssue;
  final String systemName;
  final String partsUsed;
  final String mtbf;
  final String dateIn;
  final String dateOut;
  final String ttr;
  final String hoursRun;
  final String lastServiceDate;
  final String? nextServiceDueDate;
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

  factory EeMechLogItem.fromJson(Map<String, dynamic> json) {
    return EeMechLogItem(
      id: (json['id'] as num).toInt(),
      nomenclature: json['nomenclature'] as String? ?? '',
      regdNo: json['regdNo'] as String? ?? '',
      engineNo: json['engineNo'] as String? ?? '',
      rotaryPumpNo: json['rotaryPumpNo'] as String? ?? '',
      grantType: json['grantType'] as String? ?? '',
      dateOfIssue: json['dateOfIssue'] as String? ?? '',
      systemName: json['systemName'] as String? ?? '',
      partsUsed: json['partsUsed'] as String? ?? '',
      mtbf: json['mtbf'] as String? ?? '',
      dateIn: json['dateIn'] as String? ?? '',
      dateOut: json['dateOut'] as String? ?? '',
      ttr: json['ttr'] as String? ?? '',
      hoursRun: json['hoursRun'] as String? ?? '',
      lastServiceDate: json['lastServiceDate'] as String? ?? '',
      nextServiceDueDate: json['nextServiceDueDate'] as String?,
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

class EeMechLogsResult {
  const EeMechLogsResult({
    required this.eeMechLogs,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<EeMechLogItem> eeMechLogs;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory EeMechLogsResult.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final pagination = data['pagination'] as Map<String, dynamic>? ?? const {};

    return EeMechLogsResult(
      eeMechLogs: (data['eeMechLogs'] as List? ?? [])
          .whereType<Map>()
          .map((item) => EeMechLogItem.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      page: (pagination['page'] as num?)?.toInt() ?? 1,
      limit: (pagination['limit'] as num?)?.toInt() ?? 10,
      total: (pagination['total'] as num?)?.toInt() ?? 0,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
