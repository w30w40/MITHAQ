-- Restore the admin full-profile save RPC used by the MITHAQ editor.
-- Only the primary administrator can edit another member's profile.
-- The two profile writes execute in one PostgreSQL transaction.
CREATE OR REPLACE FUNCTION public.mithaq_admin_update_member_full_profile(
  p_member_id uuid,
  p_display_name text,
  p_country text,
  p_region text,
  p_marriage_type text,
  p_life_text text,
  p_details jsonb
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_actor uuid := (SELECT auth.uid());
BEGIN
  IF v_actor IS NULL OR NOT EXISTS (
    SELECT 1
    FROM private.admin_users a
    JOIN public.profiles actor ON actor.id = a.user_id
    WHERE a.user_id = v_actor
      AND actor.account_status = 'active'
  ) THEN
    RAISE EXCEPTION 'primary_admin_required' USING ERRCODE = '42501';
  END IF;

  IF p_member_id IS NULL THEN
    RAISE EXCEPTION 'member_id_required' USING ERRCODE = '22023';
  END IF;
  IF NULLIF(btrim(COALESCE(p_display_name, '')), '') IS NULL THEN
    RAISE EXCEPTION 'display_name_required' USING ERRCODE = '22023';
  END IF;
  IF jsonb_typeof(COALESCE(p_details, '{}'::jsonb)) <> 'object' THEN
    RAISE EXCEPTION 'profile_details_must_be_object' USING ERRCODE = '22023';
  END IF;
  PERFORM 1 FROM public.profiles WHERE id = p_member_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'member_profile_not_found' USING ERRCODE = 'P0002';
  END IF;

  INSERT INTO public.profile_details (id, details, updated_at)
  VALUES (p_member_id, COALESCE(p_details, '{}'::jsonb), now())
  ON CONFLICT (id) DO UPDATE
    SET details = EXCLUDED.details, updated_at = now();

  UPDATE public.profiles
     SET display_name = btrim(p_display_name),
         country = NULLIF(btrim(COALESCE(p_country, '')), ''),
         region = NULLIF(btrim(COALESCE(p_region, '')), ''),
         marriage_type = NULLIF(btrim(COALESCE(p_marriage_type, '')), ''),
         life_text = COALESCE(p_life_text, ''),
         bio_review_status = 'approved',
         is_published = true,
         updated_at = now()
   WHERE id = p_member_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.mithaq_admin_update_member_full_profile(uuid,text,text,text,text,text,jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mithaq_admin_update_member_full_profile(uuid,text,text,text,text,text,jsonb) TO authenticated;
