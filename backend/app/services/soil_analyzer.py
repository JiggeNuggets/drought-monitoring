from __future__ import annotations

from pathlib import Path
import cv2
import numpy as np

from app.schemas.analysis_schema import SoilAnalysisResult
from app.services.ml_model_service import (
    MLModelInferenceError,
    MLModelUnavailableError,
    predict_soil_class,
)
from app.services.recommendation_engine import recommendation_for_condition


class SoilAnalysisError(Exception):
    """Raised when uploaded soil media cannot be analyzed safely."""


def classify_soil_image(file_path: str) -> SoilAnalysisResult:
    if not Path(file_path).is_file():
        raise SoilAnalysisError("Uploaded image could not be read.")

    image = cv2.imread(file_path)
    if image is None or image.size == 0:
        raise SoilAnalysisError(
            "Uploaded image could not be read. Please choose a clear JPG, PNG, or WEBP file."
        )

    return classify_soil_frame(image)


def classify_soil_frame(frame: np.ndarray) -> SoilAnalysisResult:
    if frame is None or frame.size == 0:
        raise SoilAnalysisError("A readable soil surface frame could not be found.")

    try:
        prediction = predict_soil_class(frame)
        return result_for_ml_class(
            predicted_class=prediction.predicted_class,
            confidence=prediction.confidence,
        )
    except (MLModelUnavailableError, MLModelInferenceError):
        pass

    try:
        resized = resize_image(frame)
        roi = center_region(resized)
        features = extract_visual_features(roi)
        condition, confidence = classify_from_features(features)
    except cv2.error as exc:
        raise SoilAnalysisError(
            "Unable to analyze the uploaded media. Please provide a clear soil image or video."
        ) from exc

    return result_for_condition(condition=condition, confidence=confidence)


def resize_image(image: np.ndarray, width: int = 640) -> np.ndarray:
    height, current_width = image.shape[:2]
    if current_width <= width:
        return image

    scale = width / current_width
    target_size = (width, max(1, int(height * scale)))
    return cv2.resize(image, target_size, interpolation=cv2.INTER_AREA)


def center_region(image: np.ndarray) -> np.ndarray:
    height, width = image.shape[:2]
    y_margin = int(height * 0.2)
    x_margin = int(width * 0.2)
    roi = image[y_margin : height - y_margin, x_margin : width - x_margin]
    if roi.size == 0:
        return image
    return roi


def extract_visual_features(image: np.ndarray) -> dict[str, float]:
    hsv = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    lab = cv2.cvtColor(image, cv2.COLOR_BGR2LAB)

    hue = hsv[:, :, 0]
    saturation = hsv[:, :, 1]
    value = hsv[:, :, 2]
    luminance = lab[:, :, 0]

    light_mask = value >= 150
    dark_mask = value <= 95
    dusty_mask = (saturation <= 55) & (value >= 120)
    brown_mask = (hue >= 7) & (hue <= 32) & (saturation >= 30) & (value >= 55)

    return {
        "brightness": float(np.mean(value)),
        "saturation": float(np.mean(saturation)),
        "luminance": float(np.mean(luminance)),
        "light_ratio": float(np.mean(light_mask)),
        "dark_ratio": float(np.mean(dark_mask)),
        "dusty_ratio": float(np.mean(dusty_mask)),
        "brown_ratio": float(np.mean(brown_mask)),
    }


def classify_from_features(features: dict[str, float]) -> tuple[str, int]:
    dry_score = 0.0
    wet_score = 0.0

    if features["brightness"] >= 145:
        dry_score += 2.0
    if features["luminance"] >= 145:
        dry_score += 1.0
    if features["light_ratio"] >= 0.35:
        dry_score += 1.0
    if features["dusty_ratio"] >= 0.35:
        dry_score += 1.5
    if features["brown_ratio"] >= 0.25 and features["brightness"] >= 115:
        dry_score += 1.0

    if features["brightness"] <= 105:
        wet_score += 2.0
    if features["luminance"] <= 105:
        wet_score += 1.0
    if features["dark_ratio"] >= 0.4:
        wet_score += 2.0
    if features["saturation"] >= 60 and features["brightness"] <= 130:
        wet_score += 1.0

    score_gap = abs(dry_score - wet_score)
    if dry_score >= wet_score + 1.5:
        return "Dry Soil", confidence_from_score_gap(score_gap, base=78)
    if wet_score >= dry_score + 1.5:
        return "Wet Soil", confidence_from_score_gap(score_gap, base=78)

    return "Moderate Soil", confidence_from_score_gap(score_gap, base=72, cap=86)


def confidence_from_score_gap(score_gap: float, base: int, cap: int = 92) -> int:
    confidence = base + int(min(score_gap, 4.0) * 4)
    return max(60, min(confidence, cap))


def result_for_condition(condition: str, confidence: int) -> SoilAnalysisResult:
    recommendation = recommendation_for_condition(condition)
    return SoilAnalysisResult(
        soil_condition=condition,
        visible_moisture_condition=recommendation.visible_moisture_condition,
        risk_level=recommendation.risk_level,
        confidence=confidence,
        recommendation=recommendation.recommendation,
        insight=recommendation.insight,
        action_priority=recommendation.action_priority,
        next_scan_suggestion=recommendation.next_scan_suggestion,
        confidence_note=recommendation.confidence_note,
        limitation_note=recommendation.limitation_note,
    )


def result_for_ml_class(predicted_class: str, confidence: float) -> SoilAnalysisResult:
    normalized = predicted_class.strip().lower()
    confidence_percent = round(max(0.0, min(confidence, 1.0)) * 100)

    label_mapping = {
        "dry": "Dry Soil",
        "moderate": "Moderate Soil",
        "wet": "Wet Soil",
    }
    soil_condition = label_mapping.get(normalized, label_mapping["moderate"])

    return result_for_condition(
        condition=soil_condition,
        confidence=confidence_percent,
    )
