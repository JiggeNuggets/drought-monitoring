import 'package:flutter/material.dart';

enum SoilCondition {
  dry,
  moderate,
  wet;

  static SoilCondition fromApi(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.contains('dry')) {
      return SoilCondition.dry;
    }
    if (normalized.contains('wet')) {
      return SoilCondition.wet;
    }
    return SoilCondition.moderate;
  }

  String get label {
    switch (this) {
      case SoilCondition.dry:
        return 'Dry';
      case SoilCondition.moderate:
        return 'Moderate';
      case SoilCondition.wet:
        return 'Wet';
    }
  }

  String get riskLabel {
    switch (this) {
      case SoilCondition.dry:
        return 'High drought risk indicator';
      case SoilCondition.moderate:
        return 'Moderate drought risk indicator';
      case SoilCondition.wet:
        return 'Low drought risk indicator';
    }
  }

  String get recommendation {
    switch (this) {
      case SoilCondition.dry:
        return 'Irrigation is recommended. Re-scan after irrigation or within 24 hours.';
      case SoilCondition.moderate:
        return 'Continue monitoring. Re-scan within 24 to 48 hours.';
      case SoilCondition.wet:
        return 'No irrigation action required. Re-scan during the next regular field observation.';
    }
  }

  String get insight {
    switch (this) {
      case SoilCondition.dry:
        return 'The visible soil condition appears dry, which may be a high drought risk indicator for the observed area. Check crop condition before applying water.';
      case SoilCondition.moderate:
        return 'The visible soil condition appears moderate. Continue field observation, especially during hot weather or if crops show stress.';
      case SoilCondition.wet:
        return 'The visible soil condition appears wet or sufficiently moist. Avoid unnecessary watering when the field already shows visible moisture.';
    }
  }

  String get confidenceNote {
    switch (this) {
      case SoilCondition.dry:
        return 'Higher confidence means the image more clearly matches dry soil patterns.';
      case SoilCondition.moderate:
        return 'Moderate soil can visually overlap with dry or wet soil, so rechecking is recommended.';
      case SoilCondition.wet:
        return 'Higher confidence means the image more clearly matches wet soil patterns.';
    }
  }

  String get limitationNote {
    return 'This result is based on visible soil surface condition only and does not measure exact soil moisture.';
  }

  String get actionPriority {
    switch (this) {
      case SoilCondition.dry:
        return 'Immediate Attention';
      case SoilCondition.moderate:
        return 'Continue Monitoring';
      case SoilCondition.wet:
        return 'No Immediate Action';
    }
  }

  String get nextScanSuggestion {
    switch (this) {
      case SoilCondition.dry:
        return 'Re-scan after irrigation or within the next 24 hours.';
      case SoilCondition.moderate:
        return 'Re-scan within 24 to 48 hours.';
      case SoilCondition.wet:
        return 'Re-scan during the next regular field observation.';
    }
  }

  Color get color {
    switch (this) {
      case SoilCondition.dry:
        return const Color(0xFFB42318);
      case SoilCondition.moderate:
        return const Color(0xFFB7791F);
      case SoilCondition.wet:
        return const Color(0xFF207A3A);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case SoilCondition.dry:
        return const Color(0xFFFFE4E0);
      case SoilCondition.moderate:
        return const Color(0xFFFFF2C7);
      case SoilCondition.wet:
        return const Color(0xFFDDF7E5);
    }
  }
}
