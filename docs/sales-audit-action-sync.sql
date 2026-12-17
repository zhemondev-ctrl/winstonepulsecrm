-- PREPARATION ONLY. Apply to the verified canonical CRM project only after
-- isolated database/role tests, backup verification and explicit migration authorization.
-- No lead, assignment, report, employee role or existing data is modified.
BEGIN;
CREATE TABLE public.sales_audit_action_events (
  action_id uuid NOT NULL,
  revision integer NOT NULL CHECK (revision > 0),
  request_id uuid NOT NULL UNIQUE,
  window_from date NOT NULL,
  window_to date NOT NULL,
  title text NOT NULL CHECK (length(btrim(title)) BETWEEN 1 AND 160),
  owner_label text NOT NULL CHECK (length(btrim(owner_label)) BETWEEN 1 AND 120),
  due_date date NOT NULL,
  status text NOT NULL CHECK (status IN ('open','in_progress','done')),
  note text NOT NULL CHECK (length(btrim(note)) BETWEEN 1 AND 1000),
  actor_key text NOT NULL CHECK (length(actor_key) BETWEEN 1 AND 160),
  actor_label text NOT NULL CHECK (length(actor_label) BETWEEN 1 AND 160),
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  PRIMARY KEY (action_id, revision),
  CHECK (window_to >= window_from AND window_to - window_from < 30)
);
ALTER TABLE public.sales_audit_action_events ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.sales_audit_action_events FROM PUBLIC, anon, authenticated, service_role;
GRANT SELECT, INSERT ON public.sales_audit_action_events TO service_role;
CREATE INDEX sales_audit_action_window_idx ON public.sales_audit_action_events
  (window_from, window_to, action_id, revision DESC);

CREATE FUNCTION public.sales_audit_action_immutable() RETURNS trigger
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN RAISE EXCEPTION 'Sales audit action history is append-only'; END;
$$;
CREATE TRIGGER sales_audit_action_no_rewrite BEFORE UPDATE OR DELETE
  ON public.sales_audit_action_events FOR EACH ROW EXECUTE FUNCTION public.sales_audit_action_immutable();
REVOKE ALL ON FUNCTION public.sales_audit_action_immutable() FROM PUBLIC, anon, authenticated;

-- Invoker functions intentionally use the existing server-only service role.
CREATE FUNCTION public.read_sales_audit_action_events(_from date, _to date)
RETURNS jsonb LANGUAGE sql STABLE SET search_path = pg_catalog AS $$
  SELECT coalesce(jsonb_agg(to_jsonb(e) ORDER BY e.action_id,e.revision),'[]'::jsonb)
  FROM (
    SELECT * FROM public.sales_audit_action_events
    WHERE window_from = _from AND window_to = _to
    ORDER BY action_id,revision LIMIT 2001
  ) e;
$$;

CREATE FUNCTION public.append_sales_audit_action(
  _action uuid, _request uuid, _expected integer, _from date, _to date,
  _title text, _owner text, _due date, _status text, _note text,
  _actor text, _actor_label text
) RETURNS jsonb LANGUAGE plpgsql SET search_path = pg_catalog AS $$
DECLARE prior public.sales_audit_action_events%ROWTYPE;
latest public.sales_audit_action_events%ROWTYPE;
saved public.sales_audit_action_events%ROWTYPE;
BEGIN
  IF _action IS NULL OR _request IS NULL OR _expected IS NULL OR _expected < 0
     OR _from IS NULL OR _to IS NULL OR _to < _from OR _to-_from >= 30
     OR _to > (now() AT TIME ZONE 'Asia/Dhaka')::date
     OR _title IS NULL OR _owner IS NULL OR _due IS NULL OR _status IS NULL
     OR _note IS NULL OR _actor IS NULL OR _actor_label IS NULL THEN
     RAISE EXCEPTION 'Invalid sales audit action';
  END IF;
  PERFORM pg_advisory_xact_lock(hashtextextended(_action::text,0));
  SELECT * INTO prior FROM public.sales_audit_action_events WHERE request_id = _request;
  IF FOUND THEN
    IF ROW(prior.action_id,prior.revision,prior.window_from,prior.window_to,prior.title,
      prior.owner_label,prior.due_date,prior.status,prior.note,prior.actor_key)
       IS DISTINCT FROM ROW(_action,_expected+1,_from,_to,btrim(_title),btrim(_owner),_due,_status,btrim(_note),_actor) THEN
      RAISE EXCEPTION 'Request key already used with different action data';
    END IF;
    RETURN to_jsonb(prior);
  END IF;
  SELECT * INTO latest FROM public.sales_audit_action_events
    WHERE action_id = _action ORDER BY revision DESC LIMIT 1;
  IF coalesce(latest.revision,0) <> _expected THEN
    RAISE EXCEPTION 'Stale sales audit action revision' USING ERRCODE = '40001';
  END IF;
  IF _expected = 0 AND _status <> 'open' THEN RAISE EXCEPTION 'New action must be open'; END IF;
  IF _expected > 0 AND (latest.window_from <> _from OR latest.window_to <> _to) THEN
    RAISE EXCEPTION 'Action audit window is immutable';
  END IF;
  INSERT INTO public.sales_audit_action_events (
    action_id,revision,request_id,window_from,window_to,title,owner_label,due_date,status,note,actor_key,actor_label
  ) VALUES (_action,_expected+1,_request,_from,_to,btrim(_title),btrim(_owner),_due,_status,btrim(_note),_actor,_actor_label)
  RETURNING * INTO saved;
  RETURN to_jsonb(saved);
END; $$;

REVOKE ALL ON FUNCTION public.read_sales_audit_action_events(date,date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.append_sales_audit_action(uuid,uuid,integer,date,date,text,text,date,text,text,text,text)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.read_sales_audit_action_events(date,date) TO service_role;
GRANT EXECUTE ON FUNCTION public.append_sales_audit_action(uuid,uuid,integer,date,date,text,text,date,text,text,text,text) TO service_role;
COMMIT;
