-- HUUMAN QUIZ – IUHER: chạy toàn bộ trong Supabase SQL Editor
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 email text,
 display_name text,
 role text not null default 'student' check (role in ('student','admin')),
 created_at timestamptz not null default now()
);
create table if not exists public.quizzes (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id) on delete cascade,
 title text not null,
 questions jsonb not null,
 created_at timestamptz not null default now()
);
create table if not exists public.attempts (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 quiz_id uuid not null references public.quizzes(id) on delete cascade,
 score numeric not null,
 correct integer not null,
 total integer not null,
 answers jsonb,
 created_at timestamptz not null default now()
);
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public as $$
begin
 insert into public.profiles(id,email) values(new.id,new.email)
 on conflict(id) do update set email=excluded.email;
 return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
 for each row execute procedure public.handle_new_user();
alter table public.profiles enable row level security;
alter table public.quizzes enable row level security;
alter table public.attempts enable row level security;
create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.profiles where id=auth.uid() and role='admin');
$$;
drop policy if exists "profile read self or admin" on public.profiles;
create policy "profile read self or admin" on public.profiles for select using(id=auth.uid() or public.is_admin());
drop policy if exists "profile update self" on public.profiles;
create policy "profile update self" on public.profiles for update using(id=auth.uid()) with check(id=auth.uid() and role='student');
drop policy if exists "quiz visible to signed in" on public.quizzes;
create policy "quiz visible to signed in" on public.quizzes for select to authenticated using(true);
drop policy if exists "quiz insert own" on public.quizzes;
create policy "quiz insert own" on public.quizzes for insert to authenticated with check(owner_id=auth.uid());
drop policy if exists "quiz update owner or admin" on public.quizzes;
create policy "quiz update owner or admin" on public.quizzes for update to authenticated using(owner_id=auth.uid() or public.is_admin()) with check(owner_id=auth.uid() or public.is_admin());
drop policy if exists "quiz delete owner or admin" on public.quizzes;
create policy "quiz delete owner or admin" on public.quizzes for delete to authenticated using(owner_id=auth.uid() or public.is_admin());
drop policy if exists "attempt insert self" on public.attempts;
create policy "attempt insert self" on public.attempts for insert to authenticated with check(user_id=auth.uid());
drop policy if exists "attempt read self or admin" on public.attempts;
create policy "attempt read self or admin" on public.attempts for select to authenticated using(user_id=auth.uid() or public.is_admin());
-- Sau khi đăng ký tài khoản quản trị, chạy lệnh dưới đây và thay EMAIL_ADMIN:
-- update public.profiles set role='admin' where email='EMAIL_ADMIN';
