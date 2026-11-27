import 'package:intl/intl.dart';

import '../../../../core/helpers/category_mapper.dart';
import '../../../../core/local/local_catalog.dart';
import '../../../../core/local/local_log_store.dart';
import '../../../../core/local/local_rules.dart';
import '../../../shared/models/analysis_log.dart';
import '../models/log_models.dart';

class LogsLocalDataSource {
  const LogsLocalDataSource();

  Future<LogsResult> fetchLogs(LogsQuery query) async {
    final filtered = await _filteredLogs(query);
    final total = filtered.length;
    final start = ((query.page - 1) * query.limit).clamp(0, total);
    final end = (start + query.limit).clamp(0, total);
    final pageItems = filtered.sublist(start, end);

    return LogsResult(
      logs: pageItems.map(_toLogItem).toList(),
      pagination: LogPagination(
        page: query.page,
        limit: query.limit,
        total: total,
        totalPages: total == 0 ? 1 : ((total + query.limit - 1) / query.limit).ceil(),
      ),
    );
  }

  Future<AnalysisSummary> fetchSummary(LogsQuery query) async {
    final filtered = await _filteredLogs(query);
    var fmc = 0;
    var pmc = 0;
    var nmc = 0;
    for (final log in filtered) {
      switch (normalizeMission(log.missionReliability)) {
        case 'FMC':
          fmc++;
        case 'PMC':
          pmc++;
        case 'NMC':
          nmc++;
      }
    }
    return AnalysisSummary(total: filtered.length, fmc: fmc, pmc: pmc, nmc: nmc);
  }

  Future<LogItem> fetchLogById(int id) async {
    return _toLogItem(await LocalLogStore.instance.getById(id));
  }

  Future<List<LocalLogRow>> _filteredLogs(LogsQuery query) async {
    final category = query.category == null || query.category!.isEmpty
        ? null
        : CategoryMapper.toApiCategory(query.category!);
    var logs = await LocalLogStore.instance.allLogs(category: category);

    if (query.status != 'All') {
      final status = query.status.toUpperCase();
      logs = logs.where((log) => normalizeMission(log.missionReliability) == status).toList();
    }

    if (query.search.trim().isNotEmpty) {
      final search = query.search.trim().toLowerCase();
      logs = logs.where((log) {
        final haystack = [
          log.name,
          log.regdNo,
          log.makeAndType,
          log.systemName,
          log.partsUsed,
          log.equipmentStatus,
          log.missionReliability,
        ].whereType<String>().join(' ').toLowerCase();
        return haystack.contains(search);
      }).toList();
    }

    bool inRange(LocalLogRow log) {
      final date = LocalCatalog.parseDate(log.dateOut) ??
          LocalCatalog.parseDate(log.dateIn) ??
          log.createdAt;
      if (query.dateFrom != null && date.isBefore(DateTime(query.dateFrom!.year, query.dateFrom!.month, query.dateFrom!.day))) {
        return false;
      }
      if (query.dateTo != null) {
        final end = DateTime(query.dateTo!.year, query.dateTo!.month, query.dateTo!.day, 23, 59, 59);
        if (date.isAfter(end)) return false;
      }
      return true;
    }

    logs = logs.where(inRange).toList();

    logs.sort((a, b) {
      return switch (query.sort) {
        'Oldest' => a.createdAt.compareTo(b.createdAt),
        'A-Z' => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()),
        'Z-A' => (b.name ?? '').toLowerCase().compareTo((a.name ?? '').toLowerCase()),
        _ => b.createdAt.compareTo(a.createdAt),
      };
    });

    return logs;
  }

  LogItem _toLogItem(LocalLogRow log) {
    final catalog = LocalCatalog.byApi(log.category);
    final created = log.createdAt.toLocal();
    final system = log.systemName ?? '';
    final parts = log.partsUsed ?? '';
    final details = [
      if (system.isNotEmpty) system,
      if (parts.isNotEmpty) parts,
    ].join(': ');

    return LogItem(
      id: log.id,
      category: log.category,
      categoryLabel: catalog.label,
      title: log.name ?? catalog.label,
      logType: log.makeAndType?.isNotEmpty == true ? log.makeAndType! : catalog.logType,
      assignedTo: log.regdNo ?? '',
      details: details,
      missionStatus: log.equipmentStatus ?? '',
      workflowStatus: 'COMPLETED',
      imageUrl: (log.payload['photos'] is List && (log.payload['photos'] as List).isNotEmpty)
          ? (log.payload['photos'] as List).first.toString()
          : null,
      logDate: DateFormat('EEE MMM dd').format(created),
      logTime: DateFormat('HH:mm:ss').format(created),
      formattedTime: DateFormat('h:mm a').format(created),
      dateIn: log.dateIn ?? '',
      dateOut: log.dateOut ?? '',
      createdAt: log.createdAt,
      updatedAt: log.updatedAt,
    );
  }
}
