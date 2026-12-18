import 'package:excuse_judge/features/tribunal/data/repositories/mock_verdict_repository.dart';
import 'package:excuse_judge/features/tribunal/domain/entities/verdict.dart';
import 'package:excuse_judge/features/tribunal/domain/repositories/verdict_repository.dart';
import 'package:excuse_judge/features/tribunal/domain/usecases/judge_excuse_usecase.dart';
import 'package:excuse_judge/features/tribunal/presentation/controllers/tribunal_controller.dart';
import 'package:excuse_judge/features/tribunal/presentation/pages/tribunal_page.dart';
import 'package:excuse_judge/features/tribunal/presentation/pages/verdict_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeVerdictRepository implements VerdictRepository {
  String? capturedAccusation;
  String? capturedExcuse;

  @override
  Future<Verdict> judge({
    required String accusation,
    required String excuse,
  }) async {
    capturedAccusation = accusation;
    capturedExcuse = excuse;
    return const Verdict(
      credibility: 90.0,
      creativity: 80.0,
      excuseLevel: 10.0,
      verdict: 'ABSOLVIDO',
      justification: 'Justificativa injetada via caso de uso.',
      punishment: 'Liberado sem ressalvas.',
    );
  }
}

void main() {
  group('TribunalPage', () {
    TribunalController createController(VerdictRepository repository) {
      return TribunalController(
        judgeExcuseUseCase: JudgeExcuseUseCase(repository: repository),
      );
    }

    testWidgets(
      'exibe mensagem de validação visual ao tentar julgar sem preencher os campos',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: TribunalPage(
              controller: createController(const MockVerdictRepository()),
            ),
          ),
        );

        final judgeButton = find.widgetWithText(ElevatedButton, 'JULGAR CASO');
        expect(judgeButton, findsOneWidget);

        await tester.ensureVisible(judgeButton);
        await tester.tap(judgeButton);
        await tester.pump();

        expect(
          find.text('Informe a acusação antes de continuar.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'executa fluxo completo de julgamento e retorno com campos limpos ao acionar novo julgamento',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: TribunalPage(
              controller: createController(const MockVerdictRepository()),
            ),
          ),
        );

        final textFields = find.byType(TextField);
        expect(textFields, findsNWidgets(2));

        await tester.enterText(textFields.at(0), 'Chegou 30 minutos atrasado');
        await tester.enterText(
          textFields.at(1),
          'Havia uma manada de capivaras na pista',
        );
        await tester.pump();

        final judgeButton = find.widgetWithText(ElevatedButton, 'JULGAR CASO');
        await tester.ensureVisible(judgeButton);
        await tester.tap(judgeButton);

        await tester.pump();
        expect(find.text('O tribunal está julgando...'), findsOneWidget);

        await tester.pumpAndSettle();

        expect(find.byType(VerdictPage), findsOneWidget);
        expect(find.text('Resultado do Julgamento'), findsOneWidget);

        final newTrialButton = find.text('NOVO JULGAMENTO');
        expect(newTrialButton, findsOneWidget);

        await tester.ensureVisible(newTrialButton);
        await tester.tap(newTrialButton);
        await tester.pumpAndSettle();

        expect(find.byType(TribunalPage), findsOneWidget);
        expect(find.byType(VerdictPage), findsNothing);

        final accusationField = tester.widget<TextField>(textFields.at(0));
        expect(accusationField.controller?.text, isEmpty);

        final excuseField = tester.widget<TextField>(textFields.at(1));
        expect(excuseField.controller?.text, isEmpty);
      },
    );

    testWidgets('utiliza o JudgeExcuseUseCase injetado ao julgar', (
      tester,
    ) async {
      final fakeRepository = _FakeVerdictRepository();
      final useCase = JudgeExcuseUseCase(repository: fakeRepository);

      await tester.pumpWidget(
        MaterialApp(
          home: TribunalPage(
            controller: TribunalController(judgeExcuseUseCase: useCase),
          ),
        ),
      );

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'Faltou à reunião');
      await tester.enterText(textFields.at(1), 'Fiquei preso no elevador');
      await tester.pump();

      final judgeButton = find.widgetWithText(ElevatedButton, 'JULGAR CASO');
      await tester.ensureVisible(judgeButton);
      await tester.tap(judgeButton);
      await tester.pumpAndSettle();

      expect(fakeRepository.capturedAccusation, 'Faltou à reunião');
      expect(fakeRepository.capturedExcuse, 'Fiquei preso no elevador');
      expect(find.byType(VerdictPage), findsOneWidget);
      expect(find.text('ABSOLVIDO'), findsOneWidget);
      expect(
        find.text('Justificativa injetada via caso de uso.'),
        findsOneWidget,
      );
    });
  });
}
