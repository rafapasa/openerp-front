import 'package:openerp_front/core/helpers/json_helper.dart';

class ClinicaPerfilModel {
  final int id;
  final int clienteId;
  final String? convenio;
  final String? numeroCarteirinha;
  final DateTime? validadeCarteira;
  final String? alergias;
  final String? medicamentos;
  final String? condicoes;
  final String? historicoMedico;
  final String? observacoes;
  final String? contatoEmergenciaNome;
  final String? contatoEmergenciaTelefone;
  final String? contatoEmergenciaParentesco;
  final String status;

  ClinicaPerfilModel({
    required this.id,
    required this.clienteId,
    this.convenio,
    this.numeroCarteirinha,
    this.validadeCarteira,
    this.alergias,
    this.medicamentos,
    this.condicoes,
    this.historicoMedico,
    this.observacoes,
    this.contatoEmergenciaNome,
    this.contatoEmergenciaTelefone,
    this.contatoEmergenciaParentesco,
    this.status = 'ativo',
  });

  factory ClinicaPerfilModel.fromJson(Map<String, dynamic> json) {
    return ClinicaPerfilModel(
      id: JsonHelper.toInt(json['id']),
      clienteId: JsonHelper.toInt(json['cliente_id']),
      convenio: json['convenio']?.toString(),
      numeroCarteirinha: json['numero_carteirinha']?.toString(),
      validadeCarteira: JsonHelper.toDateTime(json['validade_carteira']),
      alergias: json['alergias']?.toString(),
      medicamentos: json['medicamentos']?.toString(),
      condicoes: json['condicoes']?.toString(),
      historicoMedico: json['historico_medico']?.toString(),
      observacoes: json['observacoes']?.toString(),
      contatoEmergenciaNome: json['contato_emergencia_nome']?.toString(),
      contatoEmergenciaTelefone: json['contato_emergencia_telefone']?.toString(),
      contatoEmergenciaParentesco: json['contato_emergencia_parentesco']?.toString(),
      status: json['status']?.toString() ?? 'ativo',
    );
  }

  Map<String, dynamic> toBody() => {
        'convenio': convenio,
        'numero_carteirinha': numeroCarteirinha,
        if (validadeCarteira != null) 'validade_carteira': validadeCarteira!.toIso8601String(),
        'alergias': alergias,
        'medicamentos': medicamentos,
        'condicoes': condicoes,
        'historico_medico': historicoMedico,
        'observacoes': observacoes,
        'contato_emergencia_nome': contatoEmergenciaNome,
        'contato_emergencia_telefone': contatoEmergenciaTelefone,
        'contato_emergencia_parentesco': contatoEmergenciaParentesco,
        if (status.isNotEmpty) 'status': status,
      };
}
