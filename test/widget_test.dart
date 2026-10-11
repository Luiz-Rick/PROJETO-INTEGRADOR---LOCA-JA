import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplicacao_loca_ja/main.dart';
import 'package:aplicacao_loca_ja/pages/entrar_page.dart';

void main() {
  testWidgets('Locaja landing page loads core actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('LocaJa'), findsWidgets);
    expect(find.text('Alugue sua moto e siga sem parar'), findsOneWidget);
    expect(find.text('Buscar motos'), findsWidgets);
    expect(find.text('Fale com a IA'), findsOneWidget);
  });

  testWidgets('registration tab shows the complete client form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: EntrarPage(onLogin: (_, _) {}),
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Criar conta'));
    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();

    expect(find.text('Nome completo'), findsOneWidget);
    expect(find.text('CPF'), findsOneWidget);
    expect(find.text('Celular com DDD'), findsOneWidget);
    expect(find.text('Numero de registro da CNH'), findsOneWidget);
    expect(find.text('Confirme sua senha'), findsOneWidget);
    expect(find.text('Validar cadastro demonstrativo'), findsOneWidget);
  });
}
