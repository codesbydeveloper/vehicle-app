import '../../../../core/network/api_exception.dart';
import '../models/analysis_download_models.dart';
import 'local_report_exporter.dart';

class AnalysisDownloadLocalDataSource {
  const AnalysisDownloadLocalDataSource();

  Future<List<int>> download(AnalysisDownloadRequest request) async {
    final category = request.queryParameters['category']?.toString();
    if (category == null || category.isEmpty) {
      throw const ApiException(message: 'Select a category to download the report.');
    }

    final bytes = await const LocalReportExporter().export(request);
    if (bytes.isEmpty) {
      throw const ApiException(message: 'Could not generate the report file.');
    }
    return bytes;
  }
}
