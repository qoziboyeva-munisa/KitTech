-- ============================================================
-- Origami O'qish — Supabase PostgreSQL Schema
-- Run this in: Supabase Dashboard → SQL Editor → Run
-- ============================================================

-- ── Grades ───────────────────────────────────────────────────
create table if not exists grades (
  id   serial primary key,
  name text not null
);

insert into grades (id, name) values
  (1, '1-sinf'),
  (2, '2-sinf'),
  (3, '3-sinf'),
  (4, '4-sinf')
on conflict (id) do nothing;

-- ── Lessons ──────────────────────────────────────────────────
create table if not exists lessons (
  id          serial primary key,
  grade_id    integer not null references grades(id) on delete cascade,
  title       text    not null,
  description text    not null default '',
  image_url   text    not null default '',
  video_url   text    not null default '',
  created_at  timestamptz not null default now()
);

-- ── Lesson Stages (steps) ─────────────────────────────────────
create table if not exists lesson_stages (
  id          serial primary key,
  lesson_id   integer not null references lessons(id) on delete cascade,
  stage_order integer not null,
  title       text    not null,
  description text    not null default '',
  image_url   text    not null default '',
  video_url   text    not null default ''
);

-- ── Materials ─────────────────────────────────────────────────
create table if not exists materials (
  id          serial primary key,
  name        text    not null,
  description text    not null default '',
  image_url   text    not null default '',
  created_at  timestamptz not null default now()
);

-- ── Shared Products (Gallery) ─────────────────────────────────
create table if not exists shared_products (
  id            serial primary key,
  uploader_name text    not null,
  grade_id      integer not null references grades(id) on delete cascade,
  grade_name    text    not null,
  title         text    not null,
  description   text    not null default '',
  image_url     text    not null default '',
  created_at    timestamptz not null default now()
);

-- ── Completed Lessons (per user) ─────────────────────────────
create table if not exists completed_lessons (
  id         serial primary key,
  user_id    uuid    not null references auth.users(id) on delete cascade,
  lesson_id  integer not null references lessons(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, lesson_id)
);

-- ── Row Level Security ────────────────────────────────────────
alter table grades          enable row level security;
alter table lessons         enable row level security;
alter table lesson_stages   enable row level security;
alter table materials       enable row level security;
alter table shared_products enable row level security;
alter table completed_lessons enable row level security;

-- Public read access for content tables
create policy "Public read grades"          on grades          for select using (true);
create policy "Public read lessons"         on lessons         for select using (true);
create policy "Public read lesson_stages"   on lesson_stages   for select using (true);
create policy "Public read materials"       on materials       for select using (true);
create policy "Public read shared_products" on shared_products for select using (true);

-- Anyone can insert a shared product (gallery upload)
create policy "Anyone can share product" on shared_products for insert with check (true);

-- Completed lessons: each user can only see / write their own rows
create policy "User reads own completions"
  on completed_lessons for select
  using (auth.uid() = user_id);

create policy "User inserts own completions"
  on completed_lessons for insert
  with check (auth.uid() = user_id);

-- ── Storage Buckets (run separately if needed) ────────────────
-- insert into storage.buckets (id, name, public) values
--   ('lesson-videos', 'lesson-videos', true),
--   ('lesson-images', 'lesson-images', true),
--   ('product-images', 'product-images', true)
-- on conflict do nothing;
