import 'local_store.dart';

/// Versão sem efeito para plataformas que não possuem `localStorage`
/// (nativos e testes na VM). O app só instancia [WebLocalStore] em `kIsWeb`,
/// então o stub nunca executa aqui — ele existe para o código compilar.
class WebLocalStore implements LocalStore {
  const WebLocalStore();

  @override
  Future<void> set(String key, String? value) async {}

  @override
  Future<String?> get(String key) async => null;

  @override
  Future<void> remove(String key) async {}
}
