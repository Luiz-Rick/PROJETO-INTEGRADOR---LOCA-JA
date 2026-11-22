import 'package:flutter/material.dart';

import '../data/api_autenticacao.dart';
import '../data/extras_api.dart';
import '../theme/app_theme.dart';

class GestaoExtrasAdminPage extends StatefulWidget {
  const GestaoExtrasAdminPage({super.key, required this.auth});

  final AuthApi auth;

  @override
  State<GestaoExtrasAdminPage> createState() => _GestaoExtrasAdminPageState();
}

class _GestaoExtrasAdminPageState extends State<GestaoExtrasAdminPage> {
  late Future<List<EquipamentoExtra>> _extras;

  @override
  void initState() {
    super.initState();
    _atualizar();
  }

  void _atualizar() {
    _extras = extrasApi.listarAdmin();
  }

  Future<void> _novoExtra() async {
    final form = await _formulario();
    if (form == null) return;
    try {
      await extrasApi.criar(
        codigo: form.codigo,
        nome: form.nome,
        descricao: form.descricao,
        valorDiaria: form.valor,
        quantidadeTotal: form.quantidade,
      );
      if (!mounted) return;
      setState(_atualizar);
      _aviso('Equipamento extra cadastrado.');
    } on AuthApiException catch (erro) {
      if (mounted) _aviso(erro.message);
    }
  }

  Future<void> _editarQuantidade(EquipamentoExtra extra) async {
    final controller = TextEditingController(
      text: '${extra.quantidadeDisponivel}',
    );
    final quantidade = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Quantidade: ${extra.nome}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Quantidade total',
            helperText: 'Não pode ficar abaixo do estoque já reservado.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(controller.text)),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (quantidade == null || quantidade < 0) return;
    try {
      await extrasApi.editar(extra.id, quantidadeTotal: quantidade);
      if (!mounted) return;
      setState(_atualizar);
      _aviso('Quantidade atualizada.');
    } on AuthApiException catch (erro) {
      if (mounted) _aviso(erro.message);
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Equipamentos extras')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FutureBuilder<List<EquipamentoExtra>>(
            future: _extras,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    snapshot.error is AuthApiException
                        ? (snapshot.error! as AuthApiException).message
                        : 'Não foi possível carregar os equipamentos.',
                  ),
                );
              }
              final extras = snapshot.data ?? const <EquipamentoExtra>[];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Cadastre os itens que podem ser reservados junto com a moto.',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: _novoExtra,
                        icon: const Icon(Icons.add),
                        label: const Text('Novo equipamento'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (extras.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.inventory_2_outlined),
                        title: Text('Nenhum extra cadastrado'),
                        subtitle: Text(
                          'Cadastre o primeiro equipamento para aparecer na simulação.',
                        ),
                      ),
                    ),
                  for (final extra in extras)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.inventory_2_outlined),
                        title: Text(extra.nome),
                        subtitle: Text(
                          '${extra.codigo} • R\$ ${extra.valorDiaria.toStringAsFixed(2)}/dia • '
                          '${extra.quantidadeDisponivel} disponível(is)',
                        ),
                        trailing: IconButton(
                          tooltip: 'Editar quantidade',
                          onPressed: () => _editarQuantidade(extra),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );

  Future<_NovoExtra?> _formulario() async => showDialog<_NovoExtra>(
    context: context,
    builder: (context) => const _NovoExtraDialog(),
  );
}

class _NovoExtra {
  const _NovoExtra({
    required this.codigo,
    required this.nome,
    required this.descricao,
    required this.valor,
    required this.quantidade,
  });

  final String codigo;
  final String nome;
  final String descricao;
  final num valor;
  final int quantidade;
}

class _NovoExtraDialog extends StatefulWidget {
  const _NovoExtraDialog();

  @override
  State<_NovoExtraDialog> createState() => _NovoExtraDialogState();
}

class _NovoExtraDialogState extends State<_NovoExtraDialog> {
  final _codigo = TextEditingController();
  final _nome = TextEditingController();
  final _descricao = TextEditingController();
  final _valor = TextEditingController(text: '0');
  final _quantidade = TextEditingController(text: '1');

  @override
  void dispose() {
    _codigo.dispose();
    _nome.dispose();
    _descricao.dispose();
    _valor.dispose();
    _quantidade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Novo equipamento extra'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _codigo,
            decoration: const InputDecoration(labelText: 'Código'),
          ),
          TextField(
            controller: _nome,
            decoration: const InputDecoration(labelText: 'Nome'),
          ),
          TextField(
            controller: _descricao,
            decoration: const InputDecoration(labelText: 'Descrição'),
          ),
          TextField(
            controller: _valor,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Valor por diária'),
          ),
          TextField(
            controller: _quantidade,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Quantidade disponível',
            ),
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
          final valor = num.tryParse(_valor.text.replaceAll(',', '.'));
          final quantidade = int.tryParse(_quantidade.text);
          if (_codigo.text.trim().isEmpty ||
              _nome.text.trim().isEmpty ||
              valor == null ||
              quantidade == null ||
              quantidade < 0) {
            return;
          }
          Navigator.pop(
            context,
            _NovoExtra(
              codigo: _codigo.text.trim(),
              nome: _nome.text.trim(),
              descricao: _descricao.text.trim(),
              valor: valor,
              quantidade: quantidade,
            ),
          );
        },
        child: const Text('Cadastrar'),
      ),
    ],
  );
}
