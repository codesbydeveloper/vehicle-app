import 'package:file_picker/file_picker.dart';

import '../utils/log_photo_parser.dart';

class VehicleLogRequest {
  const VehicleLogRequest({
    required this.vehicle,
    required this.makeAndType,
    required this.baVehicleNumber,
    required this.engineNo,
    required this.chassisNo,
    required this.rotaryPumpNo,
    required this.dateOfIssue,
    required this.kmIn,
    required this.mkbf,
    required this.systemName,
    required this.partsUsed,
    required this.dateIn,
    required this.dateOut,
    required this.equipmentStatus,
    required this.missionReliability,
    this.notesRemarks,
    this.photos = const [],
    this.issueVoucher,
  });

  final String vehicle;
  final String makeAndType;
  final String baVehicleNumber;
  final String engineNo;
  final String chassisNo;
  final String rotaryPumpNo;
  final DateTime dateOfIssue;
  final int kmIn;
  final String mkbf;
  final String systemName;
  final String partsUsed;
  final DateTime dateIn;
  final DateTime dateOut;
  final String equipmentStatus;
  final String missionReliability;
  final String? notesRemarks;
  final List<PlatformFile> photos;
  final PlatformFile? issueVoucher;
}

class VehicleLogItem {
  const VehicleLogItem({
    required this.id,
    required this.vehicle,
    required this.makeAndType,
    required this.baVehicleNumber,
    required this.engineNo,
    required this.chassisNo,
    required this.rotaryPumpNo,
    required this.dateOfIssue,
    required this.kmIn,
    required this.mkbf,
    required this.systemName,
    required this.partsUsed,
    required this.dateIn,
    required this.dateOut,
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
  final String vehicle;
  final String makeAndType;
  final String baVehicleNumber;
  final String engineNo;
  final String chassisNo;
  final String rotaryPumpNo;
  final String dateOfIssue;
  final int kmIn;
  final String mkbf;
  final String systemName;
  final String partsUsed;
  final String dateIn;
  final String dateOut;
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

  factory VehicleLogItem.fromJson(Map<String, dynamic> json) {
    return VehicleLogItem(
      id: (json['id'] as num).toInt(),
      vehicle: json['vehicle'] as String? ?? '',
      makeAndType: json['makeAndType'] as String? ?? '',
      baVehicleNumber: json['baVehicleNumber'] as String? ?? '',
      engineNo: json['engineNo'] as String? ?? '',
      chassisNo: json['chassisNo'] as String? ?? '',
      rotaryPumpNo: json['rotaryPumpNo'] as String? ?? '',
      dateOfIssue: json['dateOfIssue'] as String? ?? '',
      kmIn: (json['kmIn'] as num?)?.toInt() ?? 0,
      mkbf: json['mkbf']?.toString() ?? '',
      systemName: json['systemName'] as String? ?? '',
      partsUsed: json['partsUsed'] as String? ?? '',
      dateIn: json['dateIn'] as String? ?? '',
      dateOut: json['dateOut'] as String? ?? '',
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

class VehicleLogsResult {
  const VehicleLogsResult({
    required this.vehicleLogs,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<VehicleLogItem> vehicleLogs;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory VehicleLogsResult.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final pagination = data['pagination'] as Map<String, dynamic>? ?? const {};

    return VehicleLogsResult(
      vehicleLogs: (data['vehicleLogs'] as List? ?? [])
          .whereType<Map>()
          .map((item) => VehicleLogItem.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      page: (pagination['page'] as num?)?.toInt() ?? 1,
      limit: (pagination['limit'] as num?)?.toInt() ?? 10,
      total: (pagination['total'] as num?)?.toInt() ?? 0,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
