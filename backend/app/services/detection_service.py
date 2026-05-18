"""
Detection Service
=================
Business logic layer between the router and the detector.
Handles file validation, error handling, and result enrichment.
"""

from typing import Optional

from fastapi import UploadFile, HTTPException

from app.model.detector import detector
from app.schemas.detection import DetectionResult, FrameRequest


ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp"}
MAX_FILE_SIZE_MB = 10


async def detect_from_upload(
    file: UploadFile,
    confidence: float = 0.5,
) -> DetectionResult:
    """
    Validates and runs detection on an uploaded image file.
    """
    if file.content_type not in ALLOWED_CONTENT_TYPES:
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported file type: {file.content_type}. Use JPEG, PNG, or WebP.",
        )

    image_bytes = await file.read()

    if len(image_bytes) > MAX_FILE_SIZE_MB * 1024 * 1024:
        raise HTTPException(
            status_code=413,
            detail=f"File too large. Maximum size is {MAX_FILE_SIZE_MB}MB.",
        )

    if not detector.is_loaded:
        raise HTTPException(
            status_code=503,
            detail="Model not loaded. Check server logs.",
        )

    try:
        return detector.detect_from_bytes(image_bytes, confidence)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Inference failed: {str(e)}")


async def detect_from_frame(request: FrameRequest) -> DetectionResult:
    """
    Runs detection on a base64-encoded camera frame from Flutter.
    """
    if not detector.is_loaded:
        raise HTTPException(
            status_code=503,
            detail="Model not loaded. Check server logs.",
        )

    if not request.frame:
        raise HTTPException(status_code=400, detail="Frame data is empty.")

    try:
        return detector.detect_from_base64(
            request.frame,
            request.confidence_threshold,
        )
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Inference failed: {str(e)}")