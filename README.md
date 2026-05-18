# SafeVision AI

Real-time PPE (Personal Protective Equipment) detection system.
YOLOv8 model trained on construction site data, served via FastAPI,
visualized in a Flutter app with live bounding boxes.

## Stack

| Layer | Tech |
|---|---|
| ML Model | YOLOv8 (Ultralytics) |
| Backend | Python FastAPI + WebSocket |
| Mobile | Flutter (Clean Architecture + BLoC) |
| Deployment | Railway (backend) + APK (mobile) |

## Quick Start

### Backend
```bash
cd backend
pip install -r requirements.txt

# Train the model (download dataset first)
cd train
python train.py --epochs 50 --download

# Start the API
cd ..
uvicorn app.main:app --reload --port 8000
```

### Flutter
```bash
cd mobile
flutter pub get
flutter run
```

## Structure
```
safevision-ai/
├── backend/      # Python FastAPI + YOLOv8
└── mobile/       # Flutter Clean Architecture
```