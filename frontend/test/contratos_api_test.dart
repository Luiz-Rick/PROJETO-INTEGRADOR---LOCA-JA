import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:aplicacao_loca_ja/data/api_autenticacao.dart';
import 'package:aplicacao_loca_ja/data/repositorio_aplicacao.dart';
import 'package:aplicacao_loca_ja/data/contratos_api.dart';
import 'package:aplicacao_loca_ja/data/motos.dart';

void main() {
  test('contrato interpreta decimal exato transportado como string', () {
    final contrato = Contrato.fromJson({
      'id_locacao': 1,
      'codigo_contrato': 'LOC-1',
      'id_cliente': 2,
      'id_motocicleta': 3,
      'data_hora_inicio': '2030-01-01T09:00:00',
      'data_hora_devolucao_prevista': '2030-01-03T09:00:00',
      'valor_base_locacao': '159.80',
      'quantidade_diarias': 2,
      'status_locacao': 'RESERVA_CONFIRMADA',
      'documento_emitido': 1,
    });
    expect(contrato.valorBase, 159.80);
    expect(contrato.documentoEmitido, isTrue);
  });
  test(
    'contrato tolera ids, flags e quantidade vindos como strings do MySQL',
    () {
      final contrato = Contrato.fromJson({
        'id_locacao': '12',
        'codigo_contrato': 'LOC-12',
        'id_cliente': '4',
        'id_motocicleta': '9',
        'data_hora_inicio': '2030-01-01T09:00:00',
        'data_hora_devolucao_prevista': '2030-01-03T09:00:00',
        'valor_base_locacao': '159.80',
        'quantidade_diarias': '2',
        'status_locacao': 'RESERVA_PENDENTE',
        'documento_emitido': '1',
        'contrato_assinado': 'true',
      });
      expect(contrato.id, 12);
      expect(contrato.quantidadeDiarias, 2);
      expect(contrato.documentoEmitido, isTrue);
      expect(contrato.contratoAssinado, isTrue);
    },
  );
  test('catalogo preserva os centavos do backend', () {
    final moto = motoFromJson({'id': 'a', 'nome': 'Moto', 'precoDia': '79.90'});
    expect(moto.precoDia, 79.90);
    expect(formatarPreco(moto.precoDia), 'R\$ 79,90');
  });
  test('login rejeita resposta sem token', () async {
    final api = AuthApi(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'tipo_usuario': 'cliente',
            'usuario': {'id': 1, 'nome': 'Cliente', 'email': 'a@example.test'},
          }),
          200,
        ),
      ),
    );
    await expectLater(
      api.login(email: 'a@example.test', senha: 'senha'),
      throwsA(isA<AuthApiException>()),
    );
    expect(api.autenticado, isFalse);
  });
  test('logout envia JWT antes de limpar a sessao', () async {
    var revogou = false;
    final api = AuthApi(
      client: MockClient((request) async {
        if (request.url.path == '/auth/login') {
          return http.Response(
            jsonEncode({
              'tipo_usuario': 'cliente',
              'access_token': 'jwt-test',
              'usuario': {
                'id': 1,
                'nome': 'Cliente',
                'email': 'a@example.test',
              },
            }),
            200,
          );
        }
        expect(request.url.path, '/auth/logout');
        expect(request.headers['authorization'], 'Bearer jwt-test');
        revogou = true;
        return http.Response('{"message":"Sessão encerrada"}', 200);
      }),
    );
    await api.login(email: 'a@example.test', senha: 'senha');
    await api.sair();
    expect(revogou, isTrue);
    expect(api.autenticado, isFalse);
  });
}
