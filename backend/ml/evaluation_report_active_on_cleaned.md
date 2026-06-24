# MobileNetV2 Soil Classifier Evaluation Report

Generated: 2026-05-17T11:02:54.499320+00:00

## Model

- Model name: soil_surface_mobilenetv2
- Dataset source: Processed Mendeley Wet/Moderate/Dry soil image dataset in backend/dataset/processed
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

- Accuracy: 80.50%
- Correct predictions: 1040 of 1292

## Per-Class Metrics

| Class | Precision | Recall | F1-score | Support |
| --- | ---: | ---: | ---: | ---: |
| dry | 91.86% | 76.59% | 83.53% | 457 |
| moderate | 92.11% | 70.19% | 79.67% | 416 |
| wet | 67.00% | 94.99% | 78.58% | 419 |

## Confusion Matrix

Rows are true labels. Columns are predicted labels.

| True \ Predicted | dry | moderate | wet |
| --- | ---: | ---: | ---: |
| dry | 350 | 13 | 94 |
| moderate | 22 | 292 | 102 |
| wet | 9 | 12 | 398 |

## Interpretation

The model shows usable performance but should be reviewed before broader deployment. The lowest recall is for `moderate` at 70.19%, so that class deserves extra review in future data quality checks and validation rounds.

## Notes

- Evaluation uses processed 224x224 images loaded in batches from folders.
- The report is intended for model review and capstone documentation.
- The classifier is limited to visible soil surface classification only.
