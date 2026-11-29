import 'package:flutter/material.dart';
import 'package:front_openerp/data/models/atendimento_model.dart';
import 'package:front_openerp/data/services/atendimento_service.dart';

class AtendimentoProvider extends ChangeNotifier {
  final AtendimentoService _service;

  List<AtendimentoModel> _itens = [];
  bool _loading = false;
  String? _error;
  int _page = 1;
  bool _hasMore = true;

  AtendimentoProvider(this._service);

  List<AtendimentoModel> get itens => _itens;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get hasMore => _hasMore;

  Future<void> load({bool force = false}) async {
    _page = 1;
    _hasMore = true;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _service.list(page: 1, limit: 30);
      _itens = res.data;
      _hasMore = res.page < res.pages;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loading) return;
    _loading = true;
    notifyListeners();
    try {
      final next = _page + 1;
      final res = await _service.list(page: next, limit: 30);
      _itens = [..._itens, ...res.data];
      _page = next;
      _hasMore = res.page < res.pages;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }
}
