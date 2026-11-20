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
            padding: const EdgeInsets.fromLTRB(20, 38, 20, 42),
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 700;
                    return Wrap(
                      spacing: 48,
                      runSpacing: 28,
                      alignment: compact
                          ? WrapAlignment.center
                          : WrapAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 280,
                          child: Column(
                            crossAxisAlignment: compact
                                ? CrossAxisAlignment.center
                                : CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: compact
                                    ? MainAxisAlignment.center
                                    : MainAxisAlignment.start,
                                children: [
                                  Image.asset(
                                    'assets/images/locaja-logo.png',
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.contain,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Consulte as motos disponíveis, simule um período de uso e confira as condições antes de reservar.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.muted,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _FooterColumn(
                          title: 'Navegação',
                          items: [
                            _FooterAction(
                              'Nossas motos',
                              () => onNavigate(AppPage.motos),
                            ),
                            _FooterAction(
                              'Simular contratação',
                              () => onNavigate(AppPage.simulacao),
                            ),
                            _FooterAction(
                              'Entrar na conta',
                              () => onNavigate(AppPage.entrar),
                            ),
                          ],
                        ),
                        _FooterColumn(
                          title: 'Ajuda',
                          items: [
                            _FooterAction(
                              'Perguntas frequentes',
                              () => onNavigate(AppPage.ajudaPerguntas),
                            ),
                            _FooterAction(
                              'Documentos necessários',
                              () => onNavigate(AppPage.ajudaDocumentos),
                            ),
                            _FooterAction(
                              'Política de cancelamento',
                              () => onNavigate(AppPage.ajudaCancelamento),
                            ),
                            _FooterAction(
                              'Termos de uso',
                              () => onNavigate(AppPage.ajudaTermos),
                            ),
                          ],
                        ),
                        const _FooterColumn(
                          title: 'Contato',
                          items: [
                            _FooterLabel(
                              'Canais oficiais: consulte seu contrato',
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 34),
                const Divider(color: AppColors.border),
                const SizedBox(height: 18),
                Text(
                  '© ${DateTime.now().year} LocaJá Motos. Todos os direitos reservados.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: item is _FooterAction
                  ? InkWell(
                      onTap: item.onTap,
                      child: Text(
                        item.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    )
                  : Text(
                      (item as _FooterLabel).label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.muted),
                    ),
            ),
        ],
      ),
    );
  }
}
