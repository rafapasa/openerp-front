import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/core/helpers/snack_helper.dart';
import 'package:openerp_front/data/services/clinica_service.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';
import 'package:provider/provider.dart';

class ClienteProfissionalTab extends StatefulWidget {
  final int clienteId;
  const ClienteProfissionalTab({super.key, required this.clienteId});

  @override
  State<ClienteProfissionalTab> createState() => _ClienteProfissionalTabState();
}

class _ClienteProfissionalTabState extends State<ClienteProfissionalTab> {
  bool _loading = true;
  bool _salvando = false;
  bool _existe = false;

  final _especialidade = TextEditingController();
  final _conselho = TextEditingController();
  final _numero = TextEditingController();
  final _uf = TextEditingController();
  final _obs = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _especialidade.dispose();
    _conselho.dispose();
    _numero.dispose();
    _uf.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final p = await context.read<ClinicaService>().getProfissional(widget.clienteId);
    if (!mounted) return;
    setState(() {
      _existe = p != null;
      _loading = false;
      if (p != null) {
        _especialidade.text = p.especialidade ?? '';
        _conselho.text = p.conselho ?? '';
        _numero.text = p.numeroRegistro ?? '';
        _uf.text = p.ufRegistro ?? '';
        _obs.text = p.observacoes ?? '';
      }
    });
  }

  Future<void> _salvar() async {
    setState(() => _salvando = true);
    try {
      final svc = context.read<ClinicaService>();
      final body = {
        'especialidade': _especialidade.text.trim(),
        'conselho': _conselho.text.trim(),
        'numero_registro': _numero.text.trim(),
        'uf_registro': _uf.text.trim().toUpperCase(),
        'observacoes': _obs.text.trim(),
        'status': 'ativo',
      };
      if (_existe) {
        await svc.updateProfissional(widget.clienteId, body);
      } else {
        await svc.createProfissional(widget.clienteId, body);
      }
      if (!mounted) return;
      setState(() {
        _existe = true;
        _salvando = false;
      });
      showSuccessToast(context, message: 'Perfil profissional salvo');
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      showErrorToast(context, message: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!_existe)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Cadastre o registro profissional (CRM, CRO, etc.).',
              style: TextStyle(color: AppColors.textGrey),
            ),
          ),
        _f('Especialidade', _especialidade),
        _f('Conselho', _conselho),
        _f('Nº registro', _numero),
        _f('UF', _uf),
        _f('Observações', _obs, maxLines: 2),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _salvando ? null : _salvar,
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: Text(_existe ? 'Salvar' : 'Criar perfil profissional'),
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
