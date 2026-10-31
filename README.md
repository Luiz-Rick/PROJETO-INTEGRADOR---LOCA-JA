# LocaJá

Workspace com os três componentes do projeto, mantidos em repositórios Git
independentes para facilitar a identificação, o versionamento e a publicação:

```text
frontend/  Aplicativo Flutter e seus projetos de plataforma
backend/   API Flask, rotas e testes do servidor
database/  Scripts e documentação do banco de dados
docs/      Documentos compartilhados do projeto
```

## Repositórios

Cada pasta de componente possui seu próprio diretório `.git`. Configure o
remoto de cada uma separadamente:

```powershell
git -C frontend remote add origin <url-do-repositorio-do-frontend>
git -C backend remote -v
git -C database remote add origin <url-do-repositorio-do-banco>
```

O repositório do backend já existia e foi preservado durante a reorganização.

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

### Backend

```powershell
Set-Location backend
Copy-Item .env.example .env
python -m pip install -r requirements.txt
python app.py
```

Edite `backend/.env` com os valores locais. Esse arquivo não deve ser
versionado.

### Banco de dados

Consulte [database/README.md](database/README.md) para importar o esquema e
configurar o banco usado pelo backend.

## Documentação

As instruções específicas do aplicativo estão em
[frontend/README.md](frontend/README.md). Os documentos de negócio
permanecem em [docs/](docs/).
