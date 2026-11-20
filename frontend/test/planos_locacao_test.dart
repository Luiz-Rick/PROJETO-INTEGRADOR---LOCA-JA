import 'package:aplicacao_loca_ja/data/repositorio_aplicacao.dart';
import 'package:aplicacao_loca_ja/data/motos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const moto = Moto(
    id: 'moto-teste',
    nome: 'Moto teste',
    categoria: 'Urbana',
    cilindrada: '160cc',
    cambio: 'Manual',
    consumo: '35 km/l',
    precoDia: 100,
    marca: 'Honda',
    precoSemanal: 500,
    precoMensal: 1000,
    imagem: 'assets/images/cg160.jpg',
    anoFabricacao: 2024,
    sincronizadaBanco: true,
  );

  group('ComposicaoPlanoLocacao', () {
    test('compõe 10 dias como um plano semanal e três diárias', () {
      final plano = ComposicaoPlanoLocacao.deDias(10);

      expect(plano.descricao, '1 plano semanal + 3 diárias');
      expect(plano.calcularTotal(moto), 800);
    });

    test('compõe 14 dias como dois planos semanais, sem plano fracionado', () {
      final plano = ComposicaoPlanoLocacao.deDias(14);

      expect(plano.descricao, '2 planos semanais');
      expect(plano.calcularTotal(moto), 1000);
    });

    test('compõe 30 dias com o preço mensal cadastrado', () {
      final plano = ComposicaoPlanoLocacao.deDias(30);

      expect(plano.descricao, '1 plano mensal');
      expect(plano.calcularTotal(moto), 1000);
    });

    test('compõe 37 dias como um plano mensal e um semanal', () {
      final plano = ComposicaoPlanoLocacao.deDias(37);

      expect(plano.descricao, '1 plano mensal + 1 plano semanal');
      expect(plano.calcularTotal(moto), 1500);
    });

    test('compõe 38 dias com um plano mensal, semanal e uma diária', () {
      final plano = ComposicaoPlanoLocacao.deDias(38);

      expect(plano.descricao, '1 plano mensal + 1 plano semanal + 1 diária');
      expect(plano.calcularTotal(moto), 1600);
    });

    test('usa os descontos anteriores em motos sem preços de pacote', () {
      const motoAntiga = Moto(
        id: 'moto-antiga',
        nome: 'Moto antiga',
        categoria: 'Urbana',
        cilindrada: '160cc',
        cambio: 'Manual',
        consumo: '35 km/l',
        precoDia: 100,
        imagem: 'assets/images/cg160.jpg',
      );

      expect(motoAntiga.valorSemanal, 630);
      expect(motoAntiga.valorMensal, 2250);
    });
  });

  test('persiste os preços semanal e mensal da moto', () {
    final restaurada = motoFromJson(motoToJson(moto));

    expect(restaurada.precoSemanal, 500);
    expect(restaurada.precoMensal, 1000);
    expect(restaurada.marca, 'Honda');
    expect(restaurada.anoFabricacao, 2024);
    expect(restaurada.sincronizadaBanco, isTrue);
  });

  test('monta payload de anúncio com marca e ano, sem dados locais', () {
    final payload = motoToAnuncioJson(moto);

    expect(payload['marca'], 'Honda');
    expect(payload['anoFabricacao'], 2024);
    expect(payload.containsKey('precoSemanal'), isFalse);
    expect(payload.containsKey('precoMensal'), isFalse);
    expect(payload.containsKey('sincronizadaBanco'), isFalse);
  });

  test('lê registros antigos sem preços de pacote', () {
    final restaurada = motoFromJson({
      'id': 'moto-antiga',
      'nome': 'Moto antiga',
      'precoDia': 100,
      'imagem': 'assets/images/cg160.jpg',
    });

    expect(restaurada.precoSemanal, 0);
    expect(restaurada.precoMensal, 0);
    expect(restaurada.marca, isEmpty);
    expect(restaurada.sincronizadaBanco, isFalse);
    expect(restaurada.valorSemanal, 630);
    expect(restaurada.valorMensal, 2250);
  });
}
