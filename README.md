# WM Prospecção de Clientes

Recuperação dos três Workers implantados na Cloudflare, em 7 de dezembro de 2026. Este repositório privado contém o JavaScript recuperado do ambiente implantado, e não necessariamente todos os arquivos originais do projeto de desenvolvimento.

## Componentes

| Worker | Função | Cron (UTC) |
|---|---|---|
| wm-agentes-master | Prospecção principal | 5 * * * * |
| wm-central-clientes | Gestão de empresas e assinaturas | Nenhum |
| wm-coletas-curitiba | Prospecção de coletas | 15 * * * * |

Em `workers/<nome>/worker.js` está o código recuperado. Em `workers/<nome>/wrangler.snapshot.json` está a configuração de referência, com bindings D1 e AI e agendamentos conforme a produção. Em `database/<nome>/schema.sql` está a estrutura de cada banco, sem dados.

## Segurança e desenvolvimento

- Não publicar credenciais, tokens, dados de clientes ou cópias de produção no Git.
- Os Workers master e coletas têm os secrets Cloudflare MASTER_TOKEN e META_VERIFY_TOKEN. Os valores devem permanecer no gerenciador de secrets.
- Os snapshots incluem identificadores de bancos reais e não devem ser usados para deploy de teste. Crie Workers e bancos D1 separados, aplique os schemas nos bancos vazios de desenvolvimento e substitua os identificadores e nomes dos recursos na configuração de teste. Desative os crons durante os testes iniciais.
- A central possui bindings para os bancos dos dois agentes. Preserve a separação dos dados.
- Antes de executar qualquer alteração, revise o código recuperado, dependências e controles de autenticação; valide os fluxos com dados fictícios. Não envie mensagens reais em testes.
- Nenhuma implantação foi alterada por esta recuperação. O repositório não inclui histórico anterior, registros de bancos, segredos, arquivos de build não recuperáveis nem comprovação de funcionamento local.
- Para iniciar a manutenção pelo Codex, abra este repositório, revise os arquivos e trabalhe em uma branch separada. Não fazer deploy em produção sem autorização.

## Próximos passos

Validar sintaxe e testes locais, documentar endpoints, restaurar dependências se necessárias e preparar um ambiente de homologação.
