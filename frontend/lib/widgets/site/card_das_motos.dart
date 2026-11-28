import 'package:flutter/material.dart';

import '../../app/locaja_app.dart';
import '../../data/motos.dart';
import '../../theme/app_theme.dart';
import '../moto_galeria.dart';

class MotoCard extends StatelessWidget {
  const MotoCard({super.key, required this.moto, required this.onNavigate});

  final Moto moto;
  final OnNavegarLocaJa onNavigate;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onNavigate(AppPage.motos, moto.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: MotoGaleria(moto: moto),
                ),
                if (moto.destaque != null)
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        moto.destaque!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                if (moto.quantidadeDisponivel != null)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: moto.quantidadeDisponivel! > 0
                            ? const Color(0xFF087A4C)
                            : const Color(0xFF8E2A2A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${moto.quantidadeDisponivel} disponível(is)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    moto.categoria.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    moto.nome,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (moto.quantidadeDisponivel != null) ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 16,
                          color: moto.quantidadeDisponivel! > 0
                              ? AppColors.primary
                              : Colors.red.shade700,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${moto.quantidadeDisponivel} unidade(s) disponível(is)',
                          style: TextStyle(
                            color: moto.quantidadeDisponivel! > 0
                                ? AppColors.primary
                                : Colors.red.shade700,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _Spec(icon: Icons.speed, text: moto.cilindrada),
                      _Spec(icon: Icons.settings, text: moto.cambio),
                      _Spec(icon: Icons.local_gas_station, text: moto.consumo),
                      const _Spec(
                        icon: Icons.shield_outlined,
                        text: 'Capacete incluso',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (moto.disponivelParaAluguel) ...[
                          Text(
                            moto.quantidadeDisponivel == null
                                ? 'Aluguel a partir de'
                                : '${moto.quantidadeDisponivel} de ${moto.quantidadeTotal ?? 0} unidade(s) disponível(is)',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${formatarPreco(moto.precoDia)}/dia',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => onNavigate(AppPage.simulacao, moto.id),
                    child: const Text('Alugar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Spec extends StatelessWidget {
  const _Spec({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 136,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: AppColors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
