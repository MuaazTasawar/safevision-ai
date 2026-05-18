# SafeVision AI

> Real-time PPE (Personal Protective Equipment) detection system built with YOLOv8, FastAPI, and Flutter.
> Detects helmets, hi-viz vests, and safety violations on construction sites — live from a mobile camera feed.

**Backend:** Python · YOLOv8 · FastAPI · WebSocket  
**Mobile:** Flutter · Clean Architecture · BLoC · Custom Painter  
**Model:** Trained on 4913 real construction site images · mAP50: 0.617 · Precision: 0.923

---

## Demo

| Home Screen | Live Detection | Image Analysis |
|---|---|---|
| Choose between live camera or gallery mode | Real-time bounding boxes drawn over camera feed | Upload any image, see detections instantly |

Green boxes = compliant (helmet/vest detected)  
Red boxes = violation (head without helmet detected)

---

## Why This Project

PPE compliance monitoring is a real, paid problem in construction, manufacturing, and warehousing. Companies spend millions on manual safety inspectors. This project demonstrates how a trained computer vision model can automate that — detecting violations in real time from a mobile device.

This is not a tutorial clone. Every architectural decision mirrors how these systems are built in production:

- The Python backend is a proper layered FastAPI app, not a script
- The Flutter app follows Clean Architecture used at Google and major studios
- The model was trained on real-world data, not a toy dataset
- The system runs two communication patterns simultaneously — REST for images, WebSocket for live video

---

## Architecture

```
safevision-ai/
├── backend/                    Python FastAPI + YOLOv8
│   ├── app/
│   │   ├── main.py             FastAPI app, CORS, WebSocket, lifespan
│   │   ├── model/
│   │   │   ├── detector.py     YOLOv8 inference wrapper (singleton)
│   │   │   └── weights/
│   │   │       └── ppe_best.pt Trained model weights
│   │   ├── routers/
│   │   │   └── detection.py    REST endpoints
│   │   ├── schemas/
│   │   │   └── detection.py    Pydantic v2 request/response models
│   │   └── services/
│   │       └── detection_service.py Business logic layer
│   ├── train/
│   │   ├── train.py            YOLOv8 training script
│   │   ├── evaluate.py         Model evaluation and metrics
│   │   ├── dataset.yaml        Dataset configuration
│   │   └── data/               Training dataset (not committed)
│   ├── requirements.txt
│   └── Dockerfile
│
└── mobile/                     Flutter Clean Architecture app
    └── lib/
        ├── main.dart
        ├── core/
        │   ├── constants/      API URLs, colors
        │   ├── error/          Failure types, exceptions
        │   ├── network/        Dio HTTP client with interceptors
        │   └── usecases/       Base use case interface
        ├── features/
        │   └── detection/
        │       ├── data/
        │       │   ├── datasources/    Remote API calls
        │       │   ├── models/         JSON serialization
        │       │   └── repositories/   Interface implementations
        │       ├── domain/
        │       │   ├── entities/       Pure Dart classes
        │       │   ├── repositories/   Abstract interfaces
        │       │   └── usecases/       Business operations
        │       └── presentation/
        │           ├── bloc/           State management
        │           ├── pages/          Home, Camera, Gallery
        │           └── widgets/        BoundingBoxPainter, DetectionCard
        └── injection_container.dart    GetIt DI wiring
```

---

## Python Concepts Demonstrated

**YOLOv8 Training**
The model was trained from scratch on the Hard Hat Universe dataset using transfer learning from YOLOv8n pretrained weights. The training script configures augmentation (mosaic, mixup, HSV shifts, flips, rotation) to improve generalization to new construction sites. The final model achieves Precision 0.923 on the validation set.

**FastAPI with lifespan**
The model is loaded once at startup using FastAPI's `lifespan` context manager — the modern replacement for `@app.on_event`. This means the model is in memory before the first request arrives, keeping inference latency low.

**Singleton pattern**
`PPEDetector` is a Python singleton. No matter how many requests arrive concurrently, only one model instance exists in memory. This is essential on CPU where loading the model repeatedly would be catastrophic for performance.

**Async inference pipeline**
The `/detect/image` endpoint is `async def`. File reading, validation, and error handling are all async. The actual YOLO inference is synchronous (PyTorch limitation) but wrapped cleanly in a service layer.

**Pydantic v2 schemas**
Every request and response is fully typed with Pydantic. The `DetectionResult` schema carries not just bounding boxes but pre-computed `is_violation`, `safety_score`, and `color` fields so the Flutter app doesn't need to implement any business logic.

**WebSocket streaming**
The `/ws/detect` endpoint maintains a persistent connection. Flutter sends base64-encoded frames; the server decodes, runs inference, and sends back the full detection result — all in under 200ms per frame on CPU.

**OpenCV preprocessing**
Raw bytes from uploads and base64 frames are decoded using `cv2.imdecode` into numpy arrays, passed directly to YOLO, and the results converted to schema objects without any intermediate file I/O.

---

## Flutter Concepts Demonstrated

**Clean Architecture**
Three layers with a strict dependency rule: presentation depends on domain, data depends on domain, nothing depends on presentation or data directly. The domain layer has zero Flutter imports — it's pure Dart.

**BLoC pattern**
`DetectionBloc` handles three events: `DetectImageEvent`, `DetectFrameEvent`, `ClearDetectionEvent`. Each produces one of four states: `DetectionInitial`, `DetectionLoading`, `DetectionSuccess`, `DetectionFailure`. The UI rebuilds only when state changes.

**Repository pattern with Either**
`DetectionRepository` is an abstract interface defined in domain. `DetectionRepositoryImpl` in the data layer implements it. Every method returns `Either<Failure, Result>` from the dartz package — forcing error handling at the call site rather than try/catch scattered through the codebase.

**Use cases**
`DetectFromImage` and `DetectFromCamera` are single-method classes. Each wraps one repository call and one set of parameters. Handlers only know about use cases — they never import repositories or data sources directly.

**Custom Painter**
`BoundingBoxPainter` extends `CustomPainter` and draws directly to the Canvas. It scales bounding box coordinates from model space (640×640) to screen space using `scaleX` and `scaleY` factors. Corner accent lines, confidence labels, and semi-transparent violation fills are all drawn in a single `paint()` pass.

**GetIt dependency injection**
`injection_container.dart` is the single place where concrete types are instantiated. The rest of the app depends only on interfaces. Registered as: `registerFactory` for BLoC (new instance per screen), `registerLazySingleton` for use cases and repositories (shared instance).

**Dio with interceptors**
The HTTP client has a logging interceptor that prints every request and a custom error interceptor that converts `DioException` types into typed `ServerException` or `NetworkException` — which then get converted to `Failure` types by the repository layer.

---

## The Detection Pipeline

```
Flutter Camera
     │
     │  JPEG frame (base64)
     ▼
WebSocket /ws/detect
     │
     ▼
PPEDetector.detect_from_base64()
     │
     ├── base64.b64decode()
     ├── cv2.imdecode() → numpy array
     ├── YOLO inference (640×640 input)
     └── parse boxes → DetectionResult
     │
     │  JSON response
     ▼
DetectionBloc → DetectionSuccess
     │
     ▼
BoundingBoxPainter
     │
     ▼
Canvas.drawRect() + drawLine() + TextPainter
```

End-to-end latency on CPU: **150–300ms per frame**

---

## Model Details

| Property | Value |
|---|---|
| Architecture | YOLOv8n (nano) |
| Dataset | Hard Hat Universe (Roboflow) |
| Training images | 4,913 |
| Validation images | 1,414 |
| Classes | 6 |
| Precision | 0.923 |
| mAP50 | 0.617 |
| Input size | 640×640 |
| Device | CPU |
| Framework | Ultralytics 8.4.51 |

**Classes:**

| ID | Name | Type |
|---|---|---|
| 0 | head | Violation — bare head, no helmet |
| 1 | helmet | Safe |
| 2 | hi-viz helmet | Safe |
| 3 | hi-viz vest | Safe |
| 4 | person | Neutral |
| 5 | random | Violation — unidentified object |

---

## API Reference

### `POST /detect/image`
Upload an image file. Returns all detections with bounding boxes.

```bash
curl -X POST http://localhost:8000/detect/image \
  -F "file=@construction_site.jpg" \
  -F "confidence=0.5"
```

Response:
```json
{
  "detections": [
    {
      "class_id": 1,
      "class_name": "helmet",
      "confidence": 0.934,
      "bounding_box": {
        "x1": 120.5, "y1": 45.2,
        "x2": 210.3, "y2": 140.8,
        "width": 89.8, "height": 95.6,
        "center_x": 165.4, "center_y": 93.0
      },
      "is_violation": false,
      "color": "#4CAF50"
    }
  ],
  "total_detections": 3,
  "violations": 0,
  "is_safe": true,
  "safety_score": 100.0,
  "image_width": 640,
  "image_height": 480,
  "inference_time_ms": 187.4,
  "model_version": "yolov8n-ppe-v1"
}
```

### `POST /detect/frame`
Send a base64-encoded camera frame from Flutter.

```json
{
  "frame": "<base64_jpeg_string>",
  "width": 640,
  "height": 480,
  "confidence_threshold": 0.5
}
```

### `WebSocket /ws/detect`
Connect and stream frames. Send JSON, receive JSON.

```javascript
const ws = new WebSocket('ws://localhost:8000/ws/detect');
ws.send(JSON.stringify({ frame: base64Frame, confidence: 0.5 }));
ws.onmessage = (e) => { const result = JSON.parse(e.data); };
```

### `GET /detect/model/info`
Returns model metadata, class names, and violation classes.

### `GET /health`
Returns server status and whether the model is loaded.

---

## Quick Start

### Backend

```bash
cd backend

# Install dependencies
pip install -r requirements.txt

# Copy trained weights (after training)
# weights go in: app/model/weights/ppe_best.pt

# Start the server
uvicorn app.main:app --reload --port 8000
```

Open `http://localhost:8000/docs` for the interactive Swagger UI.

### Train the model yourself

```bash
cd backend/train

# Install training deps
pip install ultralytics roboflow

# Download dataset from:
# https://universe.roboflow.com/roboflow-universe-projects/hard-hat-universe
# Export as YOLOv8 format, extract to backend/train/data/

# Train
python train.py --epochs 50 --batch 8 --model yolov8n --device cpu

# Resume if interrupted
python train.py --resume
```

### Flutter app

```bash
cd mobile

flutter pub get
flutter run
```

Point `ApiConstants.baseUrl` in `lib/core/constants/api_constants.dart` to your backend:
- Android emulator: `http://10.0.2.2:8000`
- iOS simulator: `http://localhost:8000`
- Physical device: `http://YOUR_PC_LOCAL_IP:8000`

---

## Tech Stack

| Layer | Technology |
|---|---|
| ML Model | YOLOv8 (Ultralytics) |
| Training | Python · PyTorch · OpenCV |
| Backend | FastAPI · Pydantic v2 · Uvicorn |
| Real-time | WebSocket · asyncio |
| Mobile | Flutter 3 · Dart |
| State | flutter_bloc · BLoC pattern |
| DI | GetIt |
| HTTP | Dio |
| Error handling | dartz Either |
| Containerization | Docker |

---
## Dataset & Weights

The training dataset and model weights are not committed (too large for GitHub).

**To get the dataset:**
Download from [Roboflow Hard Hat Universe](https://universe.roboflow.com/roboflow-universe-projects/hard-hat-universe)
and extract to `backend/train/data/`

---

**To get trained weights:**
Either train the model yourself (`make train`) or contact me directly.

### Flutter — build APK

```bash
cd mobile
flutter build apk --release
# APK at: build/app/outputs/flutter-apk/app-release.apk
```

---

## License

MIT
