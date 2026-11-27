import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/equipment_search_models.dart';

class EquipmentSearchRemoteDataSource {
  const EquipmentSearchRemoteDataSource(this._dio);

  final Dio _dio;

  Future<EquipmentSearchResult> search({
    required String category,
    required String regdNo,
  }) async {
    final response = await _dio.safeGet(
      ApiEndpoints.equipmentSearch,
      queryParameters: {
        'category': category,
        'regdNo': regdNo.trim(),
      },
    );
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid equipment search response.');
    }

    return EquipmentSearchResult.fromApiJson(body);
  }
}
