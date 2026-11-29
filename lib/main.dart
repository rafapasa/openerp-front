// lib/main.dart
import 'package:flutter/material.dart';
import 'package:openerp_front/data/repositories/repositories.dart';
import 'package:openerp_front/data/repositories/tenant_repository.dart';
import 'package:openerp_front/data/services/agenda_service.dart';
import 'package:openerp_front/data/services/atendimento_service.dart';
import 'package:openerp_front/data/services/categoria_service.dart';
import 'package:openerp_front/data/services/services.dart';
import 'package:openerp_front/data/services/tenant_service.dart';
import 'package:openerp_front/presentation/pages/pages.dart';
import 'package:openerp_front/presentation/providers/agenda_provider.dart';
import 'package:openerp_front/presentation/providers/atendimento_provider.dart';
import 'package:openerp_front/presentation/providers/providers.dart';
import 'package:openerp_front/presentation/providers/tenant_provider.dart';
import 'package:openerp_front/presentation/theme/app_theme.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocalStorage.init();

  runApp(buildApp());
}

Widget buildApp() {
  return MultiProvider(
    providers: [
      Provider<ApiService>(create: (_) => ApiService()),
      Provider<AuthService>(create: (context) => AuthService(context.read<ApiService>())),
      Provider<DashboardService>(create: (context) => DashboardService(context.read<ApiService>())),
      Provider<PedidoService>(create: (context) => PedidoService(context.read<ApiService>())),
      Provider<ClienteService>(create: (context) => ClienteService(context.read<ApiService>())),
      Provider<ProdutoService>(create: (context) => ProdutoService(context.read<ApiService>())),
      Provider<TenantService>(create: (context) => TenantService(context.read<ApiService>())),
      Provider<UsoService>(create: (context) => UsoService(context.read<ApiService>())),
      Provider<CategoriaService>(create: (context) => CategoriaService(context.read<ApiService>())),
      Provider<AgendaService>(create: (context) => AgendaService(context.read<ApiService>())),
      Provider<AtendimentoService>(create: (context) => AtendimentoService(context.read<ApiService>())),

      Provider<AuthRepository>(create: (context) => AuthRepository(context.read<AuthService>())),
      Provider<DashboardRepository>(create: (context) => DashboardRepository(context.read<DashboardService>())),
      Provider<PedidoRepository>(create: (context) => PedidoRepository(context.read<PedidoService>())),
      Provider<ClienteRepository>(create: (context) => ClienteRepository(context.read<ClienteService>())),
      Provider<ProdutoRepository>(create: (context) => ProdutoRepository(context.read<ProdutoService>())),
      Provider<TenantRepository>(create: (context) => TenantRepository(context.read<TenantService>())),

      ChangeNotifierProvider<AuthProvider>(create: (context) => AuthProvider(context.read<AuthRepository>())),
      ChangeNotifierProvider<DashboardProvider>(
        create: (context) => DashboardProvider(context.read<DashboardRepository>()),
      ),
      ChangeNotifierProvider<PedidoProvider>(create: (context) => PedidoProvider(context.read<PedidoRepository>())),
      ChangeNotifierProvider<ClienteProvider>(create: (context) => ClienteProvider(context.read<ClienteRepository>())),
      ChangeNotifierProvider<ProdutoProvider>(create: (context) => ProdutoProvider(context.read<ProdutoRepository>())),
      ChangeNotifierProvider<TenantProvider>(create: (context) => TenantProvider(context.read<TenantRepository>())),
      ChangeNotifierProvider<AgendaProvider>(create: (context) => AgendaProvider(context.read<AgendaService>())),
      ChangeNotifierProvider<AtendimentoProvider>(
        create: (context) => AtendimentoProvider(context.read<AtendimentoService>()),
      ),
    ],
    child: const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Front-OpenERP',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: true,
      home: const SplashPage(),
    );
  }
}
