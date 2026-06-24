import 'dart:convert';

import 'package:agrivision_farmer_mobile/models/analysis_result.dart';
import 'package:agrivision_farmer_mobile/models/farmer_profile.dart';
import 'package:agrivision_farmer_mobile/services/local_database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _profileKey = 'farmer_profile';
  static const _loggedInKey = 'is_logged_in';
  static const _historyKey = 'scan_history';
  static const _backendUrlKey = 'backend_url';
  static const _sqliteMigrationCompletedKey = 'sqlite_migration_completed';

  static Future<void>? _migrationFuture;

  final LocalDatabaseService _database = LocalDatabaseService();

  static const defaultBackendUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  Future<FarmerProfile?> loadProfile() async {
    await _ensureMigrated();
    return _database.loadProfile();
  }

  Future<void> saveProfile(FarmerProfile profile) async {
    await _ensureMigrated();
    await _database.saveProfile(profile);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loggedInKey) ?? false;
  }

  Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, value);
  }

  Future<String> loadBackendUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(_backendUrlKey);
    if (savedUrl != null && savedUrl.trim().isNotEmpty) {
      return savedUrl;
    }
    return defaultBackendUrl;
  }

  Future<void> saveBackendUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_backendUrlKey, url);
  }

  Future<List<AnalysisResult>> loadHistory() async {
    await _ensureMigrated();
    return _database.loadHistory();
  }

  Future<void> saveHistory(List<AnalysisResult> history) async {
    await _ensureMigrated();
    await _database.saveHistory(history);
  }

  Future<void> saveScanResult(AnalysisResult result) async {
    await _ensureMigrated();
    await _database.saveScanResult(result);
  }

  Future<void> deleteHistoryResult(AnalysisResult result) async {
    await _ensureMigrated();
    await _database.deleteScanResult(result);
  }

  Future<void> clearScanHistory() async {
    await _ensureMigrated();
    await _database.clearScanHistory();
  }

  Future<void> _ensureMigrated() {
    _migrationFuture ??= _migrateSharedPreferencesToSqlite();
    return _migrationFuture!;
  }

  Future<void> _migrateSharedPreferencesToSqlite() async {
    final prefs = await SharedPreferences.getInstance();
    final migrationCompleted =
        prefs.getBool(_sqliteMigrationCompletedKey) ?? false;
    if (migrationCompleted) {
      return;
    }

    final legacyProfile = _readLegacyProfile(prefs);
    if (legacyProfile != null) {
      await _database.saveProfile(legacyProfile);
    }

    final legacyHistory = _readLegacyHistory(prefs);
    if (legacyHistory.isNotEmpty) {
      await _database.saveHistory(legacyHistory);
    }

    await prefs.setBool(_sqliteMigrationCompletedKey, true);
  }

  FarmerProfile? _readLegacyProfile(SharedPreferences prefs) {
    final profileJson = prefs.getString(_profileKey);
    if (profileJson == null) {
      return null;
    }

    try {
      final decoded = jsonDecode(profileJson);
      if (decoded is Map) {
        return FarmerProfile.fromJson(decoded.cast<String, Object?>());
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  List<AnalysisResult> _readLegacyHistory(SharedPreferences prefs) {
    final raw = prefs.getString(_historyKey);
    if (raw == null) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [];
      }

      return decoded
          .map(_readLegacyHistoryItem)
          .whereType<AnalysisResult>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  AnalysisResult? _readLegacyHistoryItem(Object? item) {
    if (item is! Map) {
      return null;
    }

    final json = item.cast<String, Object?>();
    final timestamp = DateTime.tryParse(json['timestamp'] as String? ?? '');
    final condition = json['condition'] as String? ?? '';
    final confidence = json['confidencePercent'];

    if (timestamp == null || condition.trim().isEmpty || confidence is! num) {
      return null;
    }

    return AnalysisResult.fromJson(json);
  }
}
