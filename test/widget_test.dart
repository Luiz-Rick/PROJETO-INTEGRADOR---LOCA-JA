import 'package:flutter_test/flutter_test.dart';

import 'package:aplicacao_loca_ja/main.dart';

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
}
