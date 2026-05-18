"""
YOLOv8 PPE Detector
====================
Wraps the trained YOLOv8 model for inference.
Handles image preprocessing, inference, and postprocessing.
"""

import base64
import time
import torch
import ultralytics.nn.tasks
from pathlib import Path
from typing import List, Optional, Tuple

import cv2
import numpy as np

from app.schemas.detection import (
    BoundingBox,
    Detection,
    DetectionResult,
)


CLASS_NAMES = [
    "head",
    "helmet",
    "hi-viz helmet",
    "hi-viz vest",
    "person",
    "random",
]

# Classes that are safety violations
# head = no helmet, random = unidentified object
VIOLATION_CLASSES = {0, 5}  # head (no helmet), random

CLASS_COLORS = {
    0: "#F44336",   # head (no helmet) — red
    1: "#4CAF50",   # helmet — green
    2: "#8BC34A",   # hi-viz helmet — light green
    3: "#2196F3",   # hi-viz vest — blue
    4: "#FF9800",   # person — amber
    5: "#9C27B0",   # random — purple
}


class PPEDetector:
    """
    Singleton wrapper around the YOLOv8 model.
    Loaded once at startup, reused for every request.
    """

    _instance: Optional["PPEDetector"] = None
    _model = None
    _loaded: bool = False

    def __new__(cls):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
        return cls._instance

    def load(self, weights_path: str, confidence: float = 0.5):
        """
        Loads the YOLO model from weights file.
        Called once during FastAPI startup.
        """
        from ultralytics import YOLO

        path = Path(weights_path)
        if not path.exists():
            raise FileNotFoundError(
                f"Model weights not found at {weights_path}\n"
                f"Run: cd backend/train && python train.py"
            )

        print(f"Loading PPE detection model from {weights_path}...")
        _original_torch_load = torch.load
        torch.load = lambda *args, **kwargs: _original_torch_load(*args, **{**kwargs, "weights_only": False})
        self._model = YOLO(str(path))
        torch.load = _original_torch_load
        self._confidence = confidence
        self._loaded = True
        print("Model loaded successfully.")

    @property
    def is_loaded(self) -> bool:
        return self._loaded

    def detect_from_bytes(
        self,
        image_bytes: bytes,
        confidence: Optional[float] = None,
    ) -> DetectionResult:
        """
        Runs inference on raw image bytes (from HTTP upload).
        """
        nparr = np.frombuffer(image_bytes, np.uint8)
        img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
        if img is None:
            raise ValueError("Could not decode image bytes")
        return self._run_inference(img, confidence)

    def detect_from_base64(
        self,
        b64_string: str,
        confidence: Optional[float] = None,
    ) -> DetectionResult:
        """
        Runs inference on a base64-encoded image frame (from Flutter camera).
        """
        # Strip data URI prefix if present
        if "," in b64_string:
            b64_string = b64_string.split(",")[1]

        image_bytes = base64.b64decode(b64_string)
        return self.detect_from_bytes(image_bytes, confidence)

    def _run_inference(
        self,
        img: np.ndarray,
        confidence: Optional[float] = None,
    ) -> DetectionResult:
        """
        Core inference method. Runs YOLO on the image and builds the result.
        """
        if not self._loaded or self._model is None:
            raise RuntimeError("Model not loaded. Call detector.load() first.")

        conf = confidence or self._confidence
        height, width = img.shape[:2]

        start_time = time.perf_counter()
        results = self._model(img, conf=conf, verbose=False)[0]
        inference_ms = (time.perf_counter() - start_time) * 1000

        detections = self._parse_detections(results)
        violations = sum(1 for d in detections if d.is_violation)

        # Safety score: 100 if no violations, decreases per violation
        safety_score = max(0.0, 100.0 - (violations * 25.0))

        return DetectionResult(
            detections=detections,
            total_detections=len(detections),
            violations=violations,
            is_safe=violations == 0,
            safety_score=safety_score,
            image_width=width,
            image_height=height,
            inference_time_ms=round(inference_ms, 2),
            model_version="yolov8n-ppe-v1",
        )

    def _parse_detections(self, results) -> List[Detection]:
        """
        Converts raw YOLO output boxes into Detection schema objects.
        """
        detections = []

        for box in results.boxes:
            x1, y1, x2, y2 = map(float, box.xyxy[0])
            class_id = int(box.cls[0])
            confidence = float(box.conf[0])

            detections.append(Detection(
                class_id=class_id,
                class_name=CLASS_NAMES[class_id] if class_id < len(CLASS_NAMES) else "unknown",
                confidence=round(confidence, 4),
                bounding_box=BoundingBox(
                    x1=x1,
                    y1=y1,
                    x2=x2,
                    y2=y2,
                    width=x2 - x1,
                    height=y2 - y1,
                    center_x=(x1 + x2) / 2,
                    center_y=(y1 + y2) / 2,
                ),
                is_violation=class_id in VIOLATION_CLASSES,
                color=CLASS_COLORS.get(class_id, "#FFFFFF"),
            ))

        return detections


# Global singleton instance
detector = PPEDetector()