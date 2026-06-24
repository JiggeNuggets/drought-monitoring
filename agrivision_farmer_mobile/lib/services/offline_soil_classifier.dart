import 'dart:io';

import 'package:agrivision_farmer_mobile/models/soil_condition.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as image_lib;
import 'package:tflite_flutter/tflite_flutter.dart';

class OfflineSoilClassifier {
  static const _modelAsset = 'assets/models/soil_moisture_mobilenetv2.tflite';
  static const _labelsAsset = 'assets/models/labels.txt';
  static const _imageSize = 224;

  Interpreter? _interpreter;
  List<String>? _labels;

  Future<OfflineSoilPrediction> classifyImage(String imagePath) async {
    final interpreter = await _loadInterpreter();
    final labels = await _loadLabels();
    final input = await _prepareInput(imagePath);
    final output = [List<double>.filled(labels.length, 0)];

    interpreter.run(input, output);

    final probabilities = output.first;
    var bestIndex = 0;
    for (var index = 1; index < probabilities.length; index += 1) {
      if (probabilities[index] > probabilities[bestIndex]) {
        bestIndex = index;
      }
    }

    final label = labels[bestIndex];
    return OfflineSoilPrediction(
      condition: SoilCondition.fromApi(label),
      confidence: probabilities[bestIndex].clamp(0, 1).toDouble(),
      probabilities: {
        for (var index = 0; index < labels.length; index += 1)
          labels[index]: probabilities[index],
      },
    );
  }

  Future<Interpreter> _loadInterpreter() async {
    final existing = _interpreter;
    if (existing != null) {
      return existing;
    }

    final options = InterpreterOptions()..threads = 2;
    final interpreter = await Interpreter.fromAsset(
      _modelAsset,
      options: options,
    );
    _interpreter = interpreter;
    return interpreter;
  }

  Future<List<String>> _loadLabels() async {
    final existing = _labels;
    if (existing != null) {
      return existing;
    }

    final raw = await rootBundle.loadString(_labelsAsset);
    final labels = raw
        .split('\n')
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .toList(growable: false);

    if (labels.length != 3) {
      throw const OfflineSoilClassifierException(
        'Offline soil labels are not configured correctly.',
      );
    }

    _labels = labels;
    return labels;
  }

  Future<List<List<List<List<double>>>>> _prepareInput(String imagePath) async {
    final bytes = await File(imagePath).readAsBytes();
    final decoded = image_lib.decodeImage(bytes);
    if (decoded == null) {
      throw const OfflineSoilClassifierException(
        'Offline AI could not read this image.',
      );
    }

    final oriented = image_lib.bakeOrientation(decoded);
    final resized = image_lib.copyResize(
      oriented,
      width: _imageSize,
      height: _imageSize,
      interpolation: image_lib.Interpolation.average,
    );

    return [
      List.generate(_imageSize, (y) {
        return List.generate(_imageSize, (x) {
          final pixel = resized.getPixel(x, y);
          return [pixel.r.toDouble(), pixel.g.toDouble(), pixel.b.toDouble()];
        }, growable: false);
      }, growable: false),
    ];
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}

class OfflineSoilPrediction {
  const OfflineSoilPrediction({
    required this.condition,
    required this.confidence,
    required this.probabilities,
  });

  final SoilCondition condition;
  final double confidence;
  final Map<String, double> probabilities;
}

class OfflineSoilClassifierException implements Exception {
  const OfflineSoilClassifierException(this.message);

  final String message;

  @override
  String toString() => message;
}
