import 'package:get_it/get_it.dart';

import '../../features/tribunal/data/datasources/http_verdict_datasource.dart';
import '../../features/tribunal/data/datasources/mock_verdict_datasource.dart';
import '../../features/tribunal/data/datasources/verdict_datasource.dart';
import '../../features/tribunal/data/repositories/http_verdict_repository.dart';
import '../../features/tribunal/data/repositories/mock_verdict_repository.dart';
import '../../features/tribunal/domain/repositories/verdict_repository.dart';
import '../../features/tribunal/domain/usecases/judge_excuse_usecase.dart';
import '../../features/tribunal/presentation/controllers/tribunal_controller.dart';

final getIt = GetIt.instance;

void configureDependencies({required String backendUrl}) {
  if (getIt.isRegistered<TribunalController>() ||
      getIt.isRegistered<JudgeExcuseUseCase>() ||
      getIt.isRegistered<VerdictRepository>() ||
      getIt.isRegistered<VerdictDatasource>()) {
    return;
  }

  final VerdictDatasource datasource;
  if (backendUrl.trim().isEmpty) {
    datasource = const MockVerdictDatasource();
  } else {
    datasource = HttpVerdictDatasource(baseUrl: backendUrl);
  }

  getIt.registerSingleton<VerdictDatasource>(datasource);

  final VerdictRepository repository;
  if (backendUrl.trim().isEmpty) {
    repository = MockVerdictRepository.withDatasource(datasource: datasource);
  } else {
    repository = HttpVerdictRepository.withDatasource(datasource: datasource);
  }

  getIt.registerSingleton<VerdictRepository>(repository);
  getIt.registerSingleton<JudgeExcuseUseCase>(
    JudgeExcuseUseCase(repository: repository),
  );
  getIt.registerFactory<TribunalController>(
    () => TribunalController(judgeExcuseUseCase: getIt<JudgeExcuseUseCase>()),
  );
}
