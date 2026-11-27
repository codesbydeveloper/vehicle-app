import 'mission_status.dart';
import '../../../core/helpers/category_mapper.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.assetHolding,
    required this.missionStatus,
    required this.statusDetails,
    required this.servicingDue,
  });

  final List<AssetHoldingItem> assetHolding;
  final MissionStatus missionStatus;
  final List<MissionStatusDetail> statusDetails;
  final ServicingDueSummary servicingDue;

  factory DashboardSummary.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;

    final assetHolding = (data['assetHoldingSummary'] as List?) ?? [];
    final missionReliability = data['missionReliability'] as Map<String, dynamic>? ?? {};
    final statusDetails = (data['statusDetails'] as List?) ?? [];
    final servicingDue = data['servicingDue'] as Map<String, dynamic>? ?? {};

    return DashboardSummary(
      assetHolding: assetHolding
          .whereType<Map>()
          .map((item) => AssetHoldingItem.fromApiJson(Map<String, dynamic>.from(item)))
          .toList(),
      missionStatus: MissionStatus.fromApiJson(missionReliability),
      statusDetails: statusDetails
          .whereType<Map>()
          .map((item) => MissionStatusDetail.fromApiJson(Map<String, dynamic>.from(item)))
          .toList(),
      servicingDue: ServicingDueSummary.fromApiJson(servicingDue),
    );
  }
}

class AssetHoldingItem {
  const AssetHoldingItem({
    required this.categoryId,
    required this.label,
    required this.count,
  });

  final String categoryId;
  final String label;
  final int count;

  factory AssetHoldingItem.fromApiJson(Map<String, dynamic> json) {
    return AssetHoldingItem(
      categoryId: CategoryMapper.toAppId(json['category'] as String? ?? ''),
      label: json['label'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class ServicingDueSummary {
  const ServicingDueSummary({
    required this.title,
    required this.total,
    required this.breakdown,
    required this.items,
  });

  final String title;
  final int total;
  final List<ServicingDueCategoryCount> breakdown;
  final List<ServicingDueItem> items;

  factory ServicingDueSummary.fromApiJson(Map<String, dynamic> json) {
    final breakdown = (json['breakdown'] as List?) ?? [];
    final items = (json['items'] as List?) ?? [];

    return ServicingDueSummary(
      title: json['title'] as String? ?? 'Veh and Eqpt Servicing Due',
      total: (json['total'] as num?)?.toInt() ?? 0,
      breakdown: breakdown
          .whereType<Map>()
          .map(
            (item) => ServicingDueCategoryCount.fromApiJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      items: items
          .whereType<Map>()
          .map((item) => ServicingDueItem.fromApiJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}

class ServicingDueCategoryCount {
  const ServicingDueCategoryCount({
    required this.categoryId,
    required this.label,
    required this.count,
  });

  final String categoryId;
  final String label;
  final int count;

  factory ServicingDueCategoryCount.fromApiJson(Map<String, dynamic> json) {
    return ServicingDueCategoryCount(
      categoryId: CategoryMapper.toAppId(json['category'] as String? ?? ''),
      label: json['label'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class ServicingDueItem {
  const ServicingDueItem({
    required this.categoryId,
    required this.categoryLabel,
    required this.name,
    required this.regdNo,
    this.lastServiceDate,
    this.nextServiceDueDate,
    this.dueReasonLabel,
  });

  final String categoryId;
  final String categoryLabel;
  final String name;
  final String regdNo;
  final String? lastServiceDate;
  final String? nextServiceDueDate;
  final String? dueReasonLabel;

  factory ServicingDueItem.fromApiJson(Map<String, dynamic> json) {
    return ServicingDueItem(
      categoryId: CategoryMapper.toAppId(json['category'] as String? ?? ''),
      categoryLabel: json['categoryLabel'] as String? ?? json['label'] as String? ?? '',
      name: json['name'] as String? ?? '',
      regdNo: json['regdNo'] as String? ?? '',
      lastServiceDate: json['lastServiceDate'] as String?,
      nextServiceDueDate: json['nextServiceDueDate'] as String?,
      dueReasonLabel: json['dueReasonLabel'] as String?,
    );
  }
}
