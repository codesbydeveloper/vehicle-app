import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/config/app_constants.dart';
import '../../../../core/local/local_catalog.dart';
import '../../../../core/local/local_log_store.dart';
import '../models/analysis_download_models.dart';
import '../models/analysis_filter_query.dart';
import '../models/fault_analysis_models.dart';
import '../models/maintenance_analysis_models.dart';
import '../models/mission_reliability_models.dart';
import '../models/spare_analysis_models.dart';
import '../models/vintage_analysis_models.dart';
import 'analysis_local_datasource.dart';

class LocalReportExporter {
  const LocalReportExporter();

  Future<List<int>> export(AnalysisDownloadRequest request) async {
    final category = request.queryParameters['category']?.toString() ?? '';
    final fromDate = LocalCatalog.parseDate(
      request.queryParameters['fromDate']?.toString(),
    );
    final toDate = LocalCatalog.parseDate(
      request.queryParameters['toDate']?.toString(),
    );
    final subCategory = request.queryParameters['subCategory']?.toString();
    final filter = AnalysisFilterQuery(
      categoryId: LocalCatalog.byApi(category).appId,
      subCategory: subCategory,
      fromDate: fromDate,
      toDate: toDate,
    );
    final analysis = const AnalysisLocalDataSource();
    final equipment = await LocalLogStore.instance.latestEquipment(
      category: LocalCatalog.normalizeCategory(category),
    );
    final generatedAt = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
    final title = _reportTitle(request.reportType);

    final sections = <_ReportSection>[];
    switch (request.reportType) {
      case AnalysisReportType.missionReliability:
        final report = await analysis.fetchMissionReliability(filter);
        sections.addAll(_missionSections(report));
      case AnalysisReportType.fault:
        final report = await analysis.fetchFaultAnalysis(filter);
        sections.addAll(_faultSections(report));
      case AnalysisReportType.spare:
        final report = await analysis.fetchSpareAnalysis(filter);
        sections.addAll(_spareSections(report));
      case AnalysisReportType.vintage:
        final report = await analysis.fetchVintageAnalysis(filter);
        sections.addAll(_vintageSections(report));
      case AnalysisReportType.maintenance:
        final report = await analysis.fetchMaintenanceAnalysis(
          MaintenanceAnalysisQuery(
            category: category,
            subCategory: subCategory,
            fromDate: fromDate,
            toDate: toDate,
          ),
        );
        sections.addAll(_maintenanceSections(report));
    }

    sections.add(
      _ReportSection(
        title: 'Equipment holding',
        headers: const ['Regd No', 'Name', 'Status', 'Mission', 'Induction'],
        rows: [
          for (final item in equipment)
            [
              item.regdNo,
              item.name,
              item.equipmentStatus,
              item.missionCode,
              item.dateOfIssue ?? '',
            ],
        ],
      ),
    );

    final meta = _ReportMeta(
      title: title,
      category: category,
      subCategory: subCategory,
      fromDate: fromDate == null ? null : LocalCatalog.formatDate(fromDate),
      toDate: toDate == null ? null : LocalCatalog.formatDate(toDate),
      generatedAt: generatedAt,
    );

    return switch (request.format) {
      AnalysisDownloadFormat.pdf => await _buildPdf(meta, sections),
      AnalysisDownloadFormat.excel => _buildExcel(meta, sections),
    };
  }

  List<_ReportSection> _missionSections(MissionReliabilityReport report) {
    return [
      _ReportSection(
        title: 'Mission reliability',
        headers: const ['Status', 'Count', 'Percentage'],
        rows: [
          ['Total', '${report.total}', '100%'],
          ['FMC', '${report.fmc.count}', '${report.fmc.percentage.toStringAsFixed(1)}%'],
          ['PMC', '${report.pmc.count}', '${report.pmc.percentage.toStringAsFixed(1)}%'],
          ['NMC', '${report.nmc.count}', '${report.nmc.percentage.toStringAsFixed(1)}%'],
        ],
      ),
      _ReportSection(
        title: 'Spare consumption',
        headers: const ['Spare', 'Count'],
        rows: [
          for (final item in report.spareConsumption) [item.name, '${item.count}'],
        ],
      ),
    ];
  }

  List<_ReportSection> _faultSections(FaultAnalysisReport report) {
    return [
      _ReportSection(
        title: 'Fault analysis KPI',
        headers: const ['Metric', 'Value'],
        rows: [
          ['Equipment held', '${report.equipmentHeld}'],
          ['Equipment failure', '${report.equipmentFailure}'],
          [
            'Fail-off rate',
            report.resolvedKpi.failOffRate?.toStringAsFixed(2) ?? '-',
          ],
          ['MTBF', report.resolvedKpi.mtbf?.toStringAsFixed(1) ?? '-'],
          ['MTTR', report.resolvedKpi.mttr?.toStringAsFixed(1) ?? '-'],
        ],
      ),
      _ReportSection(
        title: 'System failures',
        headers: const ['System', 'Count'],
        rows: [
          for (final item in report.systemFailures) [item.name, '${item.count}'],
        ],
      ),
      _ReportSection(
        title: 'Spare parts utilization',
        headers: const ['Spare', 'Count'],
        rows: [
          for (final item in report.sparePartsUtilization)
            [item.name, '${item.count}'],
        ],
      ),
    ];
  }

  List<_ReportSection> _spareSections(SpareAnalysisReport report) {
    return [
      _ReportSection(
        title: 'Spare consumption',
        headers: const ['Spare', 'Count'],
        rows: [
          for (final item in report.spareConsumption) [item.name, '${item.count}'],
        ],
      ),
    ];
  }

  List<_ReportSection> _vintageSections(VintageAnalysisReport report) {
    return [
      _ReportSection(
        title: 'Vintage / Class-V',
        headers: const ['Metric', 'Value'],
        rows: [
          ['Class-V / discard due (>=10 yrs)', '${report.alertClassV.count}'],
          ['BER', '${report.totalBER}'],
          if (report.alertClassV.message.isNotEmpty)
            ['Alert', report.alertClassV.message],
        ],
      ),
      _ReportSection(
        title: 'Induction year',
        headers: const ['Year', 'Count'],
        rows: [
          for (final item in report.vintageAnalysis)
            ['${item.year}', '${item.count}'],
        ],
      ),
      _ReportSection(
        title: 'Equipment list',
        headers: const ['Regd No', 'Name', 'Year', 'Status'],
        rows: [
          for (final item in report.equipmentList)
            [
              item.registrationNo,
              item.equipmentName,
              '${item.year}',
              item.status,
            ],
        ],
      ),
    ];
  }

  List<_ReportSection> _maintenanceSections(MaintenanceAnalysisReport report) {
    return [
      _ReportSection(
        title: 'Maintenance KPI',
        headers: const ['Metric', 'Value'],
        rows: [
          ['Total equipment', '${report.kpi.totalEquipment}'],
          ['Total failures', '${report.kpi.totalFailures}'],
          ['Failure rate', '${report.kpi.failureRate.toStringAsFixed(1)}%'],
          ['MKBF', report.kpi.mkbf?.toStringAsFixed(1) ?? '-'],
          ['MTTR', report.kpi.mttr.toStringAsFixed(1)],
          ['Servicing due', '${report.kpi.vehiclesDueForServicing ?? 0}'],
        ],
      ),
      _ReportSection(
        title: 'Strip inspection due',
        headers: const ['Year', 'Count'],
        rows: [
          for (final item in report.stripInspection)
            ['${item.year}', '${item.count}'],
        ],
      ),
      _ReportSection(
        title: 'Quarter of life',
        headers: const ['Quarter', 'Count'],
        rows: [
          for (final item in report.quarterOfLife)
            [item.displayLabel, '${item.count}'],
        ],
      ),
      _ReportSection(
        title: 'Barrel replacement due',
        headers: const ['Regd No', 'Gun', 'Due on'],
        rows: [
          for (final item in report.barrelReplacementDue)
            [item.regdNo, item.gun, item.dueOn],
        ],
      ),
      _ReportSection(
        title: 'Vehicles due for servicing',
        headers: const ['Regd No', 'Vehicle', 'Due on'],
        rows: [
          for (final item in report.vehiclesDueForServicing)
            [item.regdNo, item.vehicle, item.dueOn],
        ],
      ),
    ];
  }

  Future<List<int>> _buildPdf(_ReportMeta meta, List<_ReportSection> sections) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              AppConstants.appName,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              '${AppConstants.battalion} — ${AppConstants.systemName}',
              style: const pw.TextStyle(fontSize: 10),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              meta.title,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              [
                'Category: ${meta.category}',
                if (meta.subCategory != null && meta.subCategory!.isNotEmpty)
                  'Sub: ${meta.subCategory}',
                if (meta.fromDate != null) 'From: ${meta.fromDate}',
                if (meta.toDate != null) 'To: ${meta.toDate}',
                'Generated: ${meta.generatedAt}',
              ].join('  |  '),
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Divider(),
          ],
        ),
        build: (_) => [
          for (final section in sections) ...[
            pw.Text(
              section.title,
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            if (section.rows.isEmpty)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 12),
                child: pw.Text('No records', style: const pw.TextStyle(fontSize: 10)),
              )
            else
              pw.TableHelper.fromTextArray(
                headers: section.headers,
                data: section.rows,
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.green800),
                cellStyle: const pw.TextStyle(fontSize: 8),
                cellAlignment: pw.Alignment.centerLeft,
                border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.4),
              ),
            pw.SizedBox(height: 14),
          ],
        ],
      ),
    );
    return document.save();
  }

  List<int> _buildExcel(_ReportMeta meta, List<_ReportSection> sections) {
    final workbook = Excel.createExcel();
    final sheetName = workbook.getDefaultSheet() ?? workbook.tables.keys.first;
    final sheet = workbook[sheetName];

    var row = 0;
    void writeRow(List<String> values, {bool header = false}) {
      for (var column = 0; column < values.length; column++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: column, rowIndex: row),
        );
        cell.value = TextCellValue(values[column]);
        if (header) {
          cell.cellStyle = CellStyle(
            bold: true,
            backgroundColorHex: ExcelColor.fromHexString('1B5E20'),
            fontColorHex: ExcelColor.white,
          );
        }
      }
      row++;
    }

    writeRow([AppConstants.appName]);
    writeRow([meta.title]);
    writeRow(['${AppConstants.battalion} — ${AppConstants.systemName}']);
    writeRow(['Category: ${meta.category}']);
    if (meta.subCategory != null && meta.subCategory!.isNotEmpty) {
      writeRow(['Sub category: ${meta.subCategory}']);
    }
    if (meta.fromDate != null) {
      writeRow(['From: ${meta.fromDate}']);
    }
    if (meta.toDate != null) {
      writeRow(['To: ${meta.toDate}']);
    }
    writeRow(['Generated: ${meta.generatedAt}']);
    row++;

    for (final section in sections) {
      writeRow([section.title]);
      writeRow(section.headers, header: true);
      if (section.rows.isEmpty) {
        writeRow(['No records']);
      } else {
        for (final values in section.rows) {
          writeRow(values);
        }
      }
      row++;
    }

    sheet.setColumnWidth(0, 28);
    sheet.setColumnWidth(1, 28);
    sheet.setColumnWidth(2, 22);
    sheet.setColumnWidth(3, 18);
    sheet.setColumnWidth(4, 18);

    return workbook.encode() ?? workbook.save() ?? const [];
  }

  String _reportTitle(AnalysisReportType type) {
    return switch (type) {
      AnalysisReportType.missionReliability => 'Mission Reliability Report',
      AnalysisReportType.fault => 'Fault Analysis Report',
      AnalysisReportType.spare => 'Spare Analysis Report',
      AnalysisReportType.vintage => 'Vintage Analysis Report',
      AnalysisReportType.maintenance => 'Maintenance Analysis Report',
    };
  }
}

class _ReportMeta {
  const _ReportMeta({
    required this.title,
    required this.category,
    required this.generatedAt,
    this.subCategory,
    this.fromDate,
    this.toDate,
  });

  final String title;
  final String category;
  final String generatedAt;
  final String? subCategory;
  final String? fromDate;
  final String? toDate;
}

class _ReportSection {
  const _ReportSection({
    required this.title,
    required this.headers,
    required this.rows,
  });

  final String title;
  final List<String> headers;
  final List<List<String>> rows;
}
