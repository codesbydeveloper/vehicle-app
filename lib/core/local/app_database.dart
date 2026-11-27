import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _db;
  Future<Database>? _opening;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _opening ??= _open();
    return _opening!;
  }

  Future<void> init() async {
    await database;
  }

  Future<Database> _open() async {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'red_horns_eagles.db');

    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (database, version) async {
        await _createTables(database);
        await _seedUsers(database);
        await _seedLogs(database);
      },
    );

    await _ensureUsers(db);
    _db = db;
    return db;
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        rank TEXT,
        service_number TEXT,
        unit TEXT,
        designation TEXT,
        username TEXT NOT NULL UNIQUE,
        email TEXT,
        phone_number TEXT,
        profile_photo TEXT,
        password TEXT NOT NULL,
        push_notifications INTEGER NOT NULL DEFAULT 1,
        offline_sync INTEGER NOT NULL DEFAULT 1,
        role TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        payload TEXT NOT NULL,
        name TEXT,
        regd_no TEXT,
        make_and_type TEXT,
        date_of_issue TEXT,
        date_in TEXT,
        date_out TEXT,
        last_service_date TEXT,
        next_service_due_date TEXT,
        km_in INTEGER,
        system_name TEXT,
        parts_used TEXT,
        equipment_status TEXT,
        mission_reliability TEXT,
        created_by INTEGER,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_logs_category ON logs(category)');
    await db.execute('CREATE INDEX idx_logs_regd ON logs(category, regd_no)');
  }

  Future<void> _ensureUsers(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM users'),
    );
    if (count == 0) {
      await _seedUsers(db);
    }
  }

  Future<void> _seedUsers(Database db) async {
    const now = '2026-09-24T10:00:00.000Z';
    await db.insert('users', {
      'id': 1,
      'name': 'Workshop Officer',
      'rank': 'Maj',
      'service_number': 'IC-78421',
      'unit': '621 EME BN — Red Horns Eagles',
      'designation': 'Workshop Officer',
      'username': 'wksp_offr',
      'email': 'wksp.offr@eme.army.mil',
      'phone_number': '+91 98765 43210',
      'profile_photo': null,
      'password': '1234',
      'push_notifications': 1,
      'offline_sync': 1,
      'role': 'admin',
      'created_at': now,
      'updated_at': now,
    });
    await db.insert('users', {
      'id': 2,
      'name': 'Unit User',
      'rank': 'Unit',
      'service_number': 'UNIT-001',
      'unit': '621 EME BN — Red Horns Eagles',
      'designation': 'Unit',
      'username': 'Unit',
      'email': 'unit@eme.army.mil',
      'phone_number': '',
      'profile_photo': null,
      'password': '123',
      'push_notifications': 1,
      'offline_sync': 1,
      'role': 'user',
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> _seedLogs(Database db) async {
    final existing = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM logs'),
    );
    if (existing != null && existing > 0) return;

    final raw = await rootBundle.loadString('assets/seed/api-responses.txt');
    final blocks = _extractJsonObjects(raw);

    const mapping = <String, String>{
      'vehicleLogs': 'B_VEH',
      'eeMechLogs': 'EE_MECH',
      'tcmLogs': 'TCM',
      'optoLogs': 'OPTO',
      'nscLogs': 'NSC',
      'smallArmsLogs': 'SMALL_ARMS',
      'gunLogs': 'GUN',
    };

    for (final block in blocks) {
      final data = block['data'];
      if (data is! Map) continue;
      final dataMap = Map<String, dynamic>.from(data);

      for (final entry in mapping.entries) {
        final items = dataMap[entry.key];
        if (items is! List) continue;
        for (final item in items.whereType<Map>()) {
          await insertSeedLog(db, entry.value, Map<String, dynamic>.from(item));
        }
      }
    }
  }

  Future<void> insertSeedLog(
    Database db,
    String category,
    Map<String, dynamic> payload,
  ) async {
    payload.remove('id');
    payload['photos'] = const <String>[];
    payload['issueVoucher'] = null;
    payload['issueVoucherUrl'] = null;
    payload['issueVoucherDownloadUrl'] = null;

    final row = rowFromPayload(category, payload);
    final id = await db.insert('logs', row);
    payload['id'] = id;
    await db.update(
      'logs',
      {'payload': jsonEncode(payload)},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Map<String, Object?> rowFromPayload(
    String category,
    Map<String, dynamic> payload, {
    int? createdBy,
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    final name = _firstText(payload, const [
      'vehicle',
      'nomenclature',
      'gunType',
      'equipmentName',
    ]);
    final regdNo = _firstText(payload, const [
      'baVehicleNumber',
      'regdNo',
      'registrationNo',
    ]);
    final dateOfIssue = _firstText(payload, const [
      'dateOfIssue',
      'dateOfInduction',
    ]);
    final lastService = _firstText(payload, const [
      'lastServiceDate',
      'lastStripInspection',
      'dateOut',
    ]);
    final nextService = _firstText(payload, const [
      'nextServiceDueDate',
    ]);
    final parts = _firstText(payload, const [
      'partsUsed',
      'parts',
      'defect',
    ]);

    return {
      'category': category,
      'payload': jsonEncode(payload),
      'name': name,
      'regd_no': regdNo,
      'make_and_type': _firstText(payload, const ['makeAndType']),
      'date_of_issue': dateOfIssue,
      'date_in': _firstText(payload, const ['dateIn']),
      'date_out': _firstText(payload, const ['dateOut']),
      'last_service_date': lastService,
      'next_service_due_date': nextService,
      'km_in': (payload['kmIn'] as num?)?.toInt(),
      'system_name': _firstText(payload, const ['systemName']),
      'parts_used': parts,
      'equipment_status': _firstText(payload, const ['equipmentStatus']) ?? '',
      'mission_reliability':
          _firstText(payload, const ['missionReliability']) ?? '',
      'created_by': createdBy ?? (payload['createdBy'] as num?)?.toInt(),
      'created_at': payload['createdAt'] as String? ?? now,
      'updated_at': payload['updatedAt'] as String? ?? now,
    };
  }

  static String? _firstText(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;
      if (value is List) {
        final joined = value
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .join(', ');
        if (joined.isNotEmpty) return joined;
        continue;
      }
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  static List<Map<String, dynamic>> _extractJsonObjects(String text) {
    final results = <Map<String, dynamic>>[];
    var index = 0;
    while (index < text.length) {
      if (text[index] != '{') {
        index++;
        continue;
      }
      final end = _matchingBrace(text, index);
      if (end == -1) break;
      try {
        final decoded = jsonDecode(text.substring(index, end + 1));
        if (decoded is Map<String, dynamic>) {
          results.add(decoded);
        } else if (decoded is Map) {
          results.add(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {}
      index = end + 1;
    }
    return results;
  }

  static int _matchingBrace(String text, int start) {
    var depth = 0;
    var inString = false;
    var escape = false;
    for (var i = start; i < text.length; i++) {
      final char = text[i];
      if (inString) {
        if (escape) {
          escape = false;
        } else if (char == '\\') {
          escape = true;
        } else if (char == '"') {
          inString = false;
        }
        continue;
      }
      if (char == '"') {
        inString = true;
        continue;
      }
      if (char == '{') depth++;
      if (char == '}') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }
}
