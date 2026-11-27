import 'dart:convert';
import 'dart:math';

import 'package:sqflite/sqflite.dart';

import '../network/api_exception.dart';
import 'app_database.dart';
import 'local_catalog.dart';
import 'local_rules.dart';

class LocalLogRow {
  const LocalLogRow({
    required this.id,
    required this.category,
    required this.payload,
    required this.createdAt,
    required this.updatedAt,
    this.name,
    this.regdNo,
    this.makeAndType,
    this.dateOfIssue,
    this.dateIn,
    this.dateOut,
    this.lastServiceDate,
    this.nextServiceDueDate,
    this.kmIn,
    this.systemName,
    this.partsUsed,
    this.equipmentStatus,
    this.missionReliability,
  });

  final int id;
  final String category;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? name;
  final String? regdNo;
  final String? makeAndType;
  final String? dateOfIssue;
  final String? dateIn;
  final String? dateOut;
  final String? lastServiceDate;
  final String? nextServiceDueDate;
  final int? kmIn;
  final String? systemName;
  final String? partsUsed;
  final String? equipmentStatus;
  final String? missionReliability;

  factory LocalLogRow.fromMap(Map<String, dynamic> map) {
    final payload = jsonDecode(map['payload'] as String) as Map<String, dynamic>;
    payload['id'] = map['id'];
    return LocalLogRow(
      id: (map['id'] as num).toInt(),
      category: map['category'] as String,
      payload: payload,
      name: map['name'] as String?,
      regdNo: map['regd_no'] as String?,
      makeAndType: map['make_and_type'] as String?,
      dateOfIssue: map['date_of_issue'] as String?,
      dateIn: map['date_in'] as String?,
      dateOut: map['date_out'] as String?,
      lastServiceDate: map['last_service_date'] as String?,
      nextServiceDueDate: map['next_service_due_date'] as String?,
      kmIn: (map['km_in'] as num?)?.toInt(),
      systemName: map['system_name'] as String?,
      partsUsed: map['parts_used'] as String?,
      equipmentStatus: map['equipment_status'] as String?,
      missionReliability: map['mission_reliability'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

class LocalPage {
  const LocalPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final List<LocalLogRow> items;
  final int page;
  final int limit;
  final int total;

  int get totalPages => total == 0 ? 1 : ((total + limit - 1) / limit).ceil();
}

class LocalLogStore {
  LocalLogStore._();

  static final LocalLogStore instance = LocalLogStore._();

  Future<Database> get _db => AppDatabase.instance.database;

  Future<LocalPage> listByCategory(
    String category, {
    int page = 1,
    int limit = 10,
  }) async {
    final db = await _db;
    final apiCategory = LocalCatalog.normalizeCategory(category);
    final total = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM logs WHERE category = ?',
            [apiCategory],
          ),
        ) ??
        0;
    final offset = max(0, (page - 1) * limit);
    final rows = await db.query(
      'logs',
      where: 'category = ?',
      whereArgs: [apiCategory],
      orderBy: 'datetime(created_at) DESC, id DESC',
      limit: limit,
      offset: offset,
    );
    return LocalPage(
      items: rows.map(LocalLogRow.fromMap).toList(),
      page: page,
      limit: limit,
      total: total,
    );
  }

  Future<LocalLogRow> getById(int id, {String? category}) async {
    final db = await _db;
    final rows = category == null
        ? await db.query('logs', where: 'id = ?', whereArgs: [id], limit: 1)
        : await db.query(
            'logs',
            where: 'id = ? AND category = ?',
            whereArgs: [id, LocalCatalog.normalizeCategory(category)],
            limit: 1,
          );
    if (rows.isEmpty) {
      throw const ApiException(message: 'Log not found.');
    }
    return LocalLogRow.fromMap(rows.first);
  }

  Future<LocalLogRow> insert(
    String category,
    Map<String, dynamic> payload, {
    int? createdBy,
  }) async {
    final db = await _db;
    final apiCategory = LocalCatalog.normalizeCategory(category);
    final now = DateTime.now().toUtc().toIso8601String();
    payload['createdAt'] = payload['createdAt'] ?? now;
    payload['updatedAt'] = now;
    payload['createdBy'] = createdBy ?? payload['createdBy'];

    final id = await db.insert(
      'logs',
      AppDatabase.rowFromPayload(apiCategory, payload, createdBy: createdBy),
    );
    payload['id'] = id;
    await db.update(
      'logs',
      {
        'payload': jsonEncode(payload),
        'updated_at': now,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return getById(id, category: apiCategory);
  }

  Future<LocalLogRow> update(
    int id,
    String category,
    Map<String, dynamic> payload, {
    int? createdBy,
  }) async {
    final existing = await getById(id, category: category);
    final merged = Map<String, dynamic>.from(existing.payload)..addAll(payload);
    merged['id'] = id;
    merged['createdAt'] = existing.payload['createdAt'] ?? existing.createdAt.toIso8601String();
    merged['updatedAt'] = DateTime.now().toUtc().toIso8601String();
    merged['createdBy'] = createdBy ?? existing.payload['createdBy'];

    final db = await _db;
    await db.update(
      'logs',
      AppDatabase.rowFromPayload(
        existing.category,
        merged,
        createdBy: createdBy,
      ),
      where: 'id = ?',
      whereArgs: [id],
    );
    return getById(id, category: existing.category);
  }

  Future<void> delete(int id, String category) async {
    await getById(id, category: category);
    final db = await _db;
    await db.delete(
      'logs',
      where: 'id = ? AND category = ?',
      whereArgs: [id, LocalCatalog.normalizeCategory(category)],
    );
  }

  Future<List<LocalLogRow>> allLogs({String? category}) async {
    final db = await _db;
    final rows = category == null
        ? await db.query('logs', orderBy: 'datetime(created_at) DESC, id DESC')
        : await db.query(
            'logs',
            where: 'category = ?',
            whereArgs: [LocalCatalog.normalizeCategory(category)],
            orderBy: 'datetime(created_at) DESC, id DESC',
          );
    return rows.map(LocalLogRow.fromMap).toList();
  }

  Future<List<EquipmentSnapshot>> latestEquipment({String? category}) async {
    final logs = await allLogs(category: category);
    final grouped = <String, List<LocalLogRow>>{};
    for (final log in logs) {
      final key = '${log.category}|${(log.regdNo ?? '').trim().toLowerCase()}';
      if ((log.regdNo ?? '').trim().isEmpty) continue;
      grouped.putIfAbsent(key, () => []).add(log);
    }

    final snapshots = <EquipmentSnapshot>[];
    for (final visits in grouped.values) {
      visits.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final latest = visits.first;
      final previous = visits.length > 1 ? visits[1] : null;
      snapshots.add(
        EquipmentSnapshot(
          category: latest.category,
          name: latest.name ?? '',
          regdNo: latest.regdNo ?? '',
          equipmentStatus: latest.equipmentStatus ?? '',
          missionReliability: latest.missionReliability ?? '',
          payload: latest.payload,
          dateOfIssue: latest.dateOfIssue,
          kmIn: latest.kmIn,
          lastServiceDate: latest.lastServiceDate,
          nextServiceDueDate: latest.nextServiceDueDate,
          lastServiceKm: previous?.kmIn ?? 0,
          systemName: latest.systemName,
          partsUsed: latest.partsUsed,
          makeAndType: latest.makeAndType,
          unit: LocalCatalog.asString(latest.payload['unit']),
          quarterOfLife: LocalCatalog.asString(latest.payload['quarterOfLife']),
          lastStripInspection:
              LocalCatalog.asString(latest.payload['lastStripInspection']),
          nextStripInspectionDueDate: LocalCatalog.asString(
            latest.payload['nextStripInspectionDueDate'],
          ),
          mtbf: LocalCatalog.asString(latest.payload['mtbf']),
          mttr: LocalCatalog.asString(latest.payload['mttr'] ?? latest.payload['ttr']),
          mkbf: LocalCatalog.asString(latest.payload['mkbf']),
          hoursRun: LocalCatalog.asString(latest.payload['hoursRun']),
        ),
      );
    }
    return snapshots;
  }

  Future<List<LocalLogRow>> searchByRegd({
    required String category,
    required String regdNo,
  }) async {
    final db = await _db;
    final rows = await db.query(
      'logs',
      where: 'category = ? AND LOWER(TRIM(regd_no)) = ?',
      whereArgs: [
        LocalCatalog.normalizeCategory(category),
        regdNo.trim().toLowerCase(),
      ],
      orderBy: 'datetime(created_at) DESC, id DESC',
    );
    return rows.map(LocalLogRow.fromMap).toList();
  }
}
