import 'package:web/web.dart' as web;

import 'local_store.dart';

/// Implementação para a Web (localStorage do navegador). Usada apenas quando
/// o app é compilado para a plataforma web; nos demais alvos o
/// [WebLocalStoreStub] é selecionado por import condicional.
class WebLocalStore implements LocalStore {
  const WebLocalStore();

  static const _prefixo = 'locaja.';

  String _chave(String key) => _prefixo + key;

  @override
  Future<void> set(String key, String? value) async {
    try {
      if (value == null) {
        web.window.localStorage.removeItem(_chave(key));
      } else {
        web.window.localStorage.setItem(_chave(key), value);
      }
    } on web.DOMException {
      // Armazenamento indisponível (modo privado/cota): segue sem persistir.
    }
  }

  @override
  Future<String?> get(String key) async => web.window.localStorage.getItem(_chave(key));

  @override
  Future<void> remove(String key) => set(key, null);
}
