import '../../../../core/local/local_catalog.dart';
import '../../../../core/local/local_log_store.dart';
import '../../../../core/local/local_rules.dart';
import '../models/analysis_filter_query.dart';
import '../models/fault_analysis_models.dart';
import '../models/maintenance_analysis_models.dart';
import '../models/mission_reliability_models.dart';
import '../models/spare_analysis_models.dart';
import '../models/vintage_analysis_models.dart';

class AnalysisLocalDataSource {
  const AnalysisLocalDataSource();

  Future<List<EquipmentSnapshot>> _equipment(AnalysisFilterQuery query) {
    return _filteredEquipment(
      category: query.categoryId,
      subCategory: query.subCategory,
      fromDate: query.fromDate,
      toDate: query.toDate,
    );
  }

  Future<List<EquipmentSnapshot>> _filteredEquipment({
    String? category,
    String? subCategory,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final apiCategory = category == null || category.isEmpty
        ? null
        : LocalCatalog.normalizeCategory(category);
    var equipment = await LocalLogStore.instance.latestEquipment(category: apiCategory);

    if (subCategory != null && subCategory.isNotEmpty) {
      final needle = subCategory.toLowerCase();
      equipment = equipment.where((item) {
        return item.name.toLowerCase().contains(needle) ||
            (item.makeAndType ?? '').toLowerCase().contains(needle);
      }).toList();
    }

    if (fromDate != null || toDate != null) {
      equipment = equipment.where((item) {
        final date = LocalCatalog.parseDate(
              LocalCatalog.asString(item.payload['dateOut']),
            ) ??
            LocalCatalog.parseDate(LocalCatalog.asString(item.payload['dateIn'])) ??
            item.inductionDate;
        if (date == null) return true;
        if (fromDate != null && date.isBefore(fromDate)) return false;
        if (toDate != null && date.isAfter(DateTime(toDate.year, toDate.month, toDate.day, 23, 59, 59))) {
          return false;
        }
        return true;
      }).toList();
    }

    return equipment;
  }

  Future<List<LocalLogRow>> _logsForCategory({
    required String category,
    String? subCategory,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    var logs = await LocalLogStore.instance.allLogs(category: category);
    if (subCategory != null && subCategory.isNotEmpty) {
      final needle = subCategory.toLowerCase();
      logs = logs.where((log) {
        return (log.name ?? '').toLowerCase().contains(needle) ||
            (log.makeAndType ?? '').toLowerCase().contains(needle);
      }).toList();
    }
    if (fromDate != null || toDate != null) {
      logs = logs.where((log) {
        final date = LocalCatalog.parseDate(log.dateOut) ??
            LocalCatalog.parseDate(log.dateIn) ??
            log.createdAt;
        if (fromDate != null && date.isBefore(fromDate)) return false;
        if (toDate != null &&
            date.isAfter(DateTime(toDate.year, toDate.month, toDate.day, 23, 59, 59))) {
          return false;
        }
        return true;
      }).toList();
    }
    return logs;
  }

  Future<MissionReliabilityReport> fetchMissionReliability(
    AnalysisFilterQuery query,
  ) async {
    final equipment = await _equipment(query);
    final fmc = equipment.where((item) => item.missionCode == 'FMC').length;
    final pmc = equipment.where((item) => item.missionCode == 'PMC').length;
    final nmc = equipment.where((item) => item.missionCode == 'NMC').length;
    final total = equipment.length;
    double pct(int count) => total == 0 ? 0 : (count / total) * 100;

    return MissionReliabilityReport(
      category: query.categoryId == null
          ? ''
          : LocalCatalog.normalizeCategory(query.categoryId!),
      subCategory: query.subCategory,
      fromDate: query.fromDate == null ? null : LocalCatalog.formatDate(query.fromDate!),
      toDate: query.toDate == null ? null : LocalCatalog.formatDate(query.toDate!),
      total: total,
      fmc: MissionReliabilityMetric(count: fmc, percentage: pct(fmc)),
      pmc: MissionReliabilityMetric(count: pmc, percentage: pct(pmc)),
      nmc: MissionReliabilityMetric(count: nmc, percentage: pct(nmc)),
      spareConsumption: _spareCounts(equipment),
    );
  }

  Future<FaultAnalysisReport> fetchFaultAnalysis(AnalysisFilterQuery query) async {
    final equipment = await _equipment(query);
    final failures = equipment.where((item) => item.isFailure).toList();
    final systemCounts = <String, int>{};
    for (final item in equipment) {
      final system = item.systemName?.trim();
      if (system == null || system.isEmpty) continue;
      systemCounts[system] = (systemCounts[system] ?? 0) + 1;
    }

    final mtbfValues = equipment
        .map((item) => double.tryParse(item.mtbf ?? ''))
        .whereType<double>()
        .toList();
    final mttrValues = equipment
        .map((item) => double.tryParse(item.mttr ?? ''))
        .whereType<double>()
        .toList();
    final days = query.fromDate != null && query.toDate != null
        ? query.toDate!.difference(query.fromDate!).inDays.abs() + 1
        : 0;

    return FaultAnalysisReport(
      category: query.categoryId == null
          ? ''
          : LocalCatalog.normalizeCategory(query.categoryId!),
      subCategory: query.subCategory,
      fromDate: query.fromDate == null ? null : LocalCatalog.formatDate(query.fromDate!),
      toDate: query.toDate == null ? null : LocalCatalog.formatDate(query.toDate!),
      equipmentHeld: equipment.length,
      equipmentFailure: failures.length,
      equipmentHeldLabel: 'Equipment held',
      equipmentFailureLabel: 'Equipment failure',
      systemFailures: systemCounts.entries
          .map((entry) => FaultAnalysisCountItem(name: entry.key, count: entry.value))
          .toList()
        ..sort((a, b) => b.count.compareTo(a.count)),
      sparePartsUtilization: _spareCounts(equipment)
          .map((item) => FaultAnalysisCountItem(name: item.name, count: item.count))
          .toList(),
      kpi: FaultAnalysisKpi(
        failOffRate: equipment.isNotEmpty && days > 0
            ? (failures.length / (equipment.length * days)) * 100
            : null,
        mtbf: mtbfValues.isEmpty
            ? null
            : mtbfValues.reduce((a, b) => a + b) / mtbfValues.length,
        mttr: mttrValues.isEmpty
            ? null
            : mttrValues.reduce((a, b) => a + b) / mttrValues.length,
      ),
    );
  }

  Future<SpareAnalysisReport> fetchSpareAnalysis(AnalysisFilterQuery query) async {
    final equipment = await _equipment(query);
    return SpareAnalysisReport(
      category: query.categoryId == null
          ? ''
          : LocalCatalog.normalizeCategory(query.categoryId!),
      subCategory: query.subCategory,
      fromDate: query.fromDate == null ? null : LocalCatalog.formatDate(query.fromDate!),
      toDate: query.toDate == null ? null : LocalCatalog.formatDate(query.toDate!),
      spareConsumption: _spareCounts(equipment),
    );
  }

  Future<VintageAnalysisReport> fetchVintageAnalysis(
    AnalysisFilterQuery query,
  ) async {
    final equipment = await _equipment(query);
    final yearCounts = <int, int>{};
    for (final item in equipment) {
      final year = item.inductionYear;
      if (year == null) continue;
      yearCounts[year] = (yearCounts[year] ?? 0) + 1;
    }

    final classV = equipment.where((item) => item.isClassV).toList();
    final ber = equipment.where((item) => item.isBer).length;

    return VintageAnalysisReport(
      category: query.categoryId == null
          ? ''
          : LocalCatalog.normalizeCategory(query.categoryId!),
      subCategory: query.subCategory,
      fromDate: query.fromDate == null ? null : LocalCatalog.formatDate(query.fromDate!),
      toDate: query.toDate == null ? null : LocalCatalog.formatDate(query.toDate!),
      vintageAnalysis: yearCounts.entries
          .map((entry) => VintageYearCount(year: entry.key, count: entry.value))
          .toList()
        ..sort((a, b) => a.year.compareTo(b.year)),
      alertClassV: VintageAlertClassV(
        message: classV.isEmpty
            ? ''
            : '${classV.length} veh/eqpt are 10 yrs or older and due for discard (Class-V).',
        vintage: VintageAlertMetric(
          label: '>=10 yrs',
          count: classV.length,
        ),
        mileage: const VintageAlertMetric(label: '', count: 0),
        count: classV.length,
      ),
      totalBER: ber,
      equipmentList: equipment
          .map(
            (item) => VintageEquipmentItem(
              registrationNo: item.regdNo,
              equipmentName: item.name,
              year: item.inductionYear ?? 0,
              status: item.isClassV ? 'CLASS-V' : item.equipmentStatus,
            ),
          )
          .toList(),
    );
  }

  Future<MaintenanceAnalysisReport> fetchMaintenanceAnalysis(
    MaintenanceAnalysisQuery query,
  ) async {
    final category = LocalCatalog.normalizeCategory(query.category);
    final equipment = await _filteredEquipment(
      category: category,
      subCategory: query.subCategory,
      fromDate: query.fromDate,
      toDate: query.toDate,
    );
    final logs = await _logsForCategory(
      category: category,
      subCategory: query.subCategory,
      fromDate: query.fromDate,
      toDate: query.toDate,
    );

    final failures = equipment.where((item) => item.isFailure).length;
    final due = equipment.where((item) => item.serviceDue() != null).toList();
    final mkbfValues = equipment
        .map((item) => double.tryParse(item.mkbf ?? ''))
        .whereType<double>()
        .toList();
    final mttrValues = <double>[];
    for (final log in logs) {
      final parsed = double.tryParse(log.payload['mttr']?.toString() ?? '');
      if (parsed != null) mttrValues.add(parsed);
      final inDate = LocalCatalog.parseDate(log.dateIn);
      final outDate = LocalCatalog.parseDate(log.dateOut);
      if (parsed == null && inDate != null && outDate != null) {
        mttrValues.add(outDate.difference(inDate).inDays.abs().toDouble());
      }
    }

    final stripYears = <int, int>{};
    final quarters = <String, int>{};
    final barrels = <BarrelReplacementDueItem>[];
    final vehiclesDue = <VehicleDueForServicingItem>[];

    for (final item in equipment) {
      final stripDue = LocalCatalog.parseDate(item.nextStripInspectionDueDate);
      if (stripDue != null) {
        stripYears[stripDue.year] = (stripYears[stripDue.year] ?? 0) + 1;
      }
      final quarter = item.quarterOfLife?.trim();
      if (quarter != null && quarter.isNotEmpty) {
        quarters[quarter] = (quarters[quarter] ?? 0) + 1;
      }
      if (category == 'GUN' &&
          (item.systemName ?? '').toLowerCase().contains('barrel')) {
        barrels.add(
          BarrelReplacementDueItem(
            regdNo: item.regdNo,
            gun: item.name,
            dueOn: item.nextStripInspectionDueDate ?? '',
          ),
        );
      }
      final serviceDue = item.serviceDue();
      if (category == 'B_VEH' && serviceDue != null) {
        vehiclesDue.add(
          VehicleDueForServicingItem(
            regdNo: item.regdNo,
            vehicle: item.name,
            dueOn: serviceDue.nextServiceDueDate ?? '',
          ),
        );
      }
    }

    return MaintenanceAnalysisReport(
      kpi: MaintenanceAnalysisKpi(
        totalEquipment: equipment.length,
        totalFailures: failures,
        failureRate: equipment.isEmpty ? 0 : (failures / equipment.length) * 100,
        mkbf: mkbfValues.isEmpty
            ? null
            : mkbfValues.reduce((a, b) => a + b) / mkbfValues.length,
        mttr: mttrValues.isEmpty
            ? 0
            : mttrValues.reduce((a, b) => a + b) / mttrValues.length,
        vehiclesDueForServicing: due.length,
      ),
      stripInspection: stripYears.entries
          .map((entry) => StripInspectionItem(year: entry.key, count: entry.value))
          .toList()
        ..sort((a, b) => a.year.compareTo(b.year)),
      quarterOfLife: quarters.entries
          .map((entry) => QuarterOfLifeItem(quarter: entry.key, count: entry.value))
          .toList(),
      barrelReplacementDue: barrels,
      vehiclesDueForServicing: vehiclesDue,
    );
  }

  List<SpareConsumptionItem> _spareCounts(List<EquipmentSnapshot> equipment) {
    final counts = <String, int>{};
    for (final item in equipment) {
      for (final part in LocalRules.splitParts(item.partsUsed)) {
        counts[part] = (counts[part] ?? 0) + 1;
      }
    }
    final items = counts.entries
        .map((entry) => SpareConsumptionItem(name: entry.key, count: entry.value))
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    return items;
  }
}
