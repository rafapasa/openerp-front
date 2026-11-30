import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
import 'package:openerp_front/data/models/prontuario_model.dart';
import 'package:openerp_front/data/services/clinica_service.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ClienteProntuarioTab extends StatefulWidget {
  final int clienteId;
  const ClienteProntuarioTab({super.key, required this.clienteId});

  @override
  State<ClienteProntuarioTab> createState() => _ClienteProntuarioTabState();
}

class _ClienteProntuarioTabState extends State<ClienteProntuarioTab> {
  bool _loading = true;
  String? _error;
  List<ProntuarioEventoModel> _eventos = [];
  List<ProntuarioFotoModel> _fotos = [];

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
      final tl = await svc.getTimeline(widget.clienteId);
      final fotos = await svc.listFotos(widget.clienteId);
      if (!mounted) return;
      setState(() {
        _eventos = tl.eventos;
        _fotos = fotos.data;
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

  Future<void> _novoEvento() async {
    final tipoCtrl = TextEditingController(text: 'evolucao');
    final tituloCtrl = TextEditingController();
    final textoCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Novo evento'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: tipoCtrl, decoration: const InputDecoration(labelText: 'Tipo', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              TextField(controller: textoCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'Texto', border: OutlineInputBorder())),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Criar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await context.read<ClinicaService>().criarEvento(widget.clienteId, {
        'tipo': tipoCtrl.text.trim().isEmpty ? 'evolucao' : tipoCtrl.text.trim(),
        'titulo': tituloCtrl.text.trim(),
        'texto': textoCtrl.text.trim(),
      });
      showSuccessToast(context, message: 'Evento criado');
      _load();
    } catch (e) {
      showErrorToast(context, message: e.toString());
    }
  }

  Future<void> _aplicarPedido(int eventoId) async {
    try {
      await context.read<ClinicaService>().aplicarPedido(eventoId);
      if (!mounted) return;
      showSuccessToast(context, message: 'Itens aplicados ao pedido');
      _load();
    } catch (e) {
      if (!mounted) return;
      showErrorToast(context, message: e.toString());
    }
  }

  Future<void> _excluirFoto(int id) async {
    try {
      await context.read<ClinicaService>().deleteFoto(id);
      if (!mounted) return;
      showSuccessToast(context, message: 'Foto removida');
      _load();
    } catch (e) {
      if (!mounted) return;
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
              const Text('Timeline', style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton.icon(onPressed: _novoEvento, icon: const Icon(Icons.add, size: 18), label: const Text('Evento')),
              IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (_eventos.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Nenhum evento de prontuário', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textGrey)),
                ),
              for (final e in _eventos)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(e.titulo?.isNotEmpty == true ? e.titulo! : e.tipo, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${df.format(e.dataEvento)}\n${e.texto ?? e.descricao ?? ''}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'Aplicar itens no pedido',
                      icon: const Icon(Icons.shopping_cart_outlined),
                      onPressed: () => _aplicarPedido(e.id),
                    ),
                  ),
                ),
              const Divider(),
              const Text('Fotos', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (_fotos.isEmpty)
                const Text('Nenhuma foto. Upload via API multipart (file).', style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
              for (final f in _fotos)
                ListTile(
                  leading: f.url != null && f.url!.isNotEmpty
                      ? Image.network(f.url!, width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image))
                      : const Icon(Icons.image_outlined),
                  title: Text(f.legenda?.isNotEmpty == true ? f.legenda! : 'Foto #${f.id}'),
                  subtitle: Text(f.createdAt != null ? df.format(f.createdAt!) : ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                    onPressed: () => _excluirFoto(f.id),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
