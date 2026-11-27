-- =========================================================
-- Granja Lucyara Dumont — Atualização 12
-- "Batimento" para o Supabase gratuito não pausar o projeto.
-- A tarefa automática do GitHub chama keepalive_ping() algumas
-- vezes por dia: isso grava a data/hora numa tabela de uma linha
-- só (atividade real no banco). Não toca em nenhum outro dado.
-- Rode em: Supabase > SQL Editor > New query
-- Pode rodar mais de uma vez sem problema.
-- =========================================================

create table if not exists public.keepalive (
  id int primary key default 1 check (id = 1),
  last_ping timestamptz not null default now(),
  pings bigint not null default 0
);

insert into public.keepalive (id) values (1) on conflict (id) do nothing;

-- Sem políticas: ninguém lê ou escreve direto, só pela função abaixo
alter table public.keepalive enable row level security;

create or replace function public.keepalive_ping()
returns timestamptz
language sql
security definer
set search_path = public
as $$
  update public.keepalive
     set last_ping = now(), pings = pings + 1
   where id = 1
  returning last_ping;
$$;

revoke all on function public.keepalive_ping() from public;
grant execute on function public.keepalive_ping() to anon, authenticated;
