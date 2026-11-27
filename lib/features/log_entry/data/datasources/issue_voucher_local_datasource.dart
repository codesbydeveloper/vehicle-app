import 'dart:io';

import '../../../../core/local/local_file_store.dart';
import '../../../../core/network/api_exception.dart';

class IssueVoucherLocalDataSource {
  const IssueVoucherLocalDataSource();

  Future<List<int>> download(String path) async {
    final normalized = path.replaceFirst('file://', '');
    if (LocalFileStore.isLocalPath(normalized) && File(normalized).existsSync()) {
      return File(normalized).readAsBytes();
    }

    if (File(normalized).existsSync()) {
      return File(normalized).readAsBytes();
    }

    throw const ApiException(
      message: 'Issue voucher is not available in local storage.',
    );
  }
}
