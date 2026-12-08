-- The publishable/anon key ships inside the browser bundle, so it is not a secret.
-- An `anon`-wide `USING (true)` policy therefore publishes the whole CRM: lead phone
-- numbers, staff records and call notes readable (and writable) by anyone who opens
-- the page source. This is staff software; anonymous visitors only ever need to
-- create their own pending profile and read published documentation, and both of
-- those already have their own narrow policies.
--
-- Safe to run more than once.

-- 1. Drop the blanket policies.
DO $$
DECLARE r record;
BEGIN
  FOR r IN
    SELECT tablename, policyname FROM pg_policies
     WHERE schemaname = 'public'
       AND (policyname LIKE '% team access' OR 'anon' = ANY (roles))
       AND NOT (tablename = 'doc_pages' AND 'anon' = ANY (roles) AND cmd = 'SELECT')
  LOOP
    EXECUTE format('DROP POLICY %I ON public.%I', r.policyname, r.tablename);
  END LOOP;
END $$;

-- 2. The two public reads that are meant to be public.
DO $p$ BEGIN
  CREATE POLICY "Anyone reads published docs" ON public.doc_pages
    FOR SELECT TO anon, authenticated USING (status = 'published');
EXCEPTION WHEN duplicate_object THEN NULL; END $p$;

DO $p$ BEGIN
  CREATE POLICY "Published articles are public" ON public.support_articles
    FOR SELECT TO anon, authenticated USING (status = 'published');
EXCEPTION WHEN duplicate_object THEN NULL; END $p$;

DO $p$ BEGIN
  CREATE POLICY "Article categories are public" ON public.support_article_categories
    FOR SELECT TO anon, authenticated USING (true);
EXCEPTION WHEN duplicate_object THEN NULL; END $p$;

-- 3. Every protected table keeps exactly one blanket row for signed-in staff, so a
--    table added later is never silently unreachable. Credentials and money are the
--    exceptions: a blanket row there would hand every agent account the backup
--    secret or the invoice book.
DO $$
DECLARE
  r record;
  sensitive text[] := ARRAY['crm_backup_secret', 'credential_incidents',
                             'architect_auth_attempts', 'service_invoices'];
BEGIN
  FOR r IN
    SELECT c.relname AS tablename
      FROM pg_class c
      JOIN pg_namespace n ON n.oid = c.relnamespace
     WHERE n.nspname = 'public' AND c.relkind = 'r' AND c.relrowsecurity
       AND NOT EXISTS (SELECT 1 FROM pg_policies p
                        WHERE p.schemaname = 'public' AND p.tablename = c.relname)
  LOOP
    IF r.tablename = ANY (sensitive) THEN
      EXECUTE format(
        'CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (public.has_role(auth.uid(), ''admin''::public.app_role)) WITH CHECK (public.has_role(auth.uid(), ''admin''::public.app_role))',
        r.tablename || ' admins only', r.tablename);
    ELSE
      EXECUTE format(
        'CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (true) WITH CHECK (true)',
        r.tablename || ' signed-in staff', r.tablename);
    END IF;
  END LOOP;
END $$;

-- 4. The publishable key may read and write nothing anonymously, even by grant.
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon;
GRANT SELECT ON public.doc_pages, public.support_articles, public.support_article_categories TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO service_role;
