import 'dart:async';
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/api_constants.dart';
import '../bloc/detection_bloc.dart';
import '../bloc/detection_event.dart';
import '../bloc/detection_state.dart';
import '../widgets/bounding_box_painter.dart';
import '../widgets/safety_status_banner.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  bool _isProcessing = false;
  bool _isStreaming = false;
  Timer? _frameTimer;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _controller = CameraController(
      cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _controller!.initialize();
    if (mounted) setState(() {});
  }

  void _startStreaming() {
    setState(() => _isStreaming = true);
    _frameTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _captureAndDetect(),
    );
  }

  void _stopStreaming() {
    _frameTimer?.cancel();
    setState(() => _isStreaming = false);
    context.read<DetectionBloc>().add(ClearDetectionEvent());
  }

  Future<void> _captureAndDetect() async {
    if (_isProcessing ||
        _controller == null ||
        !_controller!.value.isInitialized) return;

    _isProcessing = true;

    try {
      final XFile file = await _controller!.takePicture();
      final bytes = await file.readAsBytes();
      final base64Frame = base64Encode(bytes);

      if (mounted) {
        context.read<DetectionBloc>().add(
          DetectFrameEvent(
            base64Frame: base64Frame,
            width: _controller!.value.previewSize?.width.toInt() ?? 640,
            height: _controller!.value.previewSize?.height.toInt() ?? 480,
            confidence: ApiConstants.defaultConfidence,
          ),
        );
      }
    } catch (e) {
      debugPrint('Frame capture error: $e');
    } finally {
      _isProcessing = false;
    }
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Live Detection',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocBuilder<DetectionBloc, DetectionState>(
        builder: (context, state) {
          return Stack(
            children: [
              if (_controller != null && _controller!.value.isInitialized)
                Positioned.fill(child: CameraPreview(_controller!))
              else
                const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),

              if (state is DetectionSuccess)
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) => CustomPaint(
                      painter: BoundingBoxPainter(
                        detections: state.result.detections,
                        imageSize: Size(
                          state.result.imageWidth.toDouble(),
                          state.result.imageHeight.toDouble(),
                        ),
                        displaySize: Size(
                          constraints.maxWidth,
                          constraints.maxHeight,
                        ),
                      ),
                    ),
                  ),
                ),

              if (state is DetectionSuccess)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafetyStatusBanner(result: state.result),
                ),

              if (state is DetectionSuccess)
                Positioned(
                  top: 8,
                  right: 16,
                  child: Chip(
                    backgroundColor: Colors.black54,
                    label: Text(
                      '${state.result.inferenceTimeMs.toStringAsFixed(0)}ms',
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ),

              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _isStreaming ? _stopStreaming : _startStreaming,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isStreaming
                            ? AppColors.violation
                            : AppColors.safe,
                        boxShadow: [
                          BoxShadow(
                            color: (_isStreaming
                                    ? AppColors.violation
                                    : AppColors.safe)
                                .withAlpha(102), // 0.4 * 255 = 102
                            blurRadius: 20,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isStreaming ? Icons.stop : Icons.play_arrow,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}