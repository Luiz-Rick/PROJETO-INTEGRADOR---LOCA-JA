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
`https://servidor-production-4e0d.up.railway.app`. A URL centralizada está em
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

O back-end e o banco não usam credenciais do repositório. O backend oficial
fica no repositório separado `LOCA JA SERV`. Para apontar o Flutter para uma
API local:

```powershell
flutter run --dart-define=LOCAJA_API_URL=http://127.0.0.1:5000
```

Configure as variáveis do backend no serviço que hospeda o Flask, sem copiar
`.env` ou credenciais para o Flutter. O endpoint `/api/status` valida a API e
o banco MySQL.

Para executar o app:
```powershell
flutter pub get
flutter run
```

O cadastro grava os dados pessoais, endereço, CNH e contatos de emergência na
tabela consolidada `cliente` com status inicial `PENDENTE`. Após o cadastro, o
app envia as três fotos para `/auth/fotos/<id_cliente>` como multipart. Em
produção, o Flask armazena os arquivos no Firebase Storage; armazenamento local
é reservado aos testes.

Administradores autenticados usam `/admin/cadastros` para revisar a fila e
`/admin/cadastros/<id>/status` para aprovar ou rejeitar. O dashboard usa
`/admin/dashboard`, que calcula vendas, receita, motos e vendedores diretamente
no MySQL.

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

Contratos usam o esquema consolidado do repositório de banco:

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
painel administrativo é carregada do backend protegido e permite aprovar ou
rejeitar os cadastros pendentes.

## Convenções atuais

- Mantenha telas em `lib/pages/`, dados compartilhados em `lib/data/` e
	componentes reutilizáveis em `lib/widgets/`.
- Importe arquivos Dart usando os caminhos relativos já adotados no projeto.
- Preserve os caminhos de `assets/images/` ao adicionar ou mover imagens, pois
	essa pasta está declarada em `pubspec.yaml`.
