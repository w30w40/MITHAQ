-- Restrict owner-only administration endpoints to the primary administrator.
-- Moderators retain only reports, biography review, and account suspend/reactivate.
begin;

do $$
declare
  item record;
  definition text;
  patched integer := 0;
  target_names text[] := array[
    'mithaq_admin_list_members',
    'mithaq_admin_list_moderators',
    'mithaq_admin_list_subscriptions',
    'mithaq_admin_manageable_members',
    'mithaq_admin_site_analytics',
    'mithaq_admin_stats',
    'mithaq_manage_premium_contact',
    'mithaq_premium_contacts_admin',
    'mithaq_manage_premium_subscription',
    'mithaq_manage_moderator'
  ];
begin
  for item in
    select p.oid, p.proname
    from pg_proc p
    join pg_namespace n on n.oid=p.pronamespace
    where n.nspname='public' and p.proname = any(target_names)
  loop
    definition := pg_get_functiondef(item.oid);
    if position('mithaq_is_admin()' in definition) = 0 then
      raise exception 'Expected admin guard missing from %', item.proname;
    end if;
    definition := replace(definition, 'mithaq_is_admin()', 'mithaq_is_primary_admin()');
    execute definition;
    patched := patched + 1;
  end loop;

  if patched <> cardinality(target_names) then
    raise exception 'Expected to harden % functions, found %', cardinality(target_names), patched;
  end if;
end;
$$;

-- These privileged management RPCs do not need anonymous execution.
revoke all on function public.mithaq_manage_premium_contact(text,uuid,text,text,boolean) from public, anon;
revoke all on function public.mithaq_premium_contacts_admin() from public, anon;
revoke all on function public.mithaq_manage_premium_subscription(text,uuid,text,text,numeric,text,timestamptz,timestamptz) from public, anon;
revoke all on function public.mithaq_manage_moderator(text,uuid) from public, anon;

grant execute on function public.mithaq_manage_premium_contact(text,uuid,text,text,boolean) to authenticated;
grant execute on function public.mithaq_premium_contacts_admin() to authenticated;
grant execute on function public.mithaq_manage_premium_subscription(text,uuid,text,text,numeric,text,timestamptz,timestamptz) to authenticated;
grant execute on function public.mithaq_manage_moderator(text,uuid) to authenticated;

commit;
