import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/maintenance_analysis_models.dart';

class MaintenanceAnalysisRemoteDataSource {
  const MaintenanceAnalysisRemoteDataSource(this._dio);

  final Dio _dio;

  Future<MaintenanceAnalysisReport> fetchReport(
    MaintenanceAnalysisQuery query,
  ) async {
    final response = await _dio.safeGet(
      ApiEndpoints.maintenanceAnalysis,
      queryParameters: query.toQueryParams(),
    );
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid maintenance analysis response.');
    }

    return MaintenanceAnalysisReport.fromApiJson(body);
  }
}
