import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/small_arms_log_models.dart';
import '../utils/issue_voucher_form_data.dart';

class SmallArmsLogRemoteDataSource {
  const SmallArmsLogRemoteDataSource(this._dio);

  final Dio _dio;

  Future<SmallArmsLogItem> createSmallArmsLog(SmallArmsLogRequest request) async {
    final response = await _dio.safePost(
      ApiEndpoints.smallArmsLogs,
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid Small Arms create response.');
  }

  Future<SmallArmsLogsResult> fetchSmallArmsLogs({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _dio.safeGet(
      ApiEndpoints.smallArmsLogs,
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid Small Arms logs response.');
    }
    return SmallArmsLogsResult.fromApiJson(body);
  }

  Future<SmallArmsLogItem> fetchSmallArmsLogById(int id) async {
    final response = await _dio.safeGet(ApiEndpoints.smallArmsLogById(id));
    return _parseItem(response.data, 'Invalid Small Arms detail response.');
  }

  Future<SmallArmsLogItem> updateSmallArmsLog(
    int id,
    SmallArmsLogRequest request,
  ) async {
    final response = await _dio.safePut(
      ApiEndpoints.smallArmsLogById(id),
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid Small Arms update response.');
  }

  Future<void> deleteSmallArmsLog(int id) async {
    final response = await _dio.safeDelete(ApiEndpoints.smallArmsLogById(id));
    ensureApiSuccess(response.data);
  }

  Future<FormData> _toFormData(SmallArmsLogRequest request) async {
    final formData = FormData.fromMap({
      'registrationNo': request.registrationNo,
      'nomenclature': request.nomenclature,
      'store': request.store,
      'weSector': request.weSector,
      'dateOfIssue': _formatDate(request.dateOfIssue),
      'defect': request.defect,
      'partsUsed': request.partsUsed,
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

  SmallArmsLogItem _parseItem(dynamic body, String message) {
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw FormatException(message);
    }
    final data = body['data'] as Map<String, dynamic>? ?? body;
    return SmallArmsLogItem.fromJson(data);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
