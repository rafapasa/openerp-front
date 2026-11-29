import 'package:flutter/material.dart';
import 'package:front_openerp/data/models/agenda_model.dart';
import 'package:front_openerp/data/services/agenda_service.dart';

class AgendaProvider extends ChangeNotifier {
  final AgendaService _service;

  List<AgendaModel> _itens = [];
  bool _loading = false;
  String? _error;
  DateTime _dia = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  int? _profissionalFiltro;

  AgendaProvider(this._service);

  List<AgendaModel> get itens => _itens;
  bool get isLoading => _loading;
  String? get error => _error;
  DateTime get dia => _dia;
  int? get profissionalFiltro => _profissionalFiltro;

  List<AgendaModel> get doDia {
    return _itens.where((a) {
      final sameDay = a.inicio.year == _dia.year && a.inicio.month == _dia.month && a.inicio.day == _dia.day;
      if (!sameDay) return false;
      if (_profissionalFiltro != null && a.profissionalClienteId != _profissionalFiltro) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
  }

  void setDia(DateTime d) {
    _dia = DateTime(d.year, d.month, d.day);
    notifyListeners();
    load();
  }

  void setProfissionalFiltro(int? id) {
    _profissionalFiltro = id;
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final inicio = _dia.toIso8601String();
      final fim = _dia.add(const Duration(days: 1)).toIso8601String();
      final filters = <String, dynamic>{
        // back usa filtros dinâmicos; nomes comuns
        'inicio_gte': inicio,
        'inicio_lt': fim,
        if (_profissionalFiltro != null) 'profissional_cliente_id': _profissionalFiltro,
      };
      final res = await _service.list(page: 1, limit: 200, filters: filters);
      _itens = res.data;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  bool temSobreposicao(AgendaModel candidata, {int? excludeId}) {
    for (final a in _itens) {
      if (excludeId != null && a.id == excludeId) continue;
      if (candidata.conflitaCom(a, excludeId: excludeId)) return true;
    }
    return false;
  }

  Future<AgendaModel?> create(AgendaModel draft) async {
    if (temSobreposicao(draft)) {
      _error = 'Profissional já possui agendamento neste horário';
      notifyListeners();
      return null;
    }
    try {
      final criado = await _service.create(draft.toCreateJson());
      _itens = [..._itens, criado];
      notifyListeners();
      return criado;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<AgendaModel?> update(AgendaModel agenda) async {
    if (temSobreposicao(agenda, excludeId: agenda.id)) {
      _error = 'Profissional já possui agendamento neste horário';
      notifyListeners();
      return null;
    }
    try {
      final upd = await _service.update(agenda.id, agenda.toUpdateJson());
      final i = _itens.indexWhere((x) => x.id == agenda.id);
      if (i >= 0) {
        _itens = [..._itens]..[i] = upd;
      }
      notifyListeners();
      return upd;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Reagenda por drag-and-drop (mesmo profissional, nova janela).
  Future<bool> reagendar(AgendaModel agenda, DateTime novoInicio) async {
    final dur = agenda.duracao;
    final novoFim = novoInicio.add(dur);
    final draft = agenda.copyWith(inicio: novoInicio, fim: novoFim);
    final ok = await update(draft);
    return ok != null;
  }

  Future<bool> delete(int id) async {
    try {
      await _service.delete(id);
      _itens = _itens.where((a) => a.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> abrirAtendimento(int agendaId) async {
    try {
      await _service.abrirAtendimento(agendaId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
