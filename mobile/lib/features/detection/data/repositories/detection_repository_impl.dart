import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/detection.dart';
import '../../domain/repositories/detection_repository.dart';
import '../datasources/detection_remote_datasource.dart';

class DetectionRepositoryImpl implements DetectionRepository {
  final DetectionRemoteDataSource remoteDataSource;

  DetectionRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, DetectionResult>> detectFromImage(
    File imageFile, {
    double confidence = 0.5,
  }) async {
    try {
      final result = await remoteDataSource.detectFromImage(imageFile, confidence);
      return Right(result);
    } on ServerException catch (e) {
      if (e.statusCode == 503) {
        return const Left(ModelNotLoadedFailure());
      }
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, DetectionResult>> detectFromFrame(
    String base64Frame, {
    required int width,
    required int height,
    double confidence = 0.5,
  }) async {
    try {
      final result = await remoteDataSource.detectFromFrame(
        base64Frame, width, height, confidence,
      );
      return Right(result);
    } on ServerException catch (e) {
      if (e.statusCode == 503) {
        return const Left(ModelNotLoadedFailure());
      }
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}