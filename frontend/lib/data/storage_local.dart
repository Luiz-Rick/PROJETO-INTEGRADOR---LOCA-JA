/// Ponto de entrada único da persistência local.
///
/// Mantém o caminho de import estável (`storage_local.dart`) enquanto as
/// implementações vivem em arquivos dedicados. A [WebLocalStore] é escolhida
/// por import condicional: a versão real (localStorage) só compila para a
/// plataforma web; nos demais alvos entra o stub sem efeito.
library;

export 'local_store.dart';
export 'web_local_store_stub.dart'
    if (dart.library.js_util) 'web_local_store_impl.dart';
