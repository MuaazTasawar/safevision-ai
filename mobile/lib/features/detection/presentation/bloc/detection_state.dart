import 'package:equatable/equatable.dart';
import '../../domain/entities/detection.dart';

abstract class DetectionState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DetectionInitial extends DetectionState {}

class DetectionLoading extends DetectionState {}

class DetectionSuccess extends DetectionState {
  final DetectionResult result;
  DetectionSuccess(this.result);

  @override
  List<Object> get props => [result];
}

class DetectionFailure extends DetectionState {
  final String message;
  DetectionFailure(this.message);

  @override
  List<Object> get props => [message];
}