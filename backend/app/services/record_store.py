from __future__ import annotations

import json
from pathlib import Path
from uuid import uuid4

STORAGE_DIR = Path(__file__).parent.parent / "storage"
_RECORDS_FILE = STORAGE_DIR / "analysis_records.json"
UPLOADS_DIR = STORAGE_DIR / "uploads"


def _ensure_storage() -> None:
    STORAGE_DIR.mkdir(parents=True, exist_ok=True)


def _read_json(path: Path) -> list[dict]:
    if not path.exists():
        return []
    try:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
            return data if isinstance(data, list) else []
    except (json.JSONDecodeError, OSError):
        return []


def _write_json(path: Path, data: list[dict]) -> None:
    _ensure_storage()
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)


def get_analysis_records() -> list[dict]:
    return _read_json(_RECORDS_FILE)


def save_analysis_record(record: dict) -> None:
    records = get_analysis_records()
    records.insert(0, record)
    _write_json(_RECORDS_FILE, records)


def build_analysis_record(
    *,
    response: dict,
    image_path: str,
    image_url: str,
) -> dict:
    farmer = response.get("farmer", {})
    media = response.get("media", {})
    analysis = response.get("analysis", {})

    return {
        "record_id": str(uuid4()),
        "farmer_name": farmer.get("farmer_name", ""),
        "phone_number": farmer.get("phone_number", ""),
        "email_address": farmer.get("email", ""),
        "field_location": farmer.get("field_location", ""),
        "date_time": response.get("timestamp", ""),
        "media_type": media.get("media_type", ""),
        "image_path": image_path,
        "image_url": image_url,
        "soil_condition": analysis.get("soil_condition", ""),
        "visible_moisture_condition": analysis.get("visible_moisture", ""),
        "risk_level": analysis.get("risk_level", ""),
        "confidence": analysis.get("confidence", 0),
        "recommendation": analysis.get("recommendation", ""),
        "insight": analysis.get("insight", ""),
        "action_priority": analysis.get("action_priority", ""),
        "next_scan_suggestion": analysis.get("next_scan_suggestion", ""),
        "confidence_note": analysis.get("confidence_note", ""),
        "limitation_note": analysis.get("limitation_note", ""),
    }
