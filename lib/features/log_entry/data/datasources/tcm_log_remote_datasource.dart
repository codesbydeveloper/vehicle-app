import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/tcm_log_models.dart';
import '../utils/issue_voucher_form_data.dart';

class TcmLogRemoteDataSource {
  const TcmLogRemoteDataSource(this._dio);

  final Dio _dio;

  Future<TcmLogItem> createTcmLog(TcmLogRequest request) async {
    final response = await _dio.safePost(
      ApiEndpoints.tcmLogs,
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid TCM create response.');
  }

  Future<TcmLogsResult> fetchTcmLogs({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _dio.safeGet(
      ApiEndpoints.tcmLogs,
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid TCM logs response.');
    }
    return TcmLogsResult.fromApiJson(body);
  }

  Future<TcmLogItem> fetchTcmLogById(int id) async {
    final response = await _dio.safeGet(ApiEndpoints.tcmLogById(id));
    return _parseItem(response.data, 'Invalid TCM detail response.');
  }

  Future<TcmLogItem> updateTcmLog(int id, TcmLogRequest request) async {
    final response = await _dio.safePut(
      ApiEndpoints.tcmLogById(id),
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid TCM update response.');
  }

  Future<void> deleteTcmLog(int id) async {
    final response = await _dio.safeDelete(ApiEndpoints.tcmLogById(id));
    ensureApiSuccess(response.data);
  }

  Future<FormData> _toFormData(TcmLogRequest request) async {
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

  TcmLogItem _parseItem(dynamic body, String message) {
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw FormatException(message);
    }
    final data = body['data'] as Map<String, dynamic>? ?? body;
    return TcmLogItem.fromJson(data);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
