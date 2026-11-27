import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/gun_log_models.dart';
import '../utils/issue_voucher_form_data.dart';

class GunLogRemoteDataSource {
  const GunLogRemoteDataSource(this._dio);

  final Dio _dio;

  Future<GunLogItem> createGunLog(GunLogRequest request) async {
    final response = await _dio.safePost(
      ApiEndpoints.gunLogs,
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid Gun create response.');
  }

  Future<GunLogsResult> fetchGunLogs({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _dio.safeGet(
      ApiEndpoints.gunLogs,
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid Gun logs response.');
    }
    return GunLogsResult.fromApiJson(body);
  }

  Future<GunLogItem> fetchGunLogById(int id) async {
    final response = await _dio.safeGet(ApiEndpoints.gunLogById(id));
    return _parseItem(response.data, 'Invalid Gun detail response.');
  }

  Future<GunLogItem> updateGunLog(int id, GunLogRequest request) async {
    final response = await _dio.safePut(
      ApiEndpoints.gunLogById(id),
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid Gun update response.');
  }

  Future<void> deleteGunLog(int id) async {
    final response = await _dio.safeDelete(ApiEndpoints.gunLogById(id));
    ensureApiSuccess(response.data);
  }

  Future<FormData> _toFormData(GunLogRequest request) async {
    final formData = FormData.fromMap({
      'gunType': request.gunType,
      'regdNo': request.regdNo,
      'horizontalWear': request.horizontalWear,
      'verticalWear': request.verticalWear,
      'dateOfInduction': _formatDate(request.dateOfInduction),
      'unit': request.unit,
      'systemName': request.systemName,
      'parts': request.parts,
      'mttr': request.mttr,
      'efc': request.efc,
      'quarterOfLife': request.quarterOfLife,
      'lastStripInspection': _formatDate(request.lastStripInspection),
      'nextStripInspectionDueDate': _formatDate(request.nextStripInspectionDueDate),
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

  GunLogItem _parseItem(dynamic body, String message) {
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw FormatException(message);
    }
    final data = body['data'] as Map<String, dynamic>? ?? body;
    return GunLogItem.fromJson(data);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
