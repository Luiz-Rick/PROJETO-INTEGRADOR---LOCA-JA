class ApiConfig {
  const ApiConfig._();

  /// Definida fora do código com `--dart-define=LOCAJA_API_URL=...`.
  /// O fallback mantém o ambiente publicado atual funcionando.
  static const baseUrl = String.fromEnvironment(
    'LOCAJA_API_URL',
    defaultValue: 'https://servidor-production-4e0d.up.railway.app',
  );
}
