// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

const _chave = 'locaja_token_sessao';
String? lerTokenSessao() {
  try {
    return html.window.sessionStorage[_chave];
  } catch (_) {
    return null;
  }
}

void salvarTokenSessao(String token) {
  try {
    html.window.sessionStorage[_chave] = token;
  } catch (_) {
    /* armazenamento bloqueado */
  }
}

void removerTokenSessao() {
  try {
    html.window.sessionStorage.remove(_chave);
  } catch (_) {
    /* armazenamento bloqueado */
  }
}
