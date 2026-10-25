import 'package:flutter/material.dart';

import 'app/locaja_app.dart';
import 'data/app_repository.dart';

void main() {
  runApp(LocaJaApp(repository: appRepository));
}
