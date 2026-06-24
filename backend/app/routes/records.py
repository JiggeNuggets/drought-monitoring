from __future__ import annotations

from pathlib import Path

from fastapi import APIRouter, HTTPException, Query, status
from fastapi.responses import FileResponse

from app.services.record_store import UPLOADS_DIR, get_analysis_records


router = APIRouter(tags=["Scan Records"])


@router.get("/records")
async def list_records(
    email_address: str | None = Query(default=None),
    phone_number: str | None = Query(default=None),
) -> list[dict]:
    records = get_analysis_records()

    if email_address:
        target = email_address.strip().lower()
        records = [
            record
            for record in records
            if str(record.get("email_address", "")).strip().lower() == target
        ]

    if phone_number:
        target = phone_number.strip()
        records = [
            record
            for record in records
            if str(record.get("phone_number", "")).strip() == target
        ]

    return records


@router.get("/uploads/{filename}", name="get_uploaded_file")
async def get_uploaded_file(filename: str) -> FileResponse:
    safe_name = Path(filename).name
    if safe_name != filename or safe_name in {"", ".", ".."}:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Uploaded image not found.",
        )

    file_path = UPLOADS_DIR / safe_name
    if not file_path.is_file():
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Uploaded image not found.",
        )

    return FileResponse(file_path)
