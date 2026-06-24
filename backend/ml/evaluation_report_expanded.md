# MobileNetV2 Soil Classifier Evaluation Report

Generated: 2026-05-17T09:57:10.540097+00:00

## Model

- Model name: soil_surface_mobilenetv2
- Dataset source: Expanded processed dry/moderate/wet soil image dataset in backend/dataset/processed
- Image size: 224x224
- Batch size: 4
- Limitation: visible soil surface classification only

## Dataset Summary

| Class | Images |
| --- | ---: |
| dry | 491 |
| moderate | 429 |
| wet | 457 |
| **Total** | **1377** |

## Overall Performance

- Accuracy: 84.39%
- Correct predictions: 1162 of 1377

## Per-Class Metrics

| Class | Precision | Recall | F1-score | Support |
| --- | ---: | ---: | ---: | ---: |
| dry | 92.97% | 80.86% | 86.49% | 491 |
| moderate | 69.95% | 97.67% | 81.52% | 429 |
| wet | 98.58% | 75.71% | 85.64% | 457 |

## Confusion Matrix

Rows are true labels. Columns are predicted labels.

| True \ Predicted | dry | moderate | wet |
| --- | ---: | ---: | ---: |
| dry | 397 | 90 | 4 |
| moderate | 9 | 419 | 1 |
| wet | 21 | 90 | 346 |

## Interpretation

The model shows usable performance but should be reviewed before broader deployment. The lowest recall is for `wet` at 75.71%, so that class deserves extra review in future data quality checks and validation rounds.

## Notes

- Evaluation uses processed 224x224 images loaded in batches from folders.
- The report is intended for model review and capstone documentation.
- The classifier is limited to visible soil surface classification only.
