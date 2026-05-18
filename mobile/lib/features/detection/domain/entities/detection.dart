import 'package:equatable/equatable.dart';

/// Pure domain entity — no JSON, no Flutter imports.
/// This is what the business logic cares about.

class BoundingBox extends Equatable {
  final double x1, y1, x2, y2;
  final double width, height;
  final double centerX, centerY;

  const BoundingBox({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.width,
    required this.height,
    required this.centerX,
    required this.centerY,
  });

  @override
  List<Object> get props => [x1, y1, x2, y2];
}

class DetectionEntity extends Equatable {
  final int classId;
  final String className;
  final double confidence;
  final BoundingBox boundingBox;
  final bool isViolation;
  final String color;

  const DetectionEntity({
    required this.classId,
    required this.className,
    required this.confidence,
    required this.boundingBox,
    required this.isViolation,
    required this.color,
  });

  @override
  List<Object> get props => [classId, className, confidence, isViolation];
}

class DetectionResult extends Equatable {
  final List<DetectionEntity> detections;
  final int totalDetections;
  final int violations;
  final bool isSafe;
  final double safetyScore;
  final int imageWidth;
  final int imageHeight;
  final double inferenceTimeMs;
  final String modelVersion;

  const DetectionResult({
    required this.detections,
    required this.totalDetections,
    required this.violations,
    required this.isSafe,
    required this.safetyScore,
    required this.imageWidth,
    required this.imageHeight,
    required this.inferenceTimeMs,
    required this.modelVersion,
  });

  @override
  List<Object> get props => [totalDetections, violations, isSafe, safetyScore];
}