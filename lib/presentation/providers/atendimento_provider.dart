import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/data/models/atendimento_model.dart';
import 'package:openerp_front/data/services/atendimento_service.dart';

class AtendimentoProvider extends ChangeNotifier {
  final AtendimentoService _service;

  List<AtendimentoModel> _itens = [];
  bool _loading = false;
  String? _error;
  int _page = 1;
  bool _hasMore = true;
  int? _pacienteId;

  AtendimentoProvider(this._service);

  List<AtendimentoModel> get itens => _itens;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get hasMore => _hasMore;
  int? get pacienteId => _pacienteId;

  void setPaciente(int? id) {
    _pacienteId = id;
    _itens = [];
    _error = null;
    notifyListeners();
    if (id != null) load(force: true);
  }

  Future<void> load({bool force = false}) async {
    if (_pacienteId == null) {
      _itens = [];
      _error = null;
      _loading = false;
      notifyListeners();
      return;
    }
    _page = 1;
    _hasMore = true;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _service.list(pacienteId: _pacienteId!, page: 1, limit: 30);
      _itens = res.data;
      _hasMore = res.page < res.pages;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_pacienteId == null || !_hasMore || _loading) return;
    _loading = true;
    notifyListeners();
    try {
      final next = _page + 1;
      final res = await _service.list(pacienteId: _pacienteId!, page: next, limit: 30);
      _itens = [..._itens, ...res.data];
      _page = next;
      _hasMore = res.page < res.pages;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<AtendimentoModel?> getById(int id) async {
    try {
      return await _service.getById(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> finalizar(int id) async {
    try {
      final upd = await _service.finalizar(id);
      final i = _itens.indexWhere((a) => a.id == id);
      if (i >= 0) {
        _itens = [..._itens]..[i] = upd;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
