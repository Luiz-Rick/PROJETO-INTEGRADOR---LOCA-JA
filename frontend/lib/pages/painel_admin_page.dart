import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import '../data/api_autenticacao.dart';
import '../data/repositorio_aplicacao.dart';
import '../data/motos.dart';
import '../theme/app_theme.dart';
import '../widgets/moto_galeria.dart';
import '../widgets/password_field.dart';
import '../widgets/password_policy.dart';
import 'gestao_contratos_page.dart';
import 'gestao_frota_admin_page.dart';
import 'gestao_extras_admin_page.dart';

class PainelAdminPage extends StatefulWidget {
  const PainelAdminPage({super.key, required this.repository, this.authApi});

  final LocaJaRepository repository;
  final AuthApi? authApi;

  @override
  State<PainelAdminPage> createState() => _PainelAdminPageState();
}

class _PainelAdminPageState extends State<PainelAdminPage> {
  late final AuthApi _authApi = widget.authApi ?? authApi;
  Map<String, dynamic>? _dashboard;
  UsuarioAutenticado? _usuario;
  List<AdminCadastro> _cadastros = const [];
  String? _erroDashboard;
  String? _erroCadastros;

  @override
  void initState() {
    super.initState();
    if (widget.authApi != null) {
      _carregarDados();
      _carregarUsuario();
    }
  }

  Future<void> _carregarUsuario() async {
    final usuario = await _authApi.restaurarSessao();
    if (mounted && usuario != null) setState(() => _usuario = usuario);
  }

  Future<void> _carregarDados() async {
    await widget.repository.atualizarCatalogoMotos();
    Map<String, dynamic>? dashboard;
    List<AdminCadastro>? cadastros;
    String? erroDashboard;
    String? erroCadastros;

    try {
      dashboard = await _authApi.obterDashboardAdmin();
    } on AuthApiException catch (erro) {
      erroDashboard = erro.message;
    }

    try {
      cadastros = await _authApi.listarCadastrosAdmin();
    } on AuthApiException catch (erro) {
      erroCadastros = erro.message;
    }

    if (!mounted) return;
    setState(() {
      if (dashboard != null) _dashboard = dashboard;
      if (cadastros != null) _cadastros = cadastros;
      _erroDashboard = erroDashboard;
      _erroCadastros = erroCadastros;
    });
  }

  Widget _avisoDashboard() {
    if (_erroDashboard == null) return const SizedBox.shrink();
    return Card(
      child: ListTile(
        leading: const Icon(Icons.warning_amber_outlined),
        title: const Text('Métricas indisponíveis'),
        subtitle: Text(_erroDashboard!),
      ),
    );
  }

  String _statusReserva(dynamic valor) {
    final texto = '$valor'.replaceAll('_', ' ').toLowerCase().trim();
    if (texto.isEmpty || texto == 'null') return 'Sem status';
    return texto[0].toUpperCase() + texto.substring(1);
  }

  Future<void> _mostrarReservasDialog(
    BuildContext context,
    List<Map<String, dynamic>> reservas,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clientes com motos reservadas'),
        content: SizedBox(
          width: 520,
          child: reservas.isEmpty
              ? const Text('Nenhuma reserva pendente ou confirmada.')
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: reservas.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final reserva = reservas[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.person_outline),
                        title: Text('${reserva['nome_cliente'] ?? 'Cliente'}'),
                        subtitle: Text(
                          '${reserva['motocicleta'] ?? 'Motocicleta'} • '
                          '${reserva['codigo_contrato'] ?? 'Reserva'}',
                        ),
                        trailing: Text(
                          _statusReserva(reserva['status_locacao']),
                          textAlign: TextAlign.end,
                        ),
                      );
                    },
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Widget _cadastrosApi() {
    if (_erroCadastros != null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.error_outline),
          title: const Text('Não foi possível carregar os cadastros'),
          subtitle: Text(_erroCadastros!),
          trailing: IconButton(
            onPressed: _carregarDados,
            icon: const Icon(Icons.refresh),
          ),
        ),
      );
    }
    return _CadastrosClientesApiCard(
      cadastros: _cadastros,
      authApi: _authApi,
      onDecisao: (cadastro, status, [motivoRejeicao]) async {
        await _authApi.decidirCadastroAdmin(
          idCliente: cadastro.id,
          status: status,
          motivoRejeicao: motivoRejeicao,
        );
        await _carregarDados();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final dashboard = _dashboard;
    final vendedores = dashboard?['vendedores'] as List? ?? const [];
    final vendas = dashboard?['vendas_mes'] as num? ?? 0;
    final motos = dashboard?['motos_cadastradas'] as num? ?? 0;
    final motosDisponiveis = dashboard?['motos_disponiveis'] as num? ?? 0;
    final motosReservadas = dashboard?['motos_reservadas'] as num? ?? 0;
    final motosLocadas = dashboard?['motos_locadas'] as num? ?? 0;
    final motosManutencao = dashboard?['motos_manutencao'] as num? ?? 0;
    final reservas =
        (dashboard?['reservas'] as List?)
            ?.whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList() ??
        const <Map<String, dynamic>>[];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 20,
            compact ? 24 : 40,
            compact ? 16 : 20,
            56,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Painel do administrador',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Atualizar indicadores e disponibilidade',
                    onPressed: _carregarDados,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Acompanhe o desempenho do vendedor e gerencie os anúncios da frota.',
                style: TextStyle(color: AppColors.muted),
              ),
              if (_usuario != null) ...[
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  color: AppColors.surface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          child: Icon(Icons.admin_panel_settings_outlined),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _usuario!.nome,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _usuario!.email,
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _usuario!.nivelAcessoAdmin == 'TOTAL'
                              ? 'Administrador total'
                              : 'Administrador gerencial',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              if (widget.authApi != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GestaoContratosPage(auth: _authApi),
                      ),
                    ),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Contratos e análise facial'),
                  ),
                ),
              if (widget.authApi != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GestaoFrotaAdminPage(
                          auth: _authApi,
                          repository: widget.repository,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.two_wheeler),
                    label: const Text('Gerenciar frota e administradores'),
                  ),
                ),
              if (widget.authApi != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GestaoExtrasAdminPage(auth: _authApi),
                      ),
                    ),
                    icon: const Icon(Icons.inventory_2_outlined),
                    label: const Text('Gerenciar equipamentos extras'),
                  ),
                ),
              // Os indicadores permanecem informativos; somente reservas
              // abrem detalhes, sem alterar a altura dos demais cartões.
              ScrollConfiguration(
                behavior: const _AdminHorizontalScrollBehavior(),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      _MetricCard(
                        title: 'Vendas concluídas',
                        value: '$vendas',
                        icon: Icons.trending_up,
                      ),
                      _MetricCard(
                        title: 'Receita do mês',
                        value:
                            'R\$ ${((dashboard?['receita_mes'] as num?) ?? 0).toStringAsFixed(2)}',
                        icon: Icons.bar_chart,
                      ),
                      _MetricCard(
                        title: 'Motos cadastradas',
                        value: '$motos',
                        icon: Icons.two_wheeler,
                      ),
                      _MetricCard(
                        title: 'Motos disponíveis',
                        value: '$motosDisponiveis',
                        icon: Icons.check_circle_outline,
                      ),
                      _MetricCard(
                        title: 'Motos reservadas',
                        value: '$motosReservadas',
                        icon: Icons.event_available_outlined,
                        onTap: () => _mostrarReservasDialog(context, reservas),
                      ),
                      _MetricCard(
                        title: 'Motos em locação',
                        value: '$motosLocadas',
                        icon: Icons.route_outlined,
                      ),
                      _MetricCard(
                        title: 'Em manutenção',
                        value: '$motosManutencao',
                        icon: Icons.build_outlined,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (widget.authApi != null)
                _ProximasDevolucoesAdmin(dashboard: dashboard),
              if (widget.authApi != null) const SizedBox(height: 18),
              if (widget.authApi != null)
                _HistoricoFinanceiroAdmin(dashboard: dashboard),
              if (widget.authApi != null) const SizedBox(height: 18),
              if (widget.authApi != null) ...[
                _avisoDashboard(),
                _cadastrosApi(),
              ],
              if (widget.authApi == null)
                _CadastrosClientesCard(repository: widget.repository),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(compact ? 16 : 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informações do vendedor',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Consulte e gerencie os vendedores cadastrados.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 40,
                        runSpacing: 16,
                        children: [
                          for (final vendedor in vendedores)
                            _SellerInfo(
                              label: vendedor['nome'] as String,
                              value:
                                  '${vendedor['cargo'] ?? 'Vendedor'} • ${vendedor['email']} • ${vendedor['telefone'] ?? ''}',
                            ),
                          if (vendedores.isEmpty)
                            const _SellerInfo(
                              label: 'Vendedores',
                              value: 'Nenhum vendedor ativo cadastrado',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(compact ? 16 : 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Anúncios de motos',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _abrirCadastro(context),
                            icon: const Icon(Icons.add),
                            label: const Text('Adicionar moto'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Os anúncios cadastrados aqui ficam disponíveis no catálogo e na página inicial.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      for (final moto in widget.repository.motos)
                        _MotoAdminItem(
                          moto: moto,
                          compact: compact,
                          onEdit: () => _abrirEditor(context, moto),
                          onRemove: () => _removerMoto(context, moto),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _abrirCadastro(BuildContext context) => _abrirEditor(context);

  Future<void> _removerMoto(BuildContext context, Moto moto) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Remover ${moto.nome}'),
        content: Text(
          moto.sincronizadaBanco
              ? 'O anúncio será desativado no banco e sairá do catálogo e da página inicial.'
              : 'O anúncio sai do catálogo e da página inicial. Motos do catálogo '
                    'original voltam quando os dados locais do aplicativo são limpos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmado != true || !context.mounted) return;
    final sincronizadaNoBanco =
        widget.authApi != null && moto.sincronizadaBanco;
    if (sincronizadaNoBanco) {
      try {
        await _authApi.removerAnuncioMoto(moto.id);
      } on AuthApiException catch (erro) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Não foi possível remover: ${erro.message}'),
            ),
          );
        }
        return;
      }
    }
    widget.repository.removerMoto(moto.id);
    if (sincronizadaNoBanco) {
      await widget.repository.atualizarCatalogoMotos();
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Anúncio de ${moto.nome} removido.')),
    );
  }

  Future<void> _abrirEditor(BuildContext context, [Moto? motoOriginal]) async {
    final moto = await showDialog<Moto>(
      context: context,
      builder: (_) => _CadastroMotoDialog(
        moto: motoOriginal,
        sincronizarBanco: widget.authApi != null,
      ),
    );
    if (moto == null || !context.mounted) return;
    final sincronizarBanco = widget.authApi != null && moto.sincronizadaBanco;
    if (sincronizarBanco) {
      try {
        await _authApi.salvarAnuncioMoto(motoToAnuncioJson(moto));
      } on AuthApiException catch (erro) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Não foi possível salvar: ${erro.message}')),
          );
        }
        return;
      }
    }
    if (motoOriginal == null) {
      widget.repository.adicionarMoto(moto);
    } else {
      widget.repository.atualizarMoto(moto);
    }
    // Releia a fonte compartilhada após a gravação. Isso garante que painel,
    // home, catálogo e páginas de detalhe renderizem exatamente a versão que
    // foi publicada no servidor.
    if (sincronizarBanco) {
      await widget.repository.atualizarCatalogoMotos();
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            motoOriginal == null
                ? 'Moto cadastrada no banco e adicionada aos anúncios.'
                : 'Informações da moto atualizadas.',
          ),
        ),
      );
    }
  }
}

class _PerfilAdministradorCard extends StatefulWidget {
  const _PerfilAdministradorCard({required this.auth});

  final AuthApi auth;

  @override
  State<_PerfilAdministradorCard> createState() =>
      _PerfilAdministradorCardState();
}

class _PerfilAdministradorCardState extends State<_PerfilAdministradorCard> {
  final _nome = TextEditingController();
  final _atual = TextEditingController();
  final _nova = TextEditingController();
  final _confirmacao = TextEditingController();
  var _ocupado = false;

  @override
  void dispose() {
    _nome.dispose();
    _atual.dispose();
    _nova.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  Future<void> _salvarNome() async {
    if (_nome.text.trim().isEmpty) return;
    setState(() => _ocupado = true);
    try {
      await widget.auth.atualizarNomeFuncionario(_nome.text.trim());
      _nome.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nome atualizado com sucesso.')),
        );
      }
    } on AuthApiException catch (erro) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(erro.message)));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _salvarSenha() async {
    if (!senhaForte(_nova.text)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(mensagemSenhaForte)));
      return;
    }
    if (_nova.text != _confirmacao.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('As senhas não coincidem.')));
      return;
    }
    setState(() => _ocupado = true);
    try {
      await widget.auth.alterarSenha(
        senhaAtual: _atual.text,
        novaSenha: _nova.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Senha alterada. Faça login novamente.'),
          ),
        );
      }
    } on AuthApiException catch (erro) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(erro.message)));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: ExpansionTile(
      initiallyExpanded: false,
      leading: const Icon(Icons.manage_accounts_outlined),
      title: const Text('Meu perfil de administrador'),
      subtitle: const Text('Clique para alterar nome ou senha.'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            children: [
              TextField(
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Novo nome'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _ocupado ? null : _salvarNome,
                  child: const Text('Salvar nome'),
                ),
              ),
              const Divider(),
              PasswordTextField(
                controller: _atual,
                decoration: const InputDecoration(labelText: 'Senha atual'),
              ),
              const SizedBox(height: 8),
              PasswordTextField(
                controller: _nova,
                decoration: const InputDecoration(
                  labelText: 'Nova senha (mínimo 8 + complexidade)',
                ),
              ),
              const SizedBox(height: 8),
              PasswordTextField(
                controller: _confirmacao,
                decoration: const InputDecoration(
                  labelText: 'Confirmar nova senha',
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _ocupado ? null : _salvarSenha,
                  child: const Text('Alterar senha'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ProximasDevolucoesAdmin extends StatefulWidget {
  const _ProximasDevolucoesAdmin({required this.dashboard});

  final Map<String, dynamic>? dashboard;

  @override
  State<_ProximasDevolucoesAdmin> createState() =>
      _ProximasDevolucoesAdminState();
}

class _ProximasDevolucoesAdminState extends State<_ProximasDevolucoesAdmin> {
  final _buscaController = TextEditingController();
  final _dataController = TextEditingController();

  @override
  void dispose() {
    _buscaController.dispose();
    _dataController.dispose();
    super.dispose();
  }

  String _data(Object? valor) {
    final data = DateTime.tryParse('$valor')?.toLocal();
    if (data == null) return '$valor';
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year} às $hora:$minuto';
  }

  @override
  Widget build(BuildContext context) {
    final todos =
        (widget.dashboard?['proximas_devolucoes'] as List?)
            ?.whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList() ??
        const <Map<String, dynamic>>[];
    final busca = _buscaController.text.trim().toLowerCase();
    final dataBusca = _dataController.text.trim().toLowerCase();
    final devolucoes = todos.where((item) {
      final nome = '${item['nome_cliente'] ?? ''}'.toLowerCase();
      final contrato = '${item['codigo_contrato'] ?? ''}'.toLowerCase();
      final data = _data(item['data_hora_devolucao_prevista']).toLowerCase();
      return (busca.isEmpty ||
              nome.contains(busca) ||
              contrato.contains(busca)) &&
          (dataBusca.isEmpty || data.contains(dataBusca));
    }).toList();
    return Card(
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: const Icon(Icons.calendar_month_outlined),
        title: const Text('Próximas devoluções'),
        subtitle: const Text(
          'Clientes organizados por ordem alfabética e data prevista.',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscaController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Nome ou número do contrato',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 180,
                  child: TextField(
                    controller: _dataController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Data (dd/mm/aaaa)',
                      prefixIcon: Icon(Icons.event),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (devolucoes.isEmpty)
            const ListTile(
              leading: Icon(Icons.event_available_outlined),
              title: Text('Nenhuma devolução próxima'),
            )
          else
            for (final devolucao in devolucoes)
              ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text('${devolucao['nome_cliente'] ?? 'Cliente'}'),
                subtitle: Text(
                  '${devolucao['codigo_contrato'] ?? '-'} • ${devolucao['status_locacao'] ?? '-'}',
                ),
                trailing: Text(
                  _data(devolucao['data_hora_devolucao_prevista']),
                  textAlign: TextAlign.end,
                ),
              ),
        ],
      ),
    );
  }
}

class _HistoricoFinanceiroAdmin extends StatefulWidget {
  const _HistoricoFinanceiroAdmin({required this.dashboard});

  final Map<String, dynamic>? dashboard;

  @override
  State<_HistoricoFinanceiroAdmin> createState() =>
      _HistoricoFinanceiroAdminState();
}

class _HistoricoFinanceiroAdminState extends State<_HistoricoFinanceiroAdmin> {
  var _filtroVenda = 'TODOS';

  String _dinheiro(dynamic valor) {
    final numero = valor is num ? valor : num.tryParse('${valor ?? 0}') ?? 0;
    return 'R\$ ${numero.toStringAsFixed(2)}';
  }

  String _data(dynamic valor) {
    final texto = '$valor';
    if (texto == 'null' || texto.isEmpty) return '-';
    return texto.replaceFirst('T', ' ').split('.').first;
  }

  String _status(Map<String, dynamic> venda) {
    final status = '${venda['status'] ?? ''}'.toUpperCase();
    if (status == 'CONFIRMADO') return 'Aprovado';
    if (status == 'ESTORNADO') return 'Estornado';
    if (status == 'CANCELADO') return 'Cancelado';
    return status == 'PENDENTE' ? 'Pendente' : status;
  }

  @override
  Widget build(BuildContext context) {
    final todos =
        (widget.dashboard?['vendas'] as List?)?.whereType<Map>().toList() ??
        const <Map>[];
    final vendas = todos.where((venda) {
      return _filtroVenda == 'TODOS' || venda['status'] == _filtroVenda;
    }).toList();
    final devolucoes = widget.dashboard?['devolucoes_mes'] as num? ?? 0;
    final devolvido = widget.dashboard?['devolvido_mes'] as num? ?? 0;

    return Card(
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: const Icon(Icons.receipt_long_outlined),
        title: const Text('Vendas e recebimentos do mês'),
        subtitle: Text(
          '${widget.dashboard?['vendas_mes'] ?? 0} vendas confirmadas ou estornadas • '
          '$devolucoes devoluções • ${_dinheiro(devolvido)} devolvido',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Wrap(
              spacing: 8,
              children: [
                for (final filtro in const [
                  'TODOS',
                  'CONFIRMADO',
                  'ESTORNADO',
                  'CANCELADO',
                ])
                  ChoiceChip(
                    label: Text(switch (filtro) {
                      'CONFIRMADO' => 'Aprovados',
                      'ESTORNADO' => 'Estornados',
                      'CANCELADO' => 'Cancelados',
                      _ => 'Todos',
                    }),
                    selected: _filtroVenda == filtro,
                    onSelected: (_) => setState(() => _filtroVenda = filtro),
                  ),
              ],
            ),
          ),
          if (vendas.isEmpty)
            const ListTile(
              leading: Icon(Icons.receipt_long_outlined),
              title: Text('Nenhuma venda registrada neste mês'),
            )
          else
            for (final venda in vendas)
              Builder(
                builder: (context) {
                  final registro = Map<String, dynamic>.from(venda);
                  final motivo =
                      '${registro['motivo_estorno'] ?? registro['descricao'] ?? ''}'
                          .trim();
                  final status = _status(registro);
                  final cor = status == 'Aprovado'
                      ? Colors.green
                      : status == 'Estornado'
                      ? Colors.orange
                      : status == 'Pendente'
                      ? Colors.amber
                      : Colors.red;
                  return ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    minVerticalPadding: 4,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: CircleAvatar(
                      backgroundColor: cor.withValues(alpha: 0.12),
                      foregroundColor: cor,
                      child: Icon(
                        status == 'Estornado'
                            ? Icons.assignment_return_outlined
                            : status == 'Aprovado'
                            ? Icons.check_circle_outline
                            : Icons.receipt_outlined,
                      ),
                    ),
                    title: Text(
                      '${registro['cliente'] ?? 'Cliente'} • ${registro['motocicleta'] ?? 'Motocicleta'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${registro['codigo_contrato'] ?? 'Locação ${registro['id_locacao']}'} • '
                      '${registro['forma_pagamento'] ?? '-'} • '
                      '${status == 'Estornado' ? 'Estorno em ' : ''}'
                      '${_data(status == 'Estornado' ? registro['data_reembolso'] : registro['data_venda'])}'
                      '${motivo.isEmpty ? '' : '\nMotivo: $motivo'}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: SizedBox(
                      width: 132,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              _dinheiro(registro['valor']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(status, style: TextStyle(color: cor)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }
}

class _CadastrosClientesApiCard extends StatelessWidget {
  const _CadastrosClientesApiCard({
    required this.cadastros,
    required this.authApi,
    required this.onDecisao,
  });

  final List<AdminCadastro> cadastros;
  final AuthApi authApi;
  final Future<void> Function(
    AdminCadastro cadastro,
    String status, [
    String? motivoRejeicao,
  ])
  onDecisao;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Fila de cadastros pendentes',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.pending_actions_outlined, size: 18),
                  label: Text(
                    '${cadastros.length} pendente${cadastros.length == 1 ? '' : 's'}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Documentos e dados pessoais são exibidos somente após autorização do backend.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            if (cadastros.isEmpty)
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.inbox_outlined),
                title: Text('Nenhum cadastro pendente'),
              )
            else
              for (final cadastro in cadastros)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    child: Icon(Icons.person_outline),
                  ),
                  title: Text(cadastro.nome),
                  subtitle: Text('${cadastro.email} • CPF ${cadastro.cpf}'),
                  trailing: FilledButton(
                    onPressed: () => _abrirAnalise(context, cadastro),
                    child: const Text('Analisar'),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirAnalise(
    BuildContext context,
    AdminCadastro cadastro,
  ) async {
    var processando = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Análise de ${cadastro.nome}'),
          content: SizedBox(
            width: 850,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dados pessoais',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  _CadastroInfo(label: 'Nome', value: cadastro.nome),
                  _CadastroInfo(label: 'E-mail', value: cadastro.email),
                  _CadastroInfo(label: 'CPF', value: cadastro.cpf),
                  _CadastroInfo(label: 'RG', value: cadastro.rg),
                  _CadastroInfo(
                    label: 'Nascimento',
                    value: cadastro.dataNascimento,
                  ),
                  _CadastroInfo(label: 'Telefone', value: cadastro.telefone),
                  const Divider(),
                  Text(
                    'Endereço',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  _CadastroInfo(label: 'CEP', value: cadastro.cep),
                  _CadastroInfo(
                    label: 'Logradouro',
                    value: cadastro.logradouro,
                  ),
                  _CadastroInfo(
                    label: 'Número',
                    value: cadastro.numeroEndereco,
                  ),
                  _CadastroInfo(
                    label: 'Complemento',
                    value: cadastro.complemento,
                  ),
                  _CadastroInfo(label: 'Cidade', value: cadastro.cidade),
                  _CadastroInfo(label: 'UF', value: cadastro.uf),
                  const Divider(),
                  Text(
                    'Contato de emergência',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  _CadastroInfo(
                    label: 'Nome',
                    value: cadastro.nomeContatoEmergencia,
                  ),
                  _CadastroInfo(
                    label: 'Telefone',
                    value: cadastro.telefoneContatoEmergencia,
                  ),
                  const Divider(),
                  Text('CNH', style: Theme.of(context).textTheme.titleLarge),
                  _CadastroInfo(label: 'CNH', value: cadastro.cnhNumero),
                  _CadastroInfo(
                    label: 'Categoria',
                    value: cadastro.cnhCategoria,
                  ),
                  _CadastroInfo(
                    label: 'Validade CNH',
                    value: cadastro.cnhValidade,
                  ),
                  const Text(
                    'A data de emissão não é coletada neste cadastro. Confira a validade no documento original.',
                  ),
                  const SizedBox(height: 12),
                  for (final documento in cadastro.documentos.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            documento.key,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.zoom_in),
                            label: const Text('Ampliar imagem'),
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (viewerContext) => Dialog(
                                child: SizedBox(
                                  width: 1000,
                                  height:
                                      MediaQuery.sizeOf(viewerContext).height *
                                      0.85,
                                  child: Column(
                                    children: [
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: IconButton(
                                          tooltip: 'Fechar imagem',
                                          icon: const Icon(Icons.close),
                                          onPressed: () =>
                                              Navigator.pop(viewerContext),
                                        ),
                                      ),
                                      Expanded(
                                        child: InteractiveViewer(
                                          minScale: 1,
                                          maxScale: 5,
                                          child: Center(
                                            child: Image.network(
                                              '${ApiConfig.baseUrl}${documento.value}',
                                              headers:
                                                  authApi.headersAutenticacao,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Image.network(
                            '${ApiConfig.baseUrl}${documento.value}',
                            headers: authApi.headersAutenticacao,
                            height: 280,
                            width: double.infinity,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Text(
                              'Não foi possível carregar ${documento.key}.',
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: processando
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: const Text('Fechar'),
            ),
            TextButton(
              onPressed: processando
                  ? null
                  : () async {
                      final motivo = await _pedirMotivoRecusa(
                        dialogContext,
                        cadastro,
                      );
                      if (motivo == null) return;
                      setState(() => processando = true);
                      await onDecisao(cadastro, 'rejeitado', motivo);
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                    },
              child: const Text('Rejeitar'),
            ),
            FilledButton(
              onPressed: processando
                  ? null
                  : () async {
                      setState(() => processando = true);
                      await onDecisao(cadastro, 'aprovado');
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                    },
              child: const Text('Aprovar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _pedirMotivoRecusa(
    BuildContext context,
    AdminCadastro cadastro,
  ) => showDialog<String>(
    context: context,
    builder: (_) => _DialogoMotivoRecusa(nomeCliente: cadastro.nome),
  );
}

class _DialogoMotivoRecusa extends StatefulWidget {
  const _DialogoMotivoRecusa({required this.nomeCliente});

  final String nomeCliente;

  @override
  State<_DialogoMotivoRecusa> createState() => _DialogoMotivoRecusaState();
}

class _DialogoMotivoRecusaState extends State<_DialogoMotivoRecusa> {
  final _formKey = GlobalKey<FormState>();
  final _motivoController = TextEditingController();
  final _contextoIaController = TextEditingController();

  @override
  void dispose() {
    _motivoController.dispose();
    _contextoIaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Motivo da recusa'),
    content: SizedBox(
      width: 540,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explique para ${widget.nomeCliente} por que o cadastro não foi aprovado.',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _motivoController,
                autofocus: true,
                minLines: 3,
                maxLines: 6,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Motivo da recusa',
                  hintText: 'Ex.: a imagem da CNH está ilegível.',
                  alignLabelWithHint: true,
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().length < 10) {
                    return 'Informe um motivo com ao menos 10 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_outlined,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Assistente de IA — integração inicial',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Este campo prepara a integração futura para sugerir a redação do motivo. A decisão continua humana e nenhum documento, CPF, CNH ou imagem é enviado pela tela.',
                      style: TextStyle(color: AppColors.muted, height: 1.35),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _contextoIaController,
                      minLines: 2,
                      maxLines: 3,
                      maxLength: 300,
                      decoration: const InputDecoration(
                        labelText: 'Contexto para a IA (opcional)',
                        hintText:
                            'Ex.: tornar a mensagem mais clara e cordial.',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Voltar'),
      ),
      FilledButton.icon(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            Navigator.pop(context, _motivoController.text.trim());
          }
        },
        icon: const Icon(Icons.cancel_outlined),
        label: const Text('Confirmar recusa'),
      ),
    ],
  );
}

// Kept for local repository compatibility with existing widget tests.
// ignore: unused_element
class _CadastrosClientesCard extends StatelessWidget {
  const _CadastrosClientesCard({required this.repository});

  final LocaJaRepository repository;

  @override
  Widget build(BuildContext context) {
    final cadastros = repository.cadastrosClientes;
    final pendentes = cadastros
        .where((cadastro) => cadastro.status == StatusCadastroCliente.pendente)
        .length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Análise de cadastros',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.pending_actions_outlined, size: 18),
                  label: Text(
                    '$pendentes pendente${pendentes == 1 ? '' : 's'}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Revise os dados informados e as imagens enviadas no cadastro. '
              'A aprovação abaixo é apenas demonstrativa; não confirma '
              'autenticidade dos documentos nem cria uma conta real.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            if (cadastros.isEmpty)
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.inbox_outlined),
                title: Text('Nenhum cadastro para analisar'),
                subtitle: Text(
                  'Novas solicitações de cadastro aparecerão aqui enquanto '
                  'o aplicativo estiver aberto.',
                ),
              )
            else
              for (final cadastro in cadastros)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primarySoft,
                    foregroundImage: MemoryImage(cadastro.fotoRosto),
                    child: const Icon(Icons.person_outline),
                  ),
                  title: Text(cadastro.nome),
                  subtitle: Text(
                    '${cadastro.email} • ${_statusLabel(cadastro.status)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: TextButton(
                    onPressed: () => _abrirAnalise(context, cadastro),
                    child: Text(
                      cadastro.status == StatusCadastroCliente.pendente
                          ? 'Analisar'
                          : 'Ver detalhes',
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(StatusCadastroCliente status) => switch (status) {
    StatusCadastroCliente.pendente => 'Pendente',
    StatusCadastroCliente.aprovado => 'Aprovado (demo)',
    StatusCadastroCliente.recusado => 'Recusado (demo)',
  };

  Future<void> _abrirAnalise(
    BuildContext context,
    CadastroCliente cadastro,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Análise de ${cadastro.nome}'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Dados informados',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                _CadastroInfo(label: 'E-mail', value: cadastro.email),
                _CadastroInfo(label: 'CPF', value: cadastro.cpf),
                _CadastroInfo(
                  label: 'RG / identidade',
                  value: cadastro.documentoIdentidade,
                ),
                _CadastroInfo(
                  label: 'Nascimento',
                  value: cadastro.dataNascimento,
                ),
                _CadastroInfo(label: 'Telefone', value: cadastro.telefone),
                _CadastroInfo(
                  label: 'Endereço',
                  value: cadastro.enderecoCompleto,
                ),
                _CadastroInfo(
                  label: 'CNH',
                  value:
                      '${cadastro.numeroCnh} • Categoria ${cadastro.categoriaCnh} • '
                      'Validade ${cadastro.validadeCnh}',
                ),
                _CadastroInfo(
                  label: 'Contato de emergência',
                  value:
                      '${cadastro.contatoEmergencia} • '
                      '${cadastro.telefoneEmergencia}',
                ),
                const SizedBox(height: 16),
                const Text(
                  'Imagens anexadas (visualização local)',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _DocumentoPreview(
                      titulo: 'Frente da CNH',
                      imagem: cadastro.fotoFrenteCnh,
                    ),
                    _DocumentoPreview(
                      titulo: 'Verso da CNH',
                      imagem: cadastro.fotoVersoCnh,
                    ),
                    _DocumentoPreview(
                      titulo: 'Foto do rosto',
                      imagem: cadastro.fotoRosto,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Esta tela não faz verificação biométrica, consulta de '
                  'documentos ou validação oficial. A decisão é local e '
                  'temporária, apenas para demonstração.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fechar'),
          ),
          if (cadastro.status == StatusCadastroCliente.pendente) ...[
            TextButton(
              onPressed: () {
                repository.atualizarStatusCadastroCliente(
                  cadastro.id,
                  StatusCadastroCliente.recusado,
                );
                Navigator.pop(dialogContext);
              },
              child: const Text('Recusar'),
            ),
            FilledButton(
              onPressed: () {
                repository.atualizarStatusCadastroCliente(
                  cadastro.id,
                  StatusCadastroCliente.aprovado,
                );
                Navigator.pop(dialogContext);
              },
              child: const Text('Aprovar demonstrativamente'),
            ),
          ],
        ],
      ),
    );
  }
}

class _CadastroInfo extends StatelessWidget {
  const _CadastroInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final rotulo = Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 16),
        );
        final conteudo = Text(
          value.isEmpty ? 'Não informado' : value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
        );
        if (constraints.maxWidth < 480) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [rotulo, const SizedBox(height: 3), conteudo],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 180, child: rotulo),
            Expanded(child: conteudo),
          ],
        );
      },
    ),
  );
}

class _DocumentoPreview extends StatelessWidget {
  const _DocumentoPreview({required this.titulo, required this.imagem});

  final String titulo;
  final Uint8List imagem;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 155,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(
            imagem,
            width: 155,
            height: 110,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(
              width: 155,
              height: 110,
              child: Center(child: Icon(Icons.broken_image_outlined)),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(titulo, style: Theme.of(context).textTheme.bodySmall),
      ],
    ),
  );
}

class _MotoAdminItem extends StatelessWidget {
  const _MotoAdminItem({
    required this.moto,
    required this.compact,
    required this.onEdit,
    required this.onRemove,
  });

  final Moto moto;
  final bool compact;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final detalhes = moto.disponivelParaAluguel
        ? '${formatarPreco(moto.precoDia)}/dia • '
              '${formatarPreco(moto.valorSemanal)}/semana • '
              '${formatarPreco(moto.valorMensal)}/mês'
              '${moto.quantidadeTotal == null ? '' : '\n${moto.quantidadeDisponivel ?? 0} disponível(is) • ${moto.quantidadeReservada ?? 0} reservada(s) • ${moto.quantidadeLocada ?? 0} em locação • ${moto.quantidadeManutencao ?? 0} em manutenção • ${moto.quantidadeTotal} total'}'
        : 'Aluguel indisponível';
    final imagem = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(width: 64, height: 52, child: MotoFoto(moto: moto)),
    );
    final acoes = Wrap(
      spacing: 4,
      children: [
        IconButton(
          tooltip: 'Editar ${moto.nome}',
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Remover ${moto.nome}',
          onPressed: onRemove,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
    if (!compact) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: imagem,
        title: Text(moto.nome),
        subtitle: Text(detalhes),
        trailing: acoes,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              imagem,
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  moto.nome,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(detalhes, style: const TextStyle(color: AppColors.muted)),
          Align(alignment: Alignment.centerRight, child: acoes),
          const Divider(height: 1),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 14),
    child: SizedBox(
      width: 250,
      height: 116,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 28),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        title,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _AdminHorizontalScrollBehavior extends MaterialScrollBehavior {
  const _AdminHorizontalScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    ...super.dragDevices,
    PointerDeviceKind.mouse,
  };
}

class _SellerInfo extends StatelessWidget {
  const _SellerInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 210,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

class _CadastroMotoDialog extends StatefulWidget {
  const _CadastroMotoDialog({this.moto, required this.sincronizarBanco});

  final Moto? moto;
  final bool sincronizarBanco;

  @override
  State<_CadastroMotoDialog> createState() => _CadastroMotoDialogState();
}

class _CadastroMotoDialogState extends State<_CadastroMotoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _nome;
  late final TextEditingController _marca;
  late final TextEditingController _anoFabricacao;
  late final TextEditingController _cilindrada;
  late final TextEditingController _consumo;
  late final TextEditingController _precoDia;
  late final TextEditingController _descricao;
  late final TextEditingController _indicacao;
  late final TextEditingController _destaque;
  late List<Uint8List> _fotos;
  var _categoria = 'Urbana';
  var _cambio = 'Manual';
  var _aluguel = true;

  @override
  void initState() {
    super.initState();
    final moto = widget.moto;
    _nome = TextEditingController(text: moto?.nome ?? '');
    _marca = TextEditingController(text: moto?.marca ?? '');
    _anoFabricacao = TextEditingController(
      text: '${moto?.anoFabricacao ?? DateTime.now().year}',
    );
    _cilindrada = TextEditingController(text: moto?.cilindrada ?? '');
    _consumo = TextEditingController(text: moto?.consumo ?? '');
    _precoDia = TextEditingController(
      text: moto == null || moto.precoDia == 0 ? '' : '${moto.precoDia}',
    );
    _descricao = TextEditingController(text: moto?.descricao ?? '');
    _indicacao = TextEditingController(text: moto?.indicacao ?? '');
    _destaque = TextEditingController(text: moto?.destaque ?? '');
    _fotos = List.of(moto?.fotos ?? const []);
    if (moto != null) {
      _categoria = moto.categoria;
      _cambio = moto.cambio;
      _aluguel = moto.disponivelParaAluguel;
    }
  }

  @override
  void dispose() {
    _nome.dispose();
    _marca.dispose();
    _anoFabricacao.dispose();
    _cilindrada.dispose();
    _consumo.dispose();
    _precoDia.dispose();
    _descricao.dispose();
    _indicacao.dispose();
    _destaque.dispose();
    super.dispose();
  }

  String? _validarObrigatorio(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obrigatório' : null;

  String? _validarNomeModelo(String? value) {
    final nome = (value ?? '').trim();
    if (nome.isEmpty) return 'Campo obrigatório';
    if (nome.length > 100) return 'O nome/modelo deve ter até 100 caracteres';
    return null;
  }

  String? _validarMarca(String? value) {
    final marca = (value ?? '').trim();
    if (marca.isEmpty && (widget.moto?.sincronizadaBanco ?? true)) {
      return 'Informe a marca';
    }
    if (marca.length > 50) return 'A marca deve ter até 50 caracteres';
    return null;
  }

  String? _validarAnoFabricacao(String? value) {
    final ano = int.tryParse((value ?? '').trim());
    if (ano == null || ano < 1900 || ano > DateTime.now().year + 1) {
      return 'Informe um ano de fabricação válido';
    }
    return null;
  }

  Future<void> _adicionarFotos() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Escolher varias fotos da galeria'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Tirar uma foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    late final List<XFile> picked;
    if (source == ImageSource.gallery) {
      picked = await _picker.pickMultiImage(imageQuality: 82, maxWidth: 1600);
    } else {
      final foto = await _picker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1600,
      );
      picked = foto == null ? [] : [foto];
    }
    final bytes = await Future.wait(picked.map((foto) => foto.readAsBytes()));
    if (!mounted) return;
    setState(() => _fotos.addAll(bytes));
  }

  String? _validarPreco(String? value, bool ativo) {
    if (!ativo) return null;
    final preco = num.tryParse((value ?? '').trim());
    return preco == null ||
            !preco.isFinite ||
            preco <= 0 ||
            preco > 99999999.99 ||
            (preco * 100 - (preco * 100).round()).abs() > 0.00001
        ? 'Informe um valor maior que zero'
        : null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    final diaria = num.tryParse(_precoDia.text.trim());
    final motoOriginal = widget.moto;
    Navigator.of(context).pop(
      Moto(
        id: motoOriginal?.id ?? 'moto-${DateTime.now().microsecondsSinceEpoch}',
        nome: _nome.text.trim(),
        marca: _marca.text.trim(),
        categoria: _categoria,
        cilindrada: _cilindrada.text.trim(),
        cambio: _cambio,
        consumo: _consumo.text.trim(),
        precoDia: diaria ?? 0,
        imagem: motoOriginal?.imagem ?? 'assets/images/cg160.jpg',
        anoFabricacao: int.parse(_anoFabricacao.text.trim()),
        descricao: _descricao.text.trim(),
        indicacao: _indicacao.text.trim(),
        sincronizadaBanco:
            motoOriginal?.sincronizadaBanco ?? widget.sincronizarBanco,
        destaque: _destaque.text.trim().isEmpty ? null : _destaque.text.trim(),
        disponivelParaAluguel: _aluguel,
        quantidadeTotal: motoOriginal?.quantidadeTotal,
        quantidadeDisponivel: motoOriginal?.quantidadeDisponivel,
        quantidadeReservada: motoOriginal?.quantidadeReservada,
        quantidadeLocada: motoOriginal?.quantidadeLocada,
        quantidadeManutencao: motoOriginal?.quantidadeManutencao,
        fotos: List.unmodifiable(_fotos),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.moto == null ? 'Adicionar moto' : 'Editar moto'),
    content: SizedBox(
      width: 560,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Nome/modelo'),
                validator: _validarNomeModelo,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _marca,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Marca'),
                validator: _validarMarca,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _anoFabricacao,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Ano de fabricação',
                ),
                validator: _validarAnoFabricacao,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: const InputDecoration(labelText: 'Categoria'),
                items: const ['Urbana', 'Scooter', 'Esportiva', 'Trail']
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _categoria = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cilindrada,
                decoration: const InputDecoration(labelText: 'Cilindrada'),
                validator: _validarObrigatorio,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _cambio,
                decoration: const InputDecoration(labelText: 'Câmbio'),
                items: const ['Manual', 'Automático', 'Semiautomático']
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _cambio = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _consumo,
                decoration: const InputDecoration(
                  labelText: 'Consumo (ex.: 35 km/l)',
                ),
                validator: _validarObrigatorio,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descricao,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descricao'),
                validator: _validarObrigatorio,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _indicacao,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Indicacao de uso',
                ),
                validator: _validarObrigatorio,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _destaque,
                decoration: const InputDecoration(
                  labelText: 'Selo de destaque (opcional)',
                ),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _aluguel,
                title: const Text('Anunciar para aluguel'),
                onChanged: (value) => setState(() {
                  _aluguel = value ?? false;
                  if (!_aluguel) {
                    _precoDia.clear();
                  }
                }),
              ),
              TextFormField(
                controller: _precoDia,
                enabled: _aluguel,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Diária (R\$)',
                  prefixText: 'R\$ ',
                ),
                validator: (value) => _validarPreco(value, _aluguel),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Fotos da moto',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              if (_fotos.isEmpty && widget.moto != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SizedBox(
                    width: 64,
                    height: 52,
                    child: MotoFoto(moto: widget.moto!),
                  ),
                  title: const Text('Foto atual do catálogo'),
                  subtitle: const Text(
                    'Adicionar fotos novas substitui esta imagem nos anúncios.',
                  ),
                ),
              if (_fotos.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var index = 0; index < _fotos.length; index++)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(
                              _fotos[index],
                              width: 92,
                              height: 76,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: IconButton.filled(
                              tooltip: 'Remover foto',
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  setState(() => _fotos.removeAt(index)),
                              icon: const Icon(Icons.close, size: 16),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _adicionarFotos,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Adicionar fotos'),
              ),
              const SizedBox(height: 6),
              const Text(
                'As fotos ficam somente na memória desta demonstração. O envio e armazenamento permanentes serão feitos pelo back-end.',
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      ElevatedButton(
        onPressed: _salvar,
        child: Text(widget.moto == null ? 'Publicar' : 'Salvar alterações'),
      ),
    ],
  );
}
