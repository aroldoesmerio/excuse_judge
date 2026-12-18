import 'package:excuse_judge/core/di/injection_container.dart';
import 'package:excuse_judge/features/tribunal/data/datasources/verdict_datasource.dart';
import 'package:excuse_judge/features/tribunal/data/datasources/http_verdict_datasource.dart';
import 'package:excuse_judge/features/tribunal/data/datasources/mock_verdict_datasource.dart';
import 'package:excuse_judge/features/tribunal/data/repositories/http_verdict_repository.dart';
import 'package:excuse_judge/features/tribunal/data/repositories/mock_verdict_repository.dart';
import 'package:excuse_judge/features/tribunal/domain/repositories/verdict_repository.dart';
import 'package:excuse_judge/features/tribunal/domain/usecases/judge_excuse_usecase.dart';
import 'package:excuse_judge/features/tribunal/presentation/controllers/tribunal_controller.dart';
import 'package:excuse_judge/features/tribunal/presentation/pages/tribunal_page.dart';
import 'package:excuse_judge/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Composição e DI', () {
    tearDown(() async {
      await getIt.reset();
    });

    test(
      'configura datasource, repository, usecase e controller no modo mock',
      () {
        configureDependencies(backendUrl: '');

        expect(getIt<VerdictDatasource>(), isA<MockVerdictDatasource>());
        expect(getIt<VerdictRepository>(), isA<MockVerdictRepository>());
        expect(getIt<JudgeExcuseUseCase>(), isA<JudgeExcuseUseCase>());
        expect(getIt<TribunalController>(), isA<TribunalController>());
      },
    );

    test(
      'configura HTTP datasource e repository quando backendUrl é informada',
      () {
        configureDependencies(backendUrl: 'http://localhost:8787');

        expect(getIt<VerdictDatasource>(), isA<HttpVerdictDatasource>());
        expect(getIt<VerdictRepository>(), isA<HttpVerdictRepository>());
      },
    );

    testWidgets('ExcuseJudgeApp resolve o TribunalController pelo GetIt', (
      tester,
    ) async {
      configureDependencies(backendUrl: '');
      await tester.pumpWidget(const ExcuseJudgeApp());

      final page = tester.widget<TribunalPage>(find.byType(TribunalPage));
      expect(page.controller, isA<TribunalController>());
    });
  });
}
