import 'package:shared_preferences/shared_preferences.dart';

/// Abstração de armazenamento local usada para persistir a sessão,
/// a frota customizada e a fila de cadastros entre recargas da página.
abstract class LocalStore {
  Future<void> set(String key, String? value);

  Future<String?> get(String key);

  Future<void> remove(String key);
}

/// Implementação para nativos via `shared_preferences`.
class PreferencesLocalStore implements LocalStore {
  const PreferencesLocalStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> set(String key, String? value) async {
    if (value == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, value);
    }
  }

  @override
  Future<String?> get(String key) async => _prefs.getString(key);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
