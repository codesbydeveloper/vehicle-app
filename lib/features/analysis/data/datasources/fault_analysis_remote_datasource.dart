import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/analysis_filter_query.dart';
import '../models/fault_analysis_models.dart';

class FaultAnalysisRemoteDataSource {
  const FaultAnalysisRemoteDataSource(this._dio);

  final Dio _dio;

  Future<FaultAnalysisReport> fetchReport(AnalysisFilterQuery query) async {
    final response = await _dio.safeGet(
      ApiEndpoints.faultAnalysis,
      queryParameters: query.toQueryParams(),
    );
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid fault analysis response.');
    }

    return FaultAnalysisReport.fromApiJson(body);
  }
}
