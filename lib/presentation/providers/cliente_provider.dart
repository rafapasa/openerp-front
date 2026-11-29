// lib/presentation/providers/cliente_provider.dart
import 'package:flutter/material.dart';
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/data/repositories/repositories.dart';

class ClienteProvider extends ChangeNotifier {
  final ClienteRepository _clienteRepository;

  List<ClienteModel> _clientes = [];
  PaginatedResponse<ClienteModel>? _paginatedResponse;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;

  String? _nomeFilter;
  String? _telefoneFilter;
  Map<String, dynamic>? _extraFilters;

  List<ClienteModel> get clientes => _clientes;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;
  int get total => _paginatedResponse?.total ?? 0;
  int get currentPage => _currentPage;
  int get totalPages => _paginatedResponse?.pages ?? 0;

  String? get nomeFilter => _nomeFilter;
  String? get telefoneFilter => _telefoneFilter;
  Map<String, dynamic>? get extraFilters => _extraFilters;

  ClienteProvider(this._clienteRepository);

  Future<void> loadClientes({
    bool forceRefresh = false,
    String? nome,
    String? telefone,
    Map<String, dynamic>? extraFilters,
  }) async {
    _nomeFilter = nome;
    _telefoneFilter = telefone;
    if (extraFilters != null) {
      _extraFilters = Map<String, dynamic>.from(extraFilters);
    }

    _currentPage = 1;
    _clientes = [];
    _hasMore = true;

    _setLoading(true);

    try {
      final response = await _clienteRepository.getClientes(
        page: _currentPage,
        limit: 20,
        nome: _nomeFilter,
        telefone: _telefoneFilter,
        extraFilters: _extraFilters,
        forceRefresh: forceRefresh,
      );

      _paginatedResponse = response;
      _clientes = response.data;
      _hasMore = response.page < response.pages;
      _clearError();
    } catch (e) {
      _error = e.toString();
    }

    _setLoading(false);
  }

  /// Define filtros de papel (eh_paciente etc.) e recarrega.
  Future<void> setRoleFilters(Map<String, dynamic>? filters) async {
    _extraFilters = filters == null ? null : Map<String, dynamic>.from(filters);
    await loadClientes(forceRefresh: true, nome: _nomeFilter, telefone: _telefoneFilter, extraFilters: _extraFilters);
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final response = await _clienteRepository.getClientes(
        page: nextPage,
        limit: 20,
        nome: _nomeFilter,
        telefone: _telefoneFilter,
        extraFilters: _extraFilters,
      );

      _paginatedResponse = response;
      _clientes.addAll(response.data);
      _currentPage = nextPage;
      _hasMore = response.page < response.pages;
      _clearError();
    } catch (e) {
      _error = e.toString();
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  Future<ClienteModel?> getClienteById(int id) async {
    try {
      try {
        final cached = _clientes.firstWhere((c) => c.id == id);
        return cached;
      } catch (_) {
        final cliente = await _clienteRepository.getClienteById(id);
        if (!_clientes.any((c) => c.id == id)) {
          _clientes.insert(0, cliente);
          notifyListeners();
        }
        return cliente;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> refreshClientes() async {
    await loadClientes(
      forceRefresh: true,
      nome: _nomeFilter,
      telefone: _telefoneFilter,
      extraFilters: _extraFilters,
    );
  }

  Future<void> searchByNome(String nome) async {
    await loadClientes(forceRefresh: true, nome: nome, extraFilters: _extraFilters);
  }

  Future<void> searchByTelefone(String telefone) async {
    await loadClientes(forceRefresh: true, telefone: telefone, extraFilters: _extraFilters);
  }

  void clearFilters() {
    _nomeFilter = null;
    _telefoneFilter = null;
    notifyListeners();
  }

  Future<void> clearCache() async {
    await _clienteRepository.clearCache();
    _clientes = [];
    _paginatedResponse = null;
    notifyListeners();
  }

  Future<List<EnderecoModel>> listarEnderecos(int clienteId) async {
    try {
      return await _clienteRepository.getEnderecosByCliente(clienteId);
    } catch (_) {
      return [];
    }
  }

  Future<ClienteModel?> createCliente({
    required String nome,
    required String telefone,
    String? nomePerfil,
    String? email,
    String? inscricaoFederal,
    Map<String, dynamic>? endereco,
    bool? ehPaciente,
    bool? ehProfissional,
    bool? ehFuncionario,
    bool? ehFornecedor,
  }) async {
    try {
      final criado = await _clienteRepository.createCliente(
        nome: nome,
        telefone: telefone,
        nomePerfil: nomePerfil,
        email: email,
        inscricaoFederal: inscricaoFederal,
        ehPaciente: ehPaciente,
        ehProfissional: ehProfissional,
        ehFuncionario: ehFuncionario,
        ehFornecedor: ehFornecedor,
      );
      if (endereco != null && criado.id > 0) {
        try {
          await _clienteRepository.createEndereco(criado.id, endereco);
        } catch (_) {}
      }
      _clientes = [criado, ..._clientes];
      notifyListeners();
      return criado;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<ClienteModel?> updateCliente(
    int id, {
    required String nome,
    required String telefone,
    String? nomePerfil,
    String? email,
    String? inscricaoFederal,
  }) async {
    try {
      final payload = <String, dynamic>{
        'nome': nome,
        'telefone': telefone,
        if (nomePerfil != null && nomePerfil.isNotEmpty) 'nome_perfil': nomePerfil,
        if (email != null && email.isNotEmpty) 'email': email,
        if (inscricaoFederal != null && inscricaoFederal.isNotEmpty) 'inscricao_federal': inscricaoFederal,
      };
      final atualizado = await _clienteRepository.updateCliente(id, payload);
      final index = _clientes.indexWhere((c) => c.id == id);
      if (index != -1) {
        _clientes[index] = atualizado;
        notifyListeners();
      }
      return atualizado;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<EnderecoModel?> criarEndereco(int clienteId, Map<String, dynamic> payload) async {
    try {
      final criado = await _clienteRepository.createEndereco(clienteId, payload);
      notifyListeners();
      return criado;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<EnderecoModel?> editarEndereco(int clienteId, int enderecoId, Map<String, dynamic> payload) async {
    try {
      final atualizado = await _clienteRepository.updateEndereco(clienteId, enderecoId, payload);
      notifyListeners();
      return atualizado;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> excluirEndereco(int clienteId, int enderecoId) async {
    try {
      await _clienteRepository.deleteEndereco(clienteId, enderecoId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> definirEnderecoPrincipal(int clienteId, int enderecoId) async {
    try {
      await _clienteRepository.setEnderecoPrincipal(clienteId, enderecoId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
