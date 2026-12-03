import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
import 'package:openerp_front/presentation/providers/produto_provider.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:provider/provider.dart';

Future<void> showNovoProdutoDialog(BuildContext context) {
  return showDialog(context: context, builder: (_) => const _NovoProdutoDialog());
}

class _NovoProdutoDialog extends StatefulWidget {
  const _NovoProdutoDialog();

  @override
  State<_NovoProdutoDialog> createState() => _NovoProdutoDialogState();
}

class _NovoProdutoDialogState extends State<_NovoProdutoDialog> {
  final _nome = TextEditingController();
  final _preco = TextEditingController();
  final _descricao = TextEditingController();
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _preco.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final nome = _nome.text.trim();
    final preco = double.tryParse(_preco.text.replaceAll(',', '.'));
    if (nome.isEmpty) {
      showErrorToast(context, message: 'Nome é obrigatório');
      return;
    }
    if (preco == null || preco <= 0) {
      showErrorToast(context, message: 'Preço inválido');
      return;
    }
    setState(() => _salvando = true);
    final provider = context.read<ProdutoProvider>();
    final criado = await provider.createProduto(
      nome: nome,
      preco: preco,
      descricao: _descricao.text.trim().isEmpty ? null : _descricao.text.trim(),
    );
    if (!mounted) return;
    setState(() => _salvando = false);
    if (criado == null) {
      showErrorToast(context, message: provider.error ?? 'Erro ao criar');
      return;
    }
    showSuccessToast(context, message: 'Produto criado');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Novo Produto/Serviço'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder()),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _preco,
              decoration: const InputDecoration(labelText: 'Preço (R\$)', border: OutlineInputBorder()),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descricao,
              decoration: const InputDecoration(labelText: 'Descrição', border: OutlineInputBorder()),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _salvando ? null : () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: _salvando ? null : _salvar,
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: _salvando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Criar'),
        ),
      ],
    );
  }
}
