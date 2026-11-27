import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../data/repositories/ee_mech_log_repository.dart';
import '../../data/repositories/gun_log_repository.dart';
import '../../data/repositories/nsc_log_repository.dart';
import '../../data/repositories/opto_log_repository.dart';
import '../../data/repositories/small_arms_log_repository.dart';
import '../../data/repositories/tcm_log_repository.dart';
import '../../data/repositories/vehicle_log_repository.dart';
import '../models/log_category.dart';
import '../utils/log_field_builder.dart';
import '../utils/log_photo_utils.dart';

final categoryLogsListProvider =
    FutureProvider.autoDispose.family<List<LogListEntry>, LogCategory>((
      ref,
      category,
    ) async {
      switch (category) {
        case LogCategory.vehicle:
          final result = await ref
              .read(vehicleLogRepositoryProvider)
              .fetchVehicleLogs(limit: 50);
          return result.vehicleLogs
              .map(
                (item) => LogListEntry(
                  id: item.id,
                  title: item.vehicle,
                  subtitle: '${item.baVehicleNumber} • In: ${item.dateIn}',
                  photoUrl: firstLogPhotoUrl(item.photos),
                ),
              )
              .toList();
        case LogCategory.eeMech:
          final result = await ref
              .read(eeMechLogRepositoryProvider)
              .fetchEeMechLogs(limit: 50);
          return result.eeMechLogs
              .map(
                (item) => LogListEntry(
                  id: item.id,
                  title: item.nomenclature,
                  subtitle: '${item.regdNo} • In: ${item.dateIn}',
                  photoUrl: firstLogPhotoUrl(item.photos),
                ),
              )
              .toList();
        case LogCategory.tcm:
          final result = await ref.read(tcmLogRepositoryProvider).fetchTcmLogs(limit: 50);
          return result.tcmLogs
              .map(
                (item) => LogListEntry(
                  id: item.id,
                  title: item.nomenclature,
                  subtitle: '${item.regdNo} • In: ${item.dateIn}',
                  photoUrl: firstLogPhotoUrl(item.photos),
                ),
              )
              .toList();
        case LogCategory.opto:
          final result = await ref.read(optoLogRepositoryProvider).fetchOptoLogs(limit: 50);
          return result.optoLogs
              .map(
                (item) => LogListEntry(
                  id: item.id,
                  title: item.nomenclature,
                  subtitle: '${item.registrationNo} • In: ${item.dateIn}',
                  photoUrl: firstLogPhotoUrl(item.photos),
                ),
              )
              .toList();
        case LogCategory.nsc:
          final result = await ref.read(nscLogRepositoryProvider).fetchNscLogs(limit: 50);
          return result.nscLogs
              .map(
                (item) => LogListEntry(
                  id: item.id,
                  title: item.nomenclature,
                  subtitle: '${item.regdNo} • In: ${item.dateIn}',
                  photoUrl: firstLogPhotoUrl(item.photos),
                ),
              )
              .toList();
        case LogCategory.smallArms:
          final result = await ref
              .read(smallArmsLogRepositoryProvider)
              .fetchSmallArmsLogs(limit: 50);
          return result.smallArmsLogs
              .map(
                (item) => LogListEntry(
                  id: item.id,
                  title: item.nomenclature,
                  subtitle: '${item.registrationNo} • In: ${item.dateIn}',
                  photoUrl: firstLogPhotoUrl(item.photos),
                ),
              )
              .toList();
        case LogCategory.gun:
          final result = await ref.read(gunLogRepositoryProvider).fetchGunLogs(limit: 50);
          return result.gunLogs
              .map(
                (item) => LogListEntry(
                  id: item.id,
                  title: item.gunType,
                  subtitle: '${item.regdNo} • In: ${item.dateIn}',
                  photoUrl: firstLogPhotoUrl(item.photos),
                ),
              )
              .toList();
      }
    });

final categoryLogDetailProvider = FutureProvider.autoDispose
    .family<LogDetailData, CategoryLogDetailArgs>((ref, args) async {
      switch (args.category) {
        case LogCategory.vehicle:
          final item = await ref
              .read(vehicleLogRepositoryProvider)
              .fetchVehicleLogById(args.id);
          return LogDetailData(
            fields: buildVehicleLogFields(item),
            photoUrls: resolveLogPhotoUrls(item.photos),
            issueVoucherPath: _issueVoucherPath(
              item.issueVoucher,
              item.issueVoucherDownloadUrl,
              item.issueVoucherUrl,
              ApiEndpoints.vehicleLogIssueVoucher(args.id),
            ),
            issueVoucherFileName: _issueVoucherFileName(
              item.issueVoucher,
              args.category,
              args.id,
            ),
          );
        case LogCategory.eeMech:
          final item = await ref
              .read(eeMechLogRepositoryProvider)
              .fetchEeMechLogById(args.id);
          return LogDetailData(
            fields: buildEeMechLogFields(item),
            photoUrls: resolveLogPhotoUrls(item.photos),
            issueVoucherPath: _issueVoucherPath(
              item.issueVoucher,
              item.issueVoucherDownloadUrl,
              item.issueVoucherUrl,
              ApiEndpoints.eeMechLogIssueVoucher(args.id),
            ),
            issueVoucherFileName: _issueVoucherFileName(
              item.issueVoucher,
              args.category,
              args.id,
            ),
          );
        case LogCategory.tcm:
          final item = await ref.read(tcmLogRepositoryProvider).fetchTcmLogById(args.id);
          return LogDetailData(
            fields: buildTcmLogFields(item),
            photoUrls: resolveLogPhotoUrls(item.photos),
            issueVoucherPath: _issueVoucherPath(
              item.issueVoucher,
              item.issueVoucherDownloadUrl,
              item.issueVoucherUrl,
              ApiEndpoints.tcmLogIssueVoucher(args.id),
            ),
            issueVoucherFileName: _issueVoucherFileName(
              item.issueVoucher,
              args.category,
              args.id,
            ),
          );
        case LogCategory.opto:
          final item = await ref.read(optoLogRepositoryProvider).fetchOptoLogById(args.id);
          return LogDetailData(
            fields: buildOptoLogFields(item),
            photoUrls: resolveLogPhotoUrls(item.photos),
            issueVoucherPath: _issueVoucherPath(
              item.issueVoucher,
              item.issueVoucherDownloadUrl,
              item.issueVoucherUrl,
              ApiEndpoints.optoLogIssueVoucher(args.id),
            ),
            issueVoucherFileName: _issueVoucherFileName(
              item.issueVoucher,
              args.category,
              args.id,
            ),
          );
        case LogCategory.nsc:
          final item = await ref.read(nscLogRepositoryProvider).fetchNscLogById(args.id);
          return LogDetailData(
            fields: buildNscLogFields(item),
            photoUrls: resolveLogPhotoUrls(item.photos),
            issueVoucherPath: _issueVoucherPath(
              item.issueVoucher,
              item.issueVoucherDownloadUrl,
              item.issueVoucherUrl,
              ApiEndpoints.nscLogIssueVoucher(args.id),
            ),
            issueVoucherFileName: _issueVoucherFileName(
              item.issueVoucher,
              args.category,
              args.id,
            ),
          );
        case LogCategory.smallArms:
          final item = await ref
              .read(smallArmsLogRepositoryProvider)
              .fetchSmallArmsLogById(args.id);
          return LogDetailData(
            fields: buildSmallArmsLogFields(item),
            photoUrls: resolveLogPhotoUrls(item.photos),
            issueVoucherPath: _issueVoucherPath(
              item.issueVoucher,
              item.issueVoucherDownloadUrl,
              item.issueVoucherUrl,
              ApiEndpoints.smallArmsLogIssueVoucher(args.id),
            ),
            issueVoucherFileName: _issueVoucherFileName(
              item.issueVoucher,
              args.category,
              args.id,
            ),
          );
        case LogCategory.gun:
          final item = await ref.read(gunLogRepositoryProvider).fetchGunLogById(args.id);
          return LogDetailData(
            fields: buildGunLogFields(item),
            photoUrls: resolveLogPhotoUrls(item.photos),
            issueVoucherPath: _issueVoucherPath(
              item.issueVoucher,
              item.issueVoucherDownloadUrl,
              item.issueVoucherUrl,
              ApiEndpoints.gunLogIssueVoucher(args.id),
            ),
            issueVoucherFileName: _issueVoucherFileName(
              item.issueVoucher,
              args.category,
              args.id,
            ),
          );
      }
    });

String? _issueVoucherPath(
  String? issueVoucher,
  String? issueVoucherDownloadUrl,
  String? issueVoucherUrl,
  String fallbackPath,
) {
  if (issueVoucherDownloadUrl != null && issueVoucherDownloadUrl.isNotEmpty) {
    return issueVoucherDownloadUrl;
  }
  if (issueVoucher != null && issueVoucher.isNotEmpty) return fallbackPath;
  if (issueVoucherUrl != null && issueVoucherUrl.isNotEmpty) return issueVoucherUrl;
  return null;
}

String _issueVoucherFileName(
  String? issueVoucher,
  LogCategory category,
  int id,
) {
  if (issueVoucher != null && issueVoucher.isNotEmpty) return issueVoucher;
  return '${category.path}-issue-voucher-$id.pdf';
}

Future<void> deleteCategoryLog(WidgetRef ref, LogCategory category, int id) async {
  switch (category) {
    case LogCategory.vehicle:
      await ref.read(vehicleLogRepositoryProvider).deleteVehicleLog(id);
    case LogCategory.eeMech:
      await ref.read(eeMechLogRepositoryProvider).deleteEeMechLog(id);
    case LogCategory.tcm:
      await ref.read(tcmLogRepositoryProvider).deleteTcmLog(id);
    case LogCategory.opto:
      await ref.read(optoLogRepositoryProvider).deleteOptoLog(id);
    case LogCategory.nsc:
      await ref.read(nscLogRepositoryProvider).deleteNscLog(id);
    case LogCategory.smallArms:
      await ref.read(smallArmsLogRepositoryProvider).deleteSmallArmsLog(id);
    case LogCategory.gun:
      await ref.read(gunLogRepositoryProvider).deleteGunLog(id);
  }
}
