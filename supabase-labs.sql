-- Agenda de Laboratórios — Energia e Automação
-- Rodar no SQL Editor do MESMO projeto Supabase do Controle de Turmas
-- (contas compartilhadas; tabelas novas separadas: labs, lab_bookings, lab_blocks).

-- 1) Papel de supervisor (entre usuário e administrador)
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check
  check (role in ('user', 'supervisor', 'admin'));

create or replace function public.is_supervisor_or_admin()
returns boolean language sql security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role in ('supervisor', 'admin') and status = 'active'
  );
$$;

create or replace function public.is_active_user()
returns boolean language sql security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles where id = auth.uid() and status = 'active'
  );
$$;

-- 2) Laboratórios
create table if not exists public.labs (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  active boolean not null default true,
  sort int not null default 0,
  created_at timestamptz not null default now()
);

-- 3) Agendamentos: um por laboratório, dia e turno
create table if not exists public.lab_bookings (
  id uuid primary key default gen_random_uuid(),
  lab_id uuid not null references public.labs(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  teacher_name text not null,
  date date not null,
  shift text not null check (shift in ('manha', 'tarde', 'noite')),
  class_name text not null,
  objective text not null,
  uc_name text not null,
  created_at timestamptz not null default now(),
  unique (lab_id, date, shift)
);

-- 4) Bloqueios: lab_id nulo = todos os laboratórios; shift nulo = dia todo
create table if not exists public.lab_blocks (
  id uuid primary key default gen_random_uuid(),
  lab_id uuid references public.labs(id) on delete cascade,
  date_start date not null,
  date_end date not null,
  shift text check (shift in ('manha', 'tarde', 'noite')),
  reason text not null,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  check (date_end >= date_start)
);

-- 5) Bloqueio vale no banco: ninguém agenda por cima, nem pela API
create or replace function public.lab_booking_block_guard()
returns trigger language plpgsql security definer set search_path = public as $$
declare r text;
begin
  select reason into r from public.lab_blocks
  where (lab_id is null or lab_id = new.lab_id)
    and new.date between date_start and date_end
    and (shift is null or shift = new.shift)
  limit 1;
  if r is not null then
    raise exception 'Período bloqueado: %', r;
  end if;
  return new;
end;
$$;
drop trigger if exists lab_bookings_block_guard on public.lab_bookings;
create trigger lab_bookings_block_guard
  before insert or update on public.lab_bookings
  for each row execute function public.lab_booking_block_guard();

-- 6) Segurança por linha (RLS)
alter table public.labs enable row level security;
alter table public.lab_bookings enable row level security;
alter table public.lab_blocks enable row level security;

drop policy if exists labs_select on public.labs;
create policy labs_select on public.labs for select to authenticated using (true);
drop policy if exists labs_write on public.labs;
create policy labs_write on public.labs for all to authenticated
  using (public.is_supervisor_or_admin()) with check (public.is_supervisor_or_admin());

drop policy if exists lab_bookings_select on public.lab_bookings;
create policy lab_bookings_select on public.lab_bookings for select to authenticated using (true);
drop policy if exists lab_bookings_insert on public.lab_bookings;
create policy lab_bookings_insert on public.lab_bookings for insert to authenticated
  with check (user_id = auth.uid() and public.is_active_user());
drop policy if exists lab_bookings_update on public.lab_bookings;
create policy lab_bookings_update on public.lab_bookings for update to authenticated
  using (user_id = auth.uid() or public.is_supervisor_or_admin())
  with check (user_id = auth.uid() or public.is_supervisor_or_admin());
drop policy if exists lab_bookings_delete on public.lab_bookings;
create policy lab_bookings_delete on public.lab_bookings for delete to authenticated
  using (user_id = auth.uid() or public.is_supervisor_or_admin());

drop policy if exists lab_blocks_select on public.lab_blocks;
create policy lab_blocks_select on public.lab_blocks for select to authenticated using (true);
drop policy if exists lab_blocks_write on public.lab_blocks;
create policy lab_blocks_write on public.lab_blocks for all to authenticated
  using (public.is_supervisor_or_admin()) with check (public.is_supervisor_or_admin());

grant select, insert, update, delete on public.labs to authenticated;
grant select, insert, update, delete on public.lab_bookings to authenticated;
grant select, insert, update, delete on public.lab_blocks to authenticated;

-- 7) Laboratórios atuais do setor
insert into public.labs (name, sort) values
  ('Laboratório de Instrumentação', 1),
  ('Laboratório Predial', 2),
  ('Laboratório de Painéis Industriais', 3),
  ('Laboratório de Práticas Prediais', 4),
  ('Laboratório de Comandos Elétricos', 5),
  ('Carrinho de Notebooks', 6)
on conflict do nothing;

-- Conflito de professor/turma e data passada (12/12/2026, decisão do Seik: bloquear de vez)
create or replace function public.lab_bookings_conflict_guard()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.date < current_date then
    raise exception 'Não é possível agendar em data passada.';
  end if;
  if exists (select 1 from public.lab_bookings b
             where b.user_id = new.user_id and b.date = new.date and b.shift = new.shift
               and (tg_op = 'INSERT' or b.id <> new.id)) then
    raise exception 'Conflito de agendamento: você já tem um agendamento neste dia e turno em outro laboratório.';
  end if;
  if exists (select 1 from public.lab_bookings b
             where lower(trim(b.class_name)) = lower(trim(new.class_name))
               and b.date = new.date and b.shift = new.shift
               and (tg_op = 'INSERT' or b.id <> new.id)) then
    raise exception 'Conflito de agendamento: esta turma já tem agendamento neste dia e turno em outro laboratório.';
  end if;
  return new;
end $$;
drop trigger if exists lab_bookings_conflict_guard on public.lab_bookings;
create trigger lab_bookings_conflict_guard
  before insert or update on public.lab_bookings
  for each row execute function public.lab_bookings_conflict_guard();
