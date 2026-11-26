import 'dart:convert';
import 'dart:typed_data';

import 'package:aplicacao_loca_ja/config/api_config.dart';
import 'package:aplicacao_loca_ja/data/api_autenticacao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('sessão é restaurada após recarregar e removida ao sair', () async {
    String? salvo;
    final client = MockClient((request) async {
      if (request.url.path == '/auth/login') {
        return http.Response(
          jsonEncode({
            'access_token': 'jwt-valido',
            'tipo_usuario': 'cliente',
            'usuario': {
              'id': 4,
              'nome': 'Cliente',
              'email': 'cliente@example.test',
            },
          }),
          200,
        );
      }
      expect(request.headers['authorization'], 'Bearer jwt-valido');
      if (request.url.path == '/auth/sessao') {
        return http.Response(
          jsonEncode({
            'tipo_usuario': 'cliente',
            'usuario': {
              'id': 4,
              'nome': 'Cliente',
              'email': 'cliente@example.test',
            },
          }),
          200,
        );
      }
      return http.Response('{"message":"ok"}', 200);
    });
    AuthApi criar() => AuthApi(
      client: client,
      lerToken: () => salvo,
      salvarToken: (v) => salvo = v,
      removerToken: () => salvo = null,
    );
    await criar().login(email: 'cliente@example.test', senha: 'senha');
    final recarregado = criar();
    final usuario = await recarregado.restaurarSessao();
    expect(usuario?.id, 4);
    expect(recarregado.autenticado, true);
    await recarregado.sair();
    expect(salvo, isNull);
  });

  test('sessão revogada é removida ao recarregar', () async {
    String? salvo = 'revogado';
    final api = AuthApi(
      client: MockClient(
        (_) async => http.Response('{"error":"revogado"}', 401),
      ),
      lerToken: () => salvo,
      removerToken: () => salvo = null,
    );
    expect(await api.restaurarSessao(), isNull);
    expect(salvo, isNull);
    expect(api.autenticado, isFalse);
  });

  test('401 invalida a sessão e notifica a navegação', () async {
    String? salvo;
    var expiracoes = 0;
    final api = AuthApi(
      client: MockClient((request) async {
        if (request.url.path == '/auth/login') {
          return http.Response(
            jsonEncode({
              'access_token': 'token-expiravel',
              'tipo_usuario': 'cliente',
              'usuario': {
                'id': 4,
                'nome': 'Cliente',
                'email': 'cliente@example.test',
              },
            }),
            200,
          );
        }
        return http.Response('{"error":"Token expirado."}', 401);
      }),
      lerToken: () => salvo,
      salvarToken: (value) => salvo = value,
      removerToken: () => salvo = null,
    )..addSessionExpiredListener(() => expiracoes++);

    await api.login(email: 'cliente@example.test', senha: 'senha');
    await expectLater(api.get('/auth/me'), throwsA(isA<AuthApiException>()));
    expect(salvo, isNull);
    expect(api.autenticado, isFalse);
    expect(expiracoes, 1);
  });

  test('senha incorreta no contrato mantém a sessão do cliente', () async {
    String? salvo;
    var expiracoes = 0;
    final api = AuthApi(
      client: MockClient((request) async {
        if (request.url.path == '/auth/login') {
          return http.Response(
            jsonEncode({
              'access_token': 'token-cliente',
              'tipo_usuario': 'cliente',
              'usuario': {
                'id': 4,
                'nome': 'Cliente',
                'email': 'cliente@example.test',
              },
            }),
            200,
          );
        }
        expect(request.headers['authorization'], 'Bearer token-cliente');
        return http.Response(
          jsonEncode({'error': 'Senha incorreta. Confira e tente novamente.'}),
          422,
        );
      }),
      lerToken: () => salvo,
      salvarToken: (value) => salvo = value,
      removerToken: () => salvo = null,
    )..addSessionExpiredListener(() => expiracoes++);

    await api.login(email: 'cliente@example.test', senha: 'senha-correta');
    await expectLater(
      api.postAutenticado('/contratos/documentos/doc/assinar', {
        'senha': 'senha-errada',
      }),
      throwsA(
        isA<AuthApiException>().having(
          (erro) => erro.message,
          'message',
          'Senha incorreta. Confira e tente novamente.',
        ),
      ),
    );
    expect(salvo, 'token-cliente');
    expect(api.autenticado, isTrue);
    expect(expiracoes, 0);
  });

  test('falha temporária do servidor não apaga token da aba', () async {
    String? salvo = 'token-existente';
    final api = AuthApi(
      client: MockClient(
        (_) async => http.Response('{"error":"indisponível"}', 503),
      ),
      lerToken: () => salvo,
      removerToken: () => salvo = null,
    );
    expect(await api.restaurarSessao(), isNull);
    expect(salvo, 'token-existente');
  });
  test('login sends credentials and parses the Flask user response', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/auth/login');
      expect(request.headers['content-type'], 'application/json');
      expect(jsonDecode(request.body), {
        'email': 'ana@example.com',
        'senha': 'senha-segura',
      });
      return http.Response(
        jsonEncode({
          'tipo_usuario': 'cliente',
          'access_token': 'test-token',
          'usuario': {'id': 12, 'nome': 'Ana', 'email': 'ana@example.com'},
        }),
        200,
      );
    });
    final api = AuthApi(client: client, baseUrl: ApiConfig.baseUrl);

    final usuario = await api.login(
      email: 'ana@example.com',
      senha: 'senha-segura',
    );

    expect(usuario.id, 12);
    expect(usuario.nome, 'Ana');
    expect(usuario.tipo, TipoUsuario.cliente);
  });

  test(
    'login preserves employee and administrator profiles from Flask',
    () async {
      for (final perfil in ['FUNCIONARIO', 'ADMINISTRADOR']) {
        final api = AuthApi(
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'tipo_usuario': 'funcionario',
                'usuario': {
                  'id': 7,
                  'nome': 'Funcionario',
                  'email': 'funcionario@example.com',
                  'perfil': perfil,
                },
                'access_token': 'test-token',
              }),
              200,
            ),
          ),
          baseUrl: ApiConfig.baseUrl,
        );

        final usuario = await api.login(
          email: 'funcionario@example.com',
          senha: 'senha-segura',
        );

        expect(usuario.tipo, TipoUsuario.funcionario);
        expect(
          usuario.perfilFuncionario,
          perfil == 'ADMINISTRADOR'
              ? PerfilFuncionario.administrador
              : PerfilFuncionario.funcionario,
        );
      }
    },
  );

  test(
    'authenticated DELETE sends the access token to the catalog API',
    () async {
      final client = MockClient((request) async {
        if (request.url.path == '/auth/login') {
          return http.Response(
            jsonEncode({
              'tipo_usuario': 'funcionario',
              'usuario': {
                'id': 7,
                'nome': 'Administradora',
                'email': 'admin@example.com',
                'perfil': 'ADMINISTRADOR',
              },
              'access_token': 'admin-token',
            }),
            200,
          );
        }

        expect(request.method, 'DELETE');
        expect(request.url.path, '/catalogo-motos/moto-123');
        expect(request.headers['authorization'], 'Bearer admin-token');
        return http.Response(jsonEncode({'message': 'Anúncio removido'}), 200);
      });
      final api = AuthApi(client: client, baseUrl: ApiConfig.baseUrl);
      await api.login(email: 'admin@example.com', senha: 'senha-segura');

      final resposta = await api.deleteAutenticado('/catalogo-motos/moto-123');

      expect(resposta['message'], 'Anúncio removido');
    },
  );

  test(
    'authenticated catalog POST sends brand and manufacturing year',
    () async {
      final client = MockClient((request) async {
        if (request.url.path == '/auth/login') {
          return http.Response(
            jsonEncode({
              'tipo_usuario': 'funcionario',
              'usuario': {
                'id': 7,
                'nome': 'Administradora',
                'email': 'admin@example.com',
                'perfil': 'ADMINISTRADOR',
              },
              'access_token': 'admin-token',
            }),
            200,
          );
        }

        expect(request.method, 'POST');
        expect(request.url.path, '/catalogo-motos');
        expect(request.headers['authorization'], 'Bearer admin-token');
        expect(jsonDecode(request.body), {
          'id': 'moto-123',
          'marca': 'Honda',
          'anoFabricacao': 2025,
        });
        return http.Response(jsonEncode({'message': 'Anúncio salvo'}), 201);
      });
      final api = AuthApi(client: client, baseUrl: ApiConfig.baseUrl);
      await api.login(email: 'admin@example.com', senha: 'senha-segura');

      final resposta = await api.postAutenticado('/catalogo-motos', {
        'id': 'moto-123',
        'marca': 'Honda',
        'anoFabricacao': 2025,
      });

      expect(resposta['message'], 'Anúncio salvo');
    },
  );

  test('login rejects a staff response without a recognized profile', () async {
    final api = AuthApi(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'tipo_usuario': 'funcionario',
            'usuario': {
              'id': 7,
              'nome': 'Funcionario',
              'email': 'funcionario@example.com',
            },
            'access_token': 'test-token',
          }),
          200,
        ),
      ),
      baseUrl: ApiConfig.baseUrl,
    );

    await expectLater(
      api.login(email: 'funcionario@example.com', senha: 'senha-segura'),
      throwsA(isA<AuthApiException>()),
    );
  });

  test(
    'password recovery posts the email to the existing Flask endpoint',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/auth/recuperacao');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {'email': 'ana@example.com'});
        return http.Response(
          jsonEncode({
            'message':
                'Se o e-mail estiver cadastrado, você receberá as instruções de recuperação',
          }),
          200,
        );
      });
      final api = AuthApi(client: client, baseUrl: ApiConfig.baseUrl);

      await expectLater(
        api.solicitarRecuperacaoSenha(email: 'ana@example.com'),
        completes,
      );
    },
  );

  test(
    'password recovery validates token through the Flask endpoint',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/auth/recuperacao/validar');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {
          'email': 'ana@example.com',
          'token': '012345',
        });
        return http.Response(
          jsonEncode({'message': 'Token validado com sucesso'}),
          200,
        );
      });
      final api = AuthApi(client: client, baseUrl: ApiConfig.baseUrl);

      await expectLater(
        api.validarRecuperacaoSenha(email: 'ana@example.com', token: '012345'),
        completes,
      );
    },
  );

  test(
    'password recovery confirmation posts token and new password to Flask',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/auth/recuperacao/confirmar');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {
          'email': 'ana@example.com',
          'token': '654321',
          'nova_senha': 'nova-senha-segura',
        });
        return http.Response(
          jsonEncode({'message': 'Senha atualizada com sucesso'}),
          200,
        );
      });
      final api = AuthApi(client: client, baseUrl: ApiConfig.baseUrl);

      await expectLater(
        api.confirmarRecuperacaoSenha(
          email: 'ana@example.com',
          token: '654321',
          novaSenha: 'nova-senha-segura',
        ),
        completes,
      );
    },
  );

  test(
    'password recovery reports API errors and unexpected responses',
    () async {
      final apiIndisponivel = AuthApi(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'error': 'Recuperação indisponível'}),
            503,
          ),
        ),
        baseUrl: ApiConfig.baseUrl,
      );
      await expectLater(
        apiIndisponivel.solicitarRecuperacaoSenha(email: 'ana@example.com'),
        throwsA(
          isA<AuthApiException>().having(
            (erro) => erro.message,
            'message',
            'Recuperação indisponível',
          ),
        ),
      );

      final apiRespostaInvalida = AuthApi(
        client: MockClient((_) async => http.Response('{}', 200)),
        baseUrl: ApiConfig.baseUrl,
      );
      await expectLater(
        apiRespostaInvalida.solicitarRecuperacaoSenha(email: 'ana@example.com'),
        throwsA(isA<AuthApiException>()),
      );

      final apiInacessivel = AuthApi(
        client: MockClient((_) async {
          throw http.ClientException('Connection refused');
        }),
        baseUrl: ApiConfig.baseUrl,
      );
      await expectLater(
        apiInacessivel.solicitarRecuperacaoSenha(email: 'ana@example.com'),
        throwsA(
          isA<AuthApiException>().having(
            (erro) => erro.message,
            'message',
            contains('Não foi possível conectar'),
          ),
        ),
      );
    },
  );

  test(
    'registration sends fields and returns the created customer id',
    () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/auth/cadastro');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {
          'nome': 'Ana',
          'email': 'ana@example.com',
          'senha': 'senha-segura',
          'nome_contato_emergencia': 'Maria Exemplo',
          'telefone_contato_emergencia': '(11) 98888-0000',
          'endereco': {
            'cep': '01000-000',
            'logradouro': 'Rua de Teste',
            'numero': '15',
            'complemento': '',
            'cidade': 'Sao Paulo',
            'uf': 'SP',
          },
          'registro_habilitacao': {
            'numero_registro': '12345678901',
            'categoria': 'AB',
            'data_validade': '2030-05-17',
          },
        });
        return http.Response(
          jsonEncode({
            'id_cliente': 23,
            'upload_token': 'token-de-upload',
            'message': 'Cliente cadastrado',
          }),
          201,
        );
      });
      final api = AuthApi(client: client, baseUrl: ApiConfig.baseUrl);

      final id = await api.cadastrarCliente({
        'nome': 'Ana',
        'email': 'ana@example.com',
        'senha': 'senha-segura',
        'nome_contato_emergencia': 'Maria Exemplo',
        'telefone_contato_emergencia': '(11) 98888-0000',
        'endereco': {
          'cep': '01000-000',
          'logradouro': 'Rua de Teste',
          'numero': '15',
          'complemento': '',
          'cidade': 'Sao Paulo',
          'uf': 'SP',
        },
        'registro_habilitacao': {
          'numero_registro': '12345678901',
          'categoria': 'AB',
          'data_validade': '2030-05-17',
        },
      });

      expect(id, 23);
    },
  );

  test(
    'photo upload sends all three images to the customer upload route',
    () async {
      final client = MockClient((request) async {
        if (request.url.path == '/auth/cadastro') {
          return http.Response(
            jsonEncode({
              'id_cliente': 23,
              'upload_token': 'token-de-upload',
              'message': 'Cliente cadastrado',
            }),
            201,
          );
        }
        expect(request.method, 'POST');
        expect(request.url.path, '/auth/fotos/23');
        expect(
          request.headers['content-type'],
          startsWith('multipart/form-data;'),
        );
        expect(request.body, contains('name="foto_frente_cnh"'));
        expect(request.body, contains('name="foto_verso_cnh"'));
        expect(request.body, contains('name="foto_rosto"'));
        expect(request.body, contains('frente_cnh.jpg'));
        expect(request.body, contains('verso_cnh.jpg'));
        expect(request.body, contains('rosto.jpg'));
        return http.Response(jsonEncode({'message': 'Fotos armazenadas'}), 201);
      });
      final api = AuthApi(client: client, baseUrl: ApiConfig.baseUrl);
      await api.cadastrarCliente(const {});

      await api.enviarFotosCliente(
        idCliente: 23,
        frenteCnh: Uint8List.fromList([1, 2, 3]),
        versoCnh: Uint8List.fromList([4, 5, 6]),
        rosto: Uint8List.fromList([7, 8, 9]),
      );
    },
  );

  test('login reports Flask validation and authentication errors', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({'error': 'E-mail ou senha inválidos'}),
        401,
      ),
    );
    final api = AuthApi(client: client, baseUrl: ApiConfig.baseUrl);

    await expectLater(
      api.login(email: 'ana@example.com', senha: 'errada'),
      throwsA(
        isA<AuthApiException>().having(
          (erro) => erro.message,
          'message',
          'E-mail ou senha inválidos',
        ),
      ),
    );
  });

  test(
    'registration distinguishes an unreachable API from a timeout',
    () async {
      final api = AuthApi(
        client: MockClient((_) async {
          throw http.ClientException('Connection refused');
        }),
      );

      await expectLater(
        api.cadastrarCliente(const {}),
        throwsA(
          isA<AuthApiException>().having(
            (erro) => erro.message,
            'message',
            contains('${ApiConfig.baseUrl}/auth/cadastro'),
          ),
        ),
      );
    },
  );

  test('default API URL targets the hosted Flask backend', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'servidor-production-4e0d.up.railway.app');
      expect(request.url.scheme, 'https');
      return http.Response(
        jsonEncode({
          'tipo_usuario': 'cliente',
          'access_token': 'test-token',
          'usuario': {'id': 12, 'nome': 'Ana', 'email': 'ana@example.com'},
        }),
        200,
      );
    });
    final api = AuthApi(client: client);

    await api.login(email: 'ana@example.com', senha: 'senha-segura');
  });

  test('checkServerStatus accepts the healthy Flask status response', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/status');
      expect(request.headers['content-type'], 'application/json');
      return http.Response(jsonEncode({'status': 'ok'}), 200);
    });
    final api = AuthApi(client: client);

    await api.checkServerStatus();
  });

  test('checkServerStatus reports unexpected status codes', () async {
    final api = AuthApi(
      client: MockClient(
        (_) async => http.Response(jsonEncode({'error': 'indisponível'}), 503),
      ),
    );

    await expectLater(
      api.checkServerStatus(),
      throwsA(
        isA<AuthApiException>().having(
          (erro) => erro.message,
          'message',
          'O servidor retornou o status HTTP 503.',
        ),
      ),
    );
  });
}
