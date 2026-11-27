import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/analysis_filter_query.dart';
import '../models/vintage_analysis_models.dart';

class VintageAnalysisRemoteDataSource {
  const VintageAnalysisRemoteDataSource(this._dio);

  final Dio _dio;

  Future<VintageAnalysisReport> fetchReport(AnalysisFilterQuery query) async {
    final response = await _dio.safeGet(
      ApiEndpoints.vintageAnalysis,
      queryParameters: query.toQueryParams(),
    );
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid vintage analysis response.');
    }

    return VintageAnalysisReport.fromApiJson(body);
  }
}
