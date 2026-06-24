# Expanded Model Misclassification Review

Generated: 2026-05-17T10:08:02.097313+00:00

## Scope

- Model: `backend/ml/models/soil_moisture_mobilenetv2_expanded.keras`
- Dataset: `backend/dataset/processed`
- Review samples: `backend/ml/review_samples/expanded`
- Labels: dry, moderate, wet
- Limitation: visible soil surface classification only

## Summary

| Review group | Count |
| --- | ---: |
| wet_predicted_moderate | 90 |
| dry_predicted_moderate | 90 |
| moderate_predicted_wrong | 10 |
| **Total** | **190** |

## Source Mix

| Review group | Existing processed | Kaggle imported |
| --- | ---: | ---: |
| wet_predicted_moderate | 83 | 7 |
| dry_predicted_moderate | 81 | 9 |
| moderate_predicted_wrong | 4 | 6 |

## Decision Guide

- If many wet images look visually moderate, keep the expanded model.
- If many wet images are clearly wet but predicted moderate, do not promote yet.
- If the mistakes are mostly borderline, promote the expanded model with caution.

## wet_predicted_moderate

| # | File path | True label | Predicted label | Confidence | Notes |
| ---: | --- | --- | --- | ---: | --- |
| 1 | `backend/dataset/processed/wet/20250427_220157_jpg.jpg` | wet | moderate | 95.50% | Check whether this image is clearly wet or visually closer to moderate. |
| 2 | `backend/dataset/processed/wet/20250427_220249_jpg.jpg` | wet | moderate | 93.44% | Check whether this image is clearly wet or visually closer to moderate. |
| 3 | `backend/dataset/processed/wet/20250427_220205_jpg.jpg` | wet | moderate | 92.96% | Check whether this image is clearly wet or visually closer to moderate. |
| 4 | `backend/dataset/processed/wet/20250427_220208_jpg.jpg` | wet | moderate | 92.33% | Check whether this image is clearly wet or visually closer to moderate. |
| 5 | `backend/dataset/processed/wet/20250427_220139_jpg.jpg` | wet | moderate | 91.85% | Check whether this image is clearly wet or visually closer to moderate. |
| 6 | `backend/dataset/processed/wet/20250427_220101_jpg.jpg` | wet | moderate | 90.76% | Check whether this image is clearly wet or visually closer to moderate. |
| 7 | `backend/dataset/processed/wet/20250427_220357_jpg.jpg` | wet | moderate | 90.29% | Check whether this image is clearly wet or visually closer to moderate. |
| 8 | `backend/dataset/processed/wet/20250427_220200_jpg.jpg` | wet | moderate | 89.55% | Check whether this image is clearly wet or visually closer to moderate. |
| 9 | `backend/dataset/processed/wet/20250427_220222_jpg.jpg` | wet | moderate | 89.00% | Check whether this image is clearly wet or visually closer to moderate. |
| 10 | `backend/dataset/processed/wet/kaggle_40-100_40-100_Z3_jpg.jpg` | wet | moderate | 86.78% | Check whether this image is clearly wet or visually closer to moderate. |
| 11 | `backend/dataset/processed/wet/20250427_220356_jpg.jpg` | wet | moderate | 86.41% | Check whether this image is clearly wet or visually closer to moderate. |
| 12 | `backend/dataset/processed/wet/20250427_220143_jpg.jpg` | wet | moderate | 86.28% | Check whether this image is clearly wet or visually closer to moderate. |
| 13 | `backend/dataset/processed/wet/20250427_220235_jpg.jpg` | wet | moderate | 86.10% | Check whether this image is clearly wet or visually closer to moderate. |
| 14 | `backend/dataset/processed/wet/20250427_220421_jpg.jpg` | wet | moderate | 85.86% | Check whether this image is clearly wet or visually closer to moderate. |
| 15 | `backend/dataset/processed/wet/20250427_220103_jpg.jpg` | wet | moderate | 85.65% | Check whether this image is clearly wet or visually closer to moderate. |
| 16 | `backend/dataset/processed/wet/20250427_220148_jpg.jpg` | wet | moderate | 84.75% | Check whether this image is clearly wet or visually closer to moderate. |
| 17 | `backend/dataset/processed/wet/20250427_220151_jpg.jpg` | wet | moderate | 84.17% | Check whether this image is clearly wet or visually closer to moderate. |
| 18 | `backend/dataset/processed/wet/20250427_220203_jpg.jpg` | wet | moderate | 84.16% | Check whether this image is clearly wet or visually closer to moderate. |
| 19 | `backend/dataset/processed/wet/20250427_220056_jpg.jpg` | wet | moderate | 83.37% | Check whether this image is clearly wet or visually closer to moderate. |
| 20 | `backend/dataset/processed/wet/20250427_220220_jpg.jpg` | wet | moderate | 82.71% | Check whether this image is clearly wet or visually closer to moderate. |
| 21 | `backend/dataset/processed/wet/20250427_220058_jpg.jpg` | wet | moderate | 82.63% | Check whether this image is clearly wet or visually closer to moderate. |
| 22 | `backend/dataset/processed/wet/20250427_220334_jpg.jpg` | wet | moderate | 81.08% | Check whether this image is clearly wet or visually closer to moderate. |
| 23 | `backend/dataset/processed/wet/20250427_220406_jpg.jpg` | wet | moderate | 80.58% | Check whether this image is clearly wet or visually closer to moderate. |
| 24 | `backend/dataset/processed/wet/20250427_220408_jpg.jpg` | wet | moderate | 80.25% | Check whether this image is clearly wet or visually closer to moderate. |
| 25 | `backend/dataset/processed/wet/20250427_220401_jpg.jpg` | wet | moderate | 79.80% | Check whether this image is clearly wet or visually closer to moderate. |
| 26 | `backend/dataset/processed/wet/20250427_220411_jpg.jpg` | wet | moderate | 79.59% | Check whether this image is clearly wet or visually closer to moderate. |
| 27 | `backend/dataset/processed/wet/kaggle_40-100_40-100_19b_jpg.jpg` | wet | moderate | 78.95% | Check whether this image is clearly wet or visually closer to moderate. |
| 28 | `backend/dataset/processed/wet/20250427_220416_jpg.jpg` | wet | moderate | 78.52% | Check whether this image is clearly wet or visually closer to moderate. |
| 29 | `backend/dataset/processed/wet/20250427_220353_jpg.jpg` | wet | moderate | 77.77% | Check whether this image is clearly wet or visually closer to moderate. |
| 30 | `backend/dataset/processed/wet/20250427_220343_jpg.jpg` | wet | moderate | 77.13% | Check whether this image is clearly wet or visually closer to moderate. |
| 31 | `backend/dataset/processed/wet/20250427_220242_jpg.jpg` | wet | moderate | 77.11% | Check whether this image is clearly wet or visually closer to moderate. |
| 32 | `backend/dataset/processed/wet/20250427_220427_jpg.jpg` | wet | moderate | 76.06% | Check whether this image is clearly wet or visually closer to moderate. |
| 33 | `backend/dataset/processed/wet/20250427_220330_jpg.jpg` | wet | moderate | 75.73% | Check whether this image is clearly wet or visually closer to moderate. |
| 34 | `backend/dataset/processed/wet/20250427_220105_jpg.jpg` | wet | moderate | 75.70% | Check whether this image is clearly wet or visually closer to moderate. |
| 35 | `backend/dataset/processed/wet/20250427_220336_jpg.jpg` | wet | moderate | 75.12% | Check whether this image is clearly wet or visually closer to moderate. |
| 36 | `backend/dataset/processed/wet/kaggle_40-100_40-100_20b_jpg.jpg` | wet | moderate | 75.07% | Check whether this image is clearly wet or visually closer to moderate. |
| 37 | `backend/dataset/processed/wet/20250427_202043_jpg.jpg` | wet | moderate | 74.97% | Check whether this image is clearly wet or visually closer to moderate. |
| 38 | `backend/dataset/processed/wet/20250427_220227_jpg.jpg` | wet | moderate | 74.78% | Check whether this image is clearly wet or visually closer to moderate. |
| 39 | `backend/dataset/processed/wet/20250427_220338_jpg.jpg` | wet | moderate | 72.61% | Check whether this image is clearly wet or visually closer to moderate. |
| 40 | `backend/dataset/processed/wet/20250427_220225_jpg.jpg` | wet | moderate | 70.93% | Check whether this image is clearly wet or visually closer to moderate. |
| 41 | `backend/dataset/processed/wet/20250427_220317 (1)_jpg.jpg` | wet | moderate | 70.23% | Check whether this image is clearly wet or visually closer to moderate. |
| 42 | `backend/dataset/processed/wet/20250427_220424_jpg.jpg` | wet | moderate | 69.52% | Check whether this image is clearly wet or visually closer to moderate. |
| 43 | `backend/dataset/processed/wet/20250427_215849_jpg.jpg` | wet | moderate | 69.07% | Check whether this image is clearly wet or visually closer to moderate. |
| 44 | `backend/dataset/processed/wet/20250427_220214_jpg.jpg` | wet | moderate | 68.84% | Check whether this image is clearly wet or visually closer to moderate. |
| 45 | `backend/dataset/processed/wet/20250427_220332_jpg.jpg` | wet | moderate | 67.56% | Check whether this image is clearly wet or visually closer to moderate. |
| 46 | `backend/dataset/processed/wet/20250427_220340_jpg.jpg` | wet | moderate | 66.57% | Check whether this image is clearly wet or visually closer to moderate. |
| 47 | `backend/dataset/processed/wet/20250427_220011_jpg.jpg` | wet | moderate | 66.56% | Check whether this image is clearly wet or visually closer to moderate. |
| 48 | `backend/dataset/processed/wet/20250427_215956_jpg.jpg` | wet | moderate | 66.42% | Check whether this image is clearly wet or visually closer to moderate. |
| 49 | `backend/dataset/processed/wet/20250427_220237_jpg.jpg` | wet | moderate | 66.25% | Check whether this image is clearly wet or visually closer to moderate. |
| 50 | `backend/dataset/processed/wet/20250427_220415_jpg.jpg` | wet | moderate | 65.97% | Check whether this image is clearly wet or visually closer to moderate. |
| 51 | `backend/dataset/processed/wet/20250427_220153_jpg.jpg` | wet | moderate | 65.24% | Check whether this image is clearly wet or visually closer to moderate. |
| 52 | `backend/dataset/processed/wet/kaggle_40-100_40-100_2C_jpg.jpg` | wet | moderate | 65.11% | Check whether this image is clearly wet or visually closer to moderate. |
| 53 | `backend/dataset/processed/wet/20250427_220245_jpg.jpg` | wet | moderate | 64.81% | Check whether this image is clearly wet or visually closer to moderate. |
| 54 | `backend/dataset/processed/wet/20250427_220331_jpg.jpg` | wet | moderate | 64.49% | Check whether this image is clearly wet or visually closer to moderate. |
| 55 | `backend/dataset/processed/wet/20250427_220400_jpg.jpg` | wet | moderate | 64.29% | Check whether this image is clearly wet or visually closer to moderate. |
| 56 | `backend/dataset/processed/wet/20250427_220048_jpg.jpg` | wet | moderate | 64.27% | Check whether this image is clearly wet or visually closer to moderate. |
| 57 | `backend/dataset/processed/wet/kaggle_40-100_40-100_25b_jpg.jpg` | wet | moderate | 63.47% | Check whether this image is clearly wet or visually closer to moderate. |
| 58 | `backend/dataset/processed/wet/20250427_220321_jpg.jpg` | wet | moderate | 62.60% | Check whether this image is clearly wet or visually closer to moderate. |
| 59 | `backend/dataset/processed/wet/20250427_220233_jpg.jpg` | wet | moderate | 60.25% | Check whether this image is clearly wet or visually closer to moderate. |
| 60 | `backend/dataset/processed/wet/20250427_215900_jpg.jpg` | wet | moderate | 60.24% | Check whether this image is clearly wet or visually closer to moderate. |
| 61 | `backend/dataset/processed/wet/20250427_220311_jpg.jpg` | wet | moderate | 60.08% | Check whether this image is clearly wet or visually closer to moderate. |
| 62 | `backend/dataset/processed/wet/20250427_220306_jpg.jpg` | wet | moderate | 59.35% | Check whether this image is clearly wet or visually closer to moderate. |
| 63 | `backend/dataset/processed/wet/20250427_215616_jpg.jpg` | wet | moderate | 58.84% | Check whether this image is clearly wet or visually closer to moderate. |
| 64 | `backend/dataset/processed/wet/20250427_202232_jpg.jpg` | wet | moderate | 58.09% | Check whether this image is clearly wet or visually closer to moderate. |
| 65 | `backend/dataset/processed/wet/20250427_220354_jpg.jpg` | wet | moderate | 57.82% | Check whether this image is clearly wet or visually closer to moderate. |
| 66 | `backend/dataset/processed/wet/20250427_215717_jpg.jpg` | wet | moderate | 57.57% | Check whether this image is clearly wet or visually closer to moderate. |
| 67 | `backend/dataset/processed/wet/20250427_220313_jpg.jpg` | wet | moderate | 56.13% | Check whether this image is clearly wet or visually closer to moderate. |
| 68 | `backend/dataset/processed/wet/20250427_220304_jpg.jpg` | wet | moderate | 56.02% | Check whether this image is clearly wet or visually closer to moderate. |
| 69 | `backend/dataset/processed/wet/20250427_220317_jpg.jpg` | wet | moderate | 54.29% | Check whether this image is clearly wet or visually closer to moderate. |
| 70 | `backend/dataset/processed/wet/20250427_220231_jpg.jpg` | wet | moderate | 54.14% | Check whether this image is clearly wet or visually closer to moderate. |
| 71 | `backend/dataset/processed/wet/20250427_220308_jpg.jpg` | wet | moderate | 53.94% | Check whether this image is clearly wet or visually closer to moderate. |
| 72 | `backend/dataset/processed/wet/20250427_220404_jpg.jpg` | wet | moderate | 53.42% | Check whether this image is clearly wet or visually closer to moderate. |
| 73 | `backend/dataset/processed/wet/20250427_215700_jpg.jpg` | wet | moderate | 53.28% | Check whether this image is clearly wet or visually closer to moderate. |
| 74 | `backend/dataset/processed/wet/20250427_220257_jpg.jpg` | wet | moderate | 52.63% | Check whether this image is clearly wet or visually closer to moderate. |
| 75 | `backend/dataset/processed/wet/20250427_220316_jpg.jpg` | wet | moderate | 51.54% | Check whether this image is clearly wet or visually closer to moderate. |
| 76 | `backend/dataset/processed/wet/20250427_211349_jpg.jpg` | wet | moderate | 51.38% | Check whether this image is clearly wet or visually closer to moderate. |
| 77 | `backend/dataset/processed/wet/20250427_215711_jpg.jpg` | wet | moderate | 50.96% | Check whether this image is clearly wet or visually closer to moderate. |
| 78 | `backend/dataset/processed/wet/20250427_220252_jpg.jpg` | wet | moderate | 50.23% | Check whether this image is clearly wet or visually closer to moderate. |
| 79 | `backend/dataset/processed/wet/20250427_220346_jpg.jpg` | wet | moderate | 49.65% | Check whether this image is clearly wet or visually closer to moderate. |
| 80 | `backend/dataset/processed/wet/20250427_220347_jpg.jpg` | wet | moderate | 48.75% | Check whether this image is clearly wet or visually closer to moderate. |
| 81 | `backend/dataset/processed/wet/20250427_220259_jpg.jpg` | wet | moderate | 48.49% | Check whether this image is clearly wet or visually closer to moderate. |
| 82 | `backend/dataset/processed/wet/20250427_220005_jpg.jpg` | wet | moderate | 48.32% | Check whether this image is clearly wet or visually closer to moderate. |
| 83 | `backend/dataset/processed/wet/kaggle_40-100_40-100_X3_jpg.jpg` | wet | moderate | 48.18% | Check whether this image is clearly wet or visually closer to moderate. |
| 84 | `backend/dataset/processed/wet/20250427_220325_jpg.jpg` | wet | moderate | 47.66% | Check whether this image is clearly wet or visually closer to moderate. |
| 85 | `backend/dataset/processed/wet/20250427_220247_jpg.jpg` | wet | moderate | 47.65% | Check whether this image is clearly wet or visually closer to moderate. |
| 86 | `backend/dataset/processed/wet/kaggle_40-100_40-100_3_2733076_jpg.jpg` | wet | moderate | 46.07% | Check whether this image is clearly wet or visually closer to moderate. |
| 87 | `backend/dataset/processed/wet/20250427_215752_jpg.jpg` | wet | moderate | 44.93% | Check whether this image is clearly wet or visually closer to moderate. |
| 88 | `backend/dataset/processed/wet/20250427_220045_jpg.jpg` | wet | moderate | 43.39% | Check whether this image is clearly wet or visually closer to moderate. |
| 89 | `backend/dataset/processed/wet/20250427_215754_jpg.jpg` | wet | moderate | 41.74% | Check whether this image is clearly wet or visually closer to moderate. |
| 90 | `backend/dataset/processed/wet/20250427_220314_jpg.jpg` | wet | moderate | 36.13% | Check whether this image is clearly wet or visually closer to moderate. |

## dry_predicted_moderate

| # | File path | True label | Predicted label | Confidence | Notes |
| ---: | --- | --- | --- | ---: | --- |
| 1 | `backend/dataset/processed/dry/kaggle_11-20_10-20_I3_jpg.jpg` | dry | moderate | 93.26% | Check whether this image is clearly dry or visually closer to moderate. |
| 2 | `backend/dataset/processed/dry/kaggle_11-20_10-20_G1_jpg.jpg` | dry | moderate | 91.93% | Check whether this image is clearly dry or visually closer to moderate. |
| 3 | `backend/dataset/processed/dry/20250428_195736_jpg.jpg` | dry | moderate | 88.25% | Check whether this image is clearly dry or visually closer to moderate. |
| 4 | `backend/dataset/processed/dry/20250428_195832_jpg.jpg` | dry | moderate | 87.86% | Check whether this image is clearly dry or visually closer to moderate. |
| 5 | `backend/dataset/processed/dry/20250428_195712_jpg.jpg` | dry | moderate | 86.08% | Check whether this image is clearly dry or visually closer to moderate. |
| 6 | `backend/dataset/processed/dry/20250428_195835_jpg.jpg` | dry | moderate | 85.84% | Check whether this image is clearly dry or visually closer to moderate. |
| 7 | `backend/dataset/processed/dry/20250428_195856_jpg.jpg` | dry | moderate | 85.08% | Check whether this image is clearly dry or visually closer to moderate. |
| 8 | `backend/dataset/processed/dry/20250428_211057_jpg.jpg` | dry | moderate | 84.42% | Check whether this image is clearly dry or visually closer to moderate. |
| 9 | `backend/dataset/processed/dry/20250428_170418_jpg.jpg` | dry | moderate | 83.67% | Check whether this image is clearly dry or visually closer to moderate. |
| 10 | `backend/dataset/processed/dry/20250428_171724_jpg.jpg` | dry | moderate | 83.27% | Check whether this image is clearly dry or visually closer to moderate. |
| 11 | `backend/dataset/processed/dry/20250428_195738_jpg.jpg` | dry | moderate | 81.75% | Check whether this image is clearly dry or visually closer to moderate. |
| 12 | `backend/dataset/processed/dry/20250428_211154_jpg.jpg` | dry | moderate | 81.52% | Check whether this image is clearly dry or visually closer to moderate. |
| 13 | `backend/dataset/processed/dry/20250428_200016_jpg.jpg` | dry | moderate | 81.47% | Check whether this image is clearly dry or visually closer to moderate. |
| 14 | `backend/dataset/processed/dry/20250428_211255_jpg.jpg` | dry | moderate | 80.78% | Check whether this image is clearly dry or visually closer to moderate. |
| 15 | `backend/dataset/processed/dry/20250428_211237_jpg.jpg` | dry | moderate | 79.45% | Check whether this image is clearly dry or visually closer to moderate. |
| 16 | `backend/dataset/processed/dry/20250428_211051_jpg.jpg` | dry | moderate | 79.41% | Check whether this image is clearly dry or visually closer to moderate. |
| 17 | `backend/dataset/processed/dry/20250428_170420_jpg.jpg` | dry | moderate | 77.26% | Check whether this image is clearly dry or visually closer to moderate. |
| 18 | `backend/dataset/processed/dry/20250428_171654_jpg.jpg` | dry | moderate | 76.51% | Check whether this image is clearly dry or visually closer to moderate. |
| 19 | `backend/dataset/processed/dry/20250428_211233_jpg.jpg` | dry | moderate | 75.08% | Check whether this image is clearly dry or visually closer to moderate. |
| 20 | `backend/dataset/processed/dry/20250428_211144_jpg.jpg` | dry | moderate | 74.73% | Check whether this image is clearly dry or visually closer to moderate. |
| 21 | `backend/dataset/processed/dry/20250428_211152_jpg.jpg` | dry | moderate | 73.89% | Check whether this image is clearly dry or visually closer to moderate. |
| 22 | `backend/dataset/processed/dry/20250428_210633_jpg.jpg` | dry | moderate | 73.87% | Check whether this image is clearly dry or visually closer to moderate. |
| 23 | `backend/dataset/processed/dry/20250428_210635_jpg.jpg` | dry | moderate | 73.62% | Check whether this image is clearly dry or visually closer to moderate. |
| 24 | `backend/dataset/processed/dry/kaggle_0-10_0-10_Q1Kel3Gambar3_jpg.jpg` | dry | moderate | 73.38% | Check whether this image is clearly dry or visually closer to moderate. |
| 25 | `backend/dataset/processed/dry/20250428_195704_jpg.jpg` | dry | moderate | 71.73% | Check whether this image is clearly dry or visually closer to moderate. |
| 26 | `backend/dataset/processed/dry/20250428_211200_jpg.jpg` | dry | moderate | 71.29% | Check whether this image is clearly dry or visually closer to moderate. |
| 27 | `backend/dataset/processed/dry/20250428_211232_jpg.jpg` | dry | moderate | 70.80% | Check whether this image is clearly dry or visually closer to moderate. |
| 28 | `backend/dataset/processed/dry/kaggle_11-20_10-20_Q2Kel2Titik4_jpg.jpg` | dry | moderate | 70.27% | Check whether this image is clearly dry or visually closer to moderate. |
| 29 | `backend/dataset/processed/dry/20250428_210955_jpg.jpg` | dry | moderate | 70.18% | Check whether this image is clearly dry or visually closer to moderate. |
| 30 | `backend/dataset/processed/dry/20250428_171643_jpg.jpg` | dry | moderate | 70.09% | Check whether this image is clearly dry or visually closer to moderate. |
| 31 | `backend/dataset/processed/dry/20250428_171329_jpg.jpg` | dry | moderate | 69.72% | Check whether this image is clearly dry or visually closer to moderate. |
| 32 | `backend/dataset/processed/dry/20250428_171646_jpg.jpg` | dry | moderate | 69.30% | Check whether this image is clearly dry or visually closer to moderate. |
| 33 | `backend/dataset/processed/dry/20250428_210951_jpg.jpg` | dry | moderate | 69.11% | Check whether this image is clearly dry or visually closer to moderate. |
| 34 | `backend/dataset/processed/dry/20250428_195945_jpg.jpg` | dry | moderate | 68.88% | Check whether this image is clearly dry or visually closer to moderate. |
| 35 | `backend/dataset/processed/dry/kaggle_11-20_10-20_P1_jpeg.jpg` | dry | moderate | 68.22% | Check whether this image is clearly dry or visually closer to moderate. |
| 36 | `backend/dataset/processed/dry/kaggle_11-20_10-20_H1_jpg.jpg` | dry | moderate | 67.46% | Check whether this image is clearly dry or visually closer to moderate. |
| 37 | `backend/dataset/processed/dry/20250428_195734_jpg.jpg` | dry | moderate | 67.46% | Check whether this image is clearly dry or visually closer to moderate. |
| 38 | `backend/dataset/processed/dry/20250428_171110_jpg.jpg` | dry | moderate | 65.42% | Check whether this image is clearly dry or visually closer to moderate. |
| 39 | `backend/dataset/processed/dry/20250428_170434_jpg.jpg` | dry | moderate | 65.18% | Check whether this image is clearly dry or visually closer to moderate. |
| 40 | `backend/dataset/processed/dry/20250428_200007_jpg.jpg` | dry | moderate | 63.20% | Check whether this image is clearly dry or visually closer to moderate. |
| 41 | `backend/dataset/processed/dry/20250428_195859_jpg.jpg` | dry | moderate | 62.73% | Check whether this image is clearly dry or visually closer to moderate. |
| 42 | `backend/dataset/processed/dry/20250428_210733_jpg.jpg` | dry | moderate | 62.36% | Check whether this image is clearly dry or visually closer to moderate. |
| 43 | `backend/dataset/processed/dry/20250428_195817_jpg.jpg` | dry | moderate | 62.08% | Check whether this image is clearly dry or visually closer to moderate. |
| 44 | `backend/dataset/processed/dry/20250428_171703_jpg.jpg` | dry | moderate | 61.86% | Check whether this image is clearly dry or visually closer to moderate. |
| 45 | `backend/dataset/processed/dry/20250428_171641_jpg.jpg` | dry | moderate | 61.47% | Check whether this image is clearly dry or visually closer to moderate. |
| 46 | `backend/dataset/processed/dry/20250428_170300_jpg.jpg` | dry | moderate | 61.07% | Check whether this image is clearly dry or visually closer to moderate. |
| 47 | `backend/dataset/processed/dry/20250428_210953_jpg.jpg` | dry | moderate | 60.78% | Check whether this image is clearly dry or visually closer to moderate. |
| 48 | `backend/dataset/processed/dry/20250428_195909_jpg.jpg` | dry | moderate | 60.75% | Check whether this image is clearly dry or visually closer to moderate. |
| 49 | `backend/dataset/processed/dry/20250428_211005_jpg.jpg` | dry | moderate | 60.68% | Check whether this image is clearly dry or visually closer to moderate. |
| 50 | `backend/dataset/processed/dry/20250428_200015_jpg.jpg` | dry | moderate | 60.67% | Check whether this image is clearly dry or visually closer to moderate. |
| 51 | `backend/dataset/processed/dry/20250428_170144_jpg.jpg` | dry | moderate | 59.73% | Check whether this image is clearly dry or visually closer to moderate. |
| 52 | `backend/dataset/processed/dry/20250428_195725_jpg.jpg` | dry | moderate | 58.13% | Check whether this image is clearly dry or visually closer to moderate. |
| 53 | `backend/dataset/processed/dry/20250428_211203_jpg.jpg` | dry | moderate | 58.13% | Check whether this image is clearly dry or visually closer to moderate. |
| 54 | `backend/dataset/processed/dry/20250428_171647_jpg.jpg` | dry | moderate | 57.41% | Check whether this image is clearly dry or visually closer to moderate. |
| 55 | `backend/dataset/processed/dry/20250428_211002_jpg.jpg` | dry | moderate | 57.12% | Check whether this image is clearly dry or visually closer to moderate. |
| 56 | `backend/dataset/processed/dry/20250428_195702_jpg.jpg` | dry | moderate | 57.01% | Check whether this image is clearly dry or visually closer to moderate. |
| 57 | `backend/dataset/processed/dry/20250428_210737_jpg.jpg` | dry | moderate | 56.52% | Check whether this image is clearly dry or visually closer to moderate. |
| 58 | `backend/dataset/processed/dry/20250428_171338_jpg.jpg` | dry | moderate | 56.34% | Check whether this image is clearly dry or visually closer to moderate. |
| 59 | `backend/dataset/processed/dry/20250428_211156_jpg.jpg` | dry | moderate | 56.32% | Check whether this image is clearly dry or visually closer to moderate. |
| 60 | `backend/dataset/processed/dry/20250428_211253_jpg.jpg` | dry | moderate | 56.13% | Check whether this image is clearly dry or visually closer to moderate. |
| 61 | `backend/dataset/processed/dry/20250428_211240_jpg.jpg` | dry | moderate | 55.65% | Check whether this image is clearly dry or visually closer to moderate. |
| 62 | `backend/dataset/processed/dry/20250428_211014_jpg.jpg` | dry | moderate | 55.45% | Check whether this image is clearly dry or visually closer to moderate. |
| 63 | `backend/dataset/processed/dry/20250428_195953_jpg.jpg` | dry | moderate | 54.83% | Check whether this image is clearly dry or visually closer to moderate. |
| 64 | `backend/dataset/processed/dry/20250428_195912_jpg.jpg` | dry | moderate | 54.62% | Check whether this image is clearly dry or visually closer to moderate. |
| 65 | `backend/dataset/processed/dry/20250428_211250_jpg.jpg` | dry | moderate | 54.14% | Check whether this image is clearly dry or visually closer to moderate. |
| 66 | `backend/dataset/processed/dry/20250428_171111_jpg.jpg` | dry | moderate | 53.89% | Check whether this image is clearly dry or visually closer to moderate. |
| 67 | `backend/dataset/processed/dry/20250428_170425_jpg.jpg` | dry | moderate | 53.37% | Check whether this image is clearly dry or visually closer to moderate. |
| 68 | `backend/dataset/processed/dry/20250428_171711_jpg.jpg` | dry | moderate | 53.34% | Check whether this image is clearly dry or visually closer to moderate. |
| 69 | `backend/dataset/processed/dry/20250428_170431_jpg.jpg` | dry | moderate | 53.32% | Check whether this image is clearly dry or visually closer to moderate. |
| 70 | `backend/dataset/processed/dry/20250428_171250_jpg.jpg` | dry | moderate | 52.99% | Check whether this image is clearly dry or visually closer to moderate. |
| 71 | `backend/dataset/processed/dry/20250428_171306_jpg.jpg` | dry | moderate | 52.67% | Check whether this image is clearly dry or visually closer to moderate. |
| 72 | `backend/dataset/processed/dry/20250428_171708_jpg.jpg` | dry | moderate | 52.60% | Check whether this image is clearly dry or visually closer to moderate. |
| 73 | `backend/dataset/processed/dry/20250428_195820_jpg.jpg` | dry | moderate | 52.18% | Check whether this image is clearly dry or visually closer to moderate. |
| 74 | `backend/dataset/processed/dry/20250428_210746_jpg.jpg` | dry | moderate | 51.81% | Check whether this image is clearly dry or visually closer to moderate. |
| 75 | `backend/dataset/processed/dry/20250428_211049_jpg.jpg` | dry | moderate | 51.65% | Check whether this image is clearly dry or visually closer to moderate. |
| 76 | `backend/dataset/processed/dry/20250428_195800_jpg.jpg` | dry | moderate | 50.78% | Check whether this image is clearly dry or visually closer to moderate. |
| 77 | `backend/dataset/processed/dry/20250428_171308_jpg.jpg` | dry | moderate | 50.67% | Check whether this image is clearly dry or visually closer to moderate. |
| 78 | `backend/dataset/processed/dry/20250428_211235_jpg.jpg` | dry | moderate | 50.65% | Check whether this image is clearly dry or visually closer to moderate. |
| 79 | `backend/dataset/processed/dry/20250428_171328_jpg.jpg` | dry | moderate | 50.56% | Check whether this image is clearly dry or visually closer to moderate. |
| 80 | `backend/dataset/processed/dry/20250428_200001_jpg.jpg` | dry | moderate | 50.40% | Check whether this image is clearly dry or visually closer to moderate. |
| 81 | `backend/dataset/processed/dry/20250428_170209_jpg.jpg` | dry | moderate | 49.42% | Check whether this image is clearly dry or visually closer to moderate. |
| 82 | `backend/dataset/processed/dry/20250428_195628_jpg.jpg` | dry | moderate | 49.17% | Check whether this image is clearly dry or visually closer to moderate. |
| 83 | `backend/dataset/processed/dry/20250428_200002_jpg.jpg` | dry | moderate | 48.40% | Check whether this image is clearly dry or visually closer to moderate. |
| 84 | `backend/dataset/processed/dry/20250428_195748_jpg.jpg` | dry | moderate | 47.53% | Check whether this image is clearly dry or visually closer to moderate. |
| 85 | `backend/dataset/processed/dry/20250428_171705_jpg.jpg` | dry | moderate | 46.93% | Check whether this image is clearly dry or visually closer to moderate. |
| 86 | `backend/dataset/processed/dry/20250428_211246_jpg.jpg` | dry | moderate | 46.32% | Check whether this image is clearly dry or visually closer to moderate. |
| 87 | `backend/dataset/processed/dry/kaggle_0-10_0-10_Q1Kel5Gambar5.JPG_jpg.jpg` | dry | moderate | 46.30% | Check whether this image is clearly dry or visually closer to moderate. |
| 88 | `backend/dataset/processed/dry/kaggle_0-10_0-10_A1_jpg.jpg` | dry | moderate | 42.91% | Check whether this image is clearly dry or visually closer to moderate. |
| 89 | `backend/dataset/processed/dry/20250428_195925_jpg.jpg` | dry | moderate | 42.51% | Check whether this image is clearly dry or visually closer to moderate. |
| 90 | `backend/dataset/processed/dry/kaggle_11-20_10-20_Q2Kel2Titik5_jpg.jpg` | dry | moderate | 42.27% | Check whether this image is clearly dry or visually closer to moderate. |

## moderate_predicted_wrong

| # | File path | True label | Predicted label | Confidence | Notes |
| ---: | --- | --- | --- | ---: | --- |
| 1 | `backend/dataset/processed/moderate/20250427_230213_jpg.jpg` | moderate | wet | 81.94% | Check whether the moderate label is visually defensible. |
| 2 | `backend/dataset/processed/moderate/kaggle_21-40_20-40_13a_jpg.jpg` | moderate | dry | 69.09% | Check whether the moderate label is visually defensible. |
| 3 | `backend/dataset/processed/moderate/20250428_010433_jpg.jpg` | moderate | dry | 65.74% | Check whether the moderate label is visually defensible. |
| 4 | `backend/dataset/processed/moderate/20250428_010436_jpg.jpg` | moderate | dry | 64.49% | Check whether the moderate label is visually defensible. |
| 5 | `backend/dataset/processed/moderate/kaggle_21-40_20-40_16bC_jpg.jpg` | moderate | dry | 62.64% | Check whether the moderate label is visually defensible. |
| 6 | `backend/dataset/processed/moderate/20250427_230543_jpg.jpg` | moderate | dry | 62.14% | Check whether the moderate label is visually defensible. |
| 7 | `backend/dataset/processed/moderate/kaggle_21-40_20-40_Z4_jpg.jpg` | moderate | dry | 54.26% | Check whether the moderate label is visually defensible. |
| 8 | `backend/dataset/processed/moderate/kaggle_21-40_20-40_K3_jpg.jpg` | moderate | dry | 53.27% | Check whether the moderate label is visually defensible. |
| 9 | `backend/dataset/processed/moderate/kaggle_21-40_20-40_P4_jpeg.jpg` | moderate | dry | 50.16% | Check whether the moderate label is visually defensible. |
| 10 | `backend/dataset/processed/moderate/kaggle_21-40_20-40_4_jpg.jpg` | moderate | dry | 46.06% | Check whether the moderate label is visually defensible. |
