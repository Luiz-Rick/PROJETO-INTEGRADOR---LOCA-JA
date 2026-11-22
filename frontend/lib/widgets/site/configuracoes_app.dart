import 'package:flutter/material.dart';

import '../../data/api_autenticacao.dart';
import '../../theme/app_theme.dart';

Future<void> abrirConfiguracoesApp(
  BuildContext context, {
  required bool administrador,
  AuthApi? auth,
}) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _ConfiguracoesDialog(
      administrador: administrador,
      auth: auth ?? authApi,
    ),
  );
}

class _ConfiguracoesDialog extends StatefulWidget {
  const _ConfiguracoesDialog({required this.administrador, required this.auth});
  final bool administrador;
  final AuthApi auth;

  @override
  State<_ConfiguracoesDialog> createState() => _ConfiguracoesDialogState();
}

class _ConfiguracoesDialogState extends State<_ConfiguracoesDialog> {
  final _nome = TextEditingController();
  final _atual = TextEditingController();
  final _nova = TextEditingController();
  final _confirmacao = TextEditingController();
  bool _ocupado = false;
  bool _mostrarAtual = false;
  bool _mostrarNova = false;
  bool _mostrarConfirmacao = false;

  static const _cores = <Color>[
    AppColors.primary,
    Colors.black,
    Colors.white,
  ];

  @override
  void dispose() {
    _nome.dispose();
    _atual.dispose();
    _nova.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  Future<void> _salvarNome() async {
    if (_nome.text.trim().isEmpty) return;
    setState(() => _ocupado = true);
    try {
      await widget.auth.atualizarNomeFuncionario(_nome.text.trim());
      _nome.clear();
      if (mounted) _mensagem('Nome atualizado com sucesso.');
    } on AuthApiException catch (erro) {
      if (mounted) _mensagem(erro.message);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _salvarSenha() async {
    if (_nova.text.length < 12 || _nova.text != _confirmacao.text) return;
    setState(() => _ocupado = true);
    try {
      await widget.auth.alterarSenha(senhaAtual: _atual.text, novaSenha: _nova.text);
      if (mounted) _mensagem('Senha alterada. Faça login novamente.');
    } on AuthApiException catch (erro) {
      if (mounted) _mensagem(erro.message);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _mensagem(String texto) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(texto)),
      );

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Row(
      children: [Icon(Icons.settings_outlined), SizedBox(width: 10), Text('Configurações')],
    ),
    content: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cor de fundo do site', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: [
                for (final cor in _cores)
                  InkWell(
                    onTap: () async {
                      await appThemeController.definir(cor);
                      if (mounted) setState(() {});
                    },
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: cor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: appThemeController.primary == cor || cor == Colors.white
                              ? Colors.black26
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Escolha branco ou preto. A preferência fica salva neste navegador e vale para todas as áreas do usuário.'),
            if (widget.administrador) ...[
              const Divider(height: 32),
              const Text('Perfil do administrador', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              TextField(controller: _nome, decoration: const InputDecoration(labelText: 'Novo nome')),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _ocupado ? null : _salvarNome, child: const Text('Salvar nome'))),
              const Divider(),
              TextField(controller: _atual, obscureText: !_mostrarAtual, decoration: InputDecoration(labelText: 'Senha atual', suffixIcon: IconButton(icon: Icon(_mostrarAtual ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _mostrarAtual = !_mostrarAtual)))),
              const SizedBox(height: 8),
              TextField(controller: _nova, obscureText: !_mostrarNova, decoration: InputDecoration(labelText: 'Nova senha (mínimo 12 caracteres)', suffixIcon: IconButton(icon: Icon(_mostrarNova ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _mostrarNova = !_mostrarNova)))),
              const SizedBox(height: 8),
              TextField(controller: _confirmacao, obscureText: !_mostrarConfirmacao, decoration: InputDecoration(labelText: 'Confirmar nova senha', suffixIcon: IconButton(icon: Icon(_mostrarConfirmacao ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _mostrarConfirmacao = !_mostrarConfirmacao)))),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _ocupado ? null : _salvarSenha, child: const Text('Alterar senha'))),
            ],
          ],
        ),
      ),
    ),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar'))],
  );
}
