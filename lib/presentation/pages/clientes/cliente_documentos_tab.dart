import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
import 'package:openerp_front/data/models/documento_model.dart';
import 'package:openerp_front/data/services/clinica_service.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ClienteDocumentosTab extends StatefulWidget {
  final int clienteId;
  const ClienteDocumentosTab({super.key, required this.clienteId});

  @override
  State<ClienteDocumentosTab> createState() => _ClienteDocumentosTabState();
}

class _ClienteDocumentosTabState extends State<ClienteDocumentosTab> {
  bool _loading = true;
  String? _error;
  List<DocumentoGeradoModel> _docs = [];
  List<DocumentoTemplateModel> _templates = [];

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
      final svc = context.read<ClinicaService>();
      final docs = await svc.listDocumentosPaciente(widget.clienteId);
      final tpls = await svc.listTemplates(limit: 100, ativo: true);
      if (!mounted) return;
      setState(() {
        _docs = docs.data;
        _templates = tpls.data;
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

  Future<void> _gerar() async {
    String tipo = _templates.isNotEmpty ? _templates.first.tipo : 'receituario';
    int? templateId = _templates.isNotEmpty ? _templates.first.id : null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Gerar documento'),
          content: SizedBox(
            width: 360,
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
                const SizedBox(height: 12),
                if (_templates.isNotEmpty)
                  DropdownButtonFormField<int>(
                    initialValue: templateId,
                    decoration: const InputDecoration(labelText: 'Template', border: OutlineInputBorder()),
                    items: _templates
                        .map((t) => DropdownMenuItem(value: t.id, child: Text('${t.nome} (${t.tipo})')))
                        .toList(),
                    onChanged: (v) => setLocal(() => templateId = v),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Gerar')),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await context.read<ClinicaService>().gerarDocumento(
            widget.clienteId,
            tipo: tipo,
            templateId: templateId,
          );
      showSuccessToast(context, message: 'Documento gerado');
      _load();
    } catch (e) {
      showErrorToast(context, message: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: AppColors.error)),
            FilledButton(onPressed: _load, child: const Text('Tentar novamente')),
          ],
        ),
      );
    }
    final df = DateFormat('dd/MM/yyyy HH:mm');
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(
            children: [
              const Text('Histórico', style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              FilledButton.icon(
                onPressed: _gerar,
                icon: const Icon(Icons.description_outlined, size: 18),
                label: const Text('Gerar'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ],
          ),
        ),
        Expanded(
          child: _docs.isEmpty
              ? const Center(child: Text('Nenhum documento gerado', style: TextStyle(color: AppColors.textGrey)))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _docs.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final d = _docs[i];
                    return ListTile(
                      leading: const Icon(Icons.article_outlined, color: AppColors.primary),
                      title: Text('${d.tipo} #${d.id}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        d.createdAt != null ? df.format(d.createdAt!) : '',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: d.conteudo == null || d.conteudo!.isEmpty
                          ? null
                          : () => showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text('${d.tipo} #${d.id}'),
                                  content: SingleChildScrollView(child: SelectableText(d.conteudo!)),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
                                  ],
                                ),
                              ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
