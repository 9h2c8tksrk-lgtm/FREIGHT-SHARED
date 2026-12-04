-- Freight Shared: Supabase schema (already applied to the project as migration "freight_shared_init").
-- Kept here for reference / to recreate the database.

create table public.fs_members (
  email text primary key check (email = lower(email)),
  added_at timestamptz not null default now()
);
create table public.fs_config (
  key text primary key,
  value jsonb not null,
  updated_by uuid,
  updated_at timestamptz not null default now()
);
create table public.fs_trucks (
  id uuid primary key default gen_random_uuid(),
  from_site text not null,
  to_site text not null,
  status text not null default 'Loading' check (status in ('Loading','On the road','Arrived','Unloaded')),
  depart text not null default '',
  eta text not null default '',
  arrived text not null default '',
  ref text not null default '',
  notes text not null default '',
  items jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);
create table public.fs_msgs (
  id uuid primary key default gen_random_uuid(),
  truck_id uuid not null references public.fs_trucks(id) on delete cascade,
  text text not null check (char_length(text) between 1 and 1000),
  by_user uuid,
  by_name text not null default '',
  site text not null default '',
  at text not null default '',
  ts timestamptz not null default now()
);
create index fs_msgs_truck_idx on public.fs_msgs(truck_id, ts);

create or replace function public.fs_is_member()
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.fs_members m where m.email = lower(coalesce(auth.jwt()->>'email',''))) $$;
revoke all on function public.fs_is_member() from public, anon;
grant execute on function public.fs_is_member() to authenticated;

alter table public.fs_members enable row level security;
alter table public.fs_config enable row level security;
alter table public.fs_trucks enable row level security;
alter table public.fs_msgs enable row level security;

create policy fs_members_self on public.fs_members for select to authenticated
  using (email = lower(coalesce(auth.jwt()->>'email','')));
create policy fs_config_all on public.fs_config for all to authenticated
  using ((select public.fs_is_member())) with check ((select public.fs_is_member()));
create policy fs_trucks_all on public.fs_trucks for all to authenticated
  using ((select public.fs_is_member())) with check ((select public.fs_is_member()));
create policy fs_msgs_select on public.fs_msgs for select to authenticated
  using ((select public.fs_is_member()));
create policy fs_msgs_insert on public.fs_msgs for insert to authenticated
  with check ((select public.fs_is_member()) and by_user = (select auth.uid()));

alter publication supabase_realtime add table public.fs_trucks, public.fs_msgs, public.fs_config;
