import 'package:file_picker/file_picker.dart';

import '../utils/log_field_parser.dart';
import '../utils/log_photo_parser.dart';

class OptoLogRequest {
  const OptoLogRequest({
    required this.registrationNo,
    required this.nomenclature,
    required this.grantType,
    required this.dateOfIssue,
    required this.defect,
    required this.partsUsed,
    required this.ttr,
    required this.dateIn,
    required this.dateOut,
    required this.equipmentStatus,
    required this.missionReliability,
    this.notesRemarks,
    this.photos = const [],
    this.issueVoucher,
  });

  final String registrationNo;
  final String nomenclature;
  final String grantType;
  final DateTime dateOfIssue;
  final String defect;
  final String partsUsed;
  final String ttr;
  final DateTime dateIn;
  final DateTime dateOut;
  final String equipmentStatus;
  final String missionReliability;
  final String? notesRemarks;
  final List<PlatformFile> photos;
  final PlatformFile? issueVoucher;
}

class OptoLogItem {
  const OptoLogItem({
    required this.id,
    required this.registrationNo,
    required this.nomenclature,
    required this.grantType,
    required this.dateOfIssue,
    required this.defect,
    required this.partsUsed,
    required this.ttr,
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
  final String registrationNo;
  final String nomenclature;
  final String grantType;
  final String dateOfIssue;
  final String defect;
  final String partsUsed;
  final String ttr;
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

  factory OptoLogItem.fromJson(Map<String, dynamic> json) {
    return OptoLogItem(
      id: (json['id'] as num).toInt(),
      registrationNo: json['registrationNo'] as String? ?? '',
      nomenclature: json['nomenclature'] as String? ?? '',
      grantType: json['grantType'] as String? ?? '',
      dateOfIssue: json['dateOfIssue'] as String? ?? '',
      defect: parseStringOrStringListFromJson(json['defect']),
      partsUsed: parseStringOrStringListFromJson(json['partsUsed']),
      ttr: json['ttr'] as String? ?? '',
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

class OptoLogsResult {
  const OptoLogsResult({
    required this.optoLogs,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<OptoLogItem> optoLogs;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory OptoLogsResult.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final pagination = data['pagination'] as Map<String, dynamic>? ?? const {};

    return OptoLogsResult(
      optoLogs: (data['optoLogs'] as List? ?? [])
          .whereType<Map>()
          .map((item) => OptoLogItem.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      page: (pagination['page'] as num?)?.toInt() ?? 1,
      limit: (pagination['limit'] as num?)?.toInt() ?? 10,
      total: (pagination['total'] as num?)?.toInt() ?? 0,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
