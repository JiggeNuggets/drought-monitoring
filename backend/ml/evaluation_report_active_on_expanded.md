# MobileNetV2 Soil Classifier Evaluation Report

Generated: 2026-05-17T09:55:35.719565+00:00

## Model

- Model name: soil_surface_mobilenetv2
- Dataset source: Processed Mendeley Wet/Moderate/Dry soil image dataset in backend/dataset/processed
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

- Accuracy: 78.14%
- Correct predictions: 1076 of 1377

## Per-Class Metrics

| Class | Precision | Recall | F1-score | Support |
| --- | ---: | ---: | ---: | ---: |
| dry | 91.17% | 71.49% | 80.14% | 491 |
| moderate | 91.54% | 68.07% | 78.07% | 429 |
| wet | 64.34% | 94.75% | 76.64% | 457 |

## Confusion Matrix

Rows are true labels. Columns are predicted labels.

| True \ Predicted | dry | moderate | wet |
| --- | ---: | ---: | ---: |
| dry | 351 | 13 | 127 |
| moderate | 24 | 292 | 113 |
| wet | 10 | 14 | 433 |

## Interpretation

The model shows usable performance but should be reviewed before broader deployment. The lowest recall is for `moderate` at 68.07%, so that class deserves extra review in future data quality checks and validation rounds.

## Notes

- Evaluation uses processed 224x224 images loaded in batches from folders.
- The report is intended for model review and capstone documentation.
- The classifier is limited to visible soil surface classification only.
