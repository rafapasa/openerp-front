import 'package:front_openerp/core/helpers/json_helper.dart';
import 'package:front_openerp/data/models/atendimento_model.dart';
import 'package:front_openerp/data/models/models.dart';
import 'package:front_openerp/data/services/api_service.dart';

class AtendimentoService {
  final ApiService _api;
  AtendimentoService(this._api);

  /// GET /atendimentos — filtros dinâmicos (paciente_cliente_id, etc.).
  Future<PaginatedResponse<AtendimentoModel>> list({
    int page = 1,
    int limit = 20,
    Map<String, dynamic>? filters,
  }) async {
    final q = <String, dynamic>{'page': page, 'limit': limit, ...?filters};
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
}
