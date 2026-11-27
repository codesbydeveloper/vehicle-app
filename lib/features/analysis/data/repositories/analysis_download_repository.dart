import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../datasources/analysis_download_local_datasource.dart';
import '../models/analysis_download_models.dart';

final analysisDownloadLocalDataSourceProvider =
    Provider<AnalysisDownloadLocalDataSource>((ref) {
  return const AnalysisDownloadLocalDataSource();
});

final analysisDownloadRepositoryProvider =
    Provider<AnalysisDownloadRepository>((ref) {
  return AnalysisDownloadRepository(
    local: ref.watch(analysisDownloadLocalDataSourceProvider),
  );
});

class AnalysisDownloadRepository {
  const AnalysisDownloadRepository({required this.local});

  final AnalysisDownloadLocalDataSource local;

  Future<String> downloadAndOpen(AnalysisDownloadRequest request) async {
    final bytes = await local.download(request);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/${request.fileName}');
    await file.writeAsBytes(bytes, flush: true);

    final result = await OpenFilex.open(file.path);
    if (result.type != ResultType.done) {
      throw Exception(result.message);
    }

    return file.path;
  }
}
