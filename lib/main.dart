import 'package:flutter/material.dart';

import 'app/locaja_app.dart';
import 'pages/home_page.dart';
import 'pages/motos_page.dart';
import 'pages/simulacao_page.dart';
import 'pages/entrar_page.dart';

void main() {
  runApp(const locajaApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const locajaApp();
}
/// tem que colocar acentos em algumas palavras///