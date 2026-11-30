import 'package:openerp_front/core/helpers/json_helper.dart';

class ProfissionalPerfilModel {
  final int id;
  final int? tenantId;
  final int clienteId;
  final String? especialidade;
  final String? conselho;
  final String? numeroRegistro;
  final String? ufRegistro;
  final DateTime? registroValidoAte;
  final String? observacoes;
  final String status;

  ProfissionalPerfilModel({
    required this.id,
    this.tenantId,
    required this.clienteId,
    this.especialidade,
    this.conselho,
    this.numeroRegistro,
    this.ufRegistro,
    this.registroValidoAte,
    this.observacoes,
    this.status = 'ativo',
  });

  factory ProfissionalPerfilModel.fromJson(Map<String, dynamic> json) {
    return ProfissionalPerfilModel(
      id: JsonHelper.toInt(json['id']),
      tenantId: json['tenant_id'] != null ? JsonHelper.toInt(json['tenant_id']) : null,
      clienteId: JsonHelper.toInt(json['cliente_id']),
      especialidade: json['especialidade']?.toString(),
      conselho: json['conselho']?.toString(),
      numeroRegistro: json['numero_registro']?.toString(),
      ufRegistro: json['uf_registro']?.toString(),
      registroValidoAte: JsonHelper.toDateTime(json['registro_valido_ate']),
      observacoes: json['observacoes']?.toString(),
      status: json['status']?.toString() ?? 'ativo',
    );
  }

  Map<String, dynamic> toBody() => {
        'especialidade': especialidade,
        'conselho': conselho,
        'numero_registro': numeroRegistro,
        'uf_registro': ufRegistro,
        if (registroValidoAte != null) 'registro_valido_ate': registroValidoAte!.toIso8601String(),
        'observacoes': observacoes,
        if (status.isNotEmpty) 'status': status,
      };
}
