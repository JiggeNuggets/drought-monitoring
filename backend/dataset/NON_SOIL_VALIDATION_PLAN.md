# Non-Soil Validation Dataset Plan

Phase 9 adds a conservative local image validation step in the Flutter farmer app so obvious non-soil photos are rejected before dry/moderate/wet classification. This is not a replacement for a trained validator.

## Future Dataset Folder

Collect future non-soil examples under:

```text
backend/dataset/non_soil/
```

Prepared categories:

- `laptop_screens`
- `hands`
- `walls`
- `sky`
- `grass_only`
- `plants_only`
- `tools`
- `random_objects`
- `floor`
- `road`

## Collection Guidance

- Use the same phone/camera style expected from farmers.
- Include indoor and outdoor lighting.
- Include close, medium, and accidental camera angles.
- Include common false inputs such as laptop screens, hands, tools, footwear, concrete, road, plant leaves, and grass-only photos.
- Avoid near-duplicates. Keep enough variation in background, brightness, distance, and blur.

## Future Training Options

Preferred next step:

1. Train a separate binary validator: `soil` vs `non_soil`.
2. Run validator first in Flutter and backend.
3. If accepted as soil, run the existing dry/moderate/wet classifier.

Alternative:

1. Add a fourth class named `not_soil`.
2. Retrain the classifier as `dry`, `moderate`, `wet`, `not_soil`.
3. Only do this after enough non-soil images are collected and reviewed.

Do not retrain the main dry/moderate/wet model until this dataset has enough reviewed examples.
