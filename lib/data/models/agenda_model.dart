import 'package:openerp_front/core/helpers/json_helper.dart';

class AgendaModel {
  final int id;
  final int? tenantId;
  final int profissionalClienteId;
  final int pacienteClienteId;
  final DateTime inicio;
  final DateTime fim;
  final String status;
  final int? produtoId;
  final int? pedidoId;
  final String? observacoes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // opcionais preenchidos na UI
  final String? profissionalNome;
  final String? pacienteNome;

  AgendaModel({
    required this.id,
    this.tenantId,
    required this.profissionalClienteId,
    required this.pacienteClienteId,
    required this.inicio,
    required this.fim,
    this.status = 'agendado',
    this.produtoId,
    this.pedidoId,
    this.observacoes,
    this.createdAt,
    this.updatedAt,
    this.profissionalNome,
    this.pacienteNome,
  });

  factory AgendaModel.fromJson(Map<String, dynamic> json) {
    return AgendaModel(
      id: JsonHelper.toInt(json['id']) ?? 0,
      tenantId: json['tenant_id'] != null ? JsonHelper.toInt(json['tenant_id']) : null,
      profissionalClienteId: JsonHelper.toInt(json['profissional_cliente_id']) ?? 0,
      pacienteClienteId: JsonHelper.toInt(json['paciente_cliente_id']) ?? 0,
      inicio: JsonHelper.toDateTimeOrNow(json['inicio']),
      fim: JsonHelper.toDateTimeOrNow(json['fim']),
      status: json['status']?.toString() ?? 'agendado',
      produtoId: json['produto_id'] != null ? JsonHelper.toInt(json['produto_id']) : null,
      pedidoId: json['pedido_id'] != null ? JsonHelper.toInt(json['pedido_id']) : null,
      observacoes: json['observacoes']?.toString(),
      createdAt: json['created_at'] != null ? JsonHelper.toDateTime(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? JsonHelper.toDateTime(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toCreateJson() => {
        'profissional_cliente_id': profissionalClienteId,
        'paciente_cliente_id': pacienteClienteId,
        'inicio': inicio.toUtc().toIso8601String(),
        'fim': fim.toUtc().toIso8601String(),
        if (status.isNotEmpty) 'status': status,
        if (produtoId != null) 'produto_id': produtoId,
        if (pedidoId != null) 'pedido_id': pedidoId,
        if (observacoes != null && observacoes!.isNotEmpty) 'observacoes': observacoes,
      };

  Map<String, dynamic> toUpdateJson() => {
        'profissional_cliente_id': profissionalClienteId,
        'paciente_cliente_id': pacienteClienteId,
        'inicio': inicio.toUtc().toIso8601String(),
        'fim': fim.toUtc().toIso8601String(),
        'status': status,
        if (produtoId != null) 'produto_id': produtoId,
        if (pedidoId != null) 'pedido_id': pedidoId,
        if (observacoes != null) 'observacoes': observacoes,
      };

  Duration get duracao => fim.difference(inicio);

  bool conflitaCom(AgendaModel outras, {int? excludeId}) {
    if (excludeId != null && id == excludeId) return false;
    if (profissionalClienteId != outras.profissionalClienteId) return false;
    // sobreposição: inicio < outras.fim && fim > outras.inicio
    return inicio.isBefore(outras.fim) && fim.isAfter(outras.inicio);
  }

  AgendaModel copyWith({
    int? id,
    int? profissionalClienteId,
    int? pacienteClienteId,
    DateTime? inicio,
    DateTime? fim,
    String? status,
    int? produtoId,
    int? pedidoId,
    String? observacoes,
  }) {
    return AgendaModel(
      id: id ?? this.id,
      tenantId: tenantId,
      profissionalClienteId: profissionalClienteId ?? this.profissionalClienteId,
      pacienteClienteId: pacienteClienteId ?? this.pacienteClienteId,
      inicio: inicio ?? this.inicio,
      fim: fim ?? this.fim,
      status: status ?? this.status,
      produtoId: produtoId ?? this.produtoId,
      pedidoId: pedidoId ?? this.pedidoId,
      observacoes: observacoes ?? this.observacoes,
      createdAt: createdAt,
      updatedAt: updatedAt,
      profissionalNome: profissionalNome,
      pacienteNome: pacienteNome,
    );
  }
}
