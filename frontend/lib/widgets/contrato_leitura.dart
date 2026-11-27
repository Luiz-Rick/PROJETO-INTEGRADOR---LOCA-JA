import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'contrato_html_renderer.dart';

class ContratoLeitura extends StatefulWidget {
  const ContratoLeitura({super.key, required this.html});
  final String html;

  @override
  State<ContratoLeitura> createState() => _ContratoLeituraState();
}

class _ContratoLeituraState extends State<ContratoLeitura> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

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
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 36),
                child: SizedBox(
                  height: 900,
                  child: ContratoHtmlRenderer(html: widget.html),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
