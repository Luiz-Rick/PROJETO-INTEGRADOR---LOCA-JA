import 'package:flutter/material.dart';

import '../data/pagamentos_api.dart';

class PagamentoResultadoPage extends StatefulWidget {
  const PagamentoResultadoPage({
    super.key,
    required this.idPagamento,
    required this.resultado,
  });

  final int idPagamento;
  final String resultado;

  @override
  State<PagamentoResultadoPage> createState() =>
      _PagamentoResultadoPageState();
}

class _PagamentoResultadoPageState extends State<PagamentoResultadoPage> {
  StatusPagamento? _status;
  String? _erro;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _consultar();
  }

  Future<void> _consultar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final status = await pagamentosApi.consultarStatus(widget.idPagamento);
      if (mounted) setState(() => _status = status);
    } on Exception catch (erro) {
      if (mounted) setState(() => _erro = erro.toString());
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _status?.status;
    final aprovado = status == 'approved';
    final pendente = status == null ||
        status == 'pending' ||
        status == 'in_process' ||
        widget.resultado == 'pending';
    final falha = !aprovado && !pendente;

    IconData icone;
    Color cor;
    String titulo;
    String mensagem;
    if (_carregando) {
      icone = Icons.sync;
      cor = Colors.blue;
      titulo = 'Estamos verificando seu pagamento';
      mensagem = 'Consultando a confirmacao no servidor.';
    } else if (_erro != null) {
      icone = Icons.wifi_off_rounded;
      cor = Colors.orange;
      titulo = 'Nao foi possivel verificar';
      mensagem = 'Tente novamente em alguns instantes.';
    } else if (aprovado) {
      icone = Icons.check_circle_rounded;
      cor = Colors.green;
      titulo = 'Pagamento aprovado!';
      mensagem = 'A confirmacao foi validada pelo servidor.';
    } else if (pendente) {
      icone = Icons.schedule_rounded;
      cor = Colors.orange;
      titulo = 'Pagamento pendente';
      mensagem =
          'Seu pagamento ainda nao foi confirmado. A locacao depende da confirmacao financeira.';
    } else if (falha) {
      icone = Icons.error_outline_rounded;
      cor = Colors.red;
      titulo = 'Pagamento nao aprovado';
      mensagem = 'O pagamento nao foi confirmado. Voce pode tentar novamente.';
    } else {
      icone = Icons.help_outline;
      cor = Colors.grey;
      titulo = 'Status desconhecido';
      mensagem = 'Consulte novamente antes de continuar.';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pagamento')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icone, size: 72, color: cor),
                const SizedBox(height: 18),
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                Text(
                  mensagem,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text('Operacao: ${widget.idPagamento}'),
                const SizedBox(height: 24),
                if (_erro != null)
                  FilledButton.icon(
                    onPressed: _consultar,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tentar novamente'),
                  )
                else
                  FilledButton.icon(
                    onPressed: _consultar,
                    icon: const Icon(Icons.sync),
                    label: const Text('Verificar pagamento'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
