import 'package:aplicacao_loca_ja/data/motos.dart';
import 'package:aplicacao_loca_ja/pages/simulacao_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exibe a simulação antes de preencher as datas', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SimulacaoPage(motos: motos, onNavigate: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Simulação de contratação'), findsOneWidget);
    expect(find.text('Informe as datas'), findsOneWidget);
  });
}
