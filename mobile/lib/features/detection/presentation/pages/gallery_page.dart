import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/detection_bloc.dart';
import '../bloc/detection_event.dart';
import '../bloc/detection_state.dart';
import '../widgets/bounding_box_painter.dart';
import '../widgets/detection_card.dart';
import '../widgets/safety_status_banner.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _selectedImage = File(picked.path));

    if (mounted) {
      context.read<DetectionBloc>().add(
        DetectImageEvent(imageFile: File(picked.path)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Image Analysis',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<DetectionBloc>().add(ClearDetectionEvent());
              setState(() => _selectedImage = null);
            },
          ),
        ],
      ),
      body: BlocBuilder<DetectionBloc, DetectionState>(
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 300,
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primary.withAlpha(77), // 0.3 * 255
                      ),
                    ),
                    child: _buildImagePreview(state),
                  ),
                ),

                if (state is DetectionSuccess)
                  SafetyStatusBanner(result: state.result),

                if (state is DetectionLoading)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),

                if (state is DetectionFailure)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.violation.withAlpha(26), // 0.1 * 255
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.violation.withAlpha(77), // 0.3 * 255
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: AppColors.violation),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              state.message,
                              style: const TextStyle(color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (state is DetectionSuccess) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'DETECTIONS',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  ...state.result.detections.map(
                    (d) => DetectionCard(detection: d),
                  ),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickImage,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.photo_library, color: Colors.white),
        label: const Text('Pick Image', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildImagePreview(DetectionState state) {
    if (_selectedImage == null) {
      return const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined,
              size: 48, color: AppColors.textSecondary),
          SizedBox(height: 12),
          Text('Tap to select an image',
              style: TextStyle(color: AppColors.textSecondary)),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(_selectedImage!, fit: BoxFit.cover),
              if (state is DetectionSuccess)
                CustomPaint(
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
            ],
          ),
        );
      },
    );
  }
}