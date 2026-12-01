-- CareerConnect SA starter schema for Supabase/PostgreSQL
-- Run in Supabase SQL Editor. Review and test policies before production use.
create extension if not exists pgcrypto;

create type public.account_role as enum ('seeker','employer','admin');
create type public.opportunity_type as enum ('Job','Learnership','Internship','Bursary');
create type public.opportunity_status as enum ('pending','published','rejected','expired');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role public.account_role not null default 'seeker',
  province text,
  education text,
  career_interest text,
  bio text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.employers (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  organisation_name text not null,
  website text,
  contact_email text,
  verification_status text not null default 'pending' check (verification_status in ('pending','verified','rejected')),
  created_at timestamptz not null default now()
);

create table public.opportunities (
  id uuid primary key default gen_random_uuid(),
  employer_id uuid references public.employers(id) on delete set null,
  created_by uuid not null references auth.users(id) on delete cascade,
  title text not null,
  organisation_name text not null,
  type public.opportunity_type not null,
  province text not null,
  location text,
  work_mode text,
  description text not null,
  application_url text,
  source_url text,
  closing_date date,
  status public.opportunity_status not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.saved_opportunities (
  user_id uuid not null references auth.users(id) on delete cascade,
  opportunity_id uuid not null references public.opportunities(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, opportunity_id)
);

create table public.applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  opportunity_id uuid not null references public.opportunities(id) on delete cascade,
  status text not null default 'Interested' check (status in ('Interested','Preparing','Applied','Interview','Outcome received')),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, opportunity_id)
);

-- Role is selected during registration, but users must not be allowed to promote themselves to admin.
-- Admin status should be assigned manually by a trusted project owner in the Supabase dashboard.
create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

alter table public.profiles enable row level security;
alter table public.employers enable row level security;
alter table public.opportunities enable row level security;
alter table public.saved_opportunities enable row level security;
alter table public.applications enable row level security;

create policy "Profiles are viewable by owner and admins"
on public.profiles for select using (id = auth.uid() or public.is_admin());
create policy "Users create own seeker or employer profile"
on public.profiles for insert with check (id = auth.uid() and role in ('seeker','employer'));
create policy "Users update own profile without changing role"
on public.profiles for update using (id = auth.uid()) with check (id = auth.uid() and role = (select p.role from public.profiles p where p.id = auth.uid()));

create policy "Employer owners and admins view employer records"
on public.employers for select using (owner_id = auth.uid() or public.is_admin());
create policy "Users create employer record for themselves"
on public.employers for insert with check (owner_id = auth.uid() and exists(select 1 from public.profiles p where p.id = auth.uid() and p.role = 'employer'));
create policy "Employer owners update own unverified details"
on public.employers for update using (owner_id = auth.uid() and verification_status = 'pending') with check (owner_id = auth.uid() and verification_status = 'pending');

create policy "Published opportunities are public"
on public.opportunities for select using (status = 'published' or created_by = auth.uid() or public.is_admin());
create policy "Employers submit pending opportunities"
on public.opportunities for insert with check (
  created_by = auth.uid()
  and status = 'pending'
  and exists(select 1 from public.profiles p where p.id = auth.uid() and p.role = 'employer')
);
create policy "Admins manage opportunities"
on public.opportunities for all using (public.is_admin()) with check (public.is_admin());

create policy "Users manage own saved opportunities"
on public.saved_opportunities for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "Users manage own application tracker"
on public.applications for all using (user_id = auth.uid()) with check (user_id = auth.uid());

-- New users receive a seeker profile by default. The client may request employer role
-- during signup; production implementation should validate employer onboarding separately.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
declare requested_role text;
begin
  requested_role := coalesce(new.raw_user_meta_data->>'role','seeker');
  if requested_role not in ('seeker','employer') then requested_role := 'seeker'; end if;
  insert into public.profiles (id, full_name, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name',''), requested_role::public.account_role)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create index opportunities_public_search_idx on public.opportunities(status, type, province, created_at desc);
create index opportunities_created_by_idx on public.opportunities(created_by);
create index applications_user_idx on public.applications(user_id, created_at desc);
