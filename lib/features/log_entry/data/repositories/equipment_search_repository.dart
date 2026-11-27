import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/equipment_search_local_datasource.dart';
import '../models/equipment_search_models.dart';

final equipmentSearchLocalDataSourceProvider =
    Provider<EquipmentSearchLocalDataSource>((ref) {
  return const EquipmentSearchLocalDataSource();
});

final equipmentSearchRepositoryProvider =
    Provider<EquipmentSearchRepository>((ref) {
  return EquipmentSearchRepository(
    local: ref.watch(equipmentSearchLocalDataSourceProvider),
  );
});

class EquipmentSearchRepository {
  const EquipmentSearchRepository({required this.local});

  final EquipmentSearchLocalDataSource local;

  Future<EquipmentSearchResult> search({
    required String category,
    required String regdNo,
  }) {
    return local.search(category: category, regdNo: regdNo);
  }
}
