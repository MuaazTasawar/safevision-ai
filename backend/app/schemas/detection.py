from typing import List, Optional
from pydantic import BaseModel, Field


class BoundingBox(BaseModel):
    x1: float = Field(..., description="Left x coordinate (pixels)")
    y1: float = Field(..., description="Top y coordinate (pixels)")
    x2: float = Field(..., description="Right x coordinate (pixels)")
    y2: float = Field(..., description="Bottom y coordinate (pixels)")
    width: float
    height: float
    center_x: float
    center_y: float


class Detection(BaseModel):
    class_id: int
    class_name: str
    confidence: float = Field(..., ge=0.0, le=1.0)
    bounding_box: BoundingBox
    is_violation: bool = Field(..., description="True if this is a safety violation")
    color: str = Field(..., description="Hex color for UI rendering")


class DetectionResult(BaseModel):
    detections: List[Detection]
    total_detections: int
    violations: int
    is_safe: bool
    safety_score: float = Field(..., ge=0.0, le=100.0, description="0=unsafe, 100=fully safe")
    image_width: int
    image_height: int
    inference_time_ms: float
    model_version: str


class ModelInfo(BaseModel):
    model_name: str
    version: str
    classes: List[str]
    violation_classes: List[str]
    input_size: int
    description: str


class FrameRequest(BaseModel):
    frame: str = Field(..., description="Base64 encoded JPEG frame from Flutter camera")
    width: int
    height: int
    confidence_threshold: float = Field(default=0.5, ge=0.1, le=1.0)


class HealthResponse(BaseModel):
    status: str
    model_loaded: bool
    version: str