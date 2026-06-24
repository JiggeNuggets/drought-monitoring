from __future__ import annotations

import json
import shutil
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from evaluate_model import (
    DATASET_DIR,
    EXPANDED_METADATA_PATH,
    EXPANDED_MODEL_PATH,
    IMAGE_SIZE,
    ML_ROOT,
    PROJECT_ROOT,
    get_class_names,
    import_tensorflow,
    load_dataset,
    load_metadata,
    normalize_path,
)


REPORT_MD = ML_ROOT / "misclassification_review_expanded.md"
REPORT_JSON = ML_ROOT / "misclassification_review_expanded.json"
REVIEW_ROOT = ML_ROOT / "review_samples" / "expanded"

REVIEW_GROUPS = {
    "wet_predicted_moderate": {
        "true_label": "wet",
        "predicted_labels": {"moderate"},
        "manual_note": "Check whether this image is clearly wet or visually closer to moderate.",
    },
    "dry_predicted_moderate": {
        "true_label": "dry",
        "predicted_labels": {"moderate"},
        "manual_note": "Check whether this image is clearly dry or visually closer to moderate.",
    },
    "moderate_predicted_wrong": {
        "true_label": "moderate",
        "predicted_labels": {"dry", "wet"},
        "manual_note": "Check whether the moderate label is visually defensible.",
    },
}


def main() -> int:
    print("Starting expanded model misclassification review.")
    print(f"Dataset directory: {DATASET_DIR}")
    print(f"Model path: {EXPANDED_MODEL_PATH}")

    metadata = load_metadata(EXPANDED_METADATA_PATH)
    class_names = get_class_names(metadata)

    tf = import_tensorflow()
    model = tf.keras.models.load_model(EXPANDED_MODEL_PATH)
    dataset, file_paths = load_dataset(tf=tf, class_names=class_names)

    review_groups = collect_review_groups(
        model=model,
        dataset=dataset,
        file_paths=file_paths,
        class_names=class_names,
    )
    export_review_samples(review_groups)

    report = build_json_report(
        metadata=metadata,
        class_names=class_names,
        review_groups=review_groups,
    )
    REPORT_JSON.write_text(json.dumps(report, indent=2), encoding="utf-8")
    REPORT_MD.write_text(build_markdown_report(report), encoding="utf-8")

    print("")
    print("Misclassification review complete.")
    for group_name, records in review_groups.items():
        print(f"{group_name}: {len(records)}")
    print(f"Markdown report saved to: {REPORT_MD}")
    print(f"JSON report saved to: {REPORT_JSON}")
    print(f"Review samples saved to: {REVIEW_ROOT}")
    return 0


def collect_review_groups(
    model: Any,
    dataset: Any,
    file_paths: list[str],
    class_names: list[str],
) -> dict[str, list[dict[str, Any]]]:
    review_groups: dict[str, list[dict[str, Any]]] = {
        group_name: [] for group_name in REVIEW_GROUPS
    }
    file_index = 0

    for image_batch, label_batch in dataset:
        probabilities_batch = model.predict(image_batch, verbose=0)
        labels = [int(label) for label in label_batch.numpy().tolist()]

        for probabilities_row, true_index in zip(probabilities_batch, labels):
            probabilities = [float(value) for value in probabilities_row]
            predicted_index = max(range(len(class_names)), key=probabilities.__getitem__)
            true_label = class_names[true_index]
            predicted_label = class_names[predicted_index]
            confidence = probabilities[predicted_index]
            file_path = Path(file_paths[file_index])

            for group_name, group_config in REVIEW_GROUPS.items():
                if (
                    true_label == group_config["true_label"]
                    and predicted_label in group_config["predicted_labels"]
                ):
                    review_groups[group_name].append(
                        {
                            "file_path": normalize_path(str(file_path)),
                            "true_label": true_label,
                            "predicted_label": predicted_label,
                            "confidence": confidence,
                            "notes": group_config["manual_note"],
                        }
                    )
                    break

            file_index += 1

    for records in review_groups.values():
        records.sort(key=lambda item: item["confidence"], reverse=True)

    return review_groups


def export_review_samples(review_groups: dict[str, list[dict[str, Any]]]) -> None:
    reset_review_root()

    for group_name, records in review_groups.items():
        group_dir = REVIEW_ROOT / group_name
        group_dir.mkdir(parents=True, exist_ok=True)

        for index, record in enumerate(records, start=1):
            source_path = PROJECT_ROOT / record["file_path"]
            if not source_path.is_file():
                raise SystemExit(f"Review source image not found: {source_path}")

            destination_name = build_sample_filename(index, record, source_path.suffix)
            shutil.copy2(source_path, group_dir / destination_name)


def reset_review_root() -> None:
    if REVIEW_ROOT.exists():
        review_root = REVIEW_ROOT.resolve()
        ml_root = ML_ROOT.resolve()
        if not review_root.is_relative_to(ml_root):
            raise SystemExit(f"Refusing to reset review folder outside backend/ml: {review_root}")
        shutil.rmtree(review_root)

    for group_name in REVIEW_GROUPS:
        (REVIEW_ROOT / group_name).mkdir(parents=True, exist_ok=True)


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
    review_groups: dict[str, list[dict[str, Any]]],
) -> dict[str, Any]:
    counts = {group_name: len(records) for group_name, records in review_groups.items()}
    source_counts = {
        group_name: count_sources(records)
        for group_name, records in review_groups.items()
    }
    total_reviewed = sum(counts.values())

    return {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "model_key": "expanded",
        "model_path": normalize_path(str(EXPANDED_MODEL_PATH)),
        "model_name": metadata.get("model_name", "soil_surface_mobilenetv2"),
        "dataset_source": normalize_path(str(DATASET_DIR)),
        "image_size": {"width": IMAGE_SIZE[0], "height": IMAGE_SIZE[1]},
        "class_names": class_names,
        "review_focus": [
            "wet predicted as moderate",
            "dry predicted as moderate",
            "moderate predicted as dry or wet",
        ],
        "counts": counts,
        "source_counts": source_counts,
        "total_review_records": total_reviewed,
        "review_sample_root": normalize_path(str(REVIEW_ROOT)),
        "decision_guide": {
            "keep_expanded_model": "If many wet images look visually moderate, keep the expanded model.",
            "do_not_promote_yet": "If many wet images are clearly wet but predicted moderate, do not promote yet.",
            "promote_with_caution": "If the mistakes are mostly borderline, promote the expanded model with caution.",
        },
        "groups": review_groups,
    }


def count_sources(records: list[dict[str, Any]]) -> dict[str, int]:
    kaggle_count = sum(
        1
        for record in records
        if Path(record["file_path"]).name.lower().startswith("kaggle_")
    )
    return {
        "kaggle_imported": kaggle_count,
        "existing_processed": len(records) - kaggle_count,
    }


def build_markdown_report(report: dict[str, Any]) -> str:
    lines = [
        "# Expanded Model Misclassification Review",
        "",
        f"Generated: {report['generated_at']}",
        "",
        "## Scope",
        "",
        f"- Model: `{report['model_path']}`",
        f"- Dataset: `{report['dataset_source']}`",
        f"- Review samples: `{report['review_sample_root']}`",
        "- Labels: dry, moderate, wet",
        "- Limitation: visible soil surface classification only",
        "",
        "## Summary",
        "",
        "| Review group | Count |",
        "| --- | ---: |",
    ]

    for group_name, count in report["counts"].items():
        lines.append(f"| {group_name} | {count} |")

    lines.extend(
        [
            f"| **Total** | **{report['total_review_records']}** |",
            "",
            "## Source Mix",
            "",
            "| Review group | Existing processed | Kaggle imported |",
            "| --- | ---: | ---: |",
        ]
    )

    for group_name, source_counts in report["source_counts"].items():
        lines.append(
            f"| {group_name} | {source_counts['existing_processed']} | "
            f"{source_counts['kaggle_imported']} |"
        )

    lines.extend(
        [
            "",
            "## Decision Guide",
            "",
            "- If many wet images look visually moderate, keep the expanded model.",
            "- If many wet images are clearly wet but predicted moderate, do not promote yet.",
            "- If the mistakes are mostly borderline, promote the expanded model with caution.",
            "",
        ]
    )

    for group_name, records in report["groups"].items():
        lines.extend(
            [
                f"## {group_name}",
                "",
                "| # | File path | True label | Predicted label | Confidence | Notes |",
                "| ---: | --- | --- | --- | ---: | --- |",
            ]
        )
        if not records:
            lines.append("| - | - | - | - | - | No matching records. |")
        for index, record in enumerate(records, start=1):
            lines.append(
                f"| {index} | `{record['file_path']}` | {record['true_label']} | "
                f"{record['predicted_label']} | {record['confidence'] * 100:.2f}% | "
                f"{record['notes']} |"
            )
        lines.append("")

    return "\n".join(lines)


if __name__ == "__main__":
    raise SystemExit(main())
