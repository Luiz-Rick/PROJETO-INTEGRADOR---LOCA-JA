import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class AssistantPanel extends StatefulWidget {
  const AssistantPanel({super.key});

  @override
  State<AssistantPanel> createState() => _AssistantPanelState();
}

class _AssistantPanelState extends State<AssistantPanel> {
  final _controller = TextEditingController();
  final _messages = <_Message>[
    const _Message(
      author: _Author.ai,
      text:
          'Olá! Sou a LocaAI, assistente virtual da LocaJá. Posso indicar a moto ideal e tirar dúvidas sobre a locação.',
    ),
  ];
  var _open = false;
  var _typing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send(String value) {
    final question = value.trim();
    if (question.isEmpty) return;

    setState(() {
      _messages.add(_Message(author: _Author.user, text: question));
      _controller.clear();
      _typing = true;
    });

    Future<void>.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() {
        _messages.add(_Message(author: _Author.ai, text: _answer(question)));
        _typing = false;
      });
    });
  }

  String _answer(String question) {
    final text = question.toLowerCase();
    if (text.contains('econom') ||
        text.contains('barat') ||
        text.contains('consumo')) {
      return 'A Honda Biz 125 é a mais econômica: cerca de 45 km/l e diária de R\$ 69.';
    }
    if (text.contains('seguro') || text.contains('sinistro')) {
      return 'Todas as diárias incluem seguro básico. Na simulação, você pode adicionar Proteção Total por R\$ 19/dia.';
    }
    if (text.contains('document') ||
        text.contains('cnh') ||
        text.contains('cpf')) {
      return 'Você precisa de CNH categoria A, documento com foto, CPF e cartão de crédito no nome do condutor.';
    }
    if (text.contains('mes') ||
        text.contains('mensal') ||
        text.contains('plano')) {
      return 'Sim. Há planos diário, semanal com 10% de desconto e mensal com 25% de desconto.';
    }
    return 'Posso ajudar com preços, planos, seguro, documentos e escolha da moto ideal. Este assistente é demonstrativo.';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 520;

    return Positioned(
      right: compact ? 12 : 22,
      bottom: compact ? 12 : 22,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _open
                  ? _ChatWindow(
                      key: const ValueKey('chat'),
                      messages: _messages,
                      typing: _typing,
                      controller: _controller,
                      onClose: () => setState(() => _open = false),
                      onSend: _send,
                    )
                  : const SizedBox.shrink(key: ValueKey('empty')),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => setState(() => _open = !_open),
              icon: Icon(_open ? Icons.close : Icons.chat_bubble_outline),
              label: Text(
                _open
                    ? 'Fechar'
                    : compact
                    ? 'IA'
                    : 'Fale com a IA',
              ),
              style: ElevatedButton.styleFrom(
                shadowColor: Colors.black26,
                elevation: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatWindow extends StatelessWidget {
  const _ChatWindow({
    super.key,
    required this.messages,
    required this.typing,
    required this.controller,
    required this.onClose,
    required this.onSend,
  });

  final List<_Message> messages;
  final bool typing;
  final TextEditingController controller;
  final VoidCallback onClose;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final panelWidth = width < 420 ? width - 24 : 360.0;
    final panelHeight = width < 420 ? 400.0 : 480.0;
    const suggestions = [
      'Qual moto é mais econômica?',
      'Como funciona o seguro?',
      'Quais documentos preciso?',
      'Posso alugar por mês?',
    ];

    return Material(
      elevation: 14,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: panelWidth,
        height: panelHeight,
        child: Column(
          children: [
            Container(
              color: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.smart_toy_outlined, color: Colors.white),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'LocaAI - Assistente Locaja',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar assistente',
                    onPressed: onClose,
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  for (final message in messages) _Bubble(message: message),
                  if (typing)
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: _TypingBubble(),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final suggestion in suggestions)
                        ActionChip(
                          label: Text(suggestion),
                          onPressed: () => onSend(suggestion),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          decoration: const InputDecoration(
                            hintText: 'Escreva sua dúvida...',
                            prefixIcon: Icon(Icons.auto_awesome),
                          ),
                          onSubmitted: onSend,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Enviar',
                        onPressed: () => onSend(controller.text),
                        icon: const Icon(Icons.send_outlined),
                      ),
                    ],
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

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final _Message message;

  @override
  Widget build(BuildContext context) {
    final user = message.author == _Author.user;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 285),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: user ? AppColors.primary : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          message.text,
          style: TextStyle(color: user ? Colors.white : AppColors.ink),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'digitando...',
        style: TextStyle(color: AppColors.muted),
      ),
    );
  }
}

enum _Author { ai, user }

class _Message {
  const _Message({required this.author, required this.text});
  final _Author author;
  final String text;
}
