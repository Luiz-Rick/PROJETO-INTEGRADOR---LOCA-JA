import 'dart:convert';
import 'dart:typed_data';

import 'package:aplicacao_loca_ja/config/api_config.dart';
import 'package:aplicacao_loca_ja/data/auth_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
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
          jsonEncode({'id_cliente': 23, 'message': 'Cliente cadastrado'}),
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
