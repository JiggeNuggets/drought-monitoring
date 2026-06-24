# Offline TFLite Accuracy Audit

Phase 8 checked whether the Flutter offline TensorFlow Lite model matches the active backend Keras model before any farmer UX changes were made.

## Model and Label Checks

- Backend Keras model: `backend/ml/models/soil_moisture_mobilenetv2.keras`
- Flutter TFLite model: `agrivision_farmer_mobile/assets/models/soil_moisture_mobilenetv2.tflite`
- Flutter labels: `dry`, `moderate`, `wet`
- TFLite input shape: `[1, 224, 224, 3]`
- TFLite input type: `float32`
- TFLite output shape: `[1, 3]`
- TFLite output type: `float32`
- Output class order: `dry`, `moderate`, `wet`

The backend inference service passes resized RGB pixel values directly into the model. The saved Keras model already includes MobileNetV2 preprocessing as its first functional layer, so Flutter should not divide pixels by 255 and should not apply MobileNetV2 preprocessing again.

## 10-Image Comparison

| True label | Image | Backend Keras | TFLite raw RGB | Confidence diff |
|---|---|---:|---:|---:|
| dry | `20250428_170032_jpg.jpg` | dry 82.73% | dry 82.73% | 0.000000 |
| dry | `20250428_170034_jpg.jpg` | dry 84.64% | dry 84.64% | 0.000004 |
| dry | `20250428_170038_jpg.jpg` | dry 76.19% | dry 76.19% | 0.000004 |
| moderate | `20250427_225958_jpg.jpg` | moderate 50.74% | moderate 50.74% | 0.000001 |
| moderate | `20250427_230002_jpg.jpg` | moderate 62.39% | moderate 62.39% | 0.000001 |
| moderate | `20250427_230005_jpg.jpg` | wet 71.77% | wet 71.77% | 0.000003 |
| wet | `20250427_201040_jpg.jpg` | wet 96.37% | wet 96.37% | 0.000001 |
| wet | `20250427_201308_jpg.jpg` | wet 96.08% | wet 96.08% | 0.000001 |
| wet | `20250427_201312_jpg.jpg` | wet 99.80% | wet 99.80% | 0.000000 |
| wet | `20250427_201322_jpg.jpg` | wet 98.96% | wet 98.96% | 0.000000 |

## Result

- Keras vs TFLite mismatch count with raw RGB preprocessing: 0 of 10
- Mean confidence difference: 0.000001
- If pixels were incorrectly normalized to `0..1`: 5 of 10 predictions changed
- If MobileNetV2 preprocessing were applied again: 5 of 10 predictions changed

## Decision

No Flutter preprocessing correction is needed. Offline accuracy concerns are not caused by TFLite conversion or label order. Remaining accuracy risk should be treated as model and dataset generalization risk, especially for real phone photos and wet/moderate boundary cases. Do not retrain in this phase.

Full machine-readable output is saved in `backend/ml/offline_tflite_accuracy_audit.json`.
