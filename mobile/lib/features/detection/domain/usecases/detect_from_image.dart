import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/detection.dart';
import '../repositories/detection_repository.dart';

class DetectFromImage extends UseCase<DetectionResult, DetectFromImageParams> {
  final DetectionRepository repository;
  DetectFromImage(this.repository);

  @override
  Future<Either<Failure, DetectionResult>> call(DetectFromImageParams params) {
    return repository.detectFromImage(
      params.imageFile,
      confidence: params.confidence,
    );
  }
}

class DetectFromImageParams extends Equatable {
  final File imageFile;
  final double confidence;

  const DetectFromImageParams({
    required this.imageFile,
    this.confidence = 0.5,
  });

  @override
  List<Object> get props => [imageFile, confidence];
}