import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
  late final ExtrasApi _extrasApi = ExtrasApi(auth: widget.auth);

  @override
  void initState() {
    super.initState();
    _atualizar();
  }

  void _atualizar() {
    _extras = _extrasApi.listarAdmin();
  }

  Future<void> _novoExtra() async {
    final form = await _formulario();
    if (form == null) return;
    try {
      await _extrasApi.criar(
        codigo: form.codigo,
        nome: form.nome,
        descricao: form.descricao,
        valorDiaria: form.valor,
        quantidadeTotal: form.quantidade,
        fotos: form.fotos,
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
      await _extrasApi.editar(extra.id, quantidadeTotal: quantidade);
      if (!mounted) return;
      setState(_atualizar);
      _aviso('Quantidade atualizada.');
    } on AuthApiException catch (erro) {
      if (mounted) _aviso(erro.message);
    }
  }

  Future<void> _editarFotos(EquipamentoExtra extra) async {
    final picker = ImagePicker();
    final escolhidas = await picker.pickMultiImage(
      // O backend limita cada imagem a 2 MB. Ao substituir as fotos, não
      // reenviamos a imagem antiga e reduzimos as novas antes do base64.
      imageQuality: 70,
      maxWidth: 1400,
      maxHeight: 1400,
    );
    if (escolhidas.isEmpty) return;
    final novas = await Future.wait(
      escolhidas.map((foto) => foto.readAsBytes()),
    );
    final fotos = novas.take(10).toList();
    try {
      await _extrasApi.editar(extra.id, fotos: fotos);
      if (mounted) {
        setState(_atualizar);
        _aviso('Fotos atualizadas.');
      }
    } on AuthApiException catch (erro) {
      if (mounted) _aviso(erro.message);
    }
  }

  Future<void> _excluir(EquipamentoExtra extra) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir equipamento?'),
        content: Text('Excluir "${extra.nome}"? Extras usados em contratos só podem ser desativados.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await _extrasApi.excluir(extra.id);
      if (!mounted) return;
      setState(_atualizar);
      _aviso('Equipamento extra excluído.');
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
                        leading: extra.fotos.isEmpty
                            ? const Icon(Icons.inventory_2_outlined)
                            : Image.memory(
                                extra.fotos.first,
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                              ),
                        title: Text(extra.nome),
                        subtitle: Text(
                          '${extra.codigo} • R\$ ${extra.valorDiaria.toStringAsFixed(2)}/dia • '
                          '${extra.quantidadeDisponivel} disponível(is) • '
                          '${extra.quantidadeReservada} reservado(s)',
                        ),
                        trailing: Wrap(
                          children: [
                            IconButton(
                              tooltip: 'Adicionar ou substituir fotos',
                              onPressed: () => _editarFotos(extra),
                              icon: const Icon(Icons.photo_camera_outlined),
                            ),
                            IconButton(
                              tooltip: 'Editar quantidade',
                              onPressed: () => _editarQuantidade(extra),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Excluir equipamento',
                              onPressed: () => _excluir(extra),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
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
    required this.fotos,
  });

  final String codigo;
  final String nome;
  final String descricao;
  final num valor;
  final int quantidade;
  final List<Uint8List> fotos;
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
  final _picker = ImagePicker();
  final _fotos = <Uint8List>[];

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
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () async {
                final escolhidas = await _picker.pickMultiImage(
                  imageQuality: 82,
                  maxWidth: 1600,
                );
                final bytes = await Future.wait(
                  escolhidas.map((foto) => foto.readAsBytes()),
                );
                if (mounted) setState(() => _fotos.addAll(bytes));
              },
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text('Fotos (${_fotos.length})'),
            ),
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
              fotos: List.unmodifiable(_fotos),
            ),
          );
        },
        child: const Text('Cadastrar'),
      ),
    ],
  );
}
