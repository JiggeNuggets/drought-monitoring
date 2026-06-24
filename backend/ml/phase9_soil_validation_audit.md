# Phase 9 Soil Image Validation Audit

## Current Scan Flow Audited

1. Farmer selects camera or gallery image in the Flutter app.
2. App attempts online backend analysis when the analysis service is available.
3. If the backend is unavailable, app falls back to offline TFLite inference.
4. A successful `AnalysisResult` opens the Result screen.
5. The result is saved to local scan history with date and time.

Before Phase 9, any image that reached the dry/moderate/wet model could be classified, including non-soil images such as laptop screens, hands, tools, or objects.

## Validation Added

The farmer app now runs a local soil-surface validity check before backend upload or offline TFLite classification. The check looks for visible soil-like color and texture patterns, and rejects common non-soil patterns such as screen/sky blue, plant-only green, bright walls/paper, and smooth hand-like images.

If validation fails, the app shows:

- `Image not accepted`
- `Soil surface not clearly detected. Please retake a clear photo of the soil.`
- `This photo does not clearly show soil surface. Please retake the photo with the camera close to the ground.`

Invalid scans do not open the Result screen and are not saved to local scan history.

## Confidence Gate

The app also rejects very low-confidence classifications before saving or displaying a result. This is a guardrail only; it is not a replacement for a trained soil-vs-non-soil validator.

## Remaining Risk

The current validator is a conservative heuristic because no binary soil-vs-non-soil model exists yet. Some soil-like non-soil surfaces such as dirt-colored floors or roads may still pass. A future binary validator should be trained using `backend/dataset/non_soil/` plus representative soil photos.
