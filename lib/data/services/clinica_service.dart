import 'package:dio/dio.dart';
import 'package:openerp_front/core/helpers/json_helper.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/data/services/api_service.dart';

/// Endpoints clínicos: perfil, profissional, prontuário, documentos.
class ClinicaService {
  final ApiService _api;
  ClinicaService(this._api);

  // —— Perfil clínica (1:1 paciente) ——
  Future<ClinicaPerfilModel?> getPerfil(int clienteId) async {
    try {
      final r = await _api.get('/clientes/$clienteId/clinica-perfil');
      final data = JsonHelper.extractData(r.data);
      if (data is Map) return ClinicaPerfilModel.fromJson(JsonHelper.asMap(data));
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<ClinicaPerfilModel> createPerfil(int clienteId, Map<String, dynamic> body) async {
    final r = await _api.post('/clientes/$clienteId/clinica-perfil', data: body);
    return ClinicaPerfilModel.fromJson(JsonHelper.asMap(JsonHelper.extractData(r.data)));
  }

  Future<ClinicaPerfilModel> updatePerfil(int clienteId, Map<String, dynamic> body) async {
    final r = await _api.put('/clientes/$clienteId/clinica-perfil', data: body);
    return ClinicaPerfilModel.fromJson(JsonHelper.asMap(JsonHelper.extractData(r.data)));
  }

  Future<void> deletePerfil(int clienteId) async {
    await _api.delete('/clientes/$clienteId/clinica-perfil');
  }

  // —— Perfil profissional (1:1) ——
  Future<ProfissionalPerfilModel?> getProfissional(int clienteId) async {
    try {
      final r = await _api.get('/clientes/$clienteId/profissional');
      final data = JsonHelper.extractData(r.data);
      if (data is Map) return ProfissionalPerfilModel.fromJson(JsonHelper.asMap(data));
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<ProfissionalPerfilModel> createProfissional(int clienteId, Map<String, dynamic> body) async {
    final r = await _api.post('/clientes/$clienteId/profissional', data: body);
    return ProfissionalPerfilModel.fromJson(JsonHelper.asMap(JsonHelper.extractData(r.data)));
  }

  Future<ProfissionalPerfilModel> updateProfissional(int clienteId, Map<String, dynamic> body) async {
    final r = await _api.put('/clientes/$clienteId/profissional', data: body);
    return ProfissionalPerfilModel.fromJson(JsonHelper.asMap(JsonHelper.extractData(r.data)));
  }

  Future<void> deleteProfissional(int clienteId) async {
    await _api.delete('/clientes/$clienteId/profissional');
  }

  // —— Prontuário ——
  Future<ProntuarioTimelineModel> getTimeline(int pacienteId, {int page = 1, int limit = 50}) async {
    final r = await _api.get('/pacientes/$pacienteId/prontuario', queryParameters: {
      'page': page,
      'limit': limit,
    });
    final data = JsonHelper.extractData(r.data);
    return ProntuarioTimelineModel.fromJson(JsonHelper.asMap(data is Map ? data : {'cliente_id': pacienteId, 'eventos': data}));
  }

  Future<ProntuarioEventoModel> criarEvento(int pacienteId, Map<String, dynamic> body) async {
    final r = await _api.post('/pacientes/$pacienteId/prontuario/eventos', data: body);
    return ProntuarioEventoModel.fromJson(JsonHelper.asMap(JsonHelper.extractData(r.data)));
  }

  Future<Map<String, dynamic>> aplicarPedido(int eventoId) async {
    final r = await _api.post('/prontuario/eventos/$eventoId/aplicar-pedido');
    return JsonHelper.asMap(JsonHelper.extractData(r.data));
  }

  Future<PaginatedResponse<ProntuarioFotoModel>> listFotos(int pacienteId, {int page = 1, int limit = 30}) async {
    final r = await _api.get('/pacientes/$pacienteId/prontuario/fotos', queryParameters: {
      'page': page,
      'limit': limit,
    });
    final paginated = JsonHelper.extractPaginated(r.data);
    return PaginatedResponse.fromJson(paginated, (j) => ProntuarioFotoModel.fromJson(JsonHelper.asMap(j)));
  }

  Future<ProntuarioFotoModel> uploadFoto({
    required int pacienteId,
    required List<int> bytes,
    required String filename,
    String? legenda,
    int? eventoId,
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
      if (legenda != null && legenda.isNotEmpty) 'legenda': legenda,
      if (eventoId != null) 'evento_id': eventoId.toString(),
    });
    final r = await _api.post(
      '/pacientes/$pacienteId/prontuario/fotos',
      data: form,
      options: Options(contentType: 'multipart/form-data'),
    );
    return ProntuarioFotoModel.fromJson(JsonHelper.asMap(JsonHelper.extractData(r.data)));
  }

  Future<void> deleteFoto(int fotoId) async {
    await _api.delete('/prontuario/fotos/$fotoId');
  }

  // —— Documentos ——
  Future<PaginatedResponse<DocumentoTemplateModel>> listTemplates({
    int page = 1,
    int limit = 50,
    String? tipo,
    bool? ativo,
  }) async {
    final q = <String, dynamic>{'page': page, 'limit': limit};
    if (tipo != null) q['tipo'] = tipo;
    if (ativo != null) q['ativo'] = ativo;
    final r = await _api.get('/documentos/templates', queryParameters: q);
    final paginated = JsonHelper.extractPaginated(r.data);
    return PaginatedResponse.fromJson(paginated, (j) => DocumentoTemplateModel.fromJson(JsonHelper.asMap(j)));
  }

  Future<DocumentoTemplateModel> createTemplate(Map<String, dynamic> body) async {
    final r = await _api.post('/documentos/templates', data: body);
    return DocumentoTemplateModel.fromJson(JsonHelper.asMap(JsonHelper.extractData(r.data)));
  }

  Future<DocumentoTemplateModel> updateTemplate(int id, Map<String, dynamic> body) async {
    final r = await _api.put('/documentos/templates/$id', data: body);
    return DocumentoTemplateModel.fromJson(JsonHelper.asMap(JsonHelper.extractData(r.data)));
  }

  Future<void> deleteTemplate(int id) async {
    await _api.delete('/documentos/templates/$id');
  }

  Future<DocumentoGeradoModel> gerarDocumento(int pacienteId, {
    required String tipo,
    int? templateId,
    Map<String, dynamic>? dadosExtras,
  }) async {
    final body = <String, dynamic>{
      'tipo': tipo,
      if (templateId != null) 'template_id': templateId,
      if (dadosExtras != null) 'dados_extras': dadosExtras,
    };
    final r = await _api.post('/pacientes/$pacienteId/documentos/gerar', data: body);
    return DocumentoGeradoModel.fromJson(JsonHelper.asMap(JsonHelper.extractData(r.data)));
  }

  Future<PaginatedResponse<DocumentoGeradoModel>> listDocumentosPaciente(
    int pacienteId, {
    int page = 1,
    int limit = 30,
  }) async {
    final r = await _api.get('/pacientes/$pacienteId/documentos', queryParameters: {
      'page': page,
      'limit': limit,
    });
    final paginated = JsonHelper.extractPaginated(r.data);
    return PaginatedResponse.fromJson(paginated, (j) => DocumentoGeradoModel.fromJson(JsonHelper.asMap(j)));
  }
}
