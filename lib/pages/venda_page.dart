import 'package:flutter/material.dart';

import '../data/motos.dart';
import '../theme/app_theme.dart';

class VendaPage extends StatelessWidget {
  const VendaPage({super.key, required this.motos});

  final List<Moto> motos;

  @override
  Widget build(BuildContext context) {
    final disponiveis = motos
        .where((moto) => moto.disponivelParaVenda)
        .toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 44, 20, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Motos disponiveis para venda',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Confira os modelos anunciados pela equipe LocaJa.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              if (disponiveis.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Ainda nao ha motos anunciadas para venda. Volte em breve.',
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final count = constraints.maxWidth > 900
                        ? 3
                        : constraints.maxWidth > 580
                        ? 2
                        : 1;
                    return GridView.builder(
                      itemCount: disponiveis.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: count,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.9,
                      ),
                      itemBuilder: (context, index) {
                        final moto = disponiveis[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: Image.asset(
                                    moto.imagem,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const ColoredBox(
                                      color: AppColors.primarySoft,
                                      child: Center(
                                        child: Icon(
                                          Icons.two_wheeler,
                                          size: 72,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      moto.categoria.toUpperCase(),
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      moto.nome,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      moto.precoVenda == null
                                          ? 'Consulte o preco'
                                          : formatarPreco(moto.precoVenda!),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _mostrarContato(context),
                                        icon: const Icon(Icons.chat_outlined),
                                        label: const Text('Tenho interesse'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              const SizedBox(height: 12),
              const Text(
                'O contato e a reserva de compra serao conectados ao backend futuramente.',
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarContato(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('O contato para compra sera ativado com a integracao do backend.'),
      ),
    );
  }
}
