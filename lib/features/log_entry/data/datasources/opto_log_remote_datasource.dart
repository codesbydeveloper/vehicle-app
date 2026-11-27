import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/opto_log_models.dart';
import '../utils/issue_voucher_form_data.dart';

class OptoLogRemoteDataSource {
  const OptoLogRemoteDataSource(this._dio);

  final Dio _dio;

  Future<OptoLogItem> createOptoLog(OptoLogRequest request) async {
    final response = await _dio.safePost(
      ApiEndpoints.optoLogs,
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid Opto create response.');
  }

  Future<OptoLogsResult> fetchOptoLogs({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _dio.safeGet(
      ApiEndpoints.optoLogs,
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid Opto logs response.');
    }
    return OptoLogsResult.fromApiJson(body);
  }

  Future<OptoLogItem> fetchOptoLogById(int id) async {
    final response = await _dio.safeGet(ApiEndpoints.optoLogById(id));
    return _parseItem(response.data, 'Invalid Opto detail response.');
  }

  Future<OptoLogItem> updateOptoLog(int id, OptoLogRequest request) async {
    final response = await _dio.safePut(
      ApiEndpoints.optoLogById(id),
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid Opto update response.');
  }

  Future<void> deleteOptoLog(int id) async {
    final response = await _dio.safeDelete(ApiEndpoints.optoLogById(id));
    ensureApiSuccess(response.data);
  }

  Future<FormData> _toFormData(OptoLogRequest request) async {
    final formData = FormData.fromMap({
      'registrationNo': request.registrationNo,
      'nomenclature': request.nomenclature,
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

  OptoLogItem _parseItem(dynamic body, String message) {
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw FormatException(message);
    }
    final data = body['data'] as Map<String, dynamic>? ?? body;
    return OptoLogItem.fromJson(data);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
