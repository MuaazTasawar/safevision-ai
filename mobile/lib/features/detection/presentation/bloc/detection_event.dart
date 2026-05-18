import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class DetectionEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class DetectImageEvent extends DetectionEvent {
  final File imageFile;
  final double confidence;

  DetectImageEvent({required this.imageFile, this.confidence = 0.5});

  @override
  List<Object> get props => [imageFile, confidence];
}

class DetectFrameEvent extends DetectionEvent {
  final String base64Frame;
  final int width;
  final int height;
  final double confidence;

  DetectFrameEvent({
    required this.base64Frame,
    required this.width,
    required this.height,
    this.confidence = 0.5,
  });

  @override
  List<Object> get props => [base64Frame, width, height];
}

class ClearDetectionEvent extends DetectionEvent {}