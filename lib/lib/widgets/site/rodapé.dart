import 'package:flutter/material.dart';

import '../../app/locaja_app.dart';
import '../../theme/app_theme.dart';

class Footer extends StatelessWidget {
  const Footer({super.key, required this.onNavigate});

  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 64),
      color: AppColors.primarySoft,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 38, 20, 92),
            child: Wrap(
              spacing: 48,
              runSpacing: 28,
              alignment: WrapAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 280,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.two_wheeler,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Locajá',  /// aqui precisa ser alterado para a logo da Locaja///
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Locacao de motos por diaria, semana ou mes. Retirada rapida, seguro incluso e assistencia 24 horas.',
                        style: TextStyle(color: AppColors.muted, height: 1.45),
                      ),
                    ],
                  ),
                ),
                _FooterColumn(
                  title: 'Navegacao',
                  items: [
                    _FooterAction(
                      'Nossas motos',
                      () => onNavigate(AppPage.motos),
                    ),
                    _FooterAction(
                      'Simular contratacao',
                      () => onNavigate(AppPage.simulacao),
                    ),
                    _FooterAction(
                      'Entrar na conta',
                      () => onNavigate(AppPage.entrar),
                    ),
                  ],
                ),
                const _FooterColumn(
                  title: 'Ajuda',
                  items: [
                    _FooterLabel('Perguntas frequentes'),
                    _FooterLabel('Documentos necessarios'),
                    _FooterLabel('Politica de cancelamento'),
                    _FooterLabel('Termos de uso'),
                  ],
                ),
                const _FooterColumn(
                  title: 'Contato',
                  items: [
                    _FooterLabel('0800 000 0000'),
                    _FooterLabel('contato@locaja.com.br'),
                    _FooterLabel('Unidades em todo o Brasil'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterAction {
  const _FooterAction(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;
}

class _FooterLabel {
  const _FooterLabel(this.label);
  final String label;
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.items});

  final String title;
  final List<Object> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: item is _FooterAction
                  ? InkWell(
                      onTap: item.onTap,
                      child: Text(
                        item.label,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    )
                  : Text(
                      (item as _FooterLabel).label,
                      style: const TextStyle(color: AppColors.muted),
                    ),
            ),
        ],
      ),
    );
  }
}
