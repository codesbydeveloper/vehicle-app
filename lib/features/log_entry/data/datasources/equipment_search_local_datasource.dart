import '../../../../core/local/local_catalog.dart';
import '../../../../core/local/local_log_store.dart';
import '../models/equipment_search_models.dart';

class EquipmentSearchLocalDataSource {
  const EquipmentSearchLocalDataSource();

  Future<EquipmentSearchResult> search({
    required String category,
    required String regdNo,
  }) async {
    final trimmed = regdNo.trim();
    if (trimmed.isEmpty) {
      return EquipmentSearchResult(
        found: false,
        category: LocalCatalog.normalizeCategory(category),
        regdNo: trimmed,
        visitCount: 0,
        visits: const [],
        message: 'Enter a registration / BA number.',
      );
    }

    final logs = await LocalLogStore.instance.searchByRegd(
      category: category,
      regdNo: trimmed,
    );
    final apiCategory = LocalCatalog.normalizeCategory(category);

    if (logs.isEmpty) {
      return EquipmentSearchResult(
        found: false,
        category: apiCategory,
        regdNo: trimmed,
        visitCount: 0,
        visits: const [],
        message: 'No previous visit found for $trimmed.',
      );
    }

    final chronological = logs.reversed.toList();
    final visits = <EquipmentVisit>[];
    for (var i = 0; i < chronological.length; i++) {
      final payload = Map<String, dynamic>.from(chronological[i].payload);
      payload['visitNo'] = i + 1;
      payload['logId'] = chronological[i].id;
      payload['id'] = chronological[i].id;
      visits.add(EquipmentVisit.fromJson(payload));
    }

    final latest = logs.first;
    final equipment = EquipmentRecord(
      id: latest.id,
      category: apiCategory,
      regdNo: latest.regdNo ?? trimmed,
      equipmentName: latest.name ?? '',
      makeAndType: latest.makeAndType,
      engineNo: LocalCatalog.asString(latest.payload['engineNo']),
      chassisNo: LocalCatalog.asString(latest.payload['chassisNo']),
      unit: LocalCatalog.asString(latest.payload['unit']),
      dateOfIssue: latest.dateOfIssue,
      notesRemarks: LocalCatalog.asString(latest.payload['notesRemarks']),
      createdBy: (latest.payload['createdBy'] as num?)?.toInt(),
      createdAt: latest.createdAt.toIso8601String(),
      updatedAt: latest.updatedAt.toIso8601String(),
    );

    return EquipmentSearchResult(
      found: true,
      category: apiCategory,
      regdNo: trimmed,
      equipment: equipment,
      visitCount: visits.length,
      lastVisit: visits.isEmpty ? null : visits.last,
      visits: visits.reversed.toList(),
    );
  }
}
