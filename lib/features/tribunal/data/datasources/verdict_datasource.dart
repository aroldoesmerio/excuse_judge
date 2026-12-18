import '../models/verdict_model.dart';

abstract interface class VerdictDatasource {
  Future<VerdictModel> judge({
    required String accusation,
    required String excuse,
  });
}
