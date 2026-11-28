-- 淘寶集運管理 - AI 截圖辨識私密設定表與 RPC
-- 使用方法：登入 https://supabase.com → 選擇專案 → 左側 SQL Editor → New query → 貼上全部 → Run（可重複執行）
-- 設計：
--   app_secrets  存放 API Key 等機密設定，開 RLS 且無任何 policy，anon 完全無法直接存取
--   app_vision_status     管理員查詢金鑰設定狀態（僅回傳遮罩字串，不回傳完整金鑰）
--   app_set_vision_config 管理員設定／清除 AI 金鑰與模型
--   app_get_vision_config 僅已登入且啟用之使用者可取得金鑰供前端直接呼叫 Vision API

create table if not exists public.app_secrets (
  key text primary key,
  value text not null,
  updated_at timestamptz not null default now()
);

alter table public.app_secrets enable row level security;
revoke all on public.app_secrets from public, anon, authenticated;

create or replace function public.app_vision_status(p_token text)
returns json
language plpgsql security definer set search_path = public as $$
declare k text; m text; masked text; prov text;
begin
  perform public._app_require_admin(p_token);
  select value into k from public.app_secrets where key = 'vision_api_key';
  select value into m from public.app_secrets where key = 'vision_model';
  if coalesce(k, '') = '' then
    return json_build_object('configured', false, 'masked', '', 'provider', '', 'model', coalesce(m, ''));
  end if;
  prov := case when k like 'AIza%' then 'Gemini' else 'Groq' end;
  masked := case when char_length(k) <= 10 then '****'
                 else left(k, 4) || '...' || right(k, 4) end;
  return json_build_object('configured', true, 'masked', masked, 'provider', prov, 'model', coalesce(m, ''));
end $$;

create or replace function public.app_set_vision_config(p_token text, p_api_key text, p_model text default '')
returns void
language plpgsql security definer set search_path = public as $$
declare k text := btrim(coalesce(p_api_key, '')); m text := btrim(coalesce(p_model, ''));
begin
  perform public._app_require_admin(p_token);
  if k = '' then
    delete from public.app_secrets where key = 'vision_api_key';
  else
    insert into public.app_secrets(key, value, updated_at)
    values ('vision_api_key', k, now())
    on conflict (key) do update set value = excluded.value, updated_at = now();
  end if;
  if m = '' then
    delete from public.app_secrets where key = 'vision_model';
  else
    insert into public.app_secrets(key, value, updated_at)
    values ('vision_model', m, now())
    on conflict (key) do update set value = excluded.value, updated_at = now();
  end if;
end $$;

create or replace function public.app_get_vision_config(p_token text)
returns json
language plpgsql security definer set search_path = public as $$
declare k text; m text;
begin
  perform public._app_user_by_token(p_token);
  select value into k from public.app_secrets where key = 'vision_api_key';
  select value into m from public.app_secrets where key = 'vision_model';
  if coalesce(k, '') = '' then
    raise exception '管理員尚未設定 AI 截圖辨識金鑰，請先到「後台管理」設定' using errcode = 'P0404';
  end if;
  return json_build_object('api_key', k, 'model', coalesce(m, ''));
end $$;

revoke all on function public.app_vision_status(text) from public, anon, authenticated;
revoke all on function public.app_set_vision_config(text, text, text) from public, anon, authenticated;
revoke all on function public.app_get_vision_config(text) from public, anon, authenticated;

grant execute on function public.app_vision_status(text) to anon, authenticated;
grant execute on function public.app_set_vision_config(text, text, text) to anon, authenticated;
grant execute on function public.app_get_vision_config(text) to anon, authenticated;

notify pgrst, 'reload schema';
