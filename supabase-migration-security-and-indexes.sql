-- 淘寶集運管理 - 安全性強化（大發帳密移入私密表 app_secrets）與單號唯一索引
-- 使用方法：登入 https://supabase.com → 選擇專案 → 左側 SQL Editor → New query → 貼上全部 → Run（可重複安全執行）
-- 執行效果：
--   1. 自動將 public.settings 中原有的 dafa_user / dafa_pass 搬進受 RLS 保護的 public.app_secrets，並從公開 settings 表移除明文帳密
--   2. 建立僅限管理員 token 呼叫的 app_get_dafa_config / app_set_dafa_config RPC（一般使用者與未登入訪客再也讀不到大發密碼）
--   3. 自動清理 records 可能重複的 order_no（優先保留已有姓名／品項的紀錄），並建立 order_no 唯一索引與時間排序索引

create table if not exists public.app_secrets (
  key text primary key,
  value text not null,
  updated_at timestamptz not null default now()
);

alter table public.app_secrets enable row level security;
revoke all on public.app_secrets from public, anon, authenticated;

-- 1. 自動搬移現有 settings 內的大發帳號與密碼至 app_secrets，並自公開 settings 刪除
insert into public.app_secrets (key, value, updated_at)
select s.key, s.value, now()
  from public.settings s
 where s.key in ('dafa_user', 'dafa_pass')
   and coalesce(btrim(s.value), '') <> ''
on conflict (key) do update
   set value = excluded.value,
       updated_at = now()
 where coalesce(btrim(public.app_secrets.value), '') = '';

delete from public.settings where key in ('dafa_user', 'dafa_pass');

-- 2. 管理員專用：讀取大發帳號密碼
create or replace function public.app_get_dafa_config(p_token text)
returns json
language plpgsql security definer set search_path = public as $$
declare u text; p text;
begin
  perform public._app_require_admin(p_token);
  select value into u from public.app_secrets where key = 'dafa_user';
  select value into p from public.app_secrets where key = 'dafa_pass';
  return json_build_object(
    'dafa_user', coalesce(u, ''),
    'dafa_pass', coalesce(p, '')
  );
end $$;

-- 3. 管理員專用：儲存大發帳號密碼（同時清除公開 settings 殘留值）
create or replace function public.app_set_dafa_config(p_token text, p_user text, p_pass text)
returns void
language plpgsql security definer set search_path = public as $$
declare u text := btrim(coalesce(p_user, '')); p text := coalesce(p_pass, '');
begin
  perform public._app_require_admin(p_token);
  if u = '' or p = '' then
    raise exception '大發帳號與密碼不能空白' using errcode = 'P0422';
  end if;
  insert into public.app_secrets (key, value, updated_at)
  values ('dafa_user', u, now()), ('dafa_pass', p, now())
  on conflict (key) do update set value = excluded.value, updated_at = now();

  delete from public.settings where key in ('dafa_user', 'dafa_pass');
end $$;

revoke all on function public.app_get_dafa_config(text) from public, anon, authenticated;
revoke all on function public.app_set_dafa_config(text, text, text) from public, anon, authenticated;

grant execute on function public.app_get_dafa_config(text) to anon, authenticated;
grant execute on function public.app_set_dafa_config(text, text, text) to anon, authenticated;

-- 4. 確保 records.order_no 無重複後建立唯一索引，並加上常用排序索引
with ranked as (
  select id,
         row_number() over (
           partition by btrim(order_no)
           order by (case when coalesce(btrim(name), '') <> '' then 0 else 1 end),
                    (case when batch_id is not null then 0 else 1 end),
                    coalesce(time, 0) desc,
                    id asc
         ) as rn
    from public.records
   where coalesce(btrim(order_no), '') <> ''
)
delete from public.records r
 using ranked d
 where r.id = d.id
   and d.rn > 1;

create unique index if not exists records_order_no_uniq_idx
  on public.records (order_no)
  where coalesce(btrim(order_no), '') <> '';

create index if not exists records_time_desc_idx on public.records (time desc);
create index if not exists settlements_created_at_desc_idx on public.settlements (created_at desc);

notify pgrst, 'reload schema';
