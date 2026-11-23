import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ContratoLeitura extends StatelessWidget {
  const ContratoLeitura({super.key, required this.html});
  final String html;

  String _texto() {
    var value = html
        .replaceAll(RegExp(r'<(br|/p|/div|/h[1-6]|li)[^>]*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    return value
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join('\n\n');
  }

  @override
  Widget build(BuildContext context) {
    final texto = _texto();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: const Row(
              children: [
                Icon(Icons.description_outlined, color: Colors.white),
                SizedBox(width: 10),
                Text('Contrato de locação', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 36),
                child: SelectableText(
                  texto,
                  style: const TextStyle(color: AppColors.ink, fontSize: 14, height: 1.65),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
