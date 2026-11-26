import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:aplicacao_loca_ja/app/locaja_app.dart';
import 'package:aplicacao_loca_ja/config/api_config.dart';
import 'package:aplicacao_loca_ja/data/repositorio_aplicacao.dart';
import 'package:aplicacao_loca_ja/data/api_autenticacao.dart';
import 'package:aplicacao_loca_ja/pages/entrar_page.dart';
import 'package:aplicacao_loca_ja/pages/perfil_cliente_page.dart';
import 'package:aplicacao_loca_ja/pages/painel_admin_page.dart';
import 'package:aplicacao_loca_ja/pages/ajuda_page.dart';
import 'package:aplicacao_loca_ja/pages/simulacao_page.dart';
import 'package:aplicacao_loca_ja/data/reserva_busca.dart';

void main() {
  testWidgets('Locaja landing page loads core actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(LocaJaApp(repository: LocalDemoRepository()));
    await tester.pumpAndSettle();

    expect(find.text('LocaJá'), findsWidgets);
    expect(find.text('Alugue sua moto e siga sem parar'), findsOneWidget);
    expect(find.text('Buscar motos'), findsWidgets);
    expect(find.text('Fale com a IA'), findsOneWidget);
  });

  testWidgets('direct client profile links require an authenticated session', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LocaJaApp(
        repository: LocalDemoRepository(),
        initialRoute: '/cliente/perfil',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Acesse sua conta'), findsOneWidget);
    expect(find.text('Visão geral'), findsNothing);
    expect(find.text('Painel do administrador'), findsNothing);
  });

  testWidgets('direct administrator links require an authenticated session', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LocaJaApp(
        repository: LocalDemoRepository(),
        initialRoute: '/administrador/painel',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Acesse sua conta'), findsOneWidget);
    expect(find.text('Painel do administrador'), findsNothing);
    expect(find.text('Visão geral'), findsNothing);
  });

  testWidgets('help routes show their own content', (tester) async {
    for (final (path, title, secao) in [
      ('/ajuda/perguntas', 'Como criar uma conta?', AjudaSecao.perguntas),
      ('/ajuda/documentos', 'Para criar a conta', AjudaSecao.documentos),
      (
        '/ajuda/cancelamento',
        'Aviso sobre este protótipo',
        AjudaSecao.cancelamento,
      ),
      ('/ajuda/termos', 'Natureza acadêmica', AjudaSecao.termos),
    ]) {
      expect(AppPage.fromPath(path).path, path);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AjudaPage(secao: secao)),
        ),
      );
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('simulation validates name and city beyond keyboard filtering', (
    tester,
  ) async {
    String data(DateTime value) =>
        '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
    final repositorio = LocalDemoRepository();
    final busca = ReservaBusca(
      cidade: 'São Paulo',
      retirada: data(DateTime.now().add(const Duration(days: 2))),
      devolucao: data(DateTime.now().add(const Duration(days: 4))),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SimulacaoPage(
              motos: repositorio.motos,
              onNavigate: () {},
              reservaBusca: busca,
            ),
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Continuar'));
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    final nome = tester
        .widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Nome completo'),
        )
        .controller!;
    final cidade = tester
        .widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Cidade de retirada'),
        )
        .controller!;
    nome.text = 'Ana 123';
    cidade.text = 'São Paulo 2';
    await tester.pump();
    tester.state<FormState>(find.byType(Form)).validate();
    await tester.pump();
    expect(find.text('Use apenas letras no nome.'), findsOneWidget);
    expect(find.text('Use apenas letras no nome da cidade.'), findsOneWidget);

    nome.text = "Ana d'Ávila";
    cidade.text = 'Belo-Horizonte';
    await tester.pump();
    tester.state<FormState>(find.byType(Form)).validate();
    await tester.pump();
    expect(find.text('Use apenas letras no nome.'), findsNothing);
    expect(find.text('Use apenas letras no nome da cidade.'), findsNothing);
  });

  testWidgets('registration tab shows the complete client form', (
    WidgetTester tester,
  ) async {
    // Largura comum de Android compacto: o formulário não pode comprimir os
    // campos de endereço nem produzir overflow.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    expect(find.text('Número de registro da CNH'), findsOneWidget);
    expect(find.text('Confirme sua senha'), findsOneWidget);
    expect(find.text('Criar conta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login opens recovery dialog and validates the email', (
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

    await tester.ensureVisible(find.text('Esqueci minha senha?'));
    await tester.tap(find.text('Esqueci minha senha?'));
    await tester.pumpAndSettle();

    expect(find.text('Recuperar senha'), findsOneWidget);
    await tester.tap(find.text('Enviar recuperação'));
    await tester.pumpAndSettle();
    expect(find.text('Informe seu e-mail.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, 'email-invalido');
    await tester.tap(find.text('Enviar recuperação'));
    await tester.pumpAndSettle();
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
  });

  testWidgets(
    'seller cannot enter the administrator area and can enter seller area',
    (WidgetTester tester) async {
      final headersAposLogin = <String, String>{};
      final api = AuthApi(
        client: MockClient((request) async {
          if (request.url.path == '/auth/login') {
            return http.Response(
              jsonEncode({
                'tipo_usuario': 'funcionario',
                'usuario': {
                  'id': 7,
                  'nome': 'Funcionario',
                  'email': 'funcionario@example.com',
                  'perfil': 'FUNCIONARIO',
                },
                'access_token': 'test-token',
              }),
              200,
            );
          }
          headersAposLogin.addAll(request.headers);
          return http.Response('{}', 200);
        }),
        baseUrl: ApiConfig.baseUrl,
      );
      PerfilAcesso? perfilAutenticado;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: EntrarPage(
                repository: LocalDemoRepository(),
                authApi: api,
                onLogin: (perfil, _) => perfilAutenticado = perfil,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Administrador'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).at(0),
        'funcionario@example.com',
      );
      await tester.enterText(find.byType(TextField).at(1), 'senha-segura');
      await tester.tap(find.text('Entrar como administrador'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Selecione esse perfil para entrar.'),
        findsOneWidget,
      );
      expect(perfilAutenticado, isNull);

      await api.get('/auth/me');
      expect(headersAposLogin, isNot(contains('Authorization')));

      await tester.tap(find.text('Vendedor'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).at(0),
        'funcionario@example.com',
      );
      await tester.enterText(find.byType(TextField).at(1), 'senha-segura');
      await tester.ensureVisible(find.text('Entrar como vendedor'));
      await tester.pump(const Duration(seconds: 4));
      await tester.tap(find.text('Entrar como vendedor'));
      await tester.pumpAndSettle();
      expect(perfilAutenticado, PerfilAcesso.vendedor);
    },
  );

  testWidgets('administrator login enters the administrator area', (
    WidgetTester tester,
  ) async {
    final api = AuthApi(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'tipo_usuario': 'funcionario',
            'usuario': {
              'id': 8,
              'nome': 'Administradora',
              'email': 'admin@example.com',
              'perfil': 'ADMINISTRADOR',
            },
            'access_token': 'test-token',
          }),
          200,
        ),
      ),
      baseUrl: ApiConfig.baseUrl,
    );
    PerfilAcesso? perfilAutenticado;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: EntrarPage(
              repository: LocalDemoRepository(),
              authApi: api,
              onLogin: (perfil, _) => perfilAutenticado = perfil,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Administrador'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'admin@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senha-segura');
    await tester.ensureVisible(find.text('Entrar como administrador'));
    await tester.tap(find.text('Entrar como administrador'));
    await tester.pumpAndSettle();

    expect(perfilAutenticado, PerfilAcesso.administrador);
  });

  testWidgets('recovery dialog requests, validates token, and resets password', (
    WidgetTester tester,
  ) async {
    final token = '012345';
    final receivedPaths = <String>[];
    final api = AuthApi(
      client: MockClient((request) async {
        receivedPaths.add(request.url.path);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (request.url.path == '/auth/recuperacao') {
          expect(body, {'email': 'ana@example.com'});
          return http.Response(
            jsonEncode({
              'message':
                  'Se o e-mail estiver cadastrado, você receberá as instruções para recuperar sua senha.',
            }),
            200,
          );
        }
        if (request.url.path == '/auth/recuperacao/validar') {
          expect(body, {'email': 'ana@example.com', 'token': token});
          return http.Response(
            jsonEncode({'message': 'Token validado com sucesso'}),
            200,
          );
        }
        expect(request.url.path, '/auth/recuperacao/confirmar');
        expect(body, {
          'email': 'ana@example.com',
          'token': token,
          'nova_senha': 'SenhaNova123',
        });
        return http.Response(
          jsonEncode({'message': 'Senha atualizada com sucesso'}),
          200,
        );
      }),
      baseUrl: ApiConfig.baseUrl,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: EntrarPage(
              repository: LocalDemoRepository(),
              onLogin: (_, _) {},
              authApi: api,
            ),
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Esqueci minha senha?'));
    await tester.tap(find.text('Esqueci minha senha?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'ana@example.com');
    await tester.tap(find.text('Enviar recuperação'));
    await tester.pumpAndSettle();
    expect(
      find.text('Um código foi enviado para o seu e-mail.'),
      findsOneWidget,
    );

    expect(
      find.text(
        'Se o e-mail estiver cadastrado, você receberá um código de 6 dígitos. Informe-o abaixo para continuar.',
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).last, token);
    await tester.tap(find.text('Validar token'));
    await tester.pumpAndSettle();

    expect(find.text('Cadastrar nova senha'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'SenhaNova123');
    await tester.enterText(find.byType(TextFormField).at(1), 'SenhaDiferente');
    await tester.tap(find.text('Salvar nova senha'));
    await tester.pumpAndSettle();
    expect(find.text('As senhas não conferem.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'SenhaNova123');
    await tester.tap(find.text('Salvar nova senha'));
    await tester.pumpAndSettle();

    expect(find.text('Senha atualizada'), findsOneWidget);
    expect(receivedPaths, [
      '/auth/recuperacao',
      '/auth/recuperacao/validar',
      '/auth/recuperacao/confirmar',
    ]);
  });

  testWidgets('specified client opens recovery after an incorrect password', (
    WidgetTester tester,
  ) async {
    final paths = <String>[];
    final api = AuthApi(
      client: MockClient((request) async {
        paths.add(request.url.path);
        if (request.url.path == '/auth/login') {
          return http.Response(
            jsonEncode({'error': 'E-mail ou senha inválidos.'}),
            401,
          );
        }
        expect(request.url.path, '/auth/recuperacao');
        expect(jsonDecode(request.body), {'email': 'luizhluiz0246@gmail.com'});
        return http.Response(
          jsonEncode({'message': 'Confira seu e-mail.'}),
          200,
        );
      }),
      baseUrl: ApiConfig.baseUrl,
    );
    var entered = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: EntrarPage(
              repository: LocalDemoRepository(),
              onLogin: (_, _) => entered = true,
              authApi: api,
            ),
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byType(TextField).at(0),
      'luizhluiz0246@gmail.com',
    );
    await tester.enterText(find.byType(TextField).at(1), 'senha-errada');
    await tester.ensureVisible(find.text('Entrar como cliente'));
    await tester.tap(find.text('Entrar como cliente'));
    await tester.pumpAndSettle();

    expect(find.text('Recuperar senha'), findsOneWidget);
    expect(find.byType(TextFormField).last, findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).last)
          .controller!
          .text,
      'luizhluiz0246@gmail.com',
    );
    expect(entered, isFalse);
    expect(api.autenticado, isFalse);

    await tester.tap(find.text('Enviar recuperação'));
    await tester.pumpAndSettle();
    expect(find.text('Validar recuperação'), findsOneWidget);
    expect(paths, ['/auth/login', '/auth/recuperacao']);
  });

  testWidgets('recovery dialog shows an invalid or expired token error', (
    WidgetTester tester,
  ) async {
    final api = AuthApi(
      client: MockClient((request) async {
        if (request.url.path == '/auth/recuperacao') {
          return http.Response(
            jsonEncode({
              'message':
                  'Se o e-mail estiver cadastrado, você receberá as instruções para recuperar sua senha.',
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({'error': 'Token inválido ou expirado'}),
          400,
        );
      }),
      baseUrl: ApiConfig.baseUrl,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: EntrarPage(
              repository: LocalDemoRepository(),
              onLogin: (_, _) {},
              authApi: api,
            ),
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Esqueci minha senha?'));
    await tester.tap(find.text('Esqueci minha senha?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'ana@example.com');
    await tester.tap(find.text('Enviar recuperação'));
    await tester.pumpAndSettle();
    expect(
      find.text('Um código foi enviado para o seu e-mail.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).last, '123456');
    await tester.tap(find.text('Validar token'));
    await tester.pumpAndSettle();

    expect(find.text('Token inválido ou expirado'), findsOneWidget);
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

    expect(find.text('Visão geral'), findsWidgets);
    await tester.tap(find.text('Meus aluguéis'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum contrato ativo'), findsOneWidget);

    await tester.tap(find.text('Pagamentos'));
    await tester.pumpAndSettle();
    expect(find.text('Histórico de pagamentos'), findsOneWidget);

    await tester.tap(find.text('Dados pessoais'));
    await tester.pumpAndSettle();
    expect(find.text('Informações da conta'), findsOneWidget);
    expect(find.text('Mariana Oliveira'), findsWidgets);

    await tester.tap(find.text('Segurança'));
    await tester.pumpAndSettle();
    expect(find.text('Sessões e acesso'), findsOneWidget);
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

    expect(find.text('Análise de cadastros'), findsOneWidget);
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

  testWidgets('admin analysis shows persisted registration and CNH fields', (
    tester,
  ) async {
    final api = AuthApi(
      client: MockClient((request) async {
        if (request.url.path == '/admin/dashboard') {
          return http.Response(
            jsonEncode({
              'vendas_mes': 0,
              'receita_mes': 0,
              'motos_cadastradas': 0,
              'vendedores': [],
            }),
            200,
          );
        }
        if (request.url.path == '/admin/cadastros') {
          return http.Response(
            jsonEncode({
              'cadastros': [
                {
                  'id': 1,
                  'nome': 'Ana Exemplo',
                  'email': 'ana@example.com',
                  'cpf': '12345678900',
                  'rg': 'RG 123',
                  'data_nascimento': '1990-01-01',
                  'telefone': '11999999999',
                  'cnh_numero': '12345678901',
                  'cnh_categoria': 'AB',
                  'cnh_validade': '2030-01-01',
                  'nome_contato_emergencia': 'João',
                  'telefone_contato_emergencia': '11888888888',
                  'cep': '01001000',
                  'logradouro': 'Rua Exemplo',
                  'numero_endereco': '42',
                  'complemento': 'Casa',
                  'cidade': 'São Paulo',
                  'uf': 'SP',
                  'status': 'PENDENTE',
                  'documentos': {},
                },
              ],
            }),
            200,
          );
        }
        return http.Response('{}', 200);
      }),
      baseUrl: ApiConfig.baseUrl,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PainelAdminPage(
              repository: LocalDemoRepository(),
              authApi: api,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Analisar'));
    await tester.tap(find.text('Analisar'));
    await tester.pumpAndSettle();
    expect(find.text('AB'), findsOneWidget);
    expect(find.text('2030-01-01'), findsOneWidget);
    expect(find.text('Rua Exemplo'), findsOneWidget);
    expect(find.text('João'), findsOneWidget);
    expect(
      find.textContaining('data de emissão não é coletada'),
      findsOneWidget,
    );
  });
}
