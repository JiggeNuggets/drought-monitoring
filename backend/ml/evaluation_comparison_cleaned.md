# Cleaned Model Evaluation Comparison

Generated: 2026-05-17

## Scope

- Dataset: `backend/dataset/processed`
- Dataset counts: dry 457, moderate 416, wet 419
- Active model: `backend/ml/models/soil_moisture_mobilenetv2.keras`
- Cleaned candidate: `backend/ml/models/soil_moisture_mobilenetv2_cleaned.keras`
- Labels: dry, moderate, wet
- Limitation: visible soil surface classification only
- No model replacement was performed.

## Overall Result

| Model | Accuracy | Correct / Total |
| --- | ---: | ---: |
| Active on cleaned dataset | 80.50% | 1040 / 1292 |
| Cleaned candidate | 87.00% | 1124 / 1292 |

The cleaned candidate improves overall accuracy by 6.50 percentage points.

## Per-Class Metrics

| Class | Metric | Active | Cleaned candidate | Change |
| --- | --- | ---: | ---: | ---: |
| dry | Precision | 91.86% | 92.53% | +0.67 |
| dry | Recall | 76.59% | 89.50% | +12.91 |
| dry | F1-score | 83.53% | 90.99% | +7.46 |
| moderate | Precision | 92.11% | 91.33% | -0.78 |
| moderate | Recall | 70.19% | 75.96% | +5.77 |
| moderate | F1-score | 79.67% | 82.94% | +3.27 |
| wet | Precision | 67.00% | 79.17% | +12.17 |
| wet | Recall | 94.99% | 95.23% | +0.24 |
| wet | F1-score | 78.58% | 86.46% | +7.88 |

## Confusion Matrix Comparison

Rows are true labels. Columns are predicted labels.

### Active on Cleaned Dataset

| True \ Predicted | dry | moderate | wet |
| --- | ---: | ---: | ---: |
| dry | 350 | 13 | 94 |
| moderate | 22 | 292 | 102 |
| wet | 9 | 12 | 398 |

### Cleaned Candidate

| True \ Predicted | dry | moderate | wet |
| --- | ---: | ---: | ---: |
| dry | 409 | 14 | 34 |
| moderate | 29 | 316 | 71 |
| wet | 4 | 16 | 399 |

## Requested Confusion Checks

| Confusion case | Active | Cleaned candidate | Result |
| --- | ---: | ---: | --- |
| dry predicted as wet | 94 | 34 | Improved |
| moderate predicted as wet | 102 | 71 | Improved |
| wet predicted as moderate | 12 | 16 | Slightly worse |

## Decision Rule Check

| Gate | Result |
| --- | --- |
| Improves overall accuracy | Pass |
| Improves dry confusion with wet | Pass |
| Improves moderate confusion with wet | Pass |
| Does not damage wet recall too much | Pass |

Wet predicted as moderate increased from 12 to 16, but wet recall still improved from 94.99% to 95.23%, and wet F1-score improved from 78.58% to 86.46%. This does not appear to be a damaging wet-recall regression.

## Recommendation

The cleaned candidate is safe to promote in a later promotion phase, subject to a final manual review of its remaining wet mistakes.

Do not replace the active model in this phase. The next step should be a promotion phase that backs up the active model, swaps in `soil_moisture_mobilenetv2_cleaned.keras`, and runs backend validation against representative dry, moderate, and wet images.
