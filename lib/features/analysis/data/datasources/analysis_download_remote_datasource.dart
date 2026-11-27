import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../models/analysis_download_models.dart';

class AnalysisDownloadRemoteDataSource {
  const AnalysisDownloadRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<int>> download(AnalysisDownloadRequest request) async {
    final response = await _dio.safeDownload(
      _endpointFor(request.reportType),
      queryParameters: request.queryParameters,
    );

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const ApiException(message: 'Download returned an empty file.');
    }

    final contentType = response.headers.value('content-type') ?? '';
    if (contentType.contains('application/json')) {
      final body = jsonDecode(utf8.decode(bytes));
      ensureApiSuccess(body);
      throw ApiException(
        message: body is Map
            ? body['message'] as String? ?? 'Download failed.'
            : 'Download failed.',
      );
    }

    return bytes;
  }

  String _endpointFor(AnalysisReportType reportType) {
    return switch (reportType) {
      AnalysisReportType.maintenance => ApiEndpoints.maintenanceAnalysisDownload,
      AnalysisReportType.fault => ApiEndpoints.faultAnalysisDownload,
      AnalysisReportType.spare => ApiEndpoints.spareAnalysisDownload,
      AnalysisReportType.vintage => ApiEndpoints.vintageAnalysisDownload,
      AnalysisReportType.missionReliability =>
        ApiEndpoints.missionReliabilityDownload,
    };
  }
}
