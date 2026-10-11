import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../pages/entrar_page.dart';
import '../pages/inicio_page.dart';
import '../pages/motos_page.dart';
import '../pages/painel_admin_page.dart';
import '../pages/perfil_cliente_page.dart';
import '../pages/simulacao_page.dart';
import '../pages/venda_page.dart';
import '../theme/app_theme.dart';
import '../widgets/site/assistente_de_ia.dart';
import '../widgets/site/rodape.dart';
import '../widgets/site/cabecalho.dart';

enum AppPage {
  home,
  motos,
  venda,
  simulacao,
  entrar,
  perfilCliente,
  painelAdmin;

  String get path => switch (this) {
    AppPage.home => '/',
    AppPage.motos => '/motos',
    AppPage.venda => '/venda',
    AppPage.simulacao => '/simulacao',
    AppPage.entrar => '/entrar',
    AppPage.perfilCliente => '/cliente/perfil',
    AppPage.painelAdmin => '/administrador/painel',
  };

  static AppPage fromPath(String? path) => switch (path) {
    '/motos' => AppPage.motos,
    '/venda' => AppPage.venda,
    '/simulacao' => AppPage.simulacao,
    '/entrar' => AppPage.entrar,
    '/cliente/perfil' => AppPage.perfilCliente,
    '/administrador/painel' => AppPage.painelAdmin,
    _ => AppPage.home,
  };
}

class LocaJaApp extends StatelessWidget {
  const LocaJaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LocaJa',
      theme: buildAppTheme(),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final page = AppPage.fromPath(settings.name);
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _LocaJAShell(initialPage: page),
        );
      },
    );
  }
}

class _LocaJAShell extends StatefulWidget {
  const _LocaJAShell({required this.initialPage});

  final AppPage initialPage;

  @override
  State<_LocaJAShell> createState() => _LocaJAShellState();
}

class _LocaJAShellState extends State<_LocaJAShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late AppPage _page;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage;
  }

  void _go(AppPage page) {
    if (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
    if (page == _page) return;
    Navigator.of(context).pushReplacementNamed(page.path);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appRepository,
      builder: (context, _) {
        final page = switch (_page) {
          AppPage.home => HomePage(onNavigate: _go, motos: appRepository.motos),
          AppPage.motos => MotosPage(
            onNavigate: _go,
            motos: appRepository.motos,
          ),
          AppPage.venda => VendaPage(motos: appRepository.motos),
          AppPage.simulacao => const SimulacaoPage(),
          AppPage.entrar => EntrarPage(
            onLogin: (perfil, email) {
              appRepository.iniciarSessao(perfil, email);
              _go(
                perfil == PerfilAcesso.cliente
                    ? AppPage.perfilCliente
                    : AppPage.painelAdmin,
              );
            },
          ),
          AppPage.perfilCliente => PerfilClientePage(repository: appRepository),
          AppPage.painelAdmin => PainelAdminPage(repository: appRepository),
        };

        return Scaffold(
          key: _scaffoldKey,
          endDrawer: MobileMenu(
            currentPage: _page,
            currentRole: appRepository.sessaoAtual,
            onNavigate: _go,
            onLogout: _logout,
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  SiteHeader(
                    currentPage: _page,
                    currentRole: appRepository.sessaoAtual,
                    onNavigate: _go,
                    onLogout: _logout,
                    onOpenMenu: () =>
                        _scaffoldKey.currentState?.openEndDrawer(),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          page,
                          Footer(onNavigate: _go),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const AssistantPanel(),
            ],
          ),
        );
      },
    );
  }

  void _logout() {
    appRepository.encerrarSessao();
    _go(AppPage.home);
  }
}
