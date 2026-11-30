import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/presentation/pages/produtos/novo_produto_dialog.dart';
import 'package:openerp_front/presentation/pages/produtos/produto_detalhe_modal.dart';
import 'package:openerp_front/presentation/providers/providers.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:provider/provider.dart';

class ProdutosPage extends StatefulWidget {
  const ProdutosPage({super.key});

  @override
  State<ProdutosPage> createState() => _ProdutosPageState();
}

class _ProdutosPageState extends State<ProdutosPage> {
  bool _cards = false;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProdutoProvider>().loadProdutos(forceRefresh: true);
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100) {
      final provider = context.read<ProdutoProvider>();
      if (!provider.isLoadingMore && provider.hasMore) provider.loadMore();
    }
  }

  Future<void> _refresh() => context.read<ProdutoProvider>().refreshProdutos();

  void _search(String query) {
    final provider = context.read<ProdutoProvider>();
    if (query.trim().isEmpty) {
      provider.loadProdutos(forceRefresh: true);
    } else {
      provider.searchByNome(query.trim());
    }
  }

  static String precoFmt(double v) {
    final s = v.toStringAsFixed(2).replaceAll('.', ',');
    return 'R\$ $s';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProdutoProvider>();
    final isWeb = MediaQuery.sizeOf(context).width > 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(isWeb ? 20 : 16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _search,
                    decoration: InputDecoration(
                      hintText: 'Buscar produto/serviço por nome...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _search('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<bool>(
                      value: _cards,
                      isDense: true,
                      items: const [
                        DropdownMenuItem(value: false, child: Text('Lista')),
                        DropdownMenuItem(value: true, child: Text('Card')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _cards = v);
                      },
                    ),
                  ),
                ),
                if (isWeb) ...[
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: () => showNovoProdutoDialog(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Novo Produto'),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: provider.isLoading && provider.produtos.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : provider.error != null && provider.produtos.isEmpty
                    ? _buildError(provider.error!)
                    : provider.produtos.isEmpty
                        ? _buildEmpty()
                        : RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: _refresh,
                            child: _cards ? _buildGrid(provider, isWeb) : _buildLista(provider),
                          ),
          ),
        ],
      ),
      floatingActionButton: isWeb
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showNovoProdutoDialog(context),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Novo', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 56, color: AppColors.error),
            const SizedBox(height: 12),
            const Text('Erro ao carregar produtos', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<ProdutoProvider>().loadProdutos(forceRefresh: true),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 56, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text('Nenhum produto/serviço encontrado', style: TextStyle(fontSize: 15, color: Colors.grey[600])),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => showNovoProdutoDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Cadastrar o primeiro'),
          ),
        ],
      ),
    );
  }

  Widget _buildLista(ProdutoProvider provider) {
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: provider.produtos.length + (provider.hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        if (i >= provider.produtos.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        return _ProdutoLinha(produto: provider.produtos[i]);
      },
    );
  }

  Widget _buildGrid(ProdutoProvider provider, bool isWeb) {
    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: isWeb ? 280 : 200,
        mainAxisExtent: 168,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: provider.produtos.length + (provider.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= provider.produtos.length) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        return _ProdutoCard(produto: provider.produtos[index]);
      },
    );
  }
}

class _ProdutoLinha extends StatelessWidget {
  final ProdutoModel produto;
  const _ProdutoLinha({required this.produto});

  Future<void> _excluir(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir produto?'),
        content: Text(produto.nome),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    final ok = await context.read<ProdutoProvider>().deleteProduto(produto.id);
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<ProdutoProvider>().error ?? 'Erro ao excluir')),
      );
    }
  }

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
          if (produto.id <= 0) return;
          showProdutoDetalheModal(context, produto.id);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.inventory_2_outlined, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      produto.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
                    ),
                    if (produto.categoriaNome != null || (produto.descricao != null && produto.descricao!.isNotEmpty)) ...[
                      const SizedBox(height: 2),
                      Text(
                        [produto.categoriaNome, produto.descricao]
                            .whereType<String>()
                            .where((s) => s.isNotEmpty)
                            .join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: produto.disponivel ? AppColors.successBg : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  produto.disponivel ? 'Disponível' : 'Indisponível',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: produto.disponivel ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _ProdutosPageState.precoFmt(produto.preco),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.accent),
              ),
              IconButton(
                tooltip: 'Excluir',
                icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                onPressed: () => _excluir(context),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProdutoCard extends StatelessWidget {
  final ProdutoModel produto;
  const _ProdutoCard({required this.produto});

  Future<void> _excluir(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir produto?'),
        content: Text(produto.nome),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    final ok = await context.read<ProdutoProvider>().deleteProduto(produto.id);
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<ProdutoProvider>().error ?? 'Erro ao excluir')),
      );
    }
  }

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
          if (produto.id <= 0) return;
          showProdutoDetalheModal(context, produto.id);
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: produto.disponivel ? AppColors.successBg : const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      produto.disponivel ? 'Disponível' : 'Indisponível',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: produto.disponivel ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Excluir',
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                    onPressed: () => _excluir(context),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                produto.nome,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
              ),
              if (produto.categoriaNome != null) ...[
                const SizedBox(height: 4),
                Text(
                  produto.categoriaNome!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                ),
              ],
              const Spacer(),
              Text(
                _ProdutosPageState.precoFmt(produto.preco),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
