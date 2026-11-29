import 'package:openerp_front/core/helpers/json_helper.dart';

import 'endereco_model.dart';

class ClienteModel {
  final int id;
  final int? tenantId;
  final String telefone;
  final String nome;
  final String? nomePerfil;
  final String? email;
  final String? inscricaoFederal;
  final String status;
  final DateTime? ultimoPedidoAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<EnderecoModel>? enderecos;

  // Pessoa / clínica
  final String? tipoPessoa;
  final DateTime? dataNascimento;
  final String? sexo;
  final String? profissao;
  final String? telefoneSecundario;
  final String? observacoes;
  final bool ehPaciente;
  final bool ehProfissional;
  final bool ehFuncionario;
  final bool ehFornecedor;

  ClienteModel({
    required this.id,
    this.tenantId,
    required this.telefone,
    required this.nome,
    this.nomePerfil,
    this.email,
    this.inscricaoFederal,
    this.status = 'ativo',
    this.ultimoPedidoAt,
    required this.createdAt,
    required this.updatedAt,
    this.enderecos,
    this.tipoPessoa,
    this.dataNascimento,
    this.sexo,
    this.profissao,
    this.telefoneSecundario,
    this.observacoes,
    this.ehPaciente = false,
    this.ehProfissional = false,
    this.ehFuncionario = false,
    this.ehFornecedor = false,
  });

  factory ClienteModel.fromJson(Map<String, dynamic> json) {
    return ClienteModel(
      id: json['id'],
      tenantId: json['tenant_id'],
      telefone: json['telefone'] ?? '',
      nome: json['nome'] ?? '',
      nomePerfil: json['nome_perfil'],
      email: json['email'],
      inscricaoFederal: json['inscricao_federal'],
      status: json['status'] ?? 'ativo',
      ultimoPedidoAt: json['ultimo_pedido_at'] != null ? JsonHelper.toDateTime(json['ultimo_pedido_at']) : null,
      createdAt: JsonHelper.toDateTimeOrNow(json['created_at']),
      updatedAt: JsonHelper.toDateTimeOrNow(json['updated_at']),
      enderecos: json['enderecos'] != null
          ? (json['enderecos'] as List).map((e) => EnderecoModel.fromJson(e)).toList()
          : null,
      tipoPessoa: json['tipo_pessoa'],
      dataNascimento: json['data_nascimento'] != null ? JsonHelper.toDateTime(json['data_nascimento']) : null,
      sexo: json['sexo'],
      profissao: json['profissao'],
      telefoneSecundario: json['telefone_secundario'],
      observacoes: json['observacoes'],
      ehPaciente: JsonHelper.toBool(json['eh_paciente']),
      ehProfissional: JsonHelper.toBool(json['eh_profissional']),
      ehFuncionario: JsonHelper.toBool(json['eh_funcionario']),
      ehFornecedor: JsonHelper.toBool(json['eh_fornecedor']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tenant_id': tenantId,
        'telefone': telefone,
        'nome': nome,
        'nome_perfil': nomePerfil,
        'email': email,
        'inscricao_federal': inscricaoFederal,
        'status': status,
        'ultimo_pedido_at': ultimoPedidoAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'enderecos': enderecos?.map((e) => e.toJson()).toList(),
        'tipo_pessoa': tipoPessoa,
        'data_nascimento': dataNascimento?.toIso8601String(),
        'sexo': sexo,
        'profissao': profissao,
        'telefone_secundario': telefoneSecundario,
        'observacoes': observacoes,
        'eh_paciente': ehPaciente,
        'eh_profissional': ehProfissional,
        'eh_funcionario': ehFuncionario,
        'eh_fornecedor': ehFornecedor,
      };

  ClienteModel copyWith({
    int? id,
    int? tenantId,
    String? telefone,
    String? nome,
    String? nomePerfil,
    String? email,
    String? inscricaoFederal,
    String? status,
    DateTime? ultimoPedidoAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<EnderecoModel>? enderecos,
    String? tipoPessoa,
    DateTime? dataNascimento,
    String? sexo,
    String? profissao,
    String? telefoneSecundario,
    String? observacoes,
    bool? ehPaciente,
    bool? ehProfissional,
    bool? ehFuncionario,
    bool? ehFornecedor,
  }) {
    return ClienteModel(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      telefone: telefone ?? this.telefone,
      nome: nome ?? this.nome,
      nomePerfil: nomePerfil ?? this.nomePerfil,
      email: email ?? this.email,
      inscricaoFederal: inscricaoFederal ?? this.inscricaoFederal,
      status: status ?? this.status,
      ultimoPedidoAt: ultimoPedidoAt ?? this.ultimoPedidoAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      enderecos: enderecos ?? this.enderecos,
      tipoPessoa: tipoPessoa ?? this.tipoPessoa,
      dataNascimento: dataNascimento ?? this.dataNascimento,
      sexo: sexo ?? this.sexo,
      profissao: profissao ?? this.profissao,
      telefoneSecundario: telefoneSecundario ?? this.telefoneSecundario,
      observacoes: observacoes ?? this.observacoes,
      ehPaciente: ehPaciente ?? this.ehPaciente,
      ehProfissional: ehProfissional ?? this.ehProfissional,
      ehFuncionario: ehFuncionario ?? this.ehFuncionario,
      ehFornecedor: ehFornecedor ?? this.ehFornecedor,
    );
  }
}
