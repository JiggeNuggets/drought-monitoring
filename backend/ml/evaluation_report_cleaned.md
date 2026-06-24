# MobileNetV2 Soil Classifier Evaluation Report

Generated: 2026-05-17T11:04:24.432471+00:00

## Model

- Model name: soil_surface_mobilenetv2
- Dataset source: Cleaned processed dry/moderate/wet soil image dataset in backend/dataset/processed
- Image size: 224x224
- Batch size: 4
- Limitation: visible soil surface classification only

## Dataset Summary

| Class | Images |
| --- | ---: |
| dry | 457 |
| moderate | 416 |
| wet | 419 |
| **Total** | **1292** |

## Overall Performance

- Accuracy: 87.00%
- Correct predictions: 1124 of 1292

## Per-Class Metrics

| Class | Precision | Recall | F1-score | Support |
| --- | ---: | ---: | ---: | ---: |
| dry | 92.53% | 89.50% | 90.99% | 457 |
| moderate | 91.33% | 75.96% | 82.94% | 416 |
| wet | 79.17% | 95.23% | 86.46% | 419 |

## Confusion Matrix

Rows are true labels. Columns are predicted labels.

| True \ Predicted | dry | moderate | wet |
| --- | ---: | ---: | ---: |
| dry | 409 | 14 | 34 |
| moderate | 29 | 316 | 71 |
| wet | 4 | 16 | 399 |

## Interpretation

The model shows strong overall performance on the processed dataset. The lowest recall is for `moderate` at 75.96%, so that class deserves extra review in future data quality checks and validation rounds.

## Notes

- Evaluation uses processed 224x224 images loaded in batches from folders.
- The report is intended for model review and capstone documentation.
- The classifier is limited to visible soil surface classification only.
