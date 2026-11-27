import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/ee_mech_log_models.dart';
import '../utils/issue_voucher_form_data.dart';

class EeMechLogRemoteDataSource {
  const EeMechLogRemoteDataSource(this._dio);

  final Dio _dio;

  Future<EeMechLogItem> createEeMechLog(EeMechLogRequest request) async {
    final response = await _dio.safePost(
      ApiEndpoints.eeMechLogs,
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid EE Mech create response.');
  }

  Future<EeMechLogsResult> fetchEeMechLogs({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _dio.safeGet(
      ApiEndpoints.eeMechLogs,
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid EE Mech logs response.');
    }
    return EeMechLogsResult.fromApiJson(body);
  }

  Future<EeMechLogItem> fetchEeMechLogById(int id) async {
    final response = await _dio.safeGet(ApiEndpoints.eeMechLogById(id));
    return _parseItem(response.data, 'Invalid EE Mech detail response.');
  }

  Future<EeMechLogItem> updateEeMechLog(int id, EeMechLogRequest request) async {
    final response = await _dio.safePut(
      ApiEndpoints.eeMechLogById(id),
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid EE Mech update response.');
  }

  Future<void> deleteEeMechLog(int id) async {
    final response = await _dio.safeDelete(ApiEndpoints.eeMechLogById(id));
    ensureApiSuccess(response.data);
  }

  Future<FormData> _toFormData(EeMechLogRequest request) async {
    final formData = FormData.fromMap({
      'nomenclature': request.nomenclature,
      'regdNo': request.regdNo,
      'engineNo': request.engineNo,
      'rotaryPumpNo': request.rotaryPumpNo,
      'grantType': request.grantType,
      'dateOfIssue': _formatDate(request.dateOfIssue),
      'systemName': request.systemName,
      'partsUsed': request.partsUsed,
      'mtbf': request.mtbf,
      'dateIn': _formatDate(request.dateIn),
      'dateOut': _formatDate(request.dateOut),
      'ttr': request.ttr,
      'hoursRun': request.hoursRun,
      'lastServiceDate': _formatDate(request.lastServiceDate),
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

  EeMechLogItem _parseItem(dynamic body, String message) {
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw FormatException(message);
    }
    final data = body['data'] as Map<String, dynamic>? ?? body;
    return EeMechLogItem.fromJson(data);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
