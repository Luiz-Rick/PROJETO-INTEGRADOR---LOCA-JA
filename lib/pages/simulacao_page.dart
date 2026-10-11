import 'package:flutter/material.dart';

import '../data/motos.dart';
import '../theme/app_theme.dart';
import '../widgets/moto_galeria.dart';

class SimulacaoPage extends StatefulWidget {
  const SimulacaoPage({super.key, required this.motos});

  final List<Moto> motos;

  @override
  State<SimulacaoPage> createState() => _SimulacaoPageState();
}

class _SimulacaoPageState extends State<SimulacaoPage> {
  static const _extras = [
    _Extra('capacete', 'Capacete extra (garupa)', 9),
    _Extra('protecao', 'Protecao Total', 19),
    _Extra('bau', 'Bau 45L para entregas', 12),
    _Extra('km', 'Quilometragem livre', 25),
  ];
  static const _steps = ['Moto e periodo', 'Condutor', 'Extras'];

  var _step = 0;
  var _motoId = '';
  var _dias = 3;
  final _selectedExtras = <String>{};
  var _confirmed = false;

  List<Moto> get _motosParaAlugar =>
      widget.motos.where((moto) => moto.disponivelParaAluguel).toList();

  Moto get _moto => _motosParaAlugar.firstWhere(
    (moto) => moto.id == _motoId,
    orElse: () => _motosParaAlugar.first,
  );

  int get _subtotal => _moto.precoDia * _dias;
  int get _extrasTotal => _extras
      .where((extra) => _selectedExtras.contains(extra.id))
      .fold(0, (sum, extra) => sum + extra.value * _dias);
  double get _desconto => _dias >= 30
      ? _subtotal * 0.25
      : _dias >= 7
      ? _subtotal * 0.10
      : 0;
  double get _total => _subtotal - _desconto + _extrasTotal;

  @override
  Widget build(BuildContext context) {
    final motosParaAlugar = _motosParaAlugar;
    if (motosParaAlugar.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text('Nao ha motos disponiveis para locacao no momento.'),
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
                      onPressed: () => setState(() => _step = i),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 900;
                  final form = _FormCard(
                    step: _step,
                    motoId: _motoId,
                    dias: _dias,
                    extras: _extras,
                    motos: motosParaAlugar,
                    selectedExtras: _selectedExtras,
                    onMoto: (id) => setState(() => _motoId = id),
                    onDias: (days) => setState(() => _dias = days),
                    onExtra: _toggleExtra,
                    onBack: _step == 0 ? null : () => setState(() => _step--),
                    onNext: _step < 2
                        ? () => setState(() => _step++)
                        : () => setState(() => _confirmed = true),
                  );
                  final summary = _SummaryCard(
                    moto: _moto,
                    dias: _dias,
                    subtotal: _subtotal,
                    extrasTotal: _extrasTotal,
                    desconto: _desconto,
                    total: _total,
                    confirmed: _confirmed,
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

  void _toggleExtra(String id) {
    setState(() {
      if (_selectedExtras.contains(id)) {
        _selectedExtras.remove(id);
      } else {
        _selectedExtras.add(id);
      }
    });
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.step,
    required this.motoId,
    required this.dias,
    required this.extras,
    required this.motos,
    required this.selectedExtras,
    required this.onMoto,
    required this.onDias,
    required this.onExtra,
    required this.onBack,
    required this.onNext,
  });

  final int step;
  final String motoId;
  final int dias;
  final List<_Extra> extras;
  final List<Moto> motos;
  final Set<String> selectedExtras;
  final ValueChanged<String> onMoto;
  final ValueChanged<int> onDias;
  final ValueChanged<String> onExtra;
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
            if (step == 0)
              _MotoAndPeriod(
                motoId: motoId,
                dias: dias,
                motos: motos,
                onMoto: onMoto,
                onDias: onDias,
              ),
            if (step == 1) const _DriverFields(),
            if (step == 2)
              _ExtrasList(
                extras: extras,
                selectedExtras: selectedExtras,
                onExtra: onExtra,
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
    required this.dias,
    required this.motos,
    required this.onMoto,
    required this.onDias,
  });

  final String motoId;
  final int dias;
  final List<Moto> motos;
  final ValueChanged<String> onMoto;
  final ValueChanged<int> onDias;

  @override
  Widget build(BuildContext context) {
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
            final compact = constraints.maxWidth < 680;
            if (compact) {
              return Column(
                children: [
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'Data de retirada',
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'Data de devolucao',
                      prefixIcon: Icon(Icons.event_available_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: dias.toString(),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantidade de diarias',
                      prefixIcon: Icon(Icons.numbers),
                    ),
                    onChanged: (value) {
                      final parsed = int.tryParse(value) ?? 1;
                      onDias(parsed.clamp(1, 90));
                    },
                  ),
                ],
              );
            }

            return Flex(
              direction: Axis.horizontal,
              children: [
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Data de retirada',
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Data de devolução',
                      prefixIcon: Icon(Icons.event_available_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: dias.toString(),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantidade de diarias',
                      prefixIcon: Icon(Icons.numbers),
                    ),
                    onChanged: (value) {
                      final parsed = int.tryParse(value) ?? 1;
                      onDias(parsed.clamp(1, 90));
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DriverFields extends StatelessWidget {
  const _DriverFields();

  @override
  Widget build(BuildContext context) {
    const fields = [
      InputDecoration(
        labelText: 'Nome completo',
        prefixIcon: Icon(Icons.person_outline),
      ),
      InputDecoration(labelText: 'CPF', prefixIcon: Icon(Icons.badge_outlined)),
      InputDecoration(
        labelText: 'CNH categoria A',
        prefixIcon: Icon(Icons.credit_card),
      ),
      InputDecoration(
        labelText: 'Telefone',
        prefixIcon: Icon(Icons.phone_outlined),
      ),
      InputDecoration(
        labelText: 'Cidade de retirada',
        prefixIcon: Icon(Icons.location_on_outlined),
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
          children: [
            for (final decoration in fields) TextField(decoration: decoration),
          ],
        );
      },
    );
  }
}

class _ExtrasList extends StatelessWidget {
  const _ExtrasList({
    required this.extras,
    required this.selectedExtras,
    required this.onExtra,
  });

  final List<_Extra> extras;
  final Set<String> selectedExtras;
  final ValueChanged<String> onExtra;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final extra in extras)
          Card(
            child: CheckboxListTile(
              value: selectedExtras.contains(extra.id),
              onChanged: (_) => onExtra(extra.id),
              title: Text(extra.name),
              subtitle: Text('+ ${formatarPreco(extra.value)}/dia'),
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
    required this.subtotal,
    required this.extrasTotal,
    required this.desconto,
    required this.total,
    required this.confirmed,
  });

  final Moto moto;
  final int dias;
  final int subtotal;
  final int extrasTotal;
  final double desconto;
  final double total;
  final bool confirmed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumo da simulacao',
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
            _Line(
              '$dias diaria(s) x ${formatarPreco(moto.precoDia)}',
              formatarPreco(subtotal),
            ),
            _Line('Extras', formatarPreco(extrasTotal)),
            if (desconto > 0)
              _Line(
                'Desconto do plano',
                '- ${formatarPreco(desconto)}',
                highlight: true,
              ),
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
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle_outline, color: AppColors.primary),
                    SizedBox(width: 8),
                    Expanded(child: Text('....')),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Valores ilustrativos. Esta simulacao e demonstrativa.',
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

class _Extra {
  const _Extra(this.id, this.name, this.value);
  final String id;
  final String name;
  final int value;
}
