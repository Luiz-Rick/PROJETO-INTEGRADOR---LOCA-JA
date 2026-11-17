import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/app_repository.dart';
import '../data/auth_api.dart';
import '../data/motos.dart';
import '../theme/app_theme.dart';
import '../widgets/moto_galeria.dart';

class PainelAdminPage extends StatelessWidget {
  const PainelAdminPage({super.key, required this.repository});

  final LocaJaRepository repository;

  @override
  Widget build(BuildContext context) {
    final vendedor = repository.perfilVendedor;
    final quantidade = repository.motos.length;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Painel do administrador',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Acompanhe o desempenho do vendedor e gerencie os anúncios da frota.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _MetricCard(
                    title: 'Vendas concluídas',
                    value: '${vendedor.vendasConcluidas}',
                    icon: Icons.trending_up,
                  ),
                  _MetricCard(
                    title: 'Produção no mês',
                    value: '${vendedor.producaoMensal}',
                    icon: Icons.bar_chart,
                  ),
                  _MetricCard(
                    title: 'Motos cadastradas',
                    value: '$quantidade',
                    icon: Icons.two_wheeler,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _CadastrosClientesCard(repository: repository),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informações do vendedor',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 40,
                        runSpacing: 16,
                        children: [
                          _SellerInfo(label: 'Nome', value: vendedor.nome),
                          _SellerInfo(label: 'Cargo', value: vendedor.cargo),
                          _SellerInfo(label: 'E-mail', value: vendedor.email),
                          _SellerInfo(
                            label: 'Telefone',
                            value: vendedor.telefone,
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
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Anúncios de motos',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _abrirCadastro(context),
                            icon: const Icon(Icons.add),
                            label: const Text('Adicionar moto'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Os anúncios cadastrados aqui ficam disponíveis no catálogo e na página inicial.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      for (final moto in repository.motos)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 64,
                              height: 52,
                              child: MotoFoto(moto: moto),
                            ),
                          ),
                          title: Text(moto.nome),
                          subtitle: Text(
                            [
                              if (moto.disponivelParaAluguel)
                                'Aluguel: ${formatarPreco(moto.precoDia)}/dia'
                                    ' • ${formatarPreco(moto.valorSemanal)}/semana'
                                    ' • ${formatarPreco(moto.valorMensal)}/mês',
                              if (!moto.disponivelParaAluguel)
                                'Aluguel indisponível',
                            ].join(' • '),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Editar ${moto.nome}',
                                onPressed: () => _abrirEditor(context, moto),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Remover ${moto.nome}',
                                onPressed: () => _removerMoto(context, moto),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Novas motos cadastradas aqui também são enviadas ao banco. '
                'As motos já existentes no catálogo não são sincronizadas '
                'automaticamente. A verificação oficial dos documentos depende '
                'do back-end.',
                style: TextStyle(color: AppColors.muted),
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
    if (moto.sincronizadaBanco) {
      try {
        await authApi.deleteAutenticado(
          '/catalogo-motos/${Uri.encodeComponent(moto.id)}',
        );
      } on AuthApiException catch (erro) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(erro.message)));
        }
        return;
      }
    }
    repository.removerMoto(moto.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Anúncio de ${moto.nome} removido.')),
      );
    }
  }

  Future<void> _abrirEditor(BuildContext context, [Moto? motoOriginal]) async {
    final moto = await showDialog<Moto>(
      context: context,
      builder: (_) => _CadastroMotoDialog(moto: motoOriginal),
    );
    if (moto == null || !context.mounted) return;
    if (moto.sincronizadaBanco) {
      try {
        await authApi.postAutenticado(
          '/catalogo-motos',
          motoToAnuncioJson(moto),
        );
      } on AuthApiException catch (erro) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(erro.message)));
        }
        return;
      }
    }
    if (motoOriginal == null) {
      repository.adicionarMoto(moto);
    } else {
      repository.atualizarMoto(moto);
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
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          child: Text(label, style: const TextStyle(color: AppColors.muted)),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 250,
    child: Card(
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
                  Text(value, style: Theme.of(context).textTheme.headlineSmall),
                  Text(title, style: const TextStyle(color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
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
  const _CadastroMotoDialog({this.moto});

  final Moto? moto;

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
    if (ano == null || ano < 1900 || ano > 2200) {
      return 'Informe um ano entre 1900 e 2200';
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
    final preco = int.tryParse((value ?? '').trim());
    return preco == null || preco <= 0
        ? 'Informe um valor inteiro maior que zero'
        : null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    final diaria = int.tryParse(_precoDia.text.trim());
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
        sincronizadaBanco: motoOriginal?.sincronizadaBanco ?? true,
        destaque: _destaque.text.trim().isEmpty ? null : _destaque.text.trim(),
        disponivelParaAluguel: _aluguel,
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
