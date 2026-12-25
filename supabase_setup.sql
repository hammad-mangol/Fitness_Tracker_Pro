-- Run once in the Supabase SQL Editor.
-- WARNING: the drop lines delete these tables and their data. They only clear
-- out earlier trial tables, so do not run this again once you have real data.
drop table if exists exercise_sets, workout_sets, saved_exercises, workouts, profiles;

create table profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text, email text, goal text, height text, weight text,
  age text, gender text, activity text, environment text
);

create table workouts (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null,
  date timestamptz not null default now(),
  minutes int not null,
  exercises text[] not null default '{}',
  total_sets int not null default 0
);

create table workout_sets (
  id bigint generated always as identity primary key,
  workout_id uuid not null references workouts(id) on delete cascade,
  exercise text not null,
  set_number int not null,
  weight_kg int not null default 0,
  reps int not null default 0
);

create table saved_exercises (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  exercise_name text not null,
  primary key (user_id, exercise_name)
);

alter table profiles enable row level security;
alter table workouts enable row level security;
alter table workout_sets enable row level security;
alter table saved_exercises enable row level security;

create policy "own profile" on profiles for all to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
create policy "own workouts" on workouts for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own saved exercises" on saved_exercises for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own sets" on workout_sets for all to authenticated
  using (exists (select 1 from workouts w where w.id = workout_id and w.user_id = auth.uid()))
  with check (exists (select 1 from workouts w where w.id = workout_id and w.user_id = auth.uid()));

grant select, insert, update, delete on profiles, workouts, workout_sets, saved_exercises to authenticated;
