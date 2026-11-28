import 'package:flutter/material.dart';

import '../../data/ia_api.dart';
import '../../theme/app_theme.dart';

class AssistantPanel extends StatefulWidget {
  const AssistantPanel({super.key, this.api});

  final IaApi? api;

  @override
  State<AssistantPanel> createState() => AssistantPanelState();
}

class AssistantPanelState extends State<AssistantPanel> {
  final _controller = TextEditingController();
  final _messages = <_Message>[
    const _Message(
      author: _Author.ai,
      text: 'Olá! Posso ajudar com motos, preços, planos e documentos.',
    ),
  ];
  var _open = false;
  var _typing = false;
  Offset? _mobileLauncherPosition;

  /// Abre o atendimento a partir de qualquer área do aplicativo.
  void open() {
    if (mounted) setState(() => _open = true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(String value) async {
    final question = value.trim();
    if (question.isEmpty) return;

    setState(() {
      _messages.add(_Message(author: _Author.user, text: question));
      _controller.clear();
      _typing = true;
    });

    try {
      final answer = await (widget.api ?? iaApi).perguntar(question);
      if (!mounted) return;
      setState(() {
        _messages.add(_Message(author: _Author.ai, text: answer));
        _typing = false;
      });
    } on IaApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _messages.add(_Message(author: _Author.ai, text: error.message));
        _typing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final compact = width < 520;

    final insets = MediaQuery.viewInsetsOf(context);
    if (compact && !_open) {
      final launcherSize = 56.0;
      final position =
          _mobileLauncherPosition ??
          Offset(
            size.width - launcherSize - 16,
            size.height - launcherSize - 24,
          );
      final left = position.dx
          .clamp(8.0, size.width - launcherSize - 8)
          .toDouble();
      final top = position.dy
          .clamp(8.0, size.height - launcherSize - 8)
          .toDouble();
      return Positioned(
        left: left,
        top: top,
        child: GestureDetector(
          onTap: () => setState(() => _open = true),
          onPanUpdate: (details) {
            final current = _mobileLauncherPosition ?? Offset(left, top);
            setState(() {
              _mobileLauncherPosition = Offset(
                (current.dx + details.delta.dx)
                    .clamp(8.0, size.width - launcherSize - 8)
                    .toDouble(),
                (current.dy + details.delta.dy)
                    .clamp(8.0, size.height - launcherSize - 8)
                    .toDouble(),
              );
            });
          },
          child: FloatingActionButton(
            heroTag: 'loca-ai-open',
            tooltip: 'Abrir LocaAI — arraste para mover',
            onPressed: () => setState(() => _open = true),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 8,
            child: const Icon(Icons.smart_toy_outlined),
          ),
        ),
      );
    }
    return Positioned(
      left: compact ? 8 : null,
      right: compact ? 8 : 22,
      bottom: compact ? insets.bottom + 8 : 22,
      child: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _open
              ? _ChatWindow(
                  key: const ValueKey('chat'),
                  messages: _messages,
                  typing: _typing,
                  controller: _controller,
                  compact: compact,
                  onClose: () => setState(() => _open = false),
                  onSend: _send,
                )
              : ElevatedButton.icon(
                  key: const ValueKey('open'),
                  onPressed: () => setState(() => _open = true),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Fale com a IA'),
                  style: ElevatedButton.styleFrom(
                    shadowColor: Colors.black26,
                    elevation: 8,
                    minimumSize: const Size(0, 48),
                  ),
                ),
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
    required this.compact,
    required this.onClose,
    required this.onSend,
  });

  final List<_Message> messages;
  final bool typing;
  final TextEditingController controller;
  final bool compact;
  final VoidCallback onClose;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final panelWidth = compact ? width - 16 : 380.0;
    final panelHeight = compact
        ? (height * 0.62).clamp(360.0, 560.0).toDouble()
        : 500.0;
    const suggestions = [
      'Qual moto é mais econômica?',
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
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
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
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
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
                  if (messages.length == 1 && !typing) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final suggestion in suggestions)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ActionChip(
                                label: Text(suggestion),
                                onPressed: () => onSend(suggestion),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          minLines: 1,
                          maxLines: 3,
                          textInputAction: TextInputAction.send,
                          decoration: const InputDecoration(
                            hintText: 'Escreva sua dúvida...',
                            prefixIcon: Icon(Icons.auto_awesome),
                          ),
                          onSubmitted: typing ? null : onSend,
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        tooltip: 'Enviar',
                        visualDensity: VisualDensity.compact,
                        onPressed: typing
                            ? null
                            : () => onSend(controller.text),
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
