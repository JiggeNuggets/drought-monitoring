from __future__ import annotations

from pathlib import Path
from tempfile import NamedTemporaryFile
from uuid import uuid4

from fastapi import HTTPException, UploadFile, status

from app.schemas.analysis_schema import MediaInfo, MediaType


MAX_UPLOAD_BYTES = 50 * 1024 * 1024

IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
VIDEO_EXTENSIONS = {".mp4", ".mov", ".avi"}
IMAGE_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp"}
VIDEO_CONTENT_TYPES = {
    "video/mp4",
    "video/quicktime",
    "video/x-msvideo",
    "video/avi",
}


async def read_upload_bytes(file: UploadFile) -> bytes:
    data = await file.read()
    await file.seek(0)

    if not data:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Uploaded file is empty. Please choose a supported soil image or video.",
        )

    if len(data) > MAX_UPLOAD_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="Uploaded file exceeds the 50 MB limit.",
        )

    return data


def validate_upload_file(file: UploadFile, file_bytes: bytes) -> MediaInfo:
    file_name = sanitize_file_name(file.filename)
    content_type = file.content_type or "application/octet-stream"
    suffix = Path(file_name).suffix.lower()
    media_type = determine_media_type(content_type=content_type, suffix=suffix)

    validate_file_signature(
        file_bytes=file_bytes,
        suffix=suffix,
        media_type=media_type,
    )

    return MediaInfo(
        file_name=file_name,
        media_type=media_type,
        content_type=content_type,
    )


def write_upload_to_temp_file(file_name: str, file_bytes: bytes) -> Path:
    suffix = Path(file_name).suffix.lower()
    with NamedTemporaryFile(delete=False, suffix=suffix) as temp_file:
        temp_file.write(file_bytes)
        return Path(temp_file.name)


def save_upload_file(file_name: str, file_bytes: bytes, upload_dir: Path) -> Path:
    upload_dir.mkdir(parents=True, exist_ok=True)
    suffix = Path(file_name).suffix.lower()
    stem = Path(file_name).stem.strip().replace(" ", "_")[:40] or "soil"
    stored_name = f"{uuid4().hex}_{stem}{suffix}"
    stored_path = upload_dir / stored_name
    stored_path.write_bytes(file_bytes)
    return stored_path


def sanitize_file_name(file_name: str | None) -> str:
    if not file_name:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Missing file. Please upload a supported soil image or video.",
        )

    clean_name = Path(file_name).name.strip()
    if not clean_name or clean_name in {".", ".."}:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Uploaded filename is not valid.",
        )

    return clean_name


def determine_media_type(content_type: str, suffix: str) -> MediaType:
    if suffix in IMAGE_EXTENSIONS and (
        content_type in IMAGE_CONTENT_TYPES or content_type == "application/octet-stream"
    ):
        return MediaType.image

    if suffix in VIDEO_EXTENSIONS and (
        content_type in VIDEO_CONTENT_TYPES or content_type == "application/octet-stream"
    ):
        return MediaType.video

    raise HTTPException(
        status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
        detail="Unsupported file type. Accepted image formats are JPG, JPEG, PNG, and WEBP. Accepted video formats are MP4, MOV, and AVI.",
    )


def validate_file_signature(
    file_bytes: bytes,
    suffix: str,
    media_type: MediaType,
) -> None:
    if media_type == MediaType.image and has_supported_image_signature(
        file_bytes=file_bytes,
        suffix=suffix,
    ):
        return

    if media_type == MediaType.video and has_supported_video_signature(
        file_bytes=file_bytes,
        suffix=suffix,
    ):
        return

    raise HTTPException(
        status_code=status.HTTP_400_BAD_REQUEST,
        detail="Uploaded file content could not be validated. Please choose a readable supported file.",
    )


def has_supported_image_signature(file_bytes: bytes, suffix: str) -> bool:
    if suffix in {".jpg", ".jpeg"}:
        return file_bytes.startswith(b"\xff\xd8\xff")
    if suffix == ".png":
        return file_bytes.startswith(b"\x89PNG\r\n\x1a\n")
    if suffix == ".webp":
        return file_bytes.startswith(b"RIFF") and file_bytes[8:12] == b"WEBP"
    return False


def has_supported_video_signature(file_bytes: bytes, suffix: str) -> bool:
    if suffix in {".mp4", ".mov"}:
        return len(file_bytes) > 12 and file_bytes[4:8] == b"ftyp"
    if suffix == ".avi":
        return file_bytes.startswith(b"RIFF") and file_bytes[8:12] == b"AVI "
    return False
