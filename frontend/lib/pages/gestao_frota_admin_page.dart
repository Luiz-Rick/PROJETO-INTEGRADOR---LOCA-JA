import 'package:flutter/material.dart';
import '../data/auth_api.dart';

class GestaoFrotaAdminPage extends StatefulWidget {
  const GestaoFrotaAdminPage({super.key, required this.auth});
  final AuthApi auth;
  @override
  State<GestaoFrotaAdminPage> createState() => _GestaoFrotaAdminPageState();
}

class _GestaoFrotaAdminPageState extends State<GestaoFrotaAdminPage> {
  List<Map<String, dynamic>> _anuncios = [];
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
      final resposta = await widget.auth.get('/admin/frota');
      if (!mounted) return;
      setState(() {
        _anuncios = anuncios
            .where(
              (a) => a['ativo'] == true && a['disponivelParaAluguel'] == true,
            )
            .toList();
        _motos = (resposta['motos'] as List)
            .map((v) => Map<String, dynamic>.from(v as Map))
            .toList();
        _erro = null;
      });
    } on AuthApiException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    }
  }

  Future<void> _formulario({required bool administrador}) async {
    final labels = administrador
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
            'placa': 'Placa',
            'renavam': 'Renavam',
            'chassi': 'Chassi (opcional)',
            'ano_fabricacao': 'Ano de fabricação',
            'cor': 'Cor (opcional)',
            'valor_franquia_padrao': 'Franquia em reais',
          };
    final campos = {
      for (final e in labels.entries)
        e.key: TextEditingController(
          text: e.key == 'valor_franquia_padrao' ? '0' : '',
        ),
    };
    final form = GlobalKey<FormState>();
    String? anuncio = _anuncios.isEmpty
        ? null
        : _anuncios.first['id'] as String;
    String nivel = 'GERENCIAL';
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: Text(
            administrador ? 'Criar administrador' : 'Adicionar unidade à frota',
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!administrador)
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
    for (final c in campos.values) {
      c.dispose();
    }
    if (confirmar != true || !mounted) return;
    setState(() => _ocupado = true);
    try {
      if (administrador) {
        await widget.auth.postAutenticado('/funcionarios', {
          'nome': dados['nome'],
          'cpf': dados['cpf'],
          'email': dados['email'],
          'telefone': dados['telefone'],
          'senha': dados['senha'],
          'perfil': 'ADMINISTRADOR',
          'nivel_acesso_admin': nivel,
        });
      } else {
        await widget.auth.postAutenticado('/admin/frota', {
          'id_anuncio': anuncio,
          'marca': dados['marca'],
          'modelo': dados['modelo'],
          'placa': dados['placa'],
          'renavam': dados['renavam'],
          'chassi': dados['chassi'],
          'cor': dados['cor'],
          'ano_fabricacao': int.parse(dados['ano_fabricacao']!),
          'valor_franquia_padrao': dados['valor_franquia_padrao']!.replaceAll(
            ',',
            '.',
          ),
        });
        await _atualizar();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              administrador
                  ? 'Administrador cadastrado.'
                  : 'Unidade cadastrada e vinculada.',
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Frota e administradores'),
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
              ],
            ),
            const SizedBox(height: 16),
            if (_erro != null)
              Text(_erro!, style: const TextStyle(color: Colors.red)),
            if (_motos.isEmpty) const Text('Nenhuma unidade cadastrada.'),
            for (final moto in _motos)
              ListTile(
                leading: const Icon(Icons.two_wheeler),
                title: Text('${moto['marca']} ${moto['modelo']}'),
                subtitle: Text(
                  'Placa: ${moto['placa']} • ${moto['status_motocicleta']}',
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
