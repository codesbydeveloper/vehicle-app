import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/analysis_filter_query.dart';
import '../models/spare_analysis_models.dart';

class SpareAnalysisRemoteDataSource {
  const SpareAnalysisRemoteDataSource(this._dio);

  final Dio _dio;

  Future<SpareAnalysisReport> fetchReport(AnalysisFilterQuery query) async {
    final response = await _dio.safeGet(
      ApiEndpoints.spareAnalysis,
      queryParameters: query.toQueryParams(),
    );
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid spare analysis response.');
    }

    return SpareAnalysisReport.fromApiJson(body);
  }
}
