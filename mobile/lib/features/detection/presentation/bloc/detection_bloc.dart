import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/detect_from_camera.dart';
import '../../domain/usecases/detect_from_image.dart';
import 'detection_event.dart';
import 'detection_state.dart';

class DetectionBloc extends Bloc<DetectionEvent, DetectionState> {
  final DetectFromImage detectFromImage;
  final DetectFromCamera detectFromCamera;

  DetectionBloc({
    required this.detectFromImage,
    required this.detectFromCamera,
  }) : super(DetectionInitial()) {
    on<DetectImageEvent>(_onDetectImage);
    on<DetectFrameEvent>(_onDetectFrame);
    on<ClearDetectionEvent>(_onClear);
  }

  Future<void> _onDetectImage(
    DetectImageEvent event,
    Emitter<DetectionState> emit,
  ) async {
    emit(DetectionLoading());

    final result = await detectFromImage(
      DetectFromImageParams(
        imageFile: event.imageFile,
        confidence: event.confidence,
      ),
    );

    result.fold(
      (failure) => emit(DetectionFailure(failure.message)),
      (detection) => emit(DetectionSuccess(detection)),
    );
  }

  Future<void> _onDetectFrame(
    DetectFrameEvent event,
    Emitter<DetectionState> emit,
  ) async {
    // Don't emit loading for frames — it would flicker the UI
    final result = await detectFromCamera(
      DetectFromCameraParams(
        base64Frame: event.base64Frame,
        width: event.width,
        height: event.height,
        confidence: event.confidence,
      ),
    );

    result.fold(
      (failure) => emit(DetectionFailure(failure.message)),
      (detection) => emit(DetectionSuccess(detection)),
    );
  }

  void _onClear(
    ClearDetectionEvent event,
    Emitter<DetectionState> emit,
  ) {
    emit(DetectionInitial());
  }
}