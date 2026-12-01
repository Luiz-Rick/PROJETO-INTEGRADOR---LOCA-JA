import 'package:flutter/material.dart';

import 'app/locaja_app.dart';
import 'data/repositorio_aplicacao.dart';
import 'data/api_autenticacao.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final usuario = await authApi.restaurarSessao();
  if (usuario != null &&
      (usuario.tipo == TipoUsuario.cliente ||
          usuario.perfilFuncionario == PerfilFuncionario.administrador)) {
    appRepository.iniciarSessao(
      usuario.tipo == TipoUsuario.cliente
          ? PerfilAcesso.cliente
          : PerfilAcesso.administrador,
      usuario.email,
    );
  } else {
    // O papel salvo no armazenamento local nunca é uma autorização. Se o JWT
    // não foi validado pelo backend, descarta também esse estado de interface.
    appRepository.encerrarSessao();
  }
  runApp(LocaJaApp(repository: appRepository));
}
