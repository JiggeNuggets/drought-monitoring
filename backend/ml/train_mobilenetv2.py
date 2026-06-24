from __future__ import annotations

import json
import os
import subprocess
import sys
import time
from argparse import ArgumentParser, Namespace
from datetime import datetime, timezone
from pathlib import Path
from typing import Any


os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")

ML_ROOT = Path(__file__).resolve().parent
BACKEND_ROOT = ML_ROOT.parent
PROJECT_ROOT = BACKEND_ROOT.parent
DATASET_DIR = BACKEND_ROOT / "dataset" / "processed"
MODELS_DIR = ML_ROOT / "models"
CHECKPOINTS_DIR = ML_ROOT / "checkpoints"
MODEL_PATH = MODELS_DIR / "soil_moisture_mobilenetv2.keras"
EXPANDED_MODEL_PATH = MODELS_DIR / "soil_moisture_mobilenetv2_expanded.keras"
CLEANED_MODEL_PATH = MODELS_DIR / "soil_moisture_mobilenetv2_cleaned.keras"
METADATA_PATH = ML_ROOT / "model_metadata.json"
EXPANDED_METADATA_PATH = ML_ROOT / "model_metadata_expanded.json"
CLEANED_METADATA_PATH = ML_ROOT / "model_metadata_cleaned.json"
HISTORY_PATH = ML_ROOT / "training_history.json"
EXPANDED_HISTORY_PATH = ML_ROOT / "training_history_expanded.json"
CLEANED_HISTORY_PATH = ML_ROOT / "training_history_cleaned.json"

MODEL_NAME = "soil_surface_mobilenetv2"
EXPECTED_CLASSES = ["dry", "moderate", "wet"]
IMAGE_SIZE = (224, 224)
BATCH_SIZE = 4
VALIDATION_SPLIT = 0.2
SEED = 42
EPOCHS = 5
CLEANED_EPOCHS = 10
SUPPORTED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
LOW_VALIDATION_ACCURACY_THRESHOLD = 0.5


def main() -> int:
    args = parse_args()
    output_paths = resolve_output_paths(args)
    training_mode = get_training_mode(args)
    max_epochs = get_epoch_count(args)
    started_at = time.perf_counter()

    print("Starting low-RAM MobileNetV2 training.")
    if training_mode != "active":
        print(f"{training_mode.title()} mode: active backend model will not be replaced.")
    print(f"Dataset directory: {DATASET_DIR}")
    print(f"Image size: {IMAGE_SIZE[0]}x{IMAGE_SIZE[1]}")
    print(f"Batch size: {BATCH_SIZE}")
    print(f"Max epochs: {max_epochs}")

    counts = validate_dataset()
    class_weights = calculate_class_weights(counts) if training_mode != "active" else None
    if class_weights is not None:
        print("Class weights:")
        for index, class_name in enumerate(EXPECTED_CLASSES):
            print(f"- {class_name}: {class_weights[index]:.4f}")

    tf = import_tensorflow()
    configure_tensorflow(tf)

    train_ds, validation_ds, class_names = load_datasets(tf)
    model = build_model(tf, class_count=len(class_names))
    callbacks = build_callbacks(tf=tf, output_paths=output_paths, cleaned=args.cleaned)

    print("Training classification head only. MobileNetV2 base is frozen.")
    history = model.fit(
        train_ds,
        validation_data=validation_ds,
        epochs=max_epochs,
        class_weight=class_weights,
        callbacks=callbacks,
        verbose=1,
    )

    MODELS_DIR.mkdir(parents=True, exist_ok=True)
    CHECKPOINTS_DIR.mkdir(parents=True, exist_ok=True)
    if args.cleaned:
        model.save(output_paths["model"])
    else:
        model.save(output_paths["model"])

    history_data = serialize_history(history.history)
    output_paths["history"].write_text(
        json.dumps(history_data, indent=2),
        encoding="utf-8",
    )

    training_accuracy = get_last_metric(history_data, "accuracy")
    validation_accuracy = get_last_metric(history_data, "val_accuracy")
    best_validation_accuracy = get_best_metric(history_data, "val_accuracy")
    best_epoch = get_best_epoch(history_data, "val_accuracy")
    epochs_completed = len(history_data.get("accuracy", []))
    training_time_seconds = round(time.perf_counter() - started_at, 2)
    metadata = build_metadata(
        class_names=class_names,
        training_accuracy=training_accuracy,
        validation_accuracy=validation_accuracy,
        best_validation_accuracy=best_validation_accuracy,
        best_epoch=best_epoch,
        epochs_completed=epochs_completed,
        model_path=output_paths["model"],
        training_mode=training_mode,
        class_counts=counts,
        class_weights=class_weights,
        training_time_seconds=training_time_seconds,
        max_epochs=max_epochs,
    )
    output_paths["metadata"].write_text(
        json.dumps(metadata, indent=2),
        encoding="utf-8",
    )

    print("")
    print("Training complete.")
    print(f"Model saved to: {output_paths['model']}")
    print(f"Metadata saved to: {output_paths['metadata']}")
    print(f"Training history saved to: {output_paths['history']}")
    print(f"Epochs completed: {epochs_completed}")
    print(f"Best epoch: {best_epoch if best_epoch is not None else 'not available'}")
    print(f"Final training accuracy: {format_metric(training_accuracy)}")
    print(f"Final validation accuracy: {format_metric(validation_accuracy)}")
    print(f"Best validation accuracy: {format_metric(best_validation_accuracy)}")
    print(f"Training time: {training_time_seconds} second(s)")

    if (
        validation_accuracy is not None
        and validation_accuracy < LOW_VALIDATION_ACCURACY_THRESHOLD
    ):
        print(
            "Warning: validation accuracy is very low. Review dataset labels, "
            "class balance, and image quality before backend integration."
        )

    print("No FastAPI integration was performed.")
    return 0


def parse_args() -> Namespace:
    parser = ArgumentParser(description="Train AgriVision MobileNetV2 classifier.")
    mode_group = parser.add_mutually_exclusive_group()
    mode_group.add_argument(
        "--expanded",
        action="store_true",
        help=(
            "Train with the expanded processed dataset and save separate expanded "
            "model, metadata, and history artifacts."
        ),
    )
    mode_group.add_argument(
        "--cleaned",
        action="store_true",
        help=(
            "Train with the cleaned processed dataset and save separate cleaned "
            "model, metadata, and history artifacts."
        ),
    )
    return parser.parse_args()


def resolve_output_paths(args: Namespace) -> dict[str, Path]:
    if args.cleaned:
        return {
            "model": CLEANED_MODEL_PATH,
            "metadata": CLEANED_METADATA_PATH,
            "history": CLEANED_HISTORY_PATH,
        }
    if args.expanded:
        return {
            "model": EXPANDED_MODEL_PATH,
            "metadata": EXPANDED_METADATA_PATH,
            "history": EXPANDED_HISTORY_PATH,
        }
    return {
        "model": MODEL_PATH,
        "metadata": METADATA_PATH,
        "history": HISTORY_PATH,
    }


def get_training_mode(args: Namespace) -> str:
    if args.cleaned:
        return "cleaned"
    if args.expanded:
        return "expanded"
    return "active"


def get_epoch_count(args: Namespace) -> int:
    return CLEANED_EPOCHS if args.cleaned else EPOCHS


def import_tensorflow():
    try:
        import tensorflow as tf  # type: ignore
    except ImportError:
        relaunch_with_tensorflow_python()
        print("")
        print("TensorFlow is not installed for this Python interpreter.")
        print(f"Active Python: {sys.version.split()[0]}")
        print("Install TensorFlow in a compatible environment, then rerun:")
        print("  py -3 -m pip install tensorflow")
        print("  py -3 backend/ml/train_mobilenetv2.py")
        print("")
        print(
            "If this machine's py -3 points to a newer Python without a "
            "TensorFlow wheel, use an installed compatible Python such as:"
        )
        print("  py -3.11 -m pip install tensorflow")
        print("  py -3.11 backend/ml/train_mobilenetv2.py")
        raise SystemExit(1)
    return tf


def relaunch_with_tensorflow_python() -> None:
    if os.environ.get("AGRIVISION_TF_RELAUNCHED") == "1":
        return

    for version in ("3.11", "3.12"):
        if not interpreter_has_tensorflow(version):
            continue

        print("")
        print(
            "TensorFlow is not installed for the active Python interpreter "
            f"({sys.version.split()[0]})."
        )
        print(f"Relaunching training with Python {version}.")
        env = os.environ.copy()
        env["AGRIVISION_TF_RELAUNCHED"] = "1"
        completed = subprocess.run(
            ["py", f"-{version}", str(Path(__file__)), *sys.argv[1:]],
            cwd=PROJECT_ROOT,
            env=env,
            check=False,
        )
        raise SystemExit(completed.returncode)


def interpreter_has_tensorflow(version: str) -> bool:
    try:
        completed = subprocess.run(
            [
                "py",
                f"-{version}",
                "-c",
                (
                    "import importlib.util; "
                    "raise SystemExit(0 if importlib.util.find_spec('tensorflow') else 1)"
                ),
            ],
            cwd=PROJECT_ROOT,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=30,
            check=False,
        )
    except (OSError, subprocess.TimeoutExpired):
        return False
    return completed.returncode == 0


def configure_tensorflow(tf: Any) -> None:
    tf.keras.utils.set_random_seed(SEED)
    try:
        tf.config.threading.set_intra_op_parallelism_threads(2)
        tf.config.threading.set_inter_op_parallelism_threads(2)
    except RuntimeError:
        pass

    for gpu in tf.config.list_physical_devices("GPU"):
        try:
            tf.config.experimental.set_memory_growth(gpu, True)
        except RuntimeError:
            pass


def validate_dataset() -> dict[str, int]:
    missing = [class_name for class_name in EXPECTED_CLASSES if not (DATASET_DIR / class_name).is_dir()]
    if missing:
        joined = ", ".join(missing)
        raise SystemExit(f"Missing processed class folder(s): {joined}")

    counts = count_images_by_class()
    print("Processed dataset distribution:")
    for class_name in EXPECTED_CLASSES:
        print(f"- {class_name}: {counts[class_name]} image(s)")

    empty_classes = [class_name for class_name, count in counts.items() if count == 0]
    if empty_classes:
        joined = ", ".join(empty_classes)
        raise SystemExit(
            "Cannot train until each processed class folder has images. "
            f"Empty class folder(s): {joined}"
        )

    return counts


def count_images_by_class() -> dict[str, int]:
    counts: dict[str, int] = {}
    for class_name in EXPECTED_CLASSES:
        class_dir = DATASET_DIR / class_name
        counts[class_name] = sum(
            1
            for path in class_dir.rglob("*")
            if path.is_file()
            and not path.name.startswith(".")
            and path.suffix.lower() in SUPPORTED_EXTENSIONS
        )
    return counts


def calculate_class_weights(counts: dict[str, int]) -> dict[int, float]:
    total_images = sum(counts.values())
    class_count = len(EXPECTED_CLASSES)
    return {
        index: total_images / (class_count * counts[class_name])
        for index, class_name in enumerate(EXPECTED_CLASSES)
    }


def load_datasets(tf: Any):
    common_args = {
        "directory": DATASET_DIR,
        "labels": "inferred",
        "label_mode": "categorical",
        "class_names": EXPECTED_CLASSES,
        "validation_split": VALIDATION_SPLIT,
        "seed": SEED,
        "image_size": IMAGE_SIZE,
        "batch_size": BATCH_SIZE,
    }

    train_ds = tf.keras.utils.image_dataset_from_directory(
        subset="training",
        shuffle=True,
        **common_args,
    )
    validation_ds = tf.keras.utils.image_dataset_from_directory(
        subset="validation",
        shuffle=False,
        **common_args,
    )

    class_names = list(train_ds.class_names)
    if class_names != EXPECTED_CLASSES:
        raise SystemExit(
            f"Unexpected class order {class_names}. Expected {EXPECTED_CLASSES}."
        )

    # Low-RAM setting: do not cache datasets; keep only a small prefetch buffer.
    train_ds = train_ds.prefetch(1)
    validation_ds = validation_ds.prefetch(1)
    return train_ds, validation_ds, class_names


def build_model(tf: Any, class_count: int):
    base_model = tf.keras.applications.MobileNetV2(
        input_shape=(IMAGE_SIZE[0], IMAGE_SIZE[1], 3),
        include_top=False,
        weights="imagenet",
    )
    base_model.trainable = False

    inputs = tf.keras.Input(shape=(IMAGE_SIZE[0], IMAGE_SIZE[1], 3))
    x = tf.keras.applications.mobilenet_v2.preprocess_input(inputs)
    x = base_model(x, training=False)
    x = tf.keras.layers.GlobalAveragePooling2D()(x)
    x = tf.keras.layers.Dropout(0.2)(x)
    outputs = tf.keras.layers.Dense(class_count, activation="softmax")(x)

    model = tf.keras.Model(inputs=inputs, outputs=outputs, name=MODEL_NAME)
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=0.001),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )
    return model


def build_callbacks(tf: Any, output_paths: dict[str, Path], cleaned: bool) -> list[Any]:
    if not cleaned:
        return []

    return [
        tf.keras.callbacks.EarlyStopping(
            monitor="val_accuracy",
            mode="max",
            patience=3,
            restore_best_weights=True,
            verbose=1,
        ),
        tf.keras.callbacks.ModelCheckpoint(
            filepath=output_paths["model"],
            monitor="val_accuracy",
            mode="max",
            save_best_only=True,
            verbose=1,
        ),
    ]


def serialize_history(history: dict[str, list[Any]]) -> dict[str, list[float]]:
    return {
        metric: [float(value) for value in values]
        for metric, values in history.items()
    }


def get_last_metric(history_data: dict[str, list[float]], metric: str) -> float | None:
    values = history_data.get(metric, [])
    return values[-1] if values else None


def get_best_metric(history_data: dict[str, list[float]], metric: str) -> float | None:
    values = history_data.get(metric, [])
    return max(values) if values else None


def get_best_epoch(history_data: dict[str, list[float]], metric: str) -> int | None:
    values = history_data.get(metric, [])
    if not values:
        return None
    best_index = max(range(len(values)), key=values.__getitem__)
    return best_index + 1


def build_metadata(
    class_names: list[str],
    training_accuracy: float | None,
    validation_accuracy: float | None,
    best_validation_accuracy: float | None,
    best_epoch: int | None,
    epochs_completed: int,
    model_path: Path,
    training_mode: str,
    class_counts: dict[str, int],
    class_weights: dict[int, float] | None,
    training_time_seconds: float,
    max_epochs: int,
) -> dict[str, Any]:
    return {
        "model_name": MODEL_NAME,
        "image_size": {
            "width": IMAGE_SIZE[0],
            "height": IMAGE_SIZE[1],
        },
        "batch_size": BATCH_SIZE,
        "epochs": max_epochs,
        "epochs_completed": epochs_completed,
        "best_epoch": best_epoch,
        "validation_split": VALIDATION_SPLIT,
        "class_names": class_names,
        "training_accuracy": training_accuracy,
        "validation_accuracy": validation_accuracy,
        "best_validation_accuracy": best_validation_accuracy,
        "class_counts": class_counts,
        "class_weights": {
            EXPECTED_CLASSES[index]: weight
            for index, weight in (class_weights or {}).items()
        },
        "training_date": datetime.now(timezone.utc).isoformat(),
        "dataset_source": build_dataset_source(training_mode),
        "limitation": "visible soil surface classification only",
        "model_path": model_path.relative_to(PROJECT_ROOT).as_posix(),
        "base_model": "MobileNetV2",
        "base_model_trainable": False,
        "training_mode": training_mode,
        "expanded_training": training_mode == "expanded",
        "cleaned_training": training_mode == "cleaned",
        "early_stopping": training_mode == "cleaned",
        "restore_best_weights": training_mode == "cleaned",
        "save_best_validation_model_only": training_mode == "cleaned",
        "training_time_seconds": training_time_seconds,
    }


def build_dataset_source(training_mode: str) -> str:
    if training_mode == "cleaned":
        return "Cleaned processed dry/moderate/wet soil image dataset in backend/dataset/processed"
    if training_mode == "expanded":
        return "Expanded processed dry/moderate/wet soil image dataset in backend/dataset/processed"
    return "Processed Mendeley Wet/Moderate/Dry soil image dataset in backend/dataset/processed"


def format_metric(value: float | None) -> str:
    if value is None:
        return "not available"
    return f"{value:.4f}"


if __name__ == "__main__":
    raise SystemExit(main())
