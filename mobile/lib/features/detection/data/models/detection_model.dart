import '../../domain/entities/detection.dart';

/// Data layer models — extend domain entities with JSON serialization.

class BoundingBoxModel extends BoundingBox {
  const BoundingBoxModel({
    required super.x1,
    required super.y1,
    required super.x2,
    required super.y2,
    required super.width,
    required super.height,
    required super.centerX,
    required super.centerY,
  });

  factory BoundingBoxModel.fromJson(Map<String, dynamic> json) {
    return BoundingBoxModel(
      x1: (json['x1'] as num).toDouble(),
      y1: (json['y1'] as num).toDouble(),
      x2: (json['x2'] as num).toDouble(),
      y2: (json['y2'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      centerX: (json['center_x'] as num).toDouble(),
      centerY: (json['center_y'] as num).toDouble(),
    );
  }
}

class DetectionModel extends DetectionEntity {
  const DetectionModel({
    required super.classId,
    required super.className,
    required super.confidence,
    required super.boundingBox,
    required super.isViolation,
    required super.color,
  });

  factory DetectionModel.fromJson(Map<String, dynamic> json) {
    return DetectionModel(
      classId: json['class_id'] as int,
      className: json['class_name'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      boundingBox: BoundingBoxModel.fromJson(
        json['bounding_box'] as Map<String, dynamic>,
      ),
      isViolation: json['is_violation'] as bool,
      color: json['color'] as String,
    );
  }
}

class DetectionResultModel extends DetectionResult {
  const DetectionResultModel({
    required super.detections,
    required super.totalDetections,
    required super.violations,
    required super.isSafe,
    required super.safetyScore,
    required super.imageWidth,
    required super.imageHeight,
    required super.inferenceTimeMs,
    required super.modelVersion,
  });

  factory DetectionResultModel.fromJson(Map<String, dynamic> json) {
    return DetectionResultModel(
      detections: (json['detections'] as List)
          .map((d) => DetectionModel.fromJson(d as Map<String, dynamic>))
          .toList(),
      totalDetections: json['total_detections'] as int,
      violations: json['violations'] as int,
      isSafe: json['is_safe'] as bool,
      safetyScore: (json['safety_score'] as num).toDouble(),
      imageWidth: json['image_width'] as int,
      imageHeight: json['image_height'] as int,
      inferenceTimeMs: (json['inference_time_ms'] as num).toDouble(),
      modelVersion: json['model_version'] as String,
    );
  }
}