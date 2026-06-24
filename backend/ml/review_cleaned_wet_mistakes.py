from __future__ import annotations

import json
import shutil
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from evaluate_model import (
    CLEANED_METADATA_PATH,
    CLEANED_MODEL_PATH,
    DATASET_DIR,
    IMAGE_SIZE,
    ML_ROOT,
    PROJECT_ROOT,
    get_class_names,
    import_tensorflow,
    load_dataset,
    load_metadata,
    normalize_path,
)


REPORT_MD = ML_ROOT / "misclassification_review_cleaned_wet_predicted_moderate.md"
REPORT_JSON = ML_ROOT / "misclassification_review_cleaned_wet_predicted_moderate.json"
REVIEW_ROOT = ML_ROOT / "review_samples" / "cleaned"
REVIEW_GROUP = "wet_predicted_moderate"
REVIEW_GROUP_DIR = REVIEW_ROOT / REVIEW_GROUP
REVIEW_NOTE = "Manual review note: "


def main() -> int:
    print("Starting cleaned model wet -> moderate review.")
    print(f"Dataset directory: {DATASET_DIR}")
    print(f"Model path: {CLEANED_MODEL_PATH}")

    metadata = load_metadata(CLEANED_METADATA_PATH)
    class_names = get_class_names(metadata)

    tf = import_tensorflow()
    model = tf.keras.models.load_model(CLEANED_MODEL_PATH)
    dataset, file_paths = load_dataset(tf=tf, class_names=class_names)

    records = collect_wet_predicted_moderate(
        model=model,
        dataset=dataset,
        file_paths=file_paths,
        class_names=class_names,
    )
    export_review_samples(records)

    report = build_json_report(metadata=metadata, class_names=class_names, records=records)
    REPORT_JSON.write_text(json.dumps(report, indent=2), encoding="utf-8")
    REPORT_MD.write_text(build_markdown_report(report), encoding="utf-8")

    print("")
    print("Cleaned wet -> moderate review complete.")
    print(f"{REVIEW_GROUP}: {len(records)}")
    print(f"Markdown report saved to: {REPORT_MD}")
    print(f"JSON report saved to: {REPORT_JSON}")
    print(f"Review samples saved to: {REVIEW_GROUP_DIR}")
    return 0


def collect_wet_predicted_moderate(
    model: Any,
    dataset: Any,
    file_paths: list[str],
    class_names: list[str],
) -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    file_index = 0

    for image_batch, label_batch in dataset:
        probabilities_batch = model.predict(image_batch, verbose=0)
        labels = [int(label) for label in label_batch.numpy().tolist()]

        for probabilities_row, true_index in zip(probabilities_batch, labels):
            probabilities = [float(value) for value in probabilities_row]
            predicted_index = max(range(len(class_names)), key=probabilities.__getitem__)
            true_label = class_names[true_index]
            predicted_label = class_names[predicted_index]

            if true_label == "wet" and predicted_label == "moderate":
                records.append(
                    {
                        "file_path": normalize_path(file_paths[file_index]),
                        "true_label": true_label,
                        "predicted_label": predicted_label,
                        "confidence": probabilities[predicted_index],
                        "review_note": REVIEW_NOTE,
                    }
                )

            file_index += 1

    records.sort(key=lambda item: item["confidence"], reverse=True)
    return records


def export_review_samples(records: list[dict[str, Any]]) -> None:
    reset_review_group_dir()

    for index, record in enumerate(records, start=1):
        source_path = PROJECT_ROOT / record["file_path"]
        if not source_path.is_file():
            raise SystemExit(f"Review source image not found: {source_path}")

        destination_name = build_sample_filename(index, record, source_path.suffix)
        shutil.copy2(source_path, REVIEW_GROUP_DIR / destination_name)


def reset_review_group_dir() -> None:
    if REVIEW_GROUP_DIR.exists():
        review_group_dir = REVIEW_GROUP_DIR.resolve()
        review_root = REVIEW_ROOT.resolve()
        if not review_group_dir.is_relative_to(review_root):
            raise SystemExit(f"Refusing to reset review folder outside cleaned review root: {review_group_dir}")
        shutil.rmtree(review_group_dir)

    REVIEW_GROUP_DIR.mkdir(parents=True, exist_ok=True)


def build_sample_filename(index: int, record: dict[str, Any], suffix: str) -> str:
    original_name = Path(record["file_path"]).stem
    confidence = int(round(record["confidence"] * 1000))
    safe_name = "".join(
        character if character.isalnum() or character in {"-", "_"} else "_"
        for character in original_name
    )
    return f"{index:03d}_conf{confidence:03d}_{safe_name}{suffix.lower()}"


def build_json_report(
    metadata: dict[str, Any],
    class_names: list[str],
    records: list[dict[str, Any]],
) -> dict[str, Any]:
    return {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "model_key": "cleaned",
        "model_path": normalize_path(str(CLEANED_MODEL_PATH)),
        "model_name": metadata.get("model_name", "soil_surface_mobilenetv2"),
        "dataset_source": normalize_path(str(DATASET_DIR)),
        "image_size": {"width": IMAGE_SIZE[0], "height": IMAGE_SIZE[1]},
        "class_names": class_names,
        "review_focus": "true wet predicted as moderate",
        "count": len(records),
        "review_sample_dir": normalize_path(str(REVIEW_GROUP_DIR)),
        "decision_guide": {
            "recommend_promotion": "If most samples are borderline wet/moderate.",
            "do_not_promote_yet": "If many samples are clearly wet.",
            "next_phase": "If acceptable, recommend Phase 5K promotion.",
        },
        "records": records,
    }


def build_markdown_report(report: dict[str, Any]) -> str:
    lines = [
        "# Cleaned Model Wet Predicted Moderate Review",
        "",
        f"Generated: {report['generated_at']}",
        "",
        "## Scope",
        "",
        f"- Model: `{report['model_path']}`",
        f"- Dataset: `{report['dataset_source']}`",
        f"- Review samples: `{report['review_sample_dir']}`",
        "- Labels: dry, moderate, wet",
        "- Focus: true `wet` predicted as `moderate`",
        "- Limitation: visible soil surface classification only",
        "",
        "## Summary",
        "",
        f"- Matching mistakes: {report['count']}",
        "- Active backend model: unchanged",
        "- Training: not run",
        "",
        "## Decision Guide",
        "",
        "- Recommend promotion if most samples are borderline wet/moderate.",
        "- Do not promote yet if many samples are clearly wet.",
        "- If acceptable, recommend Phase 5K promotion.",
        "",
        "## Samples",
        "",
        "| # | File path | True label | Predicted label | Confidence | Short review note |",
        "| ---: | --- | --- | --- | ---: | --- |",
    ]

    if not report["records"]:
        lines.append("| - | - | - | - | - | No matching records. |")

    for index, record in enumerate(report["records"], start=1):
        lines.append(
            f"| {index} | `{record['file_path']}` | {record['true_label']} | "
            f"{record['predicted_label']} | {record['confidence'] * 100:.2f}% | "
            f"{record['review_note']} |"
        )

    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    raise SystemExit(main())
