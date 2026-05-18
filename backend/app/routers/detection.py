"""
Detection Router
================
All detection-related API endpoints.
"""

from fastapi import APIRouter, File, Query, UploadFile
from fastapi.responses import JSONResponse

from app.model.detector import CLASS_NAMES, VIOLATION_CLASSES, detector
from app.schemas.detection import (
    DetectionResult,
    FrameRequest,
    ModelInfo,
)
from app.services.detection_service import detect_from_frame, detect_from_upload

router = APIRouter(prefix="/detect", tags=["Detection"])


@router.post(
    "/image",
    response_model=DetectionResult,
    summary="Detect PPE in uploaded image",
    description="Upload a JPEG/PNG image. Returns all detected objects with bounding boxes.",
)
async def detect_image(
    file: UploadFile = File(..., description="Image file (JPEG, PNG, WebP)"),
    confidence: float = Query(default=0.5, ge=0.1, le=1.0, description="Detection confidence threshold"),
):
    return await detect_from_upload(file, confidence)


@router.post(
    "/frame",
    response_model=DetectionResult,
    summary="Detect PPE in camera frame",
    description="Send a base64-encoded camera frame from Flutter. Returns detections for live overlay.",
)
async def detect_frame(request: FrameRequest):
    return await detect_from_frame(request)


@router.get(
    "/model/info",
    response_model=ModelInfo,
    summary="Get model metadata",
)
async def model_info():
    return ModelInfo(
        model_name="YOLOv8n PPE Detector",
        version="1.0.0",
        classes=CLASS_NAMES,
        violation_classes=[CLASS_NAMES[i] for i in VIOLATION_CLASSES],
        input_size=640,
        description=(
            "YOLOv8 nano model trained on construction site PPE dataset. "
            "Detects helmets, vests, and safety violations in real time."
        ),
    )