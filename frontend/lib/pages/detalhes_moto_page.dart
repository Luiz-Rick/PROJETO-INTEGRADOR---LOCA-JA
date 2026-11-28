import 'package:flutter/material.dart';

import '../app/locaja_app.dart';
import '../data/motos.dart';
import '../theme/app_theme.dart';
import '../widgets/moto_galeria.dart';

/// Página de detalhes de uma moto. Não possui `Scaffold`, `AppBar` nem
/// `Footer` próprios: é renderizada dentro do shell da aplicação e herda o
/// cabeçalho, a rolagem e o rodapé das demais páginas. A navegação usa
/// [onNavigate] (rota `/motos/detalhes?id=<id>`), nunca `Navigator.push/pop`.
class DetalhesMotoPage extends StatelessWidget {
  const DetalhesMotoPage({
    super.key,
    required this.moto,
    required this.onNavigate,
  });

  final Moto moto;
  final OnNavegarLocaJa onNavigate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 700;
              final foto = ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: compact ? 1.25 : 1,
                  child: MotoGaleria(moto: moto),
                ),
              );
              final informacoes = _InformacoesMoto(
                moto: moto,
                onNavigate: onNavigate,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Detalhes da moto',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              moto.nome,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            if (moto.quantidadeDisponivel != null) ...[
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Icon(
                                    Icons.inventory_2_outlined,
                                    size: 17,
                                    color: moto.quantidadeDisponivel! > 0
                                        ? AppColors.primary
                                        : Colors.red.shade700,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${moto.quantidadeDisponivel} unidade(s) disponível(is)',
                                    style: TextStyle(
                                      color: moto.quantidadeDisponivel! > 0
                                          ? AppColors.primary
                                          : Colors.red.shade700,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => onNavigate(AppPage.motos),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Voltar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  compact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            foto,
                            const SizedBox(height: 24),
                            informacoes,
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: foto),
                            const SizedBox(width: 32),
                            Expanded(child: informacoes),
                          ],
                        ),
                  const SizedBox(height: 42),
                  _DetalhesAdicionais(moto: moto),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DetalhesAdicionais extends StatelessWidget {
  const _DetalhesAdicionais({required this.moto});

  final Moto moto;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tudo o que você precisa saber',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 640;
            final cards = [
              _DetailCard(
                icon: Icons.check_circle_outline,
                title: 'Incluso na diária',
                text:
                    'Capacete, revisão preventiva, seguro básico e assistência 24 horas.',
              ),
              _DetailCard(
                icon: Icons.route_outlined,
                title: 'Para quem é',
                text: moto.indicacao,
              ),
              _DetailCard(
                icon: Icons.verified_user_outlined,
                title: 'Moto revisada',
                text:
                    'Esta moto passa por inspeção antes de cada locação para garantir segurança e conforto.',
              ),
              _DetailCard(
                icon: Icons.calendar_month_outlined,
                title: 'Disponibilidade',
                text: moto.disponivelParaAluguel
                    ? 'Disponível para reserva. Consulte as datas na simulação.'
                    : 'Indisponível para aluguel no momento.',
              ),
            ];
            if (compact) {
              return Column(
                children: [
                  for (var index = 0; index < cards.length; index++) ...[
                    cards[index],
                    if (index < cards.length - 1) const SizedBox(height: 16),
                  ],
                ],
              );
            }
            return GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2.7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: cards,
            );
          },
        ),
      ],
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: const TextStyle(color: AppColors.muted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InformacoesMoto extends StatelessWidget {
  const _InformacoesMoto({required this.moto, required this.onNavigate});

  final Moto moto;
  final OnNavegarLocaJa onNavigate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (moto.destaque != null)
          Text(
            moto.destaque!.toUpperCase(),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
        const SizedBox(height: 8),
        Text(moto.categoria, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 24),
        _InfoSection(
          title: 'Sobre a moto',
          child: Text(moto.descricao, style: const TextStyle(height: 1.5)),
        ),
        const SizedBox(height: 18),
        _InfoSection(
          title: 'Indicação de uso',
          child: Text(moto.indicacao, style: const TextStyle(height: 1.5)),
        ),
        const SizedBox(height: 18),
        _InfoSection(
          title: 'Especificações',
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _SpecChip(
                icon: Icons.event,
                label: 'Fabricação ${moto.anoFabricacao}',
              ),
              _SpecChip(icon: Icons.speed, label: moto.cilindrada),
              _SpecChip(icon: Icons.settings, label: moto.cambio),
              _SpecChip(icon: Icons.local_gas_station, label: moto.consumo),
              const _SpecChip(
                icon: Icons.shield_outlined,
                label: 'Capacete incluso',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (moto.disponivelParaAluguel)
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatarPreco(moto.precoDia)}/dia',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              FilledButton(
                onPressed: () => onNavigate(AppPage.simulacao, moto.id),
                child: const Text('Alugar esta moto'),
              ),
            ],
          )
        else
          const Text(
            'Indisponível para aluguel no momento.',
            style: TextStyle(color: AppColors.muted),
          ),
      ],
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 17, color: AppColors.primary),
      label: Text(label),
      side: const BorderSide(color: AppColors.border),
      backgroundColor: Colors.white,
    );
  }
}
