"""OpenCV classifier validation runner.

Walks the sample_inputs/{dry,moderate,wet} folders, runs the rule-based
soil classifier on every supported image, and writes a JSON + Markdown
report comparing predicted labels against the folder label.

This is a visible-surface validation harness only. It does not measure
soil moisture percentage and does not train any model.
"""

from __future__ import annotations

import json
import sys
import traceback
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

VALIDATION_DIR = Path(__file__).resolve().parent
BACKEND_DIR = VALIDATION_DIR.parent
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from app.services.soil_analyzer import (  # noqa: E402  (path set above)
    SoilAnalysisError,
    classify_soil_image,
)

SUPPORTED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp", ".bmp"}
LABELS = ("dry", "moderate", "wet")

LABEL_TO_PREDICTED = {
    "dry": "Dry Soil",
    "moderate": "Moderate Soil",
    "wet": "Wet Soil",
}
PREDICTED_TO_LABEL = {value: key for key, value in LABEL_TO_PREDICTED.items()}


def discover_samples(root: Path) -> dict[str, list[Path]]:
    samples: dict[str, list[Path]] = {}
    for label in LABELS:
        label_dir = root / label
        if not label_dir.is_dir():
            samples[label] = []
            continue
        files = [
            path
            for path in sorted(label_dir.iterdir())
            if path.is_file() and path.suffix.lower() in SUPPORTED_EXTENSIONS
        ]
        samples[label] = files
    return samples


def classify_safe(image_path: Path) -> dict[str, Any]:
    try:
        result = classify_soil_image(str(image_path))
        predicted_full = str(result["soil_condition"])
        predicted_label = PREDICTED_TO_LABEL.get(predicted_full, predicted_full.lower())
        return {
            "status": "ok",
            "predicted_label": predicted_label,
            "predicted_condition": predicted_full,
            "confidence": int(result["confidence"]),
            "visible_moisture_condition": result["visible_moisture_condition"],
            "risk_level": result["risk_level"],
        }
    except SoilAnalysisError as exc:
        return {"status": "error", "error": str(exc)}
    except Exception as exc:  # noqa: BLE001 - report unexpected errors instead of crashing
        return {
            "status": "error",
            "error": f"Unexpected failure: {exc}",
            "trace": traceback.format_exc(limit=2),
        }


def evaluate(samples: dict[str, list[Path]]) -> dict[str, Any]:
    per_file: list[dict[str, Any]] = []
    per_class_total: dict[str, int] = {label: 0 for label in LABELS}
    per_class_correct: dict[str, int] = {label: 0 for label in LABELS}
    misclassified: list[dict[str, Any]] = []
    errors: list[dict[str, Any]] = []

    for label, paths in samples.items():
        for image_path in paths:
            outcome = classify_safe(image_path)
            relative_name = image_path.name

            entry: dict[str, Any] = {
                "file": relative_name,
                "folder_label": label,
                "expected_condition": LABEL_TO_PREDICTED[label],
                **outcome,
            }
            per_file.append(entry)

            if outcome["status"] != "ok":
                errors.append(entry)
                continue

            per_class_total[label] += 1
            if outcome["predicted_label"] == label:
                per_class_correct[label] += 1
            else:
                misclassified.append(entry)

    total = sum(per_class_total.values())
    correct = sum(per_class_correct.values())
    accuracy = (correct / total) if total else 0.0

    per_class_accuracy = {
        label: (per_class_correct[label] / per_class_total[label])
        if per_class_total[label]
        else None
        for label in LABELS
    }

    return {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "scope": "Visible soil surface classification only. Not a soil moisture percentage.",
        "totals": {
            "images_tested": total,
            "correct_predictions": correct,
            "incorrect_predictions": total - correct,
            "errors": len(errors),
            "accuracy": round(accuracy, 4),
        },
        "per_class": {
            label: {
                "total": per_class_total[label],
                "correct": per_class_correct[label],
                "accuracy": (
                    round(per_class_accuracy[label], 4)
                    if per_class_accuracy[label] is not None
                    else None
                ),
            }
            for label in LABELS
        },
        "misclassified": misclassified,
        "errors": errors,
        "per_file": per_file,
    }


def render_markdown(report: dict[str, Any]) -> str:
    totals = report["totals"]
    per_class = report["per_class"]
    lines: list[str] = []

    lines.append("# OpenCV Soil Classifier Validation Report")
    lines.append("")
    lines.append(f"_Generated: {report['generated_at']}_")
    lines.append("")
    lines.append(
        "> Visible soil surface classification only. This is not a soil moisture "
        "percentage, sensor reading, or laboratory measurement."
    )
    lines.append("")

    lines.append("## Summary")
    lines.append("")
    lines.append(f"- Images tested: **{totals['images_tested']}**")
    lines.append(f"- Correct predictions: **{totals['correct_predictions']}**")
    lines.append(f"- Incorrect predictions: **{totals['incorrect_predictions']}**")
    lines.append(f"- Errors: **{totals['errors']}**")
    accuracy_pct = totals["accuracy"] * 100
    lines.append(f"- Overall accuracy: **{accuracy_pct:.2f}%**")
    lines.append("")

    lines.append("## Per-class accuracy")
    lines.append("")
    lines.append("| Class | Total | Correct | Accuracy |")
    lines.append("| --- | --- | --- | --- |")
    for label in LABELS:
        stats = per_class[label]
        accuracy = stats["accuracy"]
        accuracy_text = "n/a" if accuracy is None else f"{accuracy * 100:.2f}%"
        lines.append(
            f"| {label} | {stats['total']} | {stats['correct']} | {accuracy_text} |"
        )
    lines.append("")

    misclassified = report["misclassified"]
    lines.append("## Misclassified files")
    lines.append("")
    if not misclassified:
        lines.append("_None._")
    else:
        lines.append("| File | Expected | Predicted | Confidence |")
        lines.append("| --- | --- | --- | --- |")
        for entry in misclassified:
            lines.append(
                f"| {entry['file']} | {entry['folder_label']} | "
                f"{entry['predicted_label']} | {entry['confidence']} |"
            )
    lines.append("")

    errors = report["errors"]
    lines.append("## Errors")
    lines.append("")
    if not errors:
        lines.append("_None._")
    else:
        for entry in errors:
            lines.append(
                f"- `{entry['file']}` (folder: {entry['folder_label']}): {entry.get('error', 'unknown error')}"
            )
    lines.append("")

    return "\n".join(lines)


def main() -> int:
    sample_root = VALIDATION_DIR / "sample_inputs"
    results_dir = VALIDATION_DIR / "validation_results"
    results_dir.mkdir(parents=True, exist_ok=True)

    samples = discover_samples(sample_root)
    total_count = sum(len(paths) for paths in samples.values())

    print(f"Validation root: {sample_root}")
    for label in LABELS:
        print(f"  {label}: {len(samples[label])} image(s)")

    if total_count == 0:
        print(
            "No sample images found. Add JPG/PNG/WEBP files into "
            "backend/validation/sample_inputs/{dry,moderate,wet}/ and re-run."
        )

    report = evaluate(samples)

    json_path = results_dir / "report.json"
    md_path = results_dir / "report.md"

    json_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    md_path.write_text(render_markdown(report), encoding="utf-8")

    totals = report["totals"]
    print()
    print("=== Validation summary ===")
    print(f"Images tested:        {totals['images_tested']}")
    print(f"Correct predictions:  {totals['correct_predictions']}")
    print(f"Errors:               {totals['errors']}")
    print(f"Overall accuracy:     {totals['accuracy'] * 100:.2f}%")
    print()
    print(f"JSON report: {json_path}")
    print(f"MD   report: {md_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
