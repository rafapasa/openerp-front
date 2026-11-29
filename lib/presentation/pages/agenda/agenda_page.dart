// Agenda: grade do dia + drag-and-drop + clique para criar/editar.
import 'package:flutter/material.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
import 'package:openerp_front/data/models/agenda_model.dart';
import 'package:openerp_front/presentation/pages/agenda/agenda_form_dialog.dart';
import 'package:openerp_front/presentation/providers/agenda_provider.dart';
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
  static const double _slotHeight = 56;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AgendaProvider>().load();
    });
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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgendaProvider>();
    final dia = provider.dia;
    final df = DateFormat('dd/MM/yyyy');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => provider.setDia(dia.subtract(const Duration(days: 1))),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: dia,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) provider.setDia(picked);
                    },
                    child: Text(
                      df.format(dia),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => provider.setDia(dia.add(const Duration(days: 1))),
                  icon: const Icon(Icons.chevron_right),
                ),
                IconButton(
                  tooltip: 'Hoje',
                  onPressed: () => provider.setDia(DateTime.now()),
                  icon: const Icon(Icons.today_outlined),
                ),
                IconButton(
                  tooltip: 'Atualizar',
                  onPressed: provider.load,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          if (provider.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(provider.error!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
            ),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: _slots,
                    itemBuilder: (context, index) {
                      final slotStart = _slotTime(dia, index);
                      final label = DateFormat('HH:mm').format(slotStart);
                      final noSlot = provider.doDia.where((a) {
                        return a.inicio.hour == slotStart.hour && a.inicio.minute == slotStart.minute;
                      }).toList();

                      return DragTarget<AgendaModel>(
                        onWillAcceptWithDetails: (details) {
                          final a = details.data;
                          final draft = a.copyWith(
                            inicio: slotStart,
                            fim: slotStart.add(a.duracao),
                          );
                          return !provider.temSobreposicao(draft, excludeId: a.id);
                        },
                        onAcceptWithDetails: (details) => _onDrop(details.data, slotStart),
                        builder: (context, candidate, rejected) {
                          final highlight = candidate.isNotEmpty;
                          return InkWell(
                            onTap: noSlot.isEmpty
                                ? () => showAgendaFormDialog(context, slotInicio: slotStart)
                                : null,
                            child: Container(
                              height: _slotHeight,
                              margin: const EdgeInsets.only(bottom: 4),
                              decoration: BoxDecoration(
                                color: highlight ? AppColors.primary.withValues(alpha: 0.08) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: highlight ? AppColors.primary : AppColors.border,
                                ),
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
                                            children: [
                                              for (final a in noSlot)
                                                LongPressDraggable<AgendaModel>(
                                                  data: a,
                                                  feedback: Material(
                                                    elevation: 6,
                                                    borderRadius: BorderRadius.circular(8),
                                                    child: _AgendaChip(
                                                      agenda: a,
                                                      color: _statusColor(a.status),
                                                      width: 160,
                                                    ),
                                                  ),
                                                  childWhenDragging: Opacity(
                                                    opacity: 0.35,
                                                    child: _AgendaChip(
                                                      agenda: a,
                                                      color: _statusColor(a.status),
                                                    ),
                                                  ),
                                                  child: GestureDetector(
                                                    onTap: () => showAgendaFormDialog(context, existing: a),
                                                    child: _AgendaChip(
                                                      agenda: a,
                                                      color: _statusColor(a.status),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAgendaFormDialog(context, slotInicio: DateTime.now()),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo'),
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
          Text(
            agenda.status,
            style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}
