import 'package:aplicacao_loca_ja/data/documentos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validarCpf', () {
    test('aceita CPF com digitos verificadores corretos', () {
      expect(validarCpf('529.982.247-25'), isNull);
      expect(validarCpf('12345678909'), isNull);
    });

    test('rejeita CPF com todos os digitos iguais', () {
      expect(validarCpf('111.111.111-11'), isNotNull);
      expect(validarCpf('00000000000'), isNotNull);
    });

    test('rejeita CPF com digito verificador errado', () {
      expect(validarCpf('529.982.247-26'), isNotNull);
    });

    test('rejeita tamanho errado ou vazio', () {
      expect(validarCpf('529982247'), isNotNull);
      expect(validarCpf(''), isNotNull);
      expect(validarCpf(null), isNotNull);
    });
  });

  group('validarCnh', () {
    test('aceita numero de registro com 11 digitos e verificadores corretos',
        () {
      expect(validarCnh('02345678929'), isNull);
      expect(validarCnh('12345678900'), isNull);
    });

    test('rejeita numero com menos de 11 digitos', () {
      expect(validarCnh('0234567892'), isNotNull);
      expect(validarCnh('1234'), isNotNull);
    });

    test('rejeita CNH com digito verificador errado', () {
      expect(validarCnh('02345678930'), isNotNull);
      expect(validarCnh('02345678928'), isNotNull);
    });

    test('rejeita CNH com todos os digitos iguais', () {
      expect(validarCnh('11111111111'), isNotNull);
    });

    test('rejeita vazio ou nulo', () {
      expect(validarCnh(''), isNotNull);
      expect(validarCnh(null), isNotNull);
    });
  });

  group('dataBrasileira', () {
    test('interpreta dd/mm/aaaa valido', () {
      final data = dataBrasileira('05/02/2026');
      expect(data, isNotNull);
      expect(data!.day, 5);
      expect(data.month, 2);
      expect(data.year, 2026);
    });

    test('rejeita dia/mes inexistente e formato errado', () {
      expect(dataBrasileira('30/02/2026'), isNull);
      expect(dataBrasileira('2026-02-05'), isNull);
      expect(dataBrasileira(''), isNull);
      expect(dataBrasileira(null), isNull);
    });
  });
}
