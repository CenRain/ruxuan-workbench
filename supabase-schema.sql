-- 儒轩工作台 · Supabase 数据表结构
-- 在 Supabase 控制台 → SQL Editor 中粘贴本文件全部内容并执行一次即可。
-- 执行后，再到 Authentication → Providers → Email 中关闭 "Confirm email"，
-- 这样用工作台注册即可直接登录（免邮件验证）。

create extension if not exists "pgcrypto";

-- 客户表
create table if not exists clients (
  id text primary key,
  user_id uuid not null,
  name text default '',
  phone text default '',
  need text default '',
  created_at timestamptz default now()
);

-- 档期头表（一条档期可能连续多天）
create table if not exists schedules (
  id text primary key,
  user_id uuid not null,
  client_id text default '',
  client_name text default '',
  start_date text default '',
  end_date text default '',
  settled boolean default false,
  theme text default '',
  content text default '',
  location text default '',
  created_at timestamptz default now()
);

-- 档期每日明细表（每天一行；删除档期 = 删除该档期所有日行，天然无残留）
create table if not exists schedule_days (
  id text primary key,
  user_id uuid not null,
  schedule_id text default '',
  client_id text default '',
  client_name text default '',
  date text default '',
  price numeric default 0,
  reim_transport numeric default 0,
  reim_accommodation numeric default 0,
  note text default '',
  deliverable text default '',
  created_at timestamptz default now()
);

-- 权限：让已登录用户可读写自己的表
grant all on clients to authenticated;
grant all on schedules to authenticated;
grant all on schedule_days to authenticated;

-- 行级安全：只允许访问属于自己（auth.uid）的数据
alter table clients enable row level security;
alter table schedules enable row level security;
alter table schedule_days enable row level security;

drop policy if exists "own clients" on clients;
create policy "own clients" on clients for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "own schedules" on schedules;
create policy "own schedules" on schedules for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "own days" on schedule_days;
create policy "own days" on schedule_days for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
