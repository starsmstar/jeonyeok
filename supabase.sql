-- 저녁 한 그릇 사용 통계. Supabase SQL 편집기에 통째로 붙여 한 번 실행.
-- 마신 양·대화는 받지 않는다. 브라우저(anon)는 넣기만 하고 읽지 못한다.
create table if not exists public.jy_events (
  id bigint generated always as identity primary key,
  uid uuid not null,
  day date not null,
  kind text not null check (kind in ('open','log','checkin','consent')),
  level int check (level between 0 and 999),
  days_used int check (days_used between 0 and 100000),
  created_at timestamptz not null default now(),
  unique (uid, day, kind)
);
alter table public.jy_events enable row level security;
drop policy if exists jy_insert on public.jy_events;
create policy jy_insert on public.jy_events for insert to anon
  with check (day between current_date - 2 and current_date + 2);
grant insert on public.jy_events to anon;
revoke select, update, delete on public.jy_events from anon;

-- 결과 보기용 요약 (대시보드 SQL 편집기에서 select * from public.jy_summary;)
create or replace view public.jy_summary with (security_invoker = true) as
select uid,
       min(day) as first_day,
       max(day) as last_day,
       count(distinct day) filter (where kind='open') as days_opened,
       count(distinct day) filter (where kind='log') as days_logged,
       count(distinct day) filter (where kind='checkin') as days_checkin,
       max(level) as level
from public.jy_events group by uid order by first_day;
revoke all on public.jy_summary from anon, authenticated;
