import 'package:flutter/material.dart';

import '../data/repositorio_aplicacao.dart';
import '../data/api_autenticacao.dart';
import '../data/reserva_busca.dart';
import '../pages/detalhes_moto_page.dart';
import '../pages/entrar_page.dart';
import '../pages/inicio_page.dart';
import '../pages/motos_page.dart';
import '../pages/painel_admin_page.dart';
import '../pages/painel_vendedor_page.dart';
import '../pages/ajuda_page.dart';
import '../pages/perfil_cliente_page.dart';
import '../pages/simulacao_page.dart';
import '../pages/pagamento_resultado_page.dart';
import '../theme/app_theme.dart';
import '../widgets/site/assistente_de_ia.dart';
import '../widgets/site/rodape.dart';
import '../widgets/site/cabecalho.dart';

/// Navegação principal do shell. O segundo parâmetro opcional identifica a
/// moto quando a navegação abre os detalhes (`/motos/detalhes?id=<id>`).
typedef OnNavegarLocaJa = void Function(AppPage pagina, [String? motoId]);

enum AppPage {
  home,
  motos,
  simulacao,
  entrar,
  perfilCliente,
  painelAdmin,
  painelVendedor,
  ajudaPerguntas,
  ajudaDocumentos,
  ajudaCancelamento,
  ajudaTermos,
  pagamentoSucesso,
  pagamentoPendente,
  pagamentoFalha;

  String get path => switch (this) {
    AppPage.home => '/',
    AppPage.motos => '/motos',
    AppPage.simulacao => '/simulacao',
    AppPage.entrar => '/entrar',
    AppPage.perfilCliente => '/cliente/perfil',
    AppPage.painelAdmin => '/administrador/painel',
    AppPage.painelVendedor => '/vendedor/painel',
    AppPage.ajudaPerguntas => '/ajuda/perguntas',
    AppPage.ajudaDocumentos => '/ajuda/documentos',
    AppPage.ajudaCancelamento => '/ajuda/cancelamento',
    AppPage.ajudaTermos => '/ajuda/termos',
    AppPage.pagamentoSucesso => '/pagamento/sucesso',
    AppPage.pagamentoPendente => '/pagamento/pendente',
    AppPage.pagamentoFalha => '/pagamento/falha',
  };

  static AppPage fromPath(String path) => switch (path) {
    '/motos' => AppPage.motos,
    _ when path.startsWith('/simulacao') => AppPage.simulacao,
    '/entrar' => AppPage.entrar,
    '/cliente/perfil' => AppPage.perfilCliente,
    '/administrador/painel' => AppPage.painelAdmin,
    '/vendedor/painel' => AppPage.painelVendedor,
    '/ajuda/perguntas' => AppPage.ajudaPerguntas,
    '/ajuda/documentos' => AppPage.ajudaDocumentos,
    '/ajuda/cancelamento' => AppPage.ajudaCancelamento,
    '/ajuda/termos' => AppPage.ajudaTermos,
    _ when path.startsWith('/pagamento/sucesso') => AppPage.pagamentoSucesso,
    _ when path.startsWith('/pagamento/pendente') => AppPage.pagamentoPendente,
    _ when path.startsWith('/pagamento/falha') => AppPage.pagamentoFalha,
    _ => AppPage.home,
  };
}

class RotaSimulacao {
  const RotaSimulacao(this.motoId);

  final String? motoId;

  String get path => motoId == null
      ? AppPage.simulacao.path
      : Uri.encodeFull('${AppPage.simulacao.path}?moto=$motoId');

  static String? motoIdDaUri(String name) {
    final match = RegExp(r'^/simulacao\?moto=([^&\s]+)$').firstMatch(name);
    return match?.group(1);
  }
}

class _SecaoPagina extends StatefulWidget {
  const _SecaoPagina({required this.repository, required this.fabrica});

  final LocaJaRepository repository;
  final Widget Function() fabrica;

  @override
  State<_SecaoPagina> createState() => _SecaoPaginaState();
}

class _SecaoPaginaState extends State<_SecaoPagina> {
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.repository,
    builder: (context, _) => widget.fabrica(),
  );
}

/// Deep link da página de detalhes, registrado em `/motos/detalhes?id=<id>`.
class RotaMotoDetalhes {
  const RotaMotoDetalhes(this.id);

  final String id;

  String get path => Uri.encodeFull('/motos/detalhes?id=$id');

  static String? idDaUri(String name) {
    final match = RegExp(r'^/motos/detalhes\?id=([^&\s]+)$').firstMatch(name);
    return match?.group(1);
  }
}

class RotaPagamentoResultado {
  static int? idDaUri(String name) {
    final uri = Uri.tryParse(name);
    final valor = uri?.queryParameters['id'];
    return valor == null ? null : int.tryParse(valor);
  }

  static String resultadoDaUri(String name) {
    if (name.startsWith('/pagamento/pendente')) return 'pending';
    if (name.startsWith('/pagamento/falha')) return 'failure';
    return 'success';
  }
}

/// Guardas de acesso por perfil. Retorna `null` quando a sessão atual tem
/// permissão para exibir a página, ou a mensagem de aviso para quem tentar
/// entrar sem login ou com o papel errado.
String? paginaNaoAutorizada(
  AppPage pagina, {
  required PerfilAcesso? sessaoAtual,
}) {
  final PerfilAcesso? necessario = switch (pagina) {
    AppPage.perfilCliente => PerfilAcesso.cliente,
    AppPage.painelAdmin => PerfilAcesso.administrador,
    AppPage.painelVendedor => PerfilAcesso.vendedor,
    _ => null,
  };
  if (necessario == null) return null;
  if (sessaoAtual == null) {
    return 'Faça login para acessar a área da conta.';
  }
  if (sessaoAtual != necessario) {
    return 'Você não tem permissão para acessar esta funcionalidade.';
  }
  return null;
}

class LocaJaApp extends StatefulWidget {
  const LocaJaApp({
    super.key,
    required this.repository,
    this.initialRoute = '/',
  });

  final LocaJaRepository repository;
  final String initialRoute;

  @override
  State<LocaJaApp> createState() => _LocaJaAppState();
}

class _LocaJaAppState extends State<LocaJaApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    authApi.addSessionExpiredListener(_aoExpirarSessao);
    widget.repository.carregarEstado();
    appThemeController.carregar();
  }

  @override
  void dispose() {
    authApi.removeSessionExpiredListener(_aoExpirarSessao);
    super.dispose();
  }

  void _aoExpirarSessao() {
    widget.repository.encerrarSessao();
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Sua sessão expirou. Entre novamente para continuar.'),
          duration: Duration(seconds: 4),
        ),
      );
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppPage.home.path,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appThemeController,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        scaffoldMessengerKey: _messengerKey,
        title: 'LocaJá',
        theme: buildAppTheme(appThemeController.primary),
        // O builder preserva o Navigator/Overlay criado pelo MaterialApp. Não
        // envolva a árvore inteira com SelectionArea: páginas Offstage podem não
        // ter layout durante a transição de rota em Android/widget tests.
        builder: (context, child) => child ?? const SizedBox.shrink(),
        initialRoute: widget.initialRoute,
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          settings: settings,
          transitionDuration: const Duration(milliseconds: 140),
          reverseTransitionDuration: const Duration(milliseconds: 140),
          pageBuilder: (_, _, _) => _LocaJAShell(
            repository: widget.repository,
            nomeRotaInicial: settings.name,
          ),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
    );
  }
}

/// Mantém o cabeçalho, rodapé e assistente estáveis; constrói apenas a página
/// visível e substitui a rota atual para evitar empilhar shells completos.
class _LocaJAShell extends StatefulWidget {
  const _LocaJAShell({required this.repository, this.nomeRotaInicial});

  final LocaJaRepository repository;
  final String? nomeRotaInicial;

  @override
  State<_LocaJAShell> createState() => _LocaJAShellState();
}

class _LocaJAShellState extends State<_LocaJAShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _assistantKey = GlobalKey<AssistantPanelState>();
  final List<String> _avisos = [];
  bool _avisoAgendado = false;
  late final List<Widget> _secoes;
  late final Widget _secaoConta;
  late final OnNavegarLocaJa _go;
  late AppPage _pagina;
  String? _idMotoDetalhe;
  int? _idPagamentoResultado;
  String _resultadoPagamento = 'success';
  bool _ajustePendente = false;
  ReservaBusca? _reservaBusca;

  @override
  void initState() {
    super.initState();
    final nome = widget.nomeRotaInicial ?? '/';
    _pagina = AppPage.fromPath(nome);
    _idMotoDetalhe = RotaMotoDetalhes.idDaUri(nome);
    _idPagamentoResultado = RotaPagamentoResultado.idDaUri(nome);
    _resultadoPagamento = RotaPagamentoResultado.resultadoDaUri(nome);
    _go = _navegar;
    _secoes = [
      _SecaoPagina(
        repository: widget.repository,
        fabrica: () => HomePage(
          onNavigate: _go,
          motos: widget.repository.motos,
          onSearch: (busca) => setState(() => _reservaBusca = busca),
        ),
      ),
      _SecaoPagina(
        repository: widget.repository,
        fabrica: () => MotosPage(
          onNavigate: _go,
          motos: widget.repository.motos,
          reservaBusca: _reservaBusca,
        ),
      ),
      _SecaoPagina(
        repository: widget.repository,
        fabrica: () => SimulacaoPage(
          motos: widget.repository.motos,
          onNavigate: () => _go(AppPage.entrar),
          clienteAutenticado:
              authApi.autenticado &&
              widget.repository.sessaoAtual == PerfilAcesso.cliente,
          motoIdInicial: RotaSimulacao.motoIdDaUri(nome),
          reservaBusca: _reservaBusca,
          onReservaCriada: widget.repository.atualizarCatalogoMotos,
        ),
      ),
      _SecaoPagina(
        repository: widget.repository,
        fabrica: () =>
            EntrarPage(repository: widget.repository, onLogin: _aoEntrar),
      ),
    ];
    _secaoConta = _SecaoPagina(
      repository: widget.repository,
      fabrica: () => switch (widget.repository.sessaoAtual) {
        PerfilAcesso.administrador => PainelAdminPage(
          repository: widget.repository,
          authApi: authApi,
        ),
        PerfilAcesso.vendedor => PainelVendedorPage(authApi: authApi),
        _ => PerfilClientePage(
          repository: widget.repository,
          onNavigate: _go,
          onOpenAssistant: () => _assistantKey.currentState?.open(),
        ),
      },
    );
  }

  void _navegar(AppPage page, [String? motoId]) {
    _limparAvisos();
    if (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
    if (page == AppPage.motos && motoId != null) {
      if (_pagina == AppPage.motos && _idMotoDetalhe == motoId) return;
      Navigator.of(context).pushNamed(RotaMotoDetalhes(motoId).path);
      return;
    }
    if (page == AppPage.simulacao && motoId != null) {
      Navigator.of(context).pushNamed(RotaSimulacao(motoId).path);
      return;
    }
    if (page == _pagina && _idMotoDetalhe == null) return;
    Navigator.of(context).pushNamed(page.path);
  }

  void _aoEntrar(PerfilAcesso perfil, String email) {
    widget.repository.iniciarSessao(perfil, email);
    Navigator.of(context).pushNamed(
      perfil == PerfilAcesso.cliente
          ? AppPage.perfilCliente.path
          : perfil == PerfilAcesso.administrador
          ? AppPage.painelAdmin.path
          : AppPage.painelVendedor.path,
    );
  }

  Future<void> _logout() async {
    try {
      await authApi.sair();
    } on AuthApiException {
      // A sessão local já foi encerrada; token remoto mantém sua expiração.
    }
    widget.repository.encerrarSessao();
    if (!mounted) return;
    _limparAvisos();
    Navigator.of(context).pushReplacementNamed(AppPage.home.path);
  }

  /// Aplica as guardas de perfil e valida o deep link depois que o
  /// repositório terminar de restaurar o estado persistido. Roda a cada
  /// reconstrução do shell (incluindo as notificações do próprio
  /// repositório) e agenda os efeitos com [State.setState].
  void _ajustarPaginaAtual() {
    if (_ajustePendente || !widget.repository.estadoCarregado) return;

    final avisos = <String>[];
    var pagina = _pagina;
    String? detalhe = _idMotoDetalhe;
    var pagamento = _idPagamentoResultado;
    if (detalhe != null) {
      final motoId = detalhe;
      if (widget.repository.motos.any((moto) => moto.id == motoId)) {
        if (pagina != AppPage.motos) pagina = AppPage.motos;
      } else {
        avisos.add('A moto informada não foi encontrada na frota.');
        detalhe = null;
      }
    }

    final precisaAutenticacao =
        pagina == AppPage.perfilCliente ||
        pagina == AppPage.painelAdmin ||
        pagina == AppPage.painelVendedor ||
        pagina == AppPage.pagamentoSucesso ||
        pagina == AppPage.pagamentoPendente ||
        pagina == AppPage.pagamentoFalha;
    final problema = precisaAutenticacao && !authApi.autenticado
        ? 'Faça login para acessar a área da conta.'
        : paginaNaoAutorizada(
            pagina,
            sessaoAtual: widget.repository.sessaoAtual,
          );
    if (problema != null) {
      avisos.add(problema);
      final sessao = widget.repository.sessaoAtual;
      pagina = sessao == null
          ? AppPage.entrar
          : sessao == PerfilAcesso.administrador
          ? AppPage.painelAdmin
          : sessao == PerfilAcesso.vendedor
          ? AppPage.painelVendedor
          : AppPage.perfilCliente;
      detalhe = null;
      pagamento = null;
    }

    if (avisos.isEmpty && pagina == _pagina && detalhe == _idMotoDetalhe) {
      return;
    }

    _ajustePendente = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ajustePendente = false;
      if (!mounted) return;
      setState(() {
        _pagina = pagina;
        _idMotoDetalhe = detalhe;
        _idPagamentoResultado = pagamento;
      });
      if (avisos.isNotEmpty) _agendarAvisos(avisos);
    });
  }

  void _agendarAvisos(List<String> novos) {
    _avisos.addAll(novos);
    if (_avisoAgendado) return;
    _avisoAgendado = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _avisoAgendado = false;
      if (!mounted) return;
      final pendentes = List<String>.of(_avisos);
      _avisos.clear();
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      if (pendentes.isNotEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(pendentes.last)));
      }
    });
  }

  void _limparAvisos() {
    _avisos.clear();
    ScaffoldMessenger.of(context).clearSnackBars();
  }

  int _indexSeccao(AppPage pagina) => switch (pagina) {
    AppPage.home => 0,
    AppPage.motos => 1,
    AppPage.simulacao => 2,
    AppPage.entrar => 3,
    _ => -1,
  };

  Widget _areaPrincipal() {
    final resultadoPagamentoVisivel =
        _idPagamentoResultado != null &&
        (_pagina == AppPage.pagamentoSucesso ||
            _pagina == AppPage.pagamentoPendente ||
            _pagina == AppPage.pagamentoFalha);
    final indexVisivel = _idMotoDetalhe != null || resultadoPagamentoVisivel
        ? -1
        : _indexSeccao(_pagina);
    final contaVisivel =
        _idMotoDetalhe == null &&
        (_pagina == AppPage.perfilCliente ||
            _pagina == AppPage.painelAdmin ||
            _pagina == AppPage.painelVendedor) &&
        widget.repository.estadoCarregado &&
        authApi.autenticado &&
        paginaNaoAutorizada(
              _pagina,
              sessaoAtual: widget.repository.sessaoAtual,
            ) ==
            null;
    return Column(
      children: [
        if (_pagina == AppPage.ajudaPerguntas)
          const AjudaPage(secao: AjudaSecao.perguntas),
        if (_pagina == AppPage.ajudaDocumentos)
          const AjudaPage(secao: AjudaSecao.documentos),
        if (_pagina == AppPage.ajudaCancelamento)
          const AjudaPage(secao: AjudaSecao.cancelamento),
        if (_pagina == AppPage.ajudaTermos)
          const AjudaPage(secao: AjudaSecao.termos),
        if (resultadoPagamentoVisivel)
          PagamentoResultadoPage(
            idPagamento: _idPagamentoResultado!,
            resultado: _resultadoPagamento,
          ),
        if (_idMotoDetalhe != null) _conteudoDetalheMoto(),
        for (var i = 0; i < _secoes.length; i++)
          Offstage(offstage: i != indexVisivel, child: _secoes[i]),
        Offstage(offstage: !contaVisivel, child: _secaoConta),
      ],
    );
  }

  Widget _conteudoDetalheMoto() {
    final motoId = _idMotoDetalhe!;
    final index = widget.repository.motos.indexWhere(
      (moto) => moto.id == motoId,
    );
    if (index < 0) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Text('A moto informada não foi encontrada na frota.'),
      );
    }
    return DetalhesMotoPage(
      moto: widget.repository.motos[index],
      onNavigate: _go,
    );
  }

  @override
  Widget build(BuildContext context) {
    _ajustarPaginaAtual();
    return AnimatedBuilder(
      animation: widget.repository,
      builder: (context, _) {
        return Scaffold(
          key: _scaffoldKey,
          endDrawer: MobileMenu(
            currentPage: _idMotoDetalhe != null ? AppPage.motos : _pagina,
            currentRole: widget.repository.sessaoAtual,
            onNavigate: (page) => _go(page),
            onLogout: _logout,
          ),
          body: SafeArea(
            top: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    SiteHeader(
                      currentPage: _idMotoDetalhe != null
                          ? AppPage.motos
                          : _pagina,
                      currentRole: widget.repository.sessaoAtual,
                      onNavigate: (page) => _go(page),
                      onLogout: _logout,
                      onOpenMenu: () =>
                          _scaffoldKey.currentState?.openEndDrawer(),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        notificationPredicate: (notification) =>
                            notification.depth == 0,
                        onRefresh: () async {
                          await widget.repository.atualizarCatalogoMotos();
                          if (mounted) setState(() {});
                        },
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 84),
                            child: Column(
                              children: [
                                _areaPrincipal(),
                                Footer(onNavigate: (page) => _go(page)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                AssistantPanel(key: _assistantKey),
              ],
            ),
          ),
        );
      },
    );
  }
}
