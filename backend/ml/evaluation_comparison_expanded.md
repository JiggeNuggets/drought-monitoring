# Active vs Expanded Model Comparison

Generated: 2026-05-17

Dataset:

```text
backend/dataset/processed/
```

Class order:

```text
dry, moderate, wet
```

No model replacement was performed.

## Overall Accuracy

| Model | Accuracy | Correct / Total |
| --- | ---: | ---: |
| Active model on expanded dataset | 78.14% | 1076 / 1377 |
| Expanded model | 84.39% | 1162 / 1377 |

## Per-Class Metrics

| Class | Active Precision | Active Recall | Active F1 | Expanded Precision | Expanded Recall | Expanded F1 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| dry | 91.17% | 71.49% | 80.14% | 92.97% | 80.86% | 86.49% |
| moderate | 91.54% | 68.07% | 78.07% | 69.95% | 97.67% | 81.52% |
| wet | 64.34% | 94.75% | 76.64% | 98.58% | 75.71% | 85.64% |

## Confusion Matrix Comparison

Active model:

| True \ Predicted | dry | moderate | wet |
| --- | ---: | ---: | ---: |
| dry | 351 | 13 | 127 |
| moderate | 24 | 292 | 113 |
| wet | 10 | 14 | 433 |

Expanded model:

| True \ Predicted | dry | moderate | wet |
| --- | ---: | ---: | ---: |
| dry | 397 | 90 | 4 |
| moderate | 9 | 419 | 1 |
| wet | 21 | 90 | 346 |

## Key Findings

- Overall accuracy improved from 78.14% to 84.39%.
- Moderate recall improved from 68.07% to 97.67%.
- Dry misclassified as wet dropped from 127 images to 4 images.
- Moderate misclassified as wet dropped from 113 images to 1 image.
- Dry F1 improved from 80.14% to 86.49%.
- Wet F1 improved from 76.64% to 85.64%.
- Wet recall dropped from 94.75% to 75.71%.
- Moderate precision dropped from 91.54% to 69.95%.
- The expanded model tends to over-predict `moderate`: 599 moderate predictions compared with 429 true moderate images.

## Decision

The expanded model is better by the requested decision criteria:

- It improves overall accuracy.
- It improves moderate recall.
- It greatly reduces dry/wet confusion.
- It improves dry and wet F1-score.

However, do not replace the active backend model automatically in this phase. The expanded model should be considered a strong replacement candidate, but it still needs a targeted review because it over-predicts `moderate` and lowers wet recall.

## Recommendation

Recommended next step:

- Run a manual visual review of the images now classified as `moderate` when their true labels are `dry` or `wet`.
- Evaluate whether some Kaggle `40-100` images labeled as `wet` visually look closer to moderate visible soil condition.
- Consider a short follow-up training run with reviewed labels, stronger validation grouping by source, and possibly light fine-tuning after the frozen-head training.
- If the manual review confirms the expanded labels are acceptable, promote the expanded model in a separate backend integration phase.

## Generated Artifacts

- `backend/ml/evaluation_report_active_on_expanded.md`
- `backend/ml/evaluation_report_active_on_expanded.json`
- `backend/ml/evaluation_report_expanded.md`
- `backend/ml/evaluation_report_expanded.json`
- `backend/ml/confusion_matrix_active_on_expanded.png`
- `backend/ml/confusion_matrix_expanded.png`
- `backend/ml/sample_predictions_active_on_expanded.json`
- `backend/ml/sample_predictions_expanded.json`

