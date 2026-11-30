import 'package:openerp_front/core/helpers/json_helper.dart';

class DocumentoTemplateModel {
  final int id;
  final int? tenantId;
  final String tipo;
  final String nome;
  final String? corpoTemplate;
  final bool ativo;

  DocumentoTemplateModel({
    required this.id,
    this.tenantId,
    required this.tipo,
    required this.nome,
    this.corpoTemplate,
    this.ativo = true,
  });

  factory DocumentoTemplateModel.fromJson(Map<String, dynamic> json) {
    return DocumentoTemplateModel(
      id: JsonHelper.toInt(json['id']),
      tenantId: json['tenant_id'] != null ? JsonHelper.toInt(json['tenant_id']) : null,
      tipo: json['tipo']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      corpoTemplate: json['corpo_template']?.toString(),
      ativo: JsonHelper.toBool(json['ativo'], fallback: true),
    );
  }

  Map<String, dynamic> toCreateBody() => {
        'tipo': tipo,
        'nome': nome,
        if (corpoTemplate != null) 'corpo_template': corpoTemplate,
        'ativo': ativo,
      };

  Map<String, dynamic> toUpdateBody() => {
        'tipo': tipo,
        'nome': nome,
        if (corpoTemplate != null) 'corpo_template': corpoTemplate,
        'ativo': ativo,
      };
}

class DocumentoGeradoModel {
  final int id;
  final int pacienteClienteId;
  final int? templateId;
  final String tipo;
  final String? conteudo;
  final String? storagePdfKey;
  final DateTime? createdAt;

  DocumentoGeradoModel({
    required this.id,
    required this.pacienteClienteId,
    this.templateId,
    required this.tipo,
    this.conteudo,
    this.storagePdfKey,
    this.createdAt,
  });

  factory DocumentoGeradoModel.fromJson(Map<String, dynamic> json) {
    return DocumentoGeradoModel(
      id: JsonHelper.toInt(json['id']),
      pacienteClienteId: JsonHelper.toInt(json['paciente_cliente_id']),
      templateId: json['template_id'] != null ? JsonHelper.toInt(json['template_id']) : null,
      tipo: json['tipo']?.toString() ?? '',
      conteudo: json['conteudo']?.toString(),
      storagePdfKey: json['storage_pdf_key']?.toString(),
      createdAt: JsonHelper.toDateTime(json['created_at']),
    );
  }
}
