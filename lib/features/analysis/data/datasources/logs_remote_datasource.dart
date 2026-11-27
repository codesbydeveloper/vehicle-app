import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../shared/models/analysis_log.dart';
import '../models/log_models.dart';

class LogsRemoteDataSource {
  const LogsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<LogsResult> fetchLogs(LogsQuery query) async {
    final response = await _dio.safeGet(
      ApiEndpoints.logs,
      queryParameters: query.toQueryParams(),
    );
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid logs response.');
    }

    return LogsResult.fromApiJson(body);
  }

  Future<AnalysisSummary> fetchSummary(LogsQuery query) async {
    final response = await _dio.safeGet(
      ApiEndpoints.logsSummary,
      queryParameters: query.toSummaryParams(),
    );
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid log summary response.');
    }

    return LogSummary.fromApiJson(body).toAnalysisSummary();
  }

  Future<LogItem> fetchLogById(int id) async {
    final response = await _dio.safeGet(ApiEndpoints.logById(id));
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid log detail response.');
    }

    final data = body['data'] as Map<String, dynamic>? ?? body;
    return LogItem.fromJson(data);
  }
}
