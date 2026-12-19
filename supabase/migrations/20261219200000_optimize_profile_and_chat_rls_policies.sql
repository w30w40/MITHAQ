-- Improve RLS policy evaluation and remove duplicate equivalent profile policies.
ALTER POLICY mithaq_chat_blocks_own ON public.mithaq_chat_blocks
  USING (blocker_id = (SELECT auth.uid()))
  WITH CHECK (blocker_id = (SELECT auth.uid()));

ALTER POLICY mithaq_chat_hidden_own ON public.mithaq_chat_hidden_messages
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

ALTER POLICY mithaq_chat_preferences_own ON public.mithaq_chat_preferences
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

ALTER POLICY mithaq_chat_reports_insert ON public.mithaq_chat_reports
  WITH CHECK (reporter_id = (SELECT auth.uid()));

ALTER POLICY mithaq_chat_reports_read_own ON public.mithaq_chat_reports
  USING (reporter_id = (SELECT auth.uid()));

ALTER POLICY members_insert_own_profile_details ON public.profile_details
  WITH CHECK (id = (SELECT auth.uid()));

ALTER POLICY members_read_own_profile_details ON public.profile_details
  USING (id = (SELECT auth.uid()));

ALTER POLICY members_update_own_profile_details ON public.profile_details
  USING (id = (SELECT auth.uid()))
  WITH CHECK (id = (SELECT auth.uid()));

ALTER POLICY members_insert_own_public_profile ON public.profiles
  WITH CHECK (id = (SELECT auth.uid()));

ALTER POLICY members_update_own_public_profile ON public.profiles
  USING (id = (SELECT auth.uid()))
  WITH CHECK (id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Create own profile" ON public.profiles;
DROP POLICY IF EXISTS "Update own profile" ON public.profiles;
