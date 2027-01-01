-- Run once in the SQL Editor of a fresh Supabase project.
begin;
create table if not exists public.ascent_profiles (
 owner uuid primary key references auth.users(id) on delete cascade,
 revision bigint not null check(revision > 0),
 payload jsonb not null check(jsonb_typeof(payload) = 'object'),
 changed_at timestamptz not null default now()
);
alter table public.ascent_profiles enable row level security;
revoke all on public.ascent_profiles from public,anon,authenticated;
grant select, insert, update on public.ascent_profiles to authenticated;
drop policy if exists own_data on public.ascent_profiles;
create policy own_data on public.ascent_profiles for all to authenticated
 using ((select auth.uid())=owner) with check ((select auth.uid())=owner);
create or replace function public.ascent_save(expected bigint, content jsonb)
returns bigint language plpgsql security invoker set search_path = '' as $$
declare ver bigint;
begin
 if expected=0 then
  insert into public.ascent_profiles(owner,revision,payload)
  values(auth.uid(),1,content) on conflict do nothing returning revision into ver;
 else
  update public.ascent_profiles set revision=revision+1,payload=content,changed_at=now()
   where owner=auth.uid() and revision=expected returning revision into ver;
 end if;
 return coalesce(ver,0);
end;
$$;
revoke all on function public.ascent_save(bigint,jsonb) from public,anon;
grant execute on function public.ascent_save(bigint,jsonb) to authenticated;
commit;

-- Apply via the Supabase SQL Editor. Only the server role can reserve calls.
begin;
create table if not exists public.ascent_ai_users(
 owner uuid primary key references auth.users(id) on delete cascade,
 last_ok timestamptz, until_time timestamptz, ticket uuid,
 attempt_day date, attempts integer not null default 0);
create table if not exists public.ascent_ai_counters(
 provider text primary key, usage_day date not null, hits integer not null);
alter table public.ascent_ai_users enable row level security;
alter table public.ascent_ai_counters enable row level security;
revoke all on public.ascent_ai_users, public.ascent_ai_counters from public,anon,authenticated;
-- Optional owner-specific daily overrides are set by a database administrator.
create table if not exists public.ascent_ai_limits(
 owner uuid primary key references auth.users(id) on delete cascade,
 cap int not null check(cap between 1 and 100));
alter table public.ascent_ai_limits enable row level security;
revoke all on public.ascent_ai_limits from public,anon,authenticated;
create or replace function public.ascent_quota(who uuid, token_id uuid, operation text)
returns text language plpgsql security definer set search_path='' as $$
declare u public.ascent_ai_users%rowtype; today_utc date := (now() at time zone 'UTC')::date; maximum int; used_count int;
begin
 if token_id is null or who is null then return 'invalid'; end if;
 if operation='start' then
  insert into public.ascent_ai_users(owner) values(who) on conflict do nothing;
 end if;
 select * into u from public.ascent_ai_users where owner=who for update;
 if not found then return 'invalid';end if;
 if operation='start' then

  if u.until_time>now() then return 'busy';end if;
  if u.attempt_day=today_utc and u.attempts>=coalesce((select cap from public.ascent_ai_limits where owner=who),5) then return 'daily';end if;
  update public.ascent_ai_users set ticket=token_id,until_time=now()+interval '100 seconds',
   attempts=case when attempt_day=today_utc then attempts+1 else 1 end,attempt_day=today_utc where owner=who;
  return 'ok';
 end if;
 if u.ticket is distinct from token_id or u.until_time<now() then return 'invalid';end if;
 if operation in ('success','failed') then
  update public.ascent_ai_users set ticket=null, until_time=null,last_ok=case when operation='success' then now() else last_ok end where owner=who;
  return 'ok';
 end if;
 maximum=case operation when 'Cloudflare' then 150 when 'Groq' then 32 when 'OpenRouter' then 40 else 0 end;
 if maximum=0 then return 'invalid';end if;
 insert into public.ascent_ai_counters as c(provider,usage_day,hits) values(operation,today_utc,1)
 on conflict(provider) do update set hits=case when c.usage_day=today_utc then c.hits+1 else 1 end,usage_day=today_utc
 where c.usage_day<>today_utc or c.hits<maximum returning hits into used_count;
 if used_count is null then return 'full'; end if;
 return 'ok';
end;
$$;
revoke all on function public.ascent_quota(uuid,uuid,text) from public,anon,authenticated;
grant execute on function public.ascent_quota(uuid,uuid,text) to service_role;
commit;

begin;
create or replace function public.ascent_my_usage()
returns jsonb language sql stable security definer set search_path = ''
as $$
 with me as (
   select auth.uid() as id, (now() at time zone 'UTC')::date as today
 ), tally as (
   select coalesce((select cap from public.ascent_ai_limits where owner=me.id),5) as cap,
     case when u.attempt_day = me.today then u.attempts else 0 end as used,
     (me.today + 1)::timestamp at time zone 'UTC' as reset_at
   from me left join public.ascent_ai_users u on u.owner=me.id where me.id is not null
 )
 select jsonb_build_object('cap',cap,'remaining',greatest(0,cap-used),'reset_at',reset_at) from tally;
$$;
revoke all on function public.ascent_my_usage() from public,anon;
grant execute on function public.ascent_my_usage() to authenticated;
notify pgrst,'reload schema';
commit;
