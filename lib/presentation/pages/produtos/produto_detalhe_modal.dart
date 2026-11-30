import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/presentation/providers/providers.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:openerp_front/presentation/pages/produtos/produto_token_tab.dart';
import 'package:openerp_front/presentation/pages/produtos/uso_nn_combo.dart';
import 'package:openerp_front/presentation/widgets/app_section_card.dart';
import 'package:provider/provider.dart';

Future<void> showProdutoDetalheModal(BuildContext context, int produtoId) {
  final isWide = MediaQuery.sizeOf(context).width >= 720;
  if (isWide) {
    return showDialog(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      builder: (ctx) {
        final size = MediaQuery.sizeOf(ctx);
        final maxH = (size.height - 48).clamp(320.0, 820.0);
        final maxW = (size.width - 48).clamp(320.0, 640.0);
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: SizedBox(
            width: maxW,
            height: maxH,
            child: ProdutoDetalheModal(produtoId: produtoId),
          ),
        );
      },
    );
  }
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => SizedBox(
      height: MediaQuery.sizeOf(ctx).height * 0.92,
      child: ProdutoDetalheModal(produtoId: produtoId),
    ),
  );
}

class ProdutoDetalheModal extends StatefulWidget {
  final int produtoId;
  const ProdutoDetalheModal({super.key, required this.produtoId});

  @override
  State<ProdutoDetalheModal> createState() => _ProdutoDetalheModalState();
}

class _ProdutoDetalheModalState extends State<ProdutoDetalheModal> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  ProdutoModel? _produto;
  bool _loading = true;
  bool _salvando = false;
  bool _editando = false;
  String? _error;

  final _nome = TextEditingController();
  final _descricao = TextEditingController();
  final _preco = TextEditingController();

  final FocusNode _nomeFocus = FocusNode();
  final FocusNode _precoFocus = FocusNode();
  bool _nomeInvalido = false;
  bool _precoInvalido = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nomeFocus.dispose();
    _precoFocus.dispose();
    _nome.dispose();
    _descricao.dispose();
    _preco.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final provider = context.read<ProdutoProvider>();
    final fetched = await provider.getProdutoById(widget.produtoId);
    if (!mounted) return;
    if (fetched == null) {
      setState(() {
        _produto = null;
        _loading = false;
        _error = provider.error ?? 'Produto não encontrado';
      });
      return;
    }
    _nome.text = fetched.nome;
    _descricao.text = fetched.descricao ?? '';
    _preco.text = fetched.preco.toStringAsFixed(2).replaceAll('.', ',');
    setState(() {
      _produto = fetched;
      _loading = false;
      _editando = false;
      _nomeInvalido = false;
      _precoInvalido = false;
    });
  }

  Future<void> _salvar() async {
    final nomeOk = _nome.text.trim().isNotEmpty;
    final preco = double.tryParse(_preco.text.replaceAll(',', '.'));
    final precoOk = preco != null && preco > 0;

    if (!nomeOk || !precoOk) {
      setState(() {
        _nomeInvalido = !nomeOk;
        _precoInvalido = !precoOk;
      });
      if (!nomeOk) {
        _nomeFocus.requestFocus();
        showErrorToast(context, message: 'Nome é obrigatório');
      } else {
        _precoFocus.requestFocus();
        showErrorToast(context, message: 'Preço inválido');
      }
      return;
    }

    setState(() {
      _nomeInvalido = false;
      _precoInvalido = false;
      _salvando = true;
    });
    final provider = context.read<ProdutoProvider>();
    final ok = await provider.updateProduto(
      widget.produtoId,
      nome: _nome.text.trim(),
      preco: preco,
      descricao: _descricao.text.trim(),
      categoriaId: _produto?.categoriaId,
    );
    if (!mounted) return;
    setState(() => _salvando = false);
    if (ok == null) {
      showErrorToast(context, message: provider.error ?? 'Erro ao salvar');
      return;
    }
    setState(() {
      _produto = ok;
      _editando = false;
    });
    showSuccessToast(context, message: 'Salvo');
  }

  Future<void> _toggleDisponivel(bool valor) async {
    final provider = context.read<ProdutoProvider>();
    final ok = await provider.toggleDisponibilidade(widget.produtoId, valor);
    if (!mounted) return;
    if (ok) {
      setState(() => _produto = _produto?.copyWith(disponivel: valor));
      showSuccessToast(context, message: 'Salvo');
    } else {
      showErrorToast(context, message: provider.error ?? 'Erro ao alterar');
    }
  }

  String _fmtData(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yy = d.year.toString();
    final hh = d.hour.toString().padLeft(2, '0');
    final mi = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yy $hh:$mi';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          _header(),
          if (!_loading && _error == null && _produto != null)
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textGrey,
              indicatorColor: AppColors.primary,
              tabs: const [
                Tab(icon: Icon(Icons.info_outline, size: 18), text: 'Dados'),
                Tab(icon: Icon(Icons.tag, size: 18), text: 'Tokens'),
              ],
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _error != null
                    ? Center(child: Text(_error!))
                    : _produto == null
                        ? const Center(child: Text('Produto não encontrado'))
                        : TabBarView(
                            controller: _tabController,
                            children: [
                              _dadosTab(),
                              ProdutoTokenTab(produtoId: widget.produtoId),
                            ],
                          ),
          ),
          if (!_loading && _error == null && _produto != null) _footerAcoes(),
        ],
      ),
    );
  }

  Widget _header() {
    final p = _produto;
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
                  p?.nome ?? 'Produto #${widget.produtoId}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                if (p != null)
                  Text(
                    'R\$ ${p.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                    style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
                  ),
              ],
            ),
          ),
          if (p != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: p.disponivel ? AppColors.successBg : const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                p.disponivel ? 'Disponível' : 'Indisponível',
                style: TextStyle(
                  color: p.disponivel ? AppColors.success : AppColors.error,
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

  Widget _dadosTab() {
    final p = _produto!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      children: [
        AppSectionCard(
          titulo: 'Informações',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Spacer(),
                  if (!_editando)
                    TextButton.icon(
                      onPressed: () => setState(() => _editando = true),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Editar'),
                    )
                  else ...[
                    TextButton(
                      onPressed: _salvando
                          ? null
                          : () {
                              _nome.text = p.nome;
                              _descricao.text = p.descricao ?? '';
                              _preco.text = p.preco.toStringAsFixed(2).replaceAll('.', ',');
                              setState(() => _editando = false);
                            },
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _salvando ? null : _salvar,
                      style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                      child: _salvando
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Salvar'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              _campo('Nome', _nome, editando: _editando, focusNode: _nomeFocus, invalido: _nomeInvalido),
              _campo('Descrição', _descricao, editando: _editando, maxLines: 2),
              _campo(
                'Preço (R\$)',
                _preco,
                editando: _editando,
                kb: TextInputType.number,
                focusNode: _precoFocus,
                invalido: _precoInvalido,
              ),
              UsoNnCombo(
                produtoId: p.id,
                selecionados: p.usos,
                onProdutoAtualizado: (atualizado) => setState(() => _produto = atualizado),
              ),
              if (p.categoriaNome != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.category_outlined, size: 18, color: AppColors.textGrey),
                    const SizedBox(width: 10),
                    const SizedBox(
                      width: 110,
                      child: Text(
                        'Categoria',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black54),
                      ),
                    ),
                    Expanded(
                      child: Text(p.categoriaNome!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppSectionCard(
          titulo: 'Disponibilidade',
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Disponível', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Aparece no catálogo', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
            value: p.disponivel,
            activeThumbColor: AppColors.accent,
            onChanged: (v) => _toggleDisponivel(v),
          ),
        ),
        const SizedBox(height: 10),
        AppSectionCard(
          titulo: 'Registro',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _info('Criado em', _fmtData(p.createdAt)),
              _info('Atualizado em', _fmtData(p.updatedAt)),
              if (p.tenantId != null) _info('Tenant ID', p.tenantId.toString()),
            ],
          ),
        ),
        if (_salvando) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
      ],
    );
  }

  Widget _campo(
    String label,
    TextEditingController ctrl, {
    required bool editando,
    int maxLines = 1,
    TextInputType? kb,
    FocusNode? focusNode,
    bool invalido = false,
  }) {
    final errorBorder = OutlineInputBorder(
      borderSide: const BorderSide(color: AppColors.error, width: 1.8),
      borderRadius: BorderRadius.circular(8),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        focusNode: focusNode,
        enabled: editando,
        maxLines: maxLines,
        keyboardType: kb,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          enabledBorder: invalido ? errorBorder : null,
          focusedBorder: invalido ? errorBorder : null,
          errorBorder: errorBorder,
          focusedErrorBorder: errorBorder,
          errorText: invalido ? ' ' : null,
          errorStyle: const TextStyle(height: 0, fontSize: 0),
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _footerAcoes() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_produto != null && _produto!.disponivel)
            OutlinedButton.icon(
              onPressed: _salvando ? null : () => _toggleDisponivel(false),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
              icon: const Icon(Icons.block, size: 18),
              label: const Text('Marcar indisponível'),
            )
          else if (_produto != null)
            FilledButton.icon(
              onPressed: _salvando ? null : () => _toggleDisponivel(true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('Marcar disponível'),
            ),
        ],
      ),
    );
  }
}
