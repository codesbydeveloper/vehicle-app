import '../../../shared/models/equipment_category.dart';
import 'analysis_filter_query.dart';
import 'maintenance_analysis_models.dart';

enum AnalysisReportType {
  maintenance,
  fault,
  spare,
  vintage,
  missionReliability,
}

enum AnalysisDownloadFormat {
  pdf,
  excel;

  String get apiValue => switch (this) {
        AnalysisDownloadFormat.pdf => 'pdf',
        AnalysisDownloadFormat.excel => 'excel',
      };

  String get fileExtension => switch (this) {
        AnalysisDownloadFormat.pdf => 'pdf',
        AnalysisDownloadFormat.excel => 'xlsx',
      };
}

class AnalysisDownloadRequest {
  const AnalysisDownloadRequest({
    required this.reportType,
    required this.format,
    required this.queryParameters,
    required this.fileName,
  });

  final AnalysisReportType reportType;
  final AnalysisDownloadFormat format;
  final Map<String, dynamic> queryParameters;
  final String fileName;

  static AnalysisDownloadRequest fromFilterQuery({
    required AnalysisReportType reportType,
    required AnalysisDownloadFormat format,
    required AnalysisFilterQuery query,
  }) {
    final slug = _categorySlug(query.categoryId!);
    final prefix = _reportPrefix(reportType);

    return AnalysisDownloadRequest(
      reportType: reportType,
      format: format,
      queryParameters: query.toDownloadQueryParams(format),
      fileName: '$prefix-$slug.${format.fileExtension}',
    );
  }

  static AnalysisDownloadRequest fromMaintenanceQuery({
    required AnalysisDownloadFormat format,
    required MaintenanceAnalysisQuery query,
  }) {
    final slug = query.category.toLowerCase().replaceAll(' ', '-');

    return AnalysisDownloadRequest(
      reportType: AnalysisReportType.maintenance,
      format: format,
      queryParameters: query.toDownloadQueryParams(format),
      fileName: 'maintenance-$slug.${format.fileExtension}',
    );
  }

  static String _reportPrefix(AnalysisReportType type) {
    return switch (type) {
      AnalysisReportType.maintenance => 'maintenance',
      AnalysisReportType.fault => 'fault',
      AnalysisReportType.spare => 'spare',
      AnalysisReportType.vintage => 'vintage',
      AnalysisReportType.missionReliability => 'mission',
    };
  }

  static String _categorySlug(String categoryId) {
    final category = EquipmentCategories.all.firstWhere(
      (item) => item.id == categoryId,
      orElse: () => EquipmentCategory(
        id: categoryId,
        label: categoryId,
        count: 0,
      ),
    );

    return category.label
        .toLowerCase()
        .replaceAll('/', '-')
        .replaceAll(' ', '-');
  }
}

extension AnalysisFilterQueryDownload on AnalysisFilterQuery {
  Map<String, dynamic> toDownloadQueryParams(AnalysisDownloadFormat format) {
    final params = <String, dynamic>{
      'category': _downloadCategoryLabel(categoryId!),
      'format': format.apiValue,
    };

    if (subCategory != null && subCategory!.isNotEmpty) {
      params['subCategory'] = subCategory;
    }
    if (fromDate != null) {
      params['fromDate'] = _formatDate(fromDate!);
    }
    if (toDate != null) {
      params['toDate'] = _formatDate(toDate!);
    }

    return params;
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static String _downloadCategoryLabel(String categoryId) {
    final category = EquipmentCategories.all.firstWhere(
      (item) => item.id == categoryId,
      orElse: () => EquipmentCategory(
        id: categoryId,
        label: categoryId,
        count: 0,
      ),
    );

    return category.label;
  }
}

extension MaintenanceAnalysisQueryDownload on MaintenanceAnalysisQuery {
  Map<String, dynamic> toDownloadQueryParams(AnalysisDownloadFormat format) {
    final params = <String, dynamic>{
      'category': category,
      'format': format.apiValue,
    };

    if (subCategory != null && subCategory!.isNotEmpty) {
      params['subCategory'] = subCategory;
    }
    if (fromDate != null) {
      params['fromDate'] = _formatDate(fromDate!);
    }
    if (toDate != null) {
      params['toDate'] = _formatDate(toDate!);
    }

    return params;
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
