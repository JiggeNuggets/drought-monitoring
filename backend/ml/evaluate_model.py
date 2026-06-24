from __future__ import annotations

import json
import os
from argparse import ArgumentParser, Namespace
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
from typing import Any


os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")

ML_ROOT = Path(__file__).resolve().parent
BACKEND_ROOT = ML_ROOT.parent
PROJECT_ROOT = BACKEND_ROOT.parent
DATASET_DIR = BACKEND_ROOT / "dataset" / "processed"
MODEL_PATH = ML_ROOT / "models" / "soil_moisture_mobilenetv2.keras"
EXPANDED_MODEL_PATH = ML_ROOT / "models" / "soil_moisture_mobilenetv2_expanded.keras"
CLEANED_MODEL_PATH = ML_ROOT / "models" / "soil_moisture_mobilenetv2_cleaned.keras"
METADATA_PATH = ML_ROOT / "model_metadata.json"
EXPANDED_METADATA_PATH = ML_ROOT / "model_metadata_expanded.json"
CLEANED_METADATA_PATH = ML_ROOT / "model_metadata_cleaned.json"
REPORT_JSON = ML_ROOT / "evaluation_report.json"
REPORT_MD = ML_ROOT / "evaluation_report.md"
CONFUSION_MATRIX_IMAGE = ML_ROOT / "confusion_matrix.png"
SAMPLE_PREDICTIONS_JSON = ML_ROOT / "sample_predictions.json"

IMAGE_SIZE = (224, 224)
BATCH_SIZE = 4
DEFAULT_CLASS_NAMES = ["dry", "moderate", "wet"]
SUPPORTED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
SAMPLE_PREDICTION_LIMIT = 60


def main() -> int:
    args = parse_args()
    config = resolve_evaluation_config(args.model, cleaned_context=args.cleaned)

    print("Starting MobileNetV2 model evaluation.")
    print(f"Dataset directory: {DATASET_DIR}")
    print(f"Model path: {config['model_path']}")
    print(f"Image size: {IMAGE_SIZE[0]}x{IMAGE_SIZE[1]}")
    print(f"Batch size: {BATCH_SIZE}")

    metadata = load_metadata(config["metadata_path"])
    class_names = get_class_names(metadata)
    class_counts = count_images_by_class(class_names)
    validate_inputs(class_counts, config["model_path"])

    tf = import_tensorflow()
    model = tf.keras.models.load_model(config["model_path"])
    dataset, file_paths = load_dataset(tf=tf, class_names=class_names)

    evaluation = evaluate_dataset(
        model=model,
        dataset=dataset,
        file_paths=file_paths,
        class_names=class_names,
    )
    report = build_report(
        metadata=metadata,
        class_names=class_names,
        class_counts=class_counts,
        evaluation=evaluation,
        model_path=config["model_path"],
        model_key=args.model,
        dataset_context=config["dataset_context"],
    )

    config["report_json"].write_text(json.dumps(report, indent=2), encoding="utf-8")
    config["report_md"].write_text(build_markdown_report(report), encoding="utf-8")
    config["sample_predictions"].write_text(
        json.dumps(evaluation["sample_predictions"], indent=2),
        encoding="utf-8",
    )
    save_confusion_matrix_image(
        matrix=evaluation["confusion_matrix"],
        class_names=class_names,
        output_path=config["confusion_matrix"],
    )

    print("")
    print("Evaluation complete.")
    print(f"Overall accuracy: {report['metrics']['accuracy']:.4f}")
    print(f"Evaluation report saved to: {config['report_json']}")
    print(f"Markdown report saved to: {config['report_md']}")
    print(f"Confusion matrix image saved to: {config['confusion_matrix']}")
    print(f"Sample predictions saved to: {config['sample_predictions']}")
    return 0


def parse_args() -> Namespace:
    parser = ArgumentParser(description="Evaluate AgriVision MobileNetV2 models.")
    parser.add_argument(
        "--model",
        choices=("active", "expanded", "cleaned"),
        default="active",
        help="Model artifact to evaluate on the processed dataset.",
    )
    parser.add_argument(
        "--cleaned",
        action="store_true",
        help="Use cleaned-dataset output names when evaluating the active model.",
    )
    return parser.parse_args()


def resolve_evaluation_config(model_key: str, cleaned_context: bool) -> dict[str, Any]:
    if model_key == "cleaned":
        return {
            "model_path": CLEANED_MODEL_PATH,
            "metadata_path": CLEANED_METADATA_PATH,
            "report_json": ML_ROOT / "evaluation_report_cleaned.json",
            "report_md": ML_ROOT / "evaluation_report_cleaned.md",
            "confusion_matrix": ML_ROOT / "confusion_matrix_cleaned.png",
            "sample_predictions": ML_ROOT / "sample_predictions_cleaned.json",
            "dataset_context": "cleaned",
        }

    if model_key == "expanded":
        return {
            "model_path": EXPANDED_MODEL_PATH,
            "metadata_path": EXPANDED_METADATA_PATH,
            "report_json": ML_ROOT / "evaluation_report_expanded.json",
            "report_md": ML_ROOT / "evaluation_report_expanded.md",
            "confusion_matrix": ML_ROOT / "confusion_matrix_expanded.png",
            "sample_predictions": ML_ROOT / "sample_predictions_expanded.json",
            "dataset_context": "expanded",
        }

    if cleaned_context:
        return {
            "model_path": MODEL_PATH,
            "metadata_path": METADATA_PATH,
            "report_json": ML_ROOT / "evaluation_report_active_on_cleaned.json",
            "report_md": ML_ROOT / "evaluation_report_active_on_cleaned.md",
            "confusion_matrix": ML_ROOT / "confusion_matrix_active_on_cleaned.png",
            "sample_predictions": ML_ROOT / "sample_predictions_active_on_cleaned.json",
            "dataset_context": "cleaned",
        }

    return {
        "model_path": MODEL_PATH,
        "metadata_path": METADATA_PATH,
        "report_json": ML_ROOT / "evaluation_report_active_on_expanded.json",
        "report_md": ML_ROOT / "evaluation_report_active_on_expanded.md",
        "confusion_matrix": ML_ROOT / "confusion_matrix_active_on_expanded.png",
        "sample_predictions": ML_ROOT / "sample_predictions_active_on_expanded.json",
        "dataset_context": "expanded",
    }


def import_tensorflow():
    try:
        import tensorflow as tf  # type: ignore
    except ImportError as exc:
        raise SystemExit(
            "TensorFlow is required for evaluation. Install it with "
            "`py -3.11 -m pip install tensorflow` and rerun."
        ) from exc
    return tf


def import_matplotlib_pyplot():
    try:
        import matplotlib

        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
    except ImportError as exc:
        raise SystemExit(
            "Matplotlib is required for the confusion matrix image. Install it with "
            "`py -3.11 -m pip install matplotlib` and rerun."
        ) from exc
    return plt


def load_metadata(metadata_path: Path) -> dict[str, Any]:
    if not metadata_path.is_file():
        return {
            "model_name": "soil_surface_mobilenetv2",
            "dataset_source": str(DATASET_DIR.relative_to(PROJECT_ROOT)),
            "class_names": DEFAULT_CLASS_NAMES,
            "limitation": "visible soil surface classification only",
        }

    return json.loads(metadata_path.read_text(encoding="utf-8"))


def get_class_names(metadata: dict[str, Any]) -> list[str]:
    raw_class_names = metadata.get("class_names", DEFAULT_CLASS_NAMES)
    class_names = [str(class_name).strip().lower() for class_name in raw_class_names]
    if class_names != DEFAULT_CLASS_NAMES:
        raise SystemExit(
            f"Unexpected class order {class_names}. Expected {DEFAULT_CLASS_NAMES}."
        )
    return class_names


def count_images_by_class(class_names: list[str]) -> dict[str, int]:
    counts: dict[str, int] = {}
    for class_name in class_names:
        class_dir = DATASET_DIR / class_name
        counts[class_name] = sum(
            1
            for path in class_dir.rglob("*")
            if path.is_file()
            and not path.name.startswith(".")
            and path.suffix.lower() in SUPPORTED_EXTENSIONS
        )
    return counts


def validate_inputs(class_counts: dict[str, int], model_path: Path) -> None:
    if not model_path.is_file():
        raise SystemExit(f"Model file not found: {model_path}")

    missing_dirs = [
        class_name
        for class_name in DEFAULT_CLASS_NAMES
        if not (DATASET_DIR / class_name).is_dir()
    ]
    if missing_dirs:
        raise SystemExit(f"Missing processed class folder(s): {', '.join(missing_dirs)}")

    empty_classes = [
        class_name for class_name, count in class_counts.items() if count == 0
    ]
    if empty_classes:
        raise SystemExit(f"Empty processed class folder(s): {', '.join(empty_classes)}")


def load_dataset(tf: Any, class_names: list[str]):
    dataset = tf.keras.utils.image_dataset_from_directory(
        DATASET_DIR,
        labels="inferred",
        label_mode="int",
        class_names=class_names,
        shuffle=False,
        image_size=IMAGE_SIZE,
        batch_size=BATCH_SIZE,
    )
    file_paths = list(dataset.file_paths)
    dataset = dataset.prefetch(1)
    return dataset, file_paths


def evaluate_dataset(
    model: Any,
    dataset: Any,
    file_paths: list[str],
    class_names: list[str],
) -> dict[str, Any]:
    class_count = len(class_names)
    confusion_matrix = [[0 for _ in class_names] for _ in class_names]
    sample_predictions: list[dict[str, Any]] = []
    true_labels: list[int] = []
    predicted_labels: list[int] = []
    file_index = 0

    for image_batch, label_batch in dataset:
        probabilities_batch = model.predict(image_batch, verbose=0)
        labels = [int(label) for label in label_batch.numpy().tolist()]

        for row, true_index in zip(probabilities_batch, labels):
            probabilities = [float(value) for value in row]
            predicted_index = max(range(class_count), key=probabilities.__getitem__)
            confidence = probabilities[predicted_index]

            confusion_matrix[true_index][predicted_index] += 1
            true_labels.append(true_index)
            predicted_labels.append(predicted_index)

            if len(sample_predictions) < SAMPLE_PREDICTION_LIMIT:
                sample_predictions.append(
                    {
                        "file_path": normalize_path(file_paths[file_index]),
                        "true_label": class_names[true_index],
                        "predicted_label": class_names[predicted_index],
                        "confidence": confidence,
                    }
                )
            file_index += 1

    metrics = compute_metrics(
        confusion_matrix=confusion_matrix,
        true_labels=true_labels,
        predicted_labels=predicted_labels,
        class_names=class_names,
    )

    return {
        "metrics": metrics,
        "confusion_matrix": confusion_matrix,
        "sample_predictions": sample_predictions,
        "prediction_distribution": {
            class_names[index]: count
            for index, count in Counter(predicted_labels).items()
        },
    }


def compute_metrics(
    confusion_matrix: list[list[int]],
    true_labels: list[int],
    predicted_labels: list[int],
    class_names: list[str],
) -> dict[str, Any]:
    total = len(true_labels)
    correct = sum(
        1
        for true_label, predicted_label in zip(true_labels, predicted_labels)
        if true_label == predicted_label
    )
    accuracy = correct / total if total else 0.0

    per_class: dict[str, dict[str, float | int]] = {}
    for index, class_name in enumerate(class_names):
        true_positive = confusion_matrix[index][index]
        false_positive = sum(row[index] for row in confusion_matrix) - true_positive
        false_negative = sum(confusion_matrix[index]) - true_positive
        support = sum(confusion_matrix[index])

        precision = safe_divide(true_positive, true_positive + false_positive)
        recall = safe_divide(true_positive, true_positive + false_negative)
        f1_score = safe_divide(2 * precision * recall, precision + recall)

        per_class[class_name] = {
            "precision": precision,
            "recall": recall,
            "f1_score": f1_score,
            "support": support,
        }

    return {
        "accuracy": accuracy,
        "correct_predictions": correct,
        "total_predictions": total,
        "per_class": per_class,
    }


def build_report(
    metadata: dict[str, Any],
    class_names: list[str],
    class_counts: dict[str, int],
    evaluation: dict[str, Any],
    model_path: Path,
    model_key: str,
    dataset_context: str,
) -> dict[str, Any]:
    return {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "evaluation_model_key": model_key,
        "dataset_context": dataset_context,
        "model_name": metadata.get("model_name", "soil_surface_mobilenetv2"),
        "model_path": normalize_path(str(model_path)),
        "dataset_source": metadata.get(
            "dataset_source",
            "Processed Mendeley Wet/Moderate/Dry soil image dataset in backend/dataset/processed",
        ),
        "image_size": {"width": IMAGE_SIZE[0], "height": IMAGE_SIZE[1]},
        "batch_size": BATCH_SIZE,
        "class_names": class_names,
        "class_counts": class_counts,
        "total_images_evaluated": sum(class_counts.values()),
        "metrics": evaluation["metrics"],
        "confusion_matrix": {
            "labels": class_names,
            "matrix": evaluation["confusion_matrix"],
        },
        "prediction_distribution": evaluation["prediction_distribution"],
        "limitation": "visible soil surface classification only",
    }


def build_markdown_report(report: dict[str, Any]) -> str:
    metrics = report["metrics"]
    matrix = report["confusion_matrix"]["matrix"]
    labels = report["confusion_matrix"]["labels"]

    lines = [
        "# MobileNetV2 Soil Classifier Evaluation Report",
        "",
        f"Generated: {report['generated_at']}",
        "",
        "## Model",
        "",
        f"- Model name: {report['model_name']}",
        f"- Dataset source: {report['dataset_source']}",
        f"- Image size: {report['image_size']['width']}x{report['image_size']['height']}",
        f"- Batch size: {report['batch_size']}",
        f"- Limitation: {report['limitation']}",
        "",
        "## Dataset Summary",
        "",
        "| Class | Images |",
        "| --- | ---: |",
    ]

    for class_name, count in report["class_counts"].items():
        lines.append(f"| {class_name} | {count} |")

    lines.extend(
        [
            f"| **Total** | **{report['total_images_evaluated']}** |",
            "",
            "## Overall Performance",
            "",
            f"- Accuracy: {format_percent(metrics['accuracy'])}",
            f"- Correct predictions: {metrics['correct_predictions']} of {metrics['total_predictions']}",
            "",
            "## Per-Class Metrics",
            "",
            "| Class | Precision | Recall | F1-score | Support |",
            "| --- | ---: | ---: | ---: | ---: |",
        ]
    )

    for class_name, values in metrics["per_class"].items():
        lines.append(
            f"| {class_name} | {format_percent(values['precision'])} | "
            f"{format_percent(values['recall'])} | {format_percent(values['f1_score'])} | "
            f"{values['support']} |"
        )

    lines.extend(
        [
            "",
            "## Confusion Matrix",
            "",
            "Rows are true labels. Columns are predicted labels.",
            "",
            "| True \\ Predicted | " + " | ".join(labels) + " |",
            "| --- | " + " | ".join("---:" for _ in labels) + " |",
        ]
    )

    for class_name, row in zip(labels, matrix):
        lines.append(f"| {class_name} | " + " | ".join(str(value) for value in row) + " |")

    lines.extend(
        [
            "",
            "## Interpretation",
            "",
            build_interpretation(report),
            "",
            "## Notes",
            "",
            "- Evaluation uses processed 224x224 images loaded in batches from folders.",
            "- The report is intended for model review and capstone documentation.",
            "- The classifier is limited to visible soil surface classification only.",
        ]
    )

    return "\n".join(lines) + "\n"


def build_interpretation(report: dict[str, Any]) -> str:
    accuracy = report["metrics"]["accuracy"]
    per_class = report["metrics"]["per_class"]
    lowest_recall_class = min(per_class, key=lambda name: per_class[name]["recall"])
    lowest_recall = per_class[lowest_recall_class]["recall"]

    if accuracy >= 0.85:
        summary = "The model shows strong overall performance on the processed dataset."
    elif accuracy >= 0.7:
        summary = "The model shows usable performance but should be reviewed before broader deployment."
    else:
        summary = "The model performance is limited and should be improved before integration decisions."

    return (
        f"{summary} The lowest recall is for `{lowest_recall_class}` at "
        f"{format_percent(lowest_recall)}, so that class deserves extra review in future "
        "data quality checks and validation rounds."
    )


def save_confusion_matrix_image(
    matrix: list[list[int]],
    class_names: list[str],
    output_path: Path,
) -> None:
    plt = import_matplotlib_pyplot()
    figure, axis = plt.subplots(figsize=(6, 5))
    image = axis.imshow(matrix, cmap="Greens")
    axis.set_title("Confusion Matrix")
    axis.set_xlabel("Predicted Label")
    axis.set_ylabel("True Label")
    axis.set_xticks(range(len(class_names)))
    axis.set_xticklabels(class_names)
    axis.set_yticks(range(len(class_names)))
    axis.set_yticklabels(class_names)

    for row_index, row in enumerate(matrix):
        for column_index, value in enumerate(row):
            axis.text(
                column_index,
                row_index,
                str(value),
                ha="center",
                va="center",
                color="black",
            )

    figure.colorbar(image, ax=axis, fraction=0.046, pad=0.04)
    figure.tight_layout()
    figure.savefig(output_path, dpi=160)
    plt.close(figure)


def normalize_path(path: str) -> str:
    path_obj = Path(path)
    try:
        path_obj = path_obj.resolve().relative_to(PROJECT_ROOT.resolve())
    except ValueError:
        pass
    return path_obj.as_posix()


def safe_divide(numerator: float, denominator: float) -> float:
    return numerator / denominator if denominator else 0.0


def format_percent(value: float) -> str:
    return f"{value * 100:.2f}%"


if __name__ == "__main__":
    raise SystemExit(main())
