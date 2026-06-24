from fastapi import APIRouter

from app.services.ml_model_service import get_model_status


router = APIRouter(tags=["Health"])


@router.get("/health")
async def health_check() -> dict[str, object]:
    model_status = get_model_status()
    return {
        "status": "ok",
        "service": "AgriVision Backend",
        "version": "0.1.0",
        "classifier_mode": model_status["classifier_mode"],
        "model_loaded": model_status["model_loaded"],
        "model_name": model_status["model_name"],
    }


@router.get("/model-status")
async def model_status() -> dict[str, object]:
    return get_model_status()
