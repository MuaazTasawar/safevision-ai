"""
YOLOv8 PPE Detection Training Script
=====================================
Trains a YOLOv8 model to detect PPE compliance on construction sites.

Usage:
    python train.py --epochs 50 --batch 16 --model yolov8n.pt

Requirements:
    pip install ultralytics roboflow
"""

import argparse
import os
from pathlib import Path

from ultralytics import YOLO
import yaml


def download_dataset():
    """
    Downloads the PPE dataset from Roboflow.
    Requires ROBOFLOW_API_KEY environment variable.
    """
    try:
        from roboflow import Roboflow

        api_key = os.getenv("ROBOFLOW_API_KEY")
        if not api_key:
            print("ROBOFLOW_API_KEY not set — skipping download.")
            print("Manually place dataset in backend/train/data/")
            return False

        rf = Roboflow(api_key=api_key)
        project = rf.workspace("roboflow-universe-projects").project("hard-hat-universe")
        dataset = project.version(1).download("yolov8", location="./data")
        print(f"Dataset downloaded to {dataset.location}")
        return True

    except ImportError:
        print("roboflow not installed. Run: pip install roboflow")
        return False


def train(
    model_size: str = "yolov8n",   # n=nano, s=small, m=medium
    epochs: int = 50,
    batch: int = 16,
    image_size: int = 640,
    device: str = "cpu",           # "cpu" or "0" for GPU
    project: str = "runs/train",
    name: str = "ppe_detector",
):
    """
    Trains YOLOv8 on the PPE dataset.

    Args:
        model_size: YOLOv8 variant — yolov8n is fastest, yolov8m is most accurate
        epochs: Number of training epochs
        batch: Batch size — reduce if running out of memory
        image_size: Input image size (pixels)
        device: "cpu" or GPU index "0"
        project: Output directory
        name: Run name
    """
    print(f"\n{'='*50}")
    print(f"Training YOLOv8 PPE Detector")
    print(f"Model: {model_size}.pt")
    print(f"Epochs: {epochs} | Batch: {batch} | Device: {device}")
    print(f"{'='*50}\n")

    # Load pretrained YOLOv8 weights (downloads automatically on first run)
    model = YOLO(f"{model_size}.pt")

    # Train the model
    results = model.train(
        data=r"D:\vision app\safevision-ai\backend\train\data\data.yaml",
        epochs=epochs,
        batch=batch,
        imgsz=image_size,
        device=device,
        project=project,
        name=name,
        # Augmentation — improves generalization
        hsv_h=0.015,       # hue augmentation
        hsv_s=0.7,         # saturation augmentation
        hsv_v=0.4,         # brightness augmentation
        degrees=10.0,      # rotation
        translate=0.1,     # translation
        scale=0.5,         # scaling
        flipud=0.0,        # vertical flip (not useful for construction sites)
        fliplr=0.5,        # horizontal flip
        mosaic=1.0,        # mosaic augmentation (combines 4 images)
        mixup=0.1,         # mixup augmentation
        # Training hyperparameters
        lr0=0.01,          # initial learning rate
        lrf=0.01,          # final learning rate factor
        momentum=0.937,
        weight_decay=0.0005,
        warmup_epochs=3.0,
        # Logging
        save=True,
        save_period=10,    # save checkpoint every 10 epochs
        plots=True,        # save training plots
        verbose=True,
    )

    print(f"\nTraining complete!")
    print(f"Best weights saved to: {results.save_dir}/weights/best.pt")
    print(f"mAP50: {results.results_dict.get('metrics/mAP50(B)', 'N/A'):.4f}")
    print(f"mAP50-95: {results.results_dict.get('metrics/mAP50-95(B)', 'N/A'):.4f}")

    return results


def export_model(weights_path: str, export_format: str = "onnx"):
    """
    Exports the trained model to ONNX format for deployment.
    ONNX runs on CPU without needing the full Ultralytics stack.

    Args:
        weights_path: Path to best.pt weights file
        export_format: "onnx", "torchscript", "tflite"
    """
    print(f"\nExporting model to {export_format}...")
    model = YOLO(weights_path)
    export_path = model.export(format=export_format, optimize=True)
    print(f"Model exported to: {export_path}")
    return export_path


def copy_weights_to_app(weights_path: str):
    """Copies trained weights to the FastAPI app directory."""
    import shutil
    dest = Path("../app/model/weights/ppe_best.pt")
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(weights_path, dest)
    print(f"Weights copied to {dest}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Train YOLOv8 PPE Detector")
    parser.add_argument("--model", default="yolov8n", help="Model size: yolov8n/s/m/l/x")
    parser.add_argument("--epochs", type=int, default=50)
    parser.add_argument("--batch", type=int, default=16)
    parser.add_argument("--imgsz", type=int, default=640)
    parser.add_argument("--device", default="cpu", help="cpu or 0 for GPU")
    parser.add_argument("--download", action="store_true", help="Download dataset from Roboflow")
    parser.add_argument("--export", action="store_true", help="Export to ONNX after training")
    args = parser.parse_args()

    if args.download:
        download_dataset()

    results = train(
        model_size=args.model,
        epochs=args.epochs,
        batch=args.batch,
        image_size=args.imgsz,
        device=args.device,
    )

    best_weights = f"runs/train/ppe_detector/weights/best.pt"

    if args.export:
        export_model(best_weights)

    copy_weights_to_app(best_weights)