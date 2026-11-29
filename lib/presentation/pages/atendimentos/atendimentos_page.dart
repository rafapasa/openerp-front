import 'package:flutter/material.dart';
import 'package:front_openerp/presentation/providers/atendimento_provider.dart';
import 'package:front_openerp/presentation/theme/app_colors.dart';
import 'package:front_openerp/presentation/theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AtendimentosPage extends StatefulWidget {
  const AtendimentosPage({super.key});

  @override
  State<AtendimentosPage> createState() => _AtendimentosPageState();
}

class _AtendimentosPageState extends State<AtendimentosPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AtendimentoProvider>().load());
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 80) {
        context.read<AtendimentoProvider>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AtendimentoProvider>();
    final df = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: provider.isLoading && provider.itens.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : provider.error != null && provider.itens.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(provider.error!, style: const TextStyle(color: AppColors.error)),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: () => provider.load(force: true), child: const Text('Tentar novamente')),
                ],
              ),
            )
          : provider.itens.isEmpty
          ? const Center(child: Text('Nenhum atendimento encontrado'))
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => provider.load(force: true),
              child: ListView.separated(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                itemCount: provider.itens.length + (provider.hasMore ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  if (i >= provider.itens.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                    );
                  }
                  final a = provider.itens[i];
                  final status = a.finalizado
                      ? 'Finalizado'
                      : a.emAndamento
                      ? 'Em andamento'
                      : 'Registrado';
                  return Container(
                    decoration: AppTheme.cardDecoration,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                          child: const Icon(Icons.medical_services_outlined, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Atendimento #${a.id}',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Paciente #${a.pacienteClienteId} · Prof. #${a.profissionalClienteId}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                              ),
                              if (a.iniciadoEm != null)
                                Text(
                                  'Início: ${df.format(a.iniciadoEm!)}',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
