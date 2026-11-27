import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';

class IssueVoucherRemoteDataSource {
  const IssueVoucherRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<int>> download(String path) async {
    final response = await _dio.safeDownload(path);
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const ApiException(message: 'Issue voucher download returned empty.');
    }

    final contentType = response.headers.value('content-type') ?? '';
    if (contentType.contains('application/json')) {
      final body = jsonDecode(utf8.decode(bytes));
      ensureApiSuccess(body);
      throw ApiException(
        message: body is Map
            ? body['message'] as String? ?? 'Issue voucher download failed.'
            : 'Issue voucher download failed.',
      );
    }

    return bytes;
  }
}
