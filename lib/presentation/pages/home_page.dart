// lib/presentation/pages/home_page.dart
// Menu dinâmico por segmento (menu_config) + role admin para Empresas.
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/config/menu_config.dart';
import 'package:openerp_front/presentation/pages/agenda/agenda_page.dart';
import 'package:openerp_front/presentation/pages/atendimentos/atendimentos_page.dart';
import 'package:openerp_front/presentation/pages/categorias/categorias_page.dart';
import 'package:openerp_front/presentation/pages/documentos/documentos_templates_page.dart';
import 'package:openerp_front/presentation/pages/clientes/clientes_page.dart';
import 'package:openerp_front/presentation/pages/dashboard/dashboard_page.dart';
import 'package:openerp_front/presentation/pages/pedidos/pedidos_page.dart';
import 'package:openerp_front/presentation/pages/produtos/produtos_page.dart';
import 'package:openerp_front/presentation/pages/tenants/tenants_page.dart';
import 'package:openerp_front/presentation/providers/providers.dart';
import 'package:provider/provider.dart';

import '../layout/main_layout.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  String? _lastSegmento;
  String? _lastRole;

  Widget _pageFor(MenuItemDef item) {
    switch (item.route) {
      case 'dashboard':
        return const DashboardPage();
      case 'pedidos':
        return const PedidosPage();
      case 'clientes':
        return ClientesPage(
          pageTitle: item.title ?? item.label,
          roleFilter: item.filter,
        );
      case 'produtos':
        return const ProdutosPage();
      case 'categorias':
        return const CategoriasPage();
      case 'documentos':
        return const DocumentosTemplatesPage();
      case 'empresas':
        return const TenantsPage();
      case 'agenda':
        return const AgendaPage();
      case 'atendimentos':
        return const AtendimentosPage();
      default:
        return Center(child: Text('Rota não mapeada: ${item.route}'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final segmento = auth.usuario?.segmento ?? auth.tenantAtivo?.segmento;
    final role = auth.usuario?.role;
    final items = menuItemsFlat(segmento: segmento, role: role);

    if (kDebugMode) {
      debugPrint(
        '[HomePage] tenant=${auth.tenantAtivo?.id} '
        'nome=${auth.tenantAtivo?.nome} '
        'segmento="$segmento" '
        'itens=${items.map((e) => e.id).join(",")}',
      );
    }

    if (items.isEmpty) {
      return const Scaffold(body: Center(child: Text('Nenhum item de menu disponível')));
    }

    if (_lastSegmento != segmento || _lastRole != role) {
      _lastSegmento = segmento;
      _lastRole = role;
      if (_selectedIndex >= items.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _selectedIndex = 0);
        });
      }
    }

    final index = _selectedIndex.clamp(0, items.length - 1);
    final current = items[index];

    return MainLayout(
      currentIndex: index,
      menuItems: items,
      title: current.title ?? current.label,
      onTap: (i) => setState(() => _selectedIndex = i),
      child: _pageFor(current),
    );
  }
}
