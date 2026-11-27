import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

class ContratoHtmlRenderer extends StatelessWidget {
  const ContratoHtmlRenderer({super.key, required this.html});
  final String html;

  @override
  Widget build(BuildContext context) => Html(data: html);
}
