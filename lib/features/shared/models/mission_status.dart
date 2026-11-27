import '../../../core/helpers/category_mapper.dart';

class MissionStatus {
  const MissionStatus({
    required this.fmc,
    required this.pmc,
    required this.nmc,
    this.totalCount,
  });

  final int fmc;
  final int pmc;
  final int nmc;
  final int? totalCount;

  int get total => totalCount ?? (fmc + pmc + nmc);

  double get fmcPercent => total == 0 ? 0 : (fmc / total) * 100;
  double get pmcPercent => total == 0 ? 0 : (pmc / total) * 100;
  double get nmcPercent => total == 0 ? 0 : (nmc / total) * 100;

  factory MissionStatus.fromApiJson(Map<String, dynamic> json) {
    final items = (json['items'] as List?) ?? [];
    var fmc = 0;
    var pmc = 0;
    var nmc = 0;

    for (final item in items) {
      if (item is! Map) continue;
      final status = (item['status'] as String? ?? '').toUpperCase();
      final count = (item['count'] as num?)?.toInt() ?? 0;
      switch (status) {
        case 'FMC':
          fmc = count;
        case 'PMC':
          pmc = count;
        case 'NMC':
          nmc = count;
      }
    }

    return MissionStatus(
      fmc: fmc,
      pmc: pmc,
      nmc: nmc,
      totalCount: (json['total'] as num?)?.toInt(),
    );
  }
}

class StatusCategoryCount {
  const StatusCategoryCount({required this.categoryId, required this.count});

  final String categoryId;
  final int count;

  factory StatusCategoryCount.fromApiJson(Map<String, dynamic> json) {
    return StatusCategoryCount(
      categoryId: CategoryMapper.toAppId(json['category'] as String? ?? ''),
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class MissionStatusDetail {
  const MissionStatusDetail({
    required this.status,
    required this.label,
    required this.subtitle,
    required this.count,
    required this.categories,
  });

  final String status;
  final String label;
  final String subtitle;
  final int count;
  final List<StatusCategoryCount> categories;

  factory MissionStatusDetail.fromApiJson(Map<String, dynamic> json) {
    final breakdown = (json['breakdown'] as List?) ?? [];
    return MissionStatusDetail(
      status: (json['status'] as String? ?? '').toLowerCase(),
      label: json['label'] as String? ?? '',
      subtitle: json['description'] as String? ?? '',
      count: (json['total'] as num?)?.toInt() ?? 0,
      categories: breakdown
          .whereType<Map>()
          .map((item) => StatusCategoryCount.fromApiJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}
