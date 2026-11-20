import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum AjudaSecao { perguntas, documentos, cancelamento, termos }

class AjudaPage extends StatelessWidget {
  const AjudaPage({super.key, required this.secao});

  final AjudaSecao secao;

  @override
  Widget build(BuildContext context) {
    final pagina = _paginaAjuda[secao]!;

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 36, 24, 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AjudaHero(pagina: pagina),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Icon(pagina.icon, color: AppColors.primary, size: 20),
                    const SizedBox(width: 9),
                    Text(
                      pagina.sobrelinha,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  pagina.chamada,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final duasColunas = constraints.maxWidth >= 720;
                    final largura = duasColunas
                        ? (constraints.maxWidth - 18) / 2
                        : constraints.maxWidth;

                    return Wrap(
                      spacing: 18,
                      runSpacing: 18,
                      children: [
                        for (
                          var indice = 0;
                          indice < pagina.itens.length;
                          indice++
                        )
                          SizedBox(
                            width: largura,
                            child: _AjudaCard(
                              item: pagina.itens[indice],
                              numero: indice + 1,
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
      ),
    );
  }
}

class _AjudaHero extends StatelessWidget {
  const _AjudaHero({required this.pagina});

  final _PaginaAjuda pagina;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26003D29),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compacto = constraints.maxWidth < 540;
          final texto = Column(
            crossAxisAlignment: compacto
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Text(
                'CENTRAL LOCA JÁ',
                textAlign: compacto ? TextAlign.center : TextAlign.start,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                pagina.titulo,
                textAlign: compacto ? TextAlign.center : TextAlign.start,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                pagina.resumo,
                textAlign: compacto ? TextAlign.center : TextAlign.start,
                style: const TextStyle(color: Colors.white70, height: 1.45),
              ),
            ],
          );

          if (compacto) {
            return Column(
              children: [
                _HeroIcon(icon: pagina.icon),
                const SizedBox(height: 18),
                texto,
              ],
            );
          }

          return Row(
            children: [
              _HeroIcon(icon: pagina.icon),
              const SizedBox(width: 24),
              Expanded(child: texto),
            ],
          );
        },
      ),
    );
  }
}

class _HeroIcon extends StatelessWidget {
  const _HeroIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24),
      ),
      child: Icon(icon, color: AppColors.accent, size: 30),
    );
  }
}

class _AjudaCard extends StatelessWidget {
  const _AjudaCard({required this.item, required this.numero});

  final _ItemAjuda item;
  final int numero;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Text(
                numero.toString().padLeft(2, '0'),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.titulo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.descricao,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 14,
                      height: 1.45,
                    ),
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

class _PaginaAjuda {
  const _PaginaAjuda({
    required this.titulo,
    required this.resumo,
    required this.sobrelinha,
    required this.chamada,
    required this.icon,
    required this.itens,
  });

  final String titulo;
  final String resumo;
  final String sobrelinha;
  final String chamada;
  final IconData icon;
  final List<_ItemAjuda> itens;
}

class _ItemAjuda {
  const _ItemAjuda(this.titulo, this.descricao);

  final String titulo;
  final String descricao;
}

const _paginaAjuda = <AjudaSecao, _PaginaAjuda>{
  AjudaSecao.perguntas: _PaginaAjuda(
    titulo: 'Perguntas frequentes',
    resumo: 'Encontre orientações rápidas para cada etapa da sua locação.',
    sobrelinha: 'TIRE SUAS DÚVIDAS',
    chamada: 'Tudo o que você precisa saber antes de pilotar.',
    icon: Icons.forum_outlined,
    itens: [
      _ItemAjuda(
        'Como criar uma conta?',
        'Preencha o cadastro com seus dados, endereço, CNH e contatos de emergência. Envie as fotos solicitadas para análise.',
      ),
      _ItemAjuda(
        'Quando posso entrar?',
        'Após o cadastro, sua conta fica pendente de análise. A equipe informa o resultado pelo canal configurado no serviço.',
      ),
      _ItemAjuda(
        'Quais documentos preciso enviar?',
        'Informe os dados de identificação e da CNH e envie as imagens solicitadas no cadastro. Veja a seção Documentos necessários para cada etapa.',
      ),
      _ItemAjuda(
        'A simulação reserva uma moto?',
        'Não necessariamente. A disponibilidade e o valor devem ser confirmados na etapa de reserva do sistema.',
      ),
      _ItemAjuda(
        'Como faço uma reserva?',
        'Com a conta aprovada, confira a moto, o período e o valor oferecido. A reserva depende de uma unidade disponível e CNH compatível e válida até a devolução prevista.',
      ),
      _ItemAjuda(
        'Como funciona a assinatura?',
        'O contrato apresenta os dados da locação para conferência e aceite. A selfie é analisada pela equipe; ela não representa aprovação automática.',
      ),
      _ItemAjuda(
        'Como acompanho o pagamento?',
        'Consulte o estado do pagamento em sua conta. Um registro pendente não equivale a pagamento confirmado; a confirmação depende de evento verificável.',
      ),
      _ItemAjuda(
        'Quando retiro e devolvo a moto?',
        'A retirada depende da reserva, das verificações exigidas e do pagamento confirmado. A devolução segue os registros e condições do contrato.',
      ),
      _ItemAjuda(
        'Como posso cancelar?',
        'Use o recurso de cancelamento da reserva quando disponível e procure o canal oficial de atendimento indicado no contrato. As condições legais e comerciais devem ser conferidas antes de contratar.',
      ),
      _ItemAjuda(
        'Como pedir ajuda?',
        'Use o canal de atendimento informado no contrato ou na comunicação oficial da locadora.',
      ),
    ],
  ),
  AjudaSecao.documentos: _PaginaAjuda(
    titulo: 'Documentos necessários',
    resumo: 'Deixe tudo preparado para avançar com segurança e agilidade.',
    sobrelinha: 'PREPARE-SE PARA LOCAR',
    chamada: 'Confira o que é necessário em cada momento.',
    icon: Icons.assignment_outlined,
    itens: [
      _ItemAjuda(
        'Para criar a conta',
        'Dados pessoais, endereço, telefone, e-mail, documento de identidade, número, categoria e validade da CNH, contato de emergência e fotos da frente e verso da CNH e do rosto.',
      ),
      _ItemAjuda(
        'Para solicitar a locação',
        'Conta aprovada e CNH válida e compatível com a condução de motocicletas. Confira os dados do condutor, a disponibilidade e o contrato.',
      ),
      _ItemAjuda(
        'Para retirar o veículo',
        'Apresente os documentos originais para conferência e cumpra as condições confirmadas na reserva e no contrato. O pagamento deve estar confirmado.',
      ),
    ],
  ),
  AjudaSecao.cancelamento: _PaginaAjuda(
    titulo: 'Política de cancelamento',
    resumo: 'Leia as informações disponíveis antes de confirmar sua reserva.',
    sobrelinha: 'INFORMAÇÕES IMPORTANTES',
    chamada: 'Condições que merecem sua atenção.',
    icon: Icons.event_busy_outlined,
    itens: [
      _ItemAjuda(
        'Minuta em revisão jurídica',
        'As regras comerciais de cancelamento, reembolso e eventuais encargos estão pendentes de confirmação pela locadora. Consulte o contrato aplicável antes de confirmar a reserva.',
      ),
      _ItemAjuda(
        'Contratação pela internet',
        'Quando cabível, o direito de arrependimento segue o artigo 49 do Código de Defesa do Consumidor. A aplicação em cada etapa da locação deve ser avaliada juridicamente.',
      ),
      _ItemAjuda(
        'Solicitação',
        'O canal de atendimento e o procedimento completo ainda dependem de confirmação. Não há prazo de estorno ou multa automática definido nesta página.',
      ),
    ],
  ),
  AjudaSecao.termos: _PaginaAjuda(
    titulo: 'Termos de uso',
    resumo: 'Conheça os pontos essenciais para uma locação transparente.',
    sobrelinha: 'USE COM RESPONSABILIDADE',
    chamada: 'Regras claras para uma boa jornada.',
    icon: Icons.gavel_outlined,
    itens: [
      _ItemAjuda(
        'Minuta em revisão jurídica',
        'A identificação da locadora, os canais de atendimento e as regras comerciais finais estão pendentes de confirmação. Este resumo não substitui o contrato de locação.',
      ),
      _ItemAjuda(
        'Conta e documentos',
        'O usuário deve fornecer dados corretos e documentos próprios. A equipe analisa o cadastro antes de liberar operações que dependem de aprovação.',
      ),
      _ItemAjuda(
        'Reserva e uso',
        'A simulação não garante disponibilidade. O uso da moto depende das condições acordadas no contrato, da assinatura exigida e do pagamento confirmado.',
      ),
      _ItemAjuda(
        'Dados pessoais',
        'Documentos e imagens são usados para análise cadastral e execução da locação, com acesso restrito. As informações completas de privacidade dependem de aprovação e publicação.',
      ),
    ],
  ),
};
