import '../../../../core/local/local_log_payloads.dart';
import '../../../../core/local/local_log_store.dart';
import '../../../../core/network/api_client.dart';
import '../models/ee_mech_log_models.dart';
import '../models/gun_log_models.dart';
import '../models/nsc_log_models.dart';
import '../models/opto_log_models.dart';
import '../models/small_arms_log_models.dart';
import '../models/tcm_log_models.dart';
import '../models/vehicle_log_models.dart';

class CategoryLogLocalDataSource {
  CategoryLogLocalDataSource(this._sessionStorage);

  final SessionStorage _sessionStorage;
  final LocalLogStore _store = LocalLogStore.instance;

  Future<int?> _userId() async {
    final user = await _sessionStorage.readUser();
    return user?.id;
  }

  Future<LocalAttachments> _attachments({
    required dynamic request,
    Map<String, dynamic>? existing,
  }) {
    return LocalLogPayloads.saveAttachments(
      photos: request.photos,
      issueVoucher: request.issueVoucher,
      existingPhotos: (existing?['photos'] as List?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
      existingVoucher: existing?['issueVoucher'] as String?,
      existingVoucherUrl:
          existing?['issueVoucherUrl'] as String? ??
          existing?['issueVoucherDownloadUrl'] as String?,
    );
  }

  Future<VehicleLogItem> createVehicleLog(VehicleLogRequest request) async {
    final files = await _attachments(request: request);
    final row = await _store.insert(
      'B_VEH',
      LocalLogPayloads.vehicle(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return VehicleLogItem.fromJson(row.payload);
  }

  Future<VehicleLogsResult> fetchVehicleLogs({int page = 1, int limit = 10}) async {
    final result = await _store.listByCategory('B_VEH', page: page, limit: limit);
    return VehicleLogsResult(
      vehicleLogs: result.items.map((row) => VehicleLogItem.fromJson(row.payload)).toList(),
      page: result.page,
      limit: result.limit,
      total: result.total,
      totalPages: result.totalPages,
    );
  }

  Future<VehicleLogItem> fetchVehicleLogById(int id) async {
    final row = await _store.getById(id, category: 'B_VEH');
    return VehicleLogItem.fromJson(row.payload);
  }

  Future<VehicleLogItem> updateVehicleLog(int id, VehicleLogRequest request) async {
    final existing = await _store.getById(id, category: 'B_VEH');
    final files = await _attachments(request: request, existing: existing.payload);
    final row = await _store.update(
      id,
      'B_VEH',
      LocalLogPayloads.vehicle(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return VehicleLogItem.fromJson(row.payload);
  }

  Future<void> deleteVehicleLog(int id) => _store.delete(id, 'B_VEH');

  Future<EeMechLogItem> createEeMechLog(EeMechLogRequest request) async {
    final files = await _attachments(request: request);
    final row = await _store.insert(
      'EE_MECH',
      LocalLogPayloads.eeMech(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return EeMechLogItem.fromJson(row.payload);
  }

  Future<EeMechLogsResult> fetchEeMechLogs({int page = 1, int limit = 10}) async {
    final result = await _store.listByCategory('EE_MECH', page: page, limit: limit);
    return EeMechLogsResult(
      eeMechLogs: result.items.map((row) => EeMechLogItem.fromJson(row.payload)).toList(),
      page: result.page,
      limit: result.limit,
      total: result.total,
      totalPages: result.totalPages,
    );
  }

  Future<EeMechLogItem> fetchEeMechLogById(int id) async {
    return EeMechLogItem.fromJson((await _store.getById(id, category: 'EE_MECH')).payload);
  }

  Future<EeMechLogItem> updateEeMechLog(int id, EeMechLogRequest request) async {
    final existing = await _store.getById(id, category: 'EE_MECH');
    final files = await _attachments(request: request, existing: existing.payload);
    final row = await _store.update(
      id,
      'EE_MECH',
      LocalLogPayloads.eeMech(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return EeMechLogItem.fromJson(row.payload);
  }

  Future<void> deleteEeMechLog(int id) => _store.delete(id, 'EE_MECH');

  Future<TcmLogItem> createTcmLog(TcmLogRequest request) async {
    final files = await _attachments(request: request);
    final row = await _store.insert(
      'TCM',
      LocalLogPayloads.tcm(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return TcmLogItem.fromJson(row.payload);
  }

  Future<TcmLogsResult> fetchTcmLogs({int page = 1, int limit = 10}) async {
    final result = await _store.listByCategory('TCM', page: page, limit: limit);
    return TcmLogsResult(
      tcmLogs: result.items.map((row) => TcmLogItem.fromJson(row.payload)).toList(),
      page: result.page,
      limit: result.limit,
      total: result.total,
      totalPages: result.totalPages,
    );
  }

  Future<TcmLogItem> fetchTcmLogById(int id) async {
    return TcmLogItem.fromJson((await _store.getById(id, category: 'TCM')).payload);
  }

  Future<TcmLogItem> updateTcmLog(int id, TcmLogRequest request) async {
    final existing = await _store.getById(id, category: 'TCM');
    final files = await _attachments(request: request, existing: existing.payload);
    final row = await _store.update(
      id,
      'TCM',
      LocalLogPayloads.tcm(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return TcmLogItem.fromJson(row.payload);
  }

  Future<void> deleteTcmLog(int id) => _store.delete(id, 'TCM');

  Future<OptoLogItem> createOptoLog(OptoLogRequest request) async {
    final files = await _attachments(request: request);
    final row = await _store.insert(
      'OPTO',
      LocalLogPayloads.opto(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return OptoLogItem.fromJson(row.payload);
  }

  Future<OptoLogsResult> fetchOptoLogs({int page = 1, int limit = 10}) async {
    final result = await _store.listByCategory('OPTO', page: page, limit: limit);
    return OptoLogsResult(
      optoLogs: result.items.map((row) => OptoLogItem.fromJson(row.payload)).toList(),
      page: result.page,
      limit: result.limit,
      total: result.total,
      totalPages: result.totalPages,
    );
  }

  Future<OptoLogItem> fetchOptoLogById(int id) async {
    return OptoLogItem.fromJson((await _store.getById(id, category: 'OPTO')).payload);
  }

  Future<OptoLogItem> updateOptoLog(int id, OptoLogRequest request) async {
    final existing = await _store.getById(id, category: 'OPTO');
    final files = await _attachments(request: request, existing: existing.payload);
    final row = await _store.update(
      id,
      'OPTO',
      LocalLogPayloads.opto(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return OptoLogItem.fromJson(row.payload);
  }

  Future<void> deleteOptoLog(int id) => _store.delete(id, 'OPTO');

  Future<NscLogItem> createNscLog(NscLogRequest request) async {
    final files = await _attachments(request: request);
    final row = await _store.insert(
      'NSC',
      LocalLogPayloads.nsc(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return NscLogItem.fromJson(row.payload);
  }

  Future<NscLogsResult> fetchNscLogs({int page = 1, int limit = 10}) async {
    final result = await _store.listByCategory('NSC', page: page, limit: limit);
    return NscLogsResult(
      nscLogs: result.items.map((row) => NscLogItem.fromJson(row.payload)).toList(),
      page: result.page,
      limit: result.limit,
      total: result.total,
      totalPages: result.totalPages,
    );
  }

  Future<NscLogItem> fetchNscLogById(int id) async {
    return NscLogItem.fromJson((await _store.getById(id, category: 'NSC')).payload);
  }

  Future<NscLogItem> updateNscLog(int id, NscLogRequest request) async {
    final existing = await _store.getById(id, category: 'NSC');
    final files = await _attachments(request: request, existing: existing.payload);
    final row = await _store.update(
      id,
      'NSC',
      LocalLogPayloads.nsc(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return NscLogItem.fromJson(row.payload);
  }

  Future<void> deleteNscLog(int id) => _store.delete(id, 'NSC');

  Future<SmallArmsLogItem> createSmallArmsLog(SmallArmsLogRequest request) async {
    final files = await _attachments(request: request);
    final row = await _store.insert(
      'SMALL_ARMS',
      LocalLogPayloads.smallArms(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return SmallArmsLogItem.fromJson(row.payload);
  }

  Future<SmallArmsLogsResult> fetchSmallArmsLogs({int page = 1, int limit = 10}) async {
    final result = await _store.listByCategory('SMALL_ARMS', page: page, limit: limit);
    return SmallArmsLogsResult(
      smallArmsLogs:
          result.items.map((row) => SmallArmsLogItem.fromJson(row.payload)).toList(),
      page: result.page,
      limit: result.limit,
      total: result.total,
      totalPages: result.totalPages,
    );
  }

  Future<SmallArmsLogItem> fetchSmallArmsLogById(int id) async {
    return SmallArmsLogItem.fromJson(
      (await _store.getById(id, category: 'SMALL_ARMS')).payload,
    );
  }

  Future<SmallArmsLogItem> updateSmallArmsLog(
    int id,
    SmallArmsLogRequest request,
  ) async {
    final existing = await _store.getById(id, category: 'SMALL_ARMS');
    final files = await _attachments(request: request, existing: existing.payload);
    final row = await _store.update(
      id,
      'SMALL_ARMS',
      LocalLogPayloads.smallArms(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return SmallArmsLogItem.fromJson(row.payload);
  }

  Future<void> deleteSmallArmsLog(int id) => _store.delete(id, 'SMALL_ARMS');

  Future<GunLogItem> createGunLog(GunLogRequest request) async {
    final files = await _attachments(request: request);
    final row = await _store.insert(
      'GUN',
      LocalLogPayloads.gun(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return GunLogItem.fromJson(row.payload);
  }

  Future<GunLogsResult> fetchGunLogs({int page = 1, int limit = 10}) async {
    final result = await _store.listByCategory('GUN', page: page, limit: limit);
    return GunLogsResult(
      gunLogs: result.items.map((row) => GunLogItem.fromJson(row.payload)).toList(),
      page: result.page,
      limit: result.limit,
      total: result.total,
      totalPages: result.totalPages,
    );
  }

  Future<GunLogItem> fetchGunLogById(int id) async {
    return GunLogItem.fromJson((await _store.getById(id, category: 'GUN')).payload);
  }

  Future<GunLogItem> updateGunLog(int id, GunLogRequest request) async {
    final existing = await _store.getById(id, category: 'GUN');
    final files = await _attachments(request: request, existing: existing.payload);
    final row = await _store.update(
      id,
      'GUN',
      LocalLogPayloads.gun(request, files, createdBy: await _userId()),
      createdBy: await _userId(),
    );
    return GunLogItem.fromJson(row.payload);
  }

  Future<void> deleteGunLog(int id) => _store.delete(id, 'GUN');
}
