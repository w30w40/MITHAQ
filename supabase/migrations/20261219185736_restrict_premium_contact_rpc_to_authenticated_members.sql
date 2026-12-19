-- Prevent anonymous visitors from calling the SECURITY DEFINER RPC that returns premium contact numbers.
-- Signed-in access remains available; management RPCs already enforce primary-admin checks.
REVOKE ALL ON FUNCTION public.mithaq_premium_contacts() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mithaq_premium_contacts() TO authenticated;
