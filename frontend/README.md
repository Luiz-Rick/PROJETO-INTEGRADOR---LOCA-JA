# LocaJá

Aplicativo Flutter para locação de motos.

## Executar

Nesta pasta, execute:

```sh
flutter pub get
flutter run
```

O ponto de entrada principal é `lib/main.dart`.

## API Flask e banco separado

O login e o cadastro de clientes usam os endpoints `/auth/login` e
`/auth/cadastro` do backend Flask hospedado em
`https://servidor-production-dc97.up.railway.app`. A URL centralizada está em
`lib/config/api_config.dart` e pode ser substituída sem alterar o código:

```powershell
flutter run --dart-define=LOCAJA_API_URL=http://127.0.0.1:5000
```

Para verificar a conectividade antes de uma operação, use o serviço HTTP
compartilhado:

```dart
try {
  await authApi.checkServerStatus();
  // API disponível.
} on AuthApiException catch (erro) {
  // Trate conexão recusada, timeout ou status HTTP diferente de 200.
  debugPrint(erro.message);
}
```

O back-end e o banco não usam credenciais do repositório. Para executar o
back-end localmente:

```powershell
cd ..\backend
Copy-Item .env.example .env
# Edite .env com os dados do MySQL e gere chaves JWT próprias.
python -m pip install -r requirements.txt
python app.py
```

O arquivo `backend/.env` é local e está no `.gitignore`. O dump
`../database/loca_ja.sql` pertence ao repositório separado do banco; importe-o diretamente no
MySQL do ambiente do back-end. Em produção, configure as mesmas variáveis no
serviço que hospeda o Flask, sem copiar `.env` para o Flutter.

Para executar o app:
```powershell
flutter pub get
flutter run
```

O cadastro salva os dados básicos do cliente e os contatos de emergência na
tabela `cliente`, além do endereço na tabela `endereco` e da CNH na tabela
`registro_habilitacao`, todos ligados pelo ID do cliente. Após o cadastro, o
app envia as três fotos para `/auth/fotos/<id_cliente>` como multipart. O Flask
armazena os arquivos em `uploads/clientes/<id_cliente>/`, com os nomes
`frente_cnh.jpg`, `verso_cnh.jpg` e `rosto.jpg`. Os caminhos ainda não são
persistidos no banco.

## Organização

```text
lib/
	main.dart                 Inicialização do aplicativo
	app/                      Aplicação e navegação entre páginas
	data/                     Dados usados pelas telas
	pages/                    Telas do aplicativo
	theme/                    Tema visual compartilhado
	widgets/site/             Componentes reutilizados do site
assets/images/              Imagens utilizadas pelo aplicativo
docs/                       Documentos do projeto
test/                       Testes Flutter
web/, android/, ios/, ...   Arquivos das plataformas Flutter
```

O perfil do cliente reúne a visão geral da conta, aluguéis, pagamentos, dados
pessoais e segurança. Login e cadastro usam a API. Depois do login, o token
JWT é mantido somente em memória e a seção de aluguéis consulta
`GET /locacoes`; sem uma sessão remota válida, o app continua no modo
demonstrativo para não quebrar os testes e o uso offline.

Na simulação, a etapa **Condutor** consulta `GET /auth/me` quando existe uma
sessão de cliente autenticada e preenche automaticamente nome, CPF, CNH,
telefone e cidade. Os campos continuam editáveis e o preenchimento não
substitui uma cidade que já foi escolhida na busca.

Contratos usam o esquema consolidado de `../database/loca_ja.sql`:

- `GET /locacoes`: lista somente os contratos do cliente autenticado ou todos
  para funcionário;
- `POST /locacoes`: cria um contrato para cliente autenticado ou para o
  cliente informado por funcionário;
- `PUT /locacoes/<id>/status`: alteração de status exclusiva para funcionário.

Todas essas rotas exigem `Authorization: Bearer <token>`. O banco permanece
acessível apenas pelo back-end; o Flutter nunca recebe usuário ou senha do
MySQL.

O formulário de cadastro envia os dados suportados pelo esquema do backend e
armazena as fotos enviadas na pasta local do cliente. A fila de análise do
painel administrativo permanece demonstrativa e em memória no app.

## Convenções atuais

- Mantenha telas em `lib/pages/`, dados compartilhados em `lib/data/` e
	componentes reutilizáveis em `lib/widgets/`.
- Importe arquivos Dart usando os caminhos relativos já adotados no projeto.
- Preserve os caminhos de `assets/images/` ao adicionar ou mover imagens, pois
	essa pasta está declarada em `pubspec.yaml`.
