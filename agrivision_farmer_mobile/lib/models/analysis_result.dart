import 'package:agrivision_farmer_mobile/models/soil_condition.dart';

class AnalysisResult {
  const AnalysisResult({
    required this.requestId,
    required this.timestamp,
    required this.condition,
    required this.confidencePercent,
    required this.fieldLocation,
    required this.imagePath,
    this.imageUrl,
    this.riskLevelText,
    this.recommendationText,
    this.insightText,
    this.actionPriorityText,
    this.nextScanSuggestionText,
    this.confidenceNoteText,
    this.limitationNoteText,
  });

  final String requestId;
  final DateTime timestamp;
  final SoilCondition condition;
  final int confidencePercent;
  final String fieldLocation;
  final String imagePath;
  final String? imageUrl;
  final String? riskLevelText;
  final String? recommendationText;
  final String? insightText;
  final String? actionPriorityText;
  final String? nextScanSuggestionText;
  final String? confidenceNoteText;
  final String? limitationNoteText;

  String get recommendation => recommendationText ?? condition.recommendation;
  String get insight => insightText ?? condition.insight;
  String get riskLevel {
    final value = riskLevelText?.trim();
    if (value == null || value.isEmpty) {
      return condition.riskLabel;
    }
    if (value.toLowerCase().contains('drought risk indicator')) {
      return value;
    }
    return '$value drought risk indicator';
  }

  String get actionPriority => actionPriorityText ?? condition.actionPriority;
  String get nextScanSuggestion =>
      nextScanSuggestionText ?? condition.nextScanSuggestion;
  String get confidenceNote => confidenceNoteText ?? condition.confidenceNote;
  String get limitationNote => limitationNoteText ?? condition.limitationNote;

  Map<String, Object?> toJson() {
    return {
      'requestId': requestId,
      'timestamp': timestamp.toIso8601String(),
      'condition': condition.name,
      'confidencePercent': confidencePercent,
      'fieldLocation': fieldLocation,
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'riskLevelText': riskLevelText,
      'recommendationText': recommendationText,
      'insightText': insightText,
      'actionPriorityText': actionPriorityText,
      'nextScanSuggestionText': nextScanSuggestionText,
      'confidenceNoteText': confidenceNoteText,
      'limitationNoteText': limitationNoteText,
    };
  }

  factory AnalysisResult.fromJson(Map<String, Object?> json) {
    return AnalysisResult(
      requestId: json['requestId'] as String? ?? '',
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      condition: SoilCondition.fromApi(json['condition'] as String? ?? ''),
      confidencePercent: json['confidencePercent'] as int? ?? 0,
      fieldLocation: json['fieldLocation'] as String? ?? '',
      imagePath: json['imagePath'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      riskLevelText: json['riskLevelText'] as String?,
      recommendationText: json['recommendationText'] as String?,
      insightText: json['insightText'] as String?,
      actionPriorityText: json['actionPriorityText'] as String?,
      nextScanSuggestionText: json['nextScanSuggestionText'] as String?,
      confidenceNoteText: json['confidenceNoteText'] as String?,
      limitationNoteText: json['limitationNoteText'] as String?,
    );
  }

  factory AnalysisResult.fromApi({
    required Map<String, Object?> json,
    required String imagePath,
  }) {
    final analysis = json['analysis'] as Map<String, Object?>? ?? {};
    final farmer = json['farmer'] as Map<String, Object?>? ?? {};
    final rawConfidence = analysis['confidence'];
    final confidence = rawConfidence is num
        ? (rawConfidence <= 1 ? rawConfidence * 100 : rawConfidence).round()
        : 0;

    return AnalysisResult(
      requestId:
          json['record_id'] as String? ?? json['request_id'] as String? ?? '',
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      condition: SoilCondition.fromApi(
        analysis['soil_condition'] as String? ?? '',
      ),
      confidencePercent: confidence.clamp(0, 100).toInt(),
      fieldLocation: farmer['field_location'] as String? ?? '',
      imagePath: imagePath,
      imageUrl: json['image_url'] as String?,
      riskLevelText: analysis['risk_level'] as String?,
      recommendationText: analysis['recommendation'] as String?,
      insightText: analysis['insight'] as String?,
      actionPriorityText: analysis['action_priority'] as String?,
      nextScanSuggestionText: analysis['next_scan_suggestion'] as String?,
      confidenceNoteText: analysis['confidence_note'] as String?,
      limitationNoteText: analysis['limitation_note'] as String?,
    );
  }

  factory AnalysisResult.fromBackendRecord(Map<String, Object?> json) {
    final rawConfidence = json['confidence'];
    final confidence = rawConfidence is num
        ? (rawConfidence <= 1 ? rawConfidence * 100 : rawConfidence).round()
        : 0;

    return AnalysisResult(
      requestId: json['record_id'] as String? ?? '',
      timestamp:
          DateTime.tryParse(json['date_time'] as String? ?? '') ??
          DateTime.now(),
      condition: SoilCondition.fromApi(json['soil_condition'] as String? ?? ''),
      confidencePercent: confidence.clamp(0, 100).toInt(),
      fieldLocation: json['field_location'] as String? ?? '',
      imagePath: json['image_path'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      riskLevelText: json['risk_level'] as String?,
      recommendationText: json['recommendation'] as String?,
      insightText: json['insight'] as String?,
      actionPriorityText: json['action_priority'] as String?,
      nextScanSuggestionText: json['next_scan_suggestion'] as String?,
      confidenceNoteText: json['confidence_note'] as String?,
      limitationNoteText: json['limitation_note'] as String?,
    );
  }
}
