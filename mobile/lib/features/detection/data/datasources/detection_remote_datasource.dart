import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/detection_model.dart';

abstract class DetectionRemoteDataSource {
  Future<DetectionResultModel> detectFromImage(File image, double confidence);
  Future<DetectionResultModel> detectFromFrame(
    String base64Frame,
    int width,
    int height,
    double confidence,
  );
}

class DetectionRemoteDataSourceImpl implements DetectionRemoteDataSource {
  final DioClient client;
  DetectionRemoteDataSourceImpl(this.client);

  @override
  Future<DetectionResultModel> detectFromImage(
    File image,
    double confidence,
  ) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          image.path,
          filename: image.path.split('/').last,
        ),
      });

      final response = await client.dio.post(
        ApiConstants.detectImage,
        data: formData,
        queryParameters: {'confidence': confidence},
        options: Options(contentType: 'multipart/form-data'),
      );

      return DetectionResultModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['detail'] ?? 'Detection failed',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<DetectionResultModel> detectFromFrame(
    String base64Frame,
    int width,
    int height,
    double confidence,
  ) async {
    try {
      final response = await client.dio.post(
        ApiConstants.detectFrame,
        data: {
          'frame': base64Frame,
          'width': width,
          'height': height,
          'confidence_threshold': confidence,
        },
      );

      return DetectionResultModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['detail'] ?? 'Frame detection failed',
        statusCode: e.response?.statusCode,
      );
    }
  }
}