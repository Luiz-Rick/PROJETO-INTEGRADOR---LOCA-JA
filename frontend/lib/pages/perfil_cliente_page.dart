import 'package:flutter/material.dart';

import '../app/locaja_app.dart';
import '../data/app_repository.dart';
import '../data/auth_api.dart';
import '../data/contratos_api.dart';
import '../theme/app_theme.dart';

enum _SecaoCliente { overview, rentals, payments, profile, security }

class PerfilClientePage extends StatefulWidget {
  const PerfilClientePage({
    super.key,
    required this.repository,
    required this.onNavigate,
  });

  final LocaJaRepository repository;
  final ValueChanged<AppPage> onNavigate;

  @override
  State<PerfilClientePage> createState() => _PerfilClientePageState();
}

class _PerfilClientePageState extends State<PerfilClientePage> {
  _SecaoCliente _secao = _SecaoCliente.overview;
  var _mostrarHistorico = false;
  late Future<List<Contrato>> _contratos;

  @override
  void initState() {
    super.initState();
    _contratos = authApi.autenticado
        ? contratosApi.listar()
        : Future.value(const <Contrato>[]);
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
    final perfil = widget.repository.perfilCliente;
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
              onSelected: (_) => setState(() => _secao = entry.key),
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
      LayoutBuilder(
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
                  '—',
                  'Contratos ainda não conectados',
                ),
              ),
              SizedBox(
                width: width,
                child: _metric(
                  context,
                  Icons.receipt_long_outlined,
                  'Próximo pagamento',
                  '—',
                  'Nenhuma cobrança disponível',
                ),
              ),
              SizedBox(
                width: width,
                child: _metric(
                  context,
                  Icons.calendar_month_outlined,
                  'Próxima devolução',
                  '—',
                  'Nenhuma data disponível',
                ),
              ),
            ],
          );
        },
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Aluguel atual',
        action: TextButton(
          onPressed: () => setState(() => _secao = _SecaoCliente.rentals),
          child: const Text('Ver aluguéis'),
        ),
        child: _empty(
          Icons.key_off_outlined,
          'Nenhum aluguel disponível',
          'Quando os contratos estiverem conectados, o veículo, período, '
              'retirada e devolução aparecerão aqui.',
        ),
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
              () => _indisponivel('Atendimento'),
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
                    subtitle: Text(
                      '${contrato.status} • ${contrato.quantidadeDiarias} diária(s)',
                    ),
                    trailing: Text(
                      'R\$ ${contrato.valorBase.toStringAsFixed(2)}',
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ],
  );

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
          onPressed: () => _indisponivel('Adicionar forma de pagamento'),
          icon: const Icon(Icons.add),
          label: const Text('Adicionar'),
        ),
        child: _empty(
          Icons.credit_card_off_outlined,
          'Nenhuma forma de pagamento cadastrada',
          'Cartões e outros meios serão exibidos após a integração segura '
              'com o provedor de pagamentos.',
        ),
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Histórico de pagamentos',
        child: _empty(
          Icons.receipt_long_outlined,
          'Nenhum pagamento disponível',
          'O histórico mostrará data, contrato, valor, status e comprovante '
              'quando os dados financeiros estiverem conectados.',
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
          onPressed: () => _indisponivel('Editar dados pessoais'),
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
            onPressed: () => _indisponivel('Alterar senha'),
            child: const Text('Alterar'),
          ),
        ),
      ),
      const SizedBox(height: 20),
      _panel(
        context,
        title: 'Sessões e acesso',
        child: _empty(
          Icons.devices_outlined,
          'Sessões não disponíveis',
          'O controle de dispositivos conectados será exibido após a '
              'implantação da autenticação.',
        ),
      ),
    ],
  );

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
