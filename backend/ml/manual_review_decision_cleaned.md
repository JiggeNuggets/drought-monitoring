# Cleaned Model Manual Review Decision

Generated: 2026-05-17

## Scope

- Phase: 5J, final wet-mistake review before cleaned model promotion
- Model under review: `backend/ml/models/soil_moisture_mobilenetv2_cleaned.keras`
- Active backend model status: unchanged
- Review source: `backend/ml/review_samples/cleaned/wet_predicted_moderate`
- Review report: `backend/ml/misclassification_review_cleaned_wet_predicted_moderate.md`
- Labels: dry, moderate, wet
- Limitation: visual review only, based on visible soil surface condition

## Evaluation Context

| Metric | Previous | Cleaned |
| --- | ---: | ---: |
| Overall accuracy | 80.50% | 87.00% |
| Dry F1 | 83.53% | 90.99% |
| Moderate F1 | 79.67% | 82.94% |
| Wet F1 | 78.58% | 86.46% |
| Wet recall | 94.99% | 95.23% |
| Wet predicted as moderate | 12 | 16 |

## Manual Review Summary

| Review group | Reviewed | Clearly wet model mistake | Borderline wet/moderate | Clearly acceptable |
| --- | ---: | ---: | ---: | ---: |
| wet predicted moderate | 16 | 15 | 1 | 0 |

## Decision

Do not promote the cleaned model yet.

The cleaned model is much stronger overall than the previous candidate, but this final wet-mistake review found that most remaining `wet -> moderate` errors are not harmless boundary cases. Fifteen of the sixteen reviewed samples still look clearly wet, usually with shiny, saturated mud or reflective wet clods. Because the promotion rule says to recommend promotion only when most remaining mistakes are borderline wet/moderate, the cleaned model should remain a candidate rather than becoming the active backend model.

Phase 5K promotion is not recommended yet. The next step should be a targeted follow-up on these clearly wet false-moderate cases before replacing the active backend model.

## Wet Predicted Moderate Samples

| # | File path | True label | Predicted label | Confidence | Short review note |
| ---: | --- | --- | --- | ---: | --- |
| 1 | `backend/dataset/processed/wet/20250427_220058_jpg.jpg` | wet | moderate | 66.92% | Clearly wet; shiny saturated mud surface. |
| 2 | `backend/dataset/processed/wet/20250427_220103_jpg.jpg` | wet | moderate | 63.92% | Clearly wet; reflective mud clods. |
| 3 | `backend/dataset/processed/wet/20250427_220343_jpg.jpg` | wet | moderate | 55.92% | Clearly wet; glossy mud with dark wet cracks. |
| 4 | `backend/dataset/processed/wet/20250427_220056_jpg.jpg` | wet | moderate | 55.60% | Clearly wet; smooth shiny mud texture. |
| 5 | `backend/dataset/processed/wet/kaggle_40-100_40-100_20b_jpg.jpg` | wet | moderate | 53.54% | Borderline wet/moderate; damp field soil but not strongly saturated. |
| 6 | `backend/dataset/processed/wet/20250427_220421_jpg.jpg` | wet | moderate | 53.15% | Clearly wet; shiny saturated mud. |
| 7 | `backend/dataset/processed/wet/20250427_220332_jpg.jpg` | wet | moderate | 52.72% | Clearly wet; reflective muddy surface. |
| 8 | `backend/dataset/processed/wet/20250427_220237_jpg.jpg` | wet | moderate | 52.34% | Clearly wet; glossy mud and saturated clods. |
| 9 | `backend/dataset/processed/wet/20250427_220220_jpg.jpg` | wet | moderate | 52.17% | Clearly wet; shiny smooth mud. |
| 10 | `backend/dataset/processed/wet/20250427_220205_jpg.jpg` | wet | moderate | 50.83% | Clearly wet; saturated, reflective mud. |
| 11 | `backend/dataset/processed/wet/20250427_220357_jpg.jpg` | wet | moderate | 50.15% | Clearly wet; wet clods with surface shine. |
| 12 | `backend/dataset/processed/wet/20250427_220101_jpg.jpg` | wet | moderate | 46.89% | Clearly wet; glossy saturated mud texture. |
| 13 | `backend/dataset/processed/wet/20250427_220330_jpg.jpg` | wet | moderate | 45.47% | Clearly wet; reflective wet mud and dark cracks. |
| 14 | `backend/dataset/processed/wet/20250427_220427_jpg.jpg` | wet | moderate | 44.85% | Clearly wet; smooth, saturated mud area. |
| 15 | `backend/dataset/processed/wet/20250427_220338_jpg.jpg` | wet | moderate | 42.18% | Clearly wet; glossy clumped mud. |
| 16 | `backend/dataset/processed/wet/20250427_220416_jpg.jpg` | wet | moderate | 39.46% | Clearly wet; shiny wet clods and saturated soil. |

## Recommendation

Hold promotion and do not replace the active backend model in Phase 5K. Keep the cleaned model as a strong candidate, but address the wet-to-moderate boundary before backend promotion.

