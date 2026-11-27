import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/vehicle_log_models.dart';
import '../utils/issue_voucher_form_data.dart';

class VehicleLogRemoteDataSource {
  const VehicleLogRemoteDataSource(this._dio);

  final Dio _dio;

  Future<VehicleLogItem> createVehicleLog(VehicleLogRequest request) async {
    final response = await _dio.safePost(
      ApiEndpoints.vehicleLogs,
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid create vehicle log response.');
  }

  Future<VehicleLogsResult> fetchVehicleLogs({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _dio.safeGet(
      ApiEndpoints.vehicleLogs,
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid vehicle logs response.');
    }
    return VehicleLogsResult.fromApiJson(body);
  }

  Future<VehicleLogItem> fetchVehicleLogById(int id) async {
    final response = await _dio.safeGet(ApiEndpoints.vehicleLogById(id));
    return _parseItem(response.data, 'Invalid vehicle log detail response.');
  }

  Future<VehicleLogItem> updateVehicleLog(int id, VehicleLogRequest request) async {
    final response = await _dio.safePut(
      ApiEndpoints.vehicleLogById(id),
      data: await _toFormData(request),
    );
    return _parseItem(response.data, 'Invalid update vehicle log response.');
  }

  Future<void> deleteVehicleLog(int id) async {
    final response = await _dio.safeDelete(ApiEndpoints.vehicleLogById(id));
    ensureApiSuccess(response.data);
  }

  Future<FormData> _toFormData(VehicleLogRequest request) async {
    final formData = FormData.fromMap({
      'vehicle': request.vehicle,
      'makeAndType': request.makeAndType,
      'baVehicleNumber': request.baVehicleNumber,
      'engineNo': request.engineNo,
      'chassisNo': request.chassisNo,
      'rotaryPumpNo': request.rotaryPumpNo,
      'dateOfIssue': _formatDate(request.dateOfIssue),
      'kmIn': request.kmIn.toString(),
      'mkbf': request.mkbf,
      'systemName': request.systemName,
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

  VehicleLogItem _parseItem(dynamic body, String message) {
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw FormatException(message);
    }
    final data = body['data'] as Map<String, dynamic>? ?? body;
    return VehicleLogItem.fromJson(data);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
