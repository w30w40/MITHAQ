begin;
create or replace function public.mithaq_admin_list_ui_settings_audit(p_key text default null,p_limit integer default 30)
returns table(id bigint,setting_key text,old_value jsonb,new_value jsonb,changed_at timestamptz)
language plpgsql stable security definer set search_path = ''
as $$
begin
 if (select auth.uid()) is null or not public.mithaq_is_primary_admin() then
  raise exception 'not_authorized' using errcode='42501';
 end if;
 return query select a.id,a.setting_key,a.old_value,a.new_value,a.changed_at
 from public.mithaq_ui_settings_audit a
 where p_key is null or a.setting_key=p_key
 order by a.changed_at desc,a.id desc
 limit greatest(1,least(coalesce(p_limit,30),100));
end;
$$;
create or replace function public.mithaq_admin_restore_ui_setting(p_audit_id bigint)
returns timestamptz
language plpgsql security definer set search_path = ''
as $$
declare v_key text; v_value jsonb; v_updated timestamptz;
begin
 if (select auth.uid()) is null or not public.mithaq_is_primary_admin() then
  raise exception 'not_authorized' using errcode='42501';
 end if;
 select a.setting_key,coalesce(a.old_value,'{}'::jsonb) into v_key,v_value
 from public.mithaq_ui_settings_audit a where a.id=p_audit_id;
 if v_key is null then raise exception 'audit_record_not_found' using errcode='P0002'; end if;
 v_updated:=public.mithaq_admin_save_ui_setting(v_key,v_value);
 return v_updated;
end;
$$;
revoke all on function public.mithaq_admin_list_ui_settings_audit(text,integer) from public,anon;
revoke all on function public.mithaq_admin_restore_ui_setting(bigint) from public,anon;
grant execute on function public.mithaq_admin_list_ui_settings_audit(text,integer) to authenticated;
grant execute on function public.mithaq_admin_restore_ui_setting(bigint) to authenticated;
commit;