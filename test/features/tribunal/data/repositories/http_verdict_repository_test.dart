import 'dart:convert';

import 'package:excuse_judge/features/tribunal/data/repositories/http_verdict_repository.dart';
import 'package:excuse_judge/features/tribunal/domain/entities/verdict.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('HttpVerdictRepository', () {
    test('lança ArgumentError quando baseUrl for vazia ou apenas espaços', () {
      expect(() => HttpVerdictRepository(baseUrl: ''), throwsArgumentError);
      expect(() => HttpVerdictRepository(baseUrl: '   '), throwsArgumentError);
    });

    test('envia POST /judge com JSON correto e decodifica Verdict em UTF-8', () async {
      late http.Request capturedRequest;

      final mockClient = MockClient((request) async {
        capturedRequest = request;
        final payload = utf8.encode(
          jsonEncode({
            'credibility': 42.5,
            'creativity': 71.8,
            'excuseLevel': 88.3,
            'verdict': 'CULPADO',
            'justification': 'Justificativa sólida com acentuação.',
            'punishment': 'Você foi condenado a revisar sua desculpa.',
          }),
        );
        // Sem charset no header para garantir decodificação explícita em UTF-8.
        return http.Response.bytes(
          payload,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpVerdictRepository(
        baseUrl: 'http://localhost:8787/',
        client: mockClient,
      );

      final result = await repository.judge(
        accusation: 'Chegou atrasado',
        excuse: 'O gato desligou o despertador',
      );

      expect(capturedRequest.method, 'POST');
      expect(capturedRequest.url.toString(), 'http://localhost:8787/judge');
      expect(capturedRequest.headers['Content-Type'], startsWith('application/json'));
      expect(
        jsonDecode(capturedRequest.body),
        {
          'accusation': 'Chegou atrasado',
          'excuse': 'O gato desligou o despertador',
        },
      );

      expect(result, isA<Verdict>());
      expect(result.credibility, 42.5);
      expect(result.creativity, 71.8);
      expect(result.excuseLevel, 88.3);
      expect(result.verdict, 'CULPADO');
      expect(result.justification, 'Justificativa sólida com acentuação.');
      expect(result.punishment, 'Você foi condenado a revisar sua desculpa.');
    });

    test('lança Exception para status HTTP 400, 429 e 502', () async {
      for (final statusCode in [400, 429, 502]) {
        final mockClient = MockClient(
          (_) async => http.Response(jsonEncode({'error': 'Erro'}), statusCode),
        );
        final repository = HttpVerdictRepository(
          baseUrl: 'http://localhost:8787',
          client: mockClient,
        );

        await expectLater(
          () => repository.judge(accusation: 'Acusação', excuse: 'Desculpa'),
          throwsA(isA<Exception>()),
          reason: 'Status $statusCode deve lançar Exception',
        );
      }
    });

    test('lança FormatException quando corpo não é JSON válido', () async {
      final mockClient = MockClient((_) async => http.Response('nao-e-json', 200));
      final repository = HttpVerdictRepository(
        baseUrl: 'http://localhost:8787',
        client: mockClient,
      );

      await expectLater(
        () => repository.judge(accusation: 'Acusação', excuse: 'Desculpa'),
        throwsA(isA<FormatException>()),
      );
    });

    test('lança FormatException quando JSON não é um objeto', () async {
      final mockClient = MockClient((_) async => http.Response('[]', 200));
      final repository = HttpVerdictRepository(
        baseUrl: 'http://localhost:8787',
        client: mockClient,
      );

      await expectLater(
        () => repository.judge(accusation: 'Acusação', excuse: 'Desculpa'),
        throwsA(isA<FormatException>()),
      );
    });

    test('lança FormatException quando JSON viola contrato de VerdictModel', () async {
      final mockClient = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'credibility': 150.0,
            'creativity': 50.0,
            'excuseLevel': 50.0,
            'verdict': 'CULPADO',
            'justification': 'Ok',
            'punishment': 'Ok',
          }),
          200,
        ),
      );
      final repository = HttpVerdictRepository(
        baseUrl: 'http://localhost:8787',
        client: mockClient,
      );

      await expectLater(
        () => repository.judge(accusation: 'Acusação', excuse: 'Desculpa'),
        throwsA(isA<FormatException>()),
      );
    });

    test('lança Exception quando requisição excede o timeout', () async {
      final mockClient = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 80));
        return http.Response('{}', 200);
      });
      final repository = HttpVerdictRepository(
        baseUrl: 'http://localhost:8787',
        client: mockClient,
        timeout: const Duration(milliseconds: 10),
      );

      await expectLater(
        () => repository.judge(accusation: 'Acusação', excuse: 'Desculpa'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'mensagem',
            contains('demorou demais'),
          ),
        ),
      );
    });

    test('lança Exception quando ocorre falha de conexão (ClientException)', () async {
      final mockClient = MockClient((_) {
        throw http.ClientException('Connection refused');
      });
      final repository = HttpVerdictRepository(
        baseUrl: 'http://localhost:8787',
        client: mockClient,
      );

      await expectLater(
        () => repository.judge(accusation: 'Acusação', excuse: 'Desculpa'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'mensagem',
            contains('conectar'),
          ),
        ),
      );
    });
  });
}
