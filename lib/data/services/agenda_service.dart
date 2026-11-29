import 'package:openerp_front/core/helpers/json_helper.dart';
import 'package:openerp_front/data/models/agenda_model.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/data/services/api_service.dart';

class AgendaService {
  final ApiService _api;
  AgendaService(this._api);

  Future<PaginatedResponse<AgendaModel>> list({
    int page = 1,
    int limit = 50,
    Map<String, dynamic>? filters,
  }) async {
    final q = <String, dynamic>{'page': page, 'limit': limit, ...?filters};
    final response = await _api.get('/agendas', queryParameters: q);
    final paginated = JsonHelper.extractPaginated(response.data);
    return PaginatedResponse<AgendaModel>.fromJson(
      paginated,
      (json) => AgendaModel.fromJson(JsonHelper.asMap(json)),
    );
  }

  Future<AgendaModel> getById(int id) async {
    final response = await _api.get('/agendas/$id');
    final data = response.data is Map ? JsonHelper.asMap(response.data['data'] ?? response.data) : <String, dynamic>{};
    return AgendaModel.fromJson(data);
  }

  Future<AgendaModel> create(Map<String, dynamic> body) async {
    final response = await _api.post('/agendas', data: body);
    final map = response.data is Map ? JsonHelper.asMap(response.data) : <String, dynamic>{};
    final data = map['data'] is Map ? JsonHelper.asMap(map['data']) : map;
    return AgendaModel.fromJson(data);
  }

  Future<AgendaModel> update(int id, Map<String, dynamic> body) async {
    final response = await _api.patch('/agendas/$id', data: body);
    final map = response.data is Map ? JsonHelper.asMap(response.data) : <String, dynamic>{};
    final data = map['data'] is Map ? JsonHelper.asMap(map['data']) : map;
    return AgendaModel.fromJson(data);
  }

  Future<void> delete(int id) async {
    await _api.delete('/agendas/$id');
  }

  /// POST /agendas/:id/atendimento — abre atendimento a partir da agenda.
  Future<Map<String, dynamic>> abrirAtendimento(int agendaId) async {
    final response = await _api.post('/agendas/$agendaId/atendimento');
    final map = response.data is Map ? JsonHelper.asMap(response.data) : <String, dynamic>{};
    return map['data'] is Map ? JsonHelper.asMap(map['data']) : map;
  }
}
