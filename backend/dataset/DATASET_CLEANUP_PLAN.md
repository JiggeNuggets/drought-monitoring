# Dataset Cleanup Plan

Generated: 2026-05-17

## Scope

This plan reviews the imported Kaggle soil moisture images before another retraining round. No model was retrained, no active backend model was replaced, no Flutter UI was changed, and no backend API schema was changed.

Labels remain:

- `dry`
- `moderate`
- `wet`

The classifier remains limited to visible soil surface condition only. This cleanup does not add pH, NPK, exact soil moisture percentage, or exact drought measurement.

## Review Inputs

Kaggle images currently merged into `backend/dataset/raw`:

| Current label | Source mapping | Imported images |
| --- | --- | ---: |
| dry | `0-10` and `11-20` | 104 |
| moderate | `21-40` | 45 |
| wet | `40-100` | 51 |
| **Total** |  | **200** |

Cleanup staging folders were created:

- `backend/dataset/review_cleanup/keep/dry`
- `backend/dataset/review_cleanup/keep/moderate`
- `backend/dataset/review_cleanup/keep/wet`
- `backend/dataset/review_cleanup/remove_or_relabel/`

For practical review, `remove_or_relabel` also contains label subfolders:

- `backend/dataset/review_cleanup/remove_or_relabel/dry`
- `backend/dataset/review_cleanup/remove_or_relabel/moderate`
- `backend/dataset/review_cleanup/remove_or_relabel/wet`

Contact sheets and index files were also created in `backend/dataset/review_cleanup/`.

## Cleanup Decision Summary

| Current label | Imported | Keep for next cleaned dataset | Remove or relabel before retraining |
| --- | ---: | ---: | ---: |
| dry | 104 | 70 | 34 |
| moderate | 45 | 32 | 13 |
| wet | 51 | 13 | 38 |
| **Total** | **200** | **115** | **85** |

## Main Findings

### Kaggle `40-100 -> wet`

This folder is the main cleanup risk. Many images do not clearly show wet soil surface. Common issues:

- grass or plant dominance
- straw or dead vegetation covering the soil
- hard shadows or bright glare
- visible soil that looks closer to moderate than wet
- field-background photos where wet soil is not the dominant visual signal

Recommendation: keep only the clearly wet examples as wet training data. Move the rest to `remove_or_relabel/wet` until a human reviewer can decide whether they should be relabeled as moderate or removed.

### Kaggle `21-40 -> moderate`

This folder is mixed but usable after cleanup. Several images look dry, grass-heavy, shadow-heavy, or too ambiguous for a clean moderate label.

Recommendation: keep the more defensible moderate surface photos and remove/relabel the dry-looking or low-soil-visibility samples.

### Kaggle `0-10` and `11-20 -> dry`

The `0-10` set is mostly useful as dry data. The `11-20` set contains more borderline moderate-looking samples, vegetation, and shadow-heavy photos.

Recommendation: do not add more dry images for now. Keep the clearest dry examples and remove/relabel ambiguous `11-20` images so the next retraining does not overlearn moderate-looking dry labels.

## Files to Keep

The recommended keep copies are staged here:

- `backend/dataset/review_cleanup/keep/dry` - 70 files
- `backend/dataset/review_cleanup/keep/moderate` - 32 files
- `backend/dataset/review_cleanup/keep/wet` - 13 files

Use these folders as the source of truth for which Kaggle imports should remain in the cleaned dataset. The main raw dataset has not been modified yet.

## Files to Remove or Relabel

The recommended noisy copies are staged here:

- `backend/dataset/review_cleanup/remove_or_relabel/dry` - 34 files
- `backend/dataset/review_cleanup/remove_or_relabel/moderate` - 13 files
- `backend/dataset/review_cleanup/remove_or_relabel/wet` - 38 files

These should not be used in the next retraining run unless manually relabeled.

### Dry Remove or Relabel Candidates

These are mostly from the `11-20` source folder and often look moderate, plant-heavy, or shadow-heavy:

```text
kaggle_11-20_10-20_D1.jpg
kaggle_11-20_10-20_D2.jpg
kaggle_11-20_10-20_D3.jpg
kaggle_11-20_10-20_D4.jpg
kaggle_11-20_10-20_E1.jpg
kaggle_11-20_10-20_E2.jpg
kaggle_11-20_10-20_E3.jpg
kaggle_11-20_10-20_E4.jpg
kaggle_11-20_10-20_F1.jpg
kaggle_11-20_10-20_F2.jpg
kaggle_11-20_10-20_F4.jpg
kaggle_11-20_10-20_G1.jpg
kaggle_11-20_10-20_G2.jpg
kaggle_11-20_10-20_G3.jpg
kaggle_11-20_10-20_G4.jpg
kaggle_11-20_10-20_H2.jpg
kaggle_11-20_10-20_H3.jpg
kaggle_11-20_10-20_I1.jpg
kaggle_11-20_10-20_I2.jpg
kaggle_11-20_10-20_I3.jpg
kaggle_11-20_10-20_I4.png
kaggle_11-20_10-20_J2.png
kaggle_11-20_10-20_J3.png
kaggle_11-20_10-20_N1.jpg
kaggle_11-20_10-20_N2.jpg
kaggle_11-20_10-20_O3.jpg
kaggle_11-20_10-20_O4.jpg
kaggle_11-20_10-20_Q2Kel2Titik2.jpg
kaggle_11-20_10-20_Q2Kel2Titik3.jpg
kaggle_11-20_10-20_Q2Kel2Titik4.jpg
kaggle_11-20_10-20_Q2Kel2Titik5.jpg
kaggle_11-20_10-20_sygttk1.jpg
kaggle_11-20_10-20_syttk.3.jpg
kaggle_11-20_10-20_syttk4.jpg
```

### Moderate Remove or Relabel Candidates

These are dry-looking, shadow-heavy, grass/straw-heavy, or not ideal moderate examples:

```text
kaggle_21-40_20-40_13a.jpg
kaggle_21-40_20-40_14b.jpg
kaggle_21-40_20-40_1a.jpg
kaggle_21-40_20-40_24b.jpg
kaggle_21-40_20-40_2a.jpg
kaggle_21-40_20-40_5a.jpg
kaggle_21-40_20-40_K3.jpg
kaggle_21-40_20-40_L1.jpg
kaggle_21-40_20-40_L3.jpg
kaggle_21-40_20-40_L4.jpg
kaggle_21-40_20-40_P3.jpeg
kaggle_21-40_20-40_P4.jpeg
kaggle_21-40_20-40_Z4.jpg
```

### Wet Remove or Relabel Candidates

These are the highest-priority cleanup items. Many look grass/straw-dominant, shadow-heavy, or moderate-looking rather than clearly wet:

```text
kaggle_40-100_40-100_1.jpg
kaggle_40-100_40-100_19b.jpg
kaggle_40-100_40-100_1_4545908.jpg
kaggle_40-100_40-100_2.jpg
kaggle_40-100_40-100_22b.jpg
kaggle_40-100_40-100_22bC.jpg
kaggle_40-100_40-100_23b.jpg
kaggle_40-100_40-100_25b.jpg
kaggle_40-100_40-100_2C.jpg
kaggle_40-100_40-100_2_4008578.jpg
kaggle_40-100_40-100_3.jpg
kaggle_40-100_40-100_3_2733076.jpg
kaggle_40-100_40-100_3_3918524.jpg
kaggle_40-100_40-100_4.jpg
kaggle_40-100_40-100_4_4009548.jpg
kaggle_40-100_40-100_a1.jpg
kaggle_40-100_40-100_a2.jpg
kaggle_40-100_40-100_a2C.jpg
kaggle_40-100_40-100_a3.jpg
kaggle_40-100_40-100_a4.jpg
kaggle_40-100_40-100_V1.jpg
kaggle_40-100_40-100_V2.jpg
kaggle_40-100_40-100_V3.jpg
kaggle_40-100_40-100_V4.jpg
kaggle_40-100_40-100_W3.jpg
kaggle_40-100_40-100_W3C.jpg
kaggle_40-100_40-100_W4.jpg
kaggle_40-100_40-100_W4C.jpg
kaggle_40-100_40-100_X1.jpg
kaggle_40-100_40-100_X2.jpg
kaggle_40-100_40-100_X4.jpg
kaggle_40-100_40-100_Y1.jpg
kaggle_40-100_40-100_Y2.jpg
kaggle_40-100_40-100_Y3.jpg
kaggle_40-100_40-100_Y4.jpg
kaggle_40-100_40-100_Z1.jpg
kaggle_40-100_40-100_Z3.jpg
kaggle_40-100_40-100_Z3C.jpg
```

## Projected Class Balance After Cleanup

Current raw dataset after Phase 5A:

| Class | Current raw count |
| --- | ---: |
| dry | 491 |
| moderate | 429 |
| wet | 457 |
| **Total** | **1,377** |

If the staged `remove_or_relabel` candidates are excluded before preprocessing:

| Class | Current raw | Remove/relabel candidates | Projected cleaned raw |
| --- | ---: | ---: | ---: |
| dry | 491 | 34 | 457 |
| moderate | 429 | 13 | 416 |
| wet | 457 | 38 | 419 |
| **Total** | **1,377** | **85** | **1,292** |

Balance assessment:

- Projected cleaned counts are reasonably balanced.
- Largest class: dry at 457.
- Smallest class: moderate at 416.
- Max/min ratio: about 1.10.
- No major class balance warning after cleanup, but moderate and wet should still receive priority in future local collection.

## Recommended Next Local Data Collection

Do not add more dry images for now.

Prioritize:

- clear wet soil examples
- clear moderate soil examples
- local Philippine/Davao field photos
- wet mud and saturated clods where soil is visible
- moderate soil that is not shiny-wet and not cracked-dry
- different lighting conditions, including sun, shade, and cloudy conditions
- phone photos from normal farmer scanning distance

Avoid:

- near-duplicates from the same angle
- images dominated by grass, straw, leaves, shoes, tools, or concrete
- extreme shadows where soil condition is unclear
- adding only one class in a way that unbalances dry, moderate, and wet

Suggested first collection target:

| Class | Add next |
| --- | ---: |
| dry | 0 |
| moderate | 40 to 60 clear local photos |
| wet | 40 to 60 clear local photos |

## Next Retraining Strategy

Recommended settings for the next candidate model:

- image size: 224x224
- batch size: 4
- epochs: 8 to 10 maximum
- early stopping enabled
- restore best weights
- save best validation model only
- use class weights carefully after cleanup
- keep train/validation split clean
- save the next model as a separate file before any backend promotion
- evaluate active, expanded, and next cleaned-label model before replacement

Recommended evaluation gates:

- overall accuracy improves or remains strong
- wet recall improves from the expanded model
- moderate recall remains strong
- dry/wet confusion remains low
- wet F1-score does not drop significantly
- manual review of wet mistakes shows mostly borderline or label-noisy cases

## Final Recommendation

Complete this cleanup before retraining. The main priority is improving wet recall by removing weak `40-100 -> wet` imports that do not clearly show wet visible soil condition, then adding clearer local wet and moderate field photos.

## Cleanup Applied

Applied: 2026-05-17

The staged cleanup was applied to the active raw dataset. No files were permanently deleted. No model was retrained, no active backend model was replaced, no Flutter UI was changed, and no backend API schema was changed.

Noisy Kaggle-imported files were moved from:

- `backend/dataset/raw/dry`
- `backend/dataset/raw/moderate`
- `backend/dataset/raw/wet`

into quarantine:

- `backend/dataset/quarantine_removed_kaggle/dry`
- `backend/dataset/quarantine_removed_kaggle/moderate`
- `backend/dataset/quarantine_removed_kaggle/wet`

Moved to quarantine:

| Class | Files moved |
| --- | ---: |
| dry | 34 |
| moderate | 13 |
| wet | 38 |
| **Total** | **85** |

The old processed dataset images were cleared and regenerated from the cleaned raw dataset.

Regenerated reports:

- `backend/dataset/dataset_report.json`
- `backend/dataset/dataset_report.md`
- `backend/dataset/preprocessing_report.json`
- `backend/dataset/preprocessing_report.md`

Final raw dataset after cleanup:

| Class | Raw images |
| --- | ---: |
| dry | 457 |
| moderate | 416 |
| wet | 419 |
| **Total** | **1,292** |

Final processed dataset after cleanup:

| Class | Processed images |
| --- | ---: |
| dry | 457 |
| moderate | 416 |
| wet | 419 |
| **Total** | **1,292** |

Quality checks:

| Check | Result |
| --- | ---: |
| unreadable images | 0 |
| unsupported files | 0 |
| skipped unreadable during preprocessing | 0 |
| skipped unsupported during preprocessing | 0 |
| failed preprocessing writes | 0 |

Class balance after cleanup is acceptable. The largest class is `dry` with 457 images and the smallest class is `moderate` with 416 images, giving an approximate max/min ratio of 1.10.

Next step: retrain a new cleaned-dataset candidate model separately, then evaluate it against both the active model and the previous expanded model before any promotion.
