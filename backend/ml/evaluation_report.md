# MobileNetV2 Soil Classifier Evaluation Report

Generated: 2026-05-14T03:31:25.361135+00:00

## Model

- Model name: soil_surface_mobilenetv2
- Dataset source: Processed Mendeley Wet/Moderate/Dry soil image dataset in backend/dataset/processed
- Image size: 224x224
- Batch size: 4
- Limitation: visible soil surface classification only

## Dataset Summary

| Class | Images |
| --- | ---: |
| dry | 387 |
| moderate | 384 |
| wet | 406 |
| **Total** | **1177** |

## Overall Performance

- Accuracy: 87.51%
- Correct predictions: 1030 of 1177

## Per-Class Metrics

| Class | Precision | Recall | F1-score | Support |
| --- | ---: | ---: | ---: | ---: |
| dry | 93.82% | 90.18% | 91.96% | 387 |
| moderate | 92.11% | 76.04% | 83.31% | 384 |
| wet | 79.71% | 95.81% | 87.02% | 406 |

## Confusion Matrix

Rows are true labels. Columns are predicted labels.

| True \ Predicted | dry | moderate | wet |
| --- | ---: | ---: | ---: |
| dry | 349 | 13 | 25 |
| moderate | 18 | 292 | 74 |
| wet | 5 | 12 | 389 |

## Interpretation

The model shows strong overall performance on the processed dataset. The lowest recall is for `moderate` at 76.04%, so that class deserves extra review in future data quality checks and validation rounds.

## Notes

- Evaluation uses processed 224x224 images loaded in batches from folders.
- The report is intended for model review and capstone documentation.
- The classifier is limited to visible soil surface classification only.
