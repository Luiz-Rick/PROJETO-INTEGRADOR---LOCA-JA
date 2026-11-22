import 'package:flutter/material.dart';
import '../data/api_autenticacao.dart';
import '../data/repositorio_aplicacao.dart';

class GestaoFrotaAdminPage extends StatefulWidget {
  const GestaoFrotaAdminPage({super.key, required this.auth, required this.repository});
  final AuthApi auth;
  final LocaJaRepository repository;
  @override
  State<GestaoFrotaAdminPage> createState() => _GestaoFrotaAdminPageState();
}

class _GestaoFrotaAdminPageState extends State<GestaoFrotaAdminPage> {
  List<Map<String, dynamic>> _anuncios = [];
  final Map<String, Map<String, Object?>> _dadosAnuncios = {};
  List<Map<String, dynamic>> _motos = [];
  String? _erro;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _atualizar();
  }

  Future<void> _atualizar() async {
    try {
      final anuncios = await widget.auth.listarAnunciosMotos();
      final motos = <Map<String, dynamic>>[];
      while (true) {
        final resposta = await widget.auth.get(
          '/admin/frota?limite=100&deslocamento=${motos.length}',
        );
        final pagina = (resposta['motos'] as List)
            .map((v) => Map<String, dynamic>.from(v as Map))
            .toList();
        motos.addAll(pagina);
        if (pagina.length < 100) break;
      }
      final locais = <String, Map<String, Object?>>{
        for (final moto in widget.repository.motos)
          moto.id: motoToAnuncioJson(moto),
      };
      final combinados = <String, Map<String, dynamic>>{
        for (final anuncio in anuncios)
          if (anuncio['id'] is String)
            anuncio['id'] as String: Map<String, dynamic>.from(anuncio),
      };
      for (final entry in locais.entries) {
        combinados.putIfAbsent(entry.key, () => Map<String, dynamic>.from(entry.value));
      }
      _dadosAnuncios
        ..clear()
        ..addAll({
          for (final entry in combinados.entries)
            entry.key: Map<String, Object?>.from(entry.value),
        });
      if (!mounted) return;
      setState(() {
        _anuncios = combinados.values
            .where(
              (a) => (a['ativo'] ?? true) == true &&
                  (a['disponivelParaAluguel'] ?? true) == true,
            )
            .toList();
        _motos = motos;
        _erro = null;
      });
    } on AuthApiException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    }
  }

  Future<void> _formulario({
    required bool administrador,
    bool vendedor = false,
  }) async {
    final funcionario = administrador || vendedor;
    final labels = funcionario
        ? <String, String>{
            'nome': 'Nome completo',
            'cpf': 'CPF',
            'email': 'E-mail',
            'telefone': 'Telefone (opcional)',
            'senha': 'Senha inicial (mínimo 8 caracteres)',
            'confirmar': 'Confirmar senha',
          }
        : <String, String>{
            'marca': 'Marca',
            'modelo': 'Modelo (igual ao vínculo do anúncio)',
            'ano_fabricacao': 'Ano de fabricação',
            'valor_franquia_padrao': 'Franquia em reais',
          };
    final campos = {
      for (final e in labels.entries)
        e.key: TextEditingController(
          text: e.key == 'valor_franquia_padrao' ? '0' : '',
        ),
    };
    final form = GlobalKey<FormState>();
    final quantidade = TextEditingController(text: '1');
    final unidades = <Map<String, TextEditingController>>[];
    final unidadesRemovidas = <Map<String, TextEditingController>>[];
    Map<String, TextEditingController> novaUnidade() => {
      for (final campo in ['placa', 'renavam', 'chassi', 'cor'])
        campo: TextEditingController(),
    };
    if (!funcionario) unidades.add(novaUnidade());
    String? anuncio = _anuncios.isEmpty
        ? null
        : _anuncios.first['id'] as String;
    String nivel = 'GERENCIAL';
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: Text(
            administrador
                ? 'Criar administrador'
                : vendedor
                ? 'Cadastrar vendedor'
                : 'Adicionar unidades à frota',
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!funcionario)
                      DropdownButtonFormField<String>(
                        initialValue: anuncio,
                        decoration: const InputDecoration(
                          labelText: 'Anúncio para aluguel',
                        ),
                        items: [
                          for (final a in _anuncios)
                            DropdownMenuItem(
                              value: a['id'] as String,
                              child: Text('${a['nome']}'),
                            ),
                        ],
                        onChanged: (value) => setDialog(() => anuncio = value),
                        validator: (value) => value == null
                            ? 'Cadastre primeiro um anúncio ativo para aluguel.'
                            : null,
                      ),
                    if (!funcionario)
                      TextFormField(
                        controller: quantidade,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantidade de motos (até 20 por envio)',
                        ),
                        onChanged: (value) {
                          final total = int.tryParse(value);
                          if (total == null || total < 1 || total > 20) return;
                          setDialog(() {
                            while (unidades.length < total) {
                              unidades.add(novaUnidade());
                            }
                            while (unidades.length > total) {
                              unidadesRemovidas.add(unidades.removeLast());
                            }
                          });
                        },
                        validator: (value) {
                          final total = int.tryParse(value ?? '');
                          return total == null || total < 1 || total > 20
                              ? 'Informe de 1 a 20 unidades por envio.'
                              : null;
                        },
                      ),
                    for (final entry in labels.entries)
                      TextFormField(
                        controller: campos[entry.key],
                        obscureText:
                            entry.key == 'senha' || entry.key == 'confirmar',
                        decoration: InputDecoration(labelText: entry.value),
                        validator: (value) {
                          final texto = (value ?? '').trim();
                          if (texto.isEmpty &&
                              ![
                                'telefone',
                                'chassi',
                                'cor',
                              ].contains(entry.key)) {
                            return 'Preencha este campo.';
                          }
                          if (entry.key == 'senha' && texto.length < 8) {
                            return 'Use pelo menos 8 caracteres.';
                          }
                          if (entry.key == 'confirmar' &&
                              value != campos['senha']!.text) {
                            return 'As senhas não coincidem.';
                          }
                          if (entry.key == 'ano_fabricacao' &&
                              (int.tryParse(texto) == null ||
                                  int.parse(texto) < 1900 ||
                                  int.parse(texto) > 2200)) {
                            return 'Informe um ano válido.';
                          }
                          if (entry.key == 'valor_franquia_padrao' &&
                              (double.tryParse(texto.replaceAll(',', '.')) ==
                                      null ||
                                  double.parse(texto.replaceAll(',', '.')) <
                                      0)) {
                            return 'Informe um valor válido.';
                          }
                          return null;
                        },
                      ),
                    if (!funcionario)
                      for (
                        var indice = 0;
                        indice < unidades.length;
                        indice++
                      ) ...[
                        const Divider(),
                        Text(
                          'Unidade ${indice + 1}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        for (final campo in unidades[indice].entries)
                          TextFormField(
                            controller: campo.value,
                            decoration: InputDecoration(
                              labelText: switch (campo.key) {
                                'placa' => 'Placa',
                                'renavam' => 'Renavam',
                                'chassi' => 'Chassi (opcional)',
                                _ => 'Cor (opcional)',
                              },
                            ),
                            validator: (value) {
                              if (['placa', 'renavam'].contains(campo.key) &&
                                  (value ?? '').trim().isEmpty) {
                                return 'Preencha este campo.';
                              }
                              if (campo.key == 'placa' &&
                                  unidades
                                          .where(
                                            (item) =>
                                                item['placa']!.text
                                                    .trim()
                                                    .toUpperCase() ==
                                                value!.trim().toUpperCase(),
                                          )
                                          .length >
                                      1) {
                                return 'Placa repetida neste cadastro.';
                              }
                              if (campo.key == 'renavam' &&
                                  unidades
                                          .where(
                                            (item) =>
                                                item['renavam']!.text.trim() ==
                                                value!.trim(),
                                          )
                                          .length >
                                      1) {
                                return 'Renavam repetido neste cadastro.';
                              }
                              return null;
                            },
                          ),
                      ],
                    if (administrador)
                      DropdownButtonFormField<String>(
                        initialValue: nivel,
                        decoration: const InputDecoration(
                          labelText: 'Nível de acesso',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'GERENCIAL',
                            child: Text('Gerencial'),
                          ),
                          DropdownMenuItem(
                            value: 'TOTAL',
                            child: Text('Total'),
                          ),
                        ],
                        onChanged: (value) =>
                            setDialog(() => nivel = value ?? 'GERENCIAL'),
                      ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState?.validate() ?? false) {
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Cadastrar'),
            ),
          ],
        ),
      ),
    );
    final dados = {
      for (final e in campos.entries)
        e.key: e.key == 'senha' ? e.value.text : e.value.text.trim(),
    };
    final dadosUnidades = [
      for (final unidade in unidades)
        {
          for (final campo in unidade.entries)
            campo.key: campo.value.text.trim(),
        },
    ];
    for (final c in campos.values) {
      c.dispose();
    }
    quantidade.dispose();
    for (final unidade in [...unidades, ...unidadesRemovidas]) {
      for (final controller in unidade.values) {
        controller.dispose();
      }
    }
    if (confirmar != true || !mounted) return;
    setState(() => _ocupado = true);
    try {
      if (funcionario) {
        await widget.auth.postAutenticado('/funcionarios', {
          'nome': dados['nome'],
          'cpf': dados['cpf'],
          'email': dados['email'],
          'telefone': dados['telefone'],
          'senha': dados['senha'],
          'perfil': administrador ? 'ADMINISTRADOR' : 'FUNCIONARIO',
          'nivel_acesso_admin': administrador ? nivel : 'NENHUM',
          if (vendedor) 'cargo': 'Vendedor',
        });
      } else {
        final cadastradas = <String>[];
        final falhas = <String>[];
        for (final unidade in dadosUnidades) {
          try {
            final anuncioSelecionado = _dadosAnuncios[anuncio];
            if (anuncioSelecionado != null) {
              await widget.auth.salvarAnuncioMoto(anuncioSelecionado);
            }
            await widget.auth.postAutenticado('/admin/frota', {
              'id_anuncio': anuncio,
              'marca': dados['marca'],
              'modelo': dados['modelo'],
              ...unidade,
              'ano_fabricacao': int.parse(dados['ano_fabricacao']!),
              'valor_franquia_padrao': dados['valor_franquia_padrao']!
                  .replaceAll(',', '.'),
            });
            cadastradas.add(unidade['placa']!);
          } on AuthApiException catch (e) {
            falhas.add('${unidade['placa']}: ${e.message}');
          }
        }
        await _atualizar();
        if (falhas.isNotEmpty) {
          if (mounted) {
            await showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Resultado do cadastro'),
                content: SizedBox(
                  width: 480,
                  child: SingleChildScrollView(
                    child: SelectableText(
                      'Cadastradas (${cadastradas.length}): '
                      '${cadastradas.isEmpty ? 'nenhuma' : cadastradas.join(', ')}\n\n'
                      'Falhas (${falhas.length}):\n${falhas.join('\n')}',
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
          }
          return;
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              administrador
                  ? 'Administrador cadastrado.'
                  : vendedor
                  ? 'Vendedor cadastrado.'
                  : '${dadosUnidades.length} unidade(s) cadastrada(s).',
            ),
          ),
        );
      }
    } on AuthApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _editarMoto(Map<String, dynamic> moto) async {
    final campos = {
      for (final nome in [
        'placa',
        'renavam',
        'chassi',
        'cor',
        'ano_fabricacao',
        'valor_franquia_padrao',
      ])
        nome: TextEditingController(text: '${moto[nome] ?? ''}'),
    };
    final form = GlobalKey<FormState>();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Editar ${moto['marca']} ${moto['modelo']}'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final entry in campos.entries)
                    TextFormField(
                      controller: entry.value,
                      decoration: InputDecoration(
                        labelText: entry.key.replaceAll('_', ' '),
                      ),
                      validator: (value) {
                        final texto = (value ?? '').trim();
                        if ([
                              'placa',
                              'renavam',
                              'ano_fabricacao',
                              'valor_franquia_padrao',
                            ].contains(entry.key) &&
                            texto.isEmpty) {
                          return 'Preencha este campo.';
                        }
                        if (entry.key == 'ano_fabricacao') {
                          final ano = int.tryParse(texto);
                          if (ano == null || ano < 1900 || ano > 2200) {
                            return 'Informe um ano válido.';
                          }
                        }
                        if (entry.key == 'valor_franquia_padrao') {
                          final valor = double.tryParse(
                            texto.replaceAll(',', '.'),
                          );
                          if (valor == null || valor < 0) {
                            return 'Informe um valor válido.';
                          }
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
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState?.validate() ?? false) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    final dados = {
      for (final item in campos.entries) item.key: item.value.text.trim(),
    };
    for (final controller in campos.values) {
      controller.dispose();
    }
    if (confirmar != true || !mounted) return;
    try {
      await widget.auth
          .patchAutenticado('/admin/frota/${moto['id_motocicleta']}', {
            ...dados,
            'ano_fabricacao': int.parse(dados['ano_fabricacao']!),
            'valor_franquia_padrao': dados['valor_franquia_padrao']!.replaceAll(
              ',',
              '.',
            ),
          });
      await _atualizar();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Unidade atualizada.')));
      }
    } on AuthApiException catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(erro.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Frota e equipe'),
      actions: [
        IconButton(
          onPressed: _atualizar,
          icon: const Icon(Icons.refresh),
          tooltip: 'Atualizar',
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Cadastre primeiro o anúncio no painel. Depois adicione uma unidade para cada moto física, com sua própria placa e Renavam.',
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: _ocupado
                      ? null
                      : () => _formulario(administrador: false),
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar unidade'),
                ),
                OutlinedButton.icon(
                  onPressed: _ocupado
                      ? null
                      : () => _formulario(administrador: true),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Criar administrador'),
                ),
                OutlinedButton.icon(
                  onPressed: _ocupado
                      ? null
                      : () => _formulario(administrador: false, vendedor: true),
                  icon: const Icon(Icons.person_add_alt),
                  label: const Text('Cadastrar vendedor'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_erro != null)
              Text(_erro!, style: const TextStyle(color: Colors.red)),
            const Text(
              'Unidades físicas por anúncio',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Clique em um anúncio para visualizar suas unidades ordenadas pelo Renavam.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 10),
            ..._gruposAnuncios(),
          ],
        ),
      ),
    ),
  );

  List<Widget> _gruposAnuncios() {
    final porModelo = <int, List<Map<String, dynamic>>>{};
    for (final moto in _motos) {
      final idModelo = moto['id_modelo'];
      if (idModelo is int) {
        porModelo.putIfAbsent(idModelo, () => []).add(moto);
      }
    }
    for (final motos in porModelo.values) {
      motos.sort(
        (a, b) => '${a['renavam'] ?? ''}'.compareTo('${b['renavam'] ?? ''}'),
      );
    }

    final grupos = <Widget>[];
    final modelosConhecidos = <int>{};
    for (final anuncio in _anuncios) {
      final idModelo = anuncio['id_modelo'];
      if (idModelo is! int) continue;
      modelosConhecidos.add(idModelo);
      final motos = porModelo[idModelo] ?? const <Map<String, dynamic>>[];
      grupos.add(
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ExpansionTile(
            // As unidades ficam ocultas até o administrador abrir o anúncio.
            initiallyExpanded: false,
            leading: const Icon(Icons.two_wheeler_outlined),
            title: Text('${anuncio['nome'] ?? 'Anúncio'}'),
            subtitle: Text(
              motos.isEmpty
                  ? 'Nenhuma unidade física cadastrada'
                  : '${motos.length} unidade(s) • ordenadas por Renavam',
            ),
            children: [for (final moto in motos) _unidadeTile(moto)],
          ),
        ),
      );
    }

    final semAnuncio = [
      for (final entry in porModelo.entries)
        if (!modelosConhecidos.contains(entry.key)) ...entry.value,
    ];
    if (semAnuncio.isNotEmpty) {
      semAnuncio.sort(
        (a, b) => '${a['renavam'] ?? ''}'.compareTo('${b['renavam'] ?? ''}'),
      );
      grupos.add(
        Card(
          child: ExpansionTile(
            // Também mantém o grupo sem vínculo fechado por padrão.
            initiallyExpanded: false,
            leading: const Icon(Icons.warning_amber_outlined),
            title: const Text('Unidades sem anúncio correspondente'),
            subtitle: Text('${semAnuncio.length} unidade(s)'),
            children: [for (final moto in semAnuncio) _unidadeTile(moto)],
          ),
        ),
      );
    }
    if (grupos.isEmpty) {
      return [const Text('Nenhuma unidade cadastrada.')];
    }
    return grupos;
  }

  Widget _unidadeTile(Map<String, dynamic> moto) => ListTile(
    leading: const Icon(Icons.two_wheeler),
    title: Text('${moto['marca']} ${moto['modelo']}'),
    subtitle: Text(
      'Placa: ${moto['placa']} • Renavam: ${moto['renavam'] ?? 'não informado'}\n'
      'Ano: ${moto['ano_fabricacao']} • Cor: ${moto['cor'] ?? 'não informada'} • ${moto['status_motocicleta']}',
    ),
    trailing: IconButton(
      tooltip: 'Editar unidade',
      icon: const Icon(Icons.edit_outlined),
      onPressed: _ocupado ? null : () => _editarMoto(moto),
    ),
  );
}
