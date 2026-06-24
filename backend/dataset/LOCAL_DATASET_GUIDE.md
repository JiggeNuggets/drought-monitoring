# Local Dataset Expansion Guide

This guide prepares AgriVision for a future retraining round using local Philippine/Davao phone photos. Do not retrain yet. Keep labels limited to `dry`, `moderate`, and `wet`.

AgriVision is a visible soil condition classifier and drought risk indicator. It does not measure pH, NPK, nitrogen, phosphorus, potassium, exact soil moisture percentage, or exact drought measurement.

## Current Dataset Status

Current raw dataset counts:

| Class | Current raw images |
| --- | ---: |
| dry | 387 |
| moderate | 384 |
| wet | 406 |
| **Total** | **1,177** |

Current evaluation summary:

| Class | Precision | Recall | F1-score |
| --- | ---: | ---: | ---: |
| dry | 93.82% | 90.18% | 91.96% |
| moderate | 92.11% | 76.04% | 83.31% |
| wet | 79.71% | 95.81% | 87.02% |

Known weaknesses from the evaluation report:

- `moderate` has the lowest recall at 76.04%.
- 74 moderate images were predicted as wet.
- 25 dry images were predicted as wet.
- Wet predictions are overrepresented compared with the true class distribution.

## Local Additions Folder Structure

Place new local images here before any future preprocessing or retraining:

```text
backend/dataset/local_additions/dry/
backend/dataset/local_additions/moderate/
backend/dataset/local_additions/wet/
```

Recommended filename format:

```text
davao_<class>_<location-or-field>_<YYYYMMDD>_<sequence>.jpg
```

Examples:

```text
davao_dry_calinan_20260517_001.jpg
davao_moderate_tugbok_20260517_001.jpg
davao_wet_buhangin_20260517_001.jpg
```

## First Collection Target

Add a balanced first batch:

| Class | First target |
| --- | ---: |
| dry | 150 images |
| moderate | 150 images |
| wet | 150 images |
| **Total** | **450 images** |

Do not add only dry images. Because moderate is often confused with wet, prioritize clear and borderline moderate examples, but keep the three classes balanced. If one class becomes ahead by more than 50 images, pause that class and collect the others.

## What To Photograph

Collect local field photos that look like real farmer app inputs:

- Dry soil under direct sunlight.
- Dry soil with shadows.
- Dry soil with crop leaves, weeds, or small plants partly visible.
- Cracked dry soil.
- Moderate soil that is neither clearly dry nor visibly wet.
- Wet soil after rain or irrigation.
- Soil under morning, midday, afternoon, and cloudy lighting.
- Common field backgrounds in Davao or nearby Philippine farms.
- Different soil colors and textures found locally.
- Photos from multiple phones when possible.

## Photo Angles

Use these angles for every class:

- Top-down photo, phone pointed mostly straight at the soil.
- Slight diagonal angle, about 30 to 45 degrees.
- Close-up where soil fills most of the frame.
- Wider photo with some nearby crop or field context.

Take several photos per field condition, but move the phone between shots. Avoid taking many near-identical photos from the same position.

## Lighting Coverage

For each class, collect examples under:

- Bright direct sunlight.
- Partial shade.
- Cloudy daylight.
- Late afternoon light.
- Light shadow from plants or farmer body.

Do not use flash as the main collection style unless farmers commonly scan that way. A few flash images are acceptable only as edge cases.

## What Not To Include

Do not include images where:

- Soil is not visible or occupies only a small part of the image.
- The frame is mostly shoes, hands, tools, bags, concrete, road, or sky.
- The image is extremely blurry or too dark to inspect.
- The image is a screenshot, edited graphic, duplicate, or downloaded web image.
- There is a visible sensor reading, exact moisture percentage, pH, NPK, nitrogen, phosphorus, or potassium label in the image.
- The class label is only guessed without field observation.

## Labeling Rules

Use the labels as visible soil condition classes, not exact measurements.

### dry

Use `dry` when the visible soil surface appears dry, dusty, pale, crusted, or cracked. Dry samples may include plant shadows or crop edges, but the soil surface should still be visible.

### moderate

Use `moderate` when the visible soil surface is not clearly dry and not clearly wet. This class is important because the current model often confuses moderate with wet. Include borderline examples that look slightly moist but not saturated.

### wet

Use `wet` when the visible soil surface appears dark, recently watered, muddy, or visibly moist. Avoid labeling standing water alone as wet soil unless soil texture is still visible.

## Duplicate Avoidance

Avoid duplicates before adding images to a class folder:

- Do not submit burst photos that look almost identical.
- Keep only one image from a set if the framing, lighting, and soil patch are nearly the same.
- Vary the distance, angle, and field area.
- Separate photos from videos by sampling frames several seconds apart.
- Keep original filenames or add a sequence number that makes duplicates easy to spot.

## Video Frame Extraction Plan

If real field videos are available later, extract frames for `dry`, `moderate`, and `wet` only after reviewing the video manually.

Recommended approach:

- Extract one frame every 2 to 5 seconds, not every frame.
- Remove near-duplicates.
- Label frames based on visible soil condition.
- Keep frames from the same video together in either train or validation during future splitting to avoid leakage.

## Balance Plan

Initial target after adding 450 local images:

| Class | Current | Add first | Target after first batch |
| --- | ---: | ---: | ---: |
| dry | 387 | 150 | 537 |
| moderate | 384 | 150 | 534 |
| wet | 406 | 150 | 556 |

This keeps the dataset reasonably balanced while adding local coverage.

Second batch recommendation:

- Review the next evaluation report first.
- If moderate recall remains low, add 100 to 150 more moderate images plus matching dry and wet images to keep balance.
- If dry is still predicted as wet, add dry photos with shadows, darker soil, plants, and uneven lighting.
- If wet predictions remain overrepresented, add better moderate/wet boundary examples and review labels for wet images that may actually be moderate.

## Before Future Retraining

Before retraining in a later phase:

- Inspect all local additions for readability and class label quality.
- Remove duplicates and near-duplicates.
- Keep the validation split clean by field/source/video group.
- Update dataset inspection reports.
- Preprocess local additions using the existing dataset pipeline or a carefully documented extension.
- Compare performance per class, not only overall accuracy.

## Expected Improvement Focus

The next retraining round should aim to:

- Improve moderate recall.
- Reduce moderate predicted as wet.
- Reduce dry predicted as wet.
- Avoid making wet overrepresented in predictions.
- Improve local Philippine/Davao field robustness.

