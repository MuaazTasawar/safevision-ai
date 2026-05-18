"""
SafeVision AI — FastAPI Backend
================================
Serves the YOLOv8 PPE detection model via REST and WebSocket.
"""

import base64
import json
import os
from contextlib import asynccontextmanager

from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.model.detector import detector
from app.routers.detection import router as detection_router
from app.schemas.detection import HealthResponse


MODEL_WEIGHTS = os.getenv(
    "MODEL_WEIGHTS_PATH",
    "app/model/weights/ppe_best.pt",
)
MODEL_CONFIDENCE = float(os.getenv("MODEL_CONFIDENCE", "0.5"))


@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Loads the model on startup, cleans up on shutdown.
    Using lifespan instead of @app.on_event (FastAPI best practice).
    """
    print("Starting SafeVision AI backend...")
    try:
        detector.load(MODEL_WEIGHTS, MODEL_CONFIDENCE)
    except FileNotFoundError as e:
        print(f"WARNING: {e}")
        print("API will start but /detect endpoints will return 503 until model is loaded.")
    yield
    print("Shutting down SafeVision AI backend...")


app = FastAPI(
    title="SafeVision AI",
    description=(
        "Real-time PPE (Personal Protective Equipment) detection API. "
        "Powered by YOLOv8 trained on construction site data."
    ),
    version="1.0.0",
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
)

# CORS — allow Flutter app (mobile + web) to connect
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],   # tighten in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(detection_router)


@app.get("/health", response_model=HealthResponse, tags=["System"])
async def health():
    return HealthResponse(
        status="ok",
        model_loaded=detector.is_loaded,
        version="1.0.0",
    )


@app.websocket("/ws/detect")
async def websocket_detect(websocket: WebSocket):
    """
    WebSocket endpoint for real-time camera streaming from Flutter.

    Flutter sends:
        JSON: { "frame": "<base64>", "width": 640, "height": 480, "confidence": 0.5 }

    Server responds:
        JSON: DetectionResult (same schema as POST /detect/frame)
    """
    await websocket.accept()
    print(f"WebSocket client connected: {websocket.client}")

    try:
        while True:
            raw = await websocket.receive_text()
            data = json.loads(raw)

            if not detector.is_loaded:
                await websocket.send_json({"error": "Model not loaded"})
                continue

            try:
                result = detector.detect_from_base64(
                    data.get("frame", ""),
                    data.get("confidence", 0.5),
                )
                await websocket.send_text(result.model_dump_json())

            except Exception as e:
                await websocket.send_json({"error": str(e)})

    except WebSocketDisconnect:
        print(f"WebSocket client disconnected: {websocket.client}")
    except Exception as e:
        print(f"WebSocket error: {e}")
        await websocket.close()