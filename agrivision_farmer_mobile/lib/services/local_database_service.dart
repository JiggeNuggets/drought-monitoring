import 'package:agrivision_farmer_mobile/models/analysis_result.dart';
import 'package:agrivision_farmer_mobile/models/farmer_profile.dart';
import 'package:agrivision_farmer_mobile/models/soil_condition.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDatabaseService {
  static const _databaseName = 'agrivision_farmer.db';
  static const _databaseVersion = 1;
  static const _profileTable = 'farmer_profile';
  static const _scanRecordsTable = 'scan_records';

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }

    final databasePath = await getDatabasesPath();
    final path = p.join(databasePath, _databaseName);
    final opened = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDatabase,
    );
    _database = opened;
    return opened;
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_profileTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone_number TEXT NOT NULL,
        email_address TEXT NOT NULL,
        field_location TEXT NOT NULL,
        password TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $_scanRecordsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        request_id TEXT,
        timestamp TEXT NOT NULL,
        condition TEXT NOT NULL,
        confidence_percent REAL NOT NULL,
        field_location TEXT,
        image_path TEXT,
        image_url TEXT,
        risk_level_text TEXT,
        recommendation_text TEXT,
        insight_text TEXT,
        action_priority_text TEXT,
        next_scan_suggestion_text TEXT,
        confidence_note_text TEXT,
        limitation_note_text TEXT,
        source TEXT
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_scan_records_timestamp ON $_scanRecordsTable(timestamp)',
    );
    await db.execute(
      'CREATE INDEX idx_scan_records_request_id ON $_scanRecordsTable(request_id)',
    );
  }

  Future<FarmerProfile?> loadProfile() async {
    final db = await database;
    final rows = await db.query(_profileTable, orderBy: 'id DESC', limit: 1);
    if (rows.isEmpty) {
      return null;
    }
    return _profileFromRow(rows.first);
  }

  Future<void> saveProfile(FarmerProfile profile) async {
    final db = await database;
    final existing = await db.query(_profileTable, columns: ['id'], limit: 1);
    final now = DateTime.now().toUtc().toIso8601String();

    // Local-demo account storage only. Do not treat this as production auth.
    final row = {
      'name': profile.name,
      'phone_number': profile.phoneNumber,
      'email_address': profile.emailAddress,
      'field_location': profile.fieldLocation,
      'password': profile.password,
      'updated_at': now,
    };

    if (existing.isEmpty) {
      await db.insert(_profileTable, {...row, 'created_at': now});
      return;
    }

    await db.update(
      _profileTable,
      row,
      where: 'id = ?',
      whereArgs: [existing.first['id']],
    );
  }

  Future<List<AnalysisResult>> loadHistory() async {
    final db = await database;
    final rows = await db.query(_scanRecordsTable, orderBy: 'timestamp DESC');
    return rows.map(_analysisResultFromRow).toList();
  }

  Future<void> saveScanResult(AnalysisResult result) async {
    final db = await database;
    await _upsertScanResult(db, result);
    await _trimHistory(db);
  }

  Future<void> saveHistory(List<AnalysisResult> history) async {
    final db = await database;
    final batch = db.batch();
    final uniqueHistory = _deduplicateScanResults(history);
    for (final result in uniqueHistory) {
      final existingId = await _findExistingScanId(db, result);
      final row = _scanRecordToRow(result);
      if (existingId == null) {
        batch.insert(_scanRecordsTable, row);
      } else {
        batch.update(
          _scanRecordsTable,
          row,
          where: 'id = ?',
          whereArgs: [existingId],
        );
      }
    }
    await batch.commit(noResult: true);
    await _trimHistory(db);
  }

  Future<void> deleteScanResult(AnalysisResult result) async {
    final db = await database;
    final existingId = await _findExistingScanId(db, result);
    if (existingId == null) {
      return;
    }
    await db.delete(
      _scanRecordsTable,
      where: 'id = ?',
      whereArgs: [existingId],
    );
  }

  Future<void> clearScanHistory() async {
    final db = await database;
    await db.delete(_scanRecordsTable);
  }

  Future<void> _upsertScanResult(Database db, AnalysisResult result) async {
    final existingId = await _findExistingScanId(db, result);
    final row = _scanRecordToRow(result);
    if (existingId == null) {
      await db.insert(_scanRecordsTable, row);
      return;
    }

    await db.update(
      _scanRecordsTable,
      row,
      where: 'id = ?',
      whereArgs: [existingId],
    );
  }

  Future<int?> _findExistingScanId(Database db, AnalysisResult result) async {
    final requestId = result.requestId.trim();
    List<Map<String, Object?>> rows;

    if (requestId.isNotEmpty) {
      rows = await db.query(
        _scanRecordsTable,
        columns: ['id'],
        where: 'request_id = ?',
        whereArgs: [requestId],
        limit: 1,
      );
    } else {
      rows = await db.query(
        _scanRecordsTable,
        columns: ['id'],
        where:
            "(request_id IS NULL OR request_id = '') "
            'AND timestamp = ? AND IFNULL(image_path, "") = ? '
            'AND condition = ?',
        whereArgs: [
          result.timestamp.toIso8601String(),
          result.imagePath,
          result.condition.name,
        ],
        limit: 1,
      );
    }

    if (rows.isEmpty) {
      return null;
    }
    return rows.first['id'] as int?;
  }

  Future<void> _trimHistory(Database db) async {
    final extraRows = await db.query(
      _scanRecordsTable,
      columns: ['id'],
      orderBy: 'timestamp DESC',
      limit: -1,
      offset: 50,
    );
    if (extraRows.isEmpty) {
      return;
    }

    final ids = extraRows.map((row) => row['id']).whereType<int>().toList();
    final placeholders = List.filled(ids.length, '?').join(',');
    await db.delete(
      _scanRecordsTable,
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
  }

  FarmerProfile _profileFromRow(Map<String, Object?> row) {
    return FarmerProfile(
      name: row['name'] as String? ?? '',
      phoneNumber: row['phone_number'] as String? ?? '',
      emailAddress: row['email_address'] as String? ?? '',
      fieldLocation: row['field_location'] as String? ?? '',
      password: row['password'] as String? ?? '',
    );
  }

  AnalysisResult _analysisResultFromRow(Map<String, Object?> row) {
    final confidence = row['confidence_percent'];
    final timestampText = row['timestamp'] as String? ?? '';
    return AnalysisResult(
      requestId: row['request_id'] as String? ?? '',
      timestamp: DateTime.tryParse(timestampText) ?? DateTime.now(),
      condition: SoilCondition.fromApi(row['condition'] as String? ?? ''),
      confidencePercent: confidence is num
          ? confidence.round().clamp(0, 100).toInt()
          : 0,
      fieldLocation: row['field_location'] as String? ?? '',
      imagePath: row['image_path'] as String? ?? '',
      imageUrl: row['image_url'] as String?,
      riskLevelText: row['risk_level_text'] as String?,
      recommendationText: row['recommendation_text'] as String?,
      insightText: row['insight_text'] as String?,
      actionPriorityText: row['action_priority_text'] as String?,
      nextScanSuggestionText: row['next_scan_suggestion_text'] as String?,
      confidenceNoteText: row['confidence_note_text'] as String?,
      limitationNoteText: row['limitation_note_text'] as String?,
    );
  }

  Map<String, Object?> _scanRecordToRow(AnalysisResult result) {
    final requestId = result.requestId.trim();
    return {
      'request_id': requestId.isEmpty ? null : requestId,
      'timestamp': result.timestamp.toIso8601String(),
      'condition': result.condition.name,
      'confidence_percent': result.confidencePercent,
      'field_location': result.fieldLocation,
      'image_path': result.imagePath,
      'image_url': result.imageUrl,
      'risk_level_text': result.riskLevelText,
      'recommendation_text': result.recommendationText,
      'insight_text': result.insightText,
      'action_priority_text': result.actionPriorityText,
      'next_scan_suggestion_text': result.nextScanSuggestionText,
      'confidence_note_text': result.confidenceNoteText,
      'limitation_note_text': result.limitationNoteText,
      'source': null,
    };
  }

  List<AnalysisResult> _deduplicateScanResults(List<AnalysisResult> history) {
    final byKey = <String, AnalysisResult>{};
    for (final result in history) {
      byKey[_scanKey(result)] = result;
    }

    final values = byKey.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return values;
  }

  String _scanKey(AnalysisResult result) {
    final requestId = result.requestId.trim();
    if (requestId.isNotEmpty) {
      return 'request:$requestId';
    }
    return 'fallback:${result.timestamp.toIso8601String()}'
        '|${result.imagePath}|${result.condition.name}';
  }
}
