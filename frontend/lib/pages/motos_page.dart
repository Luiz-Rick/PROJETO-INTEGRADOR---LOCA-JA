import 'package:flutter/material.dart';

import '../app/locaja_app.dart';
import '../data/motos.dart';
import '../data/reserva_busca.dart';
import '../theme/app_theme.dart';
import '../widgets/site/card_das_motos.dart';

class MotosPage extends StatefulWidget {
  const MotosPage({
    super.key,
    required this.onNavigate,
    required this.motos,
    this.reservaBusca,
  });

  final OnNavegarLocaJa onNavigate;
  final List<Moto> motos;
  final ReservaBusca? reservaBusca;

  @override
  State<MotosPage> createState() => _MotosPageState();
}

class _MotosPageState extends State<MotosPage> {
  static const _categorias = [
    'Todas',
    'Urbana',
    'Scooter',
    'Esportiva',
    'Trail',
  ];
  static const _cambios = ['Todos', 'Manual', 'Automatico', 'Semi-automatico'];

  var _categoria = 'Todas';
  var _cambio = 'Todos';
  var _precoMax = 260.0;

  @override
  Widget build(BuildContext context) {
    final filtradas = widget.motos.where((moto) {
      if (!moto.disponivelParaAluguel) return false;
      final categoriaOk = _categoria == 'Todas' || moto.categoria == _categoria;
      final cambioOk = _cambio == 'Todos' || moto.cambio == _cambio;
      final precoOk = moto.precoDia <= _precoMax;
      return categoriaOk && cambioOk && precoOk;
    }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 48, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nossa frota',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: const Text(
                  'Motos revisadas, com capacete, seguro basico e assistencia 24 horas inclusos em todas as diarias.',
                  style: TextStyle(color: AppColors.muted, height: 1.45),
                ),
              ),
              const SizedBox(height: 30),
              if (widget.reservaBusca != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text('Retirada em ${widget.reservaBusca!.cidade}'),
                    subtitle: Text(
                      'De ${widget.reservaBusca!.retirada} '
                      'até ${widget.reservaBusca!.devolucao}',
                    ),
                  ),
                ),
              if (widget.reservaBusca != null) const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 900;
                  if (compact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Filters(
                          categorias: _categorias,
                          cambios: _cambios,
                          categoria: _categoria,
                          cambio: _cambio,
                          precoMax: _precoMax,
                          onCategoria: (value) =>
                              setState(() => _categoria = value),
                          onCambio: (value) => setState(() => _cambio = value),
                          onPreco: (value) => setState(() => _precoMax = value),
                        ),
                        const SizedBox(height: 24),
                        _MotoGrid(
                          motos: filtradas,
                          onNavigate: widget.onNavigate,
                        ),
                      ],
                    );
                  }

                  return Flex(
                    direction: Axis.horizontal,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 260,
                        child: _Filters(
                          categorias: _categorias,
                          cambios: _cambios,
                          categoria: _categoria,
                          cambio: _cambio,
                          precoMax: _precoMax,
                          onCategoria: (value) =>
                              setState(() => _categoria = value),
                          onCambio: (value) => setState(() => _cambio = value),
                          onPreco: (value) => setState(() => _precoMax = value),
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        child: _MotoGrid(
                          motos: filtradas,
                          onNavigate: widget.onNavigate,
                        ),
                      ),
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

class _Filters extends StatelessWidget {
  const _Filters({
    required this.categorias,
    required this.cambios,
    required this.categoria,
    required this.cambio,
    required this.precoMax,
    required this.onCategoria,
    required this.onCambio,
    required this.onPreco,
  });

  final List<String> categorias;
  final List<String> cambios;
  final String categoria;
  final String cambio;
  final double precoMax;
  final ValueChanged<String> onCategoria;
  final ValueChanged<String> onCambio;
  final ValueChanged<double> onPreco;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Categoria',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in categorias)
                  ChoiceChip(
                    label: Text(item),
                    selected: categoria == item,
                    onSelected: (_) => onCategoria(item),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            const Text('Cambio', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in cambios)
                  ChoiceChip(
                    label: Text(item),
                    selected: cambio == item,
                    onSelected: (_) => onCambio(item),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              'Diaria ate ${formatarPreco(precoMax)}',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            Slider(
              value: precoMax,
              min: 60,
              max: 260,
              divisions: 20,
              label: formatarPreco(precoMax),
              onChanged: onPreco,
            ),
          ],
        ),
      ),
    );
  }
}

class _MotoGrid extends StatelessWidget {
  const _MotoGrid({required this.motos, required this.onNavigate});

  final List<Moto> motos;
  final OnNavegarLocaJa onNavigate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth > 920
            ? 3
            : constraints.maxWidth > 560
            ? 2
            : 1;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${motos.length} moto(s) encontrada(s)',
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 14),
            if (motos.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Nenhuma moto com esses filtros. Tente aumentar o valor da diaria.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              )
            else
              GridView.count(
                crossAxisCount: count,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.72,
                children: [
                  for (final moto in motos)
                    MotoCard(moto: moto, onNavigate: onNavigate),
                ],
              ),
          ],
        );
      },
    );
  }
}
