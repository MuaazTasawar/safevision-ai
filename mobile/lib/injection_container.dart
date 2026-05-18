import 'package:get_it/get_it.dart';

import 'core/network/dio_client.dart';
import 'features/detection/data/datasources/detection_remote_datasource.dart';
import 'features/detection/data/repositories/detection_repository_impl.dart';
import 'features/detection/domain/repositories/detection_repository.dart';
import 'features/detection/domain/usecases/detect_from_camera.dart';
import 'features/detection/domain/usecases/detect_from_image.dart';
import 'features/detection/presentation/bloc/detection_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ── BLoC ──────────────────────────────────────────────────────────────────
  sl.registerFactory(
    () => DetectionBloc(
      detectFromImage: sl(),
      detectFromCamera: sl(),
    ),
  );

  // ── Use cases ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => DetectFromImage(sl()));
  sl.registerLazySingleton(() => DetectFromCamera(sl()));

  // ── Repository ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<DetectionRepository>(
    () => DetectionRepositoryImpl(sl()),
  );

  // ── Data sources ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<DetectionRemoteDataSource>(
    () => DetectionRemoteDataSourceImpl(sl()),
  );

  // ── Network ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => DioClient());
}