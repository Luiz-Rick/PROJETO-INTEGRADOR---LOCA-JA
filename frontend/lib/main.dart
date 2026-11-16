import 'package:flutter/material.dart';

import 'app/locaja_app.dart';
import 'data/app_repository.dart';
import 'data/auth_api.dart';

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
  }
  runApp(LocaJaApp(repository: appRepository));
}
