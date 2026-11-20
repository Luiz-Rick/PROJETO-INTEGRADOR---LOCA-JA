import 'package:flutter/material.dart';

import '../data/api_autenticacao.dart';

/// Consulta operacional para funcionários. Nenhuma ação administrativa é exposta.
class PainelVendedorPage extends StatefulWidget {
  const PainelVendedorPage({super.key, required this.authApi});

  final AuthApi authApi;

  @override
  State<PainelVendedorPage> createState() => _PainelVendedorPageState();
}

class _PainelVendedorPageState extends State<PainelVendedorPage> {
  List<Map<String, dynamic>> _motos = [];
  List<Map<String, dynamic>> _reservas = [];
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final motos = await widget.authApi.get('/funcionarios/frota');
      final reservas = await widget.authApi.get('/funcionarios/reservas');
      if (!mounted) return;
      setState(() {
        _motos = (motos['motos'] as List? ?? [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        _reservas = (reservas['reservas'] as List? ?? [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        _erro = null;
      });
    } on AuthApiException catch (erro) {
      if (mounted) setState(() => _erro = erro.message);
    }
  }

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 900),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Painel do vendedor',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const Text(
              'Consulta de frota e reservas. Ações administrativas exigem um administrador.',
            ),
            TextButton.icon(
              onPressed: _carregar,
              icon: const Icon(Icons.refresh),
              label: const Text('Atualizar'),
            ),
            if (_erro != null)
              Text(_erro!, style: const TextStyle(color: Colors.red)),
            Text('Frota', style: Theme.of(context).textTheme.titleLarge),
            for (final moto in _motos)
              ListTile(
                title: Text('${moto['marca']} ${moto['modelo']}'),
                subtitle: Text(
                  'Placa: ${moto['placa']} • ${moto['status_motocicleta']}',
                ),
              ),
            Text('Reservas', style: Theme.of(context).textTheme.titleLarge),
            for (final reserva in _reservas)
              ListTile(
                title: Text('Reserva #${reserva['id_locacao']}'),
                subtitle: Text('${reserva['status_locacao'] ?? ''}'),
              ),
          ],
        ),
      ),
    ),
  );
}
