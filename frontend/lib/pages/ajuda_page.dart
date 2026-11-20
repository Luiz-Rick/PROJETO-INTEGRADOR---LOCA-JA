import 'package:flutter/material.dart';

enum AjudaSecao { perguntas, documentos, cancelamento, termos }

class AjudaPage extends StatelessWidget {
  const AjudaPage({super.key, required this.secao});

  final AjudaSecao secao;

  @override
  Widget build(BuildContext context) {
    final titulo = switch (secao) {
      AjudaSecao.perguntas => 'Perguntas frequentes',
      AjudaSecao.documentos => 'Documentos necessários',
      AjudaSecao.cancelamento => 'Política de cancelamento',
      AjudaSecao.termos => 'Termos de uso',
    };
    final conteudo = switch (secao) {
      AjudaSecao.perguntas => const [
        (
          'Como criar uma conta?',
          'Preencha o cadastro com seus dados, endereço, CNH e contatos de emergência. Envie as fotos solicitadas para análise.',
        ),
        (
          'Quando posso entrar?',
          'Após o cadastro, sua conta fica pendente de análise. A equipe informa o resultado pelo canal configurado no serviço.',
        ),
        (
          'Quais documentos preciso enviar?',
          'Informe os dados de identificação e da CNH e envie as imagens solicitadas no cadastro. Veja a seção Documentos necessários para cada etapa.',
        ),
        (
          'A simulação reserva uma moto?',
          'Não necessariamente. A disponibilidade e o valor devem ser confirmados na etapa de reserva do sistema.',
        ),
        (
          'Como faço uma reserva?',
          'Com a conta aprovada, confira a moto, o período e o valor oferecido. A reserva depende de uma unidade disponível e CNH compatível e válida até a devolução prevista.',
        ),
        (
          'Como funciona a assinatura?',
          'O contrato apresenta os dados da locação para conferência e aceite. A selfie é analisada pela equipe; ela não representa aprovação automática.',
        ),
        (
          'Como acompanho o pagamento?',
          'Consulte o estado do pagamento em sua conta. Um registro pendente não equivale a pagamento confirmado; a confirmação depende de evento verificável.',
        ),
        (
          'Quando retiro e devolvo a moto?',
          'A retirada depende da reserva, das verificações exigidas e do pagamento confirmado. A devolução segue os registros e condições do contrato.',
        ),
        (
          'Como posso cancelar?',
          'Use o recurso de cancelamento da reserva quando disponível e procure o canal oficial de atendimento indicado no contrato. As condições legais e comerciais devem ser conferidas antes de contratar.',
        ),
        (
          'Como pedir ajuda?',
          'Use o canal de atendimento informado no contrato ou na comunicação oficial da locadora.',
        ),
      ],
      AjudaSecao.documentos => const [
        (
          'Para criar a conta',
          'Dados pessoais, endereço, telefone, e-mail, documento de identidade, número, categoria e validade da CNH, contato de emergência e fotos da frente e verso da CNH e do rosto.',
        ),
        (
          'Para solicitar a locação',
          'Conta aprovada e CNH válida e compatível com a condução de motocicletas. Confira os dados do condutor, a disponibilidade e o contrato.',
        ),
        (
          'Para retirar o veículo',
          'Apresente os documentos originais para conferência e cumpra as condições confirmadas na reserva e no contrato. O pagamento deve estar confirmado.',
        ),
      ],
      AjudaSecao.cancelamento => const [
        (
          'Minuta em revisão jurídica',
          'As regras comerciais de cancelamento, reembolso e eventuais encargos estão pendentes de confirmação pela locadora. Consulte o contrato aplicável antes de confirmar a reserva.',
        ),
        (
          'Contratação pela internet',
          'Quando cabível, o direito de arrependimento segue o artigo 49 do Código de Defesa do Consumidor. A aplicação em cada etapa da locação deve ser avaliada juridicamente.',
        ),
        (
          'Solicitação',
          'O canal de atendimento e o procedimento completo ainda dependem de confirmação. Não há prazo de estorno ou multa automática definido nesta página.',
        ),
      ],
      AjudaSecao.termos => const [
        (
          'Minuta em revisão jurídica',
          'A identificação da locadora, os canais de atendimento e as regras comerciais finais estão pendentes de confirmação. Este resumo não substitui o contrato de locação.',
        ),
        (
          'Conta e documentos',
          'O usuário deve fornecer dados corretos e documentos próprios. A equipe analisa o cadastro antes de liberar operações que dependem de aprovação.',
        ),
        (
          'Reserva e uso',
          'A simulação não garante disponibilidade. O uso da moto depende das condições acordadas no contrato, da assinatura exigida e do pagamento confirmado.',
        ),
        (
          'Dados pessoais',
          'Documentos e imagens são usados para análise cadastral e execução da locação, com acesso restrito. As informações completas de privacidade dependem de aprovação e publicação.',
        ),
      ],
    };
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 16),
                for (final (pergunta, resposta) in conteudo)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pergunta,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(resposta),
                        ],
                      ),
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
