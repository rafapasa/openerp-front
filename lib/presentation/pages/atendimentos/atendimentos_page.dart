import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
// ignore: unnecessary_import
import 'package:openerp_front/data/models/atendimento_model.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/presentation/providers/atendimento_provider.dart';
import 'package:openerp_front/presentation/providers/cliente_provider.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:openerp_front/presentation/theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Lista atendimentos por paciente (back exige paciente_id).
class AtendimentosPage extends StatefulWidget {
  const AtendimentosPage({super.key});

  @override
  State<AtendimentosPage> createState() => _AtendimentosPageState();
}

class _AtendimentosPageState extends State<AtendimentosPage> {
  final _scroll = ScrollController();
  List<ClienteModel> _pacientes = [];
  bool _loadingPacientes = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPacientes());
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 80) {
        context.read<AtendimentoProvider>().loadMore();
      }
    });
  }

  Future<void> _loadPacientes() async {
    setState(() => _loadingPacientes = true);
    try {
      final cp = context.read<ClienteProvider>();
      await cp.loadClientes(forceRefresh: true, extraFilters: {'eh_paciente': true});
      if (!mounted) return;
      setState(() {
        _pacientes = List<ClienteModel>.from(cp.clientes);
        _loadingPacientes = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingPacientes = false);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _detalhe(AtendimentoModel a) async {
    final df = DateFormat('dd/MM/yyyy HH:mm');
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Atendimento #${a.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Paciente #${a.pacienteClienteId}'),
            Text('Profissional #${a.profissionalClienteId}'),
            if (a.agendaId != null) Text('Agenda #${a.agendaId}'),
            if (a.pedidoId != null) Text('Pedido #${a.pedidoId}'),
            if (a.iniciadoEm != null) Text('Início: ${df.format(a.iniciadoEm!)}'),
            if (a.finalizadoEm != null) Text('Fim: ${df.format(a.finalizadoEm!)}'),
            const SizedBox(height: 8),
            Text(
              a.finalizado
                  ? 'Status: Finalizado'
                  : a.emAndamento
                      ? 'Status: Em andamento'
                      : 'Status: Registrado',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          if (!a.finalizado)
            FilledButton(
              onPressed: () async {
                final ok = await context.read<AtendimentoProvider>().finalizar(a.id);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                if (ok) {
                  showSuccessToast(context, message: 'Atendimento finalizado');
                } else {
                  showErrorToast(
                    context,
                    message: context.read<AtendimentoProvider>().error ??
                        'Falha ao finalizar (back precisa de PATCH /atendimentos/:id)',
                  );
                }
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Finalizar'),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AtendimentoProvider>();
    final df = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Paciente',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int?>(
                        isExpanded: true,
                        value: provider.pacienteId,
                        hint: Text(_loadingPacientes ? 'Carregando...' : 'Selecione o paciente'),
                        items: [
                          const DropdownMenuItem<int?>(value: null, child: Text('— selecionar —')),
                          ..._pacientes.map(
                            (p) => DropdownMenuItem<int?>(
                              value: p.id,
                              child: Text('${p.id} · ${p.nome}', overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                        onChanged: (id) => context.read<AtendimentoProvider>().setPaciente(id),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Atualizar',
                  onPressed: provider.pacienteId == null ? null : () => provider.load(force: true),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          Expanded(
            child: provider.pacienteId == null
                ? const Center(
                    child: Text(
                      'Selecione um paciente para listar os atendimentos.\n'
                      '(A API exige paciente_id.)',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  )
                : provider.isLoading && provider.itens.isEmpty
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : provider.error != null && provider.itens.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(provider.error!, style: const TextStyle(color: AppColors.error)),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: () => provider.load(force: true),
                                  child: const Text('Tentar novamente'),
                                ),
                              ],
                            ),
                          )
                        : provider.itens.isEmpty
                            ? const Center(child: Text('Nenhum atendimento para este paciente'))
                            : RefreshIndicator(
                                color: AppColors.primary,
                                onRefresh: () => provider.load(force: true),
                                child: ListView.separated(
                                  controller: _scroll,
                                  padding: const EdgeInsets.all(16),
                                  itemCount: provider.itens.length + (provider.hasMore ? 1 : 0),
                                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                                  itemBuilder: (context, i) {
                                    if (i >= provider.itens.length) {
                                      return const Padding(
                                        padding: EdgeInsets.all(16),
                                        child: Center(
                                          child: CircularProgressIndicator(color: AppColors.primary),
                                        ),
                                      );
                                    }
                                    final a = provider.itens[i];
                                    final status = a.finalizado
                                        ? 'Finalizado'
                                        : a.emAndamento
                                            ? 'Em andamento'
                                            : 'Registrado';
                                    return InkWell(
                                      onTap: () => _detalhe(a),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        decoration: AppTheme.cardDecoration,
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                                              child: const Icon(
                                                Icons.medical_services_outlined,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Atendimento #${a.id}',
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Paciente #${a.pacienteClienteId} · Prof. #${a.profissionalClienteId}',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: AppColors.textGrey,
                                                    ),
                                                  ),
                                                  if (a.iniciadoEm != null)
                                                    Text(
                                                      'Início: ${df.format(a.iniciadoEm!)}',
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: AppColors.textGrey,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                status,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
          ),
        ],
      ),
    );
  }
}
