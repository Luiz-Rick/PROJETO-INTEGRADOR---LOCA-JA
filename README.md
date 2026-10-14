# LocaJá

Aplicativo Flutter para locação de motos.

## Executar

Na raiz do projeto, execute:

```sh
flutter pub get
flutter run
```

O ponto de entrada principal é `lib/main.dart`.

## API Flask (login e cadastro)

O login e o cadastro de clientes usam os endpoints `/auth/login` e
`/auth/cadastro` do backend Flask. Para executar o app no emulador Android,
inicie o backend na pasta do projeto Flask:

```powershell
C:\PYTHONFLASK\venv\Scripts\python.exe -m flask --app app run --host 0.0.0.0 --port 5000
```

Em outro terminal, na pasta deste projeto Flutter. No Windows/Desktop, basta:

```powershell
flutter pub get
flutter run
```

Por padrão, Windows/Desktop usa `http://127.0.0.1:5000`; o emulador Android usa
`http://10.0.2.2:5000`. Em um celular físico, informe o endereço IP local do
computador, mantendo os dois dispositivos na mesma rede, por exemplo:
`flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000`. A URL também
pode ser alterada com `API_BASE_URL`.
O tráfego HTTP está habilitado para desenvolvimento local; use HTTPS antes de
distribuir o aplicativo.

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
pessoais e segurança. Login e cadastro usam a API; contratos, pagamentos e
outras funções do perfil permanecem demonstrativos.

O formulário de cadastro envia os dados suportados pelo esquema do backend e
armazena as fotos enviadas na pasta local do cliente. A fila de análise do
painel administrativo permanece demonstrativa e em memória no app.

## Convenções atuais

- Mantenha telas em `lib/pages/`, dados compartilhados em `lib/data/` e
	componentes reutilizáveis em `lib/widgets/`.
- Importe arquivos Dart usando os caminhos relativos já adotados no projeto.
- Preserve os caminhos de `assets/images/` ao adicionar ou mover imagens, pois
	essa pasta está declarada em `pubspec.yaml`.
