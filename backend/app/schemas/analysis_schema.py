from __future__ import annotations

from datetime import datetime, timezone
from enum import Enum
from uuid import uuid4

from pydantic import BaseModel, Field


# ── Internal enums used by services ──────────────────────────────────────────

class MediaType(str, Enum):
    image = "Image"
    video = "Video"


class NotificationPreference(str, Enum):
    none = "None"


# ── Internal models used by analysis services ─────────────────────────────────

class FarmerInfo(BaseModel):
    name: str = Field(..., min_length=2, max_length=120)
    phone_number: str = Field(..., min_length=3, max_length=40)
    email_address: str = Field(..., min_length=3, max_length=160)
    field_location: str = Field(..., min_length=2, max_length=160)
    notification_preference: NotificationPreference


class MediaInfo(BaseModel):
    file_name: str
    media_type: MediaType
    content_type: str


class SoilAnalysisResult(BaseModel):
    soil_condition: str
    visible_moisture_condition: str
    risk_level: str
    confidence: int = Field(..., ge=0, le=100)
    recommendation: str
    insight: str
    action_priority: str
    next_scan_suggestion: str
    confidence_note: str
    limitation_note: str


# ── API response model (matches SoilAnalysisApiResponse frontend type) ─────────

class AnalysisResponse(BaseModel):
    success: bool
    request_id: str
    timestamp: str
    record_id: str | None = None
    farmer: dict
    media: dict
    analysis: dict
    image_path: str | None = None
    image_url: str | None = None

    @classmethod
    def create(
        cls,
        farmer: FarmerInfo,
        media: MediaInfo,
        result: SoilAnalysisResult,
        file_size: int,
        record_id: str | None = None,
        image_path: str | None = None,
        image_url: str | None = None,
    ) -> "AnalysisResponse":
        soil_condition = _normalize_soil_condition(result.soil_condition)
        return cls(
            success=True,
            request_id=str(uuid4()),
            timestamp=datetime.now(timezone.utc).isoformat(),
            record_id=record_id,
            farmer={
                "farmer_name": farmer.name,
                "field_location": farmer.field_location,
                "phone_number": farmer.phone_number,
                "email": farmer.email_address,
                "notification_preference": farmer.notification_preference.value.lower(),
            },
            media={
                "filename": media.file_name,
                "media_type": media.media_type.value.lower(),
                "content_type": media.content_type,
                "size_bytes": file_size,
                "validation_status": "ok",
            },
            analysis={
                "soil_condition": soil_condition,
                "visible_moisture": result.visible_moisture_condition,
                "risk_level": result.risk_level,
                "confidence": round(result.confidence / 100, 4),
                "recommendation": result.recommendation,
                "insight": result.insight,
                "action_priority": result.action_priority,
                "next_scan_suggestion": result.next_scan_suggestion,
                "confidence_note": result.confidence_note,
                "limitation_note": result.limitation_note,
                "analysis_method": "computer_vision",
                "indicators": [],
            },
            image_path=image_path,
            image_url=image_url,
        )


def _normalize_soil_condition(condition: str) -> str:
    mapping = {"Dry Soil": "dry", "Wet Soil": "wet", "Moderate Soil": "moderate"}
    return mapping.get(condition, "moderate")
