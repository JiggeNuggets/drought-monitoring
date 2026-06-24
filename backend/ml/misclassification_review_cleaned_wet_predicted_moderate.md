# Cleaned Model Wet Predicted Moderate Review

Generated: 2026-05-17T11:15:59.610875+00:00

## Scope

- Model: `backend/ml/models/soil_moisture_mobilenetv2_cleaned.keras`
- Dataset: `backend/dataset/processed`
- Review samples: `backend/ml/review_samples/cleaned/wet_predicted_moderate`
- Labels: dry, moderate, wet
- Focus: true `wet` predicted as `moderate`
- Limitation: visible soil surface classification only

## Summary

- Matching mistakes: 16
- Active backend model: unchanged
- Training: not run

## Decision Guide

- Recommend promotion if most samples are borderline wet/moderate.
- Do not promote yet if many samples are clearly wet.
- If acceptable, recommend Phase 5K promotion.

## Samples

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
