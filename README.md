# LocaJá

Aplicação Flutter Web do projeto LocaJá. A API Flask e o banco MySQL são
mantidos em repositório separado para facilitar a publicação e o controle de
acesso:

```text
  frontend/  Aplicativo Flutter e seus projetos de plataforma
```

## Executar localmente

### Frontend

```powershell
Set-Location frontend
flutter pub get
flutter run
```

Para apontar para uma API local:

```powershell
flutter run --dart-define=LOCAJA_API_URL=http://127.0.0.1:5000
```

## Orientações

As instruções específicas do aplicativo estão em
[frontend/README.md](frontend/README.md). O backend é consumido pela URL
configurada em `frontend/lib/config/api_config.dart` e suas credenciais não
fazem parte deste repositório.
