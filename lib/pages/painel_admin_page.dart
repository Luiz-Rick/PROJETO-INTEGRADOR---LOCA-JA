import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../data/motos.dart';
import '../theme/app_theme.dart';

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
                'Acompanhe o desempenho do vendedor e gerencie os anuncios da frota.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _MetricCard(
                    title: 'Vendas concluidas',
                    value: '${vendedor.vendasConcluidas}',
                    icon: Icons.trending_up,
                  ),
                  _MetricCard(
                    title: 'Producao no mes',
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
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informacoes do vendedor',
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
                              'Anuncios de motos',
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
                        'Os anuncios cadastrados aqui ficam disponiveis no catalogo e na pagina inicial.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      for (final moto in repository.motos.take(5))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            child: Icon(Icons.two_wheeler),
                          ),
                          title: Text(moto.nome),
                          subtitle: Text(
                            [
                              if (moto.disponivelParaAluguel) 'Aluguel',
                              if (moto.disponivelParaVenda) 'Venda',
                            ].join(' • '),
                          ),
                          trailing: Text(
                            moto.disponivelParaAluguel
                                ? '${formatarPreco(moto.precoDia)}/dia'
                                : moto.precoVenda == null
                                ? 'Sob consulta'
                                : formatarPreco(moto.precoVenda!),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Indicadores e cadastros sao armazenados localmente apenas para demonstracao; a persistencia e o controle de acesso dependem do backend.',
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _abrirCadastro(BuildContext context) async {
    final moto = await showDialog<Moto>(
      context: context,
      builder: (_) => const _CadastroMotoDialog(),
    );
    if (moto == null) return;
    repository.adicionarMoto(moto);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Moto adicionada aos anuncios.')),
      );
    }
  }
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: Theme.of(context).textTheme.headlineSmall),
                Text(title, style: const TextStyle(color: AppColors.muted)),
              ],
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
  const _CadastroMotoDialog();

  @override
  State<_CadastroMotoDialog> createState() => _CadastroMotoDialogState();
}

class _CadastroMotoDialogState extends State<_CadastroMotoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _cilindrada = TextEditingController();
  final _consumo = TextEditingController();
  final _precoDia = TextEditingController();
  final _precoVenda = TextEditingController();
  var _categoria = 'Urbana';
  var _cambio = 'Manual';
  var _aluguel = true;
  var _venda = false;

  @override
  void dispose() {
    _nome.dispose();
    _cilindrada.dispose();
    _consumo.dispose();
    _precoDia.dispose();
    _precoVenda.dispose();
    super.dispose();
  }

  String? _validarObrigatorio(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obrigatorio' : null;

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    if (!_aluguel && !_venda) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione aluguel, venda ou as duas modalidades.'),
        ),
      );
      return;
    }
    final diaria = int.tryParse(_precoDia.text.trim());
    final venda = int.tryParse(_precoVenda.text.trim());
    if ((_aluguel && (diaria == null || diaria <= 0)) ||
        (_venda && (venda == null || venda <= 0))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe valores validos para os anuncios.'),
        ),
      );
      return;
    }
    Navigator.of(context).pop(
      Moto(
        id: 'moto-${DateTime.now().microsecondsSinceEpoch}',
        nome: _nome.text.trim(),
        categoria: _categoria,
        cilindrada: _cilindrada.text.trim(),
        cambio: _cambio,
        consumo: _consumo.text.trim(),
        precoDia: diaria ?? 0,
        imagem: 'assets/images/cg160.jpg',
        destaque: 'Novo anuncio',
        precoVenda: venda,
        disponivelParaAluguel: _aluguel,
        disponivelParaVenda: _venda,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Adicionar moto'),
    content: SizedBox(
      width: 520,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Nome/modelo'),
                validator: _validarObrigatorio,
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
                onChanged: (value) => setState(() => _categoria = value!),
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
                decoration: const InputDecoration(labelText: 'Cambio'),
                items: const ['Manual', 'Automatico', 'Semi-automatico']
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _cambio = value!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _consumo,
                decoration: const InputDecoration(
                  labelText: 'Consumo (ex.: 35 km/l)',
                ),
                validator: _validarObrigatorio,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _aluguel,
                title: const Text('Anunciar para aluguel'),
                onChanged: (value) => setState(() => _aluguel = value ?? false),
              ),
              if (_aluguel)
                TextFormField(
                  controller: _precoDia,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Diaria (R\$)'),
                  validator: _validarObrigatorio,
                ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _venda,
                title: const Text('Anunciar para venda'),
                onChanged: (value) => setState(() => _venda = value ?? false),
              ),
              if (_venda)
                TextFormField(
                  controller: _precoVenda,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Preco de venda (R\$)',
                  ),
                  validator: _validarObrigatorio,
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
      ElevatedButton(onPressed: _salvar, child: const Text('Publicar')),
    ],
  );
}
