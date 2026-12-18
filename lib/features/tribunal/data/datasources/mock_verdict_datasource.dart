import '../models/verdict_model.dart';
import 'verdict_datasource.dart';

enum MockVerdictScenario { absolvido, culpado, parcialmenteCulpado }

class MockVerdictDatasource implements VerdictDatasource {
  final MockVerdictScenario defaultScenario;

  const MockVerdictDatasource({
    this.defaultScenario = MockVerdictScenario.culpado,
  });

  static const _absolvidoVerdict = VerdictModel(
    credibility: 92.0,
    creativity: 65.0,
    excuseLevel: 12.0,
    verdict: 'ABSOLVIDO',
    justification: 'A justificativa apresentada é sólida, plausível e resiste à análise do tribunal.',
    punishment:
        'Você foi absolvido de todas as acusações. O caso foi arquivado.',
  );

  static const _culpadoVerdict = VerdictModel(
    credibility: 42.5,
    creativity: 71.8,
    excuseLevel: 88.3,
    verdict: 'CULPADO',
    justification:
        'A justificativa apresenta alguns elementos plausíveis, '
        'mas possui sinais claros de desculpa.',
    punishment: 'Você foi condenado a cumprir sua próxima tarefa sem reclamar.',
  );

  static const _parcialmenteCulpadoVerdict = VerdictModel(
    credibility: 65.0,
    creativity: 58.0,
    excuseLevel: 50.0,
    verdict: 'PARCIALMENTE CULPADO',
    justification: 'Há fundamentos legítimos em sua narrativa, mas o tribunal detectou exageros e omissões parciais.',
    punishment: 'Sentença atenuada: cumprir a tarefa com direito a apenas uma reclamação formal.',
  );

  @override
  Future<VerdictModel> judge({
    required String accusation,
    required String excuse,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    return switch (defaultScenario) {
      MockVerdictScenario.absolvido => _absolvidoVerdict,
      MockVerdictScenario.culpado => _culpadoVerdict,
      MockVerdictScenario.parcialmenteCulpado => _parcialmenteCulpadoVerdict,
    };
  }
}
