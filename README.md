# LocaJá

Aplicativo Flutter para locação de motos.

## Executar

Na raiz do projeto, execute:

```sh
flutter pub get
flutter run
```

O ponto de entrada principal é `lib/main.dart`.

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
pessoais e segurança. As funções que dependem de autenticação, contratos ou
pagamentos permanecem demonstrativas até a integração do backend.

O formulário de cadastro de cliente adiciona uma solicitação temporária à fila
de análise do painel administrativo, incluindo dados e imagens selecionadas no
dispositivo. Aprovação e recusa são apenas demonstrativas e ficam em memória;
verificação documental, armazenamento seguro e criação real de contas dependem
do backend.

## Convenções atuais

- Mantenha telas em `lib/pages/`, dados compartilhados em `lib/data/` e
	componentes reutilizáveis em `lib/widgets/`.
- Importe arquivos Dart usando os caminhos relativos já adotados no projeto.
- Preserve os caminhos de `assets/images/` ao adicionar ou mover imagens, pois
	essa pasta está declarada em `pubspec.yaml`.
