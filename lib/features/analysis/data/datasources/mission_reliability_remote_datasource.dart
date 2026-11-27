import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/analysis_filter_query.dart';
import '../models/mission_reliability_models.dart';

class MissionReliabilityRemoteDataSource {
  const MissionReliabilityRemoteDataSource(this._dio);

  final Dio _dio;

  Future<MissionReliabilityReport> fetchReport(AnalysisFilterQuery query) async {
    final response = await _dio.safeGet(
      ApiEndpoints.missionReliability,
      queryParameters: query.toQueryParams(),
    );
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid mission reliability response.');
    }

    return MissionReliabilityReport.fromApiJson(body);
  }
}
