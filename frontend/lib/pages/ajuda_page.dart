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
    resumo:
        'Lista ilustrativa para o fluxo acadêmico de cadastro e locação da LocaJá.',
    sobrelinha: 'PREPARE-SE PARA LOCAR',
    chamada: 'Confira o que é necessário em cada momento.',
    icon: Icons.assignment_outlined,
    itens: [
      _ItemAjuda(
        'Para criar a conta',
        'No cenário fictício, solicitamos nome, CPF, endereço, telefone, e-mail, contato de emergência e fotos da CNH e do rosto para análise do cadastro.',
      ),
      _ItemAjuda(
        'Para solicitar a locação',
        'A demonstração exige conta aprovada, CNH categoria A válida e compatível com a motocicleta escolhida. A disponibilidade exibida é apenas simulada.',
      ),
      _ItemAjuda(
        'Para retirar o veículo',
        'Na jornada simulada, o condutor apresentaria a CNH original, documento de identificação e o código da reserva. Nenhuma locação real é realizada por este projeto.',
      ),
    ],
  ),
  AjudaSecao.cancelamento: _PaginaAjuda(
    titulo: 'Política de cancelamento',
    resumo:
        'Regras fictícias elaboradas exclusivamente para a demonstração acadêmica da LocaJá.',
    sobrelinha: 'INFORMAÇÕES IMPORTANTES',
    chamada: 'Condições que merecem sua atenção.',
    icon: Icons.event_busy_outlined,
    itens: [
      _ItemAjuda(
        'Aviso sobre este protótipo',
        'A LocaJá apresentada neste site é uma empresa fictícia criada para um projeto de faculdade. Estes textos não são oferta comercial, contrato ou aconselhamento jurídico.',
      ),
      _ItemAjuda(
        'Cancelamento antes da retirada',
        'Para a simulação, o cliente pode cancelar pelo painel até 24 horas antes do horário de retirada e recebe estorno integral do valor demonstrativo em até 7 dias úteis.',
      ),
      _ItemAjuda(
        'Cancelamento após a retirada',
        'No exemplo acadêmico, a devolução antecipada encerra a reserva na data de entrega. Eventual crédito do período não utilizado é analisado no atendimento simulado.',
      ),
      _ItemAjuda(
        'Direito de arrependimento',
        'Em contratações fora do estabelecimento, o CDC prevê 7 dias para arrependimento quando aplicável. No projeto, essa regra é exibida como referência educacional e não substitui análise do caso concreto.',
      ),
      _ItemAjuda(
        'Como solicitar',
        'No ambiente demonstrativo, a solicitação é registrada em “Minhas reservas” ou pelo canal fictício atendimento@locaja.demo. O pedido gera apenas uma confirmação de tela.',
      ),
    ],
  ),
  AjudaSecao.termos: _PaginaAjuda(
    titulo: 'Termos de uso',
    resumo:
        'Condições fictícias para apresentar como funcionaria uma locadora digital.',
    sobrelinha: 'USE COM RESPONSABILIDADE',
    chamada: 'Regras claras para uma boa jornada.',
    icon: Icons.gavel_outlined,
    itens: [
      _ItemAjuda(
        'Natureza acadêmica',
        'A LocaJá Mobilidade é uma marca fictícia usada neste projeto de faculdade. Não há frota, cobrança, atendimento comercial ou contrato real associado a esta aplicação.',
      ),
      _ItemAjuda(
        'Conta e documentos',
        'No fluxo demonstrativo, o usuário informa dados corretos e documentos próprios. Uma aprovação fictícia é necessária antes de avançar para a simulação de reserva.',
      ),
      _ItemAjuda(
        'Reserva e uso',
        'A simulação não cria reserva, cobrança ou garantia de disponibilidade. Em uma locação real, a condução dependeria de CNH válida, pagamento confirmado e aceite contratual.',
      ),
      _ItemAjuda(
        'Dados pessoais',
        'No cenário didático, os dados seriam usados somente para cadastro, análise e execução da locação. A referência é a LGPD: finalidade clara, uso do mínimo necessário e acesso do titular às informações.',
      ),
      _ItemAjuda(
        'Conduta e segurança',
        'O exemplo prevê uso responsável da motocicleta, respeito às leis de trânsito, devolução nas condições acordadas e comunicação imediata de qualquer ocorrência.',
      ),
      _ItemAjuda(
        'Atendimento fictício',
        'Para fins de navegação, o projeto utiliza o canal demonstrativo atendimento@locaja.demo, de segunda a sexta, das 9h às 18h. Esse endereço não recebe solicitações reais.',
      ),
    ],
  ),
};
