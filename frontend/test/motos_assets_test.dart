import 'package:aplicacao_loca_ja/data/motos.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('todas as imagens das motos existem nos assets', () async {
    for (final moto in motos) {
      await rootBundle.load(moto.imagem);
    }
  });
}
