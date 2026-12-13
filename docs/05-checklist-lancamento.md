# 05 — Checklist de lançamento · Agenda de Laboratórios

_Documento vivo — escrito a partir do código real em 13/12/2026 (guia "Os 5 documentos
antes do código"). Reler e conferir a cada recurso novo, antes de lançar.
Nenhum segredo real consta aqui: o repositório é público._

Conferido no código em 13/12/2026. `[x]` feito · `[ ]` falta · `[!]` atenção.
Repetir a conferência a cada recurso novo, antes de publicar.

## Segurança (doc 01)
- [x] Senhas só com hash do Supabase Auth — `index.html` (sem senha própria)
- [x] Nenhum segredo no repo público; só `anon key` pública — `index.html`
- [x] Cabeçalhos de segurança publicados e conferidos ao vivo — `_headers`
- [x] Escape de HTML em dados do usuário — `index.html` (`esc()`)
- [ ] supabase-js de CDN com versão fixa + SRI — `index.html` linha 12
- [!] `teacher_name` preenchido pelo servidor, não pelo cliente — `supabase-labs.sql`
- [!] Índices únicos de conflito professor/turma — `supabase-labs.sql`
- [ ] Limites de tamanho nos campos de texto — `supabase-labs.sql`
- [!] Schema versionado consolidado (incluir correções A1/A2) — `supabase-labs.sql`
- [ ] SHA-256 do instalador publicado — `AgendaLabs-Setup.exe`

## Autenticação (doc 02)
- [x] Confirmação de e-mail ligada — Supabase Auth (painel)
- [x] Conta nova nasce pendente; aprovação no servidor — trigger `handle_new_user`
- [x] Bloqueio corta acesso à API; admin bloqueado não é admin — políticas RLS
- [x] Papéis professor/supervisor/admin impostos no banco — `supabase-labs.sql`
- [x] Timeout de inatividade 30 min padrão — `index.html`
- [x] Recuperação de senha por link, resposta genérica — `index.html`
- [!] Mensagem de cadastro não enumera e-mails — `index.html`
- [ ] Sair de todos os aparelhos / revogar sessões ao trocar senha — `index.html`
- [ ] Senha mínima 8+ — painel Supabase Auth

## Dados e LGPD (doc 03)
- [x] Consentimento LGPD no cadastro, timestamp do servidor — trigger
- [x] Política de Privacidade no app — `index.html`
- [x] Coleta mínima, sem analytics/cookies de terceiros — `index.html`
- [!] Prazo de retenção/expurgo de agendamentos antigos definido — processo
- [ ] Exportação dos próprios dados pelo usuário — `index.html`

## Operação
- [x] HTTPS em tudo (Cloudflare Pages + Supabase) — conferido ao vivo
- [x] Deploy automático GitHub → Cloudflare, com histórico/rollback — repos
- [x] PWA com service worker network-first (não prende versão velha) — `sw.js`
- [!] Backup do banco: plano gratuito do Supabase **não** tem backup
  automático do provedor — rotina de exportação periódica ainda não existe
- [ ] Alerta de erros (ninguém é avisado se o site cair) — processo
- [x] Variáveis de produção: nenhuma secreta no front-end — `index.html`
- [!] Plano de vazamento escrito e conhecido: rotacionar chaves no painel,
  bloquear contas afetadas, avisar professores, registrar o ocorrido —
  falta formalizar num passo a passo curto
- [ ] Data passada no fuso America/Sao_Paulo — `supabase-labs.sql`
