import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../shared/models/dashboard_summary.dart';

class DashboardRemoteDataSource {
  const DashboardRemoteDataSource(this._dio);

  final Dio _dio;

  Future<DashboardSummary> fetchDashboard() async {
    final response = await _dio.safeGet(ApiEndpoints.dashboard);
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid dashboard response.');
    }

    return DashboardSummary.fromApiJson(body);
  }
}
