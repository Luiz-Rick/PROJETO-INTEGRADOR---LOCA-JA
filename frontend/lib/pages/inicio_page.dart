import 'dart:async';

import 'package:flutter/material.dart';

import '../app/locaja_app.dart';
import '../data/documentos.dart' as documentos;
import '../data/motos.dart';
import '../data/reserva_busca.dart';
import '../theme/app_theme.dart';
import '../widgets/site/card_das_motos.dart';
import '../widgets/date_input_formatter.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onNavigate,
    required this.motos,
    required this.onSearch,
  });

  final OnNavegarLocaJa onNavigate;
  final List<Moto> motos;
  final ValueChanged<ReservaBusca> onSearch;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Hero(onNavigate: onNavigate),
        _SearchPanel(onNavigate: onNavigate, onSearch: onSearch),
        _AvailableMotos(onNavigate: onNavigate, motos: motos),
        const _Advantages(),
        _Plans(onNavigate: onNavigate),
        const _Testimonials(),
        const _LocaJaEmNumeros(),
        _Cta(onNavigate: onNavigate),
      ],
    );
  }
}

class _Hero extends StatefulWidget {
  const _Hero({required this.onNavigate});

  final OnNavegarLocaJa onNavigate;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  final _controller = PageController();
  var _currentSlide = 0;
  Timer? _timer;

  static const _slides = [
    _HeroSlide(
      image: 'assets/images/carrossel-moto.jpg',
      badge: 'Frota para todos os trajetos',
      title: 'Alugue sua moto e siga sem parar',
      subtitle:
          'Frota revisada, seguro e capacete inclusos, retirada rápida e assistência 24 horas em todo o Brasil.',
      price: 'Diárias a partir de R\$ 59',
    ),
    _HeroSlide(
      image: 'assets/images/moto-2.jpg',
      badge: 'Aventura',
      title: 'Potência para cidade, estrada e trabalho',
      subtitle: 'Desempenho e conforto para suas aventuras.',
      price: 'Honda CG 160 (modelo 2025) R\$ 79',
    ),
    _HeroSlide(
      image: 'assets/images/image.jpg',
      badge: 'Retirada rápida',
      title: 'Reserve online e saia rodando com facilidade',
      subtitle:
          'Informe onde quer retirar, selecione as datas e encontre a moto ideal em poucos cliques.',
      price: 'Planos diários, semanais e mensais',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_controller.hasClients) return;
      _goToSlide((_currentSlide + 1) % _slides.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goToSlide(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  void _previousSlide() {
    _goToSlide((_currentSlide - 1 + _slides.length) % _slides.length);
  }

  void _nextSlide() {
    _goToSlide((_currentSlide + 1) % _slides.length);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 900;
    return SizedBox(
      height: compact ? 540 : 560,
      width: double.infinity,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity < -120) _nextSlide();
          if (velocity > 120) _previousSlide();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (index) => setState(() => _currentSlide = index),
              itemBuilder: (context, index) {
                return Image.asset(_slides[index].image, fit: BoxFit.cover);
              },
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xF0003D29),
                    Color(0xB8006B3F),
                    Color(0x33003D29),
                  ],
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0x8A003D29), Color(0x00003D29)],
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 34, 20, 84),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final slide = _slides[_currentSlide];

                      return Row(
                        children: [
                          Expanded(
                            flex: compact ? 1 : 11,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 640),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _HeroBadge(label: slide.price),
                                  const SizedBox(height: 16),
                                  Text(
                                    slide.badge.toUpperCase(),
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    slide.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontSize: compact ? 34 : 52,
                                          fontWeight: FontWeight.w900,
                                          height: 1.05,
                                          letterSpacing: 0,
                                        ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    slide.subtitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Colors.white.withValues(
                                            alpha: 0.9,
                                          ),
                                          height: 1.45,
                                        ),
                                  ),
                                  const SizedBox(height: 24),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: () =>
                                            widget.onNavigate(AppPage.motos),
                                        icon: const Icon(Icons.search),
                                        label: const Text('Buscar motos'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () => widget.onNavigate(
                                          AppPage.simulacao,
                                        ),
                                        icon: const Icon(
                                          Icons.calculate_outlined,
                                        ),
                                        label: const Text('Simular agora'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (!compact) ...[
                            const Spacer(),
                            const _HeroBenefitsCard(),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: compact ? 58 : 66,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        _CarouselIconButton(
                          icon: Icons.chevron_left,
                          tooltip: 'Slide anterior',
                          onPressed: _previousSlide,
                        ),
                        const SizedBox(width: 8),
                        _CarouselIconButton(
                          icon: Icons.chevron_right,
                          tooltip: 'Próximo slide',
                          onPressed: _nextSlide,
                        ),
                        const SizedBox(width: 16),
                        for (var index = 0; index < _slides.length; index++)
                          _SlideIndicator(
                            selected: index == _currentSlide,
                            onTap: () => _goToSlide(index),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _HeroBenefitsCard extends StatelessWidget {
  const _HeroBenefitsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sua jornada com a LocaJá',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Mais liberdade para ir e vir, com suporte para você seguir tranquilo.',
            style: TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 18),
          const _BenefitRow(
            icon: Icons.verified_outlined,
            label: 'Motos revisadas antes de cada locação',
          ),
          const SizedBox(height: 14),
          const _BenefitRow(
            icon: Icons.support_agent_outlined,
            label: 'Assistência para acompanhar seu trajeto',
          ),
          const SizedBox(height: 14),
          const _BenefitRow(
            icon: Icons.sports_motorsports_outlined,
            label: 'Capacete incluso na sua experiência',
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: AppColors.primary, size: 21),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _CarouselIconButton extends StatelessWidget {
  const _CarouselIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primaryDark,
        fixedSize: const Size(42, 42),
      ),
    );
  }
}

class _SlideIndicator extends StatelessWidget {
  const _SlideIndicator({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: selected ? 30 : 10,
          height: 10,
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : Colors.white70,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _HeroSlide {
  const _HeroSlide({
    required this.image,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.price,
  });

  final String image;
  final String badge;
  final String title;
  final String subtitle;
  final String price;
}

class _SearchPanel extends StatefulWidget {
  const _SearchPanel({required this.onNavigate, required this.onSearch});

  final OnNavegarLocaJa onNavigate;
  final ValueChanged<ReservaBusca> onSearch;

  @override
  State<_SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<_SearchPanel> {
  static const _cidadesNordeste = [
    'Aracaju - SE',
    'Campina Grande - PB',
    'Caruaru - PE',
    'Fortaleza - CE',
    'Ilhéus - BA',
    'João Pessoa - PB',
    'Maceió - AL',
    'Natal - RN',
    'Olinda - PE',
    'Petrolina - PE',
    'Recife - PE',
    'Salvador - BA',
    'São Luís - MA',
    'Teresina - PI',
  ];

  String? _cidade;
  final _retirada = TextEditingController();
  final _devolucao = TextEditingController();

  @override
  void dispose() {
    _retirada.dispose();
    _devolucao.dispose();
    super.dispose();
  }

  void _buscar() {
    if (_cidade == null ||
        _retirada.text.trim().isEmpty ||
        _devolucao.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe a cidade e as duas datas para continuar.'),
        ),
      );
      return;
    }
    final retirada = documentos.dataBrasileira(_retirada.text);
    final hoje = DateTime.now();
    final inicioHoje = DateTime(hoje.year, hoje.month, hoje.day);
    if (retirada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe uma data de retirada válida.')),
      );
      return;
    }
    if (retirada.isBefore(inicioHoje)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A data de retirada precisa ser hoje ou uma data futura.',
          ),
        ),
      );
      return;
    }
    widget.onSearch(
      ReservaBusca(
        cidade: _cidade!,
        retirada: _retirada.text.trim(),
        devolucao: _devolucao.text.trim(),
      ),
    );
    widget.onNavigate(AppPage.motos);
  }

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -44),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 20),
                child: Card(
                  elevation: 10,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  child: Padding(
                    padding: EdgeInsets.all(compact ? 8 : 18),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final fields = [
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              initialValue: _cidade,
                              isExpanded: true,
                              items: [
                                for (final cidade in _cidadesNordeste)
                                  DropdownMenuItem(
                                    value: cidade,
                                    child: Text(
                                      cidade,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _cidade = value),
                              decoration: InputDecoration(
                                labelText: 'Local de retirada',
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _retirada,
                              keyboardType: TextInputType.number,
                              inputFormatters: [DateInputFormatter()],
                              decoration: InputDecoration(
                                labelText: 'Retirada',
                                prefixIcon: Icon(Icons.event_outlined),
                                hintText: 'dd/mm/aaaa',
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _devolucao,
                              keyboardType: TextInputType.number,
                              inputFormatters: [DateInputFormatter()],
                              decoration: InputDecoration(
                                labelText: 'Devolução',
                                prefixIcon: Icon(
                                  Icons.event_available_outlined,
                                ),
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
                                onPressed: _buscar,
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
                              onPressed: _buscar,
                              icon: const Icon(Icons.search),
                              label: const Text('Buscar motos'),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AvailableMotos extends StatefulWidget {
  const _AvailableMotos({required this.onNavigate, required this.motos});

  final OnNavegarLocaJa onNavigate;
  final List<Moto> motos;

  @override
  State<_AvailableMotos> createState() => _AvailableMotosState();
}

class _AvailableMotosState extends State<_AvailableMotos> {
  final _scrollController = ScrollController();
  var _isAtEnd = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final isAtEnd =
        _scrollController.offset >=
        _scrollController.position.maxScrollExtent - 8;
    if (isAtEnd != _isAtEnd) {
      setState(() => _isAtEnd = isAtEnd);
    }
  }

  void _scrollBy(double amount) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final target = (_scrollController.offset + amount).clamp(
      0.0,
      position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final motosDisponiveis = widget.motos
        .where((moto) => moto.disponivelParaAluguel)
        .take(6)
        .toList();

    return _Section(
      vertical: 28,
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
                      'Motos disponíveis',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Passe pelas opções e escolha a moto certa para o seu dia a dia.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Stack(
            children: [
              SizedBox(
                height: 520,
                child: ListView.separated(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  primary: false,
                  itemCount: motosDisponiveis.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: 330,
                      child: MotoCard(
                        moto: motosDisponiveis[index],
                        onNavigate: widget.onNavigate,
                      ),
                    );
                  },
                ),
              ),
              if (motosDisponiveis.length > 1) ...[
                Positioned(
                  left: 8,
                  top: 220,
                  child: _CarouselArrow(
                    icon: Icons.arrow_back,
                    tooltip: 'Ver moto anterior',
                    onPressed:
                        _scrollController.hasClients &&
                            _scrollController.offset > 8
                        ? () => _scrollBy(-346)
                        : null,
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 220,
                  child: _CarouselArrow(
                    icon: Icons.arrow_forward,
                    tooltip: 'Ver próxima moto',
                    onPressed: _scrollController.hasClients && !_isAtEnd
                        ? () => _scrollBy(346)
                        : null,
                  ),
                ),
              ],
            ],
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _isAtEnd
                ? Padding(
                    key: const ValueKey('complete-fleet-cta'),
                    padding: const EdgeInsets.only(top: 20),
                    child: Center(
                      child: OutlinedButton.icon(
                        onPressed: () => widget.onNavigate(AppPage.motos),
                        icon: const Icon(Icons.grid_view),
                        label: const Text('Quer ver a frota completa?'),
                      ),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('hidden-fleet-cta')),
          ),
        ],
      ),
    );
  }
}

class _CarouselArrow extends StatelessWidget {
  const _CarouselArrow({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, color: AppColors.primary),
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
        'Proteção básica em todas as diárias.',
      ),
      _Advantage(
        Icons.support_agent,
        'Assistência 24h',
        'Suporte em todo o país.',
      ),
      _Advantage(
        Icons.location_on_outlined,
        'Retirada rápida',
        'Saia rodando em cerca de 15 minutos.',
      ),
      _Advantage(
        Icons.build_outlined,
        'Frota revisada',
        'Manutenção preventiva em dia.',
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

  final OnNavegarLocaJa onNavigate;

  @override
  Widget build(BuildContext context) {
    const plans = [
      _Plan('Diária', 'a partir de R\$ 59', [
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
        'Manutenção inclusa',
        'Troca de óleo grátis',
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
            'Quanto mais tempo com a moto, menor o valor da diária.',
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
  final OnNavegarLocaJa onNavigate;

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
        'Retirei a moto em 10 minutos e usei o mês todo no delivery. Nota 10.',
      ),
      _Testimonial(
        'Juliana P.',
        'Atendimento rápido e moto impecável. O plano semanal salvou minha viagem.',
      ),
      _Testimonial(
        'Carlos A.',
        'Preço justo e sem burocracia. Já é a terceira vez que alugo.',
      ),
      _Testimonial(
        'Mariana S.',
        'Precisava de uma moto para a faculdade e encontrei um plano que coube na minha rotina.',
      ),
      _Testimonial(
        'Diego R.',
        'A reserva foi simples e a equipe explicou cada etapa antes da retirada.',
      ),
      _Testimonial(
        'Bianca L.',
        'Usei no fim de semana para conhecer o litoral e tive uma experiência ótima.',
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
                  'Quem já roda com a LocaJá?',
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
                'Quem já roda com a LocaJá?',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: (constraints.maxWidth - 32) / 3,
                      child: _TestimonialCard(item: item),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LocaJaEmNumeros extends StatelessWidget {
  const _LocaJaEmNumeros();

  @override
  Widget build(BuildContext context) {
    return _Section(
      vertical: 20,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          borderRadius: BorderRadius.circular(16),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compacto = constraints.maxWidth < 760;
            final apresentacao = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: compacto
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  'A LocaJá conecta João Pessoa a novos caminhos.',
                  textAlign: compacto ? TextAlign.center : TextAlign.start,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Com sede em João Pessoa/PB, oferecemos uma experiência de locação de motos simples, digital e responsável para quem precisa se mover pela cidade e pelo litoral.',
                  textAlign: compacto ? TextAlign.center : TextAlign.start,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  alignment: compacto
                      ? WrapAlignment.center
                      : WrapAlignment.start,
                  spacing: 14,
                  runSpacing: 10,
                  children: const [
                    _InfoLocaJa(
                      icon: Icons.location_on_outlined,
                      texto: 'Sede em João Pessoa/PB',
                    ),
                    _InfoLocaJa(
                      icon: Icons.two_wheeler_outlined,
                      texto: 'Frota para trabalho e lazer',
                    ),
                    _InfoLocaJa(
                      icon: Icons.route_outlined,
                      texto: 'Cidade e litoral ao seu alcance',
                    ),
                  ],
                ),
              ],
            );

            const indicadores = [
              _IndicadorLocaJa('18', 'motos na frota'),
              _IndicadorLocaJa('4,9', 'avaliação dos clientes'),
              _IndicadorLocaJa('24h', 'suporte todos os dias'),
            ];

            final numeros = Wrap(
              alignment: compacto ? WrapAlignment.center : WrapAlignment.start,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final item in indicadores)
                  _IndicadorLocaJaCard(item: item),
              ],
            );

            if (compacto) {
              return Column(
                children: [apresentacao, const SizedBox(height: 24), numeros],
              );
            }

            return Row(
              children: [
                Expanded(flex: 5, child: apresentacao),
                const SizedBox(width: 28),
                Expanded(flex: 4, child: numeros),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _IndicadorLocaJa {
  const _IndicadorLocaJa(this.valor, this.descricao);

  final String valor;
  final String descricao;
}

class _InfoLocaJa extends StatelessWidget {
  const _InfoLocaJa({required this.icon, required this.texto});

  final IconData icon;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.accent, size: 17),
        const SizedBox(width: 6),
        Text(
          texto,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.82),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _IndicadorLocaJaCard extends StatelessWidget {
  const _IndicadorLocaJaCard({required this.item});

  final _IndicadorLocaJa item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.valor,
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.descricao,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.76),
              fontSize: 11,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _Cta extends StatelessWidget {
  const _Cta({required this.onNavigate});

  final OnNavegarLocaJa onNavigate;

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
              'Faça uma simulação em 3 passos e descubra o valor da sua locação agora mesmo.',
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
              child: const Text('Simular contratação'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child, this.vertical = 32});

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
