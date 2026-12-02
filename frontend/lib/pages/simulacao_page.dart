import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/api_autenticacao.dart';
import '../data/contratos_api.dart';
import '../data/documentos.dart' as documentos;
import '../data/extras_api.dart';
import '../data/motos.dart';
import '../data/reserva_busca.dart';
import '../theme/app_theme.dart';
import '../widgets/moto_galeria.dart';
import '../widgets/date_input_formatter.dart';
import 'assinatura_contrato_page.dart';

class SimulacaoPage extends StatefulWidget {
  const SimulacaoPage({
    super.key,
    required this.motos,
    required this.onNavigate,
    this.onRequireAccount,
    this.clienteAutenticado = false,
    this.motoIdInicial,
    this.reservaBusca,
    this.onReservaCriada,
  });

  final List<Moto> motos;
  final VoidCallback onNavigate;
  final VoidCallback? onRequireAccount;
  final bool clienteAutenticado;
  final String? motoIdInicial;
  final ReservaBusca? reservaBusca;
  final Future<void> Function()? onReservaCriada;

  @override
  State<SimulacaoPage> createState() => _SimulacaoPageState();
}

class _SimulacaoPageState extends State<SimulacaoPage> {
  static const _steps = ['Moto e período', 'Condutor', 'Extras'];

  final _formKey = GlobalKey<FormState>();

  // Apos um passo montar permanentemente no shell, os controllers mantem o
  // conteúdo preenchido mesmo quando o usuário troca de etapa e volta.
  final _retiradaController = TextEditingController();
  final _devolucaoController = TextEditingController();
  final _nomeCondutorController = TextEditingController();
  final _cpfCondutorController = TextEditingController();
  final _cnhCondutorController = TextEditingController();
  final _telefoneCondutorController = TextEditingController();
  final _cidadeCondutorController = TextEditingController();
  var _formaPagamento = 'CARTAO_CREDITO';

  var _step = 0;
  var _motoId = '';
  final _selectedExtras = <int>{};
  List<EquipamentoExtra> _extras = const [];
  String? _extrasErro;
  var _confirmed = false;
  var _reservando = false;
  int? _perfilIdCarregado;
  var _avisoContaAoInformarData = false;

  @override
  void initState() {
    super.initState();
    _motoId = widget.motoIdInicial ?? '';
    _preencherBusca(widget.reservaBusca);
    _preencherPerfilAutenticado();
    _carregarExtras();
  }

  Future<void> _carregarExtras() async {
    try {
      final extras = await extrasApi.listarDisponiveis();
      if (!mounted) return;
      setState(() {
        _extras = extras;
        _extrasErro = null;
      });
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      setState(() => _extrasErro = erro.message);
    }
  }

  @override
  void didUpdateWidget(covariant SimulacaoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reservaBusca != widget.reservaBusca) {
      _preencherBusca(widget.reservaBusca);
    }
    if (!widget.clienteAutenticado) {
      _perfilIdCarregado = null;
    } else if (authApi.autenticado && authApi.usuarioId != _perfilIdCarregado) {
      _preencherPerfilAutenticado();
    }
  }

  void _preencherBusca(ReservaBusca? busca) {
    if (busca != null) {
      _retiradaController.text = busca.retirada;
      _devolucaoController.text = busca.devolucao;
      _cidadeCondutorController.text = busca.cidade;
    }
  }

  Future<void> _preencherPerfilAutenticado() async {
    if (!widget.clienteAutenticado || !authApi.autenticado) return;
    try {
      final perfil = await authApi.obterPerfil();
      if (!mounted) return;
      _perfilIdCarregado = perfil.id;
      if (_nomeCondutorController.text.trim().isEmpty) {
        _nomeCondutorController.text = perfil.nome;
      }
      if (_cpfCondutorController.text.trim().isEmpty) {
        _cpfCondutorController.text = perfil.cpf;
      }
      if (_cnhCondutorController.text.trim().isEmpty) {
        _cnhCondutorController.text = perfil.cnh;
      }
      if (_telefoneCondutorController.text.trim().isEmpty) {
        _telefoneCondutorController.text = perfil.telefone;
      }
      if (_cidadeCondutorController.text.trim().isEmpty) {
        _cidadeCondutorController.text = perfil.cidade;
      }
      setState(() {});
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      _aviso(erro.message);
    }
  }

  List<Moto> get _motosParaAlugar =>
      widget.motos.where((moto) => moto.disponivelParaAluguel).toList();

  Moto get _moto => _motosParaAlugar.firstWhere(
    (moto) => moto.id == _motoId,
    orElse: () => _motosParaAlugar.first,
  );

  int? get _diasLocacao {
    final retirada = documentos.dataBrasileira(_retiradaController.text);
    final devolucao = documentos.dataBrasileira(_devolucaoController.text);
    if (retirada == null || devolucao == null) return null;
    final dias = devolucao.difference(retirada).inDays;
    return dias >= 1 && dias <= 90 ? dias : null;
  }

  ComposicaoPlanoLocacao? get _plano {
    final dias = _diasLocacao;
    return dias == null ? null : ComposicaoPlanoLocacao.deDias(dias);
  }

  num get _extrasTotal => _extras
      .where((extra) => _selectedExtras.contains(extra.id))
      .fold<num>(
        0,
        (sum, extra) => sum + extra.valorDiaria * (_diasLocacao ?? 0),
      );
  num get _total => (_plano?.calcularTotal(_moto) ?? 0) + _extrasTotal;

  String get _resumoConfirmado {
    final condutor = _nomeCondutorController.text.trim();
    final dias = _diasLocacao;
    final plano = _plano;
    if (dias == null || plano == null) return '';
    final partes = [
      'Simulação registrada: $dias dia(s), ${plano.descricao}, da ${_moto.nome} '
          'pelo total '
          'estimado de ${formatarPreco(_total)}.',
      if (condutor.isNotEmpty) 'Condutor informado: $condutor.',
      'Faça login para transformar esta simulação em contrato.',
    ];
    return partes.join(' ');
  }

  @override
  void dispose() {
    _retiradaController.dispose();
    _devolucaoController.dispose();
    _nomeCondutorController.dispose();
    _cpfCondutorController.dispose();
    _cnhCondutorController.dispose();
    _telefoneCondutorController.dispose();
    _cidadeCondutorController.dispose();
    super.dispose();
  }

  /// Valida os campos visiveis do passo atual e o cruzamento das datas.
  bool _validarPassoAtual() {
    if (!(_formKey.currentState?.validate() ?? true)) return false;
    final retirada = documentos.dataBrasileira(_retiradaController.text);
    final devolucao = documentos.dataBrasileira(_devolucaoController.text);
    if (retirada != null) {
      final hoje = DateTime.now();
      final inicioHoje = DateTime(hoje.year, hoje.month, hoje.day);
      if (retirada.isBefore(inicioHoje)) {
        _aviso('A data de retirada precisa ser hoje ou em uma data futura.');
        return false;
      }
    }
    if (retirada != null && devolucao != null && !devolucao.isAfter(retirada)) {
      _aviso('A data de devolução precisa ser após a data de retirada.');
      return false;
    }
    if (retirada != null &&
        devolucao != null &&
        devolucao.difference(retirada).inDays > 90) {
      _aviso('A locação deve ter no máximo 90 dias.');
      return false;
    }
    return true;
  }

  bool _validarTudo() {
    final erros = [
      _validarNome(_nomeCondutorController.text),
      documentos.validarCpf(_cpfCondutorController.text),
      documentos.validarCnh(_cnhCondutorController.text),
      _validarTelefone(_telefoneCondutorController.text),
      _validarCidade(_cidadeCondutorController.text),
      documentos.dataBrasileira(_retiradaController.text) == null
          ? 'Preencha a data de retirada (dd/mm/aaaa).'
          : null,
      documentos.dataBrasileira(_devolucaoController.text) == null
          ? 'Preencha a data de devolução (dd/mm/aaaa).'
          : null,
    ];
    var primeiroErro = '';
    for (final erro in erros) {
      if (erro != null) {
        primeiroErro = erro;
        break;
      }
    }
    if (primeiroErro.isNotEmpty) {
      _aviso(primeiroErro);
      return false;
    }
    final retirada = documentos.dataBrasileira(_retiradaController.text);
    final devolucao = documentos.dataBrasileira(_devolucaoController.text);
    if (retirada == null || devolucao == null) {
      _aviso(primeiroErro);
      return false;
    }
    final hoje = DateTime.now();
    final inicioHoje = DateTime(hoje.year, hoje.month, hoje.day);
    if (retirada.isBefore(inicioHoje)) {
      _aviso('A data de retirada precisa ser hoje ou em uma data futura.');
      return false;
    }
    if (!devolucao.isAfter(retirada)) {
      _aviso('A data de devolução precisa ser após a data de retirada.');
      return false;
    }
    if (devolucao.difference(retirada).inDays > 90) {
      _aviso('A locação deve ter no máximo 90 dias.');
      return false;
    }
    return true;
  }

  void _aviso(String mensagem) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  void _aoAlterarDatas() {
    setState(() {});
    if (widget.clienteAutenticado ||
        authApi.autenticado ||
        _avisoContaAoInformarData) {
      return;
    }
    final informouData =
        documentos.dataBrasileira(_retiradaController.text) != null ||
        documentos.dataBrasileira(_devolucaoController.text) != null;
    if (!informouData) return;
    _avisoContaAoInformarData = true;
    _aviso('Para alugar uma moto, você precisa criar uma conta ou entrar.');
  }

  void _moverPara(int destino) {
    if (destino > _step && !_validarPassoAtual()) return;
    if (destino > _step &&
        _step == 0 &&
        !widget.clienteAutenticado &&
        !authApi.autenticado) {
      _aviso('Crie sua conta para continuar com o aluguel da moto.');
      (widget.onRequireAccount ?? widget.onNavigate)();
      return;
    }
    // Atualiza o catálogo ao entrar na etapa de extras. Isso faz a foto e o
    // estoque alterados pelo administrador aparecerem sem exigir que o
    // cliente feche e abra novamente a simulação.
    if (destino == 2) _carregarExtras();
    setState(() => _step = destino);
  }

  void _confirmar() {
    if (!_validarTudo()) return;
    setState(() => _confirmed = true);
  }

  Future<void> _solicitarReserva() async {
    if (!authApi.autenticado) {
      (widget.onRequireAccount ?? widget.onNavigate)();
      return;
    }
    if (!_validarTudo()) return;
    final horario = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      helpText: 'Horário de retirada e devolução',
    );
    if (horario == null || !mounted) return;
    final retirada = documentos.dataBrasileira(_retiradaController.text)!;
    final devolucao = documentos.dataBrasileira(_devolucaoController.text)!;
    setState(() => _reservando = true);
    try {
      final contrato = await contratosApi.reservar(
        anuncioId: _moto.id,
        inicio: DateTime(
          retirada.year,
          retirada.month,
          retirada.day,
          horario.hour,
          horario.minute,
        ),
        devolucao: DateTime(
          devolucao.year,
          devolucao.month,
          devolucao.day,
          horario.hour,
          horario.minute,
        ),
        extras: [
          for (final extra in _extras)
            if (_selectedExtras.contains(extra.id))
              {'id_extra': extra.id, 'quantidade': 1},
        ],
        formaPagamento: _formaPagamento,
      );
      await widget.onReservaCriada?.call();
      if (!mounted) return;
      _aviso(
        'Reserva ${contrato.codigo} criada: R\$ ${contrato.valorBase.toStringAsFixed(2)}. O contrato usa seu cadastro aprovado. Nenhum pagamento foi confirmado.',
      );
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AssinaturaContratoPage(locacaoId: contrato.id),
        ),
      );
    } on AuthApiException catch (erro) {
      if (mounted) _aviso(erro.message);
    } finally {
      if (mounted) setState(() => _reservando = false);
    }
  }

  static String? _validarRetirada(String? value) {
    final data = documentos.dataBrasileira(value);
    if (data == null) return 'Use o formato dd/mm/aaaa.';
    final hoje = DateTime.now();
    final inicioHoje = DateTime(hoje.year, hoje.month, hoje.day);
    if (data.isBefore(inicioHoje)) {
      return 'A retirada precisa ser hoje ou em uma data futura.';
    }
    return null;
  }

  static String? _validarDevolucao(String? value) {
    final data = documentos.dataBrasileira(value);
    if (data == null) return 'Use o formato dd/mm/aaaa.';
    return null;
  }

  static String? _validarNome(String? value) {
    final nome = (value ?? '').trim();
    if (nome.length < 5 || !nome.contains(RegExp(r'\s'))) {
      return 'Informe o nome completo.';
    }
    if (!RegExp(
      r"^[A-Za-zÀ-ÖØ-öø-ÿ]+(?:[ '\u2019-][A-Za-zÀ-ÖØ-öø-ÿ]+)+$",
    ).hasMatch(nome)) {
      return 'Use apenas letras no nome.';
    }
    return null;
  }

  static String? _validarTelefone(String? value) {
    final digitos = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.length < 10 || digitos.length > 11) {
      return 'Use DDD e número (10 ou 11 dígitos).';
    }
    return null;
  }

  static String? _validarCidade(String? value) {
    final cidade = (value ?? '').trim();
    if (cidade.length < 2) return 'Informe a cidade.';
    if (cidade.toLowerCase() != 'joão pessoa' &&
        cidade.toLowerCase() != 'joao pessoa') {
      return 'A locação está disponível apenas em João Pessoa/PB.';
    }
    if (!RegExp(
      r"^[A-Za-zÀ-ÖØ-öø-ÿ]+(?:[ '\u2019-][A-Za-zÀ-ÖØ-öø-ÿ]+)*$",
    ).hasMatch(cidade)) {
      return 'Use apenas letras no nome da cidade.';
    }
    return null;
  }

  void _toggleExtra(int id) {
    setState(() {
      if (_selectedExtras.contains(id)) {
        _selectedExtras.remove(id);
      } else {
        _selectedExtras.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final motosParaAlugar = _motosParaAlugar;
    if (motosParaAlugar.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text('Não há motos disponíveis para locação no momento.'),
        ),
      );
    }
    if (!motosParaAlugar.any((moto) => moto.id == _motoId)) {
      _motoId = motosParaAlugar.first.id;
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 48, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Simulação de contratação',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Monte sua locação em 3 passos e veja o valor estimado. Simulação sem compromisso.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < _steps.length; i++)
                    InputChip(
                      selected: i == _step,
                      label: Text('${i + 1}  ${_steps[i]}'),
                      onPressed: i == _step ? null : () => _moverPara(i),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 900;
                  final form = _FormCard(
                    key: ValueKey('form-$_step'),
                    step: _step,
                    formKey: _formKey,
                    motoId: _motoId,
                    extras: _extras,
                    extrasErro: _extrasErro,
                    motos: motosParaAlugar,
                    selectedExtras: _selectedExtras,
                    retiradaController: _retiradaController,
                    devolucaoController: _devolucaoController,
                    nomeCondutorController: _nomeCondutorController,
                    cpfCondutorController: _cpfCondutorController,
                    cnhCondutorController: _cnhCondutorController,
                    telefoneCondutorController: _telefoneCondutorController,
                    cidadeCondutorController: _cidadeCondutorController,
                    formaPagamento: _formaPagamento,
                    onFormaPagamento: (value) =>
                        setState(() => _formaPagamento = value),
                    onMoto: (id) => setState(() => _motoId = id),
                    onDatesChanged: _aoAlterarDatas,
                    onExtra: _toggleExtra,
                    onBack: _step == 0 ? null : () => setState(() => _step--),
                    onNext: _step < 2
                        ? () => _moverPara(_step + 1)
                        : _confirmar,
                  );
                  final summary = _SummaryCard(
                    moto: _moto,
                    dias: _diasLocacao,
                    plano: _plano,
                    extrasTotal: _extrasTotal,
                    total: _total,
                    confirmed: _confirmed && _resumoConfirmado.isNotEmpty,
                    resumoConfirmado: _resumoConfirmado,
                    onLogin: widget.onNavigate,
                    onReservar: _reservando ? null : _solicitarReserva,
                  );

                  if (compact) {
                    return Column(
                      children: [form, const SizedBox(height: 18), summary],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: form),
                      const SizedBox(width: 24),
                      SizedBox(width: 330, child: summary),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({
    super.key,
    required this.step,
    required this.formKey,
    required this.motoId,
    required this.extras,
    required this.motos,
    required this.selectedExtras,
    required this.extrasErro,
    required this.retiradaController,
    required this.devolucaoController,
    required this.nomeCondutorController,
    required this.cpfCondutorController,
    required this.cnhCondutorController,
    required this.telefoneCondutorController,
    required this.cidadeCondutorController,
    required this.formaPagamento,
    required this.onFormaPagamento,
    required this.onMoto,
    required this.onDatesChanged,
    required this.onExtra,
    required this.onBack,
    required this.onNext,
  });

  final int step;
  final GlobalKey<FormState> formKey;
  final String motoId;
  final List<EquipamentoExtra> extras;
  final String? extrasErro;
  final List<Moto> motos;
  final Set<int> selectedExtras;
  final TextEditingController retiradaController;
  final TextEditingController devolucaoController;
  final TextEditingController nomeCondutorController;
  final TextEditingController cpfCondutorController;
  final TextEditingController cnhCondutorController;
  final TextEditingController telefoneCondutorController;
  final TextEditingController cidadeCondutorController;
  final String formaPagamento;
  final ValueChanged<String> onFormaPagamento;
  final ValueChanged<String> onMoto;
  final VoidCallback onDatesChanged;
  final ValueChanged<int> onExtra;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _SimulacaoPageState._steps[step],
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 18),
            Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: step == 0
                  ? _MotoAndPeriod(
                      motoId: motoId,
                      motos: motos,
                      retiradaController: retiradaController,
                      devolucaoController: devolucaoController,
                      onMoto: onMoto,
                      onDatesChanged: onDatesChanged,
                    )
                  : step == 1
                  ? _DriverFields(
                      nomeController: nomeCondutorController,
                      cpfController: cpfCondutorController,
                      cnhController: cnhCondutorController,
                      telefoneController: telefoneCondutorController,
                      cidadeController: cidadeCondutorController,
                    )
                  : _ExtrasList(
                      extras: extras,
                      extrasErro: extrasErro,
                      selectedExtras: selectedExtras,
                      onExtra: onExtra,
                      formaPagamento: formaPagamento,
                      onFormaPagamento: onFormaPagamento,
                    ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.chevron_left),
                  label: const Text('Voltar'),
                ),
                ElevatedButton.icon(
                  onPressed: onNext,
                  icon: Icon(step < 2 ? Icons.chevron_right : Icons.check),
                  label: Text(step < 2 ? 'Continuar' : 'Confirmar simulação'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MotoAndPeriod extends StatelessWidget {
  const _MotoAndPeriod({
    required this.motoId,
    required this.motos,
    required this.retiradaController,
    required this.devolucaoController,
    required this.onMoto,
    required this.onDatesChanged,
  });

  final String motoId;
  final List<Moto> motos;
  final TextEditingController retiradaController;
  final TextEditingController devolucaoController;
  final ValueChanged<String> onMoto;
  final VoidCallback onDatesChanged;

  @override
  Widget build(BuildContext context) {
    final motoSelecionada = motos.firstWhere(
      (moto) => moto.id == motoId,
      orElse: () => motos.first,
    );
    return Column(
      children: [
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width < 680 ? 1 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 3.7,
          children: [
            for (final moto in motos)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onMoto(moto.id),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: moto.id == motoId
                        ? AppColors.primarySoft
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: moto.id == motoId
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: MotoFoto(moto: moto, width: 82, height: 58),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              moto.nome,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${formatarPreco(moto.precoDia)}/dia',
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final retirada = TextFormField(
              controller: retiradaController,
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Data de retirada',
                helperText: 'dd/mm/aaaa',
                prefixIcon: Icon(Icons.event_outlined),
              ),
              validator: _SimulacaoPageState._validarRetirada,
              onChanged: (_) => onDatesChanged(),
            );
            final devolucao = TextFormField(
              controller: devolucaoController,
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Data de devolução',
                helperText: 'dd/mm/aaaa',
                prefixIcon: Icon(Icons.event_available_outlined),
              ),
              validator: _SimulacaoPageState._validarDevolucao,
              onChanged: (_) => onDatesChanged(),
            );
            if (constraints.maxWidth < 680) {
              return Column(
                children: [retirada, const SizedBox(height: 12), devolucao],
              );
            }
            return Flex(
              direction: Axis.horizontal,
              children: [
                Expanded(child: retirada),
                const SizedBox(width: 12),
                Expanded(child: devolucao),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _PlanoPreco(
                titulo: 'Diária',
                periodo: '1 dia',
                valor: motoSelecionada.precoDia,
              ),
              _PlanoPreco(
                titulo: 'Semanal',
                periodo: '7 dias',
                valor: motoSelecionada.valorSemanal,
              ),
              _PlanoPreco(
                titulo: 'Mensal',
                periodo: '30 dias',
                valor: motoSelecionada.valorMensal,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanoPreco extends StatelessWidget {
  const _PlanoPreco({
    required this.titulo,
    required this.periodo,
    required this.valor,
  });

  final String titulo;
  final String periodo;
  final num valor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            formatarPreco(valor),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          Text(
            periodo,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _DriverFields extends StatelessWidget {
  const _DriverFields({
    required this.nomeController,
    required this.cpfController,
    required this.cnhController,
    required this.telefoneController,
    required this.cidadeController,
  });

  final TextEditingController nomeController;
  final TextEditingController cpfController;
  final TextEditingController cnhController;
  final TextEditingController telefoneController;
  final TextEditingController cidadeController;

  @override
  Widget build(BuildContext context) {
    final campos = [
      TextFormField(
        controller: nomeController,
        readOnly: true,
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            RegExp(r"[A-Za-zÀ-ÖØ-öø-ÿ '\u2019-]"),
          ),
        ],
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(
          labelText: 'Nome completo',
          prefixIcon: Icon(Icons.person_outline),
          helperText: 'Preenchido com os dados aprovados da conta.',
        ),
        validator: _SimulacaoPageState._validarNome,
      ),
      TextFormField(
        controller: cpfController,
        readOnly: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(
          labelText: 'CPF',
          prefixIcon: Icon(Icons.badge_outlined),
          helperText: 'Documento vinculado ao cadastro.',
        ),
        validator: documentos.validarCpf,
      ),
      TextFormField(
        controller: cnhController,
        readOnly: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(
          labelText: 'CNH categoria A',
          prefixIcon: Icon(Icons.credit_card),
          helperText: 'CNH vinculada ao cadastro.',
        ),
        validator: documentos.validarCnh,
      ),
      TextFormField(
        controller: telefoneController,
        keyboardType: TextInputType.phone,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(
          labelText: 'Telefone',
          prefixIcon: Icon(Icons.phone_outlined),
        ),
        validator: _SimulacaoPageState._validarTelefone,
      ),
      TextFormField(
        controller: cidadeController,
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            RegExp(r"[A-Za-zÀ-ÖØ-öø-ÿ '\u2019-]"),
          ),
        ],
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(
          labelText: 'Cidade de retirada',
          prefixIcon: Icon(Icons.location_on_outlined),
        ),
        validator: _SimulacaoPageState._validarCidade,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth < 680 ? 1 : 2;
        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: count == 1 ? 5.2 : 4.3,
          children: campos,
        );
      },
    );
  }
}

class _ExtrasList extends StatelessWidget {
  const _ExtrasList({
    required this.extras,
    required this.extrasErro,
    required this.selectedExtras,
    required this.onExtra,
    required this.formaPagamento,
    required this.onFormaPagamento,
  });

  final List<EquipamentoExtra> extras;
  final String? extrasErro;
  final Set<int> selectedExtras;
  final ValueChanged<int> onExtra;
  final String formaPagamento;
  final ValueChanged<String> onFormaPagamento;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Forma de pagamento preferida',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final option in const [
              ('CARTAO_CREDITO', 'Cartão de crédito', Icons.credit_card),
              ('PIX', 'PIX', Icons.qr_code_2),
            ])
              ChoiceChip(
                selected: formaPagamento == option.$1,
                avatar: Icon(option.$3, size: 18),
                label: Text(option.$2),
                onSelected: (_) => onFormaPagamento(option.$1),
              ),
          ],
        ),
        const Divider(height: 28),
        if (extrasErro != null)
          ListTile(
            leading: const Icon(Icons.cloud_off_outlined),
            title: const Text('Extras indisponíveis'),
            subtitle: Text(extrasErro!),
          )
        else if (extras.isEmpty)
          const ListTile(
            leading: Icon(Icons.inventory_2_outlined),
            title: Text('Nenhum equipamento extra disponível'),
            subtitle: Text(
              'A locadora ainda não cadastrou equipamentos para este período.',
            ),
          ),
        for (final extra in extras)
          Card(
            child: CheckboxListTile(
              value: selectedExtras.contains(extra.id),
              onChanged: extra.quantidadeDisponivel > 0
                  ? (_) => onExtra(extra.id)
                  : null,
              title: Text(extra.nome),
              secondary: extra.fotos.isEmpty
                  ? const Icon(Icons.inventory_2_outlined)
                  : Image.memory(
                      extra.fotos.first,
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                    ),
              subtitle: Text(
                '+ ${formatarPreco(extra.valorDiaria)}/dia • '
                '${extra.quantidadeDisponivel} disponível(is)',
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.moto,
    required this.dias,
    required this.plano,
    required this.extrasTotal,
    required this.total,
    required this.confirmed,
    required this.resumoConfirmado,
    required this.onLogin,
    required this.onReservar,
  });

  final Moto moto;
  final int? dias;
  final ComposicaoPlanoLocacao? plano;
  final num extrasTotal;
  final num total;
  final bool confirmed;
  final String resumoConfirmado;
  final VoidCallback onLogin;
  final VoidCallback? onReservar;

  @override
  Widget build(BuildContext context) {
    final composicao = plano;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumo da simulação',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: MotoFoto(moto: moto, height: 132, width: double.infinity),
            ),
            const SizedBox(height: 12),
            Text(
              moto.nome,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            const Divider(height: 28),
            _Line('Período', dias == null ? 'Informe as datas' : '$dias dias'),
            _Line(
              'Plano aplicado',
              composicao?.descricao ?? 'Aguardando datas válidas',
              highlight: true,
            ),
            if (composicao != null && composicao.meses > 0)
              _Line(
                '${composicao.meses} '
                '${composicao.meses == 1 ? 'plano mensal' : 'planos mensais'} '
                'x ${formatarPreco(moto.valorMensal)}',
                formatarPreco(composicao.meses * moto.valorMensal),
              ),
            if (composicao != null && composicao.semanas > 0)
              _Line(
                '${composicao.semanas} '
                '${composicao.semanas == 1 ? 'plano semanal' : 'planos semanais'} '
                'x ${formatarPreco(moto.valorSemanal)}',
                formatarPreco(composicao.semanas * moto.valorSemanal),
              ),
            if (composicao != null && composicao.diarias > 0)
              _Line(
                '${composicao.diarias} '
                '${composicao.diarias == 1 ? 'diária' : 'diárias'} '
                'x ${formatarPreco(moto.precoDia)}',
                formatarPreco(composicao.diarias * moto.precoDia),
              ),
            _Line('Extras', formatarPreco(extrasTotal)),
            const Divider(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Total estimado',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                Text(
                  formatarPreco(total),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            if (confirmed) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(resumoConfirmado)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: authApi.autenticado ? onReservar : onLogin,
                  icon: const Icon(Icons.login),
                  label: Text(
                    authApi.autenticado
                        ? 'Continuar para reserva'
                        : 'Fazer login para alugar',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'A simulação inclui condições ilustrativas. A reserva usa os valores cadastrados pela locadora, sem extras ou descontos simulados.',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: highlight ? AppColors.primary : AppColors.muted,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: highlight ? AppColors.primary : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
