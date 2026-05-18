import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class CameraFailure extends Failure {
  const CameraFailure(super.message);
}

class ModelNotLoadedFailure extends Failure {
  const ModelNotLoadedFailure()
      : super('Detection model is not loaded. Check server status.');
}

class InvalidImageFailure extends Failure {
  const InvalidImageFailure(super.message);
}