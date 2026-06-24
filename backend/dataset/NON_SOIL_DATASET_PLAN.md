# Non-Soil Dataset Plan

This folder is for a future soil image validation dataset. Do not retrain in this phase.

## Purpose

Use `backend/dataset/non_soil/` to collect images that should be rejected before dry/moderate/wet soil classification. The future goal is to train a soil-vs-non-soil validator so the app can reject invalid scans more reliably than heuristic checks alone.

## Examples to Collect

Place examples in these folders:

- `backend/dataset/non_soil/screens`
- `backend/dataset/non_soil/hands`
- `backend/dataset/non_soil/floors`
- `backend/dataset/non_soil/roads`
- `backend/dataset/non_soil/walls`
- `backend/dataset/non_soil/plants_only`
- `backend/dataset/non_soil/tools`
- `backend/dataset/non_soil/random_objects`

Collect laptop screens, phone screens, hands, floors, roads, walls, plants-only or grass-only images with no visible soil, tools, and random objects.

## Important Warning

Do not mix non-soil images into the existing `dry`, `moderate`, or `wet` folders. Those folders must remain valid soil-surface examples only.

## Future Options

1. Train a separate binary validator: `soil` vs `non_soil`.
2. Add a fourth classifier class: `not_soil`.

The safer first option is a separate binary validator that runs before the existing dry/moderate/wet model.
