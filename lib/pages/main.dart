import 'package:flutter/material.dart';
import '../data/motos.dart';
import '../app/locaja_app.dart';
import '../pages/motos_page.dart';
import '../theme/app_theme.dart';
import '../widgets/site/card_das_motos.dart';

// Execute isoladamente: flutter run -t lib/pages/main.dart
void main() => runApp(const LoginDemoApp());

const _green = Color(0xFF006B3F);
const _dark = Color(0xFF003D29);

class LoginDemoApp extends StatelessWidget {
  const LoginDemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,                                                                                    //a tela não esta conectado com o resto do site, a tela esta carregando com erro\\ 19/09/2026 (pendente correção)
    title: 'LocaJá | Área do cliente',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: _green, primary: _green),
      scaffoldBackgroundColor: const Color(0xFFF4F7F5),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF7F9F8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.all(18),
      ),
    ),
    home: const CustomerAreaPage(),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _rememberEmail = false;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Informe seu e-mail.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Informe um e-mail válido.';
    }
    return null;
  }

  Future<void> _info(String title, String message) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Entendi'),
        ),
      ],
    ),
  );

  Future<void> _login() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() => _loading = false);
    _password.clear();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CustomerAreaPage(email: _email.text.trim()),
      ),
    );
    if (!mounted) return;
    if (!_rememberEmail) _email.clear();
  }

  Future<void> _recoverPassword() async {
    final error = _validateEmail(_email.text);
    if (error != null) {
      await _info(
        'Recuperar acesso',
        '$error Preencha o campo de e-mail para testar a recuperação.',
      );
      return;
    }
    await _info(
      'Recuperação de senha • demonstração',
      'Na versão integrada, um link de recuperação será enviado para '
          '${_email.text.trim()}. Nenhum e-mail foi enviado neste teste.',
    );
  }

  Widget _benefit(IconData icon, String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFFFD454), size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFFC9DDD3), height: 1.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _presentation(bool wide) => Container(
    padding: EdgeInsets.all(wide ? 44 : 28),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [_dark, _green],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.directions_car_filled_rounded,
              color: Color(0xFFFFD454),
              size: 36,
            ),
            SizedBox(width: 12),
            Text(
              'LocaJá',
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        SizedBox(height: wide ? 56 : 28),
        Text(
          'Seu próximo destino\ncomeça aqui.',
          style: TextStyle(
            color: Colors.white,
            fontSize: wide ? 40 : 30,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Mais liberdade para ir. Mais facilidade para alugar.',
          style: TextStyle(color: Color(0xFFC9DDD3), fontSize: 17, height: 1.5),
        ),
        if (wide) ...[
          const SizedBox(height: 16),
          _benefit(
            Icons.event_available_outlined,
            'Suas reservas em um só lugar',
            'Consulte datas, retirada e devolução do veículo.',
          ),
          _benefit(
            Icons.description_outlined,
            'Tudo para sua locação',
            'Acompanhe contratos e pagamentos pela sua conta.',
          ),
          _benefit(
            Icons.support_agent,
            'Conte com a nossa equipe',
            'Tire dúvidas antes, durante e depois da viagem.',
          ),
          const SizedBox(height: 36),
        ],
      ],
    ),
  );

  Widget _loginForm() => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
    ),
    child: AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'ÁREA DO CLIENTE',
              style: TextStyle(
                color: _green,
                fontSize: 12,
                letterSpacing: 2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Que bom ter você aqui!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: _dark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Entre para acompanhar suas locações e planejar sua próxima viagem.',
              style: TextStyle(color: Colors.black54, height: 1.5),
            ),
            const SizedBox(height: 28),
            TextFormField(
              controller: _email,
              enabled: !_loading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              autocorrect: false,
              validator: _validateEmail,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                hintText: 'voce@exemplo.com',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _password,
              enabled: !_loading,
              obscureText: _hidePassword,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _login(),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Informe sua senha.' : null,
              decoration: InputDecoration(
                labelText: 'Senha',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _hidePassword ? 'Mostrar senha' : 'Ocultar senha',
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Lembrar meu e-mail neste teste',
                style: TextStyle(fontSize: 14),
              ),
              value: _rememberEmail,
              onChanged: _loading
                  ? null
                  : (value) => setState(() => _rememberEmail = value ?? false),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _loading ? null : _recoverPassword,
                child: const Text('Esqueci minha senha'),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _loading ? null : _login,
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Entrar na minha conta',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Primeira vez por aqui?'),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () => _info(
                'Criar minha conta',
                'O cadastro será conectado em uma próxima etapa. Na locação, você poderá informar seus dados pessoais, contato e CNH. Nenhum dado é coletado neste teste.',
              ),
              child: const Text('Criar minha conta'),
            ),
            const SizedBox(height: 18),
            const Text(
              'Ambiente de demonstração • Use dados fictícios.\nO e-mail é lembrado apenas enquanto esta tela estiver aberta.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          return SingleChildScrollView(
            padding: EdgeInsets.all(wide ? 40 : 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  children: [
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _presentation(true)),
                          const SizedBox(width: 32),
                          Expanded(child: _loginForm()),
                        ],
                      )
                    else ...[
                      _presentation(false),
                      const SizedBox(height: 20),
                      _loginForm(),
                    ],
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      children: [
                        TextButton.icon(
                          onPressed: () => _info(
                            'Precisa de ajuda?',
                            'Na versão integrada, este espaço terá os canais oficiais de atendimento da locadora. O suporte não está conectado nesta demonstração.',
                          ),
                          icon: const Icon(Icons.support_agent, size: 18),
                          label: const Text('Precisa de ajuda?'),
                        ),
                        TextButton(
                          onPressed: () => _info(
                            'Termos de uso',
                            'Esta é uma tela de teste. Os termos oficiais de locação deverão ser disponibilizados antes do uso real do serviço.',
                          ),
                          child: const Text('Termos de uso'),
                        ),
                        TextButton(
                          onPressed: () => _info(
                            'Privacidade',
                            'Esta demonstração não envia os dados digitados a um servidor. A política oficial de privacidade será disponibilizada na versão integrada.',
                          ),
                          child: const Text('Privacidade'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

enum _CustomerSection { overview, rentals, payments, profile, security }

class CustomerAreaPage extends StatefulWidget {
  const CustomerAreaPage({super.key, this.email});

  final String? email;

  @override
  State<CustomerAreaPage> createState() => _CustomerAreaPageState();
}

class _CustomerAreaPageState extends State<CustomerAreaPage> {
  _CustomerSection _section = _CustomerSection.overview;
  bool _sidebarExpanded = true;

  Future<void> _unavailable(String feature) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.link_off_rounded, color: _green),
      title: Text(feature),
      content: const Text(
        'Esta ação depende da autenticação e do banco de dados da locadora. '
        'Ela será habilitada quando esses serviços estiverem conectados.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Entendi'),
        ),
      ],
    ),
  );

  String get _title => switch (_section) {
    _CustomerSection.overview => 'Visão geral',
    _CustomerSection.rentals => 'Meus aluguéis',
    _CustomerSection.payments => 'Pagamentos',
    _CustomerSection.profile => 'Dados pessoais',
    _CustomerSection.security => 'Segurança',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF4F7F5),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= 920;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (desktop) _sidebar(),
              Expanded(
                child: Column(
                  children: [
                    _topBar(desktop),
                    if (!desktop) _mobileNavigation(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(desktop ? 32 : 16),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: _content(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _sidebar() => AnimatedContainer(
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeInOut,
    width: _sidebarExpanded ? 260 : 0,
    clipBehavior: Clip.hardEdge,
    color: _dark,
    child: SizedBox(
      width: 260,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 28),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  'assets/images/locaja-logo.png',
                  width: 132,
                  height: 76,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerLeft,
                  semanticLabel: 'Loca Já',
                ),
              ),
            ),
            ..._CustomerSection.values.map(_navigationTile),
            const Spacer(),
            const Divider(color: Color(0xFF356754)),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.white70),
              title: const Text(
                'Sair da conta',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                if (Navigator.canPop(context)) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    ),
  );

  Widget _navigationTile(_CustomerSection item) {
    final selected = _section == item;
    final info = _sectionInfo(item);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: ListTile(
        selected: selected,
        selectedTileColor: const Color(0xFF0D7D50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Icon(info.$1, color: selected ? Colors.white : Colors.white70),
        title: Text(
          info.$2,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        onTap: () => setState(() => _section = item),
      ),
    );
  }

  (IconData, String) _sectionInfo(_CustomerSection item) => switch (item) {
    _CustomerSection.overview => (Icons.grid_view_rounded, 'Visão geral'),
    _CustomerSection.rentals => (Icons.two_wheeler_rounded, 'Meus aluguéis'),
    _CustomerSection.payments => (
      Icons.account_balance_wallet_outlined,
      'Pagamentos',
    ),
    _CustomerSection.profile => (
      Icons.person_outline_rounded,
      'Dados pessoais',
    ),
    _CustomerSection.security => (Icons.shield_outlined, 'Segurança'),
  };

  Widget _topBar(bool desktop) => Container(
    height: 82,
    padding: EdgeInsets.symmetric(horizontal: desktop ? 32 : 16),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: Color(0xFFE0E8E3))),
    ),
    child: Row(
      children: [
        if (desktop)
          IconButton(
            tooltip: _sidebarExpanded ? 'Recolher menu' : 'Mostrar menu',
            onPressed: () =>
                setState(() => _sidebarExpanded = !_sidebarExpanded),
            icon: Icon(
              _sidebarExpanded
                  ? Icons.keyboard_double_arrow_left_rounded
                  : Icons.keyboard_double_arrow_right_rounded,
            ),
          ),
        if (!desktop) ...[
          Image.asset(
            'assets/images/locaja-logo.png',
            width: 72,
            height: 58,
            fit: BoxFit.contain,
            semanticLabel: 'Loca Já',
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            _title,
            style: const TextStyle(
              color: _dark,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Notificações',
          onPressed: () => _unavailable('Notificações'),
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        const SizedBox(width: 8),
        CircleAvatar(
          backgroundColor: const Color(0xFFE4F2EB),
          foregroundColor: _green,
          child: Text(
            widget.email?.substring(0, 1).toUpperCase() ?? 'C',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );

  Widget _mobileNavigation() => Container(
    color: Colors.white,
    height: 68,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      children: _CustomerSection.values.map((item) {
        final info = _sectionInfo(item);
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChoiceChip(
            selected: item == _section,
            avatar: Icon(info.$1, size: 18),
            label: Text(info.$2),
            onSelected: (_) => setState(() => _section = item),
          ),
        );
      }).toList(),
    ),
  );

  Widget _content() => switch (_section) {
    _CustomerSection.overview => _overview(),
    _CustomerSection.rentals => _rentals(),
    _CustomerSection.payments => _payments(),
    _CustomerSection.profile => _profile(),
    _CustomerSection.security => _security(),
  };

  Widget _overview() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Olá!',
        style: TextStyle(
          fontSize: 30,
          color: _dark,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 6),
      const Text(
        'Acompanhe sua conta e suas locações em um só lugar.',
        style: TextStyle(color: Colors.black54, fontSize: 16),
      ),
      const SizedBox(height: 16),
      ElevatedButton.icon(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                MotosPage(onNavigate: (_) => Navigator.of(context).pop()),
          ),
        ),
        icon: const Icon(Icons.two_wheeler_rounded),
        label: const Text('Alugar agora'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _green,
          foregroundColor: Colors.white,
        ),
      ),
      const SizedBox(height: 26),
      LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth >= 800
              ? (box.maxWidth - 32) / 3
              : box.maxWidth;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _metric(
                width,
                Icons.two_wheeler_rounded,
                'Aluguéis ativos',
                '—',
                'Dados ainda não conectados',
              ),
              _metric(
                width,
                Icons.receipt_long_outlined,
                'Próximo pagamento',
                '—',
                'Nenhuma cobrança disponível',
              ),
              _metric(
                width,
                Icons.calendar_month_outlined,
                'Próxima devolução',
                '—',
                'Nenhuma data disponível',
              ),
            ],
          );
        },
      ),
      const SizedBox(height: 24),
      _panel(
        title: 'Aluguel atual',
        action: TextButton(
          onPressed: () => setState(() => _section = _CustomerSection.rentals),
          child: const Text('Ver aluguéis'),
        ),
        child: _empty(
          Icons.key_off_outlined,
          'Nenhum aluguel disponível',
          'Quando a base de contratos estiver conectada, os detalhes do veículo, período, retirada e devolução aparecerão aqui.',
        ),
      ),
      const SizedBox(height: 20),
      _panel(
        title: 'Acesso rápido',
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _quickAction(
              Icons.credit_card_outlined,
              'Forma de pagamento',
              () => setState(() => _section = _CustomerSection.payments),
            ),
            _quickAction(
              Icons.person_outline,
              'Meus dados',
              () => setState(() => _section = _CustomerSection.profile),
            ),
            _quickAction(
              Icons.lock_reset_rounded,
              'Alterar senha',
              () => setState(() => _section = _CustomerSection.security),
            ),
            _quickAction(
              Icons.support_agent_rounded,
              'Atendimento',
              () => _unavailable('Atendimento'),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _rentals() => _pageBlock(
    'Meus aluguéis',
    'Consulte contratos ativos, agendados e encerrados.',
    [
      _panel(
        title: 'Contratos',
        action: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Ativos')),
            ButtonSegment(value: 1, label: Text('Histórico')),
          ],
          selected: const {0},
          onSelectionChanged: (_) {},
        ),
        child: _empty(
          Icons.two_wheeler_outlined,
          'Nenhum contrato para exibir',
          'Não há uma fonte de dados de locações conectada. Nenhum veículo, valor ou período fictício foi inserido.',
        ),
      ),
    ],
  );

  Widget _payments() => _pageBlock(
    'Pagamentos',
    'Gerencie cobranças, comprovantes e formas de pagamento.',
    [
      _panel(
        title: 'Forma de pagamento',
        action: OutlinedButton.icon(
          onPressed: () => _unavailable('Adicionar forma de pagamento'),
          icon: const Icon(Icons.add),
          label: const Text('Adicionar'),
        ),
        child: _empty(
          Icons.credit_card_off_outlined,
          'Nenhuma forma de pagamento cadastrada',
          'Cartões e outros meios aparecerão somente após a integração segura com um provedor de pagamento.',
        ),
      ),
      const SizedBox(height: 20),
      _panel(
        title: 'Histórico de pagamentos',
        child: _empty(
          Icons.receipt_long_outlined,
          'Nenhum pagamento disponível',
          'O histórico mostrará data, contrato, forma de pagamento, valor, status e comprovante obtidos do sistema financeiro.',
        ),
      ),
    ],
  );

  Widget _profile() => _pageBlock(
    'Dados pessoais',
    'Confira as informações vinculadas à sua conta.',
    [
      _panel(
        title: 'Informações da conta',
        action: OutlinedButton.icon(
          onPressed: () => _unavailable('Editar dados pessoais'),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Editar'),
        ),
        child: Column(
          children: [
            _dataRow(Icons.person_outline, 'Nome completo', 'Não informado'),
            _dataRow(
              Icons.mail_outline,
              'E-mail',
              widget.email?.isNotEmpty == true
                  ? widget.email!
                  : 'Não informado',
            ),
            _dataRow(Icons.phone_outlined, 'Telefone', 'Não informado'),
            _dataRow(Icons.badge_outlined, 'CPF', 'Não informado'),
            _dataRow(Icons.credit_card_outlined, 'CNH', 'Não informado'),
            _dataRow(
              Icons.home_outlined,
              'Endereço',
              'Não informado',
              last: true,
            ),
          ],
        ),
      ),
    ],
  );

  Widget
  _security() => _pageBlock('Segurança', 'Proteja o acesso à sua conta.', [
    _panel(
      title: 'Senha',
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE4F2EB),
          child: Icon(Icons.lock_outline, color: _green),
        ),
        title: const Text(
          'Alterar senha',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: const Text('A confirmação da senha atual será exigida.'),
        trailing: FilledButton(
          onPressed: () => _unavailable('Alterar senha'),
          child: const Text('Alterar'),
        ),
      ),
    ),
    const SizedBox(height: 20),
    _panel(
      title: 'Sessões e acesso',
      child: _empty(
        Icons.devices_outlined,
        'Sessões não disponíveis',
        'O controle de dispositivos conectados será exibido após a implantação da autenticação.',
      ),
    ),
  ]);

  Widget _pageBlock(String title, String subtitle, List<Widget> children) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 30,
              color: _dark,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.black54, fontSize: 16),
          ),
          const SizedBox(height: 26),
          ...children,
        ],
      );

  Widget _metric(
    double width,
    IconData icon,
    String label,
    String value,
    String note,
  ) => SizedBox(
    width: width,
    child: _panel(
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFFE4F2EB),
            child: Icon(icon, color: _green),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    color: _dark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  note,
                  style: const TextStyle(fontSize: 12, color: Colors.black45),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _panel({String? title, Widget? action, required Widget child}) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDDE7E1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 19,
                        color: _dark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ?action,
                ],
              ),
              const SizedBox(height: 20),
            ],
            child,
          ],
        ),
      );

  Widget _empty(IconData icon, String title, String text) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          children: [
            Icon(icon, size: 46, color: const Color(0xFF7A9487)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: _dark,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, height: 1.5),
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        ),
      );

  Widget _dataRow(
    IconData icon,
    String label,
    String value, {
    bool last = false,
  }) => Container(
    padding: const EdgeInsets.symmetric(vertical: 15),
    decoration: BoxDecoration(
      border: last
          ? null
          : const Border(bottom: BorderSide(color: Color(0xFFE7ECE9))),
    ),
    child: Row(
      children: [
        Icon(icon, color: _green, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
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
