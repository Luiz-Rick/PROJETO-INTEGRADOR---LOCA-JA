import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplicacao_loca_ja/data/repositorio_aplicacao.dart';
import 'package:aplicacao_loca_ja/pages/perfil_cliente_page.dart';

void main() {
  testWidgets('abre perfil do cliente isoladamente', (tester) async {
    final repository = LocalDemoRepository();
    repository.iniciarSessao(PerfilAcesso.cliente, 'mariana@email.com');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PerfilClientePage(
              repository: repository,
              onNavigate: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Visão geral'), findsWidgets);
    expect(find.text('Meus aluguéis'), findsOneWidget);
    expect(find.text('Pagamentos'), findsWidgets);
    expect(find.text('Dados pessoais'), findsOneWidget);
    expect(find.text('Segurança'), findsOneWidget);
  });
}
