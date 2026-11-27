import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/data/dummy_data.dart';
import '../../data/models/equipment_search_models.dart';
import '../../data/repositories/equipment_search_repository.dart';
import '../models/log_category.dart';
import 'log_form_helpers.dart';

extension LogCategoryEquipmentSearch on LogCategory {
  String get equipmentSearchCategory {
    return switch (this) {
      LogCategory.vehicle => 'Vehicle',
      LogCategory.eeMech => 'EE_Mech',
      LogCategory.tcm => 'TCM',
      LogCategory.opto => 'OPTO',
      LogCategory.nsc => 'NSC',
      LogCategory.smallArms => 'Small_Arms',
      LogCategory.gun => 'Gun',
    };
  }

  String get equipmentRegdLabel {
    return switch (this) {
      LogCategory.vehicle => 'BA No.',
      LogCategory.smallArms => 'Registration No.',
      LogCategory.opto => 'Registration No.',
      _ => 'Regd No.',
    };
  }
}

String? matchDropdownOption(String? value, List<String> options) {
  if (value == null || value.isEmpty) return null;

  for (final option in options) {
    if (option.toLowerCase() == value.toLowerCase()) {
      return option;
    }
  }

  for (final option in options) {
    if (option.toLowerCase().contains(value.toLowerCase()) ||
        value.toLowerCase().contains(option.toLowerCase())) {
      return option;
    }
  }

  return value;
}

String? matchVehicleOption(String? value) {
  return matchDropdownOption(value, DummyData.vehicleOptions);
}

String formatEquipmentVisitSummary(EquipmentVisit visit) {
  final parts = <String>[
    if (visit.dateIn != null && visit.dateIn!.isNotEmpty) 'In: ${visit.dateIn}',
    if (visit.systemName != null && visit.systemName!.isNotEmpty) visit.systemName!,
    if (visit.partsUsed != null && visit.partsUsed!.isNotEmpty) visit.partsUsed!,
    if (visit.defect != null && visit.defect!.isNotEmpty) visit.defect!,
  ];
  final label = visit.equipmentName.isNotEmpty
      ? visit.equipmentName
      : visit.regdNo;
  return parts.isEmpty ? label : parts.join(' • ');
}

class EquipmentPrefillData {
  const EquipmentPrefillData({
    required this.regdNo,
    this.equipmentName,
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
    this.missionReliability,
    this.equipmentStatus,
    this.lastServiceDate,
    this.lastStripInspection,
    this.nextStripInspectionDueDate,
    this.horizontalWear,
    this.verticalWear,
    this.efc,
    this.quarterOfLife,
    this.store,
    this.weSector,
    this.notesRemarks,
  });

  final String regdNo;
  final String? equipmentName;
  final String? makeAndType;
  final String? engineNo;
  final String? chassisNo;
  final String? rotaryPumpNo;
  final String? unit;
  final String? grantType;
  final DateTime? dateOfIssue;
  final int? kmIn;
  final String? mkbf;
  final String? mtbf;
  final String? mttr;
  final String? hoursRun;
  final String? systemName;
  final String? partsUsed;
  final String? defect;
  final String? ttr;
  final String? missionReliability;
  final String? equipmentStatus;
  final DateTime? lastServiceDate;
  final DateTime? lastStripInspection;
  final DateTime? nextStripInspectionDueDate;
  final String? horizontalWear;
  final String? verticalWear;
  final String? efc;
  final String? quarterOfLife;
  final String? store;
  final String? weSector;
  final String? notesRemarks;

  static EquipmentPrefillData? fromResult(EquipmentSearchResult result) {
    final equipment = result.equipment;
    if (equipment == null) return null;

    final lastVisit = result.lastVisit;

    return EquipmentPrefillData(
      regdNo: equipment.regdNo,
      equipmentName: equipment.equipmentName,
      makeAndType: equipment.makeAndType ?? lastVisit?.makeAndType,
      engineNo: equipment.engineNo ?? lastVisit?.engineNo,
      chassisNo: equipment.chassisNo ?? lastVisit?.chassisNo,
      rotaryPumpNo: lastVisit?.rotaryPumpNo,
      unit: equipment.unit ?? lastVisit?.unit,
      grantType: lastVisit?.grantType,
      dateOfIssue: _parseDate(equipment.dateOfIssue ?? lastVisit?.dateOfIssue),
      kmIn: lastVisit?.kmIn,
      mkbf: lastVisit?.mkbf,
      mtbf: lastVisit?.mtbf,
      mttr: lastVisit?.mttr,
      hoursRun: lastVisit?.hoursRun,
      systemName: lastVisit?.systemName,
      partsUsed: lastVisit?.partsUsed,
      defect: lastVisit?.defect,
      ttr: lastVisit?.ttr,
      missionReliability: lastVisit?.missionReliability,
      equipmentStatus: lastVisit?.equipmentStatus,
      lastServiceDate: _parseDate(lastVisit?.lastServiceDate),
      lastStripInspection: _parseDate(lastVisit?.lastStripInspection),
      nextStripInspectionDueDate: _parseDate(lastVisit?.nextStripInspectionDueDate),
      horizontalWear: lastVisit?.horizontalWear,
      verticalWear: lastVisit?.verticalWear,
      efc: lastVisit?.efc,
      quarterOfLife: lastVisit?.quarterOfLife,
      store: lastVisit?.store,
      weSector: lastVisit?.weSector,
      notesRemarks: equipment.notesRemarks ?? lastVisit?.notesRemarks,
    );
  }

  static DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    return parseApiDate(value);
  }
}

String? matchVehicleSystemOption(String? value) {
  return matchDropdownOption(value, DummyData.vehicleSystemOptions);
}

String? matchVehicleStatusOption(String? value) {
  return matchDropdownOption(value, DummyData.vehStatusOptions);
}

String? matchEeMechSystemOption(String? value) {
  return matchDropdownOption(value, DummyData.eeMechSystemOptions);
}

String? matchEquipmentStatusOption(String? value) {
  return matchDropdownOption(value, DummyData.eqptStatusOptions);
}

String? matchGrantOption(String? value, List<String> options) {
  return matchDropdownOption(value, options);
}

String? matchGunTypeOption(String? value) {
  return matchDropdownOption(value, DummyData.gunTypeOptions);
}

String? matchSmallArmsNomenclature(String? value) {
  return matchDropdownOption(value, DummyData.smallArmsNomenclatureOptions);
}

int? previousKmInFromSearch(
  EquipmentSearchResult result, {
  int? currentLogId,
}) {
  final visits = result.visits
      .where((visit) => currentLogId == null || visit.logId != currentLogId)
      .where((visit) => visit.kmIn != null)
      .toList()
    ..sort((a, b) => b.visitNo.compareTo(a.visitNo));

  if (visits.isNotEmpty) return visits.first.kmIn;

  final lastVisit = result.lastVisit;
  if (lastVisit == null || lastVisit.kmIn == null) return null;
  if (currentLogId != null && lastVisit.logId == currentLogId) return null;
  return lastVisit.kmIn;
}

Future<void> prefillEquipmentIfNeeded({
  required WidgetRef ref,
  required LogCategory category,
  required String? regdNo,
  required void Function(EquipmentSearchResult result) onFound,
}) async {
  final query = regdNo?.trim() ?? '';
  if (query.isEmpty) return;

  try {
    final result = await ref.read(equipmentSearchRepositoryProvider).search(
          category: category.equipmentSearchCategory,
          regdNo: query,
        );
    if (result.found && result.equipment != null) {
      onFound(result);
    }
  } catch (_) {
    // Prefill is optional; the form can still be filled manually.
  }
}
