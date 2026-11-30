import 'package:openerp_front/core/helpers/json_helper.dart';

class ProntuarioEventoItemModel {
  final int id;
  final String tipo;
  final String? descricao;
  final String? conteudo;
  final int ordem;

  ProntuarioEventoItemModel({
    required this.id,
    required this.tipo,
    this.descricao,
    this.conteudo,
    this.ordem = 0,
  });

  factory ProntuarioEventoItemModel.fromJson(Map<String, dynamic> json) {
    return ProntuarioEventoItemModel(
      id: JsonHelper.toInt(json['id']),
      tipo: json['tipo']?.toString() ?? '',
      descricao: json['descricao']?.toString(),
      conteudo: json['conteudo']?.toString(),
      ordem: JsonHelper.toInt(json['ordem']),
    );
  }
}

class ProntuarioEventoModel {
  final int id;
  final int clienteId;
  final int? profissionalId;
  final int? agendamentoId;
  final int? pedidoId;
  final String tipo;
  final String? titulo;
  final String? descricao;
  final String? texto;
  final DateTime dataEvento;
  final List<ProntuarioEventoItemModel> itens;

  ProntuarioEventoModel({
    required this.id,
    required this.clienteId,
    this.profissionalId,
    this.agendamentoId,
    this.pedidoId,
    required this.tipo,
    this.titulo,
    this.descricao,
    this.texto,
    required this.dataEvento,
    this.itens = const [],
  });

  factory ProntuarioEventoModel.fromJson(Map<String, dynamic> json) {
    final itensRaw = json['itens'];
    return ProntuarioEventoModel(
      id: JsonHelper.toInt(json['id']),
      clienteId: JsonHelper.toInt(json['cliente_id']),
      profissionalId: json['profissional_id'] != null ? JsonHelper.toInt(json['profissional_id']) : null,
      agendamentoId: json['agendamento_id'] != null ? JsonHelper.toInt(json['agendamento_id']) : null,
      pedidoId: json['pedido_id'] != null ? JsonHelper.toInt(json['pedido_id']) : null,
      tipo: json['tipo']?.toString() ?? '',
      titulo: json['titulo']?.toString(),
      descricao: json['descricao']?.toString(),
      texto: json['texto']?.toString(),
      dataEvento: JsonHelper.toDateTimeOrNow(json['data_evento']),
      itens: itensRaw is List
          ? itensRaw.map((e) => ProntuarioEventoItemModel.fromJson(JsonHelper.asMap(e))).toList()
          : const [],
    );
  }
}

class ProntuarioTimelineModel {
  final int clienteId;
  final List<ProntuarioEventoModel> eventos;
  final int total;

  ProntuarioTimelineModel({
    required this.clienteId,
    required this.eventos,
    required this.total,
  });

  factory ProntuarioTimelineModel.fromJson(Map<String, dynamic> json) {
    final list = json['eventos'];
    final eventos = <ProntuarioEventoModel>[];
    if (list is List) {
      for (final e in list) {
        final m = JsonHelper.asMap(e);
        m.putIfAbsent('cliente_id', () => json['cliente_id']);
        eventos.add(ProntuarioEventoModel.fromJson(m));
      }
    }
    return ProntuarioTimelineModel(
      clienteId: JsonHelper.toInt(json['cliente_id']),
      eventos: eventos,
      total: json['total'] != null ? JsonHelper.toInt(json['total']) : eventos.length,
    );
  }
}

class ProntuarioFotoModel {
  final int id;
  final int pacienteClienteId;
  final int? eventoId;
  final String storageKey;
  final String? url;
  final String? legenda;
  final DateTime? capturadoEm;
  final DateTime? createdAt;

  ProntuarioFotoModel({
    required this.id,
    required this.pacienteClienteId,
    this.eventoId,
    required this.storageKey,
    this.url,
    this.legenda,
    this.capturadoEm,
    this.createdAt,
  });

  factory ProntuarioFotoModel.fromJson(Map<String, dynamic> json) {
    return ProntuarioFotoModel(
      id: JsonHelper.toInt(json['id']),
      pacienteClienteId: JsonHelper.toInt(json['paciente_cliente_id']),
      eventoId: json['evento_id'] != null ? JsonHelper.toInt(json['evento_id']) : null,
      storageKey: json['storage_key']?.toString() ?? '',
      url: json['url']?.toString(),
      legenda: json['legenda']?.toString(),
      capturadoEm: JsonHelper.toDateTime(json['capturado_em']),
      createdAt: JsonHelper.toDateTime(json['created_at']),
    );
  }
}
