import 'package:flutter/material.dart';

import 'app/locaja_app.dart';
import 'data/repositorio_aplicacao.dart';
import 'data/api_autenticacao.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final usuario = await authApi.restaurarSessao();
  if (usuario != null) {
    appRepository.iniciarSessao(
      usuario.tipo == TipoUsuario.cliente
          ? PerfilAcesso.cliente
          : usuario.perfilFuncionario == PerfilFuncionario.administrador
          ? PerfilAcesso.administrador
          : PerfilAcesso.vendedor,
      usuario.email,
    );
  }
  runApp(LocaJaApp(repository: appRepository));
}
