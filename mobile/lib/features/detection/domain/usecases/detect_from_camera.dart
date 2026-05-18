import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/detection.dart';
import '../repositories/detection_repository.dart';

class DetectFromCamera extends UseCase<DetectionResult, DetectFromCameraParams> {
  final DetectionRepository repository;
  DetectFromCamera(this.repository);

  @override
  Future<Either<Failure, DetectionResult>> call(DetectFromCameraParams params) {
    return repository.detectFromFrame(
      params.base64Frame,
      width: params.width,
      height: params.height,
      confidence: params.confidence,
    );
  }
}

class DetectFromCameraParams extends Equatable {
  final String base64Frame;
  final int width;
  final int height;
  final double confidence;

  const DetectFromCameraParams({
    required this.base64Frame,
    required this.width,
    required this.height,
    this.confidence = 0.5,
  });

  @override
  List<Object> get props => [base64Frame, width, height];
}