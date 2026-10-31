import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplicacao_loca_ja/app/locaja_app.dart';
import 'package:aplicacao_loca_ja/data/app_repository.dart';
import 'package:aplicacao_loca_ja/pages/entrar_page.dart';
import 'package:aplicacao_loca_ja/pages/perfil_cliente_page.dart';
import 'package:aplicacao_loca_ja/pages/painel_admin_page.dart';

void main() {
  testWidgets('Locaja landing page loads core actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LocaJaApp(repository: LocalDemoRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('LocaJá'), findsWidgets);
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
            child: EntrarPage(
              repository: LocalDemoRepository(),
              onLogin: (_, _) {},
            ),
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
    expect(find.text('Criar conta'), findsOneWidget);
  });

  testWidgets('customer profile contains the integrated account sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PerfilClientePage(
              repository: LocalDemoRepository(),
              onNavigate: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Visao geral'), findsWidgets);
    await tester.tap(find.text('Meus alugueis'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum contrato ativo'), findsOneWidget);

    await tester.tap(find.text('Pagamentos'));
    await tester.pumpAndSettle();
    expect(find.text('Historico de pagamentos'), findsOneWidget);

    await tester.tap(find.text('Dados pessoais'));
    await tester.pumpAndSettle();
    expect(find.text('Informacoes da conta'), findsOneWidget);
    expect(find.text('Mariana Oliveira'), findsWidgets);

    await tester.tap(find.text('Seguranca'));
    await tester.pumpAndSettle();
    expect(find.text('Sessoes e acesso'), findsOneWidget);
  });

  testWidgets('admin can review and mark a submitted client registration', (
    WidgetTester tester,
  ) async {
    final repository = LocalDemoRepository();
    final exampleImage = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC',
    );
    repository.adicionarCadastroCliente(
      CadastroCliente(
        id: 'test-registration',
        nome: 'Ana Exemplo',
        email: 'ana@example.com',
        cpf: '123.456.789-00',
        documentoIdentidade: '12.345.678-9',
        dataNascimento: '01/01/1990',
        telefone: '(11) 99999-0000',
        contatoEmergencia: 'Pessoa de contato',
        telefoneEmergencia: '(11) 98888-0000',
        cep: '01000-000',
        endereco: 'Rua de Teste',
        numeroEndereco: '10',
        complemento: '',
        cidade: 'Sao Paulo',
        estado: 'SP',
        numeroCnh: '12345678901',
        categoriaCnh: 'AB',
        validadeCnh: '01/01/2030',
        fotoFrenteCnh: exampleImage,
        fotoVersoCnh: exampleImage,
        fotoRosto: exampleImage,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PainelAdminPage(repository: repository),
          ),
        ),
      ),
    );

    expect(find.text('Analise de cadastros'), findsOneWidget);
    expect(find.text('Ana Exemplo'), findsOneWidget);
    await tester.ensureVisible(find.text('Analisar'));
    await tester.tap(find.text('Analisar'));
    await tester.pumpAndSettle();

    expect(find.text('Dados informados'), findsOneWidget);
    expect(find.text('Frente da CNH'), findsOneWidget);
    await tester.ensureVisible(find.text('Aprovar demonstrativamente'));
    await tester.tap(find.text('Aprovar demonstrativamente'));
    await tester.pumpAndSettle();

    expect(
      repository.cadastrosClientes.single.status,
      StatusCadastroCliente.aprovado,
    );
  });
}
