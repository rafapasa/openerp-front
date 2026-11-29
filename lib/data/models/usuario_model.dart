// lib/data/models/usuario_model.dart
import 'package:front_openerp/data/models/login_model.dart';
import 'package:front_openerp/data/models/tenant_model.dart';

class UsuarioModel {
  final int id;
  final String email;
  final String? nome;
  final String? token;
  final String? tokenExpires;
  final String? role;
  final List<TenantModel>? tenants;
  final int? tenantAtivoId;
  /// Tenant ativo completo (inclui segmento). Preferir a este em relação a [tenants].
  final TenantModel? tenantAtivoModel;

  UsuarioModel({
    required this.id,
    required this.email,
    this.nome,
    this.token,
    this.tokenExpires,
    this.role,
    this.tenants,
    this.tenantAtivoId,
    this.tenantAtivoModel,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    List<TenantModel>? tenants;
    if (json['tenants'] != null) {
      tenants = (json['tenants'] as List).map((e) => TenantModel.fromJson(e as Map<String, dynamic>)).toList();
    }

    TenantModel? tenantAtivoModel;
    if (json['tenant_ativo'] != null && json['tenant_ativo'] is Map) {
      tenantAtivoModel = TenantModel.fromJson(Map<String, dynamic>.from(json['tenant_ativo'] as Map));
    }

    return UsuarioModel(
      id: json['id'],
      email: json['email'] ?? '',
      nome: json['nome'],
      token: json['token'],
      tokenExpires: json['tokenExpires'],
      role: json['role'],
      tenants: tenants,
      tenantAtivoId: json['tenant_ativo_id'],
      tenantAtivoModel: tenantAtivoModel,
    );
  }

  /// Constrói o usuário a partir de uma conta retornada pelo POST /login.
  factory UsuarioModel.fromLoginConta(LoginConta conta) {
    return UsuarioModel(
      id: conta.id,
      email: conta.email,
      nome: conta.nome.isEmpty ? null : conta.nome,
      token: conta.token,
      tokenExpires: conta.expiresAt,
      role: conta.role,
      tenants: [conta.tenant],
      tenantAtivoId: conta.tenant.id,
      tenantAtivoModel: conta.tenant,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'nome': nome,
        'token': token,
        'tokenExpires': tokenExpires,
        'tenants': tenants?.map((e) => e.toJson()).toList(),
        'role': role,
        'tenant_ativo_id': tenantAtivoId,
        if (tenantAtivoModel != null) 'tenant_ativo': tenantAtivoModel!.toJson(),
      };

  bool get hasMultipleTenants => (tenants?.length ?? 0) > 1;

  TenantModel? get tenantAtivo {
    if (tenantAtivoModel != null) return tenantAtivoModel;
    if (tenantAtivoId == null || tenants == null) return null;
    try {
      return tenants!.firstWhere((t) => t.id == tenantAtivoId);
    } catch (_) {
      return tenants?.isNotEmpty == true ? tenants!.first : null;
    }
  }

  String? get segmento => tenantAtivo?.segmento;
}
