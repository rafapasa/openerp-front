import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/data/models/agenda_model.dart';
import 'package:openerp_front/data/services/agenda_service.dart';

enum AgendaViewMode { dia, semana, mes }

class AgendaProvider extends ChangeNotifier {
  final AgendaService _service;

  List<AgendaModel> _itens = [];
  bool _loading = false;
  String? _error;

  /// Filtros obrigatórios para listar.
  DateTime _dataInicio = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  DateTime _dataFim = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  int? _profissionalFiltro;

  AgendaViewMode _viewMode = AgendaViewMode.dia;
  /// Âncora de navegação (dia/semana/mês).
  DateTime _ancora = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  static const int maxPeriodoDias = 30;

  AgendaProvider(this._service);

  List<AgendaModel> get itens => _itens;
  bool get isLoading => _loading;
  String? get error => _error;
  DateTime get dataInicio => _dataInicio;
  DateTime get dataFim => _dataFim;
  int? get profissionalFiltro => _profissionalFiltro;
  AgendaViewMode get viewMode => _viewMode;
  DateTime get ancora => _ancora;

  /// Compat: “dia” ativo na grade diária.
  DateTime get dia => _ancora;

  bool get filtrosValidos {
    if (_profissionalFiltro == null) return false;
    if (_dataFim.isBefore(_dataInicio)) return false;
    final dias = _dataFim.difference(_dataInicio).inDays + 1;
    return dias >= 1 && dias <= maxPeriodoDias;
  }

  String? get filtroErro {
    if (_profissionalFiltro == null) return 'Selecione o profissional';
    if (_dataFim.isBefore(_dataInicio)) return 'Data fim deve ser ≥ data início';
    final dias = _dataFim.difference(_dataInicio).inDays + 1;
    if (dias > maxPeriodoDias) return 'Período máximo: $maxPeriodoDias dias';
    return null;
  }

  List<AgendaModel> get filtrados {
    if (!filtrosValidos) return [];
    return _itens.where((a) {
      final d = DateTime(a.inicio.year, a.inicio.month, a.inicio.day);
      if (d.isBefore(_dataInicio) || d.isAfter(_dataFim)) return false;
      if (a.profissionalClienteId != _profissionalFiltro) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
  }

  List<AgendaModel> doDia([DateTime? ref]) {
    final r = ref ?? _ancora;
    return filtrados.where((a) {
      return a.inicio.year == r.year && a.inicio.month == r.month && a.inicio.day == r.day;
    }).toList();
  }

  void setViewMode(AgendaViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
  }

  void setAncora(DateTime d) {
    _ancora = DateTime(d.year, d.month, d.day);
    notifyListeners();
  }

  void setDia(DateTime d) => setAncora(d);

  /// Define período (máx. 30 dias). Retorna mensagem de erro ou null.
  String? setPeriodo(DateTime inicio, DateTime fim) {
    final i = DateTime(inicio.year, inicio.month, inicio.day);
    final f = DateTime(fim.year, fim.month, fim.day);
    if (f.isBefore(i)) return 'Data fim deve ser ≥ data início';
    final dias = f.difference(i).inDays + 1;
    if (dias > maxPeriodoDias) return 'Período máximo: $maxPeriodoDias dias';
    _dataInicio = i;
    _dataFim = f;
    if (_ancora.isBefore(i) || _ancora.isAfter(f)) {
      _ancora = i;
    }
    notifyListeners();
    load();
    return null;
  }

  void setDataInicio(DateTime d) {
    final i = DateTime(d.year, d.month, d.day);
    var f = _dataFim;
    if (f.isBefore(i)) f = i;
    if (f.difference(i).inDays + 1 > maxPeriodoDias) {
      f = i.add(const Duration(days: maxPeriodoDias - 1));
    }
    _dataInicio = i;
    _dataFim = f;
    if (_ancora.isBefore(i) || _ancora.isAfter(f)) _ancora = i;
    notifyListeners();
    load();
  }

  void setDataFim(DateTime d) {
    final f = DateTime(d.year, d.month, d.day);
    var i = _dataInicio;
    if (f.isBefore(i)) i = f;
    if (f.difference(i).inDays + 1 > maxPeriodoDias) {
      i = f.subtract(const Duration(days: maxPeriodoDias - 1));
    }
    _dataInicio = i;
    _dataFim = f;
    if (_ancora.isBefore(i) || _ancora.isAfter(f)) _ancora = i;
    notifyListeners();
    load();
  }

  void setProfissionalFiltro(int? id) {
    _profissionalFiltro = id;
    notifyListeners();
    load();
  }

  Future<void> load() async {
    if (!filtrosValidos) {
      _itens = [];
      _error = null;
      _loading = false;
      notifyListeners();
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final inicio = DateTime(_dataInicio.year, _dataInicio.month, _dataInicio.day).toUtc().toIso8601String();
      final fim = DateTime(_dataFim.year, _dataFim.month, _dataFim.day, 23, 59, 59).toUtc().toIso8601String();
      final filters = <String, dynamic>{
        'de': inicio,
        'ate': fim,
        'profissional_id': _profissionalFiltro,
      };
      final res = await _service.list(page: 1, limit: 500, filters: filters);
      _itens = res.data;
    } catch (e) {
      _error = e.toString();
      _itens = [];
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

  Future<bool> reagendar(AgendaModel agenda, DateTime novoInicio) async {
    final draft = agenda.copyWith(inicio: novoInicio, fim: novoInicio.add(agenda.duracao));
    return await update(draft) != null;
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

  /// Segunda-feira da semana da âncora.
  DateTime get inicioSemana {
    final wd = _ancora.weekday; // 1=seg .. 7=dom
    return _ancora.subtract(Duration(days: wd - 1));
  }

  List<DateTime> get diasSemana =>
      List.generate(7, (i) => inicioSemana.add(Duration(days: i)));
}
