import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
// ignore: unnecessary_import
import 'package:openerp_front/data/models/agenda_model.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/presentation/providers/agenda_provider.dart';
import 'package:openerp_front/presentation/providers/cliente_provider.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Modal criar/editar agenda + ações (status, abrir atendimento, excluir).
Future<void> showAgendaFormDialog(
  BuildContext context, {
  AgendaModel? existing,
  DateTime? slotInicio,
}) {
  return showDialog(
    context: context,
    builder: (_) => _AgendaFormDialog(existing: existing, slotInicio: slotInicio),
  );
}

class _AgendaFormDialog extends StatefulWidget {
  final AgendaModel? existing;
  final DateTime? slotInicio;

  const _AgendaFormDialog({this.existing, this.slotInicio});

  @override
  State<_AgendaFormDialog> createState() => _AgendaFormDialogState();
}

class _AgendaFormDialogState extends State<_AgendaFormDialog> {
  static const _statuses = ['agendado', 'confirmado', 'realizado', 'cancelado', 'faltou'];

  List<ClienteModel> _profissionais = [];
  List<ClienteModel> _pacientes = [];
  int? _profissionalId;
  int? _pacienteId;
  late DateTime _inicio;
  late DateTime _fim;
  String _status = 'agendado';
  final _obs = TextEditingController();
  bool _loading = false;
  bool _loadingLists = true;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final slot = widget.slotInicio ?? DateTime.now();
    if (e != null) {
      _profissionalId = e.profissionalClienteId;
      _pacienteId = e.pacienteClienteId;
      _inicio = e.inicio;
      _fim = e.fim;
      _status = e.status;
      _obs.text = e.observacoes ?? '';
    } else {
      _inicio = slot;
      _fim = slot.add(const Duration(minutes: 30));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadListas());
  }

  Future<void> _loadListas() async {
    final cp = context.read<ClienteProvider>();
    await cp.loadClientes(forceRefresh: true, extraFilters: {'eh_profissional': true});
    final profs = List<ClienteModel>.from(cp.clientes);
    await cp.loadClientes(forceRefresh: true, extraFilters: {'eh_paciente': true});
    final pacs = List<ClienteModel>.from(cp.clientes);
    if (!mounted) return;
    setState(() {
      _profissionais = profs;
      _pacientes = pacs;
      _loadingLists = false;
    });
  }

  @override
  void dispose() {
    _obs.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isInicio}) async {
    final base = isInicio ? _inicio : _fim;
    final d = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(base));
    if (t == null || !mounted) return;
    final dt = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    setState(() {
      if (isInicio) {
        _inicio = dt;
        if (!_fim.isAfter(_inicio)) _fim = _inicio.add(const Duration(minutes: 30));
      } else {
        _fim = dt;
      }
    });
  }

  Future<void> _salvar() async {
    if (_profissionalId == null || _pacienteId == null) {
      showErrorToast(context, message: 'Selecione profissional e paciente');
      return;
    }
    if (!_fim.isAfter(_inicio)) {
      showErrorToast(context, message: 'Fim deve ser após o início');
      return;
    }
    setState(() => _loading = true);
    final provider = context.read<AgendaProvider>();
    final draft = AgendaModel(
      id: widget.existing?.id ?? 0,
      profissionalClienteId: _profissionalId!,
      pacienteClienteId: _pacienteId!,
      inicio: _inicio,
      fim: _fim,
      status: _status,
      observacoes: _obs.text.trim().isEmpty ? null : _obs.text.trim(),
    );
    final ok = _isEdit ? await provider.update(draft) : await provider.create(draft);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok == null) {
      showErrorToast(context, message: provider.error ?? 'Falha ao salvar');
      return;
    }
    showSuccessToast(context, message: 'Agenda salva');
    Navigator.pop(context);
  }

  Future<void> _abrirAtendimento() async {
    final id = widget.existing?.id;
    if (id == null) return;
    setState(() => _loading = true);
    final provider = context.read<AgendaProvider>();
    final ok = await provider.abrirAtendimento(id);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      showErrorToast(context, message: provider.error ?? 'Não foi possível abrir atendimento');
      return;
    }
    showSuccessToast(context, message: 'Atendimento aberto');
    Navigator.pop(context);
  }

  Future<void> _excluir() async {
    final id = widget.existing?.id;
    if (id == null) return;
    final conf = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir agenda?'),
        content: Text('Agenda #$id'),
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
    setState(() => _loading = true);
    final ok = await context.read<AgendaProvider>().delete(id);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      showErrorToast(context, message: context.read<AgendaProvider>().error ?? 'Erro');
      return;
    }
    showSuccessToast(context, message: 'Excluída');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd/MM/yyyy HH:mm');
    return AlertDialog(
      title: Text(_isEdit ? 'Agenda #${widget.existing!.id}' : 'Nova agenda'),
      content: SizedBox(
        width: 420,
        child: _loadingLists
            ? const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()))
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: _profissionalId,
                      decoration: const InputDecoration(labelText: 'Profissional', border: OutlineInputBorder()),
                      items: _profissionais
                          .map((c) => DropdownMenuItem(value: c.id, child: Text('${c.id} · ${c.nome}')))
                          .toList(),
                      onChanged: (v) => setState(() => _profissionalId = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _pacienteId,
                      decoration: const InputDecoration(labelText: 'Paciente', border: OutlineInputBorder()),
                      items: _pacientes
                          .map((c) => DropdownMenuItem(value: c.id, child: Text('${c.id} · ${c.nome}')))
                          .toList(),
                      onChanged: (v) => setState(() => _pacienteId = v),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Início'),
                      subtitle: Text(df.format(_inicio)),
                      trailing: const Icon(Icons.schedule),
                      onTap: () => _pickDateTime(isInicio: true),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Fim'),
                      subtitle: Text(df.format(_fim)),
                      trailing: const Icon(Icons.schedule),
                      onTap: () => _pickDateTime(isInicio: false),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                      items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) => setState(() => _status = v ?? 'agendado'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _obs,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Observações',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
      ),
      actions: [
        if (_isEdit) ...[
          TextButton(
            onPressed: _loading ? null : _excluir,
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Excluir'),
          ),
          TextButton(
            onPressed: _loading ? null : _abrirAtendimento,
            child: const Text('Abrir atendimento'),
          ),
        ],
        TextButton(onPressed: _loading ? null : () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: _loading || _loadingLists ? null : _salvar,
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(_isEdit ? 'Salvar' : 'Criar'),
        ),
      ],
    );
  }
}
