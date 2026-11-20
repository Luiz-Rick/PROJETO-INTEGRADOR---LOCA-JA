# Relatório de implementação — Loca Já — 19/11/2026

## Diagnóstico e mudanças

- **Frota:** a gestão administrativa lia até 500 motos. `GET /admin/frota` agora aceita `limite` (1 a 500) e `deslocamento`; a tela busca todas as páginas de 100 unidades. O cadastro permite até 20 unidades físicas por envio, cada uma com placa e Renavam próprios, e mostra quais cadastros falharam. `PATCH /admin/frota/<id>` edita apenas placa, Renavam, chassi, cor, ano e franquia; exige administrador, unidade disponível e sem histórico de locação. As alterações são auditadas. O anúncio comercial não é alterado pela edição da unidade.
- **Vendedor:** o cadastro usa `POST /funcionarios` com perfil `FUNCIONARIO`, nível `NENHUM` e cargo `Vendedor`; apenas administrador pode criar. O painel do vendedor consulta frota e estado de reservas por `GET /funcionarios/frota` e `GET /funcionarios/reservas`, com dados reduzidos. O controle de acesso é aplicado no backend pelo cargo persistido e revalidado em cada requisição autenticada.
- **Cadastro/CNH:** a análise administrativa exibe dados pessoais, endereço, emergência, número, categoria e validade da CNH; imagens protegidas podem ser ampliadas com zoom. O esquema persiste `cnh_validade`, mas não a data de emissão. Nenhuma emissão foi calculada ou gravada. Se ela se tornar obrigatória, será preciso alterar formulário de cadastro, validação de API, coluna do banco, migração dos registros antigos, resposta administrativa e testes antes do deploy.
- **Ajuda:** FAQ e documentos necessários acessíveis no menu. As páginas de cancelamento e termos exibem aviso de revisão; as minutas completas estão em [MINUTAS_JURIDICAS.md](MINUTAS_JURIDICAS.md). Foram removidas promessas não verificadas no rodapé.
- **Simulação:** nome e cidade aceitam letras com acento, espaços, hífen e apóstrofo; dígitos são bloqueados na entrada e a validação final rejeita valores inválidos mesmo quando recebidos por outro meio.

## API e banco

| Operação | Acesso | Resultado |
| --- | --- | --- |
| `GET /admin/frota?limite=100&deslocamento=0` | Administrador | Página de motos físicas, com identificadores e atributos de edição |
| `PATCH /admin/frota/<id>` | Administrador | Edição controlada da unidade disponível sem histórico |
| `GET /funcionarios/frota` | Equipe autenticada | Frota operacional de leitura |
| `GET /funcionarios/reservas` | Equipe autenticada | Estado e período das reservas, sem dados de pagamento ou documentos |
| `GET /admin/cadastros` | Administrador | Inclui `cnh_categoria` na resposta |

Nenhuma tabela, dado de produção ou migration foi alterado. As alterações de API são aditivas; `GET /admin/frota` continua aceitando chamada sem parâmetros.

## Verificações executadas

- `flutter analyze --no-pub`: sem problemas.
- `flutter test --no-pub`: 54 testes passaram, inclusive análise de cadastro, Ajuda, login de vendedor e validação da simulação.
- `flutter build web --release --no-pub`: build concluído em `build/web`.
- `python scripts/run_mysql_tests.py --mysqld ... --production-schema`: 98 testes passaram em MySQL isolado com esquema de produção migrado.
- `git diff --check` nos dois repositórios: sem erros de whitespace.

Não houve teste funcional no ambiente de produção, deploy ou alteração do banco real. O build e os testes validam o código local; homologação com contas e dispositivos reais ainda é necessária.

## Matriz de permissões

| Ação | Cliente | Vendedor (`FUNCIONARIO`, cargo `Vendedor`) | Administrador |
| --- | --- | --- | --- |
| Consultar própria conta e solicitar reserva | Sim, sujeito às validações | Não | Conforme fluxos administrativos existentes |
| Consultar frota e estado de reservas operacionais | Catálogo público/próprias reservas | Sim, somente leitura | Sim |
| Cadastrar vendedor ou administrador, editar frota | Não | Não | Sim; novo administrador exige nível total |
| Analisar cadastro e acessar imagens pessoais | Não | Não | Sim |
| Alterar reservas, contratos, pagamentos, devoluções e manutenção | Conforme permissões de cliente | Não | Conforme regras existentes |
| Encerrar sessão e trocar própria senha | Sim | Sim | Sim |

O bloqueio do vendedor é baseado no cargo `Vendedor` salvo no banco. Funcionários antigos com outros cargos mantêm suas permissões anteriores; a revisão geral dos cargos existentes fica para homologação.

## Homologação antes de implantar

1. Entrar como administrador; cadastrar um anúncio ativo e duas motos com placas/Renavams distintos; verificar a listagem, inclusive em base com mais de 500 motos. Tentar identificador duplicado e conferir o resultado individual de cada envio.
2. Editar unidade disponível sem locação; conferir novo valor e evento de auditoria. Tentar editar moto reservada ou com histórico, e usuário vendedor; esperar bloqueio.
3. Cadastrar vendedor, entrar com a nova conta e consultar frota/reservas. Tentar URL administrativa, documento pessoal, pagamento e alteração de reserva; esperar 403.
4. Cadastrar cliente com documentos e abrir a análise em desktop e celular. Conferir todos os campos, categoria/validade da CNH, zoom e proteção das imagens. Conferir que não existe data de emissão persistida.
5. Abrir os quatro links de Ajuda em celular e desktop. Revisar textos comerciais e jurídicos e publicar versões legais somente após aprovação.
6. Na simulação, testar nome e cidade com acento, hífen/apóstrofo, dígitos e valores inseridos por preenchimento automático; conferir mensagens de erro e preservação dos demais campos.
7. Reexecutar testes e build no mesmo commit que será homologado. A validação com dados reais em produção e o deploy não foram executados nesta tarefa.

## Pendências

- Revisão jurídica e comercial das minutas, identidade e contato da empresa, política de privacidade e fluxo de cancelamento eletrônico.
- Decisão de produto sobre coleta da data de emissão da CNH; requer plano de migração caso seja adicionada.
- Validação visual em navegadores e dispositivos reais durante homologação.
