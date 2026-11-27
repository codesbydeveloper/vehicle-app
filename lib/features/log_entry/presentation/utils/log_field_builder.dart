import '../../data/models/ee_mech_log_models.dart';
import '../../data/models/gun_log_models.dart';
import '../../data/models/nsc_log_models.dart';
import '../../data/models/opto_log_models.dart';
import '../../data/models/small_arms_log_models.dart';
import '../../data/models/tcm_log_models.dart';
import '../../data/models/vehicle_log_models.dart';

class LogField {
  const LogField(this.label, this.value);

  final String label;
  final String value;
}

String _text(String? value) => value == null || value.isEmpty ? '—' : value;

List<LogField> buildVehicleLogFields(VehicleLogItem item) => [
  LogField('Vehicle', item.vehicle),
  LogField('Make & Type', item.makeAndType),
  LogField('BA Vehicle Number', item.baVehicleNumber),
  LogField('Engine No.', item.engineNo),
  LogField('Chassis No.', item.chassisNo),
  LogField('Rotary Pump No.', item.rotaryPumpNo),
  LogField('Date of Issue', item.dateOfIssue),
  LogField('KM In', item.kmIn.toString()),
  LogField('MKBF', item.mkbf),
  LogField('System', item.systemName),
  LogField('Parts Used', item.partsUsed),
  LogField('Date In', item.dateIn),
  LogField('Date Out', item.dateOut),
  LogField('Next Service Due', _text(item.nextServiceDueDate)),
  LogField('Equipment Status', item.equipmentStatus),
  LogField('Mission Reliability', item.missionReliability),
  LogField('Notes/Remarks', _text(item.notesRemarks)),
];

List<LogField> buildEeMechLogFields(EeMechLogItem item) => [
  LogField('Nomenclature', item.nomenclature),
  LogField('Regd No', item.regdNo),
  LogField('Engine No.', item.engineNo),
  LogField('Rotary Pump No.', item.rotaryPumpNo),
  LogField('Grant', item.grantType),
  LogField('Date of Issue', item.dateOfIssue),
  LogField('System', item.systemName),
  LogField('Parts Used', item.partsUsed),
  LogField('MTBF', item.mtbf),
  LogField('Date In', item.dateIn),
  LogField('Date Out', item.dateOut),
  LogField('TTR', item.ttr),
  LogField('Hours Run', item.hoursRun),
  LogField('Last Service Date', item.lastServiceDate),
  LogField('Next Service Due', _text(item.nextServiceDueDate)),
  LogField('Equipment Status', item.equipmentStatus),
  LogField('Mission Reliability', item.missionReliability),
  LogField('Notes/Remarks', _text(item.notesRemarks)),
];

List<LogField> buildTcmLogFields(TcmLogItem item) => [
  LogField('Nomenclature', item.nomenclature),
  LogField('Regd No', item.regdNo),
  LogField('Grant', item.grantType),
  LogField('Date of Issue', item.dateOfIssue),
  LogField('Defect', item.defect),
  LogField('Parts Used', item.partsUsed),
  LogField('TTR', item.ttr),
  LogField('Date In', item.dateIn),
  LogField('Date Out', item.dateOut),
  LogField('Equipment Status', item.equipmentStatus),
  LogField('Mission Reliability', item.missionReliability),
  LogField('Notes/Remarks', _text(item.notesRemarks)),
];

List<LogField> buildOptoLogFields(OptoLogItem item) => [
  LogField('Registration No.', item.registrationNo),
  LogField('Nomenclature', item.nomenclature),
  LogField('Grant', item.grantType),
  LogField('Date of Issue', item.dateOfIssue),
  LogField('Defect', item.defect),
  LogField('Parts Used', item.partsUsed),
  LogField('TTR', item.ttr),
  LogField('Date In', item.dateIn),
  LogField('Date Out', item.dateOut),
  LogField('Equipment Status', item.equipmentStatus),
  LogField('Mission Reliability', item.missionReliability),
  LogField('Notes/Remarks', _text(item.notesRemarks)),
];

List<LogField> buildNscLogFields(NscLogItem item) => [
  LogField('Nomenclature', item.nomenclature),
  LogField('Regd No', item.regdNo),
  LogField('Grant', item.grantType),
  LogField('Date of Issue', item.dateOfIssue),
  LogField('Defect', item.defect),
  LogField('Parts Used', item.partsUsed),
  LogField('TTR', item.ttr),
  LogField('Date In', item.dateIn),
  LogField('Date Out', item.dateOut),
  LogField('Equipment Status', item.equipmentStatus),
  LogField('Mission Reliability', item.missionReliability),
  LogField('Notes/Remarks', _text(item.notesRemarks)),
];

List<LogField> buildSmallArmsLogFields(SmallArmsLogItem item) => [
  LogField('Registration No.', item.registrationNo),
  LogField('Nomenclature', item.nomenclature),
  LogField('Store', item.store),
  LogField('WE Sector', item.weSector),
  LogField('Date of Issue', item.dateOfIssue),
  LogField('Defect', item.defect),
  LogField('Parts Used', item.partsUsed),
  LogField('Date In', item.dateIn),
  LogField('Date Out', item.dateOut),
  LogField('Equipment Status', item.equipmentStatus),
  LogField('Mission Reliability', item.missionReliability),
  LogField('Notes/Remarks', _text(item.notesRemarks)),
];

List<LogField> buildGunLogFields(GunLogItem item) => [
  LogField('Gun Type', item.gunType),
  LogField('Regd No', item.regdNo),
  LogField('Horizontal Wear', item.horizontalWear),
  LogField('Vertical Wear', item.verticalWear),
  LogField('Date of Induction', item.dateOfInduction),
  LogField('Unit', item.unit),
  LogField('System', item.systemName),
  LogField('Parts', item.parts),
  LogField('MTTR', item.mttr),
  LogField('EFC', item.efc),
  LogField('Quarter of Life', item.quarterOfLife),
  LogField('Last Strip Inspection', item.lastStripInspection),
  LogField('Next Strip Inspection Due', item.nextStripInspectionDueDate),
  LogField('Date In', item.dateIn),
  LogField('Date Out', item.dateOut),
  LogField('Equipment Status', item.equipmentStatus),
  LogField('Mission Reliability', item.missionReliability),
  LogField('Notes/Remarks', _text(item.notesRemarks)),
];
