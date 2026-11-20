# Guia dos arquivos do LocaJá

O projeto tem duas partes: o aplicativo Flutter, que mostra as telas, e o servidor Python, que valida as operações e acessa o banco MySQL.

## Aplicativo Flutter

- `lib/main.dart`: inicia o aplicativo e tenta restaurar a sessão.
- `lib/app/locaja_app.dart`: organiza as rotas, as telas e as permissões de acesso.
- `lib/data/api_autenticacao.dart`: comunica login, perfil, senha e outras operações autenticadas com o servidor.
- `lib/data/repositorio_aplicacao.dart`: mantém os dados apresentados nas telas, como catálogo e sessão.
- `lib/data/contratos_api.dart`: envia reservas e solicita documentos e assinaturas ao servidor.
- `lib/data/documentos.dart`: valida documentos e dados informados nos formulários.
- `lib/pages/simulacao_page.dart`: calcula a simulação e solicita a reserva.
- `lib/pages/assinatura_contrato_page.dart`: exibe o contrato e coleta assinatura, foto e localização.
- `lib/pages/gestao_contratos_page.dart`: permite preparar contratos e revisar assinaturas.
- `lib/pages/gestao_frota_admin_page.dart`: cadastra unidades da frota e administradores.
- `lib/pages/painel_admin_page.dart`: apresenta o painel e gerencia anúncios de motos.
- `lib/pages/perfil_cliente_page.dart`: apresenta os dados e as opções da conta do cliente.
- `lib/widgets/`: contém componentes de interface compartilhados entre telas.
- `test/`: reúne os testes do aplicativo.

## Servidor Python: pasta `LOCA JA SERV`

- `app.py`: cria o servidor Flask, registra as rotas e configura respostas e segurança.
- `config.py`: lê e valida as configurações do ambiente.
- `database.py`: abre conexões e executa operações no MySQL.
- `routes/autenticacao.py`: implementa login, recuperação de senha e dados da sessão.
- `routes/fotos_cadastro.py`: recebe documentos e fotos do cadastro do cliente.
- `routes/modelos_motocicletas.py`: gerencia os modelos de motos.
- `routes/motocicleta.py` e `routes/anuncios_motos.py`: tratam, respectivamente, as unidades físicas e os anúncios.
- `routes/reservas.py` e `services/locacao.py`: recebem reservas e aplicam regras de disponibilidade, datas e valores.
- `routes/contratos.py` e `services/contratos.py`: disponibilizam e processam a emissão, o aceite e a análise dos contratos.
- `services/documento_contrato.py`: monta o PDF do contrato.
- `services/cofre_contratos.py`: cifra e valida a integridade dos documentos e evidências.
- `services/envio_email_contrato.py`: processa o envio dos contratos por e-mail.
- `templates/contratos/locacao_v1.html`: contém a minuta utilizada para gerar os contratos.
- `routes/admin.py`: reúne operações administrativas, incluindo a gestão da frota.
- `tests/`: contém os testes do servidor; alguns precisam de um banco MySQL isolado.
- `database/`: contém o esquema e as migrações do banco em um repositório separado.

Nomes como `main.dart`, `app.py`, `Dockerfile`, `pubspec.yaml` e arquivos de configuração das plataformas foram mantidos por serem convenções ou pontos de entrada usados pelas ferramentas. A foto facial passa por conferência humana; o projeto não afirma fazer reconhecimento facial automático.
