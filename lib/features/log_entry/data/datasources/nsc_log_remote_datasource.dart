import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/nsc_log_models.dart';
import '../utils/issue_voucher_form_data.dart';

class NscLogRemoteDataSource {
  const NscLogRemoteDataSource(this._dio);

  final Dio _dio;

  Future<NscLogItem> createNscLog(NscLogRequest request) async {
    final response = await _dio.safePost(
      ApiEndpoints.nscLogs,
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid NSC create response.');
  }

  Future<NscLogsResult> fetchNscLogs({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _dio.safeGet(
      ApiEndpoints.nscLogs,
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid NSC logs response.');
    }
    return NscLogsResult.fromApiJson(body);
  }

  Future<NscLogItem> fetchNscLogById(int id) async {
    final response = await _dio.safeGet(ApiEndpoints.nscLogById(id));
    return _parseItem(response.data, 'Invalid NSC detail response.');
  }

  Future<NscLogItem> updateNscLog(int id, NscLogRequest request) async {
    final response = await _dio.safePut(
      ApiEndpoints.nscLogById(id),
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid NSC update response.');
  }

  Future<void> deleteNscLog(int id) async {
    final response = await _dio.safeDelete(ApiEndpoints.nscLogById(id));
    ensureApiSuccess(response.data);
  }

  Future<FormData> _toFormData(NscLogRequest request) async {
    final formData = FormData.fromMap({
      'nomenclature': request.nomenclature,
      'regdNo': request.regdNo,
      'grantType': request.grantType,
      'dateOfIssue': _formatDate(request.dateOfIssue),
      'defect': request.defect,
      'partsUsed': request.partsUsed,
      'ttr': request.ttr,
      'dateIn': _formatDate(request.dateIn),
      'dateOut': _formatDate(request.dateOut),
      'equipmentStatus': request.equipmentStatus,
      'missionReliability': request.missionReliability,
      if (request.notesRemarks != null && request.notesRemarks!.trim().isNotEmpty)
        'notesRemarks': request.notesRemarks!.trim(),
    });

    for (final file in request.photos) {
      if (file.path == null) continue;
      formData.files.add(
        MapEntry(
          'photos',
          await MultipartFile.fromFile(file.path!, filename: file.name),
        ),
      );
    }
    await addIssueVoucherToFormData(formData, request.issueVoucher);
    return formData;
  }

  NscLogItem _parseItem(dynamic body, String message) {
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw FormatException(message);
    }
    final data = body['data'] as Map<String, dynamic>? ?? body;
    return NscLogItem.fromJson(data);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
