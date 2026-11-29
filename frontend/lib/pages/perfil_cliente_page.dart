import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/locaja_app.dart';
import '../data/repositorio_aplicacao.dart';
import '../data/api_autenticacao.dart';
import '../data/contratos_api.dart';
import '../data/pagamentos_api.dart';
import '../theme/app_theme.dart';
import 'assinatura_contrato_page.dart';
import '../widgets/password_field.dart';
import '../widgets/password_policy.dart';

enum _SecaoCliente { overview, rentals, payments, profile, security }

class PerfilClientePage extends StatefulWidget {
  const PerfilClientePage({
    super.key,
    required this.repository,
    required this.onNavigate,
    this.onOpenAssistant,
  });

  final LocaJaRepository repository;
  final ValueChanged<AppPage> onNavigate;
  final VoidCallback? onOpenAssistant;

  @override
  State<PerfilClientePage> createState() => _PerfilClientePageState();
}

class _PerfilClientePageState extends State<PerfilClientePage> {
  _SecaoCliente _secao = _SecaoCliente.overview;
  var _mostrarHistorico = false;
  var _filtroPagamento = 'TODOS';
  late Future<List<Contrato>> _contratos;
  late Future<List<Map<String, dynamic>>> _pagamentos;
  PerfilAutenticado? _perfilAutenticado;
  List<SessaoAtiva> _sessoes = const [];
  String? _erroConta;

  @override
  void initState() {
    super.initState();
    _contratos = authApi.autenticado
        ? contratosApi.listar()
        : Future.value(const <Contrato>[]);
    _pagamentos = authApi.autenticado
        ? pagamentosApi.listar()
        : Future.value(const <Map<String, dynamic>>[]);
    if (authApi.autenticado) _carregarConta();
  }

  Future<void> _carregarConta() async {
    try {
      final resultados = await Future.wait([
        authApi.obterPerfil(),
        authApi.listarSessoes(),
      ]);
      if (!mounted) return;
      setState(() {
        _perfilAutenticado = resultados[0] as PerfilAutenticado;
        _sessoes = resultados[1] as List<SessaoAtiva>;
        _erroConta = null;
      });
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      setState(() => _erroConta = erro.message);
    }
  }

  void _abrirSecao(_SecaoCliente secao) {
    setState(() {
      _secao = secao;
      if (secao == _SecaoCliente.rentals && authApi.autenticado) {
        _contratos = contratosApi.listar();
      }
      if (secao == _SecaoCliente.payments && authApi.autenticado) {
        _pagamentos = pagamentosApi.listar();
      }
    });
  }

  Future<void> _pagarContrato(Contrato contrato) async {
    try {
      final checkout = await pagamentosApi.criarCheckout(
        locacaoId: contrato.id,
      );
      final uri = Uri.parse(checkout.initPoint);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nao foi possivel abrir o checkout.')),
        );
      }
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(erro.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nao foi possivel iniciar o pagamento.')),
      );
    }
  }

  PerfilCliente _perfilAtual() {
    final remoto = _perfilAutenticado;
    if (remoto == null) {
      if (!authApi.autenticado) return widget.repository.perfilCliente;
      return PerfilCliente(
        nome: _erroConta == null ? 'Carregando conta' : 'Conta indisponível',
        email: '',
        telefone: '',
        cpf: '',
        cnh: '',
        endereco: '',
      );
    }
    final endereco = remoto.endereco;
    return PerfilCliente(
      nome: remoto.nome,
      email: remoto.email,
      telefone: remoto.telefone,
      cpf: remoto.cpf,
      cnh: remoto.cnh,
      endereco: [
        endereco['logradouro'],
        endereco['numero'],
        endereco['cidade'],
        endereco['uf'],
      ].whereType<String>().where((item) => item.isNotEmpty).join(', '),
    );
  }

  static const _secoes = <_SecaoCliente, (IconData, String)>{
    _SecaoCliente.overview: (Icons.grid_view_rounded, 'Visão geral'),
    _SecaoCliente.rentals: (Icons.two_wheeler_rounded, 'Meus aluguéis'),
    _SecaoCliente.payments: (
      Icons.account_balance_wallet_outlined,
      'Pagamentos',
    ),
    _SecaoCliente.profile: (Icons.person_outline_rounded, 'Dados pessoais'),
    _SecaoCliente.security: (Icons.shield_outlined, 'Segurança'),
  };

  void _indisponivel(String funcionalidade) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.link_off_rounded, color: AppColors.primary),
        title: Text(funcionalidade),
        content: const Text(
          'Esta funcionalidade será habilitada quando a autenticação e os '
          'serviços da locadora estiverem conectados ao back-end. Nenhuma '
          'alteração foi salva.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  String get _titulo => _secoes[_secao]!.$2;

  @override
  Widget build(BuildContext context) {
    final perfil = _perfilAtual();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _titulo,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Olá, ${perfil.nome}. Gerencie sua conta e suas locações.',
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Notificações',
                    onPressed: () => _indisponivel('Notificações'),
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                  CircleAvatar(
                    backgroundColor: AppColors.primarySoft,
                    foregroundColor: AppColors.primary,
                    child: Text(
                      perfil.nome.isEmpty ? 'C' : perfil.nome[0].toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _navigation(context),
              const SizedBox(height: 24),
              switch (_secao) {
                _SecaoCliente.overview => _overview(context),
                _SecaoCliente.rentals => _rentals(context),
                _SecaoCliente.payments => _payments(context),
                _SecaoCliente.profile => _profile(context, perfil),
                _SecaoCliente.security => _security(context),
              },
            ],
          ),
        ),
      ),
    );
  }

  Widget _navigation(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final entry in _secoes.entries)
            ChoiceChip(
              selected: _secao == entry.key,
              avatar: Icon(entry.value.$1, size: 18),
              label: Text(entry.value.$2),
              onSelected: (_) => _abrirSecao(entry.key),
            ),
        ],
      ),
    ),
  );

  Widget _overview(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _pageIntro(
        context,
        'Bem-vindo à sua área',
        'Acompanhe suas locações, pagamentos e dados pessoais.',
        action: ElevatedButton.icon(
          onPressed: () => widget.onNavigate(AppPage.motos),
          icon: const Icon(Icons.two_wheeler_rounded),
          label: const Text('Alugar agora'),
        ),
      ),
      const SizedBox(height: 20),
      FutureBuilder<List<Contrato>>(
        future: _contratos,
        builder: (context, snapshot) {
          final contratos = snapshot.data ?? const <Contrato>[];
          final ativos = contratos
              .where(
                (contrato) =>
                    contrato.statusPagamento == 'CONFIRMADO' &&
                    contrato.status != 'FINALIZADA' &&
                    contrato.status != 'CANCELADA',
              )
              .toList();
          ativos.sort(
            (a, b) => a.devolucaoPrevista.compareTo(b.devolucaoPrevista),
          );
          final proximaDevolucao = ativos.isEmpty
              ? null
              : _formatarDataContrato(ativos.first.devolucaoPrevista);
          return LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 850
                  ? 3
                  : constraints.maxWidth >= 560
                  ? 2
                  : 1;
              final spacing = 14.0;
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: width,
                    child: _metric(
                      context,
                      Icons.two_wheeler_rounded,
                      'Aluguéis ativos',
                      '${ativos.length}',
                      ativos.isEmpty
                          ? 'Nenhum aluguel pago ativo'
                          : 'Com pagamento confirmado',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _metric(
                      context,
                      Icons.receipt_long_outlined,
                      'Próximo pagamento',
                      ativos.isEmpty ? '—' : 'Quitado',
                      ativos.isEmpty
                          ? 'Nenhuma cobrança disponível'
                          : 'Pagamento confirmado',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _metric(
                      context,
                      Icons.calendar_month_outlined,
                      'Próxima devolução',
                      proximaDevolucao ?? '—',
                      proximaDevolucao == null
                          ? 'Nenhuma data disponível'
                          : 'Data prevista no contrato',
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Aluguel atual',
        action: TextButton(
          onPressed: () => _abrirSecao(_SecaoCliente.rentals),
          child: const Text('Ver aluguéis'),
        ),
        child: FutureBuilder<List<Contrato>>(
          future: _contratos,
          builder: (context, snapshot) {
            final atual = (snapshot.data ?? const <Contrato>[])
                .where(
                  (contrato) =>
                      contrato.statusPagamento == 'CONFIRMADO' &&
                      contrato.status != 'FINALIZADA' &&
                      contrato.status != 'CANCELADA',
                )
                .toList();
            if (atual.isEmpty) {
              return _empty(
                Icons.key_off_outlined,
                'Nenhum aluguel atual',
                'Locações com pagamento confirmado aparecerão aqui.',
              );
            }
            return Column(
              children: [
                for (final contrato in atual)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      child: Icon(Icons.two_wheeler_outlined),
                    ),
                    title: Text(contrato.codigo),
                    subtitle: Text(
                      '${_statusContrato(contrato)} • ${contrato.quantidadeDiarias} diária(s)\n'
                      'Devolução prevista: ${_formatarDataContrato(contrato.devolucaoPrevista)}',
                    ),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('R\$ ${contrato.valorBase.toStringAsFixed(2)}'),
                        if (_dentroDoPrazoReembolso(contrato))
                          TextButton(
                            onPressed: () => _solicitarReembolso(contrato),
                            child: const Text('Solicitar reembolso'),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      const SizedBox(height: 16),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _pagamentos,
        builder: (context, pagamentoSnapshot) {
          final pendentes =
              (pagamentoSnapshot.data ?? const <Map<String, dynamic>>[])
                  .where((pagamento) => pagamento['status'] == 'PENDENTE')
                  .toList();
          if (pendentes.isEmpty) return const SizedBox.shrink();
          return FutureBuilder<List<Contrato>>(
            future: _contratos,
            builder: (context, contratoSnapshot) {
              final contratos = {
                for (final contrato
                    in contratoSnapshot.data ?? const <Contrato>[])
                  contrato.id: contrato,
              };
              return Card(
                child: ExpansionTile(
                  initiallyExpanded: false,
                  leading: const Icon(Icons.pending_actions_outlined),
                  title: Text('Pagamentos pendentes (${pendentes.length})'),
                  subtitle: const Text(
                    'Clique na seta para ver as locações aguardando pagamento.',
                  ),
                  children: [
                    for (final pagamento in pendentes)
                      ListTile(
                        title: Text('Locação #${pagamento['id_locacao']}'),
                        subtitle: const Text('Pagamento pendente'),
                        trailing:
                            contratos[pagamento['id_locacao']]
                                    ?.contratoAssinado ==
                                true
                            ? FilledButton(
                                onPressed: () => _pagarContrato(
                                  contratos[pagamento['id_locacao']]!,
                                ),
                                child: const Text('Pagar'),
                              )
                            : const Text('Assine o contrato primeiro'),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Acesso rápido',
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _quickAction(
              Icons.credit_card_outlined,
              'Pagamentos',
              () => setState(() => _secao = _SecaoCliente.payments),
            ),
            _quickAction(
              Icons.person_outline,
              'Meus dados',
              () => setState(() => _secao = _SecaoCliente.profile),
            ),
            _quickAction(
              Icons.lock_reset_rounded,
              'Alterar senha',
              () => setState(() => _secao = _SecaoCliente.security),
            ),
            _quickAction(
              Icons.support_agent_rounded,
              'Atendimento',
              () => widget.onOpenAssistant?.call(),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _rentals(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _pageIntro(
        context,
        'Meus aluguéis',
        'Consulte contratos ativos, agendados e encerrados.',
      ),
      TextButton.icon(
        onPressed: () => _abrirSecao(_SecaoCliente.rentals),
        icon: const Icon(Icons.refresh),
        label: const Text('Atualizar contratos'),
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Contratos',
        action: SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Ativos')),
            ButtonSegment(value: true, label: Text('Histórico')),
          ],
          selected: {_mostrarHistorico},
          onSelectionChanged: (selection) =>
              setState(() => _mostrarHistorico = selection.first),
        ),
        child: FutureBuilder<List<Contrato>>(
          future: _contratos,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final mensagem = snapshot.error is AuthApiException
                  ? (snapshot.error! as AuthApiException).message
                  : 'Não foi possível carregar os contratos.';
              return _empty(
                Icons.cloud_off_outlined,
                'Contratos indisponíveis',
                mensagem,
              );
            }
            final contratos = snapshot.data ?? const <Contrato>[];
            final filtrados = contratos.where((contrato) {
              final finalizado =
                  contrato.status == 'FINALIZADA' ||
                  contrato.status == 'CANCELADA';
              return _mostrarHistorico ? finalizado : !finalizado;
            }).toList();
            if (filtrados.isEmpty) {
              return _empty(
                Icons.two_wheeler_outlined,
                _mostrarHistorico
                    ? 'Nenhum aluguel no histórico'
                    : 'Nenhum contrato ativo',
                'Novos contratos criados pela locadora aparecerão aqui.',
              );
            }
            return Column(
              children: [
                for (final contrato in filtrados)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      child: Icon(Icons.two_wheeler_outlined),
                    ),
                    title: Text(contrato.codigo),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              AssinaturaContratoPage(locacaoId: contrato.id),
                        ),
                      );
                      if (!mounted || !authApi.autenticado) return;
                      setState(() {
                        _contratos = contratosApi.listar();
                        _pagamentos = pagamentosApi.listar();
                      });
                    },
                    subtitle: Text(
                      '${_statusContrato(contrato)} • ${contrato.quantidadeDiarias} diária(s)',
                    ),
                    trailing: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('R\$ ${contrato.valorBase.toStringAsFixed(2)}'),
                        if (_dentroDoPrazoReembolso(contrato))
                          TextButton(
                            onPressed: () => _solicitarReembolso(contrato),
                            child: const Text('Solicitar reembolso'),
                          ),
                        if (contrato.statusPagamento != 'CONFIRMADO' &&
                            contrato.status != 'FINALIZADA' &&
                            contrato.status != 'CANCELADA')
                          contrato.contratoAssinado
                              ? FilledButton.icon(
                                  onPressed: () => _pagarContrato(contrato),
                                  icon: const Icon(
                                    Icons.payments_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Pagar'),
                                )
                              : const Text('Assine o contrato antes de pagar'),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ],
  );

  String _statusPagamento(String? status) => switch (status) {
    'CONFIRMADO' => 'Pagamento confirmado',
    'PENDENTE' => 'Pagamento pendente',
    'CANCELADO' => 'Pagamento cancelado',
    'ESTORNADO' => 'Pagamento estornado',
    _ => 'Sem pagamento',
  };

  String _dataPagamento(Map<String, dynamic> pagamento) {
    final valor =
        pagamento['confirmado_em'] ??
        pagamento['data_atualizacao'] ??
        pagamento['criado_em'];
    if (valor == null) return 'Data não informada';
    return _formatarDataContrato('$valor');
  }

  String _rotuloFiltroPagamento(String filtro) => switch (filtro) {
    'CONFIRMADO' => 'Pagos',
    'CANCELADO' => 'Cancelados',
    'ESTORNADO' => 'Reembolsados',
    'PENDENTE' => 'Pendentes',
    _ => 'Todos',
  };

  String _formatarDataContrato(String valor) {
    final data = DateTime.tryParse(valor)?.toLocal();
    if (data == null) return valor;
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year} às $hora:$minuto';
  }

  String _statusContrato(Contrato contrato) {
    if (contrato.statusPagamento == 'CONFIRMADO') {
      return contrato.status == 'EM_ANDAMENTO'
          ? 'Aluguel atual'
          : 'Pagamento confirmado';
    }
    if (contrato.status == 'RESERVA_PENDENTE') return 'Pagamento pendente';
    return contrato.status;
  }

  bool _dentroDoPrazoReembolso(Contrato contrato) {
    final confirmado = contrato.pagamentoConfirmadoEm == null
        ? null
        : DateTime.tryParse(contrato.pagamentoConfirmadoEm!);
    final prazo = confirmado?.toUtc().add(const Duration(days: 7));
    return contrato.statusPagamento == 'CONFIRMADO' &&
        contrato.status == 'RESERVA_CONFIRMADA' &&
        prazo != null &&
        DateTime.now().toUtc().isBefore(prazo);
  }

  Future<void> _solicitarReembolso(Contrato contrato) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Solicitar reembolso?'),
        content: const Text(
          'O pagamento será enviado para estorno e a reserva será cancelada.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Solicitar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await pagamentosApi.solicitarReembolso(contrato.id);
      if (!mounted) return;
      setState(() {
        _contratos = contratosApi.listar();
        _pagamentos = pagamentosApi.listar();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reembolso solicitado com sucesso.')),
      );
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(erro.message)));
    }
  }

  Widget _payments(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _pageIntro(
        context,
        'Pagamentos',
        'Gerencie cobranças, comprovantes e formas de pagamento.',
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Forma de pagamento',
        action: OutlinedButton.icon(
          onPressed: () => _abrirSecao(_SecaoCliente.rentals),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Ver locações para pagar'),
        ),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _pagamentos,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final pagamentos = snapshot.data ?? const <Map<String, dynamic>>[];
            if (pagamentos.isEmpty) {
              return _empty(
                Icons.credit_card_off_outlined,
                'Nenhuma cobrança disponível',
                'O pagamento é iniciado em uma locação elegível.',
              );
            }
            return Column(
              children: [
                for (final pagamento in pagamentos)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: Text('Locação #${pagamento['id_locacao']}'),
                    subtitle: Text(
                      '${pagamento['forma_pagamento'] ?? 'Mercado Pago'} • ${_statusPagamento(pagamento['status'])}',
                    ),
                    trailing: Text('R\$ ${pagamento['valor']}'),
                  ),
              ],
            );
          },
        ),
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Histórico de pagamentos',
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _pagamentos,
          builder: (context, snapshot) {
            final todos = snapshot.data ?? const <Map<String, dynamic>>[];
            final pagamentos = todos.where((item) {
              return _filtroPagamento == 'TODOS' ||
                  item['status'] == _filtroPagamento;
            }).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final filtro in const [
                      'TODOS',
                      'CONFIRMADO',
                      'CANCELADO',
                      'ESTORNADO',
                      'PENDENTE',
                    ])
                      ChoiceChip(
                        label: Text(_rotuloFiltroPagamento(filtro)),
                        selected: _filtroPagamento == filtro,
                        onSelected: (_) =>
                            setState(() => _filtroPagamento = filtro),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (pagamentos.isEmpty)
                  _empty(
                    Icons.receipt_long_outlined,
                    'Nenhum pagamento encontrado',
                    'Altere o filtro para consultar outro status.',
                  )
                else
                  for (final pagamento in pagamentos)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        pagamento['status'] == 'CONFIRMADO'
                            ? Icons.check_circle_outline
                            : Icons.receipt_long_outlined,
                      ),
                      title: Text('Locação #${pagamento['id_locacao']}'),
                      subtitle: Text(
                        '${_statusPagamento(pagamento['status'])} • '
                        '${pagamento['forma_pagamento'] ?? 'Mercado Pago'}\n'
                        '${_dataPagamento(pagamento)}',
                      ),
                      trailing: Text('R\$ ${pagamento['valor']}'),
                    ),
              ],
            );
          },
        ),
      ),
    ],
  );

  Widget _profile(BuildContext context, PerfilCliente perfil) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _pageIntro(
        context,
        'Dados pessoais',
        'Confira as informações vinculadas à sua conta.',
        action: OutlinedButton.icon(
          onPressed: authApi.autenticado && _perfilAutenticado != null
              ? () => _editarPerfil(perfil)
              : () => _indisponivel('Editar dados pessoais'),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Editar'),
        ),
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Informações da conta',
        child: Column(
          children: [
            _dataRow(Icons.person_outline, 'Nome completo', perfil.nome),
            _dataRow(Icons.mail_outline, 'E-mail', perfil.email),
            _dataRow(Icons.phone_outlined, 'Telefone', perfil.telefone),
            _dataRow(Icons.badge_outlined, 'CPF', perfil.cpf),
            _dataRow(Icons.credit_card_outlined, 'CNH', perfil.cnh),
            _dataRow(
              Icons.category_outlined,
              'Categoria da CNH',
              _perfilAutenticado?.cnhCategoria ?? '',
            ),
            _dataRow(
              Icons.event_available_outlined,
              'Validade da CNH',
              _perfilAutenticado?.cnhValidade ?? '',
            ),
            _dataRow(
              Icons.home_outlined,
              'Endereço',
              perfil.endereco,
              last: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Documentos',
        child: _empty(
          Icons.folder_shared_outlined,
          'Documentos demonstrativos',
          'O envio e a verificação segura dos documentos serão integrados '
              'ao back-end.',
        ),
      ),
    ],
  );

  Widget _security(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _pageIntro(context, 'Segurança', 'Proteja o acesso à sua conta.'),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Senha',
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(
            backgroundColor: AppColors.primarySoft,
            child: Icon(Icons.lock_outline, color: AppColors.primary),
          ),
          title: const Text(
            'Alterar senha',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: const Text('A senha atual será exigida.'),
          trailing: FilledButton(
            onPressed: authApi.autenticado
                ? _alterarSenha
                : () => _indisponivel('Alterar senha'),
            child: const Text('Alterar'),
          ),
        ),
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Sessões e acesso',
        child: _sessoes.isEmpty
            ? _empty(
                Icons.devices_outlined,
                _erroConta == null
                    ? 'Nenhuma sessão ativa'
                    : 'Não foi possível carregar as sessões',
                _erroConta ?? 'A sessão atual aparecerá aqui.',
              )
            : Column(
                children: [
                  for (final sessao in _sessoes)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.devices_outlined),
                      title: Text(
                        sessao.atual ? 'Dispositivo atual' : sessao.dispositivo,
                      ),
                      subtitle: Text(
                        '${sessao.dispositivo}\nExpira em ${_formatarData(sessao.expiraEm)}',
                      ),
                      isThreeLine: true,
                      trailing: sessao.atual
                          ? const Chip(label: Text('Atual'))
                          : null,
                    ),
                ],
              ),
      ),
    ],
  );

  String _formatarData(DateTime data) {
    final local = data.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} ${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _editarPerfil(PerfilCliente perfil) async {
    final enderecoAtual = _perfilAutenticado?.endereco ?? {};
    final nome = TextEditingController(text: perfil.nome);
    final email = TextEditingController(text: perfil.email);
    final telefone = TextEditingController(text: perfil.telefone);
    final camposEndereco = {
      for (final chave in [
        'cep',
        'logradouro',
        'numero',
        'complemento',
        'cidade',
        'uf',
      ])
        chave: TextEditingController(text: enderecoAtual[chave] ?? ''),
    };
    final formulario = GlobalKey<FormState>();
    final salvar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar dados pessoais'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Form(
              key: formulario,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nome,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Nome completo',
                      helperText: 'Nome vinculado ao cadastro aprovado.',
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Informe o nome.' : null,
                  ),
                  TextFormField(
                    controller: email,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      helperText:
                          'O e-mail é usado como identificador da conta e não pode ser alterado.',
                    ),
                  ),
                  TextFormField(
                    controller: telefone,
                    decoration: const InputDecoration(labelText: 'Telefone'),
                    keyboardType: TextInputType.phone,
                    validator: (v) {
                      final digitos = (v ?? '').replaceAll(RegExp(r'\D'), '');
                      return digitos.length < 10 || digitos.length > 11
                          ? 'Informe o telefone com DDD.'
                          : null;
                    },
                  ),
                  for (final campo in const {
                    'cep': 'CEP',
                    'logradouro': 'Logradouro',
                    'numero': 'Número',
                    'complemento': 'Complemento (opcional)',
                    'cidade': 'Cidade',
                    'uf': 'UF',
                  }.entries)
                    TextFormField(
                      controller: camposEndereco[campo.key],
                      maxLength: campo.key == 'uf' ? 2 : null,
                      textCapitalization: campo.key == 'uf'
                          ? TextCapitalization.characters
                          : TextCapitalization.words,
                      decoration: InputDecoration(labelText: campo.value),
                      validator: (valor) {
                        final texto = (valor ?? '').trim();
                        if (campo.key != 'complemento' && texto.isEmpty) {
                          return 'Informe ${campo.value}.';
                        }
                        if (campo.key == 'uf' &&
                            !RegExp(r'^[A-Za-z]{2}$').hasMatch(texto)) {
                          return 'Informe a UF com duas letras.';
                        }
                        if (campo.key == 'cep' &&
                            !RegExp(r'^\d{5}-?\d{3}$').hasMatch(texto)) {
                          return 'Informe um CEP com 8 dígitos.';
                        }
                        return null;
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (formulario.currentState?.validate() ?? false) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    final telefoneValor = telefone.text.trim();
    final enderecoValor = {
      for (final campo in camposEndereco.entries)
        campo.key: campo.value.text.trim(),
    };
    nome.dispose();
    email.dispose();
    telefone.dispose();
    for (final campo in camposEndereco.values) {
      campo.dispose();
    }
    if (salvar != true || !mounted) return;
    try {
      await authApi.atualizarPerfil({
        'telefone': telefoneValor,
        'endereco': enderecoValor,
      });
      await _carregarConta();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dados pessoais atualizados.')),
        );
      }
    } on AuthApiException catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(erro.message)));
      }
    }
  }

  Future<void> _alterarSenha() async {
    final atual = TextEditingController();
    final nova = TextEditingController();
    final confirmacao = TextEditingController();
    final formulario = GlobalKey<FormState>();
    final salvar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Alterar senha'),
        content: Form(
          key: formulario,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PasswordFormField(
                controller: atual,
                decoration: const InputDecoration(labelText: 'Senha atual'),
                validator: (v) =>
                    (v ?? '').isEmpty ? 'Informe a senha atual.' : null,
              ),
              PasswordFormField(
                controller: nova,
                decoration: const InputDecoration(labelText: 'Nova senha'),
                validator: (v) =>
                    !senhaForte(v ?? '') ? mensagemSenhaForte : null,
              ),
              PasswordFormField(
                controller: confirmacao,
                decoration: const InputDecoration(
                  labelText: 'Confirme a nova senha',
                ),
                validator: (v) =>
                    v != nova.text ? 'As senhas não coincidem.' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (formulario.currentState?.validate() ?? false) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    final senhaAtual = atual.text;
    final novaSenha = nova.text;
    atual.dispose();
    nova.dispose();
    confirmacao.dispose();
    if (salvar != true || !mounted) return;
    try {
      await authApi.alterarSenha(senhaAtual: senhaAtual, novaSenha: novaSenha);
      if (mounted) {
        widget.repository.encerrarSessao();
        widget.onNavigate(AppPage.entrar);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Senha alterada. Entre novamente na conta.'),
          ),
        );
      }
    } on AuthApiException catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(erro.message)));
      }
    }
  }

  Widget _pageIntro(
    BuildContext context,
    String title,
    String subtitle, {
    Widget? action,
  }) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 16,
    runSpacing: 12,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
      ?action,
    ],
  );

  Widget _metric(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    String note,
  ) => _panel(
    context,
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: AppColors.primarySoft,
          child: Icon(icon, color: AppColors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                note,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panel(
    BuildContext context, {
    String? title,
    Widget? action,
    required Widget child,
  }) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                ?action,
              ],
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    ),
  );

  Widget _empty(IconData icon, String title, String message) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          children: [
            Icon(icon, size: 44, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.45),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _quickAction(IconData icon, String label, VoidCallback action) =>
      OutlinedButton.icon(
        onPressed: action,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      );

  Widget _dataRow(
    IconData icon,
    String label,
    String value, {
    bool last = false,
  }) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(
      border: last
          ? null
          : const Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 3),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    ),
  );
}
