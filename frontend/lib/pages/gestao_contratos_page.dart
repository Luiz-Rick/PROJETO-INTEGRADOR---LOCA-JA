import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/api_autenticacao.dart';
import '../data/contratos_api.dart';
import '../widgets/contrato_pdf_viewer.dart';

const _empresaCampos = {
  'razao_social': 'Razão social',
  'cnpj': 'CNPJ',
  'endereco': 'Endereço completo da locadora',
  'representante': 'Nome do representante',
  'cpf_representante': 'CPF do representante',
  'atendimento': 'Canal de atendimento',
  'emergencia': 'Canal de emergência',
  'canal_privacidade': 'Canal de privacidade',
  'contato_privacidade': 'Responsável pela privacidade',
  'foro': 'Comarca prevista no contrato',
  'aviso_privacidade': 'Aviso de privacidade completo',
  'prazo_retencao': 'Política e prazo de retenção das evidências',
};
const _condicoesCampos = {
  'vistoria': 'VISTORIA E ENTREGA',
  'protecao': 'PROTEÇÃO E EXCLUSÕES',
  'cancelamento': 'CANCELAMENTO',
  'limite_territorial': 'LIMITE TERRITORIAL E CONDUTOR AUTORIZADO',
  'quilometragem': 'FRANQUIA DE QUILOMETRAGEM',
  'combustivel': 'COMBUSTÍVEL',
};

const _condicoesPadrao = {
  'vistoria':
      'Na retirada, locadora e locatário conferirão o estado geral da motocicleta, pneus, freios, luzes, acessórios, documentos, avarias aparentes, quilometragem e nível de combustível. As condições serão registradas e deverão ser contestadas antes do início da utilização.',
  'protecao':
      'A proteção contratada limita-se às coberturas expressamente informadas neste contrato. Permanecem excluídos danos decorrentes de uso indevido, condução por pessoa não autorizada, competição, embriaguez, ato ilícito ou descumprimento das instruções de segurança. A franquia ou coparticipação será cobrada conforme o valor apresentado antes da contratação.',
  'cancelamento':
      'O cancelamento deverá ser solicitado pelos canais oficiais antes da retirada. A ausência do locatário no horário reservado poderá sujeitar a contratação às condições de retenção ou cobrança previamente informadas, respeitados o Código de Defesa do Consumidor e os direitos de arrependimento quando aplicáveis.',
  'limite_territorial':
      'A motocicleta será utilizada exclusivamente pelo locatário ou condutor adicional aprovado e dentro do território de João Pessoa/PB e áreas previamente autorizadas pela locadora. É proibida a sublocação, cessão, empréstimo ou condução por terceiro não identificado no contrato.',
  'quilometragem':
      'A franquia de quilometragem, quando aplicável, corresponderá ao limite informado no quadro-resumo. A quilometragem excedente será apurada pela diferença entre os registros de retirada e devolução e cobrada pelo preço unitário apresentado antes da contratação.',
  'combustivel':
      'A motocicleta deverá ser devolvida com o mesmo nível de combustível registrado na retirada. Havendo diferença negativa, o locatário pagará o custo do combustível faltante e eventual taxa de serviço previamente informada. Não haverá reembolso por combustível excedente, salvo previsão expressa em contrário.',
};

const _dadosLocadoraPadrao = {
  'razao_social': 'LOCA JA LTDA',
  'cnpj': '30.141.236/0001-09',
  'endereco': 'Rua José Ayrthon Nóbrega, 279',
  'representante': 'Bryan Luan Thomas dos Santos',
  'cpf_representante': '337.591.574-83',
  'atendimento': '(83) 3505-0636',
  'emergencia': '(83) 98249-4266',
  'canal_privacidade': 'atendimento@locajaveiculos.com.br',
  'contato_privacidade': 'Bryan Luan Thomas dos Santos',
  'foro': 'Comarca de João Pessoa/PB',
  'aviso_privacidade':
      'Os dados são tratados para execução da locação, cumprimento de obrigações legais, prevenção a fraudes e atendimento ao titular. O titular poderá solicitar informações pelo canal de privacidade informado.',
  'prazo_retencao':
      'Os registros contratuais e evidências serão mantidos pelo prazo legal aplicável e, após esse prazo, eliminados ou anonimizados com segurança.',
};

class GestaoContratosPage extends StatefulWidget {
  const GestaoContratosPage({super.key, required this.auth});
  final AuthApi auth;
  @override
  State<GestaoContratosPage> createState() => _GestaoContratosPageState();
}

class _GestaoContratosPageState extends State<GestaoContratosPage> {
  final _empresa = {
    for (final key in _empresaCampos.keys) key: TextEditingController(),
  };
  final _condicoes = {
    for (final key in _condicoesCampos.keys)
      key: TextEditingController(text: _condicoesPadrao[key]),
  };
  final _buscaLocacaoController = TextEditingController();
  List<Contrato> _locacoes = [];
  List<Map<String, dynamic>> _analises = [];
  List<Map<String, dynamic>> _assinados = [];
  int? _locacao;
  bool _conferido = false;
  bool _ocupado = false;
  String? _mensagem;

  @override
  void initState() {
    super.initState();
    for (final entry in _empresa.entries) {
      entry.value.text = _dadosLocadoraPadrao[entry.key] ?? '';
    }
    _carregar();
  }

  @override
  void dispose() {
    for (final c in [..._empresa.values, ..._condicoes.values]) {
      c.dispose();
    }
    _buscaLocacaoController.dispose();
    super.dispose();
  }

  Future<void> _executar(Future<void> Function() fn) async {
    setState(() {
      _ocupado = true;
      _mensagem = null;
    });
    try {
      await fn();
    } on AuthApiException catch (e) {
      _mostrarMensagem(e.message);
    } catch (_) {
      _mostrarMensagem('Não foi possível concluir esta operação.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _mostrarMensagem(String mensagem) {
    if (!mounted) return;
    setState(() => _mensagem = mensagem);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Map<String, String> _dadosEmpresa() => {
    for (final e in _empresa.entries) e.key: e.value.text.trim(),
  };

  Future<void> _atualizar() async {
    // A fila de assinaturas é a informação prioritária. Não deixe uma
    // locação antiga ou um contrato assinado com campo legado impedir que o
    // administrador enxergue uma assinatura pendente.
    final result = await widget.auth.get('/contratos/analises');
    final analyses = (result['analises'] as List? ?? const [])
        .whereType<Map>()
        .map((v) => Map<String, dynamic>.from(v))
        .toList();
    List<Contrato> rentals = const [];
    List<Map<String, dynamic>> signedContracts = const [];
    String? auxiliaryError;
    try {
      rentals = await ContratosApi(auth: widget.auth).listar();
      final signed = await widget.auth.get('/contratos/assinados');
      signedContracts = (signed['contratos'] as List? ?? const [])
          .whereType<Map>()
          .map((v) => Map<String, dynamic>.from(v))
          .toList();
    } on AuthApiException catch (e) {
      auxiliaryError = e.message;
    } on FormatException catch (e) {
      auxiliaryError = e.message;
    }
    if (!mounted) return;
    setState(() {
      _analises = analyses;
      _assinados = signedContracts;
      _locacoes = rentals
          .where(
            (c) =>
                !c.documentoEmitido &&
                !c.contratoAssinado &&
                c.statusPagamento != 'CONFIRMADO' &&
                c.statusPagamento != 'CANCELADO' &&
                c.status != 'FINALIZADA' &&
                c.status != 'CANCELADA' &&
                (c.status == 'RESERVA_PENDENTE' ||
                    c.status == 'RESERVA_CONFIRMADA'),
          )
          .toList();
      if (!_locacoes.any((c) => c.id == _locacao)) {
        _locacao = null;
        _conferido = false;
      }
      if (auxiliaryError != null && _analises.isNotEmpty) {
        _mensagem =
            'Há assinatura(s) pendente(s). A lista de reservas '
            'não pôde ser atualizada: $auxiliaryError';
      }
    });
  }

  Future<void> _carregar() => _executar(() async {
    final config =
        (await widget.auth.get('/contratos/configuracao'))['configuracao']
            as Map?;
    if (!mounted) return;
    if (config != null) {
      for (final e in _empresa.entries) {
        e.value.text = '${config[e.key] ?? ''}';
      }
    }
    await _atualizar();
  });

  Future<void> _abrirContratoAssinado(Map<String, dynamic> item) async {
    try {
      final pdf = await widget.auth.arquivoAutenticado(
        '/contratos/documentos/${item['id_documento']}/pdf?assinado=true',
      );
      final foto = await widget.auth.arquivoAutenticado(
        '/contratos/assinaturas/${item['id_assinatura']}/foto',
        dados: {
          'justificativa':
              'Consulta de evidência do contrato assinado ${item['codigo_contrato']}',
        },
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Contrato assinado — ${item['codigo_contrato']}'),
          content: SizedBox(
            width: MediaQuery.sizeOf(context).width * .9,
            height: 620,
            child: LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth < 600
                  ? Column(
                      children: [
                        const Text(
                          'Selfie registrada',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(
                          height: 130,
                          child: Image.memory(foto, fit: BoxFit.contain),
                        ),
                        const SizedBox(height: 8),
                        Expanded(child: ContratoPdfViewer(bytes: pdf)),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: ContratoPdfViewer(bytes: pdf)),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 190,
                          child: Column(
                            children: [
                              const Text(
                                'Selfie registrada',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: Image.memory(foto, fit: BoxFit.contain),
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
              onPressed: () => Navigator.pop(context),
              child: const Text('Fechar'),
            ),
          ],
        ),
      );
    } on AuthApiException catch (e) {
      if (mounted) setState(() => _mensagem = e.message);
    }
  }

  Future<void> _analisar(Map<String, dynamic> item) => _executar(() async {
    final signature = item['id_assinatura'];
    final face = await widget.auth.arquivoAutenticado(
      '/contratos/assinaturas/$signature/foto',
      dados: {
        'justificativa':
            'Conferência facial do contrato ${item['codigo_contrato']}',
      },
    );
    Uint8List? document;
    try {
      document = await widget.auth.arquivoAutenticado(
        '/admin/cadastros/${item['id_cliente']}/documentos/frente_cnh',
      );
    } on AuthApiException {
      /* A análise presencial pode usar o documento original. */
    }
    if (!mounted) return;
    final reason = TextEditingController();
    var compared = false;
    Map<String, Object?>? decision;
    try {
      decision = await showDialog<Map<String, Object?>>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialog) => AlertDialog(
            title: Text('Analisar: ${item['nome_cliente']}'),
            content: SizedBox(
              width: 620,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Compare o rosto com a CNH e confira a identidade. Esta decisão humana não realiza prova de vida automatizada.',
                    ),
                    const SizedBox(height: 12),
                    SizedBox(height: 220, child: Image.memory(face)),
                    const Text('Selfie enviada para este contrato'),
                    if (document != null) ...[
                      SizedBox(height: 220, child: Image.memory(document)),
                      const Text('CNH cadastrada'),
                    ] else
                      const Text(
                        'CNH digital indisponível. Só aprove após conferir o documento original presencialmente.',
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          final pdf = await widget.auth.arquivoAutenticado(
                            '/contratos/documentos/${item['id_documento']}/pdf?assinado=true',
                          );
                          if (!context.mounted) return;
                          await showDialog<void>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text(
                                'Contrato assinado — ${item['codigo_contrato']}',
                              ),
                              content: SizedBox(
                                width: MediaQuery.sizeOf(context).width * .85,
                                height: 620,
                                child: ContratoPdfViewer(bytes: pdf),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Fechar'),
                                ),
                              ],
                            ),
                          );
                        } on AuthApiException catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text(e.message)));
                          }
                        }
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('Visualizar contrato assinado'),
                    ),
                    CheckboxListTile(
                      value: compared,
                      onChanged: (v) => setDialog(() => compared = v ?? false),
                      title: const Text(
                        'Comparei o rosto com o documento e confirmei a identidade.',
                      ),
                    ),
                    TextField(
                      controller: reason,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        labelText: 'Parecer e motivo da decisão',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Voltar'),
              ),
              TextButton(
                onPressed: () {
                  if (reason.text.trim().isNotEmpty) {
                    Navigator.pop(context, {
                      'aprovado': false,
                      'motivo': reason.text.trim(),
                    });
                  }
                },
                child: const Text('Rejeitar'),
              ),
              FilledButton(
                onPressed: compared
                    ? () {
                        final parecer = reason.text.trim().isEmpty
                            ? 'Conferência documental e facial aprovada pelo administrador.'
                            : reason.text.trim();
                        Navigator.pop(context, {
                          'aprovado': true,
                          'comparacao_documento_confirmada': true,
                          'motivo': parecer,
                        });
                      }
                    : null,
                child: const Text('Aprovar análise'),
              ),
            ],
          ),
        ),
      );
    } finally {
      reason.dispose();
      PaintingBinding.instance.imageCache.evict(MemoryImage(face));
      if (document != null) {
        PaintingBinding.instance.imageCache.evict(MemoryImage(document));
      }
    }
    if (decision != null) {
      await widget.auth.putAutenticado(
        '/contratos/assinaturas/$signature/analise',
        decision,
      );
      await _atualizar();
    }
  });

  Widget _campos(
    Map<String, String> labels,
    Map<String, TextEditingController> controllers,
  ) => Column(
    children: [
      for (final key in labels.keys)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            controller: controllers[key],
            maxLines:
                key == 'aviso_privacidade' || _condicoesCampos.containsKey(key)
                ? 3
                : 1,
            decoration: InputDecoration(
              labelText: labels[key],
              border: const OutlineInputBorder(),
            ),
          ),
        ),
    ],
  );

  List<Contrato> get _locacoesFiltradas {
    final busca = _buscaLocacaoController.text.trim().toLowerCase();
    if (busca.isEmpty) return _locacoes;
    return _locacoes.where((locacao) {
      final nome = (locacao.clienteNome ?? '').toLowerCase();
      final codigo = locacao.codigo.toLowerCase();
      return nome.contains(busca) || codigo.contains(busca);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final locacoesFiltradas = _locacoesFiltradas;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contratos e análise facial'),
        actions: [
          IconButton(
            onPressed: _ocupado ? null : _carregar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 950),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (_ocupado) const LinearProgressIndicator(),
              if (_mensagem != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_mensagem!),
                ),
              const Text(
                'Os dados do cliente, veículo, período e valores são vinculados automaticamente ao cadastro. Informe nesta área apenas os dados institucionais da locadora e as condições comerciais aplicáveis.',
              ),
              ExpansionTile(
                title: const Text('Dados da locadora e privacidade'),
                subtitle: const Text(
                  'Informações oficiais exibidas nos contratos. O administrador pode atualizá-las quando necessário.',
                ),
                children: [
                  _campos(_empresaCampos, _empresa),
                  FilledButton(
                    onPressed: _ocupado
                        ? null
                        : () => _executar(() async {
                            await widget.auth.putAutenticado(
                              '/contratos/configuracao',
                              _dadosEmpresa(),
                            );
                            if (mounted) {
                              setState(
                                () => _mensagem =
                                    'Dados da locadora salvos no banco.',
                              );
                            }
                          }),
                    child: const Text('Salvar dados da locadora'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ExpansionTile(
                title: const Text('Completar condições e emitir contrato'),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: TextField(
                      controller: _buscaLocacaoController,
                      onChanged: (_) => setState(() {
                        if (_locacao != null &&
                            !_locacoesFiltradas.any((c) => c.id == _locacao)) {
                          _locacao = null;
                          _conferido = false;
                        }
                      }),
                      decoration: InputDecoration(
                        labelText: 'Buscar por nome do cliente ou contrato',
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                        suffixIcon: _buscaLocacaoController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Limpar busca',
                                onPressed: () {
                                  _buscaLocacaoController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.clear),
                              ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(
                      _locacoes.isEmpty
                          ? 'Nenhuma reserva disponível para emissão.'
                          : '${locacoesFiltradas.length} de ${_locacoes.length} '
                                'reserva(s) encontrada(s).',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ),
                  DropdownButtonFormField<int>(
                    key: ValueKey(_locacoes.map((c) => c.id).join(',')),
                    initialValue: _locacao,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Reserva',
                      helperText:
                          locacoesFiltradas.isEmpty && _locacoes.isNotEmpty
                          ? 'Nenhuma reserva corresponde à busca.'
                          : 'Selecione o cliente e o contrato que será emitido.',
                    ),
                    items: [
                      for (final r in locacoesFiltradas)
                        DropdownMenuItem(
                          value: r.id,
                          child: Text(
                            '${r.clienteNome ?? 'Cliente'} — ${r.codigo} — '
                            'R\$ ${r.valorBase.toStringAsFixed(2)}',
                          ),
                        ),
                    ],
                    onChanged: _ocupado
                        ? null
                        : (value) => setState(() {
                            _locacao = value;
                            _conferido = false;
                            for (final entry in _condicoes.entries) {
                              entry.value.text =
                                  _condicoesPadrao[entry.key] ?? '';
                            }
                          }),
                  ),
                  const SizedBox(height: 16),
                  _campos(_condicoesCampos, _condicoes),
                  CheckboxListTile(
                    value: _conferido,
                    onChanged: (v) => setState(() => _conferido = v ?? false),
                    title: const Text(
                      'Conferi os documentos e a elegibilidade da cláusula 2: idade, CNH definitiva e tempo de emissão.',
                    ),
                  ),
                  FilledButton(
                    onPressed: _ocupado || _locacao == null || !_conferido
                        ? null
                        : () => _executar(() async {
                            // A emissão lê a configuração institucional do
                            // banco. Salve-a automaticamente para que o
                            // administrador não precise repetir a operação em
                            // outro botão antes de emitir.
                            await widget.auth.putAutenticado(
                              '/contratos/configuracao',
                              _dadosEmpresa(),
                            );
                            await widget.auth.putAutenticado(
                              '/contratos/locacoes/$_locacao/preparacao',
                              {
                                for (final e in _condicoes.entries)
                                  e.key: e.value.text.trim(),
                                'elegibilidade_conferida': _conferido,
                              },
                            );
                            await ContratosApi(
                              auth: widget.auth,
                            ).documento(_locacao!);
                            try {
                              await _atualizar();
                              _mostrarMensagem(
                                'Contrato emitido. O cliente já pode '
                                'acessá-lo em Meus aluguéis.',
                              );
                            } catch (_) {
                              // A emissão já foi confirmada pelo endpoint. Uma
                              // falha posterior ao recarregar a fila não deve
                              // apresentar a operação como se tivesse falhado.
                              _mostrarMensagem(
                                'Contrato emitido. Atualize o painel para '
                                'recarregar a lista de contratos.',
                              );
                            }
                          }),
                    child: const Text('Salvar condições e emitir'),
                  ),
                ],
              ),
              const Divider(height: 40),
              Text(
                'Assinaturas pendentes de conferência',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (_analises.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    'Não há assinaturas pendentes de conferência no momento.',
                  ),
                ),
              for (final item in _analises)
                ListTile(
                  title: Text(
                    '${item['nome_cliente']} — ${item['codigo_contrato']}',
                  ),
                  subtitle: Text('Aceite recebido: ${item['recebido_em']} UTC'),
                  trailing: FilledButton(
                    onPressed: _ocupado ? null : () => _analisar(item),
                    child: const Text('Analisar'),
                  ),
                ),
              const Divider(height: 36),
              Text(
                'Contratos assinados',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (_assinados.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('Nenhum contrato assinado disponível.'),
                ),
              for (final item in _assinados)
                ListTile(
                  leading: const Icon(Icons.verified_outlined),
                  title: Text(
                    '${item['nome_cliente']} — ${item['codigo_contrato']}',
                  ),
                  subtitle: Text('Validado em ${item['analisado_em']} UTC'),
                  trailing: OutlinedButton.icon(
                    onPressed: () => _abrirContratoAssinado(item),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Visualizar contrato'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
