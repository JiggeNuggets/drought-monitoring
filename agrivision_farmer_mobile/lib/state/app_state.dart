import 'package:agrivision_farmer_mobile/models/analysis_result.dart';
import 'package:agrivision_farmer_mobile/models/farmer_profile.dart';
import 'package:agrivision_farmer_mobile/services/offline_soil_classifier.dart';
import 'package:agrivision_farmer_mobile/services/soil_image_validator.dart';
import 'package:agrivision_farmer_mobile/services/soil_api_service.dart';
import 'package:agrivision_farmer_mobile/services/storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

enum BackendStatus { checking, online, offline }

class AppState extends ChangeNotifier {
  static const _minimumAcceptedConfidencePercent = 45;

  final StorageService _storage = StorageService();
  final OfflineSoilClassifier _offlineClassifier = OfflineSoilClassifier();
  final SoilImageValidator _soilImageValidator = SoilImageValidator();

  bool _initialized = false;
  bool _isLoggedIn = false;
  bool _isAnalyzing = false;
  BackendStatus _backendStatus = BackendStatus.checking;
  FarmerProfile? _profile;
  AnalysisResult? _latestResult;
  List<AnalysisResult> _history = [];
  String _backendUrl = StorageService.defaultBackendUrl;
  String? _errorMessage;
  bool _lastScanUsedOfflineAi = false;

  bool get initialized => _initialized;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAnalyzing => _isAnalyzing;
  BackendStatus get backendStatus => _backendStatus;
  FarmerProfile? get profile => _profile;
  AnalysisResult? get latestResult => _latestResult;
  List<AnalysisResult> get history => _history;
  String get backendUrl => _backendUrl;
  String? get errorMessage => _errorMessage;
  bool get offlineAiAvailable => true;
  bool get lastScanUsedOfflineAi => _lastScanUsedOfflineAi;

  Future<void> initialize() async {
    _profile = await _storage.loadProfile();
    if (_profile != null && !_profile!.isComplete) {
      _profile = null;
      await _storage.setLoggedIn(false);
    }
    _isLoggedIn = _profile != null && await _storage.isLoggedIn();
    _history = await _storage.loadHistory();
    _backendUrl = await _storage.loadBackendUrl();
    _initialized = true;
    notifyListeners();
    await checkBackend();
    await refreshBackendHistory();
  }

  Future<void> checkBackend() async {
    _backendStatus = BackendStatus.checking;
    notifyListeners();

    final service = SoilApiService(_backendUrl);
    final healthy = await service.checkHealth();
    _backendStatus = healthy ? BackendStatus.online : BackendStatus.offline;
    notifyListeners();
  }

  Future<bool> register(FarmerProfile profile) async {
    if (!profile.isComplete) {
      _errorMessage = 'Please complete your farmer profile before continuing.';
      notifyListeners();
      return false;
    }

    _profile = profile;
    _isLoggedIn = true;
    _errorMessage = null;
    await _storage.saveProfile(profile);
    await _storage.setLoggedIn(true);
    notifyListeners();
    return true;
  }

  Future<bool> login({
    required String emailAddress,
    required String password,
  }) async {
    final profile = _profile ?? await _storage.loadProfile();
    if (profile == null || !profile.isComplete) {
      _errorMessage = 'Please register before logging in.';
      notifyListeners();
      return false;
    }

    final emailMatches =
        profile.emailAddress.toLowerCase() == emailAddress.trim().toLowerCase();
    final passwordMatches = profile.password == password;
    if (!emailMatches || !passwordMatches) {
      _errorMessage = 'Email address or password is incorrect.';
      notifyListeners();
      return false;
    }

    _profile = profile;
    _isLoggedIn = true;
    _errorMessage = null;
    await _storage.setLoggedIn(true);
    notifyListeners();
    await refreshBackendHistory();
    return true;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _latestResult = null;
    await _storage.setLoggedIn(false);
    notifyListeners();
  }

  Future<bool> updateProfile(FarmerProfile profile) async {
    if (!profile.isComplete) {
      _errorMessage = 'Please complete your farmer profile before saving.';
      notifyListeners();
      return false;
    }

    _profile = profile;
    _errorMessage = null;
    await _storage.saveProfile(profile);
    notifyListeners();
    return true;
  }

  Future<void> updateBackendUrl(String url) async {
    final cleaned = url.trim().replaceAll(RegExp(r'/$'), '');
    _backendUrl = cleaned.isEmpty ? StorageService.defaultBackendUrl : cleaned;
    await _storage.saveBackendUrl(_backendUrl);
    notifyListeners();
    await checkBackend();
    await refreshBackendHistory();
  }

  Future<void> refreshBackendHistory() async {
    final farmer = _profile;
    if (farmer == null || _backendUrl.trim().isEmpty) {
      return;
    }

    final service = SoilApiService(_backendUrl);
    final backendHistory = await service.fetchScanRecords(farmer);
    if (backendHistory.isEmpty) {
      return;
    }

    _history = _mergeHistory(backendHistory, _history).take(50).toList();
    await _storage.saveHistory(_history);
    notifyListeners();
  }

  Future<AnalysisResult> analyzePhoto(XFile photo) async {
    final farmer = _profile;
    if (farmer == null) {
      throw const SoilApiException('Please log in before scanning soil.');
    }

    _isAnalyzing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _ensurePhotoLooksLikeSoil(photo.path);

      if (_backendStatus == BackendStatus.online &&
          _backendUrl.trim().isNotEmpty) {
        try {
          final service = SoilApiService(_backendUrl);
          final result = await service.analyzeSoil(
            farmer: farmer,
            photo: photo,
          );
          _ensureAcceptedConfidence(result);
          await _saveScanResult(result);
          _backendStatus = BackendStatus.online;
          _lastScanUsedOfflineAi = false;
          return result;
        } on SoilImageValidationException {
          rethrow;
        } catch (_) {
          _backendStatus = BackendStatus.offline;
        }
      }

      final result = await _analyzePhotoOffline(farmer: farmer, photo: photo);
      _ensureAcceptedConfidence(result);
      await _saveScanResult(result);
      _lastScanUsedOfflineAi = true;
      _errorMessage = null;
      return result;
    } catch (error) {
      _errorMessage = error is SoilImageValidationException
          ? null
          : error.toString();
      rethrow;
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  Future<void> _ensurePhotoLooksLikeSoil(String imagePath) async {
    final validation = await _soilImageValidator.validateImage(imagePath);
    if (!validation.accepted) {
      throw const SoilImageValidationException.notClearSoil();
    }
  }

  void _ensureAcceptedConfidence(AnalysisResult result) {
    if (result.confidencePercent < _minimumAcceptedConfidencePercent) {
      throw const SoilImageValidationException.lowConfidence();
    }
  }

  Future<AnalysisResult> _analyzePhotoOffline({
    required FarmerProfile farmer,
    required XFile photo,
  }) async {
    final prediction = await _offlineClassifier.classifyImage(photo.path);
    final timestamp = DateTime.now();
    return AnalysisResult(
      requestId: 'offline-${timestamp.microsecondsSinceEpoch}',
      timestamp: timestamp,
      condition: prediction.condition,
      confidencePercent: (prediction.confidence * 100)
          .round()
          .clamp(0, 100)
          .toInt(),
      fieldLocation: farmer.fieldLocation,
      imagePath: photo.path,
      confidenceNoteText:
          'Offline AI scan ran on this phone. Higher confidence means the image more clearly matches ${prediction.condition.label.toLowerCase()} visible soil patterns.',
    );
  }

  Future<void> _saveScanResult(AnalysisResult result) async {
    _latestResult = result;
    _history = _mergeHistory([result], _history).take(50).toList();
    await _storage.saveScanResult(result);
  }

  Future<void> deleteHistoryResult(AnalysisResult result) async {
    _history = _history
        .where((item) => !_isSameHistoryItem(item, result))
        .toList();
    if (_isSameHistoryItem(_latestResult, result)) {
      _latestResult = _history.isEmpty ? null : _history.first;
    }
    await _storage.deleteHistoryResult(result);
    notifyListeners();
  }

  Future<void> clearScanHistory() async {
    _history = [];
    _latestResult = null;
    await _storage.clearScanHistory();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  bool _isSameHistoryItem(AnalysisResult? left, AnalysisResult right) {
    if (left == null) {
      return false;
    }
    if (left.requestId.isNotEmpty && right.requestId.isNotEmpty) {
      return left.requestId == right.requestId;
    }
    return left.timestamp == right.timestamp &&
        left.imagePath == right.imagePath;
  }

  List<AnalysisResult> _mergeHistory(
    List<AnalysisResult> primary,
    List<AnalysisResult> secondary,
  ) {
    final merged = <String, AnalysisResult>{};
    for (final item in [...primary, ...secondary]) {
      final key = item.requestId.isNotEmpty
          ? item.requestId
          : '${item.timestamp.toIso8601String()}-${item.imagePath}';
      merged[key] = item;
    }
    final values = merged.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return values;
  }

  @override
  void dispose() {
    _offlineClassifier.close();
    super.dispose();
  }
}
