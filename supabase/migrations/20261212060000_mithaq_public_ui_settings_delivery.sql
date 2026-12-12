begin;
create or replace function public.mithaq_ui_get_published_settings()
returns table(setting_key text,setting_value jsonb,updated_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
 select s.setting_key,s.setting_value,s.updated_at
 from public.mithaq_ui_settings s
 where s.setting_key like 'ui.element.%'
 order by s.setting_key;
$$;
revoke all on function public.mithaq_ui_get_published_settings() from public;
grant execute on function public.mithaq_ui_get_published_settings() to anon,authenticated;
commit;