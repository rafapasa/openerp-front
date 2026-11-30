import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
import 'package:openerp_front/data/services/clinica_service.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:provider/provider.dart';

class ClientePerfilClinicaTab extends StatefulWidget {
  final int clienteId;
  const ClientePerfilClinicaTab({super.key, required this.clienteId});

  @override
  State<ClientePerfilClinicaTab> createState() => _ClientePerfilClinicaTabState();
}

class _ClientePerfilClinicaTabState extends State<ClientePerfilClinicaTab> {
  bool _loading = true;
  bool _salvando = false;
  bool _existe = false;
  String? _error;

  final _convenio = TextEditingController();
  final _carteirinha = TextEditingController();
  final _alergias = TextEditingController();
  final _medicamentos = TextEditingController();
  final _condicoes = TextEditingController();
  final _historico = TextEditingController();
  final _obs = TextEditingController();
  final _emergNome = TextEditingController();
  final _emergFone = TextEditingController();
  final _emergParentesco = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    for (final c in [
      _convenio,
      _carteirinha,
      _alergias,
      _medicamentos,
      _condicoes,
      _historico,
      _obs,
      _emergNome,
      _emergFone,
      _emergParentesco,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final svc = context.read<ClinicaService>();
    final p = await svc.getPerfil(widget.clienteId);
    if (!mounted) return;
    setState(() {
      _existe = p != null;
      _loading = false;
      if (p != null) {
        _convenio.text = p.convenio ?? '';
        _carteirinha.text = p.numeroCarteirinha ?? '';
        _alergias.text = p.alergias ?? '';
        _medicamentos.text = p.medicamentos ?? '';
        _condicoes.text = p.condicoes ?? '';
        _historico.text = p.historicoMedico ?? '';
        _obs.text = p.observacoes ?? '';
        _emergNome.text = p.contatoEmergenciaNome ?? '';
        _emergFone.text = p.contatoEmergenciaTelefone ?? '';
        _emergParentesco.text = p.contatoEmergenciaParentesco ?? '';
      }
    });
  }

  Map<String, dynamic> _body() => {
        'convenio': _convenio.text.trim(),
        'numero_carteirinha': _carteirinha.text.trim(),
        'alergias': _alergias.text.trim(),
        'medicamentos': _medicamentos.text.trim(),
        'condicoes': _condicoes.text.trim(),
        'historico_medico': _historico.text.trim(),
        'observacoes': _obs.text.trim(),
        'contato_emergencia_nome': _emergNome.text.trim(),
        'contato_emergencia_telefone': _emergFone.text.trim(),
        'contato_emergencia_parentesco': _emergParentesco.text.trim(),
        'status': 'ativo',
      };

  Future<void> _salvar() async {
    setState(() => _salvando = true);
    try {
      final svc = context.read<ClinicaService>();
      final body = _body();
      if (_existe) {
        await svc.updatePerfil(widget.clienteId, body);
      } else {
        await svc.createPerfil(widget.clienteId, body);
      }
      if (!mounted) return;
      setState(() {
        _existe = true;
        _salvando = false;
      });
      showSuccessToast(context, message: 'Perfil clínico salvo');
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      showErrorToast(context, message: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    if (_error != null) return Center(child: Text(_error!));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!_existe)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Nenhum perfil clínico cadastrado. Preencha e salve.',
              style: TextStyle(color: AppColors.textGrey),
            ),
          ),
        _f('Convênio', _convenio),
        _f('Nº carteirinha', _carteirinha),
        _f('Alergias', _alergias, maxLines: 2),
        _f('Medicamentos', _medicamentos, maxLines: 2),
        _f('Condições', _condicoes, maxLines: 2),
        _f('Histórico médico', _historico, maxLines: 3),
        _f('Observações', _obs, maxLines: 2),
        const SizedBox(height: 8),
        const Text('Contato de emergência', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        _f('Nome', _emergNome),
        _f('Telefone', _emergFone),
        _f('Parentesco', _emergParentesco),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _salvando ? null : _salvar,
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: _salvando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(_existe ? 'Salvar' : 'Criar perfil'),
        ),
      ],
    );
  }

  Widget _f(String label, TextEditingController c, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }
}
