# Agenda de Laboratórios — Energia e Automação

Site/PWA para os professores agendarem os laboratórios do setor de Energia e
Automação por turno (manhã, tarde e noite), com calendário do mês, painel do
dia e controle pela equipe do setor.

Publicado em **agendalabs.pages.dev** (Cloudflare Pages, publicação automática
a partir deste repositório). É o sistema irmão do
[Controle de Turmas e Professores](https://controleturmas.pages.dev/): os dois
compartilham o mesmo banco de contas (Supabase), então o mesmo e-mail e senha
valem nos dois.

## Como funciona

- **Professor**: cria a conta (confirmação por e-mail), vê o calendário do
  mês com os turnos marcados (âmbar = manhã, azul = tarde, roxo = noite,
  vermelho = bloqueado, cinza = livre), clica num dia para ver os
  agendamentos na lateral e agenda informando laboratório, dia, turno, turma,
  objetivo e unidade curricular. Um agendamento por laboratório, dia e turno;
  entra direto, sem aprovação. Cancela os próprios agendamentos.
- **Supervisor**: tudo do professor, mais excluir qualquer agendamento,
  bloquear períodos (dia, turno ou intervalo, num laboratório ou em todos)
  informando o motivo — o professor vê o motivo e não consegue agendar ali —
  e gerenciar os laboratórios (criar, renomear, ativar/desativar, excluir).
- **Administrador**: tudo do supervisor, mais promover usuários a
  supervisor/administrador e bloquear/desbloquear contas.

Segurança: regras de acesso no banco (RLS) — ninguém agenda em período
bloqueado nem por cima de outro agendamento, mesmo chamando a API direto;
senha com hash; desconexão automática após 30 minutos de inatividade
(editável por aparelho em Minha conta); consentimento LGPD registrado no
cadastro.

## Arquivos

- `index.html` — o aplicativo inteiro (HTML, CSS e JS, sem framework;
  cliente Supabase JS v2 via CDN).
- `manifest.webmanifest`, `sw.js`, `icon-*.png`, `apple-touch-icon.png` —
  PWA instalável (Android, iPhone e computador), atualização automática ao
  reabrir.
- `_headers` — tipos de conteúdo corretos no Cloudflare Pages.
- `supabase-labs.sql` — schema das tabelas (`labs`, `lab_bookings`,
  `lab_blocks`) e do papel de supervisor; rodar uma vez no SQL Editor do
  projeto Supabase compartilhado.

## Créditos

Ícone do frasco desenhado para este projeto (sem direitos de terceiros).
