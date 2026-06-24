# Wet-Class Improvement Guide

Generated: 2026-05-17

## Scope

This guide prepares Phase 5K data collection before any new model promotion. It does not retrain a model, replace the active backend model, change the Flutter UI, or change the backend API schema.

Labels remain:

- `dry`
- `moderate`
- `wet`

The classifier remains limited to visible soil surface condition only. Do not add exact soil moisture percentage, exact drought measurement, pH, NPK, or lab-style measurements to the labels.

## Phase 5J Finding

The cleaned model improved overall performance, but it should not be promoted yet. Manual review found that 15 of 16 `wet -> moderate` mistakes looked clearly wet.

Reviewed samples are stored in:

- `backend/ml/review_samples/cleaned/wet_predicted_moderate`

Review report:

- `backend/ml/manual_review_decision_cleaned.md`

## Common Visual Patterns in the 16 Wet -> Moderate Mistakes

| Pattern | Found in review | Why it matters |
| --- | --- | --- |
| Shiny mud | Very common | The model still sometimes treats reflective wet mud as `moderate`. |
| Saturated dark soil | Common | Dark wet cracks and saturated clods need stronger `wet` representation. |
| Grass or straw cover | Rare in this exact set, but common in field data risk | Field photos may hide the soil signal, so collect controlled examples with visible soil plus light grass/straw. |
| Shadows | Mild to moderate | Shadows can make wet soil look less clearly reflective or can hide surface shine. |
| Mixed wet/dry patches | Present in the borderline Kaggle sample | The wet/moderate boundary needs examples where damp field soil is not fully saturated. |
| Camera angle | Mostly close-up, downward soil photos | Add both close-up and normal farmer scanning distance so the model does not overfit to one angle. |
| Brightness/contrast | Mixed bright glare and dull wet surfaces | Add wet examples in sun, shade, and cloudy light so shine and dark saturation are both learned. |

Main conclusion: the next data round should add clear local wet examples that look like shiny mud, saturated clods, dark wet soil, and puddle-adjacent soil. It should also add matching moderate examples so the boundary improves instead of simply pushing more images into `wet`.

## New Collection Folders

Use these folders for the next local photo batch:

- `backend/dataset/local_additions_phase2/wet`
- `backend/dataset/local_additions_phase2/moderate`
- `backend/dataset/local_additions_phase2/dry_optional`

Keep these folders separate from `backend/dataset/raw` until the batch has been reviewed.

## Recommended First Batch

| Class | Target new photos | Priority |
| --- | ---: | --- |
| wet | 100 | Required |
| moderate | 100 | Required |
| dry_optional | 0 to 50 | Only if dry becomes underrepresented or has obvious real-use gaps |

Do not add dry photos by default. The current issue is the wet/moderate boundary, and adding too much dry data can distract from the targeted fix.

## Wet Photo Collection Instructions

Collect `wet` photos when the visible soil surface has one or more of these traits:

- shiny wet mud
- saturated, sticky, or glossy clods
- dark wet soil with visible moisture
- soil beside puddles or recently watered areas, as long as soil is still visible
- wet soil with a small amount of grass or straw, if soil remains the main subject
- wet soil in sunlight, shade, and cloudy lighting
- wet soil from both close-up and normal phone scanning distance

Recommended wet coverage:

| Wet subtype | Target |
| --- | ---: |
| Shiny mud close-ups | 25 |
| Saturated dark soil or wet clods | 25 |
| Puddle-adjacent soil with visible soil surface | 20 |
| Wet soil with light grass/straw cover | 15 |
| Wet soil under shade or uneven lighting | 15 |

## Moderate Photo Collection Instructions

Collect `moderate` photos that are visibly damp or healthy-looking but not shiny-wet. These should help the model learn what is close to wet but not wet.

Good `moderate` examples:

- damp soil without surface shine
- darker-than-dry soil that does not look saturated
- crumbly or compacted soil with no water sheen
- mixed damp and dry patches where the dominant surface is not glossy
- field soil with light grass/straw where visible soil is damp but not wet mud
- shaded soil that is not shiny or sticky

Recommended moderate coverage:

| Moderate subtype | Target |
| --- | ---: |
| Damp but non-shiny soil | 30 |
| Dark moderate soil, no gloss | 25 |
| Mixed damp/dry patches | 20 |
| Moderate soil with light grass/straw cover | 15 |
| Shade or uneven-lighting moderate examples | 10 |

## Dry Optional Collection

Only add `dry_optional` photos if review shows dry is weak in real use or if the next batch needs class balance support.

Acceptable dry optional photos:

- clearly dry loose soil
- pale or dusty soil
- cracked dry soil
- dry soil with sparse grass or straw where soil remains visible

Avoid adding dry photos that look damp, muddy, or shadow-darkened.

## Wet vs Moderate Labeling Guide

Use `wet` when:

- the soil surface is shiny, glossy, sticky, or reflective
- the soil looks saturated or freshly watered
- there are wet clods, slick mud, or puddle-adjacent soil
- dark wet cracks or wet surfaces are visually obvious

Use `moderate` when:

- the soil is damp but not shiny
- the surface is darker than dry soil but not saturated
- soil looks moist enough for plants but not muddy
- the image has mixed damp/dry patches and the dominant visible soil is not glossy

When unsure:

- If shine, slickness, or saturation is visible, label `wet`.
- If the soil is merely dark or damp without shine, label `moderate`.
- If grass, straw, shadow, or blur hides the soil condition, do not use the image yet.

## Images to Avoid

Avoid adding images with:

- near-duplicate frames from the same angle and distance
- soil mostly hidden by grass, straw, leaves, tools, shoes, concrete, or hands
- heavy blur or motion blur
- extreme glare where soil texture cannot be read
- extreme shadow where wetness cannot be judged
- standing water with little or no visible soil
- edited filters, screenshots, collages, or images with text overlays
- uncertain labels chosen only to fill a quota

## Near-Duplicate Rules

Avoid overloading the dataset with the same patch of soil.

Use this rule of thumb:

- Keep at most 2 to 3 photos from the same soil patch.
- Change angle, distance, or lighting if taking more than one photo.
- Prefer different fields, garden beds, rows, or soil textures.
- Remove photos that only differ by a tiny hand movement.

## Suggested File Naming

Use simple descriptive names before merging:

```text
wet_local_phase2_001.jpg
wet_local_phase2_002.jpg
moderate_local_phase2_001.jpg
moderate_local_phase2_002.jpg
dry_optional_local_phase2_001.jpg
```

Keep original file extensions as `.jpg`, `.jpeg`, or `.png`.

## Review Before Merge

Before moving phase2 files into the main raw dataset:

1. Open each phase2 folder as thumbnails.
2. Remove blurry, duplicate, or low-soil-visibility photos.
3. Check every `wet` image for clear shine, saturation, wet clods, or puddle-adjacent visible soil.
4. Check every `moderate` image for damp-but-not-shiny soil.
5. Move uncertain examples to a temporary hold folder instead of forcing a label.
6. Confirm the final added set is roughly balanced between wet and moderate.

## Retraining Plan After New Data Is Ready

Do this only after the phase2 batch has been collected and reviewed.

1. Merge reviewed phase2 images into the raw dataset:
   - `backend/dataset/local_additions_phase2/wet` -> `backend/dataset/raw/wet`
   - `backend/dataset/local_additions_phase2/moderate` -> `backend/dataset/raw/moderate`
   - `backend/dataset/local_additions_phase2/dry_optional` -> `backend/dataset/raw/dry` only if dry additions are approved
2. Run preprocessing to regenerate `backend/dataset/processed`.
3. Retrain a separate candidate model with early stopping and restore-best-weights enabled.
4. Save the candidate under a new filename. Do not overwrite the active model.
5. Evaluate the active model and the new candidate on the same processed dataset.
6. Compare overall accuracy, wet recall, wet F1, moderate recall, and the wet/moderate confusion counts.
7. Export and manually review any new `wet -> moderate` mistakes.
8. Recommend promotion only if the remaining wet mistakes are mostly borderline wet/moderate or label-noisy.

## Promotion Gate

Do not promote the next model unless:

- wet recall stays strong or improves
- wet F1 stays strong or improves
- `wet -> moderate` mistakes decrease or become mostly borderline
- moderate recall does not collapse
- manual review no longer shows many clearly wet samples predicted as `moderate`
- active model replacement has a written decision report

## Final Recommendation

Collect the phase2 batch first: `wet +100`, `moderate +100`, and `dry_optional +0 to +50` only if needed. Then preprocess, retrain a separate candidate with early stopping, evaluate active vs new, and repeat manual review of `wet -> moderate` before any backend promotion.

