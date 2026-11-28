import 'dart:convert';

import 'package:aplicacao_loca_ja/data/repositorio_aplicacao.dart';
import 'package:aplicacao_loca_ja/data/api_autenticacao.dart';
import 'package:aplicacao_loca_ja/data/motos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'remote motorcycle changes replace stale catalog entries everywhere',
    () async {
      final api = AuthApi(
        baseUrl: 'https://api.example.test',
        client: MockClient((request) async {
          expect(request.url.path, '/catalogo-motos');
          return http.Response(
            jsonEncode({
              'anuncios': [
                {
                  'id': 'cg-160',
                  'nome': 'CG 160 publicada',
                  'categoria': 'Urbana',
                  'cilindrada': '160cc',
                  'cambio': 'Manual',
                  'consumo': '40 km/l',
                  'precoDia': 89,
                  'imagem': 'assets/images/cg160.jpg',
                  'anoFabricacao': 2026,
                  'descricao': 'Anuncio atualizado no servidor.',
                  'indicacao': 'Uso urbano.',
                  'destaque': null,
                  'disponivelParaAluguel': true,
                  'quantidadeTotal': 4,
                  'quantidadeDisponivel': 2,
                  'quantidadeReservada': 1,
                  'quantidadeLocada': 1,
                  'quantidadeManutencao': 0,
                  'ativo': true,
                },
              ],
            }),
            200,
          );
        }),
      );
      final repository = LocalDemoRepository(anunciosApi: api);

      await repository.atualizarCatalogoMotos();
      expect(
        repository.motos.firstWhere((moto) => moto.id == 'cg-160').nome,
        'CG 160 publicada',
      );
      final publicada = repository.motos.firstWhere(
        (moto) => moto.id == 'cg-160',
      );
      expect(publicada.quantidadeTotal, 4);
      expect(publicada.quantidadeDisponivel, 2);
      expect(publicada.quantidadeReservada, 1);
      expect(publicada.quantidadeLocada, 1);

      repository.atualizarMoto(
        const Moto(
          id: 'cg-160',
          nome: 'CG 160 alterada no painel',
          categoria: 'Urbana',
          cilindrada: '160cc',
          cambio: 'Manual',
          consumo: '41 km/l',
          precoDia: 99,
          imagem: 'assets/images/cg160.jpg',
          anoFabricacao: 2026,
          descricao: 'Versao salva pelo administrador.',
          indicacao: 'Uso urbano.',
        ),
      );
      expect(
        repository.motos.firstWhere((moto) => moto.id == 'cg-160').nome,
        'CG 160 alterada no painel',
      );

      repository.removerMoto('cg-160');
      expect(repository.motos.any((moto) => moto.id == 'cg-160'), isFalse);
    },
  );
}
