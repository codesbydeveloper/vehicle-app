import '../../../../core/local/local_catalog.dart';
import '../../../../core/local/local_log_store.dart';
import '../../../../core/local/local_rules.dart';
import '../../../shared/models/alert_item.dart';
import '../../../shared/models/dashboard_summary.dart';
import '../../../shared/models/mission_status.dart';

class DashboardLocalDataSource {
  const DashboardLocalDataSource();

  Future<DashboardSummary> fetchDashboard() async {
    final equipment = await LocalLogStore.instance.latestEquipment();
    final categories = LocalCatalog.categories;

    final assetHolding = [
      for (final category in categories)
        AssetHoldingItem(
          categoryId: category.appId,
          label: category.label,
          count: equipment.where((item) => item.category == category.api).length,
        ),
    ];

    final fmcItems = equipment.where((item) => item.missionCode == 'FMC').toList();
    final pmcItems = equipment.where((item) => item.missionCode == 'PMC').toList();
    final nmcItems = equipment.where((item) => item.missionCode == 'NMC').toList();

    List<StatusCategoryCount> breakdown(List<EquipmentSnapshot> items) {
      return [
        for (final category in categories)
          StatusCategoryCount(
            categoryId: category.appId,
            count: items.where((item) => item.category == category.api).length,
          ),
      ];
    }

    final dueItems = <ServicingDueItem>[];
    final dueCounts = {for (final category in categories) category.api: 0};

    for (final item in equipment) {
      final due = item.serviceDue();
      if (due == null) continue;
      dueCounts[item.category] = (dueCounts[item.category] ?? 0) + 1;
      dueItems.add(
        ServicingDueItem(
          categoryId: item.catalog.appId,
          categoryLabel: item.catalog.label,
          name: item.name,
          regdNo: item.regdNo,
          lastServiceDate: due.lastServiceDate,
          nextServiceDueDate: due.nextServiceDueDate,
          dueReasonLabel: due.dueReasonLabel,
        ),
      );
    }

    return DashboardSummary(
      assetHolding: assetHolding,
      missionStatus: MissionStatus(
        fmc: fmcItems.length,
        pmc: pmcItems.length,
        nmc: nmcItems.length,
        totalCount: equipment.length,
      ),
      statusDetails: [
        MissionStatusDetail(
          status: 'fmc',
          label: 'FMC ${fmcItems.length.toString().padLeft(2, '0')}',
          subtitle: 'Fully Mission Capable',
          count: fmcItems.length,
          categories: breakdown(fmcItems),
        ),
        MissionStatusDetail(
          status: 'pmc',
          label: 'PMC ${pmcItems.length.toString().padLeft(2, '0')}',
          subtitle: 'Partially Mission Capable',
          count: pmcItems.length,
          categories: breakdown(pmcItems),
        ),
        MissionStatusDetail(
          status: 'nmc',
          label: 'NMC ${nmcItems.length.toString().padLeft(2, '0')}',
          subtitle: 'Non Mission Capable',
          count: nmcItems.length,
          categories: breakdown(nmcItems),
        ),
      ],
      servicingDue: ServicingDueSummary(
        title: 'Veh and Eqpt Servicing Due',
        total: dueItems.length,
        breakdown: [
          for (final category in categories)
            ServicingDueCategoryCount(
              categoryId: category.appId,
              label: category.label,
              count: dueCounts[category.api] ?? 0,
            ),
        ],
        items: dueItems,
      ),
    );
  }

  Future<List<AlertItem>> fetchAlerts() async {
    final equipment = await LocalLogStore.instance.latestEquipment();
    return LocalRules.alertsFromEquipment(equipment);
  }
}
