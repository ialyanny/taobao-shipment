-- 淘寶集運管理 - 帳務結算與收款追蹤資料表
-- 使用方法：登入 https://supabase.com → 選擇專案 → 左側 SQL Editor → New query → 貼上全部 → Run（可重複執行）

create table if not exists public.settlements (
  id text primary key,
  batch_id text,
  batch_name text not null,
  group_name text not null,
  members jsonb not null default '[]'::jsonb,
  ship_rate numeric not null default 10,
  fx_rate numeric not null default 5,
  items jsonb not null default '[]'::jsonb,
  total_weight numeric not null default 0,
  total_goods_rmb numeric not null default 0,
  total_ship_rmb numeric not null default 0,
  total_rmb numeric not null default 0,
  total_twd numeric not null default 0,
  status text not null default 'unpaid',
  paid_amount numeric not null default 0,
  paid_at bigint,
  note text,
  created_at bigint not null,
  updated_at bigint not null
);

create index if not exists idx_settlements_batch_id on public.settlements(batch_id);
create index if not exists idx_settlements_group_name on public.settlements(group_name);

alter table public.settlements enable row level security;

drop policy if exists "allow all" on public.settlements;
create policy "allow all" on public.settlements
  for all using (true) with check (true);

-- 啟用即時同步（若已存在會顯示錯誤，可忽略）
do $$
begin
  alter publication supabase_realtime add table public.settlements;
exception when others then null;
end $$;

notify pgrst, 'reload schema';
