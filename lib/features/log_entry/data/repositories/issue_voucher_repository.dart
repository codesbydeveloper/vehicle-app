import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../datasources/issue_voucher_local_datasource.dart';

final issueVoucherLocalDataSourceProvider =
    Provider<IssueVoucherLocalDataSource>((ref) {
  return const IssueVoucherLocalDataSource();
});

final issueVoucherRepositoryProvider = Provider<IssueVoucherRepository>((ref) {
  return IssueVoucherRepository(
    local: ref.watch(issueVoucherLocalDataSourceProvider),
  );
});

class IssueVoucherRepository {
  const IssueVoucherRepository({required this.local});

  final IssueVoucherLocalDataSource local;

  Future<String> downloadAndOpen({
    required String path,
    required String fileName,
  }) async {
    if (File(path).existsSync()) {
      final result = await OpenFilex.open(path);
      if (result.type != ResultType.done) {
        throw Exception(result.message);
      }
      return path;
    }

    final bytes = await local.download(path);
    final directory = await getApplicationDocumentsDirectory();
    final safeFileName = fileName.trim().isEmpty ? 'issue-voucher.pdf' : fileName;
    final file = File('${directory.path}/$safeFileName');
    await file.writeAsBytes(bytes, flush: true);

    final result = await OpenFilex.open(file.path);
    if (result.type != ResultType.done) {
      throw Exception(result.message);
    }

    return file.path;
  }
}
