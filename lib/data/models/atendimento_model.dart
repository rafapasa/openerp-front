import 'package:openerp_front/core/helpers/json_helper.dart';

class AtendimentoModel {
  final int id;
  final int? tenantId;
  final int? agendaId;
  final int? pedidoId;
  final int profissionalClienteId;
  final int pacienteClienteId;
  final DateTime? iniciadoEm;
  final DateTime? finalizadoEm;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  AtendimentoModel({
    required this.id,
    this.tenantId,
    this.agendaId,
    this.pedidoId,
    required this.profissionalClienteId,
    required this.pacienteClienteId,
    this.iniciadoEm,
    this.finalizadoEm,
    this.createdAt,
    this.updatedAt,
  });

  factory AtendimentoModel.fromJson(Map<String, dynamic> json) {
    return AtendimentoModel(
      id: JsonHelper.toInt(json['id']),
      tenantId: json['tenant_id'] != null ? JsonHelper.toInt(json['tenant_id']) : null,
      agendaId: json['agenda_id'] != null ? JsonHelper.toInt(json['agenda_id']) : null,
      pedidoId: json['pedido_id'] != null ? JsonHelper.toInt(json['pedido_id']) : null,
      profissionalClienteId: JsonHelper.toInt(json['profissional_cliente_id']),
      pacienteClienteId: JsonHelper.toInt(json['paciente_cliente_id']),
      iniciadoEm: JsonHelper.toDateTime(json['iniciado_em']),
      finalizadoEm: JsonHelper.toDateTime(json['finalizado_em']),
      createdAt: JsonHelper.toDateTime(json['created_at']),
      updatedAt: JsonHelper.toDateTime(json['updated_at']),
    );
  }

  bool get emAndamento => iniciadoEm != null && finalizadoEm == null;
  bool get finalizado => finalizadoEm != null;
}
