from __future__ import annotations

from collections import Counter

import cv2

from app.schemas.analysis_schema import SoilAnalysisResult
from app.services.soil_analyzer import SoilAnalysisError, classify_soil_frame


class VideoProcessingError(Exception):
    """Raised when uploaded video media cannot be analyzed safely."""


def analyze_soil_video(file_path: str, max_frames: int = 12) -> SoilAnalysisResult:
    capture = cv2.VideoCapture(file_path)
    if not capture.isOpened():
        raise VideoProcessingError(
            "Uploaded video could not be opened. Please choose a supported, readable video file."
        )

    try:
        frames = read_selected_frames(capture=capture, max_frames=max_frames)
    finally:
        capture.release()

    if not frames:
        raise VideoProcessingError(
            "Uploaded video did not contain readable frames for soil analysis."
        )

    try:
        frame_results = [classify_soil_frame(frame) for frame in frames]
    except SoilAnalysisError as exc:
        raise VideoProcessingError(str(exc)) from exc

    return aggregate_frame_results(frame_results)


def read_selected_frames(
    capture: cv2.VideoCapture,
    max_frames: int,
) -> list:
    frame_count = int(capture.get(cv2.CAP_PROP_FRAME_COUNT) or 0)
    frames = []

    if frame_count > 0:
        interval = max(frame_count // max_frames, 1)
        for position in range(0, frame_count, interval):
            if len(frames) >= max_frames:
                break

            capture.set(cv2.CAP_PROP_POS_FRAMES, position)
            success, frame = capture.read()
            if success and frame is not None and frame.size > 0:
                frames.append(frame)

        return frames

    frame_index = 0
    interval = 30
    while len(frames) < max_frames:
        success, frame = capture.read()
        if not success:
            break

        if frame_index % interval == 0 and frame is not None and frame.size > 0:
            frames.append(frame)
        frame_index += 1

    return frames


def aggregate_frame_results(
    frame_results: list[SoilAnalysisResult],
) -> SoilAnalysisResult:
    counts = Counter(result.soil_condition for result in frame_results)
    total = len(frame_results)
    dry_count = counts["Dry Soil"]
    wet_count = counts["Wet Soil"]

    if dry_count > total / 2:
        final_condition = "Dry Soil"
    elif wet_count > total / 2:
        final_condition = "Wet Soil"
    else:
        final_condition = "Moderate Soil"

    matching_confidences = [
        result.confidence
        for result in frame_results
        if result.soil_condition == final_condition
    ]
    if not matching_confidences:
        matching_confidences = [result.confidence for result in frame_results]

    confidence = round(sum(matching_confidences) / len(matching_confidences))

    from app.services.soil_analyzer import result_for_condition

    return result_for_condition(
        condition=final_condition,
        confidence=max(0, min(confidence, 100)),
    )
