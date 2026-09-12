import 'package:flutter/material.dart';

import '../app/locaja_app.dart';
import '../data/motos.dart';
import '../theme/app_theme.dart';
import '../widgets/site/card_das_motos.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onNavigate});

  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Hero(onNavigate: onNavigate),
        _SearchPanel(onNavigate: onNavigate),
        _AvailableMotos(onNavigate: onNavigate),
        const _Advantages(),
        _Plans(onNavigate: onNavigate),
        const _Testimonials(),
        _Cta(onNavigate: onNavigate),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onNavigate});

  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    return SizedBox(
      height: compact ? 460 : 520,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/image.jpg', fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xEE304B38),
                  Color(0xAA304B38),
                  Color(0x33304B38),
                ],
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 36, 20, 76),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Diarias a partir de R\$ 69',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Alugue sua moto e siga sem parar',
                          style: Theme.of(context).textTheme.displaySmall
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: compact ? 36 : 52,
                                fontWeight: FontWeight.w900,
                                height: 1.05,
                                letterSpacing: 0,
                              ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Frota revisada, seguro e capacete inclusos, retirada rapida e assistencia 24 horas em todo o Brasil.',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                                height: 1.45,
                              ),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => onNavigate(AppPage.motos),
                              icon: const Icon(Icons.search),
                              label: const Text('Buscar motos'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => onNavigate(AppPage.simulacao),
                              icon: const Icon(Icons.calculate_outlined),
                              label: const Text('Simular agora'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white70),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchPanel extends StatelessWidget {
  const _SearchPanel({required this.onNavigate});

  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -44),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Card(
              elevation: 10,
              shadowColor: Colors.black.withValues(alpha: 0.12),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 760;
                    final fields = [
                      const Expanded(
                        flex: 2,
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: 'Local de retirada',
                            prefixIcon: Icon(Icons.location_on_outlined),
                            hintText: 'Cidade ou unidade LocaG',
                          ),
                        ),
                      ),
                      const Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: 'Retirada',
                            prefixIcon: Icon(Icons.event_outlined),
                            hintText: 'dd/mm/aaaa',
                          ),
                        ),
                      ),
                      const Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: 'Devolucao',
                            prefixIcon: Icon(Icons.event_available_outlined),
                            hintText: 'dd/mm/aaaa',
                          ),
                        ),
                      ),
                    ];

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final field in fields) ...[
                            field.child,
                            const SizedBox(height: 12),
                          ],
                          ElevatedButton.icon(
                            onPressed: () => onNavigate(AppPage.motos),
                            icon: const Icon(Icons.search),
                            label: const Text('Buscar motos'),
                          ),
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        ...fields.expand(
                          (field) => [field, const SizedBox(width: 12)],
                        ),
                        ElevatedButton.icon(
                          onPressed: () => onNavigate(AppPage.motos),
                          icon: const Icon(Icons.search),
                          label: const Text('Buscar motos'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AvailableMotos extends StatelessWidget {
  const _AvailableMotos({required this.onNavigate});

  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    return _Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 20,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 620,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Motos disponiveis',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Passe pelas opcoes e escolha a moto certa para o seu dia a dia.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () => onNavigate(AppPage.motos),
                child: const Text('Ver frota completa'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 520,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: motos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                return SizedBox(
                  width: 330,
                  child: MotoCard(moto: motos[index], onNavigate: onNavigate),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Advantages extends StatelessWidget {
  const _Advantages();

  @override
  Widget build(BuildContext context) {
    const items = [
      _Advantage(
        Icons.shield_outlined,
        'Seguro incluso',
        'Protecao basica em todas as diarias.',
      ),
      _Advantage(
        Icons.support_agent,
        'Assistencia 24h',
        'Suporte em todo o pais.',
      ),
      _Advantage(
        Icons.location_on_outlined,
        'Retirada rapida',
        'Saia rodando em cerca de 15 minutos.',
      ),
      _Advantage(
        Icons.build_outlined,
        'Frota revisada',
        'Manutencao preventiva em dia.',
      ),
    ];

    return Container(
      width: double.infinity,
      color: AppColors.primarySoft,
      child: _Section(
        vertical: 46,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth > 920
                ? 4
                : constraints.maxWidth > 560
                ? 2
                : 1;
            return GridView.count(
              crossAxisCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: count == 1 ? 3.2 : 1.55,
              children: [
                for (final item in items)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(item.icon, color: AppColors.primary, size: 30),
                          const SizedBox(height: 12),
                          Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.text,
                            style: const TextStyle(color: AppColors.muted),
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
    );
  }
}

class _Plans extends StatelessWidget {
  const _Plans({required this.onNavigate});

  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    const plans = [
      _Plan('Diaria', 'a partir de R\$ 69', [
        'Ideal para o fim de semana',
        'Capacete incluso',
        '200 km por dia',
      ]),
      _Plan('Semanal', '10% de desconto', [
        'Para viagens e freelas',
        'Troca em caso de pane',
        'Km estendida',
      ], featured: true),
      _Plan('Mensal', '25% de desconto', [
        'Perfeito para delivery',
        'Manutencao inclusa',
        'Troca de oleo gratis',
      ]),
    ];

    return _Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Planos que cabem no seu ritmo',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'Quanto mais tempo com a moto, menor o valor da diaria.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;
              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final plan in plans) ...[
                      _PlanCard(plan: plan, onNavigate: onNavigate),
                      if (plan != plans.last) const SizedBox(height: 16),
                    ],
                  ],
                );
              }

              return Flex(
                direction: Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final plan in plans) ...[
                    Expanded(
                      child: _PlanCard(plan: plan, onNavigate: onNavigate),
                    ),
                    if (plan != plans.last) const SizedBox(width: 16),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.onNavigate});

  final _Plan plan;
  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: plan.featured ? AppColors.primary : AppColors.border,
          width: plan.featured ? 1.6 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (plan.featured)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Mais escolhido',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            if (plan.featured) const SizedBox(height: 12),
            Text(
              plan.name,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              plan.price,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 16),
            for (final item in plan.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: plan.featured
                  ? ElevatedButton(
                      onPressed: () => onNavigate(AppPage.simulacao),
                      child: const Text('Simular'),
                    )
                  : OutlinedButton(
                      onPressed: () => onNavigate(AppPage.simulacao),
                      child: const Text('Simular'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Testimonials extends StatelessWidget {
  const _Testimonials();

  @override
  Widget build(BuildContext context) {
    const items = [
      _Testimonial(
        'Rafael M.',
        'Retirei a moto em 10 minutos e usei o mes todo no delivery. Nota 10.',
      ),
      _Testimonial(
        'Juliana P.',
        'Atendimento rapido e moto impecavel. O plano semanal salvou minha viagem.',
      ),
      _Testimonial(
        'Carlos A.',
        'Preco justo e sem burocracia. Ja e a terceira vez que alugo.',
      ),
    ];

    return _Section(
      vertical: 32,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quem ja roda com a Locajá?',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 24),
                for (final item in items) ...[
                  _TestimonialCard(item: item),
                  if (item != items.last) const SizedBox(height: 16),
                ],
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quem ja roda com a Locajá?',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 24),
              Flex(
                direction: Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final item in items) ...[
                    Expanded(child: _TestimonialCard(item: item)),
                    if (item != items.last) const SizedBox(width: 16),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Cta extends StatelessWidget {
  const _Cta({required this.onNavigate});

  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    return _Section(
      vertical: 24,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(34),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              'Pronto para pegar a estrada?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Faca uma simulacao em 3 passos e descubra o valor da sua locacao agora mesmo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.88)),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => onNavigate(AppPage.simulacao),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
              ),
              child: const Text('Simular contratacao'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child, this.vertical = 48});

  final Widget child;
  final double vertical;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: vertical),
          child: child,
        ),
      ),
    );
  }
}

class _Advantage {
  const _Advantage(this.icon, this.title, this.text);
  final IconData icon;
  final String title;
  final String text;
}

class _Plan {
  const _Plan(this.name, this.price, this.items, {this.featured = false});
  final String name;
  final String price;
  final List<String> items;
  final bool featured;
}

class _Testimonial {
  const _Testimonial(this.name, this.text);
  final String name;
  final String text;
}

class _TestimonialCard extends StatelessWidget {
  const _TestimonialCard({required this.item});

  final _Testimonial item;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.star, color: AppColors.accent, size: 18),
                Icon(Icons.star, color: AppColors.accent, size: 18),
                Icon(Icons.star, color: AppColors.accent, size: 18),
                Icon(Icons.star, color: AppColors.accent, size: 18),
                Icon(Icons.star, color: AppColors.accent, size: 18),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '"${item.text}"',
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            Text(
              item.name,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}
