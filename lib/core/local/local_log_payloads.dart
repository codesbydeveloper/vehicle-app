import 'package:file_picker/file_picker.dart';

import '../../features/log_entry/data/models/ee_mech_log_models.dart';
import '../../features/log_entry/data/models/gun_log_models.dart';
import '../../features/log_entry/data/models/nsc_log_models.dart';
import '../../features/log_entry/data/models/opto_log_models.dart';
import '../../features/log_entry/data/models/small_arms_log_models.dart';
import '../../features/log_entry/data/models/tcm_log_models.dart';
import '../../features/log_entry/data/models/vehicle_log_models.dart';
import 'local_catalog.dart';
import 'local_file_store.dart';

class LocalAttachments {
  const LocalAttachments({
    required this.photos,
    this.issueVoucher,
    this.issueVoucherUrl,
  });

  final List<String> photos;
  final String? issueVoucher;
  final String? issueVoucherUrl;
}

class LocalLogPayloads {
  LocalLogPayloads._();

  static Future<LocalAttachments> saveAttachments({
    required List<PlatformFile> photos,
    PlatformFile? issueVoucher,
    List<String> existingPhotos = const [],
    String? existingVoucher,
    String? existingVoucherUrl,
  }) async {
    final savedPhotos = await LocalFileStore.copyPhotos(photos);
    final voucherPath = await LocalFileStore.copyIssueVoucher(issueVoucher);
    return LocalAttachments(
      photos: savedPhotos.isEmpty ? existingPhotos : savedPhotos,
      issueVoucher: voucherPath == null
          ? existingVoucher
          : LocalFileStore.fileNameFromPath(voucherPath),
      issueVoucherUrl: voucherPath ?? existingVoucherUrl,
    );
  }

  static Map<String, dynamic> vehicle(
    VehicleLogRequest request,
    LocalAttachments files, {
    int? createdBy,
  }) {
    final nextDue = LocalCatalog.nextServiceDueDate(request.dateOut);
    return {
      'vehicle': request.vehicle,
      'makeAndType': request.makeAndType,
      'baVehicleNumber': request.baVehicleNumber,
      'engineNo': request.engineNo,
      'chassisNo': request.chassisNo,
      'rotaryPumpNo': request.rotaryPumpNo,
      'dateOfIssue': LocalCatalog.formatDate(request.dateOfIssue),
      'kmIn': request.kmIn,
      'mkbf': request.mkbf,
      'systemName': request.systemName,
      'partsUsed': request.partsUsed,
      'dateIn': LocalCatalog.formatDate(request.dateIn),
      'dateOut': LocalCatalog.formatDate(request.dateOut),
      'lastServiceDate': LocalCatalog.formatDate(request.dateOut),
      'nextServiceDueDate': nextDue,
      'equipmentStatus': request.equipmentStatus,
      'missionReliability': request.missionReliability,
      'notesRemarks': request.notesRemarks,
      'photos': files.photos,
      'issueVoucher': files.issueVoucher,
      'issueVoucherUrl': files.issueVoucherUrl,
      'issueVoucherDownloadUrl': files.issueVoucherUrl,
      'createdBy': createdBy,
    };
  }

  static Map<String, dynamic> eeMech(
    EeMechLogRequest request,
    LocalAttachments files, {
    int? createdBy,
  }) {
    return {
      'nomenclature': request.nomenclature,
      'regdNo': request.regdNo,
      'engineNo': request.engineNo,
      'rotaryPumpNo': request.rotaryPumpNo,
      'grantType': request.grantType,
      'dateOfIssue': LocalCatalog.formatDate(request.dateOfIssue),
      'systemName': request.systemName,
      'partsUsed': request.partsUsed,
      'mtbf': request.mtbf,
      'dateIn': LocalCatalog.formatDate(request.dateIn),
      'dateOut': LocalCatalog.formatDate(request.dateOut),
      'ttr': request.ttr,
      'hoursRun': request.hoursRun,
      'lastServiceDate': LocalCatalog.formatDate(request.lastServiceDate),
      'nextServiceDueDate':
          LocalCatalog.nextServiceDueDate(request.lastServiceDate),
      'equipmentStatus': request.equipmentStatus,
      'missionReliability': request.missionReliability,
      'notesRemarks': request.notesRemarks,
      'photos': files.photos,
      'issueVoucher': files.issueVoucher,
      'issueVoucherUrl': files.issueVoucherUrl,
      'issueVoucherDownloadUrl': files.issueVoucherUrl,
      'createdBy': createdBy,
    };
  }

  static Map<String, dynamic> tcm(
    TcmLogRequest request,
    LocalAttachments files, {
    int? createdBy,
  }) {
    return {
      'nomenclature': request.nomenclature,
      'regdNo': request.regdNo,
      'grantType': request.grantType,
      'dateOfIssue': LocalCatalog.formatDate(request.dateOfIssue),
      'defect': request.defect,
      'partsUsed': request.partsUsed,
      'ttr': request.ttr,
      'dateIn': LocalCatalog.formatDate(request.dateIn),
      'dateOut': LocalCatalog.formatDate(request.dateOut),
      'lastServiceDate': LocalCatalog.formatDate(request.dateOut),
      'nextServiceDueDate': LocalCatalog.nextServiceDueDate(request.dateOut),
      'equipmentStatus': request.equipmentStatus,
      'missionReliability': request.missionReliability,
      'notesRemarks': request.notesRemarks,
      'photos': files.photos,
      'issueVoucher': files.issueVoucher,
      'issueVoucherUrl': files.issueVoucherUrl,
      'issueVoucherDownloadUrl': files.issueVoucherUrl,
      'createdBy': createdBy,
    };
  }

  static Map<String, dynamic> opto(
    OptoLogRequest request,
    LocalAttachments files, {
    int? createdBy,
  }) {
    return {
      'registrationNo': request.registrationNo,
      'nomenclature': request.nomenclature,
      'grantType': request.grantType,
      'dateOfIssue': LocalCatalog.formatDate(request.dateOfIssue),
      'defect': request.defect,
      'partsUsed': request.partsUsed,
      'ttr': request.ttr,
      'dateIn': LocalCatalog.formatDate(request.dateIn),
      'dateOut': LocalCatalog.formatDate(request.dateOut),
      'lastServiceDate': LocalCatalog.formatDate(request.dateOut),
      'nextServiceDueDate': LocalCatalog.nextServiceDueDate(request.dateOut),
      'equipmentStatus': request.equipmentStatus,
      'missionReliability': request.missionReliability,
      'notesRemarks': request.notesRemarks,
      'photos': files.photos,
      'issueVoucher': files.issueVoucher,
      'issueVoucherUrl': files.issueVoucherUrl,
      'issueVoucherDownloadUrl': files.issueVoucherUrl,
      'createdBy': createdBy,
    };
  }

  static Map<String, dynamic> nsc(
    NscLogRequest request,
    LocalAttachments files, {
    int? createdBy,
  }) {
    return {
      'nomenclature': request.nomenclature,
      'regdNo': request.regdNo,
      'grantType': request.grantType,
      'dateOfIssue': LocalCatalog.formatDate(request.dateOfIssue),
      'defect': request.defect,
      'partsUsed': request.partsUsed,
      'ttr': request.ttr,
      'dateIn': LocalCatalog.formatDate(request.dateIn),
      'dateOut': LocalCatalog.formatDate(request.dateOut),
      'lastServiceDate': LocalCatalog.formatDate(request.dateOut),
      'nextServiceDueDate': LocalCatalog.nextServiceDueDate(request.dateOut),
      'equipmentStatus': request.equipmentStatus,
      'missionReliability': request.missionReliability,
      'notesRemarks': request.notesRemarks,
      'photos': files.photos,
      'issueVoucher': files.issueVoucher,
      'issueVoucherUrl': files.issueVoucherUrl,
      'issueVoucherDownloadUrl': files.issueVoucherUrl,
      'createdBy': createdBy,
    };
  }

  static Map<String, dynamic> smallArms(
    SmallArmsLogRequest request,
    LocalAttachments files, {
    int? createdBy,
  }) {
    return {
      'registrationNo': request.registrationNo,
      'nomenclature': request.nomenclature,
      'store': request.store,
      'weSector': request.weSector,
      'dateOfIssue': LocalCatalog.formatDate(request.dateOfIssue),
      'defect': request.defect,
      'partsUsed': request.partsUsed,
      'dateIn': LocalCatalog.formatDate(request.dateIn),
      'dateOut': LocalCatalog.formatDate(request.dateOut),
      'lastServiceDate': LocalCatalog.formatDate(request.dateOut),
      'nextServiceDueDate': LocalCatalog.nextServiceDueDate(request.dateOut),
      'equipmentStatus': request.equipmentStatus,
      'missionReliability': request.missionReliability,
      'notesRemarks': request.notesRemarks,
      'photos': files.photos,
      'issueVoucher': files.issueVoucher,
      'issueVoucherUrl': files.issueVoucherUrl,
      'issueVoucherDownloadUrl': files.issueVoucherUrl,
      'createdBy': createdBy,
    };
  }

  static Map<String, dynamic> gun(
    GunLogRequest request,
    LocalAttachments files, {
    int? createdBy,
  }) {
    return {
      'gunType': request.gunType,
      'regdNo': request.regdNo,
      'horizontalWear': request.horizontalWear,
      'verticalWear': request.verticalWear,
      'dateOfInduction': LocalCatalog.formatDate(request.dateOfInduction),
      'dateOfIssue': LocalCatalog.formatDate(request.dateOfInduction),
      'unit': request.unit,
      'systemName': request.systemName,
      'parts': request.parts,
      'mttr': request.mttr,
      'efc': request.efc,
      'quarterOfLife': request.quarterOfLife,
      'lastStripInspection': LocalCatalog.formatDate(request.lastStripInspection),
      'nextStripInspectionDueDate':
          LocalCatalog.formatDate(request.nextStripInspectionDueDate),
      'lastServiceDate': LocalCatalog.formatDate(request.lastStripInspection),
      'nextServiceDueDate':
          LocalCatalog.nextServiceDueDate(request.lastStripInspection),
      'dateIn': LocalCatalog.formatDate(request.dateIn),
      'dateOut': LocalCatalog.formatDate(request.dateOut),
      'equipmentStatus': request.equipmentStatus,
      'missionReliability': request.missionReliability,
      'notesRemarks': request.notesRemarks,
      'photos': files.photos,
      'issueVoucher': files.issueVoucher,
      'issueVoucherUrl': files.issueVoucherUrl,
      'issueVoucherDownloadUrl': files.issueVoucherUrl,
      'createdBy': createdBy,
    };
  }
}
