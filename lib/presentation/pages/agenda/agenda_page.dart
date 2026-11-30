// Agenda: dia / semana / mês (estilo Google) + filtros profissional e período.
import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
import 'package:openerp_front/data/models/agenda_model.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/presentation/pages/agenda/agenda_form_dialog.dart';
import 'package:openerp_front/presentation/providers/agenda_provider.dart';
import 'package:openerp_front/presentation/providers/auth_provider.dart';
import 'package:openerp_front/presentation/providers/cliente_provider.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  static const int _horaInicio = 7;
  static const int _horaFim = 21;
  static const double _slotHeight = 48;

  List<ClienteModel> _profissionais = [];
  bool _loadingProfs = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final cp = context.read<ClienteProvider>();
    await cp.loadClientes(forceRefresh: true, extraFilters: {'eh_profissional': true});
    if (!mounted) return;
    setState(() {
      _profissionais = List<ClienteModel>.from(cp.clientes);
      _loadingProfs = false;
    });
    final prov = context.read<AgendaProvider>();
    if (prov.profissionalFiltro == null && _profissionais.length == 1) {
      prov.setProfissionalFiltro(_profissionais.first.id);
    }
    // Dados só após clicar em Buscar.
  }

  bool get _isAdmin {
    final role = context.read<AuthProvider>().usuario?.role?.toLowerCase() ?? '';
    return role == 'admin';
  }

  int get _slots => (_horaFim - _horaInicio) * 2;

  DateTime _slotTime(DateTime dia, int index) {
    final minutes = (_horaInicio * 60) + (index * 30);
    return DateTime(dia.year, dia.month, dia.day, minutes ~/ 60, minutes % 60);
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'confirmado':
        return AppColors.success;
      case 'realizado':
        return const Color(0xFF0EA5E9);
      case 'cancelado':
      case 'faltou':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  Future<void> _pickDate({
    required DateTime initial,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _onDrop(AgendaModel agenda, DateTime novoInicio) async {
    final provider = context.read<AgendaProvider>();
    final ok = await provider.reagendar(agenda, novoInicio);
    if (!mounted) return;
    if (ok) {
      showSavedSnack(context, message: 'Horário atualizado');
    } else {
      showSavedSnack(context, message: provider.error ?? 'Não foi possível reagendar');
    }
  }

  void _navPrev(AgendaProvider p) {
    switch (p.viewMode) {
      case AgendaViewMode.dia:
        p.setAncora(p.ancora.subtract(const Duration(days: 1)));
        break;
      case AgendaViewMode.semana:
        p.setAncora(p.ancora.subtract(const Duration(days: 7)));
        break;
      case AgendaViewMode.mes:
        p.setAncora(DateTime(p.ancora.year, p.ancora.month - 1, 1));
        break;
    }
  }

  void _navNext(AgendaProvider p) {
    switch (p.viewMode) {
      case AgendaViewMode.dia:
        p.setAncora(p.ancora.add(const Duration(days: 1)));
        break;
      case AgendaViewMode.semana:
        p.setAncora(p.ancora.add(const Duration(days: 7)));
        break;
      case AgendaViewMode.mes:
        p.setAncora(DateTime(p.ancora.year, p.ancora.month + 1, 1));
        break;
    }
  }

  String _tituloNav(AgendaProvider p) {
    switch (p.viewMode) {
      case AgendaViewMode.dia:
        return DateFormat('EEE, dd/MM/yyyy').format(p.ancora);
      case AgendaViewMode.semana:
        final i = p.inicioSemana;
        final f = i.add(const Duration(days: 6));
        return '${DateFormat('dd/MM').format(i)} – ${DateFormat('dd/MM/yyyy').format(f)}';
      case AgendaViewMode.mes:
        return DateFormat('MM/yyyy').format(p.ancora);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  double _topFor(DateTime inicio) {
    final minutes = (inicio.hour * 60 + inicio.minute) - (_horaInicio * 60);
    return (minutes / 30) * _slotHeight;
  }

  double _heightFor(AgendaModel a) {
    final mins = a.duracao.inMinutes.clamp(15, 12 * 60);
    return (mins / 30) * _slotHeight;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgendaProvider>();
    final df = DateFormat('dd/MM/yyyy');
    final admin = _isAdmin;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Material(
            color: Colors.white,
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Profissional *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int?>(
                          isExpanded: true,
                          isDense: true,
                          value: provider.profissionalFiltro,
                          hint: Text(_loadingProfs ? 'Carregando...' : 'Selecione'),
                          items: [
                            const DropdownMenuItem<int?>(value: null, child: Text('— selecionar —')),
                            ..._profissionais.map(
                              (c) => DropdownMenuItem<int?>(
                                value: c.id,
                                child: Text('${c.id} · ${c.nome}', overflow: TextOverflow.ellipsis),
                              ),
                            ),
                          ],
                          onChanged: (admin || provider.profissionalFiltro == null)
                              ? (id) => provider.setProfissionalFiltro(id)
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _DateChip(
                      label: 'Início',
                      value: df.format(provider.dataInicio),
                      onTap: () => _pickDate(initial: provider.dataInicio, onPicked: provider.setDataInicio),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _DateChip(
                      label: 'Fim',
                      value: df.format(provider.dataFim),
                      onTap: () => _pickDate(initial: provider.dataFim, onPicked: provider.setDataFim),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: provider.filtrosValidos ? () => provider.load() : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    icon: const Icon(Icons.search, size: 18),
                    label: const Text('Buscar'),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(onPressed: () => _navPrev(provider), icon: const Icon(Icons.chevron_left)),
                Expanded(
                  child: Text(
                    _tituloNav(provider),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
                IconButton(onPressed: () => _navNext(provider), icon: const Icon(Icons.chevron_right)),
                IconButton(
                  tooltip: 'Hoje',
                  onPressed: () {
                    final hoje = DateTime.now();
                    final d = DateTime(hoje.year, hoje.month, hoje.day);
                    provider.setAncora(d);
                    provider.setPeriodo(d, d);
                  },
                  icon: const Icon(Icons.today_outlined),
                ),
                IconButton(
                  tooltip: 'Atualizar',
                  onPressed: provider.filtrosValidos ? provider.load : null,
                  icon: const Icon(Icons.refresh),
                ),
                const SizedBox(width: 4),
                SegmentedButton<AgendaViewMode>(
                  segments: const [
                    ButtonSegment(value: AgendaViewMode.dia, label: Text('Dia'), icon: Icon(Icons.view_day_outlined, size: 16)),
                    ButtonSegment(value: AgendaViewMode.semana, label: Text('Semana'), icon: Icon(Icons.view_week_outlined, size: 16)),
                    ButtonSegment(value: AgendaViewMode.mes, label: Text('Mês'), icon: Icon(Icons.calendar_view_month_outlined, size: 16)),
                  ],
                  selected: {provider.viewMode},
                  onSelectionChanged: (s) => provider.setViewMode(s.first),
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
          if (provider.filtroErro != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(provider.filtroErro!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
            ),
          if (provider.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(provider.error!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
            ),
          Expanded(
            child: !provider.filtrosValidos
                ? const Center(
                    child: Text(
                      'Selecione profissional e período\npara exibir a agenda.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  )
                : provider.isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : switch (provider.viewMode) {
                        AgendaViewMode.dia => _buildDia(provider),
                        AgendaViewMode.semana => _buildSemana(provider),
                        AgendaViewMode.mes => _buildMes(provider),
                      },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: !provider.filtrosValidos
            ? null
            : () => showAgendaFormDialog(
                  context,
                  slotInicio: DateTime(
                    provider.ancora.year,
                    provider.ancora.month,
                    provider.ancora.day,
                    DateTime.now().hour,
                    (DateTime.now().minute ~/ 30) * 30,
                  ),
                ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo'),
      ),
    );
  }

  Widget _buildDia(AgendaProvider provider) {
    final dia = provider.ancora;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _slots,
      itemBuilder: (context, index) {
        final slotStart = _slotTime(dia, index);
        final label = DateFormat('HH:mm').format(slotStart);
        final noSlot = provider.doDia(dia).where((a) {
          return a.inicio.hour == slotStart.hour && a.inicio.minute == slotStart.minute;
        }).toList();

        return DragTarget<AgendaModel>(
          onWillAcceptWithDetails: (details) {
            final a = details.data;
            final draft = a.copyWith(inicio: slotStart, fim: slotStart.add(a.duracao));
            return !provider.temSobreposicao(draft, excludeId: a.id);
          },
          onAcceptWithDetails: (details) => _onDrop(details.data, slotStart),
          builder: (context, candidate, rejected) {
            final highlight = candidate.isNotEmpty;
            return InkWell(
              onTap: noSlot.isEmpty ? () => showAgendaFormDialog(context, slotInicio: slotStart) : null,
              child: Container(
                height: _slotHeight + 8,
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: highlight ? AppColors.primary.withValues(alpha: 0.08) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: highlight ? AppColors.primary : AppColors.border),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                      ),
                    ),
                    Expanded(
                      child: noSlot.isEmpty
                          ? const SizedBox.shrink()
                          : ListView(
                              scrollDirection: Axis.horizontal,
                              children: [for (final a in noSlot) _draggableChip(a)],
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _draggableChip(AgendaModel a) {
    return LongPressDraggable<AgendaModel>(
      data: a,
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(8),
        child: _AgendaChip(agenda: a, color: _statusColor(a.status), width: 160),
      ),
      childWhenDragging: Opacity(
        opacity: 0.35,
        child: _AgendaChip(agenda: a, color: _statusColor(a.status)),
      ),
      child: GestureDetector(
        onTap: () => showAgendaFormDialog(context, existing: a),
        child: _AgendaChip(agenda: a, color: _statusColor(a.status)),
      ),
    );
  }

  Widget _buildSemana(AgendaProvider provider) {
    final dias = provider.diasSemana;
    final hourLabels = List.generate(_horaFim - _horaInicio, (i) => _horaInicio + i);
    const colW = 120.0;
    const timeW = 52.0;
    final totalH = hourLabels.length * _slotHeight * 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: timeW + dias.length * colW,
            height: constraints.maxHeight,
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: timeW),
                    for (final d in dias)
                      SizedBox(
                        width: colW,
                        child: InkWell(
                          onTap: () {
                            provider.setAncora(d);
                            provider.setViewMode(AgendaViewMode.dia);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              border: const Border(bottom: BorderSide(color: AppColors.border)),
                              color: _isSameDay(d, DateTime.now())
                                  ? AppColors.primary.withValues(alpha: 0.08)
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Text(DateFormat('E').format(d),
                                    style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                                Text(
                                  '${d.day}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                    color: _isSameDay(d, DateTime.now()) ? AppColors.primary : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      height: totalH,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: timeW,
                            child: Column(
                              children: [
                                for (final h in hourLabels)
                                  SizedBox(
                                    height: _slotHeight * 2,
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      child: Text(
                                        '${h.toString().padLeft(2, '0')}:00',
                                        style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          for (final d in dias)
                            SizedBox(
                              width: colW,
                              height: totalH,
                              child: Stack(
                                children: [
                                  Column(
                                    children: [
                                      for (var i = 0; i < hourLabels.length * 2; i++)
                                        Container(
                                          height: _slotHeight,
                                          decoration: BoxDecoration(
                                            border: Border(
                                              top: BorderSide(
                                                color: AppColors.border.withValues(alpha: i.isEven ? 0.9 : 0.35),
                                              ),
                                              right: const BorderSide(color: AppColors.border),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  Positioned.fill(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.translucent,
                                      onTapUp: (details) {
                                        final y = details.localPosition.dy;
                                        final slotIndex = (y / _slotHeight).floor().clamp(0, _slots - 1);
                                        showAgendaFormDialog(context, slotInicio: _slotTime(d, slotIndex));
                                      },
                                    ),
                                  ),
                                  for (final a in provider.doDia(d))
                                    Positioned(
                                      top: _topFor(a.inicio),
                                      left: 2,
                                      right: 2,
                                      height: _heightFor(a).clamp(22.0, totalH),
                                      child: GestureDetector(
                                        onTap: () => showAgendaFormDialog(context, existing: a),
                                        child: _WeekEventBlock(agenda: a, color: _statusColor(a.status)),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMes(AgendaProvider provider) {
    final first = DateTime(provider.ancora.year, provider.ancora.month, 1);
    final daysInMonth = DateTime(provider.ancora.year, provider.ancora.month + 1, 0).day;
    final startWeekday = first.weekday;
    final cells = <DateTime?>[];
    for (var i = 1; i < startWeekday; i++) {
      cells.add(null);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(first.year, first.month, d));
    }
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    const weekdays = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textGrey),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 0.85,
            ),
            itemCount: cells.length,
            itemBuilder: (context, i) {
              final day = cells[i];
              if (day == null) {
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }
              final events = provider.doDia(day);
              final inRange = !day.isBefore(provider.dataInicio) && !day.isAfter(provider.dataFim);
              final isToday = _isSameDay(day, DateTime.now());

              return InkWell(
                onTap: () {
                  provider.setAncora(day);
                  provider.setViewMode(AgendaViewMode.dia);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isToday ? AppColors.primary : AppColors.border,
                      width: isToday ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: isToday
                              ? const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)
                              : null,
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isToday
                                  ? Colors.white
                                  : inRange
                                      ? AppColors.textDark
                                      : AppColors.textGrey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Expanded(
                        child: !inRange
                            ? const SizedBox.shrink()
                            : ListView(
                                children: [
                                  for (final a in events.take(3))
                                    Container(
                                      margin: const EdgeInsets.only(bottom: 2),
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: _statusColor(a.status).withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '${DateFormat('HH:mm').format(a.inicio)} #${a.pacienteClienteId}',
                                        style: TextStyle(
                                          fontSize: 9,
                                          color: _statusColor(a.status),
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  if (events.length > 3)
                                    Text(
                                      '+${events.length - 3} mais',
                                      style: const TextStyle(fontSize: 9, color: AppColors.textGrey),
                                    ),
                                ],
                              ),
                      ),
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

class _DateChip extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateChip({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: '',
          border: OutlineInputBorder(),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$label: $value', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 6),
            const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}

class _AgendaChip extends StatelessWidget {
  final AgendaModel agenda;
  final Color color;
  final double? width;

  const _AgendaChip({required this.agenda, required this.color, this.width});

  @override
  Widget build(BuildContext context) {
    final hora = DateFormat('HH:mm').format(agenda.inicio);
    return Container(
      width: width ?? 140,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$hora · #${agenda.pacienteClienteId}',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
            overflow: TextOverflow.ellipsis,
          ),
          Text(agenda.status, style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
        ],
      ),
    );
  }
}

class _WeekEventBlock extends StatelessWidget {
  final AgendaModel agenda;
  final Color color;

  const _WeekEventBlock({required this.agenda, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '${DateFormat('HH:mm').format(agenda.inicio)} #${agenda.pacienteClienteId}',
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
      ),
    );
  }
}
