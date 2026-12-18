import '../../domain/entities/verdict.dart';
import '../../domain/repositories/verdict_repository.dart';
import '../datasources/mock_verdict_datasource.dart';
import '../datasources/verdict_datasource.dart';

export '../datasources/mock_verdict_datasource.dart' show MockVerdictScenario;

class MockVerdictRepository implements VerdictRepository {
  final MockVerdictScenario defaultScenario;
  final VerdictDatasource? datasource;

  const MockVerdictRepository({
    this.defaultScenario = MockVerdictScenario.culpado,
  }) : datasource = null;

  const MockVerdictRepository.withDatasource({
    this.defaultScenario = MockVerdictScenario.culpado,
    required this.datasource,
  });

  @override
  Future<Verdict> judge({
    required String accusation,
    required String excuse,
  }) async {
    final selectedDatasource =
        datasource ?? MockVerdictDatasource(defaultScenario: defaultScenario);
    final model = await selectedDatasource.judge(
      accusation: accusation,
      excuse: excuse,
    );
    return model.toEntity();
  }
}
