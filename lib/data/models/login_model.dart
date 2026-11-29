// lib/data/models/login_model.dart
import 'package:front_openerp/data/models/tenant_model.dart';

/// Uma conta retornada no login: dados do usuário + token válido p/ um tenant.
class LoginConta {
  final String token;
  final String expiresAt;
  final int id;
  final TenantModel tenant;
  final String nome;
  final String email;
  final String role;

  const LoginConta({
    required this.token,
    required this.expiresAt,
    required this.id,
    required this.tenant,
    required this.nome,
    required this.email,
    required this.role,
  });

  factory LoginConta.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'];
    final user = userRaw is Map ? Map<String, dynamic>.from(userRaw) : <String, dynamic>{};
    return LoginConta(
      token: json['token'] as String? ?? '',
      expiresAt: json['expires_at'] as String? ?? '',
      id: (user['id'] as num?)?.toInt() ?? 0,
      tenant: _tenantDoLogin(user),
      nome: user['nome'] as String? ?? '',
      email: user['email'] as String? ?? '',
      role: user['role'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'expires_at': expiresAt,
        'user': {
          'id': id,
          'tenant_id': tenant.id,
          'tenant': {
            'id': tenant.id,
            'nome': tenant.nome,
            if (tenant.segmento != null) 'segmento': tenant.segmento,
          },
          'nome': nome,
          'email': email,
          'role': role,
        },
      };

  String get roleLabel {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Administrador';
      case 'atendente':
        return 'Atendente';
      case 'cozinha':
        return 'Cozinha';
      default:
        return role.isEmpty ? 'Usuário' : role;
    }
  }
}

TenantModel _tenantDoLogin(Map<String, dynamic> user) {
  final raw = user['tenant'];
  final map = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
  map['id'] ??= user['tenant_id'];
  map['nome'] ??= '';
  return TenantModel.fromJson(map);
}

class LoginResultado {
  final int count;
  final List<LoginConta> contas;

  LoginResultado({required this.count, required this.contas});

  factory LoginResultado.fromJson(Map<String, dynamic> json) {
    final users = json['users'] as List? ?? const [];
    final contas = <LoginConta>[];
    for (final u in users) {
      if (u is Map) {
        // LoginResponse: { token, expires_at, user }
        contas.add(LoginConta.fromJson(Map<String, dynamic>.from(u)));
      }
    }
    return LoginResultado(count: (json['count'] as num?)?.toInt() ?? contas.length, contas: contas);
  }

  bool get possuiMultiplasContas => contas.length > 1;
}
