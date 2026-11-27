import '../../features/shared/models/alert_item.dart';
import 'local_catalog.dart';

class EquipmentSnapshot {
  const EquipmentSnapshot({
    required this.category,
    required this.name,
    required this.regdNo,
    required this.equipmentStatus,
    required this.missionReliability,
    required this.payload,
    this.dateOfIssue,
    this.kmIn,
    this.lastServiceDate,
    this.nextServiceDueDate,
    this.lastServiceKm,
    this.systemName,
    this.partsUsed,
    this.makeAndType,
    this.unit,
    this.quarterOfLife,
    this.lastStripInspection,
    this.nextStripInspectionDueDate,
    this.mtbf,
    this.mttr,
    this.mkbf,
    this.hoursRun,
  });

  final String category;
  final String name;
  final String regdNo;
  final String equipmentStatus;
  final String missionReliability;
  final Map<String, dynamic> payload;
  final String? dateOfIssue;
  final int? kmIn;
  final String? lastServiceDate;
  final String? nextServiceDueDate;
  final int? lastServiceKm;
  final String? systemName;
  final String? partsUsed;
  final String? makeAndType;
  final String? unit;
  final String? quarterOfLife;
  final String? lastStripInspection;
  final String? nextStripInspectionDueDate;
  final String? mtbf;
  final String? mttr;
  final String? mkbf;
  final String? hoursRun;

  LocalCategory get catalog => LocalCatalog.byApi(category);

  String get missionCode => normalizeMission(missionReliability);

  DateTime? get inductionDate =>
      LocalCatalog.parseDate(dateOfIssue) ??
      LocalCatalog.parseDate(LocalCatalog.asString(payload['dateOfInduction']));

  int? get inductionYear => inductionDate?.year;

  int get vintageYears {
    final date = inductionDate;
    if (date == null) return 0;
    final now = DateTime.now();
    var years = now.year - date.year;
    final anniversary = DateTime(now.year, date.month, date.day);
    if (now.isBefore(anniversary)) years -= 1;
    return years;
  }

  bool get isClassV {
    if (equipmentStatus.toUpperCase().contains('CLASS-V') ||
        equipmentStatus.toUpperCase().contains('CLASS V')) {
      return true;
    }
    return vintageYears >= LocalCatalog.vintageDiscardYears;
  }

  bool get isBer => equipmentStatus.toUpperCase().contains('BER');

  bool get isFailure {
    final mission = missionCode;
    final status = equipmentStatus.toUpperCase();
    return mission == 'PMC' ||
        mission == 'NMC' ||
        status.contains('UNDER REPAIR') ||
        status.contains('BER') ||
        status.contains('NMC');
  }

  ServiceDueResult? serviceDue({DateTime? now}) {
    final today = now ?? DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final lastService = LocalCatalog.parseDate(lastServiceDate) ??
        LocalCatalog.parseDate(lastStripInspection) ??
        LocalCatalog.parseDate(LocalCatalog.asString(payload['dateOut']));
    final nextDue = LocalCatalog.parseDate(nextServiceDueDate);

    if (category == 'B_VEH' && kmIn != null) {
      final baseline = lastServiceKm ?? 0;
      if (kmIn! - baseline >= LocalCatalog.serviceIntervalKm) {
        return ServiceDueResult(
          dueReason: 'KM_DUE',
          dueReasonLabel:
              'KM run reached ${LocalCatalog.serviceIntervalKm} km service interval',
          lastServiceDate: lastService == null ? null : LocalCatalog.formatDate(lastService),
          nextServiceDueDate: nextDue == null ? null : LocalCatalog.formatDate(nextDue),
        );
      }
    }

    if (nextDue != null && !nextDue.isAfter(todayDate)) {
      return ServiceDueResult(
        dueReason: 'SERVICE_DATE_DUE',
        dueReasonLabel: 'Next service due date reached',
        lastServiceDate: lastService == null ? null : LocalCatalog.formatDate(lastService),
        nextServiceDueDate: LocalCatalog.formatDate(nextDue),
      );
    }

    if (lastService != null) {
      final dueOn = LocalCatalog.addMonths(
        lastService,
        LocalCatalog.serviceIntervalMonths,
      );
      if (!dueOn.isAfter(todayDate)) {
        return ServiceDueResult(
          dueReason: 'SERVICE_OVERDUE',
          dueReasonLabel:
              'Last service over ${LocalCatalog.serviceIntervalMonths} months',
          lastServiceDate: LocalCatalog.formatDate(lastService),
          nextServiceDueDate: LocalCatalog.formatDate(dueOn),
        );
      }
    }

    return null;
  }
}

class ServiceDueResult {
  const ServiceDueResult({
    required this.dueReason,
    required this.dueReasonLabel,
    this.lastServiceDate,
    this.nextServiceDueDate,
  });

  final String dueReason;
  final String dueReasonLabel;
  final String? lastServiceDate;
  final String? nextServiceDueDate;
}

class LocalRules {
  LocalRules._();

  static String normalizeMission(String? value) {
    final text = (value ?? '').toUpperCase();
    if (text.contains('NMC') || text.contains('NON MISSION')) return 'NMC';
    if (text.contains('PMC') || text.contains('PARTIAL')) return 'PMC';
    if (text.contains('FMC') || text.contains('FULLY')) return 'FMC';
    return '';
  }

  static List<String> splitParts(String? value) {
    if (value == null || value.trim().isEmpty) return const [];
    return value
        .split(RegExp(r'[,;/]'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  static List<AlertItem> alertsFromEquipment(List<EquipmentSnapshot> equipment) {
    final alerts = <AlertItem>[];
    var index = 1;

    for (final item in equipment) {
      final due = item.serviceDue();
      if (due != null) {
        alerts.add(
          AlertItem(
            id: '${index++}',
            title: 'Service Due — ${item.name}',
            message: '${item.regdNo}: ${due.dueReasonLabel}.',
            type: AlertType.maintenance,
            priority: AlertPriority.high,
            time: due.nextServiceDueDate ?? 'Due now',
            isRead: false,
            equipmentLabel: item.catalog.label,
          ),
        );
      }

      if (item.missionCode == 'NMC') {
        alerts.add(
          AlertItem(
            id: '${index++}',
            title: 'NMC Status — ${item.name}',
            message: '${item.regdNo} is Non Mission Capable. Immediate action required.',
            type: AlertType.mission,
            priority: AlertPriority.high,
            time: 'Current',
            isRead: false,
            equipmentLabel: item.catalog.label,
          ),
        );
      }

      if (item.isClassV) {
        alerts.add(
          AlertItem(
            id: '${index++}',
            title: 'Class-V / Discard Due — ${item.name}',
            message:
                '${item.regdNo} is ${item.vintageYears} yrs old and due for discard (Class-V).',
            type: AlertType.critical,
            priority: AlertPriority.high,
            time: '${item.vintageYears} yrs',
            isRead: false,
            equipmentLabel: item.catalog.label,
          ),
        );
      }
    }

    return alerts;
  }
}

String normalizeMission(String? value) => LocalRules.normalizeMission(value);
