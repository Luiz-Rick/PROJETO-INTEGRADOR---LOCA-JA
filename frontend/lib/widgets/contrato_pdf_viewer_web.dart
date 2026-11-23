// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

class ContratoPdfViewer extends StatefulWidget {
  const ContratoPdfViewer({super.key, required this.bytes});
  final Uint8List bytes;
  @override
  State<ContratoPdfViewer> createState() => _ContratoPdfViewerState();
}

class _ContratoPdfViewerState extends State<ContratoPdfViewer> {
  late final String _url;
  late final String _viewType;
  @override
  void initState() {
    super.initState();
    _url = html.Url.createObjectUrlFromBlob(
      html.Blob([widget.bytes], 'application/pdf'),
    );
    _viewType = 'contrato-pdf-${identityHashCode(this)}';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int id) {
      return html.IFrameElement()
        // O visualizador nativo inicia em miniaturas/20%; page-width torna o
        // texto legível assim que o contrato é aberto.
        ..src = '$_url#zoom=page-width'
        ..title = 'Contrato em PDF'
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%';
    });
  }

  @override
  void dispose() {
    html.Url.revokeObjectUrl(_url);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
