// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

class ContratoHtmlRenderer extends StatefulWidget {
  const ContratoHtmlRenderer({super.key, required this.html});
  final String html;

  @override
  State<ContratoHtmlRenderer> createState() => _ContratoHtmlRendererState();
}

class _ContratoHtmlRendererState extends State<ContratoHtmlRenderer> {
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'contrato-html-${identityHashCode(this)}';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int id) {
      return html.IFrameElement()
        ..srcdoc = widget.html
        ..title = 'Contrato de locação'
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%';
    });
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
