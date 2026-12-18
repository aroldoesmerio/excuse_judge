import 'package:http/http.dart' as http;

import '../../domain/entities/verdict.dart';
import '../../domain/repositories/verdict_repository.dart';
import '../datasources/http_verdict_datasource.dart';
import '../datasources/verdict_datasource.dart';

class HttpVerdictRepository implements VerdictRepository {
  final VerdictDatasource datasource;

  HttpVerdictRepository({
    required String baseUrl,
    http.Client? client,
    Duration timeout = const Duration(seconds: 30),
  }) : datasource = HttpVerdictDatasource(
         baseUrl: baseUrl,
         client: client,
         timeout: timeout,
       );

  const HttpVerdictRepository.withDatasource({required this.datasource});

  @override
  Future<Verdict> judge({
    required String accusation,
    required String excuse,
  }) async {
    final model = await datasource.judge(
      accusation: accusation,
      excuse: excuse,
    );
    return model.toEntity();
  }
}
