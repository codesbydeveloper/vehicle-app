enum LogStatus { completed, pending }

class AnalysisLogEntry {
  const AnalysisLogEntry({
    required this.id,
    required this.title,
    required this.logType,
    required this.personnel,
    required this.detail1,
    required this.detail2,
    required this.detail3,
    required this.time,
    required this.status,
    required this.imageUrl,
    required this.date,
    this.category = '',
  });

  final String id;
  final String title;
  final String logType;
  final String personnel;
  final String detail1;
  final String detail2;
  final String detail3;
  final String time;
  final LogStatus status;
  final String imageUrl;
  final DateTime date;
  final String category;
}

class AnalysisDateGroup {
  const AnalysisDateGroup({
    required this.date,
    required this.logs,
  });

  final DateTime date;
  final List<AnalysisLogEntry> logs;

  int get count => logs.length;
}

class AnalysisSummary {
  const AnalysisSummary({
    required this.total,
    required this.fmc,
    required this.pmc,
    required this.nmc,
  });

  final int total;
  final int fmc;
  final int pmc;
  final int nmc;
}
