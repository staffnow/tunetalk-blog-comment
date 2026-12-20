-- STAFF NOW FORUM KEYWORD CLAIMS
-- Migration for the HTML-embedded keyword inventory.
-- The keyword inventory stays in index.html. Supabase stores claim history only.
-- Safe to run more than once. Existing claims are preserved.

create table if not exists public.forum_keyword_claims (
  keyword text primary key,
  claimed_by text not null default 'Anonymous',
  claimed_at timestamptz not null default now()
);

alter table public.forum_keyword_claims
  add column if not exists claimed_by text not null default 'Anonymous';
alter table public.forum_keyword_claims
  add column if not exists claimed_at timestamptz not null default now();

-- Earlier versions linked claims to a database keyword pool. Remove that
-- dependency so the current HTML file is the sole keyword inventory.
alter table public.forum_keyword_claims
  alter column claimed_by set default 'Anonymous';

do $$
declare
  constraint_name text;
begin
  for constraint_name in
    select c.conname
    from pg_constraint c
    join pg_class t on t.oid = c.conrelid
    join pg_namespace n on n.oid = t.relnamespace
    where n.nspname = 'public'
      and t.relname = 'forum_keyword_claims'
      and c.contype = 'f'
  loop
    execute format('alter table public.forum_keyword_claims drop constraint %I', constraint_name);
  end loop;
end $$;

alter table public.forum_keyword_claims enable row level security;
revoke all on public.forum_keyword_claims from anon, authenticated;

-- Remove older public RPC signatures that used the database keyword pool
-- or required a staff name.
drop function if exists public.claim_forum_keyword(text);
drop function if exists public.claim_forum_keyword();
drop function if exists public.forum_keyword_stats();

-- Claim one randomly selected keyword from the list embedded in index.html.
-- The primary key on claims.keyword makes simultaneous claims duplicate-safe.
create or replace function public.claim_forum_keyword(p_keywords text[])
returns table(keyword text, claimed_at timestamptz)
language plpgsql
security definer
set search_path = public
as $$
declare
  candidate text;
  saved_at timestamptz;
begin
  if p_keywords is null or cardinality(p_keywords) = 0 then
    raise exception 'KEYWORD_LIST_EMPTY' using errcode = '22023';
  end if;

  for candidate in
    select q.keyword
    from (
      select distinct trim(x) as keyword
      from unnest(p_keywords) as input(x)
      where x is not null and trim(x) <> ''
    ) q
    order by random()
  loop
    insert into public.forum_keyword_claims (keyword, claimed_by)
    values (candidate, 'Anonymous')
    on conflict do nothing
    returning forum_keyword_claims.claimed_at into saved_at;

    if found then
      keyword := candidate;
      claimed_at := saved_at;
      return next;
      return;
    end if;
  end loop;

  raise exception 'NO_KEYWORDS_AVAILABLE';
end;
$$;

-- Counts only keywords supplied by the current HTML inventory.
create or replace function public.forum_keyword_stats(p_keywords text[])
returns table(total bigint, used bigint, available bigint)
language sql
security definer
set search_path = public
as $$
  with inventory as (
    select distinct trim(x) as keyword
    from unnest(coalesce(p_keywords, array[]::text[])) as input(x)
    where x is not null and trim(x) <> ''
  ),
  counts as (
    select
      count(*)::bigint as total,
      count(*) filter (
        where exists (
          select 1
          from public.forum_keyword_claims c
          where c.keyword = inventory.keyword
        )
      )::bigint as used
    from inventory
  )
  select total, used, total - used as available
  from counts;
$$;

revoke all on function public.claim_forum_keyword(text[]) from public;
revoke all on function public.forum_keyword_stats(text[]) from public;
grant execute on function public.claim_forum_keyword(text[]) to anon, authenticated;
grant execute on function public.forum_keyword_stats(text[]) to anon, authenticated;

-- Existing rows in forum_keyword_claims are intentionally retained.
-- Do not truncate or delete this table after users have started claiming.
