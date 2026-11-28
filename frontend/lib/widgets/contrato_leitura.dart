import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'contrato_html_renderer.dart';
import 'contrato_pdf_viewer.dart';

class ContratoLeitura extends StatelessWidget {
  const ContratoLeitura({super.key, required this.bytes, this.html});
  final Uint8List bytes;
  final String? html;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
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
                Text(
                  'Contrato de locação',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: html == null
                ? ContratoPdfViewer(key: ValueKey(bytes), bytes: bytes)
                : ContratoHtmlRenderer(key: ValueKey(html), html: html!),
          ),
        ],
      ),
    );
  }
}
