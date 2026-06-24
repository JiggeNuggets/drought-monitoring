from __future__ import annotations

from pathlib import Path
from uuid import uuid4

from fastapi import APIRouter, File, Form, HTTPException, Request, UploadFile, status

from app.schemas.analysis_schema import (
    AnalysisResponse,
    FarmerInfo,
    MediaType,
    NotificationPreference,
)
from app.services.record_store import (
    UPLOADS_DIR,
    build_analysis_record,
    save_analysis_record,
)
from app.services.soil_analyzer import SoilAnalysisError, classify_soil_image
from app.services.video_processor import VideoProcessingError, analyze_soil_video
from app.utils.file_utils import (
    read_upload_bytes,
    save_upload_file,
    validate_upload_file,
    write_upload_to_temp_file,
)


router = APIRouter(tags=["Soil Analysis"])


@router.post("/analyze-soil", response_model=AnalysisResponse)
async def analyze_soil(
    request: Request,
    farmer_name: str = Form(..., min_length=2, max_length=120),
    phone_number: str = Form(..., min_length=3, max_length=40),
    email_address: str = Form(..., min_length=3, max_length=160),
    field_location: str = Form(..., min_length=2, max_length=160),
    notification_preference: str = Form(..., min_length=2, max_length=40),
    file: UploadFile = File(...),
) -> AnalysisResponse:
    farmer = FarmerInfo(
        name=clean_required_field(farmer_name, "Farmer name"),
        phone_number=clean_required_field(phone_number, "Phone number"),
        email_address=validate_email_address(email_address),
        field_location=clean_required_field(field_location, "Field location"),
        notification_preference=normalize_notification_preference(
            notification_preference
        ),
    )

    upload_bytes = await read_upload_bytes(file)
    file_size = len(upload_bytes)
    media = validate_upload_file(file=file, file_bytes=upload_bytes)
    temp_file_path = write_upload_to_temp_file(
        file_name=media.file_name,
        file_bytes=upload_bytes,
    )

    try:
        result = analyze_uploaded_media(
            file_path=temp_file_path,
            media_type=media.media_type,
        )
    except (SoilAnalysisError, VideoProcessingError) as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Unable to complete soil analysis. Please try again with a clear supported file.",
        ) from exc
    finally:
        temp_file_path.unlink(missing_ok=True)

    saved_upload_path = save_upload_file(
        file_name=media.file_name,
        file_bytes=upload_bytes,
        upload_dir=UPLOADS_DIR,
    )
    relative_image_path = saved_upload_path.relative_to(UPLOADS_DIR.parent).as_posix()
    image_url = str(request.url_for("get_uploaded_file", filename=saved_upload_path.name))
    record_id = str(uuid4())

    response = AnalysisResponse.create(
        farmer=farmer,
        media=media,
        result=result,
        file_size=file_size,
        record_id=record_id,
        image_path=relative_image_path,
        image_url=image_url,
    )

    response_dict = response.model_dump()
    record = build_analysis_record(
        response=response_dict,
        image_path=relative_image_path,
        image_url=image_url,
    )
    record["record_id"] = record_id
    save_analysis_record(record)

    return response


def analyze_uploaded_media(
    file_path: Path,
    media_type: MediaType,
):
    if media_type == MediaType.image:
        return classify_soil_image(str(file_path))
    return analyze_soil_video(str(file_path))


def clean_required_field(value: str, field_name: str) -> str:
    cleaned = value.strip()
    if not cleaned:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=f"{field_name} is required.",
        )
    return cleaned


def validate_email_address(email_address: str) -> str:
    cleaned = clean_required_field(email_address, "Email address")
    if "@" not in cleaned or "." not in cleaned.split("@")[-1]:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="Please provide a valid farmer email address.",
        )
    return cleaned


def normalize_notification_preference(
    notification_preference: str,
) -> NotificationPreference:
    cleaned = notification_preference.strip().lower().replace("_", " ")
    mapping = {"none": NotificationPreference.none}

    preference = mapping.get(cleaned)
    if preference is None:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="Notification preference must be None.",
        )

    return preference

