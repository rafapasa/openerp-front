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
      id: JsonHelper.toInt(json['id']) ?? 0,
      tenantId: json['tenant_id'] != null ? JsonHelper.toInt(json['tenant_id']) : null,
      agendaId: json['agenda_id'] != null ? JsonHelper.toInt(json['agenda_id']) : null,
      pedidoId: json['pedido_id'] != null ? JsonHelper.toInt(json['pedido_id']) : null,
      profissionalClienteId: JsonHelper.toInt(json['profissional_cliente_id']) ?? 0,
      pacienteClienteId: JsonHelper.toInt(json['paciente_cliente_id']) ?? 0,
      iniciadoEm: json['iniciado_em'] != null ? JsonHelper.toDateTime(json['iniciado_em']) : null,
      finalizadoEm: json['finalizado_em'] != null ? JsonHelper.toDateTime(json['finalizado_em']) : null,
      createdAt: json['created_at'] != null ? JsonHelper.toDateTime(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? JsonHelper.toDateTime(json['updated_at']) : null,
    );
  }

  bool get emAndamento => iniciadoEm != null && finalizadoEm == null;
  bool get finalizado => finalizadoEm != null;
}
