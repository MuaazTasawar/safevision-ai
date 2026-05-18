import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/detection.dart';

abstract class DetectionRepository {
  /// Runs PPE detection on a picked image file.
  Future<Either<Failure, DetectionResult>> detectFromImage(
    File imageFile, {
    double confidence,
  });

  /// Runs PPE detection on a raw camera frame (bytes).
  Future<Either<Failure, DetectionResult>> detectFromFrame(
    String base64Frame, {
    required int width,
    required int height,
    double confidence,
  });
}