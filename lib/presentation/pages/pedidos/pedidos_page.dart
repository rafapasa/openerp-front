// lib/presentation/pages/pedidos/pedidos_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/presentation/pages/pedidos/novo_pedido_modal.dart';
import 'package:openerp_front/presentation/pages/pedidos/pedido_detalhe_modal.dart';
import 'package:openerp_front/presentation/pages/pedidos/pedidos_kanban.dart';
import 'package:openerp_front/presentation/providers/providers.dart';
import 'package:provider/provider.dart';

import '../../theme/app_colors.dart';

class PedidosPage extends StatefulWidget {
  const PedidosPage({super.key});

  @override
  State<PedidosPage> createState() => _PedidosPageState();
}

class _PedidosPageState extends State<PedidosPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _busca = TextEditingController();
  bool _quadro = false; // lista padrão (mais estável na web)

  String? _statusFilter;
  DateTime? _dataInicio;
  DateTime? _dataFim;

  static String money(double v) => 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

  static String _ymd(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String _dmy(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final m = d.month.toString().padLeft(2, '0');
    final y = d.year.toString().padLeft(4, '0');
    return '$day/$m/$y';
  }

  static String _dmyShort(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final m = d.month.toString().padLeft(2, '0');
    final y = (d.year % 100).toString().padLeft(2, '0');
    return '$day/$m/$y';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PedidoProvider>().loadPedidos();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _busca.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100) {
      final provider = context.read<PedidoProvider>();
      if (!provider.isLoadingMore && provider.hasMore) provider.loadMore();
    }
  }

  Future<void> _refresh() => context.read<PedidoProvider>().refreshPedidos();

  Future<void> _applyFilters() async {
    await context.read<PedidoProvider>().loadPedidos(
          status: _statusFilter,
          dataInicio: _dataInicio == null ? null : _ymd(_dataInicio!),
          dataFim: _dataFim == null ? null : _ymd(_dataFim!),
        );
  }

  Future<void> _clearFilters() async {
    setState(() {
      _statusFilter = null;
      _dataInicio = null;
      _dataFim = null;
    });
    await context.read<PedidoProvider>().loadPedidos();
  }

  Future<void> _pickDate({required bool isInicio}) async {
    if (!mounted) return;
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 5);
    final lastDate = DateTime(now.year + 1, 12, 31);
    final rawInitial = isInicio ? (_dataInicio ?? now.subtract(const Duration(days: 30))) : (_dataFim ?? now);
    final initial = rawInitial.isBefore(firstDate)
        ? firstDate
        : rawInitial.isAfter(lastDate)
            ? lastDate
            : rawInitial;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      useRootNavigator: true,
    );
    if (picked == null || !mounted) return;

    setState(() {
      if (isInicio) {
        _dataInicio = picked;
        if (_dataFim != null && _dataFim!.isBefore(picked)) _dataFim = picked;
      } else {
        _dataFim = picked;
        if (_dataInicio != null && _dataInicio!.isAfter(picked)) _dataInicio = picked;
      }
    });
    await _applyFilters();
  }

  bool get _hasActiveFilters => _statusFilter != null || _dataInicio != null || _dataFim != null;

  List<PedidoModel> _filtrados(List<PedidoModel> all) {
    final q = _busca.text.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((p) {
      final et = (p.etiqueta ?? '').toLowerCase();
      return '#${p.id}'.contains(q) || p.clienteNome.toLowerCase().contains(q) || et.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PedidoProvider>();
    final isWeb = MediaQuery.sizeOf(context).width > 800;
    final filtrados = _filtrados(provider.pedidos);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildToolbar(isWeb, filtrados.length),
          if (_hasActiveFilters) _buildActiveFiltersBar(),
          Expanded(
            child: provider.isLoading && provider.pedidos.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : provider.error != null && provider.pedidos.isEmpty
                    ? _buildError(provider.error!)
                    : provider.pedidos.isEmpty
                        ? _buildEmpty()
                        : RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: _refresh,
                            child: _quadro
                                ? PedidosKanban(pedidos: filtrados)
                                : _buildLista(filtrados),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(bool isWeb, int count) {
    return Container(
      padding: EdgeInsets.all(isWeb ? 16 : 12),
      color: Colors.white,
      child: isWeb
          ? Row(
              children: [
                const Icon(Icons.shopping_cart_outlined, size: 18, color: AppColors.textGrey),
                const SizedBox(width: 8),
                Text('$count pedidos', style: const TextStyle(color: AppColors.textGrey, fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(width: 12),
                SizedBox(
                  width: 180,
                  height: 36,
                  child: TextField(
                    controller: _busca,
                    decoration: const InputDecoration(
                      hintText: 'Nome, #pedido, etiqueta',
                      prefixIcon: Icon(Icons.search, size: 18),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                _dateField(label: 'Início', value: _dataInicio, onTap: () => _pickDate(isInicio: true)),
                const SizedBox(width: 8),
                _dateField(label: 'Fim', value: _dataFim, onTap: () => _pickDate(isInicio: false)),
                const SizedBox(width: 8),
                _statusFilterBtn(),
                const SizedBox(width: 8),
                _buildViewCombo(),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => showNovoPedidoModal(context),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Novo Pedido'),
                ),
              ],
            )
          : Column(
              children: [
                Row(
                  children: [
                    Text('$count', style: const TextStyle(color: AppColors.textGrey, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: TextField(
                          controller: _busca,
                          decoration: const InputDecoration(
                            hintText: 'Nome, #pedido',
                            prefixIcon: Icon(Icons.search, size: 18),
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildViewCombo(),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _dateField(label: 'Início', value: _dataInicio, onTap: () => _pickDate(isInicio: true))),
                    const SizedBox(width: 8),
                    Expanded(child: _dateField(label: 'Fim', value: _dataFim, onTap: () => _pickDate(isInicio: false))),
                    const SizedBox(width: 8),
                    _statusFilterBtn(),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => showNovoPedidoModal(context),
                      style: FilledButton.styleFrom(backgroundColor: AppColors.accent, padding: const EdgeInsets.symmetric(horizontal: 12)),
                      child: const Icon(Icons.add, size: 18),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _statusFilterBtn() {
    return PopupMenuButton<String>(
      onSelected: (status) async {
        setState(() => _statusFilter = status == 'todos' ? null : status);
        await _applyFilters();
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'todos', child: Text('Todos')),
        PopupMenuItem(value: 'pendente', child: Text('Pendentes')),
        PopupMenuItem(value: 'confirmado', child: Text('Confirmados')),
        PopupMenuItem(value: 'em_preparo', child: Text('Em preparo')),
        PopupMenuItem(value: 'pronto_retirada', child: Text('Pronto p/ retirar')),
        PopupMenuItem(value: 'saiu_para_entrega', child: Text('Saiu p/ entrega')),
        PopupMenuItem(value: 'entregue', child: Text('Entregues')),
        PopupMenuItem(value: 'cancelado', child: Text('Cancelados')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.filter_list, size: 16),
            const SizedBox(width: 6),
            Text(
              _statusFilter == null ? 'Filtrar' : StatusPedido.fromString(_statusFilter!).label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewCombo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<bool>(
          value: _quadro,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 16),
          items: const [
            DropdownMenuItem(
              value: false,
              child: Row(
                children: [
                  Icon(Icons.view_list_outlined, size: 16),
                  SizedBox(width: 6),
                  Text('Lista', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            DropdownMenuItem(
              value: true,
              child: Row(
                children: [
                  Icon(Icons.view_column_outlined, size: 16),
                  SizedBox(width: 6),
                  Text('Quadro', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _quadro = v);
          },
        ),
      ),
    );
  }

  Widget _dateField({required String label, required DateTime? value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(20),
          color: value != null ? AppColors.primaryLight : Colors.white,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textGrey),
            const SizedBox(width: 6),
            Text(
              value == null ? label : _dmyShort(value),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: value == null ? AppColors.textGrey : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveFiltersBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (_statusFilter != null)
            _chip(StatusPedido.fromString(_statusFilter!).label, () async {
              setState(() => _statusFilter = null);
              await _applyFilters();
            }),
          if (_dataInicio != null)
            _chip('De ${_dmy(_dataInicio!)}', () async {
              setState(() => _dataInicio = null);
              await _applyFilters();
            }),
          if (_dataFim != null)
            _chip('Até ${_dmy(_dataFim!)}', () async {
              setState(() => _dataFim = null);
              await _applyFilters();
            }),
          TextButton(onPressed: _clearFilters, child: const Text('Limpar tudo', style: TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  Widget _chip(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 6, top: 4, bottom: 4),
      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
          const SizedBox(width: 4),
          InkWell(onTap: onRemove, child: const Icon(Icons.close, size: 14, color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildError(String error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 56, color: AppColors.error),
              const SizedBox(height: 12),
              const Text('Erro ao carregar pedidos', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 8),
              Text(error, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.read<PedidoProvider>().loadPedidos(),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 56, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text('Nenhum pedido encontrado', style: TextStyle(fontSize: 15, color: Colors.grey[600])),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => showNovoPedidoModal(context),
              icon: const Icon(Icons.add),
              label: const Text('Novo pedido'),
            ),
          ],
        ),
      );

  Widget _buildLista(List<PedidoModel> filtrados) {
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: filtrados.length + (context.watch<PedidoProvider>().hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        if (i >= filtrados.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        return _PedidoLinha(pedido: filtrados[i]);
      },
    );
  }
}

class _PedidoLinha extends StatelessWidget {
  final PedidoModel pedido;
  const _PedidoLinha({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (pedido.id <= 0) return;
          showPedidoDetalheModal(context, pedido.id);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.receipt_long_outlined, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '#${pedido.id} · ${pedido.clienteNome}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pedido.statusLabel,
                      style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _PedidosPageState.money(pedido.total),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
