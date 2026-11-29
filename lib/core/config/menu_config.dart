// Configuração de menu por segmento.
// Espelha lib/core/config/menu_config.json — altere os dois juntos.
// roles: se não vazio, item só aparece se role do usuário estiver na lista.
// filter: query params enviados à listagem (ex.: eh_paciente=true).

import 'package:flutter/material.dart';

class MenuItemDef {
  final String id;
  final String label;
  final IconData icon;
  final String route;
  final String? title;
  final Map<String, dynamic>? filter;
  final List<String> roles;

  const MenuItemDef({
    required this.id,
    required this.label,
    required this.icon,
    required this.route,
    this.title,
    this.filter,
    this.roles = const [],
  });

  bool visibleForRole(String? role) {
    if (roles.isEmpty) return true;
    final r = (role ?? '').toLowerCase();
    return roles.any((x) => x.toLowerCase() == r);
  }
}

class MenuGroupDef {
  final String id;
  final String label;
  final List<MenuItemDef> items;

  const MenuGroupDef({
    required this.id,
    required this.label,
    required this.items,
  });
}

/// Menus por segmento. Chave `default` = demais segmentos.
const Map<String, List<MenuGroupDef>> kMenuBySegmento = {
  'default': [
    MenuGroupDef(
      id: 'operacao',
      label: 'Operação',
      items: [
        MenuItemDef(id: 'dashboard', label: 'Dashboard', icon: Icons.dashboard_outlined, route: 'dashboard'),
        MenuItemDef(id: 'pedidos', label: 'Pedidos', icon: Icons.shopping_cart_outlined, route: 'pedidos'),
      ],
    ),
    MenuGroupDef(
      id: 'cadastros',
      label: 'Cadastros',
      items: [
        MenuItemDef(id: 'clientes', label: 'Clientes', icon: Icons.people_outline, route: 'clientes'),
        MenuItemDef(id: 'produtos', label: 'Produtos', icon: Icons.inventory_2_outlined, route: 'produtos'),
        MenuItemDef(id: 'categorias', label: 'Categorias', icon: Icons.category_outlined, route: 'categorias'),
      ],
    ),
    MenuGroupDef(
      id: 'admin',
      label: 'Administração',
      items: [
        MenuItemDef(
          id: 'empresas',
          label: 'Empresas',
          icon: Icons.business_outlined,
          route: 'empresas',
          roles: ['admin'],
        ),
      ],
    ),
  ],
  'clinica': [
    MenuGroupDef(
      id: 'operacao',
      label: 'Operação',
      items: [
        MenuItemDef(id: 'dashboard', label: 'Dashboard', icon: Icons.dashboard_outlined, route: 'dashboard'),
        MenuItemDef(id: 'agenda', label: 'Agenda', icon: Icons.calendar_month_outlined, route: 'agenda'),
        MenuItemDef(
          id: 'atendimentos',
          label: 'Atendimentos',
          icon: Icons.medical_services_outlined,
          route: 'atendimentos',
        ),
        MenuItemDef(id: 'pedidos', label: 'Pedidos', icon: Icons.shopping_cart_outlined, route: 'pedidos'),
      ],
    ),
    MenuGroupDef(
      id: 'pessoas',
      label: 'Pessoas',
      items: [
        MenuItemDef(
          id: 'pacientes',
          label: 'Pacientes',
          icon: Icons.personal_injury_outlined,
          route: 'clientes',
          title: 'Pacientes',
          filter: {'eh_paciente': true},
        ),
        MenuItemDef(
          id: 'profissionais',
          label: 'Profissionais',
          icon: Icons.badge_outlined,
          route: 'clientes',
          title: 'Profissionais',
          filter: {'eh_profissional': true},
        ),
        MenuItemDef(
          id: 'funcionarios',
          label: 'Funcionários',
          icon: Icons.groups_outlined,
          route: 'clientes',
          title: 'Funcionários',
          filter: {'eh_funcionario': true},
        ),
      ],
    ),
    MenuGroupDef(
      id: 'catalogo',
      label: 'Catálogo',
      items: [
        MenuItemDef(
          id: 'produtos',
          label: 'Produtos/Serviços',
          icon: Icons.inventory_2_outlined,
          route: 'produtos',
        ),
        MenuItemDef(id: 'categorias', label: 'Categorias', icon: Icons.category_outlined, route: 'categorias'),
      ],
    ),
    MenuGroupDef(
      id: 'admin',
      label: 'Administração',
      items: [
        MenuItemDef(
          id: 'empresas',
          label: 'Empresas',
          icon: Icons.business_outlined,
          route: 'empresas',
          roles: ['admin'],
        ),
      ],
    ),
  ],
};

/// Resolve grupos de menu para o segmento + role.
List<MenuGroupDef> menuGroupsFor({String? segmento, String? role}) {
  final key = (segmento ?? '').toLowerCase().trim();
  final groups = kMenuBySegmento[key] ?? kMenuBySegmento['default']!;
  return groups
      .map(
        (g) => MenuGroupDef(
          id: g.id,
          label: g.label,
          items: g.items.where((i) => i.visibleForRole(role)).toList(),
        ),
      )
      .where((g) => g.items.isNotEmpty)
      .toList();
}

/// Lista plana de itens (ordem do menu) para índice / BottomNav.
List<MenuItemDef> menuItemsFlat({String? segmento, String? role}) {
  return menuGroupsFor(segmento: segmento, role: role).expand((g) => g.items).toList();
}

bool isSegmentoClinica(String? segmento) => (segmento ?? '').toLowerCase().trim() == 'clinica';
