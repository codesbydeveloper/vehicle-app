import '../../../../core/helpers/category_mapper.dart';
import '../../../shared/models/analysis_log.dart';

class LogPagination {
  const LogPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory LogPagination.fromJson(Map<String, dynamic> json) {
    return LogPagination(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}

class LogItem {
  const LogItem({
    required this.id,
    required this.category,
    required this.categoryLabel,
    required this.title,
    required this.logType,
    required this.assignedTo,
    required this.details,
    required this.missionStatus,
    required this.workflowStatus,
    required this.imageUrl,
    required this.logDate,
    required this.logTime,
    required this.formattedTime,
    required this.dateIn,
    required this.dateOut,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String category;
  final String categoryLabel;
  final String title;
  final String logType;
  final String assignedTo;
  final String details;
  final String missionStatus;
  final String workflowStatus;
  final String? imageUrl;
  final String logDate;
  final String logTime;
  final String formattedTime;
  final String dateIn;
  final String dateOut;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory LogItem.fromJson(Map<String, dynamic> json) {
    return LogItem(
      id: (json['id'] as num).toInt(),
      category: json['category'] as String? ?? '',
      categoryLabel: json['categoryLabel'] as String? ?? '',
      title: json['title'] as String? ?? '',
      logType: json['logType'] as String? ?? '',
      assignedTo: json['assignedTo'] as String? ?? '',
      details: json['details'] as String? ?? '',
      missionStatus: json['missionStatus'] as String? ?? '',
      workflowStatus: json['workflowStatus'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      logDate: json['logDate'] as String? ?? '',
      logTime: json['logTime'] as String? ?? '',
      formattedTime: json['formattedTime'] as String? ?? '',
      dateIn: json['dateIn'] as String? ?? '',
      dateOut: json['dateOut'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  AnalysisLogEntry toAnalysisLogEntry() {
    return AnalysisLogEntry(
      id: id.toString(),
      title: title,
      logType: logType,
      personnel: assignedTo,
      detail1: details,
      detail2: 'Mission: $missionStatus',
      detail3: '$dateIn → $dateOut',
      time: formattedTime,
      status: workflowStatus.toUpperCase() == 'COMPLETED'
          ? LogStatus.completed
          : LogStatus.pending,
      imageUrl: imageUrl ?? '',
      category: category,
      date: DateTime(createdAt.year, createdAt.month, createdAt.day),
    );
  }
}

class LogsResult {
  const LogsResult({
    required this.logs,
    required this.pagination,
  });

  final List<LogItem> logs;
  final LogPagination pagination;

  factory LogsResult.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final rawLogs = (data['logs'] as List?) ?? [];
    final paginationJson = data['pagination'] as Map<String, dynamic>? ?? {};

    return LogsResult(
      logs: rawLogs
          .whereType<Map>()
          .map((item) => LogItem.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      pagination: LogPagination.fromJson(paginationJson),
    );
  }

  AnalysisSummary toSummary() {
    var fmc = 0;
    var pmc = 0;
    var nmc = 0;

    for (final log in logs) {
      switch (log.missionStatus.toUpperCase()) {
        case 'FMC':
          fmc++;
        case 'PMC':
          pmc++;
        case 'NMC':
          nmc++;
      }
    }

    return AnalysisSummary(
      total: pagination.total,
      fmc: fmc,
      pmc: pmc,
      nmc: nmc,
    );
  }

  List<AnalysisDateGroup> toDateGroups() {
    final orderedDates = <DateTime>[];
    final grouped = <DateTime, List<AnalysisLogEntry>>{};

    for (final log in logs) {
      final entry = log.toAnalysisLogEntry();
      final key = DateTime(entry.date.year, entry.date.month, entry.date.day);
      if (!grouped.containsKey(key)) {
        orderedDates.add(key);
        grouped[key] = [];
      }
      grouped[key]!.add(entry);
    }

    return orderedDates
        .map((date) => AnalysisDateGroup(date: date, logs: grouped[date]!))
        .toList();
  }
}

class LogSummary {
  const LogSummary({
    required this.total,
    required this.fmc,
    required this.pmc,
    required this.nmc,
  });

  final int total;
  final int fmc;
  final int pmc;
  final int nmc;

  factory LogSummary.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return LogSummary(
      total: (data['total'] as num?)?.toInt() ?? 0,
      fmc: (data['fmc'] as num?)?.toInt() ?? 0,
      pmc: (data['pmc'] as num?)?.toInt() ?? 0,
      nmc: (data['nmc'] as num?)?.toInt() ?? 0,
    );
  }

  AnalysisSummary toAnalysisSummary() {
    return AnalysisSummary(total: total, fmc: fmc, pmc: pmc, nmc: nmc);
  }
}

class LogsQuery {
  const LogsQuery({
    this.search = '',
    this.status = 'All',
    this.category,
    this.dateFrom,
    this.dateTo,
    this.page = 1,
    this.limit = 20,
    this.sort = 'Latest',
  });

  final String search;
  final String status;
  final String? category;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final int page;
  final int limit;
  final String sort;

  LogsQuery copyWith({
    String? search,
    String? status,
    String? category,
    bool clearCategory = false,
    DateTime? dateFrom,
    DateTime? dateTo,
    bool clearDateFrom = false,
    bool clearDateTo = false,
    int? page,
    int? limit,
    String? sort,
  }) {
    return LogsQuery(
      search: search ?? this.search,
      status: status ?? this.status,
      category: clearCategory ? null : (category ?? this.category),
      dateFrom: clearDateFrom ? null : (dateFrom ?? this.dateFrom),
      dateTo: clearDateTo ? null : (dateTo ?? this.dateTo),
      page: page ?? this.page,
      limit: limit ?? this.limit,
      sort: sort ?? this.sort,
    );
  }

  Map<String, dynamic> toQueryParams() {
    return {
      ..._filterParams(),
      'page': page,
      'limit': limit,
      'sort': _sortToApi(sort),
    };
  }

  Map<String, dynamic> toSummaryParams() => _filterParams();

  Map<String, dynamic> _filterParams() {
    final params = <String, dynamic>{};

    if (search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }

    if (status != 'All') {
      params['status'] = status.toUpperCase();
    }

    if (category != null && category!.isNotEmpty) {
      params['category'] = CategoryMapper.toApiCategory(category!);
    }

    if (dateFrom != null) {
      params['dateFrom'] = _formatDate(dateFrom!);
    }

    if (dateTo != null) {
      params['dateTo'] = _formatDate(dateTo!);
    }

    return params;
  }

  static String _sortToApi(String sort) {
    return switch (sort) {
      'Oldest' => 'oldest',
      'A-Z' => 'title_asc',
      'Z-A' => 'title_desc',
      _ => 'newest',
    };
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
