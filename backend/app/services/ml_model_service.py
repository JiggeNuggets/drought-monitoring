from __future__ import annotations

import json
import logging
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import cv2
import numpy as np


logger = logging.getLogger(__name__)

BACKEND_ROOT = Path(__file__).resolve().parents[2]
ML_ROOT = BACKEND_ROOT / "ml"
MODEL_PATH = ML_ROOT / "models" / "soil_moisture_mobilenetv2.keras"
METADATA_PATH = ML_ROOT / "model_metadata.json"
IMAGE_SIZE = (224, 224)
DEFAULT_CLASS_NAMES = ["dry", "moderate", "wet"]

_MODEL: Any | None = None
_TF: Any | None = None
_METADATA: dict[str, Any] | None = None
_LOAD_ERROR: str | None = None


class MLModelUnavailableError(Exception):
    """Raised when the trained classifier cannot be used."""


class MLModelInferenceError(Exception):
    """Raised when model prediction fails for a specific image or frame."""


@dataclass(frozen=True)
class MLModelPrediction:
    predicted_class: str
    confidence: float
    probabilities: dict[str, float]


def predict_soil_class(image_bgr: np.ndarray) -> MLModelPrediction:
    model = get_model()
    tf = get_tensorflow()
    class_names = get_class_names()

    if image_bgr is None or image_bgr.size == 0:
        raise MLModelInferenceError("Readable soil image data is required.")

    try:
        image_rgb = cv2.cvtColor(image_bgr, cv2.COLOR_BGR2RGB)
        resized = cv2.resize(image_rgb, IMAGE_SIZE, interpolation=cv2.INTER_AREA)
        batch = np.expand_dims(resized.astype(np.float32), axis=0)
        # The saved training model includes MobileNetV2 preprocessing as its
        # first functional layer, so inference should pass RGB pixel values.
        predictions = model.predict(batch, verbose=0)[0]
    except Exception as exc:
        logger.warning("MobileNetV2 inference failed; using OpenCV fallback.")
        raise MLModelInferenceError(
            "Trained soil classifier could not analyze this media."
        ) from exc

    probabilities = {
        class_name: float(predictions[index])
        for index, class_name in enumerate(class_names)
    }
    predicted_class = max(probabilities, key=probabilities.get)

    return MLModelPrediction(
        predicted_class=predicted_class,
        confidence=probabilities[predicted_class],
        probabilities=probabilities,
    )


def get_model_status() -> dict[str, Any]:
    metadata = load_metadata()
    model_name = metadata.get("model_name") if metadata else None
    model_loaded = is_model_available()

    return {
        "status": "ok",
        "classifier_mode": "ml_model" if model_loaded else "opencv_fallback",
        "model_loaded": model_loaded,
        "model_name": model_name,
        "classes": get_class_names(),
        "limitation": "visible soil surface classification only",
    }


def is_model_available() -> bool:
    try:
        get_model()
    except MLModelUnavailableError:
        return False
    return True


def get_model() -> Any:
    global _MODEL, _LOAD_ERROR

    if _MODEL is not None:
        return _MODEL

    if _LOAD_ERROR is not None:
        raise MLModelUnavailableError("Trained soil classifier is unavailable.")

    if not MODEL_PATH.is_file():
        _LOAD_ERROR = "model_missing"
        logger.info("MobileNetV2 model file is unavailable; using OpenCV fallback.")
        raise MLModelUnavailableError("Trained soil classifier is unavailable.")

    try:
        tf = get_tensorflow()
        _MODEL = tf.keras.models.load_model(MODEL_PATH)
    except MLModelUnavailableError:
        raise
    except Exception as exc:
        _LOAD_ERROR = "model_load_failed"
        logger.warning("MobileNetV2 model could not be loaded; using OpenCV fallback.")
        raise MLModelUnavailableError("Trained soil classifier is unavailable.") from exc

    logger.info("MobileNetV2 soil classifier loaded.")
    return _MODEL


def get_tensorflow() -> Any:
    global _TF, _LOAD_ERROR

    if _TF is not None:
        return _TF

    try:
        import tensorflow as tf  # type: ignore
    except ImportError as exc:
        _LOAD_ERROR = "tensorflow_unavailable"
        logger.info("TensorFlow is unavailable; using OpenCV fallback.")
        raise MLModelUnavailableError("Trained soil classifier is unavailable.") from exc

    _TF = tf
    return _TF


def get_class_names() -> list[str]:
    metadata = load_metadata()
    class_names = metadata.get("class_names") if metadata else None
    if not isinstance(class_names, list) or not class_names:
        return DEFAULT_CLASS_NAMES

    normalized = [str(class_name).strip().lower() for class_name in class_names]
    if set(normalized) != set(DEFAULT_CLASS_NAMES):
        logger.warning("Model metadata class names are unexpected; using default class order.")
        return DEFAULT_CLASS_NAMES

    return normalized


def load_metadata() -> dict[str, Any]:
    global _METADATA

    if _METADATA is not None:
        return _METADATA

    if not METADATA_PATH.is_file():
        _METADATA = {
            "model_name": "soil_surface_mobilenetv2",
            "class_names": DEFAULT_CLASS_NAMES,
            "limitation": "visible soil surface classification only",
        }
        return _METADATA

    try:
        _METADATA = json.loads(METADATA_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        logger.warning("Model metadata could not be read; using safe defaults.")
        _METADATA = {
            "model_name": "soil_surface_mobilenetv2",
            "class_names": DEFAULT_CLASS_NAMES,
            "limitation": "visible soil surface classification only",
        }

    return _METADATA
