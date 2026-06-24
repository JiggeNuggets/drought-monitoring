# Expanded Model Manual Review Decision

Generated: 2026-05-17

## Scope

- Model under review: `backend/ml/models/soil_moisture_mobilenetv2_expanded.keras`
- Active model status: unchanged
- Review source: `backend/ml/review_samples/expanded`
- Labels: dry, moderate, wet
- Limitation: visual review only, based on visible soil surface condition

## Manual Review Checklist

- Check whether the visible soil surface matches the true folder label.
- Mark a sample as `model mistake` when the true label looks visually correct but the expanded model predicted another class.
- Mark a sample as `borderline` when the image visually overlaps two classes.
- Mark a sample as `possible mislabeled image` when the folder label appears doubtful.
- Watch for shiny wet mud, standing water, strong shadows, plants, and non-soil background.
- Do not infer pH, NPK, exact soil moisture percentage, or exact drought measurement.

## Review Summary

| Review group | Reviewed | Model mistake | Borderline | Possible mislabeled image |
| --- | ---: | ---: | ---: | ---: |
| wet predicted moderate | 20 | 19 | 0 | 1 |
| dry predicted moderate | 20 | 0 | 5 | 15 |
| moderate predicted wrong | 10 | 0 | 5 | 5 |
| **Total** | **50** | **19** | **10** | **21** |

## Decision

Do not promote the expanded model yet.

The expanded model improved overall accuracy and moderate recall, but this manual review found a high-risk pattern in the wet class. In the reviewed `wet -> moderate` samples, 19 of 20 looked visually wet, with shiny or saturated soil surfaces, yet the expanded model predicted `moderate`. Because these are not mostly borderline or label-noisy mistakes, the wet recall drop should be treated as a real deployment risk.

The expanded model should be retrained with cleaned labels before replacing the active backend model.

## Wet Predicted Moderate Review

Most reviewed samples appear visibly wet. These are likely model mistakes, not just ambiguous labels.

| # | File | Confidence | Manual mark | Notes |
| ---: | --- | ---: | --- | --- |
| 1 | `20250427_220157_jpg.jpg` | 95.50% | model mistake | Clearly wet, shiny mud surface. |
| 2 | `20250427_220249_jpg.jpg` | 93.44% | model mistake | Clearly wet, shiny mud surface. |
| 3 | `20250427_220205_jpg.jpg` | 92.96% | model mistake | Clearly wet, saturated texture. |
| 4 | `20250427_220208_jpg.jpg` | 92.33% | model mistake | Clearly wet, reflective mud. |
| 5 | `20250427_220139_jpg.jpg` | 91.85% | model mistake | Clearly wet, reflective mud. |
| 6 | `20250427_220101_jpg.jpg` | 90.76% | model mistake | Clearly wet, shiny surface. |
| 7 | `20250427_220357_jpg.jpg` | 90.29% | model mistake | Clearly wet, saturated mud. |
| 8 | `20250427_220200_jpg.jpg` | 89.55% | model mistake | Clearly wet, smooth reflective mud. |
| 9 | `20250427_220222_jpg.jpg` | 89.00% | model mistake | Clearly wet, saturated surface. |
| 10 | `kaggle_40-100_40-100_Z3_jpg.jpg` | 86.78% | possible mislabeled image | Looks closer to moderate field soil than clearly wet soil. |
| 11 | `20250427_220356_jpg.jpg` | 86.41% | model mistake | Clearly wet, shiny mud surface. |
| 12 | `20250427_220143_jpg.jpg` | 86.28% | model mistake | Clearly wet, reflective mud. |
| 13 | `20250427_220235_jpg.jpg` | 86.10% | model mistake | Clearly wet, saturated soil. |
| 14 | `20250427_220421_jpg.jpg` | 85.86% | model mistake | Clearly wet, shiny mud surface. |
| 15 | `20250427_220103_jpg.jpg` | 85.65% | model mistake | Clearly wet, reflective texture. |
| 16 | `20250427_220148_jpg.jpg` | 84.75% | model mistake | Clearly wet, saturated mud. |
| 17 | `20250427_220151_jpg.jpg` | 84.17% | model mistake | Clearly wet, smooth reflective mud. |
| 18 | `20250427_220203_jpg.jpg` | 84.16% | model mistake | Clearly wet, reflective surface. |
| 19 | `20250427_220056_jpg.jpg` | 83.37% | model mistake | Clearly wet, shiny mud. |
| 20 | `20250427_220220_jpg.jpg` | 82.71% | model mistake | Clearly wet, saturated texture. |

## Dry Predicted Moderate Review

This group mostly points to label noise in the dry folder. Many reviewed images look wet or muddy rather than dry.

| # | File | Confidence | Manual mark | Notes |
| ---: | --- | ---: | --- | --- |
| 1 | `kaggle_11-20_10-20_I3_jpg.jpg` | 93.26% | borderline | Dry to moderate field surface with plants. |
| 2 | `kaggle_11-20_10-20_G1_jpg.jpg` | 91.93% | borderline | Dry to moderate surface with shadow and plants. |
| 3 | `20250428_195736_jpg.jpg` | 88.25% | possible mislabeled image | Looks wet or muddy rather than dry. |
| 4 | `20250428_195832_jpg.jpg` | 87.86% | possible mislabeled image | Looks wet or muddy rather than dry. |
| 5 | `20250428_195712_jpg.jpg` | 86.08% | possible mislabeled image | Looks wet or muddy rather than dry. |
| 6 | `20250428_195835_jpg.jpg` | 85.84% | possible mislabeled image | Looks wet or muddy rather than dry. |
| 7 | `20250428_195856_jpg.jpg` | 85.08% | possible mislabeled image | Looks wet or muddy rather than dry. |
| 8 | `20250428_211057_jpg.jpg` | 84.42% | possible mislabeled image | Moist-looking clods, doubtful dry label. |
| 9 | `20250428_170418_jpg.jpg` | 83.67% | possible mislabeled image | Looks moist or wet, doubtful dry label. |
| 10 | `20250428_171724_jpg.jpg` | 83.27% | borderline | Cracked surface but visual moisture is ambiguous. |
| 11 | `20250428_195738_jpg.jpg` | 81.75% | possible mislabeled image | Looks wet or muddy rather than dry. |
| 12 | `20250428_211154_jpg.jpg` | 81.52% | possible mislabeled image | Moist-looking clods, doubtful dry label. |
| 13 | `20250428_200016_jpg.jpg` | 81.47% | possible mislabeled image | Looks wet or muddy rather than dry. |
| 14 | `20250428_211255_jpg.jpg` | 80.78% | possible mislabeled image | Looks wet or muddy rather than dry. |
| 15 | `20250428_211237_jpg.jpg` | 79.45% | possible mislabeled image | Looks wet or muddy rather than dry. |
| 16 | `20250428_211051_jpg.jpg` | 79.41% | borderline | Cracked surface, dry to moderate appearance. |
| 17 | `20250428_170420_jpg.jpg` | 77.26% | borderline | Dry to moderate cracked surface. |
| 18 | `20250428_171654_jpg.jpg` | 76.51% | possible mislabeled image | Visible wet patch, doubtful dry label. |
| 19 | `20250428_211233_jpg.jpg` | 75.08% | possible mislabeled image | Looks moist or wet, doubtful dry label. |
| 20 | `20250428_211144_jpg.jpg` | 74.73% | possible mislabeled image | Looks wet or muddy rather than dry. |

## Moderate Predicted Wrong Review

This group is small and mostly label-noisy or borderline. It is less concerning than the wet recall issue.

| # | File | Prediction | Confidence | Manual mark | Notes |
| ---: | --- | --- | ---: | --- | --- |
| 1 | `20250427_230213_jpg.jpg` | wet | 81.94% | possible mislabeled image | Looks wet rather than moderate. |
| 2 | `kaggle_21-40_20-40_13a_jpg.jpg` | dry | 69.09% | borderline | Moderate to dry field surface. |
| 3 | `20250428_010433_jpg.jpg` | dry | 65.74% | possible mislabeled image | Looks wetter than moderate/dry. |
| 4 | `20250428_010436_jpg.jpg` | dry | 64.49% | possible mislabeled image | Looks wetter than moderate/dry. |
| 5 | `kaggle_21-40_20-40_16bC_jpg.jpg` | dry | 62.64% | borderline | Moderate to dry, label is plausible but ambiguous. |
| 6 | `20250427_230543_jpg.jpg` | dry | 62.14% | possible mislabeled image | Looks wet or muddy, doubtful moderate label. |
| 7 | `kaggle_21-40_20-40_Z4_jpg.jpg` | dry | 54.26% | borderline | Moderate to dry field surface. |
| 8 | `kaggle_21-40_20-40_K3_jpg.jpg` | dry | 53.27% | borderline | Moderate to dry field surface. |
| 9 | `kaggle_21-40_20-40_P4_jpeg.jpg` | dry | 50.16% | possible mislabeled image | Gravel or non-soil-heavy image, not ideal for training. |
| 10 | `kaggle_21-40_20-40_4_jpg.jpg` | dry | 46.06% | borderline | Mixed vegetation and moist-looking soil, ambiguous. |

## Recommended Retraining Strategy

Before promotion, clean the dataset labels and retrain a new candidate model:

- Move visibly wet images out of the dry folder before the next training run.
- Review the full `wet_predicted_moderate` folder, especially high-confidence mistakes, and add more clearly wet examples like shiny mud, saturated clods, and wet field surfaces.
- Review Kaggle `40-100` samples because some look visually moderate rather than clearly wet.
- Keep dry, moderate, and wet balanced after cleanup.
- Use the same safe model approach as Phase 5B: MobileNetV2, 224x224 image size, low batch size, class weights, and a separate model filename.
- Re-evaluate active, expanded, and the cleaned-label retrained model before any backend model replacement.

## Final Recommendation

Reject promotion for now. Retrain with cleaned labels, then repeat evaluation and manual review before replacing the active backend model.
