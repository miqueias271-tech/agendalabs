# 04 — Mapa de ameaças · Agenda de Laboratórios

_Documento vivo — escrito a partir do código real em 13/12/2026 (guia "Os 5 documentos
antes do código"). Reler e conferir a cada recurso novo, antes de lançar.
Nenhum segredo real consta aqui: o repositório é público._

## Arquitetura

```
Navegador/PWA (index.html, Cloudflare Pages, HTTPS)
   │  supabase-js (CDN jsDelivr) + anon key pública
   ▼
Supabase Auth (login, confirmação de e-mail, recuperação)
Supabase Postgres + PostgREST (RLS em todas as tabelas, triggers de regra)
GitHub (código público) → deploy automático no Cloudflare Pages
Instalador Windows (AgendaLabs-Setup.exe, atalho para o site em janela de app)
```
Sem servidor próprio, sem pagamento, sem upload de arquivos do usuário.

## Ameaças por parte

| Ameaça | Chance | Estrago | Como testar (ambiente de teste) | Correção / estado |
|---|---|---|---|---|
| Estranho cria conta e lê/agenda | Era alta | Agenda do setor exposta, spam de agendamentos | Conta nova de teste tentar ler `lab_bookings` via API | **Corrigido 13/12/2026**: nasce `pending`, RLS exige conta ativa |
| Conta bloqueada segue usando API | Era média | Bloqueio inútil em incidente | Bloquear conta de teste e chamar a API com o token dela | **Corrigido 13/12/2026**: políticas exigem `status='active'`; admin bloqueado não é admin |
| Auto-promoção a admin | Baixa | Tomada do sistema | Update do próprio `role` via API | Trigger congela papel/status; **[!]** confirmar presença ao vivo e consolidar no schema versionado |
| Força bruta de senha | Média | Conta de professor invadida | — (não testar em produção) | Rate limit do Supabase; **[ ]** senha mínima 8+, captcha se houver abuso |
| XSS (objetivo/turma com HTML) | Baixa | Sessão roubada de quem abrir | Agendamento de teste com `<script>` no objetivo | Escape consistente (`esc()`); CSP anti-iframe; **[ ]** CSP completa com `script-src` |
| Clickjacking (iframe invisível) | Baixa | Cliques induzidos em professor logado | Embutir o site em página de teste | **Corrigido**: `X-Frame-Options: DENY` + `frame-ancestors 'none'` |
| CDN comprometida (supabase-js) | Baixa | JS malicioso na origem = contas tomadas | — | **[ ]** Fixar versão + SRI ou servir do repo |
| Agendar em nome de outro (`teacher_name` livre) | Média | Confusão/culpa indevida | Agendar com nome alheio em conta de teste | **[!]** Trigger preenchendo do perfil |
| Corrida de conflito (2 abas) | Baixa | Professor/turma em 2 labs no turno | Dois inserts simultâneos de teste | **[!]** Índices únicos `(user_id,date,shift)` e turma normalizada |
| Spam/DoS leve (campos gigantes) | Baixa | Tela de todos travada | Objetivo com megabytes (teste) | **[ ]** Limites de tamanho + janela de datas na leitura |
| Token copiado de PC compartilhado | Média | Sessão reutilizada | — | Timeout 30 min; **[ ]** revogar outras sessões ao trocar senha |
| Instalador falso com mesmo nome | Baixa | Malware no PC do professor | — | **[ ]** Publicar SHA-256 oficial; SmartScreen já explicado |
| Data passada por fuso (UTC) | Média (uso) | Professor não agenda "hoje" após 21h | Agendar às 21h30 para o mesmo dia | **[ ]** `current_date` → data em America/Sao_Paulo no trigger |

Simulação das 5 mais graves: só com contas de teste e fora de horário de
aula, nunca contra produção de verdade nem terceiros.
