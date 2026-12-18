import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/verdict_model.dart';
import 'verdict_datasource.dart';

class HttpVerdictDatasource implements VerdictDatasource {
  final Uri _judgeUri;
  final http.Client client;
  final Duration timeout;

  HttpVerdictDatasource({
    required String baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 30),
  }) : _judgeUri = _buildJudgeUri(baseUrl),
       client = client ?? http.Client();

  static Uri _buildJudgeUri(String baseUrl) {
    final normalized = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (normalized.isEmpty) {
      throw ArgumentError.value(
        baseUrl,
        'baseUrl',
        'A URL base não pode ser vazia.',
      );
    }
    return Uri.parse('$normalized/judge');
  }

  @override
  Future<VerdictModel> judge({
    required String accusation,
    required String excuse,
  }) async {
    final http.Response response;
    try {
      response = await client
          .post(
            _judgeUri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'accusation': accusation, 'excuse': excuse}),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw Exception(
        'O tribunal demorou demais para responder. Tente novamente.',
      );
    } on http.ClientException {
      throw Exception(
        'Não foi possível conectar ao tribunal. Verifique sua conexão.',
      );
    }

    if (response.statusCode != 200) {
      throw _mapHttpError(response.statusCode);
    }

    final String responseBody;
    try {
      responseBody = utf8.decode(response.bodyBytes);
    } on FormatException {
      throw const FormatException(
        'Resposta com codificação inválida do servidor.',
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(responseBody);
    } on FormatException {
      throw const FormatException(
        'Resposta JSON inválida recebida do servidor.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Formato de resposta inesperado do servidor.',
      );
    }

    return VerdictModel.fromJson(decoded);
  }

  Exception _mapHttpError(int statusCode) {
    if (statusCode == 429) {
      return Exception(
        'O tribunal está sobrecarregado no momento. Tente novamente em instantes.',
      );
    }
    if (statusCode >= 500) {
      return Exception(
        'O tribunal está indisponível no momento (erro $statusCode).',
      );
    }
    return Exception('Não foi possível julgar o caso (erro HTTP $statusCode).');
  }
}
