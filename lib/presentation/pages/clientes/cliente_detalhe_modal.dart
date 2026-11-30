import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/config/menu_config.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/presentation/pages/clientes/cliente_dados_tab.dart';
import 'package:openerp_front/presentation/pages/clientes/cliente_documentos_tab.dart';
import 'package:openerp_front/presentation/pages/clientes/cliente_pedidos_tab.dart';
import 'package:openerp_front/presentation/pages/clientes/cliente_perfil_clinica_tab.dart';
import 'package:openerp_front/presentation/pages/clientes/cliente_profissional_tab.dart';
import 'package:openerp_front/presentation/pages/clientes/cliente_prontuario_tab.dart';
import 'package:openerp_front/presentation/providers/auth_provider.dart';
import 'package:openerp_front/presentation/providers/providers.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:provider/provider.dart';

Future<void> showClienteDetalheModal(BuildContext context, int clienteId) {
  final isWide = MediaQuery.of(context).size.width >= 720;
  if (isWide) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760, maxHeight: 820),
          child: ClienteDetalheModal(clienteId: clienteId),
        ),
      ),
    );
  }
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.92,
      child: ClienteDetalheModal(clienteId: clienteId),
    ),
  );
}

class ClienteDetalheModal extends StatefulWidget {
  final int clienteId;
  const ClienteDetalheModal({super.key, required this.clienteId});

  @override
  State<ClienteDetalheModal> createState() => _ClienteDetalheModalState();
}

class _ClienteDetalheModalState extends State<ClienteDetalheModal> with SingleTickerProviderStateMixin {
  TabController? _tabController;
  ClienteModel? _cliente;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  bool get _isClinica {
    final seg = context.read<AuthProvider>().usuario?.segmento;
    return isSegmentoClinica(seg);
  }

  List<_TabSpec> _tabsFor(ClienteModel c) {
    final tabs = <_TabSpec>[
      _TabSpec('Dados', Icons.person_outline, (ctx) => ClienteDadosTab(cliente: c, onSaved: _load)),
      _TabSpec('Pedidos', Icons.receipt_long_outlined, (ctx) => ClientePedidosTab(clienteId: widget.clienteId)),
    ];
    // Abas clínicas: só no segmento clinica (sempre, independente de flags).
    if (_isClinica) {
      tabs.add(_TabSpec('Clínica', Icons.health_and_safety_outlined, (ctx) => ClientePerfilClinicaTab(clienteId: widget.clienteId)));
      tabs.add(_TabSpec('Prontuário', Icons.folder_shared_outlined, (ctx) => ClienteProntuarioTab(clienteId: widget.clienteId)));
      tabs.add(_TabSpec('Docs', Icons.description_outlined, (ctx) => ClienteDocumentosTab(clienteId: widget.clienteId)));
      tabs.add(_TabSpec('Profissional', Icons.badge_outlined, (ctx) => ClienteProfissionalTab(clienteId: widget.clienteId)));
    }
    return tabs;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final provider = context.read<ClienteProvider>();
    final fetched = await provider.getClienteById(widget.clienteId);
    if (!mounted) return;
    if (fetched == null) {
      setState(() {
        _cliente = null;
        _loading = false;
        _error = provider.error ?? 'Cliente nao encontrado';
      });
      return;
    }
    final tabs = _tabsFor(fetched);
    _tabController?.dispose();
    _tabController = TabController(length: tabs.length, vsync: this);
    setState(() {
      _cliente = fetched;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = _cliente;
    final tabs = c == null ? <_TabSpec>[] : _tabsFor(c);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          _header(),
          if (c != null && _tabController != null)
            TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textGrey,
              indicatorColor: AppColors.primary,
              tabs: [for (final t in tabs) Tab(icon: Icon(t.icon, size: 18), text: t.label)],
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _error != null
                    ? Center(child: Text(_error!))
                    : c == null || _tabController == null
                        ? const Center(child: Text('Cliente nao encontrado'))
                        : TabBarView(
                            controller: _tabController,
                            children: [for (final t in tabs) t.builder(context)],
                          ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    final c = _cliente;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c?.nome ?? 'Cliente #${widget.clienteId}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                if (c != null) Text(c.telefone, style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
              ],
            ),
          ),
          if (c != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: c.status == 'ativo' ? AppColors.successBg : const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                c.status == 'ativo' ? 'Ativo' : 'Inativo',
                style: TextStyle(
                  color: c.status == 'ativo' ? AppColors.success : AppColors.error,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
        ],
      ),
    );
  }
}

class _TabSpec {
  final String label;
  final IconData icon;
  final Widget Function(BuildContext) builder;
  _TabSpec(this.label, this.icon, this.builder);
}
