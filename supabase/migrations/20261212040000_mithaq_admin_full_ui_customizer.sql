-- MITHAQ: primary-admin visual and behavior settings foundation
begin;

create table if not exists public.mithaq_ui_settings (
  setting_key text primary key check (setting_key ~ '^[a-z0-9][a-z0-9._-]{1,119}$'),
  setting_value jsonb not null default '{}'::jsonb,
  updated_by uuid not null references auth.users(id),
  updated_at timestamptz not null default now(),
  check (pg_column_size(setting_value) <= 20000)
);

create table if not exists public.mithaq_ui_settings_audit (
  id bigint generated always as identity primary key,
  setting_key text not null,
  old_value jsonb,
  new_value jsonb not null,
  changed_by uuid not null references auth.users(id),
  changed_at timestamptz not null default now()
);

alter table public.mithaq_ui_settings enable row level security;
alter table public.mithaq_ui_settings_audit enable row level security;
revoke all on public.mithaq_ui_settings, public.mithaq_ui_settings_audit from public, anon, authenticated;

create or replace function public.mithaq_admin_list_ui_settings()
returns table(setting_key text, setting_value jsonb, updated_at timestamptz)
language plpgsql stable security definer set search_path = ''
as $$
begin
  if (select auth.uid()) is null or not public.mithaq_is_primary_admin() then
    raise exception 'not_authorized' using errcode = '42501';
  end if;
  return query select s.setting_key, s.setting_value, s.updated_at
  from public.mithaq_ui_settings s order by s.setting_key;
end;
$$;

create or replace function public.mithaq_admin_save_ui_setting(p_key text, p_value jsonb)
returns timestamptz
language plpgsql security definer set search_path = ''
as $$
declare v_old jsonb; v_updated timestamptz;
begin
  if (select auth.uid()) is null or not public.mithaq_is_primary_admin() then
    raise exception 'not_authorized' using errcode = '42501';
  end if;
  if p_key is null or p_key !~ '^[a-z0-9][a-z0-9._-]{1,119}$'
     or p_value is null or jsonb_typeof(p_value) <> 'object'
     or pg_column_size(p_value) > 20000 then
    raise exception 'invalid_setting' using errcode = '22023';
  end if;
  select setting_value into v_old from public.mithaq_ui_settings where setting_key=p_key;
  insert into public.mithaq_ui_settings(setting_key,setting_value,updated_by,updated_at)
  values(p_key,p_value,(select auth.uid()),now())
  on conflict(setting_key) do update
    set setting_value=excluded.setting_value,updated_by=excluded.updated_by,updated_at=now()
  returning updated_at into v_updated;
  insert into public.mithaq_ui_settings_audit(setting_key,old_value,new_value,changed_by)
  values(p_key,v_old,p_value,(select auth.uid()));
  return v_updated;
end;
$$;

revoke all on function public.mithaq_admin_list_ui_settings() from public, anon;
revoke all on function public.mithaq_admin_save_ui_setting(text,jsonb) from public, anon;
grant execute on function public.mithaq_admin_list_ui_settings() to authenticated;
grant execute on function public.mithaq_admin_save_ui_setting(text,jsonb) to authenticated;

commit;
