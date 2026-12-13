# 03 — Proteção de dados · Agenda de Laboratórios

_Documento vivo — escrito a partir do código real em 13/12/2026 (guia "Os 5 documentos
antes do código"). Reler e conferir a cada recurso novo, antes de lançar.
Nenhum segredo real consta aqui: o repositório é público._

Base legal: LGPD (Lei nº 13.709/2018). Controlador/operador: administrador
do sistema (contato na Política de Privacidade dentro do app). Sem clientes
fora do Brasil — GDPR/CCPA não se aplicam hoje. Dados hospedados no Supabase
(região São Paulo, sa-east-1).

## Mapa dos dados, tabela por tabela

| Tabela | O que coleta | Para que serve | Quem acessa | Retenção / exclusão |
|---|---|---|---|---|
| `auth.users` (Supabase) | E-mail, senha (hash) | Login | O próprio usuário; admin do projeto no painel | Até a conta ser excluída |
| `profiles` | Nome, e-mail, papel, status, consentimento LGPD, último acesso | Identificar professor e papel; aprovação/bloqueio | O próprio; admin vê metadados de todos | Conta bloqueada é excluída após 30 dias; exclusão a pedido pelo contato |
| `labs` | Nome do laboratório | Catálogo do setor | Contas ativas leem; staff escreve | Permanente (desativável) |
| `lab_bookings` | Professor, turma, U.C., objetivo, dia/turno | Agendar aula prática | Contas ativas leem (agenda compartilhada do setor); dono/staff altera | **[!] Sem prazo definido** — definir expurgo de agendamentos antigos |
| `lab_blocks` | Período, turno, motivo | Bloquear uso (manutenção etc.) | Contas ativas leem; staff escreve | Permanente |
| `app_settings` | Cadastro aberto? Aprovação exigida? | Configuração geral | Logados leem; admin altera | Permanente |

No aparelho: sessão e preferências (tema, estilo, último agendamento) em
`localStorage` — não saem do aparelho além do uso normal da API.

## Direitos do usuário

- Acessar/corrigir: os próprios dados aparecem no app; correção de nome/
  e-mail pelo contato do administrador.
- Exclusão: pedir pelo e-mail de contato da Política de Privacidade. O
  admin exclui a conta; agendamentos do usuário caem junto (cascade).
- **[!] Exportação dos próprios agendamentos** não existe como botão
  (diferente do Controle de Turmas, que exporta JSON). Avaliar se necessário.

## Coleta desnecessária

Nenhuma coleta além do necessário para agendar: sem telefone, sem
documento, sem rastreamento/analytics, sem cookies de terceiros. Ponto de
atenção: `teacher_name` duplicado em cada agendamento (texto livre) —
deveria vir do perfil (ver 01-seguranca.md).
