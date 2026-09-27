import 'package:flutter/material.dart';

import '../pages/entrar_page.dart';
import '../pages/inicio_page.dart';
import '../pages/motos_page.dart';
import '../pages/simulacao_page.dart';
import '../theme/app_theme.dart';
import '../widgets/site/assistente_de_ia.dart';
import '../widgets/site/rodape.dart';
import '../widgets/site/cabecalho.dart';

enum AppPage { home, motos, simulacao, entrar }

class LocaJaApp extends StatelessWidget {
  const LocaJaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Locaja',
      theme: buildAppTheme(),
      home: const _LocaJAShell(),
    );
  }
}

class _LocaJAShell extends StatefulWidget {
  const _LocaJAShell();

  @override
  State<_LocaJAShell> createState() => _LocaJAShellState();
}

class _LocaJAShellState extends State<_LocaJAShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  AppPage _page = AppPage.home;

  void _go(AppPage page) {
    setState(() => _page = page);
    if (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = switch (_page) {
      AppPage.home => HomePage(onNavigate: _go),
      AppPage.motos => MotosPage(onNavigate: _go),
      AppPage.simulacao => const SimulacaoPage(),
      AppPage.entrar => const EntrarPage(),
    };

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: MobileMenu(currentPage: _page, onNavigate: _go),
      body: Stack(
        children: [
          Column(
            children: [
              SiteHeader(
                currentPage: _page,
                onNavigate: _go,
                onOpenMenu: () => _scaffoldKey.currentState?.openEndDrawer(),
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
          const AssistantPanel(), // Assistente de IA apenas mensgens rapidas, sem respostas longas, sem respostas detalhadas, sem respostas complexas, apenas mensagens curtas e rápidas.
        ],
      ),
    );
  }
}
