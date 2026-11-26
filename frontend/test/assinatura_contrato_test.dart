import 'dart:convert';
import 'dart:typed_data';

import 'package:aplicacao_loca_ja/data/api_autenticacao.dart';
import 'package:aplicacao_loca_ja/data/contratos_api.dart';
import 'package:aplicacao_loca_ja/pages/assinatura_contrato_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'reserva envia anúncio e período, sem preço ou identidade controlados pelo cliente',
    () async {
      final api = ContratosApi(
        auth: AuthApi(
          client: MockClient((request) async {
            expect(request.url.path, '/reservas');
            final data = jsonDecode(request.body) as Map;
            expect(data.keys.toSet(), {
              'id_anuncio',
              'data_hora_inicio',
              'data_hora_devolucao_prevista',
            });
            return http.Response(
              jsonEncode({
                'reserva': {
                  'id_locacao': 1,
                  'codigo_contrato': 'LOC-1',
                  'id_cliente': 2,
                  'id_motocicleta': 3,
                  'data_hora_inicio': '2030-01-01',
                  'data_hora_devolucao_prevista': '2030-01-03',
                  'valor_base_locacao': '159.80',
                  'quantidade_diarias': 2,
                  'status_locacao': 'RESERVA_PENDENTE',
                },
              }),
              201,
            );
          }),
        ),
      );
      final result = await api.reservar(
        anuncioId: 'cg-160',
        inicio: DateTime.utc(2030),
        devolucao: DateTime.utc(2030, 1, 3),
      );
      expect(result.valorBase, 159.80);
    },
  );

  test(
    'aceite envia hash do documento e evidências sem afirmar aprovação facial',
    () async {
      final api = ContratosApi(
        auth: AuthApi(
          client: MockClient((request) async {
            final data = jsonDecode(request.body) as Map;
            expect(data['sha256_documento'], 'hash-do-pdf');
            expect(data['foto_base64'], base64Encode([1, 2, 3]));
            expect(data['aceito'], true);
            expect(data.containsKey('aprovado'), false);
            expect(data.containsKey('senha_hash'), false);
            expect(data['tipo_assinatura'], 'DESENHADA');
            return http.Response('{"assinatura":{"status":"EM_ANALISE"}}', 202);
          }),
        ),
      );
      final signature = await api.assinar(
        documentoId: 'documento',
        hash: 'hash-do-pdf',
        senha: 'senha',
        foto: Uint8List.fromList([1, 2, 3]),
        localizacao: {'latitude': -7.1},
        aceito: true,
      );
      expect(signature['status'], 'EM_ANALISE');
    },
  );

  test('assinatura digitada envia o nome e o tipo adotado', () async {
    final api = ContratosApi(
      auth: AuthApi(
        client: MockClient((request) async {
          final data = jsonDecode(request.body) as Map;
          expect(data['tipo_assinatura'], 'DIGITADA');
          expect(data['nome_assinatura'], 'Maria da Silva');
          expect(data['assinatura_manuscrita_base64'], base64Encode([1, 2, 3]));
          return http.Response('{"assinatura":{"status":"EM_ANALISE"}}', 202);
        }),
      ),
    );

    await api.assinar(
      documentoId: 'documento',
      hash: 'hash-do-pdf',
      senha: 'senha',
      foto: Uint8List.fromList([4, 5, 6]),
      assinaturaManuscrita: Uint8List.fromList([1, 2, 3]),
      tipoAssinatura: 'DIGITADA',
      nomeAssinatura: 'Maria da Silva',
      localizacao: {'latitude': -7.1},
      aceito: true,
    );
  });

  testWidgets('cliente pode adotar, limpar e voltar a desenhar assinatura', (
    tester,
  ) async {
    final api = ContratosApi(
      auth: AuthApi(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'documento': {
                'id_documento': 'documento',
                'sha256_documento': 'hash-do-pdf',
                'nome_assinante': 'Maria da Silva',
                'texto': 'Conteúdo individual obtido do banco',
                'aceite': 'Li e aceito o documento.',
                'assinatura': null,
              },
            }),
            200,
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: AssinaturaContratoPage(locacaoId: 1, api: api)),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Adotar'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Adotar'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(
            find.widgetWithText(TextFormField, 'Seu nome para assinar'),
          )
          .controller!
          .text,
      'Maria da Silva',
    );
    await tester.tap(find.text('Adotar assinatura'));
    await tester.pumpAndSettle();
    expect(find.text('Maria da Silva'), findsOneWidget);

    await tester.tap(find.text('Limpar assinatura'));
    await tester.pumpAndSettle();
    expect(find.text('Maria da Silva'), findsNothing);

    await tester.tap(find.text('Adotar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adotar assinatura'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assinar'));
    await tester.pumpAndSettle();
    expect(find.text('Maria da Silva'), findsNothing);
  });

  for (final status in ['EM_ANALISE', 'ASSINADO']) {
    testWidgets('contrato $status não permite reenviar assinatura', (
      tester,
    ) async {
      final api = ContratosApi(
        auth: AuthApi(
          client: MockClient(
            (request) async => http.Response(
              jsonEncode({
                'documento': {
                  'id_documento': 'documento',
                  'sha256_documento': 'hash-do-pdf',
                  'texto': 'Conteúdo individual obtido do banco',
                  'aceite': 'Li e aceito o documento.',
                  'assinatura': {'status': status},
                },
              }),
              200,
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(home: AssinaturaContratoPage(locacaoId: 1, api: api)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Contrato de locação'), findsOneWidget);
      expect(find.text('Enviar aceite para análise facial'), findsNothing);
      expect(
        find.text(
          status == 'ASSINADO'
              ? 'Contrato assinado e validado'
              : 'Aceite recebido — análise facial pendente',
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('falha de emissão explica a necessidade de completar os dados', (
    tester,
  ) async {
    final api = ContratosApi(
      auth: AuthApi(
        client: MockClient(
          (request) async => http.Response(
            '{"error":"Complete o cadastro da locadora."}',
            409,
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: AssinaturaContratoPage(locacaoId: 1, api: api)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Complete o cadastro da locadora.'), findsOneWidget);
    expect(find.text('Enviar aceite para análise facial'), findsNothing);
  });
}
