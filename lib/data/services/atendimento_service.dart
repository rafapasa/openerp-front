import 'package:openerp_front/core/helpers/json_helper.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/data/services/api_service.dart';

class AtendimentoService {
  final ApiService _api;
  AtendimentoService(this._api);

  /// GET /atendimentos — back exige paciente_id.
  Future<PaginatedResponse<AtendimentoModel>> list({
    required int pacienteId,
    int page = 1,
    int limit = 20,
  }) async {
    final q = <String, dynamic>{
      'page': page,
      'limit': limit,
      'paciente_id': pacienteId,
    };
    final response = await _api.get('/atendimentos', queryParameters: q);
    final paginated = JsonHelper.extractPaginated(response.data);
    return PaginatedResponse<AtendimentoModel>.fromJson(
      paginated,
      (json) => AtendimentoModel.fromJson(JsonHelper.asMap(json)),
    );
  }

  Future<AtendimentoModel> getById(int id) async {
    final response = await _api.get('/atendimentos/$id');
    final data = response.data is Map ? JsonHelper.asMap(response.data['data'] ?? response.data) : <String, dynamic>{};
    return AtendimentoModel.fromJson(data);
  }

  /// Finaliza atendimento (finalizado_em = now).
  /// Nota: se o back ainda não expuser PATCH /atendimentos/:id, retorna erro —
  /// a UI avisa. Service no back já tem Update.
  Future<AtendimentoModel> finalizar(int id) async {
    final body = {
      'finalizado_em': DateTime.now().toUtc().toIso8601String(),
    };
    final response = await _api.patch('/atendimentos/$id', data: body);
    final data = response.data is Map ? JsonHelper.asMap(response.data['data'] ?? response.data) : <String, dynamic>{};
    return AtendimentoModel.fromJson(data);
  }

  Future<AtendimentoModel> update(int id, Map<String, dynamic> body) async {
    final response = await _api.patch('/atendimentos/$id', data: body);
    final data = response.data is Map ? JsonHelper.asMap(response.data['data'] ?? response.data) : <String, dynamic>{};
    return AtendimentoModel.fromJson(data);
  }
}
