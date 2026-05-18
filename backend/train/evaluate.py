"""
Model Evaluation Script
========================
Evaluates trained YOLOv8 model and prints detailed metrics.

Usage:
    python evaluate.py --weights ../app/model/weights/ppe_best.pt
"""
import sys
import os

# Add backend/ to path so app.model.detector resolves correctly
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
import argparse
from pathlib import Path

import cv2
import numpy as np
from ultralytics import YOLO


CLASS_NAMES = {
    0: "helmet",
    1: "no_helmet",
    2: "vest",
    3: "no_vest",
    4: "person",
}

# Red for violations, green for compliant
CLASS_COLORS = {
    0: (0, 255, 0),    # helmet — green
    1: (0, 0, 255),    # no_helmet — red
    2: (0, 255, 128),  # vest — green
    3: (0, 0, 255),    # no_vest — red
    4: (255, 165, 0),  # person — orange
}


def evaluate(weights_path: str, data_yaml: str = "dataset.yaml"):
    """
    Runs validation on the test split and prints all metrics.
    """
    print(f"Loading model from {weights_path}...")
    model = YOLO(weights_path)

    print("Running validation...")
    metrics = model.val(
        data=data_yaml,
        split="test",
        plots=True,
        save_json=True,
    )

    print("\n" + "="*50)
    print("EVALUATION RESULTS")
    print("="*50)
    print(f"mAP50:       {metrics.box.map50:.4f}")
    print(f"mAP50-95:    {metrics.box.map:.4f}")
    print(f"Precision:   {metrics.box.mp:.4f}")
    print(f"Recall:      {metrics.box.mr:.4f}")
    print("\nPer-class metrics:")
    for i, name in CLASS_NAMES.items():
        if i < len(metrics.box.ap_class_index):
            print(f"  {name:<12}: AP50 = {metrics.box.ap50[i]:.4f}")

    return metrics


def test_single_image(weights_path: str, image_path: str, conf: float = 0.5):
    """
    Runs inference on a single image and displays results with bounding boxes.
    """
    model = YOLO(weights_path)
    results = model(image_path, conf=conf)[0]

    img = cv2.imread(image_path)

    for box in results.boxes:
        x1, y1, x2, y2 = map(int, box.xyxy[0])
        cls = int(box.cls[0])
        conf = float(box.conf[0])
        label = f"{CLASS_NAMES.get(cls, 'unknown')} {conf:.2f}"
        color = CLASS_COLORS.get(cls, (255, 255, 255))

        cv2.rectangle(img, (x1, y1), (x2, y2), color, 2)
        cv2.putText(img, label, (x1, y1 - 10),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.6, color, 2)

    output_path = "test_output.jpg"
    cv2.imwrite(output_path, img)
    print(f"Output saved to {output_path}")

    violations = [b for b in results.boxes if int(b.cls[0]) in [1, 3]]
    print(f"\nDetections: {len(results.boxes)}")
    print(f"Violations: {len(violations)}")
    print(f"Status: {'UNSAFE' if violations else 'SAFE'}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--weights", default="../app/model/weights/ppe_best.pt")
    parser.add_argument("--data", default="dataset.yaml")
    parser.add_argument("--image", default=None, help="Path to test image")
    parser.add_argument("--conf", type=float, default=0.5)
    args = parser.parse_args()

    if args.image:
        test_single_image(args.weights, args.image, args.conf)
    else:
        evaluate(args.weights, args.data)