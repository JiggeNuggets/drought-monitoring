# Kaggle Soil Moisture Dataset Audit

Source path audited:

```text
C:\Users\wapak\Downloads\soil-moisture-kaggle
```

This audit prepares a safe import into AgriVision local dataset additions. No retraining was performed, no model files were changed, no Flutter UI was changed, and no backend API schema was changed.

AgriVision labels remain:

- `dry`
- `moderate`
- `wet`

AgriVision remains a visible soil condition classifier and drought risk indicator. This dataset import does not add pH, NPK, nitrogen, phosphorus, potassium, exact soil moisture percentage, or exact drought measurement features.

## Source Folder Counts

| Source folder | Supported images | Unreadable images | Unsupported files |
| --- | ---: | ---: | ---: |
| `0-10` | 50 | 0 | 0 |
| `11-20` | 54 | 0 | 0 |
| `21-40` | 45 | 0 | 0 |
| `40-100` | 51 | 0 | 0 |
| **Total** | **200** | **0** | **0** |

Notes:

- All files were readable images.
- File formats found: JPEG and PNG.
- The top-level folders are the source of truth for mapping.
- Some files are stored inside nested folders named `0-10`, `10-20`, `20-40`, and `40-100`, but they are still under the expected top-level folders.

## Visual Preview Findings

Representative images from each folder were previewed before import.

Findings:

- Images are mostly soil surface or field-ground photos.
- Many images include realistic field context such as grass, straw, leaves, shadows, and uneven lighting.
- The dataset is not composed only of clean close-up soil images.
- Some images are visually borderline, especially between moderate and wet.
- Some higher-range images may not look obviously wet in a visible-only photo, so final retraining should include manual review and per-class evaluation.

## Proposed Mapping

| Source folder | AgriVision label | Count |
| --- | --- | ---: |
| `0-10` | `dry` | 50 |
| `11-20` | `dry` | 54 |
| `21-40` | `moderate` | 45 |
| `40-100` | `wet` | 51 |

Mapped totals:

| AgriVision label | Imported images |
| --- | ---: |
| `dry` | 104 |
| `moderate` | 45 |
| `wet` | 51 |
| **Total** | **200** |

## Mapping Safety Assessment

The mapping is acceptable for a cautious local-additions import because the source folders appear to represent moisture ranges and the images are readable soil-surface/field-ground images.

However, this should be treated as a source-derived weak label import, not a final gold-standard dataset. Before retraining, review the imported images and remove obvious label mismatches, duplicates, near-duplicates, very blurry images, and photos where soil is not sufficiently visible.

Special cautions:

- `21-40 -> moderate` is important but may contain visually wet-looking examples.
- `40-100 -> wet` may contain photos where visible soil condition is partly hidden by grass or lighting.
- The imported batch adds more dry images than moderate or wet, so future local photo collection should prioritize moderate and wet to keep the dataset balanced.

## Import Destination

Images are imported into:

```text
backend/dataset/local_additions/dry
backend/dataset/local_additions/moderate
backend/dataset/local_additions/wet
```

Imported filenames use a `kaggle_<source-folder>_...` prefix so the source bucket remains traceable.

## Phase 5A Merge and Preprocessing Result

Generated reports:

- `backend/dataset/dataset_report.md`
- `backend/dataset/dataset_report.json`
- `backend/dataset/preprocessing_report.md`
- `backend/dataset/preprocessing_report.json`

Kaggle additions merged into the main raw dataset:

| AgriVision label | Kaggle images merged |
| --- | ---: |
| `dry` | 104 |
| `moderate` | 45 |
| `wet` | 51 |
| **Total** | **200** |

Final raw dataset after merge:

| AgriVision label | Raw images |
| --- | ---: |
| `dry` | 491 |
| `moderate` | 429 |
| `wet` | 457 |
| **Total** | **1,377** |

Final processed dataset after preprocessing:

| AgriVision label | Processed images |
| --- | ---: |
| `dry` | 491 |
| `moderate` | 429 |
| `wet` | 457 |
| **Total** | **1,377** |

Quality summary after merge:

- Unreadable images: 0
- Unsupported files: 0
- Failed preprocessing writes: 0

Class balance note:

- The dataset remains usable, but `dry` now has 62 more images than `moderate`.
- Future local collection should prioritize `moderate` and then `wet` examples before adding many more `dry` images.

## Recommended Next Step Before Retraining

Before any retraining phase:

- Inspect imported images class by class.
- Remove duplicates and near-duplicates.
- Remove images where soil surface is not visible enough.
- Consider adding more local Davao/Philippine moderate and wet phone photos to rebalance this Kaggle import.
- Keep train/validation splitting clean by source group.
- Evaluate per-class recall, especially moderate recall and dry/wet confusion.
