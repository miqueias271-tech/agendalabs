# 02 — Autenticação · Agenda de Laboratórios

_Documento vivo — escrito a partir do código real em 13/12/2026 (guia "Os 5 documentos
antes do código"). Reler e conferir a cada recurso novo, antes de lançar.
Nenhum segredo real consta aqui: o repositório é público._

## Quem acessa e como loga

- Professores e equipe do setor de Energia e Automação. Conta por e-mail +
  senha (Supabase Auth), **com confirmação de e-mail**. As contas são as
  mesmas do Controle de Turmas (mesmo projeto Supabase): quem já tem conta
  lá usa o mesmo login.
- Cadastro exige aceite da Política de Privacidade (LGPD); o consentimento é
  registrado com **timestamp do servidor** no trigger de cadastro.
- **Conta nova nasce `pending`** (aprovação exigida, imposta no banco): não
  lê laboratórios, agendamentos nem bloqueios, e não agenda, até o admin
  aprovar (Usuários → Aprovar). Cadastro fechado no painel também é imposto
  no banco (recusa), não só na tela.
- Conta **bloqueada** perde o acesso real à API (políticas exigem conta
  ativa), não só a tela. Admin bloqueado deixa de ser admin.

## Sessão

- Timeout por inatividade: **30 minutos** por padrão, ajustável por aparelho
  em Configurações (30 min a 24 h, ou "Nunca").
- **[!] O timeout é um timer no cliente** que chama `signOut()`; o token em
  `localStorage` continua válido no servidor até expirar. Protege a tela em
  PC compartilhado, não é fronteira do servidor.
- **[ ] "Sair de todos os aparelhos"** não existe como botão; trocar a senha
  não revoga sessões de outros aparelhos automaticamente. Correção futura:
  `signOut({scope:'others'})` na troca de senha e esconder "Nunca" para
  staff.

## Papéis — o que cada um vê e faz

| Papel | Vê | Faz |
|---|---|---|
| Professor (`user`) | Calendário, laboratórios, todos os agendamentos e bloqueios | Agendar (regras do banco), cancelar/editar os **próprios** agendamentos |
| Supervisor (`supervisor`) | Idem + Gestão | Idem + criar/editar laboratórios e bloqueios, apagar agendamento de qualquer professor. **Não** altera papéis nem aprova contas |
| Administrador (`admin`) | Idem + Usuários | Idem + aprovar/bloquear contas, definir papéis (professor/supervisor/admin) |
| Pendente/bloqueado | Só a tela de aviso | Nada — nem leitura pela API |

Tela por tela: Calendário, Meus agendamentos, Gestão (staff), Usuários
(admin), Configurações — todas atrás do login; sem sessão, só a tela de
entrar/criar conta/recuperar. Nenhuma rota/tela abre dado sem login, e a
autorização de verdade está nas políticas RLS, não no menu escondido.
Usuário não consegue se promover: trigger no banco congela
papel/status/e-mail para não-admins.

## Recuperação e tentativas repetidas

- "Esqueci minha senha": link por e-mail, volta para a própria origem,
  resposta genérica (não confirma se o e-mail existe).
- **[!] Mensagem de cadastro confirma conta existente** ("já existe uma
  conta com este e-mail") — enumeração de e-mails. Tornar genérica.
- Força bruta: limites e proteções do Supabase Auth (rate limit do
  provedor). **[ ]** Avaliar captcha/Turnstile se houver abuso; hoje não há.
