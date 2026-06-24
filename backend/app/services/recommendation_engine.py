from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class SoilRecommendation:
    visible_moisture_condition: str
    risk_level: str
    recommendation: str
    insight: str
    action_priority: str
    next_scan_suggestion: str
    confidence_note: str
    limitation_note: str


def recommendation_for_condition(soil_condition: str) -> SoilRecommendation:
    normalized = soil_condition.strip().lower()

    if "dry" in normalized:
        return SoilRecommendation(
            visible_moisture_condition="Low",
            risk_level="High",
            action_priority="Immediate Attention",
            recommendation=(
                "Irrigation is recommended. Re-scan after irrigation or within 24 hours."
            ),
            insight=(
                "The visible soil condition appears dry, which may be a high drought risk "
                "indicator for the observed area. Check crop condition before applying water."
            ),
            next_scan_suggestion="Re-scan after irrigation or within the next 24 hours.",
            confidence_note=(
                "Higher confidence means the image more clearly matches dry soil patterns."
            ),
            limitation_note=(
                "This result is based on visible soil surface condition only and does not "
                "measure exact soil moisture."
            ),
        )

    if "wet" in normalized:
        return SoilRecommendation(
            visible_moisture_condition="Sufficient",
            risk_level="Low",
            action_priority="No Immediate Action",
            recommendation=(
                "No irrigation action required. Re-scan during the next regular field observation."
            ),
            insight=(
                "The visible soil condition appears wet or sufficiently moist. Avoid unnecessary "
                "watering when the field already shows visible moisture."
            ),
            next_scan_suggestion="Re-scan during the next regular field observation.",
            confidence_note=(
                "Higher confidence means the image more clearly matches wet soil patterns."
            ),
            limitation_note=(
                "This result is based on visible soil surface condition only and does not "
                "measure exact soil moisture."
            ),
        )

    return SoilRecommendation(
        visible_moisture_condition="Moderate",
        risk_level="Moderate",
        action_priority="Continue Monitoring",
        recommendation="Continue monitoring. Re-scan within 24 to 48 hours.",
        insight=(
            "The visible soil condition appears moderate. Continue field observation, especially "
            "during hot weather or if crops show stress."
        ),
        next_scan_suggestion="Re-scan within 24 to 48 hours.",
        confidence_note=(
            "Moderate soil can visually overlap with dry or wet soil, so rechecking is recommended."
        ),
        limitation_note=(
            "This result is based on visible soil surface condition only and does not measure "
            "exact soil moisture."
        ),
    )
