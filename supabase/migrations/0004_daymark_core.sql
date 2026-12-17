begin;
alter table public.profiles add column if not exists plan text not null default 'free' check(plan in ('free','plus','household'));
create table if not exists public.spaces(id uuid primary key default gen_random_uuid(),name text not null check(char_length(btrim(name)) between 1 and 80),kind text not null default 'personal' check(kind in ('personal','household')),owner_id uuid not null references public.profiles(id) on delete cascade,created_at timestamptz not null default now());
create table if not exists public.space_members(space_id uuid not null references public.spaces(id) on delete cascade,user_id uuid not null references public.profiles(id) on delete cascade,role text not null default 'member' check(role in ('owner','admin','member')),created_at timestamptz not null default now(),primary key(space_id,user_id));
create table if not exists public.user_preferences(user_id uuid primary key references public.profiles(id) on delete cascade,currency text not null default 'PHP' check(currency ~ '^[A-Z]{3}$'),timezone text not null default 'Asia/Manila',date_format text not null default 'd MMM yyyy',updated_at timestamptz not null default now());
create table if not exists public.tasks(id uuid primary key default gen_random_uuid(),space_id uuid not null references public.spaces(id) on delete cascade,created_by uuid not null references public.profiles(id) on delete cascade,title text not null check(char_length(btrim(title)) between 2 and 120),description text check(description is null or char_length(description)<=1000),status text not null default 'todo' check(status in ('todo','in_progress','done')),priority text not null default 'medium' check(priority in ('low','medium','high')),due_at timestamptz,completed_at timestamptz,recurrence text check(recurrence is null or recurrence in ('daily','weekly','monthly','yearly')),created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.reminders(id uuid primary key default gen_random_uuid(),space_id uuid not null references public.spaces(id) on delete cascade,created_by uuid not null references public.profiles(id) on delete cascade,task_id uuid references public.tasks(id) on delete set null,title text not null check(char_length(btrim(title)) between 2 and 120),notes text check(notes is null or char_length(notes)<=1000),scheduled_at timestamptz not null,recurrence text check(recurrence is null or recurrence in ('daily','weekly','monthly','yearly')),notification_times jsonb not null default '[]'::jsonb check(jsonb_typeof(notification_times)='array'),is_done boolean not null default false,created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.bills(id uuid primary key default gen_random_uuid(),space_id uuid not null references public.spaces(id) on delete cascade,created_by uuid not null references public.profiles(id) on delete cascade,title text not null check(char_length(btrim(title)) between 2 and 120),amount numeric(12,2) not null check(amount>=0),currency text not null default 'PHP' check(currency ~ '^[A-Z]{3}$'),due_date date not null,status text not null default 'unpaid' check(status in ('unpaid','paid','cancelled')),paid_at timestamptz,recurrence text check(recurrence is null or recurrence in ('monthly','quarterly','yearly')),notes text check(notes is null or char_length(notes)<=1000),created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.subscriptions(id uuid primary key default gen_random_uuid(),space_id uuid not null references public.spaces(id) on delete cascade,created_by uuid not null references public.profiles(id) on delete cascade,name text not null check(char_length(btrim(name)) between 2 and 120),amount numeric(12,2) not null check(amount>=0),currency text not null default 'PHP' check(currency ~ '^[A-Z]{3}$'),billing_cycle text not null check(billing_cycle in ('weekly','monthly','quarterly','yearly')),next_billing_date date not null,trial_ends_at date,website_url text check(website_url is null or website_url ~ '^https?://'),notes text check(notes is null or char_length(notes)<=1000),status text not null default 'active' check(status in ('active','paused','cancelled')),created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.calendar_events(id uuid primary key default gen_random_uuid(),space_id uuid not null references public.spaces(id) on delete cascade,created_by uuid not null references public.profiles(id) on delete cascade,title text not null check(char_length(btrim(title)) between 2 and 120),description text check(description is null or char_length(description)<=1000),starts_at timestamptz not null,ends_at timestamptz,all_day boolean not null default false,created_at timestamptz not null default now(),updated_at timestamptz not null default now(),constraint valid_event_range check(ends_at is null or ends_at>=starts_at));
create table if not exists public.notifications(id uuid primary key default gen_random_uuid(),user_id uuid not null references public.profiles(id) on delete cascade,space_id uuid references public.spaces(id) on delete cascade,title text not null check(char_length(btrim(title)) between 1 and 120),body text check(body is null or char_length(body)<=500),scheduled_at timestamptz not null,read_at timestamptz,created_at timestamptz not null default now());
create index if not exists tasks_space_due_idx on public.tasks(space_id,due_at) where status<>'done';
create index if not exists reminders_space_schedule_idx on public.reminders(space_id,scheduled_at) where is_done=false;
create index if not exists bills_space_due_idx on public.bills(space_id,due_date) where status='unpaid';
create index if not exists subscriptions_space_renewal_idx on public.subscriptions(space_id,next_billing_date) where status='active';
create index if not exists events_space_start_idx on public.calendar_events(space_id,starts_at);
create index if not exists notifications_user_schedule_idx on public.notifications(user_id,scheduled_at);
create or replace function public.is_space_member(target_space uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.space_members sm where sm.space_id=target_space and sm.user_id=(select auth.uid())) $$;
create or replace function public.is_space_owner(target_space uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.spaces s where s.id=target_space and s.owner_id=(select auth.uid())) $$;
create or replace function public.enforce_household_plan() returns trigger language plpgsql security definer set search_path='' as $$ declare space_owner uuid; owner_plan text; member_count integer; begin select s.owner_id into space_owner from public.spaces s where s.id=new.space_id; select p.plan into owner_plan from public.profiles p where p.id=space_owner; select count(*) into member_count from public.space_members sm where sm.space_id=new.space_id; if member_count>0 and owner_plan<>'household' then raise exception 'Household sharing requires the Household plan'; end if; return new; end; $$;
drop trigger if exists space_members_plan_guard on public.space_members;
create trigger space_members_plan_guard before insert on public.space_members for each row execute function public.enforce_household_plan();
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path='' as $$ declare requested_name text; new_space uuid; begin requested_name:=nullif(btrim(new.raw_user_meta_data->>'display_name'),''); if requested_name is null or char_length(requested_name)<2 or char_length(requested_name)>60 then requested_name:='New member'; end if; insert into public.profiles(id,display_name) values(new.id,requested_name) on conflict(id) do nothing; insert into public.spaces(name,kind,owner_id) values('My space','personal',new.id) returning id into new_space; insert into public.space_members(space_id,user_id,role) values(new_space,new.id,'owner'); return new; end; $$;
insert into public.spaces(name,kind,owner_id) select 'My space','personal',p.id from public.profiles p where not exists(select 1 from public.space_members sm where sm.user_id=p.id);
insert into public.space_members(space_id,user_id,role) select s.id,s.owner_id,'owner' from public.spaces s where not exists(select 1 from public.space_members sm where sm.space_id=s.id and sm.user_id=s.owner_id);
alter table public.spaces enable row level security;alter table public.space_members enable row level security;alter table public.user_preferences enable row level security;alter table public.tasks enable row level security;alter table public.reminders enable row level security;alter table public.bills enable row level security;alter table public.subscriptions enable row level security;alter table public.calendar_events enable row level security;alter table public.notifications enable row level security;
create policy "space members can read their spaces" on public.spaces for select to authenticated using(public.is_space_member(id));
create policy "users can create owned spaces" on public.spaces for insert to authenticated with check(owner_id=(select auth.uid()));
create policy "owners can update spaces" on public.spaces for update to authenticated using(owner_id=(select auth.uid())) with check(owner_id=(select auth.uid()));
create policy "space members can read membership" on public.space_members for select to authenticated using(public.is_space_member(space_id));
create policy "space owners can add members" on public.space_members for insert to authenticated with check(public.is_space_owner(space_id));
create policy "space owners can remove members" on public.space_members for delete to authenticated using(public.is_space_owner(space_id));
create policy "users manage their preferences" on public.user_preferences for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy "members manage tasks in their spaces" on public.tasks for all to authenticated using(public.is_space_member(space_id)) with check(public.is_space_member(space_id) and created_by=(select auth.uid()));
create policy "members manage reminders in their spaces" on public.reminders for all to authenticated using(public.is_space_member(space_id)) with check(public.is_space_member(space_id) and created_by=(select auth.uid()));
create policy "members manage bills in their spaces" on public.bills for all to authenticated using(public.is_space_member(space_id)) with check(public.is_space_member(space_id) and created_by=(select auth.uid()));
create policy "members manage subscriptions in their spaces" on public.subscriptions for all to authenticated using(public.is_space_member(space_id)) with check(public.is_space_member(space_id) and created_by=(select auth.uid()));
create policy "members manage calendar events in their spaces" on public.calendar_events for all to authenticated using(public.is_space_member(space_id)) with check(public.is_space_member(space_id) and created_by=(select auth.uid()));
create policy "users read own notifications" on public.notifications for select to authenticated using(user_id=(select auth.uid()));
create policy "users update own notifications" on public.notifications for update to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
grant select,insert,update,delete on public.spaces,public.space_members,public.user_preferences,public.tasks,public.reminders,public.bills,public.subscriptions,public.calendar_events,public.notifications to authenticated;
grant execute on function public.is_space_member(uuid),public.is_space_owner(uuid) to authenticated;
commit;

-- Plan assignment is an administrative operation until verified billing is added.
create or replace function public.prevent_self_plan_change()
returns trigger language plpgsql set search_path = ''
as $$
begin
  if new.plan is distinct from old.plan and (select auth.uid()) is not null then
    raise exception 'Plan changes are managed by Daymark administrators';
  end if;
  return new;
end;
$$;
drop trigger if exists profiles_plan_guard on public.profiles;
create trigger profiles_plan_guard before update of plan on public.profiles
for each row execute function public.prevent_self_plan_change();

-- A free/Plus account cannot create or convert a space into a household space.
create or replace function public.guard_household_space_plan()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare owner_plan text;
begin
  if new.kind = 'household' then
    select p.plan into owner_plan from public.profiles p where p.id = new.owner_id;
    if owner_plan <> 'household' then
      raise exception 'Household spaces require the Household plan';
    end if;
  end if;
  return new;
end;
$$;
drop trigger if exists spaces_household_plan_guard on public.spaces;
create trigger spaces_household_plan_guard before insert or update of kind, owner_id on public.spaces
for each row execute function public.guard_household_space_plan();
