import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
import 'package:openerp_front/data/models/documento_model.dart';
import 'package:openerp_front/data/services/clinica_service.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:openerp_front/presentation/theme/app_theme.dart';
import 'package:provider/provider.dart';

class DocumentosTemplatesPage extends StatefulWidget {
  const DocumentosTemplatesPage({super.key});

  @override
  State<DocumentosTemplatesPage> createState() => _DocumentosTemplatesPageState();
}

class _DocumentosTemplatesPageState extends State<DocumentosTemplatesPage> {
  bool _loading = true;
  String? _error;
  List<DocumentoTemplateModel> _itens = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await context.read<ClinicaService>().listTemplates(limit: 100);
      if (!mounted) return;
      setState(() {
        _itens = res.data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _form({DocumentoTemplateModel? existing}) async {
    final nome = TextEditingController(text: existing?.nome ?? '');
    final corpo = TextEditingController(text: existing?.corpoTemplate ?? '');
    var tipo = existing?.tipo ?? 'receituario';
    var ativo = existing?.ativo ?? true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Novo template' : 'Editar template'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: tipo,
                  decoration: const InputDecoration(labelText: 'Tipo', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'receituario', child: Text('Receituário')),
                    DropdownMenuItem(value: 'contrato', child: Text('Contrato')),
                    DropdownMenuItem(value: 'termo_imagem', child: Text('Termo de imagem')),
                  ],
                  onChanged: (v) => setLocal(() => tipo = v ?? 'receituario'),
                ),
                const SizedBox(height: 8),
                TextField(controller: nome, decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(
                  controller: corpo,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Corpo (placeholders {{chave}})',
                    border: OutlineInputBorder(),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ativo'),
                  value: ativo,
                  onChanged: (v) => setLocal(() => ativo = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salvar')),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    if (nome.text.trim().isEmpty) {
      showErrorToast(context, message: 'Nome obrigatório');
      return;
    }
    try {
      final svc = context.read<ClinicaService>();
      final body = {
        'tipo': tipo,
        'nome': nome.text.trim(),
        'corpo_template': corpo.text,
        'ativo': ativo,
      };
      if (existing == null) {
        await svc.createTemplate(body);
      } else {
        await svc.updateTemplate(existing.id, body);
      }
      showSuccessToast(context, message: 'Template salvo');
      _load();
    } catch (e) {
      showErrorToast(context, message: e.toString());
    }
  }

  Future<void> _excluir(DocumentoTemplateModel t) async {
    final conf = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir template?'),
        content: Text(t.nome),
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
    if (conf != true || !mounted) return;
    try {
      await context.read<ClinicaService>().deleteTemplate(t.id);
      showSuccessToast(context, message: 'Excluído');
      _load();
    } catch (e) {
      showErrorToast(context, message: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, style: const TextStyle(color: AppColors.error)),
                      FilledButton(onPressed: _load, child: const Text('Tentar novamente')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _itens.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final t = _itens[i];
                      return Container(
                        decoration: AppTheme.cardDecoration,
                        child: ListTile(
                          title: Text(t.nome, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('${t.tipo} · ${t.ativo ? 'Ativo' : 'Inativo'}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _form(existing: t)),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                onPressed: () => _excluir(t),
                              ),
                            ],
                          ),
                          onTap: () => _form(existing: t),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo template'),
      ),
    );
  }
}
