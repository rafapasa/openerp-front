// lib/data/repositories/cliente_repository.dart
import 'package:openerp_front/data/models/models.dart';
import 'package:openerp_front/data/repositories/local_storage.dart';
import 'package:openerp_front/data/services/services.dart';

class ClienteRepository {
  final ClienteService _clienteService;

  ClienteRepository(this._clienteService);

  Future<PaginatedResponse<ClienteModel>> getClientes({
    int page = 1,
    int limit = 20,
    String? nome,
    String? telefone,
    Map<String, dynamic>? extraFilters,
    bool forceRefresh = false,
  }) async {
    final hasExtra = extraFilters != null && extraFilters.isNotEmpty;
    if (!forceRefresh &&
        page == 1 &&
        nome == null &&
        telefone == null &&
        !hasExtra &&
        LocalStorage.isCacheValid(LocalStorage.clientesKey)) {
      final cached = LocalStorage.getData<List<dynamic>>(LocalStorage.clientesKey);
      if (cached != null) {
        final data = cached.map((e) => ClienteModel.fromJson(e as Map<String, dynamic>)).toList();
        return PaginatedResponse<ClienteModel>(data: data, total: data.length, page: 1, limit: data.length, pages: 1);
      }
    }

    try {
      final clientes = await _clienteService.getClientes(
        page: page,
        limit: limit,
        nome: nome,
        telefone: telefone,
        extraFilters: extraFilters,
      );

      if (page == 1 && nome == null && telefone == null && !hasExtra) {
        await LocalStorage.saveData(LocalStorage.clientesKey, clientes.data.map((e) => e.toJson()).toList());
      }

      return clientes;
    } catch (e) {
      if (page == 1 && !hasExtra) {
        final cached = LocalStorage.getData<List<dynamic>>(LocalStorage.clientesKey);
        if (cached != null) {
          final data = cached.map((e) => ClienteModel.fromJson(e as Map<String, dynamic>)).toList();
          return PaginatedResponse<ClienteModel>(data: data, total: data.length, page: 1, limit: data.length, pages: 1);
        }
      }
      rethrow;
    }
  }

  Future<ClienteModel> getClienteById(int id) async {
    final cached = LocalStorage.getData<List<dynamic>>(LocalStorage.clientesKey);
    if (cached != null) {
      try {
        final cliente = cached.firstWhere((e) => e['id'] == id, orElse: () => null);
        if (cliente != null) {
          return ClienteModel.fromJson(cliente as Map<String, dynamic>);
        }
      } catch (_) {}
    }

    try {
      return await _clienteService.getClienteById(id);
    } catch (e) {
      final cached2 = LocalStorage.getData<List<dynamic>>(LocalStorage.clientesKey);
      if (cached2 != null) {
        final cliente = cached2.firstWhere((e) => e['id'] == id, orElse: () => null);
        if (cliente != null) {
          return ClienteModel.fromJson(cliente as Map<String, dynamic>);
        }
      }
      rethrow;
    }
  }

  Future<List<EnderecoModel>> getEnderecosByCliente(int clienteId) {
    return _clienteService.getEnderecosByCliente(clienteId);
  }

  Future<ClienteModel> createCliente({
    required String nome,
    required String telefone,
    String? nomePerfil,
    String? email,
    String? inscricaoFederal,
    bool? ehPaciente,
    bool? ehProfissional,
    bool? ehFuncionario,
    bool? ehFornecedor,
  }) {
    return _clienteService.createCliente(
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
  }

  Future<EnderecoModel> createEndereco(int clienteId, Map<String, dynamic> body) {
    return _clienteService.createEndereco(clienteId, body);
  }

  Future<ClienteModel> updateCliente(int id, Map<String, dynamic> payload) async {
    final atualizado = await _clienteService.updateCliente(id, payload);
    await LocalStorage.clearCache(LocalStorage.clientesKey);
    return atualizado;
  }

  Future<EnderecoModel> updateEndereco(int clienteId, int enderecoId, Map<String, dynamic> body) {
    return _clienteService.updateEndereco(clienteId, enderecoId, body);
  }

  Future<void> deleteEndereco(int clienteId, int enderecoId) {
    return _clienteService.deleteEndereco(clienteId, enderecoId);
  }

  Future<void> setEnderecoPrincipal(int clienteId, int enderecoId) {
    return _clienteService.setEnderecoPrincipal(clienteId, enderecoId);
  }

  Future<void> clearCache() async {
    await LocalStorage.clearCache(LocalStorage.clientesKey);
  }
}
