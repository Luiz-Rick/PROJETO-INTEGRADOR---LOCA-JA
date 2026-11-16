import 'dart:typed_data';
import 'package:flutter/material.dart';

class ContratoPdfViewer extends StatelessWidget {
  const ContratoPdfViewer({super.key, required this.bytes});
  final Uint8List bytes;
  @override
  Widget build(BuildContext context) => const Center(
    child: Text(
      'Use o botão de download para abrir o contrato em PDF neste dispositivo.',
    ),
  );
}
