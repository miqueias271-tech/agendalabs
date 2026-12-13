# 01 — Segurança · Agenda de Laboratórios

_Documento vivo — escrito a partir do código real em 13/12/2026 (guia "Os 5 documentos
antes do código"). Reler e conferir a cada recurso novo, antes de lançar.
Nenhum segredo real consta aqui: o repositório é público._

Sistema: https://agendalabs.pages.dev/ · Código: `index.html` (arquivo único) ·
Banco/auth: Supabase (projeto compartilhado com o Controle de Turmas, região
São Paulo) · Publicação: GitHub → Cloudflare Pages · PWA instalável.

## Senhas

- Senhas **nunca** são guardadas pelo nosso código: quem guarda é o Supabase
  Auth, com hash gerenciado por ele (bcrypt). Nenhuma senha em texto puro no
  banco, no código ou em log nosso.
- Troca de senha exige a senha atual (reautenticação) na tela de Configurações.
- Mínimo atual: 6 caracteres (padrão do Supabase). **[!] Subir para 8+** no
  painel Auth — vale para os dois sistemas de uma vez (prioridade baixa).

## Chaves e segredos

| Chave | Onde fica | Observação |
|---|---|---|
| `anon key` do Supabase | Embutida no `index.html` | **Pública por desenho**: só identifica o projeto; quem protege os dados é o RLS. Pode estar no Git. |
| `service_role` | **Em nenhum lugar do código/Git** | Nunca foi revelada nem usada. Se um dia for necessária, só em rotina administrativa fora do navegador. |
| Senha do banco | Só com o administrador | Nunca registrada em arquivo. |
| Tokens de sessão | `localStorage` do aparelho (padrão supabase-js) | Ver risco em 04-mapa-de-ameacas. |

**Plano se uma chave vazar:** `anon` não exige ação (é pública). Se a
`service_role` ou a senha do banco vazarem: trocar/rotacionar no painel do
Supabase na hora, revisar usuários e sessões, e só depois republicar.

## Dados sensíveis e quem lê no banco

- Dados pessoais: nome, e-mail e os agendamentos (professor, turma, U.C.,
  objetivo). Sem dados de pagamento, sem documentos, sem dados de alunos.
- Em trânsito: HTTPS (Cloudflare + Supabase). Em repouso: criptografia do
  provedor (Supabase/AWS).
- Leitura no banco é governada por **RLS** em todas as tabelas
  (`labs`, `lab_bookings`, `lab_blocks`, `profiles`, `app_data`,
  `app_settings`): só conta **ativa/aprovada** lê a agenda; escrita de
  laboratórios/bloqueios só supervisor/admin; agendamento alheio só staff
  altera/apaga. Detalhe em 02-autenticacao.md e 03-protecao-de-dados.md.

## Cabeçalhos e superfície web (conferido ao vivo em 13/12/2026)

`_headers` publica: `X-Frame-Options: DENY`, CSP
(`frame-ancestors 'none'; base-uri 'self'; object-src 'none'`), HSTS,
`Permissions-Policy` (câmera/microfone/geolocalização desligados),
`Referrer-Policy`, `nosniff`. Escape de HTML consistente (`esc()`) em tudo
que vem do usuário — sem XSS conhecido (auditoria de 13/12/2026).

## O que está certo / o que falta (por prioridade)

Certo: RLS em tudo; aprovação e bloqueio valendo no servidor (conta nova
nasce `pending`, bloqueada não lê nem agenda pela API); regras de negócio no
banco (um agendamento por lab/dia/turno é índice único; bloqueio de período
e conflito professor/turma são triggers); nenhum segredo no repo público.

Falta / atenção:
1. **[ ] Biblioteca supabase-js de CDN sem versão fixa nem SRI**
   (`index.html` linha 12, `@2` flutuante). Fixar versão + `integrity`, ou
   servir do próprio repositório. Prioridade média.
2. **[!] `teacher_name` é texto livre do cliente** — dá para agendar com o
   nome de outro professor. Correção: trigger preenchendo a partir do
   perfil. Prioridade média.
3. **[!] Conflito professor/turma pode ser furado por concorrência**
   (check-then-insert sem índice único). Prioridade média.
4. **[ ] Campos de texto sem limite de tamanho** e tela que baixa todos os
   agendamentos de todos os tempos. Prioridade média/baixa.
5. **[!] SQL versionado incompleto**: `supabase-labs.sql` ainda traz as
   políticas antigas (`using (true)`); as correções A1/A2 vivem fora dele.
   Consolidar um schema único idempotente. Prioridade média (risco de
   restauração reabrir buraco).
6. **[ ] Instalador Windows sem assinatura** — publicar o SHA-256 oficial.
   Prioridade baixa.
