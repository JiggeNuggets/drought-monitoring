import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as image_lib;

class SoilImageValidator {
  static const _imageSize = 160;

  Future<SoilImageValidationResult> validateImage(String imagePath) async {
    final bytes = await File(imagePath).readAsBytes();
    final decoded = image_lib.decodeImage(bytes);
    if (decoded == null) {
      return const SoilImageValidationResult.rejected(
        reason: SoilImageValidationReason.unreadable,
      );
    }

    final oriented = image_lib.bakeOrientation(decoded);
    final resized = image_lib.copyResize(
      oriented,
      width: _imageSize,
      height: _imageSize,
      interpolation: image_lib.Interpolation.average,
    );

    var earthy = 0;
    var darkSoilLike = 0;
    var greenDominant = 0;
    var blueDominant = 0;
    var veryBright = 0;
    var skinLike = 0;
    var centerEarthy = 0;
    var centerPixels = 0;
    var textureTotal = 0.0;
    var textureSamples = 0;

    for (var y = 0; y < _imageSize; y += 1) {
      for (var x = 0; x < _imageSize; x += 1) {
        final pixel = resized.getPixel(x, y);
        final r = pixel.r.toDouble();
        final g = pixel.g.toDouble();
        final b = pixel.b.toDouble();
        final maxChannel = math.max(r, math.max(g, b));
        final minChannel = math.min(r, math.min(g, b));
        final brightness = maxChannel / 255.0;
        final saturation = maxChannel == 0
            ? 0.0
            : (maxChannel - minChannel) / maxChannel;
        final hue = _hueDegrees(r, g, b);
        final luma = _luma(r, g, b);

        if (_isEarthyPixel(
          r: r,
          g: g,
          b: b,
          hue: hue,
          saturation: saturation,
          brightness: brightness,
        )) {
          earthy += 1;
          if (_isCenterPixel(x, y)) {
            centerEarthy += 1;
          }
        }
        if (_isDarkSoilLike(
          r: r,
          g: g,
          b: b,
          saturation: saturation,
          brightness: brightness,
        )) {
          darkSoilLike += 1;
        }
        if (g > r * 1.12 && g > b * 1.08 && brightness > 0.18) {
          greenDominant += 1;
        }
        if (b > r * 1.10 && b > g * 1.05 && brightness > 0.18) {
          blueDominant += 1;
        }
        if (brightness > 0.86 && saturation < 0.32) {
          veryBright += 1;
        }
        if (_isSkinLike(
          r: r,
          g: g,
          b: b,
          hue: hue,
          saturation: saturation,
          brightness: brightness,
        )) {
          skinLike += 1;
        }
        if (_isCenterPixel(x, y)) {
          centerPixels += 1;
        }

        if (x + 1 < _imageSize) {
          final neighbor = resized.getPixel(x + 1, y);
          textureTotal +=
              (luma -
                      _luma(
                        neighbor.r.toDouble(),
                        neighbor.g.toDouble(),
                        neighbor.b.toDouble(),
                      ))
                  .abs();
          textureSamples += 1;
        }
        if (y + 1 < _imageSize) {
          final neighbor = resized.getPixel(x, y + 1);
          textureTotal +=
              (luma -
                      _luma(
                        neighbor.r.toDouble(),
                        neighbor.g.toDouble(),
                        neighbor.b.toDouble(),
                      ))
                  .abs();
          textureSamples += 1;
        }
      }
    }

    final pixelCount = (_imageSize * _imageSize).toDouble();
    final earthyRatio = earthy / pixelCount;
    final darkSoilRatio = darkSoilLike / pixelCount;
    final greenRatio = greenDominant / pixelCount;
    final blueRatio = blueDominant / pixelCount;
    final brightRatio = veryBright / pixelCount;
    final skinRatio = skinLike / pixelCount;
    final centerEarthyRatio = centerPixels == 0
        ? 0.0
        : centerEarthy / centerPixels;
    final textureScore = textureSamples == 0
        ? 0.0
        : textureTotal / textureSamples;

    final looksLikeSoil =
        (earthyRatio >= 0.34 && textureScore >= 4.8) ||
        (darkSoilRatio >= 0.42 && textureScore >= 4.2) ||
        (earthyRatio >= 0.25 &&
            centerEarthyRatio >= 0.32 &&
            textureScore >= 6.2);

    final looksLikePlantOnly = greenRatio > 0.45 && earthyRatio < 0.28;
    final looksLikeScreenOrSky = blueRatio > 0.30 && earthyRatio < 0.28;
    final looksLikeWallOrPaper = brightRatio > 0.62 && earthyRatio < 0.34;
    final looksLikeHand = skinRatio > 0.52 && textureScore < 6.0;

    if (!looksLikeSoil ||
        looksLikePlantOnly ||
        looksLikeScreenOrSky ||
        looksLikeWallOrPaper ||
        looksLikeHand) {
      return SoilImageValidationResult.rejected(
        reason: SoilImageValidationReason.notClearSoil,
        earthyRatio: earthyRatio,
        darkSoilRatio: darkSoilRatio,
        textureScore: textureScore,
      );
    }

    return SoilImageValidationResult.accepted(
      earthyRatio: earthyRatio,
      darkSoilRatio: darkSoilRatio,
      textureScore: textureScore,
    );
  }

  bool _isEarthyPixel({
    required double r,
    required double g,
    required double b,
    required double hue,
    required double saturation,
    required double brightness,
  }) {
    final brownOrTanHue = hue >= 8 && hue <= 72;
    final earthyChannelOrder = r >= g * 0.82 && g >= b * 0.72;
    return brownOrTanHue &&
        earthyChannelOrder &&
        saturation >= 0.08 &&
        brightness >= 0.08 &&
        brightness <= 0.94;
  }

  bool _isDarkSoilLike({
    required double r,
    required double g,
    required double b,
    required double saturation,
    required double brightness,
  }) {
    return brightness >= 0.07 &&
        brightness <= 0.36 &&
        saturation <= 0.46 &&
        r >= b * 0.82 &&
        g >= b * 0.78;
  }

  bool _isSkinLike({
    required double r,
    required double g,
    required double b,
    required double hue,
    required double saturation,
    required double brightness,
  }) {
    return hue >= 0 &&
        hue <= 48 &&
        saturation >= 0.16 &&
        saturation <= 0.72 &&
        brightness >= 0.34 &&
        brightness <= 0.95 &&
        r > g &&
        g > b;
  }

  bool _isCenterPixel(int x, int y) {
    const lower = _imageSize * 0.25;
    const upper = _imageSize * 0.75;
    return x >= lower && x <= upper && y >= lower && y <= upper;
  }

  double _luma(double r, double g, double b) {
    return 0.299 * r + 0.587 * g + 0.114 * b;
  }

  double _hueDegrees(double r, double g, double b) {
    final rn = r / 255.0;
    final gn = g / 255.0;
    final bn = b / 255.0;
    final maxValue = math.max(rn, math.max(gn, bn));
    final minValue = math.min(rn, math.min(gn, bn));
    final delta = maxValue - minValue;
    if (delta == 0) {
      return 0;
    }
    double hue;
    if (maxValue == rn) {
      hue = 60 * (((gn - bn) / delta) % 6);
    } else if (maxValue == gn) {
      hue = 60 * (((bn - rn) / delta) + 2);
    } else {
      hue = 60 * (((rn - gn) / delta) + 4);
    }
    return hue < 0 ? hue + 360 : hue;
  }
}

class SoilImageValidationResult {
  const SoilImageValidationResult._({
    required this.accepted,
    required this.reason,
    required this.earthyRatio,
    required this.darkSoilRatio,
    required this.textureScore,
  });

  const SoilImageValidationResult.accepted({
    required double earthyRatio,
    required double darkSoilRatio,
    required double textureScore,
  }) : this._(
         accepted: true,
         reason: SoilImageValidationReason.accepted,
         earthyRatio: earthyRatio,
         darkSoilRatio: darkSoilRatio,
         textureScore: textureScore,
       );

  const SoilImageValidationResult.rejected({
    required SoilImageValidationReason reason,
    double earthyRatio = 0,
    double darkSoilRatio = 0,
    double textureScore = 0,
  }) : this._(
         accepted: false,
         reason: reason,
         earthyRatio: earthyRatio,
         darkSoilRatio: darkSoilRatio,
         textureScore: textureScore,
       );

  final bool accepted;
  final SoilImageValidationReason reason;
  final double earthyRatio;
  final double darkSoilRatio;
  final double textureScore;
}

enum SoilImageValidationReason {
  accepted,
  unreadable,
  notClearSoil,
  lowConfidence,
}

class SoilImageValidationException implements Exception {
  const SoilImageValidationException(this.message);

  const SoilImageValidationException.notClearSoil()
    : message =
          'This photo does not clearly show a soil surface. Please retake the photo close to the ground and make sure the soil is visible.';

  const SoilImageValidationException.lowConfidence()
    : message =
          'This photo does not clearly show a soil surface. Please retake the photo close to the ground and make sure the soil is visible.';

  final String message;

  String get title => 'Image not accepted';

  String get detail =>
      'Invalid scans are not saved to history. Use Retake Photo or Choose Another Image to try again.';

  @override
  String toString() => message;
}
