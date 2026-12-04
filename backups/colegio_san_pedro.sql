--
-- PostgreSQL database dump
--

\restrict 2PMN4V8HIobR5eaHHryRdlHKytqkiiByS7ZSEEPbFVMkAaaemsuATI7dS0c8wvp

-- Dumped from database version 17.11
-- Dumped by pg_dump version 19.0

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: auth; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA auth;


--
-- Name: extensions; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA extensions;


--
-- Name: graphql; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql;


--
-- Name: graphql_public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql_public;


--
-- Name: pgbouncer; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA pgbouncer;


--
-- Name: realtime; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA realtime;


--
-- Name: storage; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA storage;


--
-- Name: vault; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA vault;


--
-- Name: pg_stat_statements; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;


--
-- Name: EXTENSION pg_stat_statements; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_stat_statements IS 'track planning and execution statistics of all SQL statements executed';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: supabase_vault; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS supabase_vault WITH SCHEMA vault;


--
-- Name: EXTENSION supabase_vault; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION supabase_vault IS 'Supabase Vault Extension';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: aal_level; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.aal_level AS ENUM (
    'aal1',
    'aal2',
    'aal3'
);


--
-- Name: code_challenge_method; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.code_challenge_method AS ENUM (
    's256',
    'plain'
);


--
-- Name: factor_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_status AS ENUM (
    'unverified',
    'verified'
);


--
-- Name: factor_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_type AS ENUM (
    'totp',
    'webauthn',
    'phone',
    'recovery_code'
);


--
-- Name: oauth_authorization_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_authorization_status AS ENUM (
    'pending',
    'approved',
    'denied',
    'expired'
);


--
-- Name: oauth_client_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_client_type AS ENUM (
    'public',
    'confidential'
);


--
-- Name: oauth_registration_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_registration_type AS ENUM (
    'dynamic',
    'manual'
);


--
-- Name: oauth_response_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_response_type AS ENUM (
    'code'
);


--
-- Name: one_time_token_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.one_time_token_type AS ENUM (
    'confirmation_token',
    'reauthentication_token',
    'recovery_token',
    'email_change_token_new',
    'email_change_token_current',
    'phone_change_token'
);


--
-- Name: action; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.action AS ENUM (
    'INSERT',
    'UPDATE',
    'DELETE',
    'TRUNCATE',
    'ERROR'
);


--
-- Name: equality_op; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.equality_op AS ENUM (
    'eq',
    'neq',
    'lt',
    'lte',
    'gt',
    'gte',
    'in',
    'like',
    'ilike',
    'is',
    'match',
    'imatch',
    'isdistinct'
);


--
-- Name: user_defined_filter; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.user_defined_filter AS (
	column_name text,
	op realtime.equality_op,
	value text,
	negate boolean
);


--
-- Name: wal_column; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_column AS (
	name text,
	type_name text,
	type_oid oid,
	value jsonb,
	is_pkey boolean,
	is_selectable boolean
);


--
-- Name: wal_rls; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_rls AS (
	wal jsonb,
	is_rls_enabled boolean,
	subscription_ids uuid[],
	errors text[]
);


--
-- Name: buckettype; Type: TYPE; Schema: storage; Owner: -
--

CREATE TYPE storage.buckettype AS ENUM (
    'STANDARD',
    'ANALYTICS',
    'VECTOR'
);


--
-- Name: email(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.email() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.email', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'email')
  )::text
$$;


--
-- Name: FUNCTION email(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.email() IS 'Deprecated. Use auth.jwt() -> ''email'' instead.';


--
-- Name: jwt(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.jwt() RETURNS jsonb
    LANGUAGE sql STABLE
    AS $$
  select 
    coalesce(
        nullif(current_setting('request.jwt.claim', true), ''),
        nullif(current_setting('request.jwt.claims', true), '')
    )::jsonb
$$;


--
-- Name: role(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.role() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.role', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role')
  )::text
$$;


--
-- Name: FUNCTION role(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.role() IS 'Deprecated. Use auth.jwt() -> ''role'' instead.';


--
-- Name: uid(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.uid() RETURNS uuid
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid
$$;


--
-- Name: FUNCTION uid(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.uid() IS 'Deprecated. Use auth.jwt() -> ''sub'' instead.';


--
-- Name: grant_pg_cron_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_cron_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
BEGIN
  IF EXISTS (
    SELECT
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_cron'
  )
  THEN
    grant usage on schema cron to postgres with grant option;

    alter default privileges in schema cron grant all on tables to postgres with grant option;
    alter default privileges in schema cron grant all on functions to postgres with grant option;
    alter default privileges in schema cron grant all on sequences to postgres with grant option;

    alter default privileges for user supabase_admin in schema cron grant all
        on sequences to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on tables to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on functions to postgres with grant option;

    grant all privileges on all tables in schema cron to postgres with grant option;
    revoke all on table cron.job from postgres;
    grant select on table cron.job to postgres with grant option;
    revoke trigger on cron.job_run_details from postgres;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_cron_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_cron_access() IS 'Grants access to pg_cron';


--
-- Name: grant_pg_graphql_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_graphql_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $_$
begin
    if not exists (
        select 1
        from pg_catalog.pg_event_trigger_ddl_commands() ev
        join pg_catalog.pg_extension e on ev.objid = e.oid
        where e.extname = 'pg_graphql'
    ) then
        return;
    end if;

    drop function if exists graphql_public.graphql;
    create or replace function graphql_public.graphql(
        "operationName" text default null,
        query text default null,
        variables jsonb default null,
        extensions jsonb default null
    )
        returns jsonb
        language sql
    as $$
        select graphql.resolve(
            query := query,
            variables := coalesce(variables, '{}'),
            "operationName" := "operationName",
            extensions := extensions
        );
    $$;

    -- Attach the wrapper to the extension so DROP EXTENSION cascades to it,
    -- which in turn triggers set_graphql_placeholder to reinstall the "not enabled" stub.
    alter extension pg_graphql add function graphql_public.graphql(text, text, jsonb, jsonb);

    grant usage on schema graphql to postgres, anon, authenticated, service_role;
    grant execute on function graphql.resolve to postgres, anon, authenticated, service_role;
    grant usage on schema graphql to postgres with grant option;
    grant usage on schema graphql_public to postgres with grant option;
end;
$_$;


--
-- Name: FUNCTION grant_pg_graphql_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_graphql_access() IS 'Grants access to pg_graphql';


--
-- Name: grant_pg_net_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_net_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_net'
  )
  THEN
    IF NOT EXISTS (
      SELECT 1
      FROM pg_roles
      WHERE rolname = 'supabase_functions_admin'
    )
    THEN
      CREATE USER supabase_functions_admin NOINHERIT CREATEROLE LOGIN NOREPLICATION;
    END IF;

    GRANT USAGE ON SCHEMA net TO supabase_functions_admin, postgres, anon, authenticated, service_role;

    IF EXISTS (
      SELECT FROM pg_extension
      WHERE extname = 'pg_net'
      -- all versions in use on existing projects as of 2025-02-20
      -- version 0.12.0 onwards don't need these applied
      AND extversion IN ('0.2', '0.6', '0.7', '0.7.1', '0.8.0', '0.10.0', '0.11.0')
    ) THEN
      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;

      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;

      REVOKE ALL ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;
      REVOKE ALL ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;

      GRANT EXECUTE ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
      GRANT EXECUTE ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
    END IF;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_net_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_net_access() IS 'Grants access to pg_net';


--
-- Name: pgrst_ddl_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_ddl_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
DECLARE
  cmd record;
  obj_schema text;
BEGIN
  FOR cmd IN SELECT * FROM pg_event_trigger_ddl_commands()
  LOOP
    -- triggers and rules have no schema of their own (schema_name is NULL),
    -- so use the schema of the table they belong to
    obj_schema := CASE
      WHEN cmd.object_type IN ('trigger', 'rule')
        THEN (pg_identify_object_as_address(cmd.classid, cmd.objid, cmd.objsubid)).object_names[1]
      ELSE cmd.schema_name
    END;

    IF cmd.command_tag IN (
      'CREATE SCHEMA', 'ALTER SCHEMA'
    , 'CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO', 'ALTER TABLE'
    , 'CREATE FOREIGN TABLE', 'ALTER FOREIGN TABLE'
    , 'CREATE VIEW', 'ALTER VIEW'
    , 'CREATE MATERIALIZED VIEW', 'ALTER MATERIALIZED VIEW'
    , 'CREATE FUNCTION', 'ALTER FUNCTION'
    , 'CREATE TRIGGER'
    , 'CREATE TYPE', 'ALTER TYPE'
    , 'CREATE RULE'
    , 'COMMENT'
    )
    -- don't notify in case of CREATE TEMP table or other objects created on pg_temp
    -- also exclude any objects inside Supabase schemas
    AND COALESCE(obj_schema, '') NOT IN ('pg_temp', 'auth', 'realtime', '_realtime', 'storage')
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: pgrst_drop_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_drop_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
DECLARE
  obj record;
  obj_schema text;
BEGIN
  FOR obj IN SELECT * FROM pg_event_trigger_dropped_objects()
  LOOP
    -- triggers and rules have no schema of their own (schema_name is NULL),
    -- so use the schema of the table they belonged to
    obj_schema := CASE
      WHEN obj.object_type IN ('trigger', 'rule') THEN obj.address_names[1]
      ELSE obj.schema_name
    END;

    IF obj.object_type IN (
      'schema'
    , 'table'
    , 'foreign table'
    , 'view'
    , 'materialized view'
    , 'function'
    , 'trigger'
    , 'type'
    , 'rule'
    )
    AND obj.is_temporary IS false -- no pg_temp objects
    -- also exclude any objects inside Supabase schemas
    AND COALESCE(obj_schema, '') NOT IN ('pg_temp', 'auth', 'realtime', '_realtime', 'storage')
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: set_graphql_placeholder(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.set_graphql_placeholder() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $_$
    DECLARE
    graphql_is_dropped bool;
    BEGIN
    graphql_is_dropped = (
        SELECT ev.schema_name = 'graphql_public'
        FROM pg_event_trigger_dropped_objects() AS ev
        WHERE ev.schema_name = 'graphql_public'
    );

    IF graphql_is_dropped
    THEN
        create or replace function graphql_public.graphql(
            "operationName" text default null,
            query text default null,
            variables jsonb default null,
            extensions jsonb default null
        )
            returns jsonb
            language plpgsql
            set search_path to ''
        as $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;
    END IF;

    END;
$_$;


--
-- Name: FUNCTION set_graphql_placeholder(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.set_graphql_placeholder() IS 'Reintroduces placeholder function for graphql_public.graphql';


--
-- Name: graphql(text, text, jsonb, jsonb); Type: FUNCTION; Schema: graphql_public; Owner: -
--

CREATE FUNCTION graphql_public.graphql("operationName" text DEFAULT NULL::text, query text DEFAULT NULL::text, variables jsonb DEFAULT NULL::jsonb, extensions jsonb DEFAULT NULL::jsonb) RETURNS jsonb
    LANGUAGE plpgsql
    AS $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;


--
-- Name: get_auth(text); Type: FUNCTION; Schema: pgbouncer; Owner: -
--

CREATE FUNCTION pgbouncer.get_auth(p_usename text) RETURNS TABLE(username text, password text)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $_$
  BEGIN
      RAISE DEBUG 'PgBouncer auth request: %', p_usename;

      RETURN QUERY
      SELECT
          rolname::text,
          CASE WHEN rolvaliduntil < now()
              THEN null
              ELSE rolpassword::text
          END
      FROM pg_authid
      WHERE rolname=$1 and rolcanlogin;
  END;
  $_$;


--
-- Name: fn_auditar_matricula(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_auditar_matricula() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF (OLD.estado IS DISTINCT FROM NEW.estado) OR (OLD.id_curso IS DISTINCT FROM NEW.id_curso) THEN
        INSERT INTO public.auditoria_matricula (
            id_matricula,
            estado_anterior,
            estado_nuevo,
            id_curso_anterior,
            id_curso_nuevo
        )
        VALUES (
            NEW.id,
            OLD.estado,
            NEW.estado,
            OLD.id_curso,
            NEW.id_curso
        );
    END IF;

    RETURN NULL;
END;
$$;


--
-- Name: fn_auditar_nota(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_auditar_nota() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO public.auditoria_nota (
            operacion,
            id_nota,
            id_matricula,
            id_asignacion_docente,
            trimestre,
            puntaje_anterior,
            puntaje_nuevo
        )
        VALUES (
            TG_OP,
            NEW.id,
            NEW.id_matricula,
            NEW.id_asignacion_docente,
            NEW.trimestre,
            NULL,
            NEW.puntaje
        );
        RETURN NULL;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO public.auditoria_nota (
            operacion,
            id_nota,
            id_matricula,
            id_asignacion_docente,
            trimestre,
            puntaje_anterior,
            puntaje_nuevo
        )
        VALUES (
            TG_OP,
            NEW.id,
            NEW.id_matricula,
            NEW.id_asignacion_docente,
            NEW.trimestre,
            OLD.puntaje,
            NEW.puntaje
        );
        RETURN NULL;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO public.auditoria_nota (
            operacion,
            id_nota,
            id_matricula,
            id_asignacion_docente,
            trimestre,
            puntaje_anterior,
            puntaje_nuevo
        )
        VALUES (
            TG_OP,
            OLD.id,
            OLD.id_matricula,
            OLD.id_asignacion_docente,
            OLD.trimestre,
            OLD.puntaje,
            NULL
        );
        RETURN NULL;
    END IF;

    RETURN NULL;
END;
$$;


--
-- Name: fn_auditar_pago(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_auditar_pago() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO public.auditoria_pago (
            operacion,
            id_pago,
            id_matricula,
            fecha_pago,
            monto,
            concepto
        )
        VALUES (
            TG_OP,
            NEW.id,
            NEW.id_matricula,
            NEW.fecha_pago,
            NEW.monto,
            NEW.concepto
        );
        RETURN NULL;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO public.auditoria_pago (
            operacion,
            id_pago,
            id_matricula,
            fecha_pago,
            monto,
            concepto
        )
        VALUES (
            TG_OP,
            OLD.id,
            OLD.id_matricula,
            OLD.fecha_pago,
            OLD.monto,
            OLD.concepto
        );
        RETURN NULL;
    END IF;

    RETURN NULL;
END;
$$;


--
-- Name: rls_auto_enable(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.rls_auto_enable() RETURNS event_trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$$;


--
-- Name: apply_rls(jsonb, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.apply_rls(wal jsonb, max_record_bytes integer DEFAULT (1024 * 1024)) RETURNS SETOF realtime.wal_rls
    LANGUAGE plpgsql
    AS $$
declare
    -- Regclass of the table e.g. public.notes
    entity_ regclass = (quote_ident(wal ->> 'schema') || '.' || quote_ident(wal ->> 'table'))::regclass;

    -- I, U, D, T: insert, update ...
    action realtime.action = (
        case wal ->> 'action'
            when 'I' then 'INSERT'
            when 'U' then 'UPDATE'
            when 'D' then 'DELETE'
            else 'ERROR'
        end
    );

    -- Is row level security enabled for the table
    is_rls_enabled bool = relrowsecurity from pg_class where oid = entity_;

    subscriptions realtime.subscription[] = array_agg(subs)
        from
            realtime.subscription subs
        where
            subs.entity = entity_
            -- Filter by action early - only get subscriptions interested in this action
            -- action_filter column can be: '*' (all), 'INSERT', 'UPDATE', or 'DELETE'
            and (subs.action_filter = '*' or subs.action_filter = action::text);

    -- Subscription vars
    working_role regrole;
    working_selected_columns text[];
    claimed_role regrole;
    claims jsonb;

    subscription_id uuid;
    subscription_has_access bool;
    visible_to_subscription_ids uuid[] = '{}';

    -- structured info for wal's columns
    columns realtime.wal_column[];
    -- previous identity values for update/delete
    old_columns realtime.wal_column[];

    -- the same values as wal2json sent them, which is what filters compare against
    raw_columns realtime.wal_column[] =
        array_agg((x->>'name', x->>'type', x->>'typeoid', x->'value', null, null)::realtime.wal_column)
        from jsonb_array_elements(wal -> 'columns') x;
    raw_old_columns realtime.wal_column[] =
        array_agg((x->>'name', x->>'type', x->>'typeoid', x->'value', null, null)::realtime.wal_column)
        from jsonb_array_elements(wal -> 'identity') x;

    error_record_exceeds_max_size boolean = octet_length(wal::text) > max_record_bytes;

    -- Primary jsonb output for record
    output jsonb;

    -- Loop record for iterating unique roles (outer loop)
    role_record record;
    -- Loop record for iterating unique selected_columns within a role (inner loop)
    cols_record record;
    -- Subscription ids visible at the role level (before fanning out by selected_columns)
    visible_role_sub_ids uuid[] = '{}';

begin
    perform set_config('role', null, true);

    columns =
        array_agg(
            (
                x->>'name',
                x->>'type',
                x->>'typeoid',
                realtime.cast(
                    (x->'value') #>> '{}',
                    coalesce(
                        (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                        (x->>'type')::regtype
                    )
                ),
                (pks ->> 'name') is not null,
                true
            )::realtime.wal_column
        )
        from
            jsonb_array_elements(wal -> 'columns') x
            left join jsonb_array_elements(wal -> 'pk') pks
                on (x ->> 'name') = (pks ->> 'name');

    old_columns =
        array_agg(
            (
                x->>'name',
                x->>'type',
                x->>'typeoid',
                realtime.cast(
                    (x->'value') #>> '{}',
                    coalesce(
                        (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                        (x->>'type')::regtype
                    )
                ),
                (pks ->> 'name') is not null,
                true
            )::realtime.wal_column
        )
        from
            jsonb_array_elements(wal -> 'identity') x
            left join jsonb_array_elements(wal -> 'pk') pks
                on (x ->> 'name') = (pks ->> 'name');

    for role_record in
        select claims_role
        from (select distinct claims_role from unnest(subscriptions)) t
        order by claims_role::text
    loop
        working_role := role_record.claims_role;

        -- Update `is_selectable` for columns and old_columns (once per role)
        columns =
            array_agg(
                (
                    c.name,
                    c.type_name,
                    c.type_oid,
                    c.value,
                    c.is_pkey,
                    pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                )::realtime.wal_column
            )
            from
                unnest(columns) c;

        old_columns =
                array_agg(
                    (
                        c.name,
                        c.type_name,
                        c.type_oid,
                        c.value,
                        c.is_pkey,
                        pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                    )::realtime.wal_column
                )
                from
                    unnest(old_columns) c;

        if action <> 'DELETE' and count(1) = 0 from unnest(columns) c where c.is_pkey then
            -- Fan out 400 error per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;
                return next (
                    jsonb_build_object(
                        'schema', wal ->> 'schema',
                        'table', wal ->> 'table',
                        'type', action
                    ),
                    is_rls_enabled,
                    (select array_agg(s.subscription_id) from unnest(subscriptions) as s where s.claims_role = working_role and (s.selected_columns is not distinct from working_selected_columns)),
                    array['Error 400: Bad Request, no primary key']
                )::realtime.wal_rls;
            end loop;

        -- The claims role does not have SELECT permission to the primary key of entity
        elsif action <> 'DELETE' and sum(c.is_selectable::int) <> count(1) from unnest(columns) c where c.is_pkey then
            -- Fan out 401 error per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;
                return next (
                    jsonb_build_object(
                        'schema', wal ->> 'schema',
                        'table', wal ->> 'table',
                        'type', action
                    ),
                    is_rls_enabled,
                    (select array_agg(s.subscription_id) from unnest(subscriptions) as s where s.claims_role = working_role and (s.selected_columns is not distinct from working_selected_columns)),
                    array['Error 401: Unauthorized']
                )::realtime.wal_rls;
            end loop;

        else
            -- Create the prepared statement (once per role)
            if is_rls_enabled and action <> 'DELETE' then
                if (select 1 from pg_prepared_statements where name = 'walrus_rls_stmt' limit 1) > 0 then
                    deallocate walrus_rls_stmt;
                end if;
                execute realtime.build_prepared_statement_sql('walrus_rls_stmt', entity_, columns);
            end if;

            -- Collect all visible subscription IDs for this role (filter check + RLS check)
            visible_role_sub_ids = '{}';

            for subscription_id, claims in (
                    select
                        subs.subscription_id,
                        subs.claims
                    from
                        unnest(subscriptions) subs
                    where
                        subs.entity = entity_
                        and subs.claims_role = working_role
                        and (
                            realtime.is_visible_through_filters(raw_columns, subs.filters)
                            or (
                              action = 'DELETE'
                              and realtime.is_visible_through_filters(raw_old_columns, subs.filters)
                            )
                        )
            ) loop

                if not is_rls_enabled or action = 'DELETE' then
                    visible_role_sub_ids = visible_role_sub_ids || subscription_id;
                else
                    -- Check if RLS allows the role to see the record
                    perform
                        -- Trim leading and trailing quotes from working_role because set_config
                        -- doesn't recognize the role as valid if they are included
                        set_config('role', trim(both '"' from working_role::text), true),
                        set_config('request.jwt.claims', claims::text, true);

                    execute 'execute walrus_rls_stmt' into subscription_has_access;

                    -- Reset the role on every FOR..LOOP batch execution.
                    -- The first batch of 10 rows is pre-fetched using the current connection role (PG internal behaviour)
                    -- then we have to reset it again otherwise it would use the role defined in the `set_config` above
                    -- to fetch the remaining rows when rows>10, which could be a user-defined role that lacks execution grants.
                    -- The flow is:
                    --   1. run batch with conn role
                    --   2. set_config working_role
                    --   3. execute walrus
                    --   4. reset role (revert)
                    --   5. repeat
                    perform set_config('role', null, true);

                    if subscription_has_access then
                        visible_role_sub_ids = visible_role_sub_ids || subscription_id;
                    end if;
                end if;
            end loop;

            perform set_config('role', null, true);

            -- Inner loop: per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;

                output = jsonb_build_object(
                    'schema', wal ->> 'schema',
                    'table', wal ->> 'table',
                    'type', action,
                    'commit_timestamp', to_char(
                        ((wal ->> 'timestamp')::timestamptz at time zone 'utc'),
                        'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'
                    ),
                    'columns', (
                        select
                            jsonb_agg(
                                jsonb_build_object(
                                    'name', pa.attname,
                                    'type', pt.typname
                                )
                                order by pa.attnum asc
                            )
                        from
                            pg_attribute pa
                            join pg_type pt
                                on pa.atttypid = pt.oid
                            left join (
                                select unnest(conkey) as pkey_attnum
                                from pg_constraint
                                where conrelid = entity_ and contype = 'p'
                            ) pk on pk.pkey_attnum = pa.attnum
                        where
                            attrelid = entity_
                            and attnum > 0
                            and pg_catalog.has_column_privilege(working_role, entity_, pa.attname, 'SELECT')
                            and (working_selected_columns is null or pa.attname = any(working_selected_columns) or pk.pkey_attnum is not null)
                    )
                )
                -- Add "record" key for insert and update
                || case
                    when action in ('INSERT', 'UPDATE') then
                        jsonb_build_object(
                            'record',
                            (
                                select
                                    jsonb_object_agg(
                                        -- if unchanged toast, get column name and value from old record
                                        coalesce((c).name, (oc).name),
                                        case
                                            when (c).name is null then (oc).value
                                            else (c).value
                                        end
                                    )
                                from
                                    unnest(columns) c
                                    full outer join unnest(old_columns) oc
                                        on (c).name = (oc).name
                                where
                                    coalesce((c).is_selectable, (oc).is_selectable)
                                    and (working_selected_columns is null or coalesce((c).name, (oc).name) = any(working_selected_columns) or coalesce((c).is_pkey, (oc).is_pkey))
                                    and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                            )
                        )
                    else '{}'::jsonb
                end
                -- Add "old_record" key for update and delete
                || case
                    when action = 'UPDATE' then
                        jsonb_build_object(
                                'old_record',
                                (
                                    select jsonb_object_agg((c).name, (c).value)
                                    from unnest(old_columns) c
                                    where
                                        (c).is_selectable
                                        and (working_selected_columns is null or (c).name = any(working_selected_columns) or (c).is_pkey)
                                        and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                                )
                            )
                    when action = 'DELETE' then
                        jsonb_build_object(
                            'old_record',
                            (
                                select jsonb_object_agg((c).name, (c).value)
                                from unnest(old_columns) c
                                where
                                    (c).is_selectable
                                    and (working_selected_columns is null or (c).name = any(working_selected_columns) or (c).is_pkey)
                                    and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                                    and ( not is_rls_enabled or (c).is_pkey ) -- if RLS enabled, we can't secure deletes so filter to pkey
                            )
                        )
                    else '{}'::jsonb
                end;

                -- Filter visible_role_sub_ids to those matching the current selected_columns group
                visible_to_subscription_ids = coalesce(
                    (
                        select array_agg(s.subscription_id)
                        from unnest(subscriptions) s
                        where s.claims_role = working_role
                          and (s.selected_columns is not distinct from working_selected_columns)
                          and s.subscription_id = any(visible_role_sub_ids)
                    ),
                    '{}'::uuid[]
                );

                return next (
                    output,
                    is_rls_enabled,
                    visible_to_subscription_ids,
                    case
                        when error_record_exceeds_max_size then array['Error 413: Payload Too Large']
                        else '{}'
                    end
                )::realtime.wal_rls;
            end loop;

        end if;
    end loop;

    perform set_config('role', null, true);
end;
$$;


--
-- Name: authorize(text, text, text, text, text, text[], text[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.authorize(role_name text, topic_name text, claims text, sub text, headers text, read_extensions text[], write_extensions text[], OUT read_allowed boolean[], OUT write_allowed boolean[]) RETURNS record
    LANGUAGE plpgsql
    AS $$
declare
  probe_ids uuid[];
  probe_inserted_at timestamp := now() at time zone 'utc';
  visible_ids uuid[];
  ext text;
  allowed boolean;
begin
  -- The probe inserts are rolled back, but they still give the transaction an xid, so it ends
  -- in a commit. Nothing durable was written, so skip waiting on the WAL flush and sync standbys.
  -- Set outside the block below, whose rollback would undo it.
  perform set_config('synchronous_commit', 'off', true);

  -- The RAISE at the end of this block rolls back everything in it.
  begin
    probe_ids := array(select gen_random_uuid() from unnest(read_extensions));

    insert into realtime.messages (id, topic, extension, inserted_at, updated_at)
    select p.id, topic_name, p.extension, probe_inserted_at, probe_inserted_at
    from unnest(probe_ids, read_extensions) as p(id, extension);

    perform set_config('role', role_name, true),
            set_config('realtime.topic', topic_name, true),
            set_config('request.jwt.claims', claims, true),
            set_config('request.jwt.claim.sub', sub, true),
            set_config('request.jwt.claim.role', role_name, true),
            set_config('request.headers', headers, true);

    -- One lookup for every probe, by the full primary key. Skipped without probes, so the
    -- SELECT policies are not planned for a write.
    if cardinality(probe_ids) > 0 then
      visible_ids := array(
        select m.id
        from realtime.messages m
        where m.inserted_at = probe_inserted_at
          and m.id = any(probe_ids));
    end if;

    read_allowed := array(
      select p.id = any(visible_ids)
      from unnest(probe_ids) with ordinality as p(id, n)
      order by p.n);

    write_allowed := '{}';

    foreach ext in array write_extensions loop
      begin
        insert into realtime.messages (topic, extension, inserted_at, updated_at)
        values (topic_name, ext, now() at time zone 'utc', now() at time zone 'utc');

        allowed := true;
      exception when insufficient_privilege then
        allowed := false;
      end;

      write_allowed := write_allowed || allowed;
    end loop;

    raise sqlstate 'RTA01';
  exception when sqlstate 'RTA01' then
    null;
  end;
end;
$$;


--
-- Name: broadcast_changes(text, text, text, text, text, record, record, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.broadcast_changes(topic_name text, event_name text, operation text, table_name text, table_schema text, new record, old record, level text DEFAULT 'ROW'::text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    -- Declare a variable to hold the JSONB representation of the row
    row_data jsonb := '{}'::jsonb;
BEGIN
    IF level = 'STATEMENT' THEN
        RAISE EXCEPTION 'function can only be triggered for each row, not for each statement';
    END IF;
    -- Check the operation type and handle accordingly
    IF operation = 'INSERT' OR operation = 'UPDATE' OR operation = 'DELETE' THEN
        row_data := jsonb_build_object('old_record', OLD, 'record', NEW, 'operation', operation, 'table', table_name, 'schema', table_schema);
        PERFORM realtime.send (row_data, event_name, topic_name);
    ELSE
        RAISE EXCEPTION 'Unexpected operation type: %', operation;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Failed to process the row: %', SQLERRM;
END;

$$;


--
-- Name: build_prepared_statement_sql(text, regclass, realtime.wal_column[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.build_prepared_statement_sql(prepared_statement_name text, entity regclass, columns realtime.wal_column[]) RETURNS text
    LANGUAGE sql
    AS $$
      /*
      Builds a sql string that, if executed, creates a prepared statement to
      tests retrive a row from *entity* by its primary key columns.
      Example
          select realtime.build_prepared_statement_sql('public.notes', '{"id"}'::text[], '{"bigint"}'::text[])
      */
          select
      'prepare ' || prepared_statement_name || ' as
          select
              exists(
                  select
                      1
                  from
                      ' || entity || '
                  where
                      ' || string_agg(quote_ident(pkc.name) || '=' || quote_nullable(pkc.value #>> '{}') , ' and ') || '
              )'
          from
              unnest(columns) pkc
          where
              pkc.is_pkey
          group by
              entity
      $$;


--
-- Name: cast(text, regtype); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime."cast"(val text, type_ regtype) RETURNS jsonb
    LANGUAGE plpgsql IMMUTABLE
    AS $$
declare
  res jsonb;
begin
  if type_::text = 'bytea' then
    return to_jsonb(val);
  end if;
  execute format('select to_jsonb(%L::'|| type_::text || ')', val) into res;
  return res;
end
$$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text) RETURNS boolean
    LANGUAGE plpgsql IMMUTABLE
    AS $$
/*
Casts *val_1* and *val_2* as type *type_* and check the *op* condition for truthiness
*/
declare
    op_symbol text = (
        case
            when op = 'eq' then '='
            when op = 'neq' then '!='
            when op = 'lt' then '<'
            when op = 'lte' then '<='
            when op = 'gt' then '>'
            when op = 'gte' then '>='
            when op = 'in' then '= any'
            else 'UNKNOWN OP'
        end
    );
    res boolean;
begin
    execute format(
        'select %L::'|| type_::text || ' ' || op_symbol
        || ' ( %L::'
        || (
            case
                when op = 'in' then type_::text || '[]'
                else type_::text end
        )
        || ')', val_1, val_2) into res;
    return res;
end;
$$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text, negate boolean) RETURNS boolean
    LANGUAGE plpgsql STABLE
    AS $$
declare
    op_symbol text;
    res boolean;
begin
    -- IS DISTINCT FROM / IS NOT DISTINCT FROM: infix, both sides typed literals
    if op = 'isdistinct' then
        execute format(
            'select %L::%s %s %L::%s',
            val_1,
            type_::text,
            case when negate then 'IS NOT DISTINCT FROM' else 'IS DISTINCT FROM' end,
            val_2,
            type_::text
        ) into res;
        return res;
    end if;

    -- IS requires a keyword RHS (NULL, TRUE, FALSE, UNKNOWN), not a typed literal
    if op = 'is' then
        if val_2 not in ('null', 'true', 'false', 'unknown') then
            raise exception 'invalid value for is filter: must be null, true, false, or unknown';
        end if;
        execute format(
            'select %L::%s %s %s',
            val_1,
            type_::text,
            case when negate then 'IS NOT' else 'IS' end,
            upper(val_2)
        ) into res;
        return res;
    end if;

    op_symbol = case
        when op = 'eq'    then '='
        when op = 'neq'   then '!='
        when op = 'lt'    then '<'
        when op = 'lte'   then '<='
        when op = 'gt'    then '>'
        when op = 'gte'   then '>='
        when op = 'in'    then '= any'
        when op = 'like'   then 'LIKE'
        when op = 'ilike'  then 'ILIKE'
        when op = 'match'  then '~'
        when op = 'imatch' then '~*'
        else null
    end;

    if op_symbol is null then
        raise exception 'unsupported equality operator: %', op::text;
    end if;

    execute format(
        'select %L::%s %s (%L::%s)',
        val_1,
        type_::text,
        op_symbol,
        val_2,
        case when op = 'in' then type_::text || '[]' else type_::text end
    ) into res;

    return case when negate then not res else res end;
end;
$$;


--
-- Name: filters_hash(realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.filters_hash(filters realtime.user_defined_filter[]) RETURNS bytea
    LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
    AS $$
  select pg_catalog.int8send(pg_catalog.hash_array_extended(filters, 0))
      || pg_catalog.int8send(pg_catalog.hash_array_extended(filters, 1))
$$;


--
-- Name: is_visible_through_filters(realtime.wal_column[], realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.is_visible_through_filters(columns realtime.wal_column[], filters realtime.user_defined_filter[]) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
    select
        filters is null
        or array_length(filters, 1) is null
        or coalesce(
            count(col.name) = count(1)
            and sum(
                realtime.check_equality_op(
                    op:=f.op,
                    type_:=coalesce(col.type_oid::regtype, col.type_name::regtype),
                    val_1:=col.value #>> '{}',
                    val_2:=f.value,
                    negate:=coalesce(f.negate, false)
                )::int
            ) filter (where col.name is not null) = count(col.name),
            false
        )
    from
        unnest(filters) f
        left join unnest(columns) col
            on f.column_name = col.name;
$$;


--
-- Name: list_changes(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS TABLE(wal jsonb, is_rls_enabled boolean, subscription_ids uuid[], errors text[], slot_changes_count bigint)
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
  WITH pub AS (
    SELECT
      concat_ws(
        ',',
        CASE WHEN bool_or(pubinsert) THEN 'insert' ELSE NULL END,
        CASE WHEN bool_or(pubupdate) THEN 'update' ELSE NULL END,
        CASE WHEN bool_or(pubdelete) THEN 'delete' ELSE NULL END
      ) AS w2j_actions,
      coalesce(
        string_agg(
          realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
          ','
        ) filter (WHERE ppt.tablename IS NOT NULL),
        ''
      ) AS w2j_add_tables
    FROM pg_publication pp
    LEFT JOIN pg_publication_tables ppt ON pp.pubname = ppt.pubname
    WHERE pp.pubname = publication
    GROUP BY pp.pubname
    LIMIT 1
  ),
  -- MATERIALIZED ensures pg_logical_slot_get_changes is called exactly once
  w2j AS MATERIALIZED (
    SELECT x.*, pub.w2j_add_tables
    FROM pub,
         pg_logical_slot_get_changes(
           slot_name, null, max_changes,
           'include-pk', 'true',
           'include-transaction', 'false',
           'include-timestamp', 'true',
           'include-type-oids', 'true',
           'format-version', '2',
           'actions', pub.w2j_actions,
           'add-tables', pub.w2j_add_tables
         ) x
  ),
  slot_count AS (
    SELECT count(*)::bigint AS cnt
    FROM w2j
    WHERE w2j.w2j_add_tables <> ''
  ),
  rls_filtered AS (
    SELECT xyz.wal, xyz.is_rls_enabled, xyz.subscription_ids, xyz.errors
    FROM w2j,
         realtime.apply_rls(
           wal := w2j.data::jsonb,
           max_record_bytes := max_record_bytes
         ) xyz(wal, is_rls_enabled, subscription_ids, errors)
    WHERE w2j.w2j_add_tables <> ''
      AND xyz.subscription_ids[1] IS NOT NULL
  )
  SELECT rf.wal, rf.is_rls_enabled, rf.subscription_ids, rf.errors, sc.cnt
  FROM rls_filtered rf, slot_count sc

  UNION ALL

  SELECT null, null, null, null, sc.cnt
  FROM slot_count sc
  WHERE NOT EXISTS (SELECT 1 FROM rls_filtered)
$$;


--
-- Name: list_changes_sync(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes_sync(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS TABLE(wal jsonb, is_rls_enabled boolean, subscription_ids uuid[], errors text[], slot_changes_count bigint)
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
  WITH pub AS (
    SELECT
      concat_ws(
        ',',
        CASE WHEN bool_or(pubinsert) THEN 'insert' ELSE NULL END,
        CASE WHEN bool_or(pubupdate) THEN 'update' ELSE NULL END,
        CASE WHEN bool_or(pubdelete) THEN 'delete' ELSE NULL END
      ) AS w2j_actions,
      coalesce(
        string_agg(
          realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
          ','
        ) filter (WHERE ppt.tablename IS NOT NULL),
        ''
      ) AS w2j_add_tables
    FROM pg_publication pp
    LEFT JOIN pg_publication_tables ppt ON pp.pubname = ppt.pubname
    WHERE pp.pubname = publication
    GROUP BY pp.pubname
    LIMIT 1
  ),
  -- MATERIALIZED ensures the slot is read exactly once.
  consumed AS MATERIALIZED (
    SELECT x.*, pub.w2j_add_tables
    FROM pub,
         realtime.settled_changes(
           slot_name, max_changes,
           'include-pk', 'true',
           'include-transaction', 'false',
           'include-timestamp', 'true',
           'include-type-oids', 'true',
           'format-version', '2',
           'actions', pub.w2j_actions,
           'add-tables', pub.w2j_add_tables
         ) x
  ),
  slot_count AS (
    SELECT count(*)::bigint AS cnt
    FROM consumed
    WHERE consumed.w2j_add_tables <> ''
  ),
  rls_filtered AS (
    SELECT xyz.wal, xyz.is_rls_enabled, xyz.subscription_ids, xyz.errors
    FROM consumed,
         realtime.apply_rls(
           wal := consumed.data::jsonb,
           max_record_bytes := max_record_bytes
         ) xyz(wal, is_rls_enabled, subscription_ids, errors)
    WHERE consumed.w2j_add_tables <> ''
      AND xyz.subscription_ids[1] IS NOT NULL
  )
  SELECT rf.wal, rf.is_rls_enabled, rf.subscription_ids, rf.errors, sc.cnt
  FROM rls_filtered rf, slot_count sc

  UNION ALL

  SELECT null, null, null, null, sc.cnt
  FROM slot_count sc
  WHERE NOT EXISTS (SELECT 1 FROM rls_filtered)
$$;


--
-- Name: quote_wal2json(regclass); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.quote_wal2json(entity regclass) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
  SELECT
    realtime.wal2json_escape_identifier(nsp.nspname::text)
    || '.'
    || realtime.wal2json_escape_identifier(pc.relname::text)
  FROM pg_class pc
  JOIN pg_namespace nsp ON pc.relnamespace = nsp.oid
  WHERE pc.oid = entity
$$;


--
-- Name: send(jsonb, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send(payload jsonb, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  generated_id uuid;
  final_payload jsonb;
BEGIN
  BEGIN
    generated_id := gen_random_uuid();

    -- Add the generated UUID as 'id' to object payloads that don't have one
    IF jsonb_typeof(payload) <> 'object' OR payload ? 'id' THEN
      final_payload := payload;
    ELSE
      final_payload := jsonb_set(payload, '{id}', to_jsonb(generated_id));
    END IF;

    -- Set the topic configuration
    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    INSERT INTO realtime.messages (id, payload, event, topic, private, extension)
    VALUES (generated_id, final_payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE WARNING 'WarnSendingBroadcastMessage: %', SQLERRM;
  END;
END;
$$;


--
-- Name: send_binary(bytea, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send_binary(payload bytea, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  generated_id uuid;
BEGIN
  BEGIN
    generated_id := gen_random_uuid();

    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    INSERT INTO realtime.messages (id, binary_payload, event, topic, private, extension)
    VALUES (generated_id, payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE WARNING 'WarnSendingBroadcastMessage: %', SQLERRM;
  END;
END;
$$;


--
-- Name: settled_changes(name, integer, text[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.settled_changes(slot_name name, max_changes integer, VARIADIC opts text[]) RETURNS TABLE(lsn pg_lsn, xid xid, data text)
    LANGUAGE plpgsql
    AS $$
declare
  upto pg_lsn;
  total bigint;
  xids xid[];
  starts bigint[];
  snapshot pg_snapshot;
  running_xids xid[];
  xmax_age int;
  cut bigint;
begin
  -- Each statement in a volatile function takes its own snapshot, which is what lets the
  -- check below see a writer that was still in flight when the peek ran. Under REPEATABLE
  -- READ the snapshot never advances, so a deferred change would never be released.
  if current_setting('transaction_isolation') <> 'read committed' then
    raise exception 'realtime.settled_changes requires READ COMMITTED';
  end if;

  -- The peek and the read below cover the same WAL, so the read cannot reach a commit the
  -- check never saw.
  upto := pg_current_wal_flush_lsn();

  -- One entry per transaction, in commit order: its xid and the position of its first
  -- change. The peek uses the caller's own options, so max_changes counts exactly what the
  -- read counts. A non-transactional logical message is emitted as soon as it is decoded,
  -- tagged with the xid of whatever transaction wrote it, so it does not mark where that
  -- transaction starts.
  select coalesce(sum(g.n), 0),
         array_agg(g.x order by g.first) filter (where g.first is not null),
         array_agg(g.first order by g.first) filter (where g.first is not null)
    into total, xids, starts
    from (
      select p.xid as x, count(*) as n,
             min(p.ord) filter (where not case
               when starts_with(p.data, '{"action":"M"') then (p.data::jsonb->>'transactional')::boolean is false
               else false
             end) as first
      from pg_logical_slot_peek_changes(slot_name, upto, max_changes, variadic opts)
           with ordinality as p(lsn, xid, data, ord)
      group by p.xid
    ) g;

  -- Nothing for the caller, but the slot still has to move past what the peek covered.
  if total = 0 then
    perform pg_replication_slot_advance(slot_name, upto);
    return;
  end if;

  if xids is not null then
    -- Taken after the peek is materialized, so a writer that was still in flight during
    -- decoding is guaranteed to show up here.
    snapshot := pg_current_snapshot();

    -- A commit record reaches the WAL before the writer leaves the proc array, so a change
    -- can be decoded while its row is invisible. apply_rls would resolve a policy against a
    -- row it cannot see and authorize it for nobody, while the read consumed it regardless.
    --
    -- xip lists transactions running when the snapshot was taken. It does not cover a writer
    -- whose xid sits at or beyond xmax, which never appears there, so the horizon is checked
    -- too. age() counts backwards from the current xid and so compares correctly across
    -- wraparound.
    select coalesce(array_agg(running.x::xid), array[]::xid[])
      into running_xids
      from pg_snapshot_xip(snapshot) running(x);
    xmax_age := age(pg_snapshot_xmax(snapshot)::xid);

    select min(u.s) into cut
      from unnest(xids, starts) as u(x, s)
      where u.x = any(running_xids) or age(u.x) <= xmax_age;
  end if;

  -- The read stops right after the commit that brings its count to upto_nchanges, so the
  -- count of changes in front of the first unsettled transaction stops it just before that
  -- transaction.
  if cut is null then
    return query
      select p.* from pg_logical_slot_get_changes(slot_name, upto, max_changes, variadic opts) p;
  elsif cut > 1 then
    return query
      select p.* from pg_logical_slot_get_changes(slot_name, upto, (cut - 1)::int, variadic opts) p;
  end if;
end;
$$;


--
-- Name: subscription_check_filters(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.subscription_check_filters() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
declare
    col_names text[] = coalesce(
            array_agg(a.attname order by a.attnum),
            '{}'::text[]
        )
        from
            pg_catalog.pg_attribute a
        where
            a.attrelid = new.entity
            and a.attnum > 0
            and not a.attisdropped
            and pg_catalog.has_column_privilege(
                (new.claims ->> 'role'),
                a.attrelid,
                a.attnum,
                'SELECT'
            );
    filter realtime.user_defined_filter;
    col_type regtype;
    in_val jsonb;
    selected_col text;
begin
    for filter in select * from unnest(new.filters) loop
        if not filter.column_name = any(col_names) then
            raise exception 'invalid column for filter %', filter.column_name;
        end if;

        col_type = (
            select atttypid::regtype
            from pg_catalog.pg_attribute
            where attrelid = new.entity
                  and attname = filter.column_name
        );
        if col_type is null then
            raise exception 'failed to lookup type for column %', filter.column_name;
        end if;

        if filter.op = 'in'::realtime.equality_op then
            in_val = realtime.cast(filter.value, (col_type::text || '[]')::regtype);
            if coalesce(jsonb_array_length(in_val), 0) > 100 then
                raise exception 'too many values for `in` filter. Maximum 100';
            end if;
        elsif filter.op = 'is'::realtime.equality_op then
            -- `is` requires a keyword RHS rather than a typed literal
            if filter.value not in ('null', 'true', 'false', 'unknown') then
                raise exception 'invalid value for is filter: must be null, true, false, or unknown';
            end if;
            -- IS NULL works for any type, but IS TRUE/FALSE/UNKNOWN require a boolean
            -- operand. Reject the non-null keywords on non-boolean columns here so they
            -- don't abort apply_rls at WAL time.
            if filter.value <> 'null' and col_type <> 'boolean'::regtype then
                raise exception 'is % filter requires a boolean column, got %', filter.value, col_type::text;
            end if;
        elsif filter.op in ('like'::realtime.equality_op, 'ilike'::realtime.equality_op) then
            -- like/ilike apply the text pattern operator (~~); reject column types that
            -- have no such operator instead of failing at WAL time
            if not exists (
                select 1 from pg_catalog.pg_operator
                where oprname = '~~' and oprleft = col_type
            ) then
                raise exception 'operator % requires a text-compatible column type, got %', filter.op::text, col_type::text;
            end if;
        elsif filter.op in ('match'::realtime.equality_op, 'imatch'::realtime.equality_op) then
            -- match/imatch apply the regex operators ~ / ~*; reject column types that have
            -- no such operator (e.g. integer) instead of failing at WAL time, mirroring the
            -- like/ilike guard above.
            if not exists (
                select 1 from pg_catalog.pg_operator
                where oprname = case when filter.op = 'imatch'::realtime.equality_op then '~*' else '~' end
                  and oprleft = col_type
                  and oprright = col_type
                  and oprresult = 'boolean'::regtype
            ) then
                raise exception 'operator % requires a text-compatible column type, got %', filter.op::text, col_type::text;
            end if;
            -- validate the regex eagerly so a bad pattern is rejected here, not inside
            -- apply_rls where it would abort the WAL stream for the entity
            begin
                perform '' ~ filter.value;
            exception when others then
                raise exception 'invalid regular expression for % filter: %', filter.op::text, sqlerrm;
            end;
        else
            -- eq/neq/lt/lte/gt/gte: value must be coercable to the type
            perform realtime.cast(filter.value, col_type);
        end if;
    end loop;

    if new.selected_columns is not null then
        for selected_col in select * from unnest(new.selected_columns) loop
            if not selected_col = any(col_names) then
                raise exception 'invalid column for select %', selected_col;
            end if;
        end loop;
    end if;

    -- Apply consistent order to filters so the unique constraint can't be tricked by a
    -- different filter order. negate is part of the sort key.
    new.filters = coalesce(
        array_agg(f order by f.column_name, f.op, f.value, f.negate),
        '{}'
    ) from unnest(new.filters) f;

    -- Normalize selected_columns order so ARRAY['a','b'] and ARRAY['b','a'] are treated
    -- as the same subscription group in apply_rls. Preserve an empty array as '{}'
    -- ("primary keys only") so it stays distinct from NULL ("all columns"); array_agg
    -- over an empty set would otherwise collapse '{}' back to NULL.
    if new.selected_columns is not null then
        new.selected_columns = coalesce(
            (
                select array_agg(c order by c)
                from unnest(new.selected_columns) c
            ),
            '{}'::text[]
        );
    end if;

    return new;
end;
$$;


--
-- Name: to_regrole(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.to_regrole(role_name text) RETURNS regrole
    LANGUAGE sql IMMUTABLE
    AS $$ select role_name::regrole $$;


--
-- Name: topic(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.topic() RETURNS text
    LANGUAGE sql STABLE
    AS $$
select nullif(current_setting('realtime.topic', true), '')::text;
$$;


--
-- Name: wal2json_escape_identifier(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.wal2json_escape_identifier(name text) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
  -- Prefix `\`, `,`, `.`, and any whitespace with `\`
  SELECT regexp_replace(name, '([\\,.[:space:]])', '\\\1', 'g')
$$;


--
-- Name: allow_any_operation(text[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.allow_any_operation(expected_operations text[]) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT CASE
      WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
      ELSE raw_operation
    END AS current_operation
    FROM current_operation
  )
  SELECT EXISTS (
    SELECT 1
    FROM normalized n
    CROSS JOIN LATERAL unnest(expected_operations) AS expected_operation
    WHERE expected_operation IS NOT NULL
      AND expected_operation <> ''
      AND n.current_operation = CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END
  );
$$;


--
-- Name: allow_only_operation(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.allow_only_operation(expected_operation text) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT
      CASE
        WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
        ELSE raw_operation
      END AS current_operation,
      CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END AS requested_operation
    FROM current_operation
  )
  SELECT CASE
    WHEN requested_operation IS NULL OR requested_operation = '' THEN FALSE
    ELSE COALESCE(current_operation = requested_operation, FALSE)
  END
  FROM normalized;
$$;


--
-- Name: can_insert_object(text, text, uuid, jsonb); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.can_insert_object(bucketid text, name text, owner uuid, metadata jsonb) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO "storage"."objects" ("bucket_id", "name", "owner", "metadata") VALUES (bucketid, name, owner, metadata);
  -- hack to rollback the successful insert
  RAISE sqlstate 'PT200' using
  message = 'ROLLBACK',
  detail = 'rollback successful insert';
END
$$;


--
-- Name: delete_lifecycle_objects(uuid[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.delete_lifecycle_objects(object_ids uuid[]) RETURNS TABLE(id uuid, is_delete_marker boolean, metadata jsonb)
    LANGUAGE plpgsql
    AS $$
DECLARE
    object_id uuid;
    deleted_row storage.objects%ROWTYPE;
    deleted_ids uuid[];
    deleted_markers boolean[];
    deleted_metadata jsonb[];
    bulk_deleted boolean := false;
BEGIN
    -- Surface pre-existing deferred violations instead of treating them as blocked rows.
    SET CONSTRAINTS ALL IMMEDIATE;
    PERFORM set_config('storage.allow_delete_query', 'true', true);

    -- One subxact keeps the subxid cache from overflowing; rows return only once it commits.
    BEGIN
        WITH deleted AS (
            DELETE FROM storage.objects AS object_row
              WHERE object_row.id = ANY(object_ids) AND object_row.archived_at IS NOT NULL
              RETURNING object_row.id, object_row.is_delete_marker, object_row.metadata
        )
        SELECT array_agg(deleted.id), array_agg(deleted.is_delete_marker), array_agg(deleted.metadata)
          INTO deleted_ids, deleted_markers, deleted_metadata
          FROM deleted;
        bulk_deleted := true;
    EXCEPTION
        WHEN OTHERS THEN
            -- User triggers may use insufficient_privilege to block a row.
            IF SQLSTATE <> '42501' AND left(SQLSTATE, 2) IN ('08', '40', '42', '53', '55', '57', '58', 'XX') THEN
                RAISE;
            END IF;
    END;
    IF bulk_deleted THEN
        RETURN QUERY SELECT * FROM unnest(deleted_ids, deleted_markers, deleted_metadata);
        RETURN;
    END IF;

    FOREACH object_id IN ARRAY object_ids LOOP
        BEGIN
            DELETE FROM storage.objects AS object_row
              WHERE object_row.id = object_id AND object_row.archived_at IS NOT NULL
              RETURNING object_row.* INTO deleted_row;
            IF FOUND THEN
                id := deleted_row.id;
                is_delete_marker := deleted_row.is_delete_marker;
                metadata := deleted_row.metadata;
                RETURN NEXT;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLSTATE <> '42501' AND left(SQLSTATE, 2) IN ('08', '40', '42', '53', '55', '57', '58', 'XX') THEN
                    RAISE;
                END IF;
        END;
    END LOOP;
END;
$$;


--
-- Name: enforce_bucket_lifecycle_service_role(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_bucket_lifecycle_service_role() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
  IF current_user::text IS DISTINCT FROM TG_ARGV[0] THEN
    -- Keep this check AFTER caller RLS accepts the proposed row. The API
    -- recognizes this exact signal after rolling back its permission probe.
    RAISE EXCEPTION 'bucket control columns may only be changed by the configured storage service role'
      USING ERRCODE = 'PST01',
            SCHEMA = TG_TABLE_SCHEMA,
            TABLE = TG_TABLE_NAME,
            CONSTRAINT = TG_NAME;
  END IF;

  RETURN NULL;
END;
$$;


--
-- Name: enforce_bucket_name_length(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_bucket_name_length() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    if length(new.name) > 100 then
        raise exception 'bucket name "%" is too long (% characters). Max is 100.', new.name, length(new.name);
    end if;
    return new;
end;
$$;


--
-- Name: enforce_versioning_status_transition(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_versioning_status_transition() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.versioning_status = OLD.versioning_status THEN
        RETURN NEW;
    END IF;

    IF NEW.versioning_status = 'DISABLED' OR
       (OLD.versioning_status = 'DISABLED' AND NEW.versioning_status = 'SUSPENDED') THEN
        RAISE EXCEPTION 'Cannot transition bucket versioning status from % to %',
            OLD.versioning_status, NEW.versioning_status;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: extension(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.extension(name text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
    _filename text;
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Get the last path segment (the actual filename)
    SELECT _parts[array_length(_parts, 1)] INTO _filename;
    -- Extract extension: reverse, split on '.', then reverse again
    RETURN reverse(split_part(reverse(_filename), '.', 1));
END
$$;


--
-- Name: filename(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.filename(name text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    SELECT string_to_array(name, '/') INTO _parts;
    RETURN _parts[array_length(_parts, 1)];
END
$$;


--
-- Name: foldername(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.foldername(name text) RETURNS text[]
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Return everything except the last segment
    RETURN _parts[1 : array_length(_parts,1) - 1];
END
$$;


--
-- Name: get_common_prefix(text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_common_prefix(p_key text, p_prefix text, p_delimiter text) RETURNS text
    LANGUAGE sql IMMUTABLE
    AS $$
SELECT CASE
    WHEN p_delimiter <> ''
         AND position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1)) > 0
    THEN left(
        p_key,
        length(p_prefix)
            + position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1))
            + length(p_delimiter) - 1
    )
    ELSE NULL
END;
$$;


--
-- Name: get_size_by_bucket(text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_size_by_bucket(noncurrent_versions text DEFAULT 'include'::text, delete_markers text DEFAULT 'include'::text) RETURNS TABLE(size bigint, bucket_id text)
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'include');
    delete_markers := COALESCE(delete_markers, 'include');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'include';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'include';
    END IF;

    return query
        select sum((metadata->>'size')::bigint)::bigint as size, obj.bucket_id
        from "storage".objects as obj
        where (noncurrent_versions != 'exclude' OR obj.archived_at IS NULL)
          and (noncurrent_versions != 'only' OR obj.archived_at IS NOT NULL)
          and (delete_markers != 'exclude' OR NOT obj.is_delete_marker)
          and (delete_markers != 'only' OR obj.is_delete_marker)
        group by obj.bucket_id;
END
$$;


--
-- Name: list_multipart_uploads_with_delimiter(text, text, text, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_multipart_uploads_with_delimiter(bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, next_key_token text DEFAULT ''::text, next_upload_token text DEFAULT ''::text, raw_prefix_param text DEFAULT NULL::text) RETURNS TABLE(key text, id text, created_at timestamp with time zone)
    LANGUAGE sql STABLE
    AS $_$
WITH candidates AS (
    SELECT
        upload.key AS object_key,
        CASE
            WHEN position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0
            THEN left(
                upload.key,
                length(coalesce($7, $2))
                    + position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1))
                    + length($3) - 1
            )
            ELSE upload.key
        END AS result_key,
        upload.id,
        upload.created_at,
        position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0 AS is_common_prefix
    FROM storage.s3_multipart_uploads AS upload
    WHERE upload.bucket_id = $1
      AND upload.key COLLATE "C" LIKE $2 || '%'
), filtered AS (
    SELECT candidate.*
    FROM candidates AS candidate
    WHERE $5 = ''
       OR candidate.result_key COLLATE "C" > $5
       OR (
           candidate.result_key COLLATE "C" = $5
           AND NOT candidate.is_common_prefix
           AND $6 <> ''
           -- A completed or aborted marker repeats the remaining same-key uploads.
           AND COALESCE(
               (candidate.created_at, candidate.id COLLATE "C") > (
                   SELECT marker.created_at, marker.id COLLATE "C"
                   FROM storage.s3_multipart_uploads AS marker
                   WHERE marker.bucket_id = $1
                     AND marker.key COLLATE "C" = $5
                     AND marker.id = $6
               ),
               TRUE
           )
       )
), ranked AS (
    SELECT
        filtered.*,
        row_number() OVER (
            PARTITION BY filtered.result_key COLLATE "C"
            ORDER BY filtered.created_at, filtered.id COLLATE "C"
        ) AS prefix_rank
    FROM filtered
)
SELECT ranked.result_key, ranked.id, ranked.created_at
FROM ranked
WHERE NOT ranked.is_common_prefix OR ranked.prefix_rank = 1
ORDER BY ranked.result_key COLLATE "C", ranked.created_at, ranked.id COLLATE "C"
LIMIT $4;
$_$;


--
-- Name: list_objects_with_delimiter(text, text, text, integer, text, text, text, text, text, timestamp with time zone, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_objects_with_delimiter(_bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, start_after text DEFAULT ''::text, next_token text DEFAULT ''::text, sort_order text DEFAULT 'asc'::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, next_token_archived_at timestamp with time zone DEFAULT NULL::timestamp with time zone, next_token_version text DEFAULT ''::text) RETURNS TABLE(name text, id uuid, metadata jsonb, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;

    -- Configuration
    v_is_asc BOOLEAN;
    v_prefix TEXT;
    v_start TEXT;
    v_start_relative TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;

    -- true when noncurrent_versions can return >1 row per name; keeps them
    -- ordered most-recent-first and lets pagination resume mid-key
    v_multi_row BOOLEAN;
    v_name_order TEXT;
    v_exact_range_predicate TEXT;
    v_strict_range_predicate TEXT;
    v_inclusive_range_predicate TEXT;

    -- Seek state for the current name. archived_at is normalized to JavaScript's
    -- millisecond precision and version breaks ties within the same millisecond.
    -- Current rows use 'infinity'; NULL means no tiebreak has been established.
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_cursor_is_folder BOOLEAN;
    v_count INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_batch_query_strict TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_is_asc := lower(coalesce(sort_order, 'asc')) = 'asc';
    v_prefix := coalesce(prefix_param, '');
    v_start := CASE WHEN coalesce(next_token, '') <> '' THEN next_token ELSE coalesce(start_after, '') END;
    v_file_batch_size := LEAST(GREATEST(max_keys * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');
    v_name_order := CASE WHEN v_is_asc THEN 'ASC' ELSE 'DESC' END;

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Calculate upper bound for prefix filtering (bytewise, using COLLATE "C")
    IF v_prefix = '' THEN
        v_upper_bound := NULL;
    ELSE
        v_upper_bound := left(v_prefix, -1) || chr(ascii(right(v_prefix, 1)) + 1);
    END IF;

    -- Keep caller-provided cursors inside the requested prefix range.
    IF v_start <> '' AND v_upper_bound IS NOT NULL THEN
        IF v_is_asc THEN
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                v_start := '';
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                RETURN;
            END IF;
        ELSE
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                RETURN;
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                v_start := '';
            END IF;
        END IF;
    END IF;

    v_start_relative := substring(v_start FROM length(v_prefix) + 1);

    -- Direction affects only the indexed name range and its ordering. Cursor
    -- state transitions and within-key version ordering stay shared.
    IF v_is_asc THEN
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" > $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" >= $2';
        IF v_upper_bound IS NOT NULL THEN
            v_exact_range_predicate := 'o.name COLLATE "C" < $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" < $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" < $3';
        END IF;
    ELSE
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" < $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" < $2';
        IF v_prefix <> '' THEN
            v_exact_range_predicate := 'o.name COLLATE "C" >= $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" >= $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" >= $3';
        END IF;
    END IF;

    -- Build batch query (dynamic SQL - called infrequently, amortized over many rows)
    -- The multi-row order matches the externally serialized cursor exactly:
    -- archived_at at millisecond precision, then version as the final tiebreak.
    --
    -- When v_multi_row, the seek is a keyset tuple comparison ("name > $2 OR
    -- (name = $2 AND tiebreak)") - Postgres won't split that OR into indexable
    -- form (confirmed even with fully literal values), so as one WHERE clause
    -- it forces a full bucket scan filtered row-by-row. Splitting it into two
    -- independently-indexable branches (exact name match with the tiebreak
    -- filter, vs. strictly-past names) combined with UNION ALL lets each
    -- branch keep name as a real index condition; the outer ORDER BY/LIMIT
    -- re-merges them into the same page the single query used to produce.
    IF v_multi_row THEN
        v_batch_query := format(
            $sql$
            SELECT *
            FROM (
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND o.name COLLATE "C" = $2
                      AND %s
                      AND NOT $7::boolean
                      AND (
                          $5::timestamptz IS NULL
                          OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < $5
                          OR (
                              COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = $5
                              AND COALESCE(o.version, '') > $6
                          )
                      )
                      %s
                    ORDER BY
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
                UNION ALL
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND %s
                      %s
                    ORDER BY
                        o.name COLLATE "C" %s,
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
            ) sub
            ORDER BY
                sub.name COLLATE "C" %s,
                COALESCE(date_trunc('milliseconds', sub.archived_at), 'infinity'::timestamptz) DESC,
                COALESCE(sub.version, '') ASC
            LIMIT $4
            $sql$,
            v_exact_range_predicate,
            v_version_filter,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order,
            v_name_order
        );
    ELSE
        v_batch_query := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_inclusive_range_predicate,
            v_version_filter,
            v_name_order
        );

        -- Strict counterpart of the query above: used once the single-row
        -- ASC batch advance (below) has left v_next_seek pointing at the
        -- last row already emitted, so an inclusive predicate would
        -- re-match it forever. Only single-row mode ever sets strict mode,
        -- so this variant is never needed when v_multi_row.
        v_batch_query_strict := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order
        );
    END IF;

    -- The static peek predicates cannot use the partial delete-marker index
    -- once PL/pgSQL switches to a generic plan because whether
    -- is_delete_marker is required remains parameter-dependent. Reuse the
    -- already-specialized batch query with a one-row limit for this sparse
    -- filter so the plan sees a literal `o.is_delete_marker` predicate.
    IF delete_markers = 'only' THEN
        v_delete_marker_peek_query :=
            'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        IF NOT v_multi_row THEN
            v_delete_marker_peek_query_strict :=
                'SELECT marker_page.name FROM (' || v_batch_query_strict || ') marker_page LIMIT 1';
        END IF;
    END IF;

    -- ========================================================================
    -- SEEK INITIALIZATION: Determine starting position
    -- ========================================================================
    IF v_start = '' THEN
        IF v_is_asc THEN
            v_next_seek := v_prefix;
        ELSE
            -- DESC without cursor performs one specialized initial seek so
            -- partial current-version and delete-marker indexes remain available.
            EXECUTE format(
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY o.name COLLATE "C" DESC LIMIT 1',
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND o.name COLLATE "C" >= $2 AND o.name COLLATE "C" < $3'
                    ELSE ''
                END,
                v_version_filter
            )
            INTO v_next_seek
            USING _bucket_id, v_prefix, v_upper_bound;

            IF v_next_seek IS NOT NULL THEN
                v_next_seek := v_next_seek || delimiter_param;
            ELSE
                RETURN;
            END IF;
        END IF;
    ELSE
        -- Folder continuation tokens retain their trailing delimiter. A
        -- delimiter-less startAfter is always a literal key boundary.
        v_cursor_is_folder := delimiter_param <> ''
            AND v_start_relative <> ''
            AND right(v_start_relative, length(delimiter_param)) = delimiter_param;

        IF v_cursor_is_folder THEN
            v_next_seek := CASE
                WHEN right(v_start, length(delimiter_param)) = delimiter_param
                    THEN v_start
                ELSE v_start || delimiter_param
            END;
            IF v_is_asc THEN
                v_next_seek := left(v_next_seek, -1)
                    || chr(ascii(right(v_next_seek, 1)) + 1);
            END IF;
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- leaf object: when v_multi_row, stay on v_start with the
            -- caller-supplied tiebreak so a page boundary mid-key resumes
            -- that key's remaining rows instead of skipping them. Truncate
            -- to milliseconds like every other v_next_seek_at assignment -
            -- harmless today since object.ts's cursor always round-trips
            -- through JS Date first, but this shouldn't rely on that.
            IF v_multi_row THEN
                v_next_seek := v_start;
                v_next_seek_at := date_trunc('milliseconds', next_token_archived_at);
                v_next_seek_version := coalesce(next_token_version, '');
                v_next_seek_strict := coalesce(next_token, '') = '';
            ELSIF v_is_asc THEN
                v_next_seek := v_start;
                v_next_seek_strict := true;
            ELSE
                v_next_seek := v_start;
            END IF;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= max_keys;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;

        -- STEP 1: PEEK using STATIC SQL (plan cached, very fast)
        -- v_multi_row is branched here (rather than folded into the WHERE
        -- clause as a bound parameter) so each concrete query keeps an
        -- unconditional seek predicate - once PL/pgSQL switches to its
        -- cached generic plan (after 5 calls), a parameter-gated
        -- "(NOT v_multi_row AND name >= $x) OR (v_multi_row AND ...)"
        -- predicate stops the planner from using name as an index
        -- condition at all, degrading every subsequent peek to a full
        -- index scan filtered row-by-row instead of a bounded range scan.
        -- v_multi_row's seek predicate is a keyset tuple comparison
        -- ("name > x OR (name = x AND tiebreak)") - Postgres does not
        -- split this OR into indexable form even with fully literal
        -- values, so it falls back to a full scan filtered row-by-row.
        -- Splitting it into two independently-indexable branches (exact
        -- name match with the tiebreak filter, vs. strictly-past name)
        -- combined with UNION ALL lets each branch keep name as a real
        -- index condition; the outer ORDER BY/LIMIT picks whichever of
        -- the (at most 2) rows sorts first.
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING _bucket_id, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END,
                    1, v_next_seek_at, v_next_seek_version, v_next_seek_strict;
        ELSIF v_multi_row THEN
            IF v_is_asc THEN
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" < v_upper_bound
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek AND o.name COLLATE "C" < v_upper_bound
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" >= v_prefix
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek AND o.name COLLATE "C" >= v_prefix
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        ELSE
            -- Single-row mode is always noncurrent_versions='exclude'. Keep
            -- this predicate literal so generic plans use the current index.
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.name COLLATE "C" >= v_prefix
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(v_peek_name, v_prefix, delimiter_param);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Emit and skip to next folder (no heap access needed)
            name := v_common_prefix;
            id := NULL;
            updated_at := NULL;
            created_at := NULL;
            last_accessed_at := NULL;
            metadata := NULL;
            version := NULL;
            archived_at := NULL;
            is_delete_marker := NULL;
            is_versioned := NULL;
            RETURN NEXT;
            v_count := v_count + 1;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := left(v_common_prefix, -1)
                    || chr(ascii(right(v_common_prefix, 1)) + 1);
            ELSE
                v_next_seek := v_common_prefix;
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row THEN v_batch_query_strict ELSE v_batch_query END
                USING _bucket_id, v_next_seek,
                CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END, v_file_batch_size, v_next_seek_at, v_next_seek_version,
                v_next_seek_strict
            LOOP
                v_common_prefix := storage.get_common_prefix(v_current.name, v_prefix, delimiter_param);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN v_current.name
                        ELSE v_current.name || delimiter_param
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Emit file
                name := v_current.name;
                id := v_current.id;
                updated_at := v_current.updated_at;
                created_at := v_current.created_at;
                last_accessed_at := v_current.last_accessed_at;
                metadata := v_current.metadata;
                version := v_current.version;
                archived_at := v_current.archived_at;
                is_delete_marker := v_current.is_delete_marker;
                is_versioned := v_current.is_versioned;
                RETURN NEXT;
                v_count := v_count + 1;

                -- when v_multi_row, stay on this name and record its
                -- archived_at as the new tiebreak so remaining rows for the
                -- same key are picked up before moving to the next name
                IF v_multi_row THEN
                    v_next_seek := v_current.name;
                    v_next_seek_at := COALESCE(date_trunc('milliseconds', v_current.archived_at), 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                    v_next_seek_strict := false;
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor
                    -- would skip a real key like `name || '!'` (or any
                    -- character sorting below the delimiter), which sorts
                    -- between `name` and `name || delimiter`. Track the real
                    -- name and mark the next comparison strict instead.
                    v_next_seek := v_current.name;
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := v_current.name;
                END IF;

                EXIT WHEN v_count >= max_keys;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.list_objects_with_delimiter made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


--
-- Name: operation(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.operation() RETURNS text
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    RETURN current_setting('storage.operation', true);
END;
$$;


--
-- Name: protect_active_lifecycle_states(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_active_lifecycle_states() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM storage.bucket_lifecycle_states
        WHERE bucket_id = OLD.id
          AND NOT (
              continuation IS NULL
              OR (continuation @> '{"continuationVersion": 1}' AND continuation #> '{batch,inFlight}' IS NULL)
          )
    ) THEN
        RAISE EXCEPTION 'update or delete on table "buckets" violates foreign key constraint "bucket_lifecycle_states_bucket_id_fkey" on table "bucket_lifecycle_states"'
            USING ERRCODE = 'foreign_key_violation',
                  DETAIL = format('Key (id)=(%s) is still referenced from table "bucket_lifecycle_states".', OLD.id),
                  SCHEMA = 'storage',
                  TABLE = 'bucket_lifecycle_states',
                  CONSTRAINT = 'bucket_lifecycle_states_bucket_id_fkey';
    END IF;
    RETURN OLD;
END;
$$;


--
-- Name: protect_bucket_control_columns(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_bucket_control_columns() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
  configuration_changed boolean;
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.lifecycle_configuration IS NOT NULL
       OR NEW.lifecycle_configuration_generation IS NOT NULL THEN
      IF NOT pg_has_role(current_user, TG_ARGV[0], 'MEMBER') THEN
        RAISE EXCEPTION 'only members of the configured storage service role may insert lifecycle policy state'
          USING ERRCODE = '42501',
                HINT = format(
                  'Insert with both lifecycle columns NULL and configure lifecycle through the Storage API afterward, or insert as a member of %I.',
                  TG_ARGV[0]
                );
      END IF;
    END IF;

    RETURN NEW;
  END IF;

  configuration_changed =
    OLD.lifecycle_configuration IS DISTINCT FROM NEW.lifecycle_configuration
    OR OLD.lifecycle_configuration_generation IS DISTINCT FROM NEW.lifecycle_configuration_generation;

  IF NOT configuration_changed THEN
    RETURN NEW;
  END IF;

  IF NEW.type IS DISTINCT FROM 'STANDARD' THEN
    RAISE EXCEPTION 'bucket versioning and lifecycle controls require a Standard bucket'
      USING ERRCODE = '0A000';
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     AND NEW.lifecycle_configuration_generation IS NULL THEN
    RETURN NEW;
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     OR NEW.lifecycle_configuration_generation IS NULL
     OR OLD.lifecycle_configuration IS NOT DISTINCT FROM NEW.lifecycle_configuration
     OR OLD.lifecycle_configuration_generation IS NOT DISTINCT FROM NEW.lifecycle_configuration_generation THEN
    RAISE EXCEPTION 'a changed lifecycle policy requires a new non-null generation'
      USING ERRCODE = '22023';
  END IF;

  RETURN NEW;
END;
$$;


--
-- Name: protect_delete(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_delete() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Check if storage.allow_delete_query is set to 'true'
    IF COALESCE(current_setting('storage.allow_delete_query', true), 'false') != 'true' THEN
        RAISE EXCEPTION 'Direct deletion from storage tables is not allowed. Use the Storage API instead.'
            USING HINT = 'This prevents accidental data loss from orphaned objects.',
                  ERRCODE = '42501';
    END IF;
    RETURN NULL;
END;
$$;


--
-- Name: reconcile_lifecycle_state(text, boolean); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.reconcile_lifecycle_state(target_bucket_id text, policy_changed boolean) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
    bucket storage.buckets%ROWTYPE;
    active boolean;
    idle boolean;
    state_generation uuid;
BEGIN
    SELECT * INTO bucket FROM storage.buckets WHERE id = target_bucket_id FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        RETURN;
    END IF;

    SELECT continuation IS NULL OR (
               continuation @> '{"continuationVersion": 1}'
               AND continuation #> '{batch,inFlight}' IS NULL
           ), generation
    INTO idle, state_generation
    FROM storage.bucket_lifecycle_states
    WHERE bucket_id = target_bucket_id
    FOR UPDATE;

    IF bucket.lifecycle_configuration IS NULL THEN
        DELETE FROM storage.bucket_lifecycle_states
        WHERE bucket_id = target_bucket_id
          AND idle IS TRUE;

        UPDATE storage.bucket_lifecycle_states
        SET next_run_at = clock_timestamp(), updated_at = clock_timestamp()
        WHERE bucket_id = target_bucket_id
          AND idle IS NOT TRUE;
        RETURN;
    END IF;

    active := bucket.versioning_status <> 'DISABLED'
        AND bucket.lifecycle_configuration @> '{"rules":[{"status":"Enabled"}]}'::jsonb;

    -- The state row records the generation it was reconciled with so callers need not detect
    -- policy changes. Rows without a recorded generation keep their work.
    policy_changed := policy_changed OR (
        state_generation IS NOT NULL AND state_generation <> bucket.lifecycle_configuration_generation
    );

    INSERT INTO storage.bucket_lifecycle_states AS state (bucket_id, generation, next_run_at)
    VALUES (bucket.id, bucket.lifecycle_configuration_generation, CASE WHEN active THEN clock_timestamp() END)
    ON CONFLICT (bucket_id) DO UPDATE
    SET next_run_at = CASE
            WHEN policy_changed THEN
                CASE WHEN active OR idle IS NOT TRUE THEN clock_timestamp() END
            ELSE EXCLUDED.next_run_at
        END,
        generation = EXCLUDED.generation,
        claim_id = CASE WHEN policy_changed AND idle IS TRUE
                        THEN NULL ELSE state.claim_id END,
        claim_until = CASE WHEN policy_changed AND idle IS TRUE
                           THEN NULL ELSE state.claim_until END,
        continuation = CASE WHEN policy_changed AND idle IS TRUE
                            THEN NULL ELSE state.continuation END,
        failure_count = CASE WHEN policy_changed AND idle IS TRUE
                             THEN 0 ELSE state.failure_count END,
        last_error = CASE WHEN policy_changed AND idle IS TRUE
                          THEN NULL ELSE state.last_error END,
        updated_at = clock_timestamp()
    WHERE policy_changed OR (state.next_run_at IS NULL AND EXCLUDED.next_run_at IS NOT NULL);
END;
$$;


--
-- Name: search(text, text, integer, integer, integer, text, text, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;
    v_delimiter CONSTANT TEXT := '/';

    -- Configuration
    v_limit INT;
    v_prefix TEXT;
    v_prefix_lower TEXT;
    v_prefix_len INT;
    v_prefix_start INT;
    v_combined_levels INT;
    v_is_asc BOOLEAN;
    v_order_by TEXT;
    v_sort_order TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;
    v_multi_row BOOLEAN;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

    -- Seek state
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_count INT := 0;
    v_skipped INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;
    v_previous_skipped INT;
BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_limit := LEAST(coalesce(limits, 100), 1500);
    v_prefix := coalesce(prefix, '') || coalesce(search, '');
    v_prefix_lower := lower(v_prefix);
    v_prefix_len := length(coalesce(prefix, ''));
    v_prefix_start := coalesce(array_length(string_to_array(coalesce(prefix, ''), v_delimiter), 1), 1);
    v_combined_levels := coalesce(array_length(string_to_array(v_prefix, v_delimiter), 1), 1);
    v_is_asc := lower(coalesce(sortorder, 'asc')) = 'asc';
    v_file_batch_size := LEAST(GREATEST(v_limit * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Validate sort column
    CASE lower(coalesce(sortcolumn, 'name'))
        WHEN 'name' THEN v_order_by := 'name';
        WHEN 'updated_at' THEN v_order_by := 'updated_at';
        WHEN 'created_at' THEN v_order_by := 'created_at';
        WHEN 'last_accessed_at' THEN v_order_by := 'last_accessed_at';
        ELSE v_order_by := 'name';
    END CASE;

    v_sort_order := CASE WHEN v_is_asc THEN 'asc' ELSE 'desc' END;

    -- ========================================================================
    -- NON-NAME SORTING: Use path_tokens approach
    -- ========================================================================
    IF v_order_by != 'name' THEN
        RETURN QUERY EXECUTE format(
            $sql$
            WITH folders AS (
                SELECT array_to_string(path_tokens[$1:$2], '/') AS folder
                FROM storage.objects
                WHERE objects.name ILIKE $3 || '%%'
                  AND bucket_id = $4
                  AND array_length(objects.path_tokens, 1) <> $2
                  AND ($7 != 'exclude' OR objects.archived_at IS NULL)
                  AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
                  AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
                  AND ($8 != 'only' OR objects.is_delete_marker)
                GROUP BY folder
                ORDER BY folder %s
            )
            (SELECT folder AS "name",
                   NULL::uuid AS id,
                   NULL::timestamptz AS updated_at,
                   NULL::timestamptz AS created_at,
                   NULL::timestamptz AS last_accessed_at,
                   NULL::jsonb AS metadata,
                   NULL::text AS version,
                   NULL::timestamptz AS archived_at,
                   NULL::boolean AS is_delete_marker,
                   NULL::boolean AS is_versioned FROM folders)
            UNION ALL
            (SELECT array_to_string(path_tokens[$1:$2], '/') AS "name",
                   id, updated_at, created_at, last_accessed_at, metadata,
                   version, archived_at, is_delete_marker, is_versioned
             FROM storage.objects
             WHERE objects.name ILIKE $3 || '%%'
               AND bucket_id = $4
               AND array_length(objects.path_tokens, 1) = $2
               AND ($7 != 'exclude' OR objects.archived_at IS NULL)
               AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
               AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
               AND ($8 != 'only' OR objects.is_delete_marker)
             -- name, then version, as tiebreaks so two versions of the same
             -- key tying on the sort column still sort deterministically
             ORDER BY %I %s, name COLLATE "C" %s, COALESCE(version, '') %s)
            LIMIT $5 OFFSET $6
            $sql$, v_sort_order, v_order_by, v_sort_order, v_sort_order, v_sort_order
        ) USING v_prefix_start, v_combined_levels, v_prefix, bucketname, v_limit, offsets, noncurrent_versions, delete_markers;
        RETURN;
    END IF;

    -- ========================================================================
    -- NAME SORTING: Hybrid skip-scan with batch optimization
    -- ========================================================================

    -- Calculate upper bound for prefix filtering
    IF v_prefix_lower = '' THEN
        v_upper_bound := NULL;
    ELSIF right(v_prefix_lower, 1) = v_delimiter THEN
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(v_delimiter) + 1);
    ELSE
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(right(v_prefix_lower, 1)) + 1);
    END IF;

    -- Build a resume-safe batch query. The exact-name branch returns remaining
    -- versions after the current (archived_at, version) boundary; the strict
    -- name branch returns subsequent keys. UNION ALL keeps both predicates
    -- independently indexable.
    IF v_is_asc THEN
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2 AND lower(o.name) COLLATE "C" < $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    ELSE
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2 AND lower(o.name) COLLATE "C" >= $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    END IF;

    -- Keep the delete-marker predicate literal so the cached generic
    -- plan can use idx_objects_delete_markers during the main-loop peek.
    IF delete_markers = 'only' THEN
        IF v_multi_row THEN
            v_delete_marker_peek_query :=
                'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        ELSIF v_is_asc THEN
            -- Two separate literal query strings, not one gated by a bound
            -- boolean: folding "$n AND op1 OR NOT $n AND op2" into a single
            -- query defeats the generic plan's ability to push either
            -- comparison into the index. Branching in PL/pgSQL control flow
            -- instead keeps each query's index condition intact.
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" >= $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
            -- Strict variant: used once the single-row ASC batch advance
            -- (below) has left v_next_seek pointing at the last row already
            -- emitted, so a plain >= would re-match it forever.
            v_delete_marker_peek_query_strict :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" > $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
        ELSE
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" < $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" >= $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1';
        END IF;
    END IF;

    -- Initialize seek position
    IF v_is_asc THEN
        v_next_seek := v_prefix_lower;
    ELSE
        -- DESC performs one specialized initial seek so partial current-version
        -- and delete-marker indexes remain available.
        EXECUTE format(
            'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1',
            CASE WHEN v_upper_bound IS NOT NULL
                THEN ' AND lower(o.name) COLLATE "C" >= $2 AND lower(o.name) COLLATE "C" < $3'
                ELSE ''
            END,
            v_version_filter
        )
        INTO v_peek_name
        USING bucketname, v_prefix_lower, v_upper_bound;

        IF v_peek_name IS NOT NULL THEN
            v_next_seek := lower(v_peek_name) || v_delimiter;
        ELSE
            RETURN;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch and
    -- the delete-marker-only path
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= v_limit;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;
        v_previous_skipped := v_skipped;

        -- STEP 1: PEEK
        v_peek_name := NULL;
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END,
                    1, v_next_seek_at, v_next_seek_version;
        ELSIF v_multi_row AND v_next_seek_at IS NOT NULL THEN
            SELECT o.name INTO v_peek_name
            FROM storage.objects o
            WHERE o.bucket_id = bucketname
              AND lower(o.name) COLLATE "C" = v_next_seek
              AND (COALESCE(o.archived_at, 'infinity'::timestamptz) < v_next_seek_at
                   OR (COALESCE(o.archived_at, 'infinity'::timestamptz) = v_next_seek_at
                       AND COALESCE(o.version, '') > v_next_seek_version))
              AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
              AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
              AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
              AND (delete_markers != 'only' OR o.is_delete_marker)
            ORDER BY COALESCE(o.archived_at, 'infinity'::timestamptz) DESC,
                     COALESCE(o.version, '') ASC
            LIMIT 1;

            -- The current key is exhausted. Clear its version boundary and
            -- make the following ASC name peek strict. Appending '/' is not a
            -- valid lexical successor because keys ending in characters such
            -- as '!' sort between the exhausted name and name || '/'.
            IF v_peek_name IS NULL THEN
                IF v_is_asc THEN
                    v_next_seek_strict := true;
                END IF;
                v_next_seek_at := NULL;
                v_next_seek_version := '';
            END IF;
        END IF;

        -- Single-row mode is always noncurrent_versions='exclude'. Keep the
        -- current-row predicate literal so generic plans use the current index.
        IF delete_markers != 'only' AND v_peek_name IS NULL AND NOT v_multi_row THEN
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL AND v_is_asc THEN
            IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_next_seek_strict THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL THEN
            IF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- If the peek landed on a different key than we were tracking, any
        -- version boundary belongs to the OLD key and must not leak into the
        -- new one - e.g. the deleteMarkers='only' peek doesn't know or care
        -- whether it's continuing the same key or jumping to a new one, so
        -- it never clears these itself.
        IF lower(v_peek_name) IS DISTINCT FROM v_next_seek THEN
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        END IF;

        -- The peek is authoritative for the next key to process. This is
        -- especially important after exhausting a multi-version key: the
        -- version boundary has been cleared, so executing the batch against
        -- a stale v_next_seek would replay every version of that old key.
        v_next_seek := lower(v_peek_name);
        v_next_seek_strict := false;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(lower(v_peek_name), v_prefix_lower, v_delimiter);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Handle offset, emit if needed, skip to next folder
            IF v_skipped < offsets THEN
                v_skipped := v_skipped + 1;
            ELSE
                name := substring(rtrim(storage.get_common_prefix(v_peek_name, v_prefix, v_delimiter), v_delimiter) from v_prefix_len + 1);
                id := NULL;
                updated_at := NULL;
                created_at := NULL;
                last_accessed_at := NULL;
                metadata := NULL;
                version := NULL;
                archived_at := NULL;
                is_delete_marker := NULL;
                is_versioned := NULL;
                RETURN NEXT;
                v_count := v_count + 1;
            END IF;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := lower(left(v_common_prefix, -1)) || chr(ascii(v_delimiter) + 1);
            ELSE
                v_next_seek := lower(v_common_prefix);
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix_lower is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE v_batch_query
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END, v_file_batch_size,
                    v_next_seek_at, v_next_seek_version
            LOOP
                v_common_prefix := storage.get_common_prefix(lower(v_current.name), v_prefix_lower, v_delimiter);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too - it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN lower(v_current.name)
                        ELSE lower(v_current.name) || v_delimiter
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Handle offset skipping
                IF v_skipped < offsets THEN
                    v_skipped := v_skipped + 1;
                ELSE
                    -- Emit file
                    name := substring(v_current.name from v_prefix_len + 1);
                    id := v_current.id;
                    updated_at := v_current.updated_at;
                    created_at := v_current.created_at;
                    last_accessed_at := v_current.last_accessed_at;
                    metadata := v_current.metadata;
                    version := v_current.version;
                    archived_at := v_current.archived_at;
                    is_delete_marker := v_current.is_delete_marker;
                    is_versioned := v_current.is_versioned;
                    RETURN NEXT;
                    v_count := v_count + 1;
                END IF;

                -- Multi-row mode must remain on this key until all of its
                -- versions have crossed the internal batch boundary.
                IF v_multi_row THEN
                    v_next_seek := lower(v_current.name);
                    v_next_seek_at := COALESCE(v_current.archived_at, 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor would
                    -- skip a real key like `name || '!'` (or any character
                    -- sorting below the delimiter), which sorts between `name`
                    -- and `name || delimiter`. Track the real name and mark the
                    -- next comparison strict instead - same fix as the
                    -- exhausted-key case above.
                    v_next_seek := lower(v_current.name);
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := lower(v_current.name);
                END IF;

                EXIT WHEN v_count >= v_limit;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_skipped = v_previous_skipped
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.search made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


--
-- Name: search_by_timestamp(text, text, integer, integer, text, text, text, text, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_by_timestamp(p_prefix text, p_bucket_id text, p_limit integer, p_level integer, p_start_after text, p_sort_order text, p_sort_column text, p_sort_column_after text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, p_start_after_version text DEFAULT ''::text) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_cursor_op text;
    v_query text;
    v_prefix text;
    v_prefix_pattern text;
    v_sort_order text;
    v_sort_column text;
    v_version_tiebreak text;
BEGIN
    v_prefix := coalesce(p_prefix, '');
    -- Keep the raw prefix for common-prefix calculations and escape only LIKE metacharacters.
    v_prefix_pattern := replace(v_prefix, chr(92), chr(92) || chr(92));
    v_prefix_pattern := replace(v_prefix_pattern, '%', chr(92) || '%');
    v_prefix_pattern := replace(v_prefix_pattern, '_', chr(92) || '_');

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    -- $9 is only populated in multi-row mode; it's always '' otherwise, so
    -- only use each row's real version as a tiebreak in multi-row mode.
    v_version_tiebreak := CASE WHEN noncurrent_versions IN ('only', 'include') THEN 'COALESCE(version, '''')' ELSE '''''' END;

    -- Defense-in-depth: this function is independently reachable and must
    -- not trust p_sort_order/p_sort_column to already be validated by a
    -- caller. Normalize to the same strict allow-list storage.search_v2
    -- uses before interpolating anything into dynamic SQL below.
    v_sort_order := lower(coalesce(p_sort_order, 'asc'));
    IF v_sort_order NOT IN ('asc', 'desc') THEN
        v_sort_order := 'asc';
    END IF;

    v_sort_column := lower(coalesce(p_sort_column, 'updated_at'));
    IF v_sort_column NOT IN ('updated_at', 'created_at') THEN
        v_sort_column := 'updated_at';
    END IF;

    IF v_sort_order = 'asc' THEN
        v_cursor_op := '>';
    ELSE
        v_cursor_op := '<';
    END IF;

    v_query := format($sql$
        WITH raw_objects AS (
            SELECT
                o.name AS obj_name,
                o.id AS obj_id,
                o.updated_at AS obj_updated_at,
                o.created_at AS obj_created_at,
                o.last_accessed_at AS obj_last_accessed_at,
                o.metadata AS obj_metadata,
                o.version AS obj_version,
                o.archived_at AS obj_archived_at,
                o.is_delete_marker AS obj_is_delete_marker,
                o.is_versioned AS obj_is_versioned,
                storage.get_common_prefix(o.name, $1, '/') AS common_prefix
            FROM storage.objects o
            WHERE o.bucket_id = $2
              AND o.name COLLATE "C" LIKE $10 || '%%'
              AND ($7 != 'exclude' OR o.archived_at IS NULL)
              AND ($7 != 'only' OR o.archived_at IS NOT NULL)
              AND ($8 != 'exclude' OR NOT o.is_delete_marker)
              AND ($8 != 'only' OR o.is_delete_marker)
        ),
        -- Aggregate common prefixes (folders)
        -- Both created_at and updated_at use MIN(obj_created_at) to match the old prefixes table behavior
        aggregated_prefixes AS (
            SELECT
                common_prefix AS name,
                NULL::uuid AS id,
                MIN(obj_created_at) AS updated_at,
                MIN(obj_created_at) AS created_at,
                NULL::timestamptz AS last_accessed_at,
                NULL::jsonb AS metadata,
                NULL::text AS version,
                NULL::timestamptz AS archived_at,
                NULL::boolean AS is_delete_marker,
                NULL::boolean AS is_versioned,
                TRUE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NOT NULL
            GROUP BY common_prefix
        ),
        leaf_objects AS (
            SELECT
                obj_name AS name,
                obj_id AS id,
                obj_updated_at AS updated_at,
                obj_created_at AS created_at,
                obj_last_accessed_at AS last_accessed_at,
                obj_metadata AS metadata,
                obj_version AS version,
                obj_archived_at AS archived_at,
                obj_is_delete_marker AS is_delete_marker,
                obj_is_versioned AS is_versioned,
                FALSE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NULL
        ),
        combined AS (
            SELECT * FROM aggregated_prefixes
            UNION ALL
            SELECT * FROM leaf_objects
        ),
        filtered AS (
            SELECT *
            FROM combined
            WHERE (
                $5 = ''
                OR ROW(
                    COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz),
                    name COLLATE "C",
                    %s
                ) %s ROW(
                    -- truncated the same way as the stored value above
                    date_trunc('milliseconds', COALESCE(NULLIF($6, '')::timestamptz, 'epoch'::timestamptz)),
                    $5,
                    $9
                )
            )
        )
        SELECT
            split_part(name, '/', $3) AS key,
            name,
            id,
            updated_at,
            created_at,
            last_accessed_at,
            metadata,
            version,
            archived_at,
            is_delete_marker,
            is_versioned
        FROM filtered
        ORDER BY
            COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz) %s,
            name COLLATE "C" %s,
            COALESCE(version, '') %s
        LIMIT $4
    $sql$,
        v_sort_column,
        v_version_tiebreak,
        v_cursor_op,
        v_sort_column,
        v_sort_order,
        v_sort_order,
        v_sort_order
    );

    -- version is the third tiebreak component for two versions of the same
    -- key tying on both timestamp and name (see filtered CTE / ORDER BY above)
    RETURN QUERY EXECUTE v_query
    USING v_prefix, p_bucket_id, p_level, p_limit, p_start_after, p_sort_column_after, noncurrent_versions, delete_markers, coalesce(p_start_after_version, ''), v_prefix_pattern;
END;
$_$;


--
-- Name: search_v2(text, text, integer, integer, text, text, text, text, text, text, timestamp with time zone, text, boolean); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_v2(prefix text, bucket_name text, limits integer DEFAULT 100, levels integer DEFAULT 1, start_after text DEFAULT ''::text, sort_order text DEFAULT 'asc'::text, sort_column text DEFAULT 'name'::text, sort_column_after text DEFAULT ''::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, start_after_archived_at timestamp with time zone DEFAULT NULL::timestamp with time zone, start_after_version text DEFAULT ''::text, start_after_is_continuation boolean DEFAULT false) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $$
DECLARE
    v_sort_col text;
    v_sort_ord text;
    v_limit int;
BEGIN
    -- Cap limit to maximum of 1500 records
    v_limit := LEAST(coalesce(limits, 100), 1500);

    -- Validate and normalize sort_order
    v_sort_ord := lower(coalesce(sort_order, 'asc'));
    IF v_sort_ord NOT IN ('asc', 'desc') THEN
        v_sort_ord := 'asc';
    END IF;

    -- Validate and normalize sort_column
    v_sort_col := lower(coalesce(sort_column, 'name'));
    IF v_sort_col NOT IN ('name', 'updated_at', 'created_at') THEN
        v_sort_col := 'name';
    END IF;

    -- Route to appropriate implementation
    IF v_sort_col = 'name' THEN
        -- Use list_objects_with_delimiter for name sorting (most efficient: O(k * log n))
        RETURN QUERY
        SELECT
            split_part(l.name, '/', levels) AS key,
            l.name AS name,
            l.id,
            l.updated_at,
            l.created_at,
            l.last_accessed_at,
            l.metadata,
            l.version,
            l.archived_at,
            l.is_delete_marker,
            l.is_versioned
        FROM storage.list_objects_with_delimiter(
            bucket_name,
            coalesce(prefix, ''),
            '/',
            v_limit,
            CASE WHEN start_after_is_continuation THEN '' ELSE start_after END,
            CASE WHEN start_after_is_continuation THEN start_after ELSE '' END,
            v_sort_ord,
            noncurrent_versions,
            delete_markers,
            start_after_archived_at,
            start_after_version
        ) l;
    ELSE
        -- Use aggregation approach for timestamp sorting
        -- Not efficient for large datasets but supports correct pagination
        RETURN QUERY SELECT * FROM storage.search_by_timestamp(
            prefix, bucket_name, v_limit, levels, start_after,
            v_sort_ord, v_sort_col, sort_column_after,
            noncurrent_versions, delete_markers, start_after_version
        );
    END IF;
END;
$$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW; 
END;
$$;


--
-- Name: wake_lifecycle_state(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.wake_lifecycle_state() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
    IF TG_OP = 'INSERT' AND NEW.lifecycle_configuration IS NULL THEN
        RETURN NEW;
    END IF;

    PERFORM storage.reconcile_lifecycle_state(NEW.id, false);
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_log_entries; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.audit_log_entries (
    instance_id uuid,
    id uuid NOT NULL,
    payload json,
    created_at timestamp with time zone,
    ip_address character varying(64) DEFAULT ''::character varying NOT NULL
);


--
-- Name: TABLE audit_log_entries; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.audit_log_entries IS 'Auth: Audit trail for user actions.';


--
-- Name: custom_oauth_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.custom_oauth_providers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    provider_type text NOT NULL,
    identifier text NOT NULL,
    name text NOT NULL,
    client_id text NOT NULL,
    client_secret text NOT NULL,
    acceptable_client_ids text[] DEFAULT '{}'::text[] NOT NULL,
    scopes text[] DEFAULT '{}'::text[] NOT NULL,
    pkce_enabled boolean DEFAULT true NOT NULL,
    attribute_mapping jsonb DEFAULT '{}'::jsonb NOT NULL,
    authorization_params jsonb DEFAULT '{}'::jsonb NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    email_optional boolean DEFAULT false NOT NULL,
    issuer text,
    discovery_url text,
    skip_nonce_check boolean DEFAULT false NOT NULL,
    cached_discovery jsonb,
    discovery_cached_at timestamp with time zone,
    authorization_url text,
    token_url text,
    userinfo_url text,
    jwks_uri text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    custom_claims_allowlist text[] DEFAULT '{}'::text[] NOT NULL,
    client_auth_method text DEFAULT 'client_secret'::text NOT NULL,
    client_assertion_audience text,
    CONSTRAINT custom_oauth_providers_authorization_url_https CHECK (((authorization_url IS NULL) OR (authorization_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_authorization_url_length CHECK (((authorization_url IS NULL) OR (char_length(authorization_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_client_id_length CHECK (((char_length(client_id) >= 1) AND (char_length(client_id) <= 512))),
    CONSTRAINT custom_oauth_providers_discovery_url_length CHECK (((discovery_url IS NULL) OR (char_length(discovery_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_identifier_format CHECK ((identifier ~ '^[a-z0-9][a-z0-9:-]{0,48}[a-z0-9]$'::text)),
    CONSTRAINT custom_oauth_providers_issuer_length CHECK (((issuer IS NULL) OR ((char_length(issuer) >= 1) AND (char_length(issuer) <= 2048)))),
    CONSTRAINT custom_oauth_providers_jwks_uri_https CHECK (((jwks_uri IS NULL) OR (jwks_uri ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_jwks_uri_length CHECK (((jwks_uri IS NULL) OR (char_length(jwks_uri) <= 2048))),
    CONSTRAINT custom_oauth_providers_name_length CHECK (((char_length(name) >= 1) AND (char_length(name) <= 100))),
    CONSTRAINT custom_oauth_providers_oauth2_requires_endpoints CHECK (((provider_type <> 'oauth2'::text) OR ((authorization_url IS NOT NULL) AND (token_url IS NOT NULL) AND (userinfo_url IS NOT NULL)))),
    CONSTRAINT custom_oauth_providers_oidc_discovery_url_https CHECK (((provider_type <> 'oidc'::text) OR (discovery_url IS NULL) OR (discovery_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_oidc_issuer_https CHECK (((provider_type <> 'oidc'::text) OR (issuer IS NULL) OR (issuer ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_oidc_requires_issuer CHECK (((provider_type <> 'oidc'::text) OR (issuer IS NOT NULL))),
    CONSTRAINT custom_oauth_providers_provider_type_check CHECK ((provider_type = ANY (ARRAY['oauth2'::text, 'oidc'::text]))),
    CONSTRAINT custom_oauth_providers_token_url_https CHECK (((token_url IS NULL) OR (token_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_token_url_length CHECK (((token_url IS NULL) OR (char_length(token_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_userinfo_url_https CHECK (((userinfo_url IS NULL) OR (userinfo_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_userinfo_url_length CHECK (((userinfo_url IS NULL) OR (char_length(userinfo_url) <= 2048)))
);


--
-- Name: flow_state; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.flow_state (
    id uuid NOT NULL,
    user_id uuid,
    auth_code text,
    code_challenge_method auth.code_challenge_method,
    code_challenge text,
    provider_type text NOT NULL,
    provider_access_token text,
    provider_refresh_token text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    authentication_method text NOT NULL,
    auth_code_issued_at timestamp with time zone,
    invite_token text,
    referrer text,
    oauth_client_state_id uuid,
    linking_target_id uuid,
    email_optional boolean DEFAULT false NOT NULL
);


--
-- Name: TABLE flow_state; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.flow_state IS 'Stores metadata for all OAuth/SSO login flows';


--
-- Name: identities; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.identities (
    provider_id text NOT NULL,
    user_id uuid NOT NULL,
    identity_data jsonb NOT NULL,
    provider text NOT NULL,
    last_sign_in_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    email text GENERATED ALWAYS AS (lower((identity_data ->> 'email'::text))) STORED,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: TABLE identities; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.identities IS 'Auth: Stores identities associated to a user.';


--
-- Name: COLUMN identities.email; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.identities.email IS 'Auth: Email is a generated column that references the optional email property in the identity_data';


--
-- Name: instances; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.instances (
    id uuid NOT NULL,
    uuid uuid,
    raw_base_config text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: TABLE instances; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.instances IS 'Auth: Manages users across multiple sites.';


--
-- Name: mfa_amr_claims; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_amr_claims (
    session_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    authentication_method text NOT NULL,
    id uuid NOT NULL
);


--
-- Name: TABLE mfa_amr_claims; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_amr_claims IS 'auth: stores authenticator method reference claims for multi factor authentication';


--
-- Name: mfa_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_challenges (
    id uuid NOT NULL,
    factor_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    verified_at timestamp with time zone,
    ip_address inet NOT NULL,
    otp_code text,
    web_authn_session_data jsonb
);


--
-- Name: TABLE mfa_challenges; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_challenges IS 'auth: stores metadata about challenge requests made';


--
-- Name: mfa_factors; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_factors (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    friendly_name text,
    factor_type auth.factor_type NOT NULL,
    status auth.factor_status NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    secret text,
    phone text,
    last_challenged_at timestamp with time zone,
    web_authn_credential jsonb,
    web_authn_aaguid uuid,
    last_webauthn_challenge_data jsonb
);


--
-- Name: TABLE mfa_factors; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_factors IS 'auth: stores metadata about factors';


--
-- Name: COLUMN mfa_factors.last_webauthn_challenge_data; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.mfa_factors.last_webauthn_challenge_data IS 'Stores the latest WebAuthn challenge data including attestation/assertion for customer verification';


--
-- Name: mfa_recovery_code_sets; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_recovery_code_sets (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    mfa_factor_id uuid NOT NULL,
    failed_verification_count integer DEFAULT 0 NOT NULL,
    verification_locked_until timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT mfa_recovery_code_sets_failed_verification_count_check CHECK ((failed_verification_count >= 0))
);


--
-- Name: mfa_recovery_codes; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_recovery_codes (
    id uuid NOT NULL,
    mfa_recovery_code_set_id uuid NOT NULL,
    code_hash text NOT NULL,
    consumed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: oauth_authorizations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_authorizations (
    id uuid NOT NULL,
    authorization_id text NOT NULL,
    client_id uuid NOT NULL,
    user_id uuid,
    redirect_uri text NOT NULL,
    scope text NOT NULL,
    state text,
    resource text,
    code_challenge text,
    code_challenge_method auth.code_challenge_method,
    response_type auth.oauth_response_type DEFAULT 'code'::auth.oauth_response_type NOT NULL,
    status auth.oauth_authorization_status DEFAULT 'pending'::auth.oauth_authorization_status NOT NULL,
    authorization_code text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '00:03:00'::interval) NOT NULL,
    approved_at timestamp with time zone,
    nonce text,
    CONSTRAINT oauth_authorizations_authorization_code_length CHECK ((char_length(authorization_code) <= 255)),
    CONSTRAINT oauth_authorizations_code_challenge_length CHECK ((char_length(code_challenge) <= 128)),
    CONSTRAINT oauth_authorizations_expires_at_future CHECK ((expires_at > created_at)),
    CONSTRAINT oauth_authorizations_nonce_length CHECK ((char_length(nonce) <= 255)),
    CONSTRAINT oauth_authorizations_redirect_uri_length CHECK ((char_length(redirect_uri) <= 2048)),
    CONSTRAINT oauth_authorizations_resource_length CHECK ((char_length(resource) <= 2048)),
    CONSTRAINT oauth_authorizations_scope_length CHECK ((char_length(scope) <= 4096)),
    CONSTRAINT oauth_authorizations_state_length CHECK ((char_length(state) <= 4096))
);


--
-- Name: oauth_client_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_client_states (
    id uuid NOT NULL,
    provider_type text NOT NULL,
    code_verifier text,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: TABLE oauth_client_states; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.oauth_client_states IS 'Stores OAuth states for third-party provider authentication flows where Supabase acts as the OAuth client.';


--
-- Name: oauth_clients; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_clients (
    id uuid NOT NULL,
    client_secret_hash text,
    registration_type auth.oauth_registration_type NOT NULL,
    redirect_uris text NOT NULL,
    grant_types text NOT NULL,
    client_name text,
    client_uri text,
    logo_uri text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    client_type auth.oauth_client_type DEFAULT 'confidential'::auth.oauth_client_type NOT NULL,
    token_endpoint_auth_method text NOT NULL,
    CONSTRAINT oauth_clients_client_name_length CHECK ((char_length(client_name) <= 1024)),
    CONSTRAINT oauth_clients_client_uri_length CHECK ((char_length(client_uri) <= 2048)),
    CONSTRAINT oauth_clients_logo_uri_length CHECK ((char_length(logo_uri) <= 2048)),
    CONSTRAINT oauth_clients_token_endpoint_auth_method_check CHECK ((token_endpoint_auth_method = ANY (ARRAY['client_secret_basic'::text, 'client_secret_post'::text, 'none'::text])))
);


--
-- Name: oauth_consents; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_consents (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    client_id uuid NOT NULL,
    scopes text NOT NULL,
    granted_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_at timestamp with time zone,
    CONSTRAINT oauth_consents_revoked_after_granted CHECK (((revoked_at IS NULL) OR (revoked_at >= granted_at))),
    CONSTRAINT oauth_consents_scopes_length CHECK ((char_length(scopes) <= 2048)),
    CONSTRAINT oauth_consents_scopes_not_empty CHECK ((char_length(TRIM(BOTH FROM scopes)) > 0))
);


--
-- Name: one_time_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.one_time_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token_type auth.one_time_token_type NOT NULL,
    token_hash text NOT NULL,
    relates_to text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone,
    link_token_hash text,
    CONSTRAINT one_time_tokens_token_hash_check CHECK ((char_length(token_hash) > 0))
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.refresh_tokens (
    instance_id uuid,
    id bigint NOT NULL,
    token character varying(255),
    user_id character varying(255),
    revoked boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    parent character varying(255),
    session_id uuid
);


--
-- Name: TABLE refresh_tokens; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.refresh_tokens IS 'Auth: Store of tokens used to refresh JWT tokens once they expire.';


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: auth; Owner: -
--

CREATE SEQUENCE auth.refresh_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: -
--

ALTER SEQUENCE auth.refresh_tokens_id_seq OWNED BY auth.refresh_tokens.id;


--
-- Name: saml_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_providers (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    entity_id text NOT NULL,
    metadata_xml text NOT NULL,
    metadata_url text,
    attribute_mapping jsonb,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    name_id_format text,
    dedicated_scope boolean,
    CONSTRAINT "entity_id not empty" CHECK ((char_length(entity_id) > 0)),
    CONSTRAINT "metadata_url not empty" CHECK (((metadata_url = NULL::text) OR (char_length(metadata_url) > 0))),
    CONSTRAINT "metadata_xml not empty" CHECK ((char_length(metadata_xml) > 0))
);


--
-- Name: TABLE saml_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_providers IS 'Auth: Manages SAML Identity Provider connections.';


--
-- Name: saml_relay_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_relay_states (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    request_id text NOT NULL,
    for_email text,
    redirect_to text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    flow_state_id uuid,
    CONSTRAINT "request_id not empty" CHECK ((char_length(request_id) > 0))
);


--
-- Name: TABLE saml_relay_states; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_relay_states IS 'Auth: Contains SAML Relay State information for each Service Provider initiated login.';


--
-- Name: schema_migrations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.schema_migrations (
    version character varying(255) NOT NULL
);


--
-- Name: TABLE schema_migrations; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.schema_migrations IS 'Auth: Manages updates to the auth system.';


--
-- Name: scim_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.scim_tokens (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    token_hash text NOT NULL,
    prefix text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone,
    revoked_at timestamp with time zone,
    last_used_at timestamp with time zone,
    CONSTRAINT scim_tokens_expires_at_future CHECK (((expires_at IS NULL) OR (expires_at > created_at))),
    CONSTRAINT scim_tokens_revoked_after_created CHECK (((revoked_at IS NULL) OR (revoked_at >= created_at))),
    CONSTRAINT scim_tokens_token_hash_check CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))
);


--
-- Name: scim_users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.scim_users (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    user_id uuid,
    resource jsonb NOT NULL,
    user_name text GENERATED ALWAYS AS (lower((resource ->> 'userName'::text))) STORED NOT NULL,
    external_id text GENERATED ALWAYS AS ((resource ->> 'externalId'::text)) STORED,
    active boolean GENERATED ALWAYS AS (COALESCE(((resource ->> 'active'::text))::boolean, true)) STORED NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: sessions; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sessions (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    factor_id uuid,
    aal auth.aal_level,
    not_after timestamp with time zone,
    refreshed_at timestamp without time zone,
    user_agent text,
    ip inet,
    tag text,
    oauth_client_id uuid,
    refresh_token_hmac_key text,
    refresh_token_counter bigint,
    scopes text,
    CONSTRAINT sessions_scopes_length CHECK ((char_length(scopes) <= 4096))
);


--
-- Name: TABLE sessions; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sessions IS 'Auth: Stores session data associated to a user.';


--
-- Name: COLUMN sessions.not_after; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.not_after IS 'Auth: Not after is a nullable column that contains a timestamp after which the session should be regarded as expired.';


--
-- Name: COLUMN sessions.refresh_token_hmac_key; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.refresh_token_hmac_key IS 'Holds a HMAC-SHA256 key used to sign refresh tokens for this session.';


--
-- Name: COLUMN sessions.refresh_token_counter; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.refresh_token_counter IS 'Holds the ID (counter) of the last issued refresh token.';


--
-- Name: sso_domains; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_domains (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    domain text NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    CONSTRAINT "domain not empty" CHECK ((char_length(domain) > 0))
);


--
-- Name: TABLE sso_domains; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_domains IS 'Auth: Manages SSO email address domain mapping to an SSO Identity Provider.';


--
-- Name: sso_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_providers (
    id uuid NOT NULL,
    resource_id text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    disabled boolean,
    CONSTRAINT "resource_id not empty" CHECK (((resource_id = NULL::text) OR (char_length(resource_id) > 0)))
);


--
-- Name: TABLE sso_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_providers IS 'Auth: Manages SSO identity provider information; see saml_providers for SAML.';


--
-- Name: COLUMN sso_providers.resource_id; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sso_providers.resource_id IS 'Auth: Uniquely identifies a SSO provider according to a user-chosen resource ID (case insensitive), useful in infrastructure as code.';


--
-- Name: users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.users (
    instance_id uuid,
    id uuid NOT NULL,
    aud character varying(255),
    role character varying(255),
    email character varying(255),
    encrypted_password character varying(255),
    email_confirmed_at timestamp with time zone,
    invited_at timestamp with time zone,
    confirmation_token character varying(255),
    confirmation_sent_at timestamp with time zone,
    recovery_token character varying(255),
    recovery_sent_at timestamp with time zone,
    email_change_token_new character varying(255),
    email_change character varying(255),
    email_change_sent_at timestamp with time zone,
    last_sign_in_at timestamp with time zone,
    raw_app_meta_data jsonb,
    raw_user_meta_data jsonb,
    is_super_admin boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    phone text DEFAULT NULL::character varying,
    phone_confirmed_at timestamp with time zone,
    phone_change text DEFAULT ''::character varying,
    phone_change_token character varying(255) DEFAULT ''::character varying,
    phone_change_sent_at timestamp with time zone,
    confirmed_at timestamp with time zone GENERATED ALWAYS AS (LEAST(email_confirmed_at, phone_confirmed_at)) STORED,
    email_change_token_current character varying(255) DEFAULT ''::character varying,
    email_change_confirm_status smallint DEFAULT 0,
    banned_until timestamp with time zone,
    reauthentication_token character varying(255) DEFAULT ''::character varying,
    reauthentication_sent_at timestamp with time zone,
    is_sso_user boolean DEFAULT false NOT NULL,
    deleted_at timestamp with time zone,
    is_anonymous boolean DEFAULT false NOT NULL,
    CONSTRAINT users_email_change_confirm_status_check CHECK (((email_change_confirm_status >= 0) AND (email_change_confirm_status <= 2)))
);


--
-- Name: TABLE users; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.users IS 'Auth: Stores user login data within a secure schema.';


--
-- Name: COLUMN users.is_sso_user; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.users.is_sso_user IS 'Auth: Set this column to true when the account comes from SSO. These accounts can have duplicate emails.';


--
-- Name: webauthn_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.webauthn_challenges (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    challenge_type text NOT NULL,
    session_data jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    CONSTRAINT webauthn_challenges_challenge_type_check CHECK ((challenge_type = ANY (ARRAY['signup'::text, 'registration'::text, 'authentication'::text])))
);


--
-- Name: webauthn_credentials; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.webauthn_credentials (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    credential_id bytea NOT NULL,
    public_key bytea NOT NULL,
    attestation_type text DEFAULT ''::text NOT NULL,
    aaguid uuid,
    sign_count bigint DEFAULT 0 NOT NULL,
    transports jsonb DEFAULT '[]'::jsonb NOT NULL,
    backup_eligible boolean DEFAULT false NOT NULL,
    backed_up boolean DEFAULT false NOT NULL,
    friendly_name text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    last_used_at timestamp with time zone
);


--
-- Name: administrativo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.administrativo (
    id integer NOT NULL,
    ci_persona integer NOT NULL,
    cargo character varying(50)
);


--
-- Name: administrativo_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.administrativo ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.administrativo_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: asignacion_docente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.asignacion_docente (
    id integer NOT NULL,
    id_profesor integer NOT NULL,
    id_materia integer NOT NULL,
    id_curso integer NOT NULL,
    gestion integer NOT NULL
);


--
-- Name: asignacion_docente_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.asignacion_docente ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.asignacion_docente_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: asistencia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.asistencia (
    id integer NOT NULL,
    id_matricula integer NOT NULL,
    fecha date NOT NULL,
    estado character varying(20) NOT NULL
);


--
-- Name: asistencia_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.asistencia ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.asistencia_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: auditoria_matricula; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria_matricula (
    id integer NOT NULL,
    id_matricula integer NOT NULL,
    estado_anterior character varying(20),
    estado_nuevo character varying(20),
    id_curso_anterior integer,
    id_curso_nuevo integer,
    cambiado_en timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: auditoria_matricula_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.auditoria_matricula ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.auditoria_matricula_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: auditoria_nota; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria_nota (
    id integer NOT NULL,
    operacion character varying(10) NOT NULL,
    id_nota integer,
    id_matricula integer NOT NULL,
    id_asignacion_docente integer NOT NULL,
    trimestre integer NOT NULL,
    puntaje_anterior numeric(5,2),
    puntaje_nuevo numeric(5,2),
    cambiado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT auditoria_nota_operacion_check CHECK (((operacion)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying, 'DELETE'::character varying])::text[])))
);


--
-- Name: auditoria_nota_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.auditoria_nota ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.auditoria_nota_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: auditoria_pago; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria_pago (
    id integer NOT NULL,
    operacion character varying(10) NOT NULL,
    id_pago integer,
    id_matricula integer NOT NULL,
    fecha_pago date NOT NULL,
    monto numeric(10,2) NOT NULL,
    concepto character varying(100) NOT NULL,
    registrado_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT auditoria_pago_operacion_check CHECK (((operacion)::text = ANY ((ARRAY['INSERT'::character varying, 'DELETE'::character varying])::text[])))
);


--
-- Name: auditoria_pago_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.auditoria_pago ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.auditoria_pago_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: curso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.curso (
    id integer NOT NULL,
    turno character varying(20) NOT NULL,
    grado character varying(50) NOT NULL,
    nivel character varying(50) NOT NULL,
    paralelo character varying(10) NOT NULL
);


--
-- Name: curso_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.curso ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.curso_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: estudiante; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.estudiante (
    id integer NOT NULL,
    ci_persona integer NOT NULL,
    codigo_rude character varying(20) NOT NULL
);


--
-- Name: estudiante_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.estudiante ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.estudiante_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: horario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.horario (
    id integer NOT NULL,
    id_curso integer NOT NULL,
    id_asignacion_docente integer NOT NULL,
    dia_semana character varying(20) NOT NULL,
    periodo integer NOT NULL
);


--
-- Name: horario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.horario ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.horario_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: materia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.materia (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL
);


--
-- Name: materia_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.materia ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.materia_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: matricula; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.matricula (
    id integer NOT NULL,
    id_estudiante integer NOT NULL,
    id_curso integer NOT NULL,
    fecha_matricula date NOT NULL,
    gestion integer NOT NULL,
    estado character varying(20) DEFAULT 'Pendiente'::character varying
);


--
-- Name: matricula_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.matricula ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.matricula_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: nota; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.nota (
    id integer NOT NULL,
    id_matricula integer NOT NULL,
    id_asignacion_docente integer NOT NULL,
    trimestre integer NOT NULL,
    puntaje numeric(5,2) NOT NULL
);


--
-- Name: nota_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.nota ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.nota_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pago; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pago (
    id integer NOT NULL,
    id_matricula integer NOT NULL,
    concepto character varying(100) NOT NULL,
    monto numeric(10,2) NOT NULL,
    fecha_pago date NOT NULL
);


--
-- Name: pago_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pago ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.pago_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: persona; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.persona (
    ci integer NOT NULL,
    nombres character varying(100) NOT NULL,
    apellidos character varying(100) NOT NULL,
    telefono character varying(20),
    direccion character varying(255),
    fecha_nacimiento date,
    genero character varying
);


--
-- Name: profesor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profesor (
    id integer NOT NULL,
    ci_persona integer NOT NULL,
    especialidad character varying(100)
);


--
-- Name: profesor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.profesor ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.profesor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: rol; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rol (
    id integer NOT NULL,
    nombre_rol character varying(50) NOT NULL
);


--
-- Name: rol_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.rol ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.rol_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tutor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tutor (
    id integer NOT NULL,
    ci_persona integer NOT NULL
);


--
-- Name: tutor_estudiante; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tutor_estudiante (
    id integer NOT NULL,
    id_tutor integer NOT NULL,
    id_estudiante integer NOT NULL,
    parentesco character varying(50) NOT NULL
);


--
-- Name: tutor_estudiante_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tutor_estudiante ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tutor_estudiante_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tutor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tutor ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tutor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario (
    id integer NOT NULL,
    correo character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    ci_persona integer NOT NULL,
    id_rol integer NOT NULL
);


--
-- Name: usuario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.usuario ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.usuario_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: vista_asistencia_estudiante; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_asistencia_estudiante AS
 SELECT a.id AS id_asistencia,
    a.id_matricula,
    a.fecha,
    a.estado AS estado_asistencia,
    m.id_estudiante,
    m.id_curso,
    m.gestion,
    e.ci_persona AS ci_estudiante,
    e.codigo_rude,
    pe.nombres,
    pe.apellidos,
    concat(pe.nombres, ' ', pe.apellidos) AS nombre_completo
   FROM (((public.asistencia a
     JOIN public.matricula m ON ((a.id_matricula = m.id)))
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona pe ON ((e.ci_persona = pe.ci)));


--
-- Name: vista_asistencia_estudiante_tutor; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_asistencia_estudiante_tutor AS
 SELECT a.id AS id_asistencia,
    a.id_matricula,
    a.fecha,
    (EXTRACT(year FROM a.fecha))::integer AS anio,
    (EXTRACT(month FROM a.fecha))::integer AS mes,
    (EXTRACT(day FROM a.fecha))::integer AS dia,
    initcap(TRIM(BOTH FROM a.estado)) AS estado_asistencia,
    m.id_estudiante,
    m.id_curso,
    m.gestion,
    e.ci_persona AS ci_estudiante,
    e.codigo_rude,
    pe.nombres AS nombres_estudiante,
    pe.apellidos AS apellidos_estudiante,
    concat(pe.nombres, ' ', pe.apellidos) AS nombre_completo_estudiante,
    te.id_tutor,
    te.parentesco,
    t.ci_persona AS ci_tutor,
    c.turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° "', c.paralelo, '" de ', initcap(TRIM(BOTH FROM c.grado))) AS curso_completo
   FROM ((((((public.asistencia a
     JOIN public.matricula m ON ((a.id_matricula = m.id)))
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona pe ON ((e.ci_persona = pe.ci)))
     LEFT JOIN public.tutor_estudiante te ON ((te.id_estudiante = e.id)))
     LEFT JOIN public.tutor t ON ((te.id_tutor = t.id)))
     LEFT JOIN public.curso c ON ((m.id_curso = c.id)));


--
-- Name: vista_asistencias_curso; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_asistencias_curso AS
 SELECT a.id AS id_asistencia,
    a.id_matricula,
    m.id_estudiante,
    m.id_curso,
    m.gestion,
    e.ci_persona,
    e.codigo_rude,
    p.nombres,
    p.apellidos,
    concat(p.apellidos, ', ', p.nombres) AS nombre_completo,
    a.fecha,
    (EXTRACT(year FROM a.fecha))::integer AS anio,
    (EXTRACT(month FROM a.fecha))::integer AS mes,
    (EXTRACT(day FROM a.fecha))::integer AS dia,
    a.estado
   FROM (((public.asistencia a
     JOIN public.matricula m ON ((a.id_matricula = m.id)))
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona p ON ((e.ci_persona = p.ci)));


--
-- Name: vista_asistencias_curso_administrativo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_asistencias_curso_administrativo AS
 SELECT m.id_curso,
    m.id AS id_matricula,
    m.gestion,
    e.id AS id_estudiante,
    p.ci AS ci_estudiante,
        CASE
            WHEN ((NULLIF(TRIM(BOTH FROM p.apellidos), ''::text) IS NOT NULL) AND (NULLIF(TRIM(BOTH FROM p.nombres), ''::text) IS NOT NULL)) THEN ((TRIM(BOTH FROM p.apellidos) || ', '::text) || TRIM(BOTH FROM p.nombres))
            ELSE COALESCE(NULLIF(TRIM(BOTH FROM p.apellidos), ''::text), NULLIF(TRIM(BOTH FROM p.nombres), ''::text), '—'::text)
        END AS nombre_completo,
    a.id AS id_asistencia,
    a.fecha,
    (EXTRACT(year FROM a.fecha))::integer AS anio,
    (EXTRACT(month FROM a.fecha))::integer AS mes,
    (EXTRACT(day FROM a.fecha))::integer AS dia,
    a.estado
   FROM (((public.matricula m
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona p ON ((e.ci_persona = p.ci)))
     LEFT JOIN public.asistencia a ON ((a.id_matricula = m.id)));


--
-- Name: vista_clases_info_estudiantes_profesor; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_clases_info_estudiantes_profesor AS
 SELECT ad.id AS id_asignacion_docente,
    pr.id AS id_profesor,
    pr.ci_persona,
    m.id AS id_materia,
    m.nombre AS materia,
    c.id AS id_curso,
    initcap(TRIM(BOTH FROM c.turno)) AS turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° ',
        CASE
            WHEN (lower(TRIM(BOTH FROM c.grado)) = 'primaria'::text) THEN 'Prim.'::character varying
            WHEN (lower(TRIM(BOTH FROM c.grado)) = 'secundaria'::text) THEN 'Sec.'::character varying
            ELSE c.grado
        END, ' ', c.paralelo) AS curso_etiqueta,
    ad.gestion
   FROM (((public.asignacion_docente ad
     JOIN public.profesor pr ON ((ad.id_profesor = pr.id)))
     JOIN public.materia m ON ((ad.id_materia = m.id)))
     JOIN public.curso c ON ((ad.id_curso = c.id)));


--
-- Name: vista_clases_notas_profesor; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_clases_notas_profesor AS
 SELECT ad.id AS id_asignacion_docente,
    pr.id AS id_profesor,
    pr.ci_persona,
    m.id AS id_materia,
    m.nombre AS materia,
    c.id AS id_curso,
    initcap(TRIM(BOTH FROM c.turno)) AS turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° ',
        CASE
            WHEN (lower(TRIM(BOTH FROM c.grado)) = 'primaria'::text) THEN 'Prim.'::character varying
            WHEN (lower(TRIM(BOTH FROM c.grado)) = 'secundaria'::text) THEN 'Sec.'::character varying
            ELSE c.grado
        END, ' ', c.paralelo) AS curso_etiqueta,
    ad.gestion
   FROM (((public.asignacion_docente ad
     JOIN public.profesor pr ON ((ad.id_profesor = pr.id)))
     JOIN public.materia m ON ((ad.id_materia = m.id)))
     JOIN public.curso c ON ((ad.id_curso = c.id)));


--
-- Name: vista_clases_profesor; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_clases_profesor AS
 SELECT ad.id AS id_asignacion_docente,
    pr.id AS id_profesor,
    pr.ci_persona,
    m.id AS id_materia,
    m.nombre AS materia,
    c.id AS id_curso,
    initcap(TRIM(BOTH FROM c.turno)) AS turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° ',
        CASE
            WHEN (lower(TRIM(BOTH FROM c.grado)) = 'primaria'::text) THEN 'Prim.'::character varying
            WHEN (lower(TRIM(BOTH FROM c.grado)) = 'secundaria'::text) THEN 'Sec.'::character varying
            ELSE c.grado
        END, ' ', c.paralelo) AS curso_etiqueta,
    ad.gestion
   FROM (((public.asignacion_docente ad
     JOIN public.profesor pr ON ((ad.id_profesor = pr.id)))
     JOIN public.materia m ON ((ad.id_materia = m.id)))
     JOIN public.curso c ON ((ad.id_curso = c.id)));


--
-- Name: vista_estudiantes_asistencia_fecha; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_estudiantes_asistencia_fecha AS
 SELECT m.id AS id_matricula,
    m.id_estudiante,
    m.id_curso,
    m.gestion,
    m.estado AS estado_matricula,
    e.ci_persona,
    e.codigo_rude,
    p.nombres,
    p.apellidos,
    concat(p.apellidos, ', ', p.nombres) AS nombre_completo,
    a.id AS id_asistencia,
    a.fecha,
    a.estado AS estado_asistencia
   FROM (((public.matricula m
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona p ON ((e.ci_persona = p.ci)))
     LEFT JOIN public.asistencia a ON ((a.id_matricula = m.id)));


--
-- Name: vista_estudiantes_notas_trimestre; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_estudiantes_notas_trimestre AS
 SELECT m.id AS id_matricula,
    m.id_estudiante,
    m.id_curso,
    m.gestion,
    e.ci_persona,
    e.codigo_rude,
    p.nombres,
    p.apellidos,
    concat(p.apellidos, ', ', p.nombres) AS nombre_completo,
    n.id AS id_nota,
    n.id_asignacion_docente,
    n.trimestre,
    n.puntaje
   FROM (((public.matricula m
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona p ON ((e.ci_persona = p.ci)))
     LEFT JOIN public.nota n ON ((n.id_matricula = m.id)));


--
-- Name: vista_horario_estudiante; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_horario_estudiante AS
 SELECT h.id AS id_horario,
    h.id_curso,
    h.id_asignacion_docente,
    h.dia_semana,
    h.periodo,
    c.turno,
    c.grado,
    c.nivel,
    c.paralelo,
    ad.id_profesor,
    ad.id_materia,
    ad.gestion,
    mat.nombre AS nombre_materia,
    concat(pe_prof.nombres, ' ', pe_prof.apellidos) AS nombre_profesor,
    m.id AS id_matricula,
    m.id_estudiante,
    e.ci_persona AS ci_estudiante
   FROM (((((((public.horario h
     JOIN public.curso c ON ((h.id_curso = c.id)))
     JOIN public.asignacion_docente ad ON ((h.id_asignacion_docente = ad.id)))
     JOIN public.materia mat ON ((ad.id_materia = mat.id)))
     LEFT JOIN public.profesor pr ON ((ad.id_profesor = pr.id)))
     LEFT JOIN public.persona pe_prof ON ((pr.ci_persona = pe_prof.ci)))
     JOIN public.matricula m ON (((m.id_curso = c.id) AND (m.gestion = ad.gestion))))
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)));


--
-- Name: vista_horario_estudiante_tutor; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_horario_estudiante_tutor AS
 SELECT h.id AS id_horario,
    h.id_curso,
    h.id_asignacion_docente,
    initcap(TRIM(BOTH FROM h.dia_semana)) AS dia_semana,
    h.periodo,
    initcap(TRIM(BOTH FROM c.turno)) AS turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° "', c.paralelo, '" de ', initcap(TRIM(BOTH FROM c.grado))) AS curso_completo,
    ad.id_profesor,
    ad.id_materia,
    ad.gestion,
    mat.nombre AS nombre_materia,
    pprof.nombres AS nombres_profesor,
    pprof.apellidos AS apellidos_profesor,
    concat(pprof.nombres, ' ', pprof.apellidos) AS nombre_profesor,
    m.id AS id_matricula,
    e.id AS id_estudiante,
    e.ci_persona AS ci_estudiante,
    pest.nombres AS nombres_estudiante,
    pest.apellidos AS apellidos_estudiante,
    concat(pest.nombres, ' ', pest.apellidos) AS nombre_completo_estudiante,
    te.id_tutor,
    te.parentesco,
    t.ci_persona AS ci_tutor
   FROM ((((((((((public.horario h
     JOIN public.curso c ON ((h.id_curso = c.id)))
     JOIN public.asignacion_docente ad ON ((h.id_asignacion_docente = ad.id)))
     LEFT JOIN public.materia mat ON ((ad.id_materia = mat.id)))
     LEFT JOIN public.profesor prof ON ((ad.id_profesor = prof.id)))
     LEFT JOIN public.persona pprof ON ((prof.ci_persona = pprof.ci)))
     JOIN public.matricula m ON (((m.id_curso = c.id) AND (m.gestion = ad.gestion))))
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona pest ON ((e.ci_persona = pest.ci)))
     LEFT JOIN public.tutor_estudiante te ON ((te.id_estudiante = e.id)))
     LEFT JOIN public.tutor t ON ((te.id_tutor = t.id)));


--
-- Name: vista_horario_profesor; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_horario_profesor AS
 SELECT h.id AS id_horario,
    pr.id AS id_profesor,
    pr.ci_persona,
    m.id AS id_materia,
    m.nombre AS materia,
    c.id AS id_curso,
    lower(TRIM(BOTH FROM c.turno)) AS turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° ',
        CASE
            WHEN (lower(TRIM(BOTH FROM c.grado)) = 'primaria'::text) THEN 'Prim.'::character varying
            WHEN (lower(TRIM(BOTH FROM c.grado)) = 'secundaria'::text) THEN 'Sec.'::character varying
            ELSE c.grado
        END, ' ', c.paralelo) AS curso_etiqueta,
    ad.gestion,
    initcap(TRIM(BOTH FROM h.dia_semana)) AS dia_semana,
    h.periodo
   FROM ((((public.horario h
     JOIN public.asignacion_docente ad ON ((h.id_asignacion_docente = ad.id)))
     JOIN public.profesor pr ON ((ad.id_profesor = pr.id)))
     JOIN public.materia m ON ((ad.id_materia = m.id)))
     JOIN public.curso c ON ((h.id_curso = c.id)));


--
-- Name: vista_informacion_curso_administrativo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_informacion_curso_administrativo AS
 WITH tutor_principal_por_estudiante AS (
         SELECT DISTINCT ON (te.id_estudiante) te.id_estudiante,
            t.ci_persona AS ci_tutor,
            te.parentesco
           FROM (public.tutor_estudiante te
             JOIN public.tutor t ON ((te.id_tutor = t.id)))
          ORDER BY te.id_estudiante, te.id
        ), estudiantes_matriculados AS (
         SELECT DISTINCT ON (m.id_curso, e.id) m.id_curso,
            e.id AS id_estudiante,
            p_est.ci AS ci_estudiante,
            p_est.nombres AS nombres_estudiante,
            p_est.apellidos AS apellidos_estudiante,
            p_est.direccion AS direccion_estudiante,
            p_est.telefono AS telefono_estudiante,
            tp.ci_tutor,
            p_tut.nombres AS nombres_tutor,
            p_tut.apellidos AS apellidos_tutor,
            p_tut.telefono AS telefono_tutor,
            tp.parentesco
           FROM ((((public.matricula m
             JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
             JOIN public.persona p_est ON ((e.ci_persona = p_est.ci)))
             LEFT JOIN tutor_principal_por_estudiante tp ON ((tp.id_estudiante = e.id)))
             LEFT JOIN public.persona p_tut ON ((tp.ci_tutor = p_tut.ci)))
          ORDER BY m.id_curso, e.id, m.gestion DESC, m.id DESC
        )
 SELECT c.id AS id_curso,
    c.nivel,
    c.paralelo,
    c.grado,
    c.turno,
    em.id_estudiante,
    em.ci_estudiante,
        CASE
            WHEN ((NULLIF(TRIM(BOTH FROM em.apellidos_estudiante), ''::text) IS NOT NULL) AND (NULLIF(TRIM(BOTH FROM em.nombres_estudiante), ''::text) IS NOT NULL)) THEN ((TRIM(BOTH FROM em.apellidos_estudiante) || ', '::text) || TRIM(BOTH FROM em.nombres_estudiante))
            ELSE COALESCE(NULLIF(TRIM(BOTH FROM em.apellidos_estudiante), ''::text), NULLIF(TRIM(BOTH FROM em.nombres_estudiante), ''::text), '—'::text)
        END AS nombre_estudiante,
    COALESCE(NULLIF(TRIM(BOTH FROM em.direccion_estudiante), ''::text), '—'::text) AS dir_estudiante,
    COALESCE(NULLIF(TRIM(BOTH FROM em.telefono_estudiante), ''::text), '—'::text) AS telf_estudiante,
        CASE
            WHEN ((NULLIF(TRIM(BOTH FROM em.apellidos_tutor), ''::text) IS NOT NULL) AND (NULLIF(TRIM(BOTH FROM em.nombres_tutor), ''::text) IS NOT NULL)) THEN ((TRIM(BOTH FROM em.apellidos_tutor) || ', '::text) || TRIM(BOTH FROM em.nombres_tutor))
            ELSE COALESCE(NULLIF(TRIM(BOTH FROM em.apellidos_tutor), ''::text), NULLIF(TRIM(BOTH FROM em.nombres_tutor), ''::text), '—'::text)
        END AS nombre_tutor,
    COALESCE(NULLIF(TRIM(BOTH FROM em.telefono_tutor), ''::text), '—'::text) AS telf_tutor,
    COALESCE(NULLIF(TRIM(BOTH FROM em.parentesco), ''::text), '—'::text) AS relacion
   FROM (public.curso c
     LEFT JOIN estudiantes_matriculados em ON ((em.id_curso = c.id)))
  ORDER BY c.id, em.apellidos_estudiante, em.nombres_estudiante;


--
-- Name: vista_informacion_estudiantes_curso; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_informacion_estudiantes_curso AS
 SELECT m.id AS id_matricula,
    m.id_estudiante,
    m.id_curso,
    m.gestion,
    e.ci_persona AS ci_estudiante,
    e.codigo_rude,
    pe.nombres AS nombres_estudiante,
    pe.apellidos AS apellidos_estudiante,
    concat(pe.apellidos, ', ', pe.nombres) AS nombre_estudiante,
    pe.direccion AS direccion_estudiante,
    pe.telefono AS telefono_estudiante,
    te.id AS id_tutor_estudiante,
    te.id_tutor,
    t.ci_persona AS ci_tutor,
    pt.nombres AS nombres_tutor,
    pt.apellidos AS apellidos_tutor,
    concat(pt.nombres, ' ', pt.apellidos) AS nombre_tutor,
    pt.telefono AS telefono_tutor,
    te.parentesco AS relacion_tutor_estudiante
   FROM (((((public.matricula m
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona pe ON ((e.ci_persona = pe.ci)))
     LEFT JOIN public.tutor_estudiante te ON ((te.id_estudiante = e.id)))
     LEFT JOIN public.tutor t ON ((te.id_tutor = t.id)))
     LEFT JOIN public.persona pt ON ((t.ci_persona = pt.ci)));


--
-- Name: vista_matricula_estudiante; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_matricula_estudiante AS
 SELECT m.id AS id_matricula,
    m.id_estudiante,
    m.id_curso,
    m.fecha_matricula,
    m.gestion,
    m.estado AS estado_matricula,
    e.ci_persona AS ci_estudiante,
    e.codigo_rude,
    pe.nombres,
    pe.apellidos,
    concat(pe.nombres, ' ', pe.apellidos) AS nombre_completo,
    c.turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° de ', initcap(TRIM(BOTH FROM c.grado)), ' ("', c.paralelo, '")') AS curso_completo
   FROM (((public.matricula m
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona pe ON ((e.ci_persona = pe.ci)))
     LEFT JOIN public.curso c ON ((m.id_curso = c.id)));


--
-- Name: vista_matricula_estudiante_tutor; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_matricula_estudiante_tutor AS
 SELECT m.id AS id_matricula,
    m.id_estudiante,
    m.id_curso,
    m.fecha_matricula,
    m.gestion,
    m.estado AS estado_matricula,
    e.ci_persona AS ci_estudiante,
    e.codigo_rude,
    pe.nombres AS nombres_estudiante,
    pe.apellidos AS apellidos_estudiante,
    concat(pe.nombres, ' ', pe.apellidos) AS nombre_completo_estudiante,
    te.id_tutor,
    te.parentesco,
    t.ci_persona AS ci_tutor,
    initcap(TRIM(BOTH FROM c.turno)) AS turno,
    initcap(TRIM(BOTH FROM c.grado)) AS nivel_grado,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° de ', initcap(TRIM(BOTH FROM c.grado)), ' ("', c.paralelo, '")') AS curso_formateado
   FROM (((((public.matricula m
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona pe ON ((e.ci_persona = pe.ci)))
     LEFT JOIN public.tutor_estudiante te ON ((te.id_estudiante = e.id)))
     LEFT JOIN public.tutor t ON ((te.id_tutor = t.id)))
     LEFT JOIN public.curso c ON ((m.id_curso = c.id)));


--
-- Name: vista_matriculas_sin_pagar_administrativo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_matriculas_sin_pagar_administrativo AS
 WITH gestion_objetivo AS (
         SELECT COALESCE(( SELECT DISTINCT matricula.gestion
                   FROM public.matricula
                  WHERE ((lower(TRIM(BOTH FROM COALESCE(matricula.estado, ''::character varying))) <> ALL (ARRAY['pagada'::text, 'pagado'::text, 'cancelado'::text])) AND (matricula.gestion = (EXTRACT(year FROM CURRENT_DATE))::integer))
                 LIMIT 1), ( SELECT max(matricula.gestion) AS max
                   FROM public.matricula
                  WHERE (lower(TRIM(BOTH FROM COALESCE(matricula.estado, ''::character varying))) <> ALL (ARRAY['pagada'::text, 'pagado'::text, 'cancelado'::text]))), (EXTRACT(year FROM CURRENT_DATE))::integer) AS gestion
        ), meses_transcurridos AS (
         SELECT GREATEST(1, LEAST(10,
                CASE
                    WHEN ((EXTRACT(month FROM CURRENT_DATE))::integer < 2) THEN 1
                    WHEN ((EXTRACT(month FROM CURRENT_DATE))::integer > 11) THEN 10
                    ELSE ((EXTRACT(month FROM CURRENT_DATE))::integer - 1)
                END)) AS meses_esperados
        ), pagos_por_matricula AS (
         SELECT pago.id_matricula,
            COALESCE(sum(pago.monto), (0)::numeric) AS total_pagado
           FROM public.pago
          GROUP BY pago.id_matricula
        ), tutor_principal_por_estudiante AS (
         SELECT DISTINCT ON (te.id_estudiante) te.id_estudiante,
            t.ci_persona AS ci_tutor
           FROM (public.tutor_estudiante te
             JOIN public.tutor t ON ((te.id_tutor = t.id)))
          ORDER BY te.id_estudiante, te.id
        )
 SELECT m.id AS id_matricula,
    m.gestion,
    m.estado,
    e.ci_persona AS ci_estudiante,
    c.nivel,
    COALESCE(NULLIF(upper(TRIM(BOTH FROM c.paralelo)), ''::text), '—'::text) AS paralelo,
    c.grado,
    c.turno,
    GREATEST(1, LEAST(10, (mt.meses_esperados - (floor((COALESCE(pm.total_pagado, (0)::numeric) / 1000.00)))::integer))) AS matriculas_acumuladas,
        CASE
            WHEN (LEAST(10, GREATEST(0, (floor((COALESCE(pm.total_pagado, (0)::numeric) / 1000.00)))::integer)) >= 10) THEN 'Al día'::text
            ELSE (ARRAY['Febrero'::text, 'Marzo'::text, 'Abril'::text, 'Mayo'::text, 'Junio'::text, 'Julio'::text, 'Agosto'::text, 'Septiembre'::text, 'Octubre'::text, 'Noviembre'::text])[(LEAST(10, GREATEST(0, (floor((COALESCE(pm.total_pagado, (0)::numeric) / 1000.00)))::integer)) + 1)]
        END AS debe_desde,
    COALESCE(NULLIF(TRIM(BOTH FROM p_tut.telefono), ''::text), '—'::text) AS telefono_tutor
   FROM (((((((public.matricula m
     CROSS JOIN gestion_objetivo go)
     CROSS JOIN meses_transcurridos mt)
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     LEFT JOIN public.curso c ON ((m.id_curso = c.id)))
     LEFT JOIN pagos_por_matricula pm ON ((pm.id_matricula = m.id)))
     LEFT JOIN tutor_principal_por_estudiante tp ON ((tp.id_estudiante = e.id)))
     LEFT JOIN public.persona p_tut ON ((tp.ci_tutor = p_tut.ci)))
  WHERE ((m.gestion = go.gestion) AND (lower(TRIM(BOTH FROM COALESCE(m.estado, ''::character varying))) <> ALL (ARRAY['pagada'::text, 'pagado'::text, 'cancelado'::text])))
  ORDER BY m.id;


--
-- Name: vista_notas_curso_administrativo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_notas_curso_administrativo AS
 WITH promedio_por_matricula_y_asignacion AS (
         SELECT n.id_matricula,
            n.id_asignacion_docente,
            avg(n.puntaje) AS promedio_materia
           FROM public.nota n
          GROUP BY n.id_matricula, n.id_asignacion_docente
        ), reprobados_por_asignacion AS (
         SELECT ad_1.id_curso,
            ad_1.id AS id_asignacion,
            (count(DISTINCT m.id_estudiante))::integer AS reprobados_materia
           FROM ((public.asignacion_docente ad_1
             JOIN promedio_por_matricula_y_asignacion pma ON ((pma.id_asignacion_docente = ad_1.id)))
             JOIN public.matricula m ON (((m.id = pma.id_matricula) AND (m.id_curso = ad_1.id_curso))))
          WHERE (pma.promedio_materia < (51)::numeric)
          GROUP BY ad_1.id_curso, ad_1.id
        ), reprobados_por_curso AS (
         SELECT ad_1.id_curso,
            (count(DISTINCT m.id_estudiante))::integer AS total_reprobados_curso
           FROM ((public.asignacion_docente ad_1
             JOIN promedio_por_matricula_y_asignacion pma ON ((pma.id_asignacion_docente = ad_1.id)))
             JOIN public.matricula m ON (((m.id = pma.id_matricula) AND (m.id_curso = ad_1.id_curso))))
          WHERE (pma.promedio_materia < (51)::numeric)
          GROUP BY ad_1.id_curso
        )
 SELECT c.id AS id_curso,
    c.nivel,
    c.paralelo,
    c.grado,
    c.turno,
    COALESCE(rpc.total_reprobados_curso, 0) AS total_reprobados_curso,
    ad.id AS id_asignacion,
    ad.id_materia,
    COALESCE(NULLIF(TRIM(BOTH FROM mat.nombre), ''::text), '—'::text) AS materia,
    COALESCE(NULLIF(TRIM(BOTH FROM concat_ws(' '::text, NULLIF(TRIM(BOTH FROM p.nombres), ''::text), NULLIF(TRIM(BOTH FROM p.apellidos), ''::text))), ''::text), '—'::text) AS profesor,
    COALESCE(rpa.reprobados_materia, 0) AS reprobados,
    ad.gestion
   FROM ((((((public.curso c
     LEFT JOIN public.asignacion_docente ad ON ((ad.id_curso = c.id)))
     LEFT JOIN public.materia mat ON ((ad.id_materia = mat.id)))
     LEFT JOIN public.profesor pr ON ((ad.id_profesor = pr.id)))
     LEFT JOIN public.persona p ON ((pr.ci_persona = p.ci)))
     LEFT JOIN reprobados_por_asignacion rpa ON (((rpa.id_curso = c.id) AND (rpa.id_asignacion = ad.id))))
     LEFT JOIN reprobados_por_curso rpc ON ((rpc.id_curso = c.id)))
  ORDER BY c.id, mat.nombre, ad.id;


--
-- Name: vista_notas_curso_asignacion; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_notas_curso_asignacion AS
 SELECT m.id AS id_matricula,
    m.id_estudiante,
    m.id_curso,
    m.gestion,
    e.ci_persona,
    e.codigo_rude,
    p.nombres,
    p.apellidos,
    concat(p.apellidos, ', ', p.nombres) AS nombre_completo,
    n.id AS id_nota,
    n.id_asignacion_docente,
    n.trimestre,
    n.puntaje
   FROM (((public.matricula m
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona p ON ((e.ci_persona = p.ci)))
     LEFT JOIN public.nota n ON ((n.id_matricula = m.id)));


--
-- Name: vista_notas_estudiante; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_notas_estudiante AS
 SELECT n.id AS id_nota,
    n.id_matricula,
    n.id_asignacion_docente,
    n.trimestre,
    n.puntaje,
    m.id_estudiante,
    m.id_curso,
    m.gestion,
    e.ci_persona AS ci_estudiante,
    e.codigo_rude,
    pe.nombres,
    pe.apellidos,
    concat(pe.nombres, ' ', pe.apellidos) AS nombre_completo,
    ad.id_profesor,
    ad.id_materia,
    mat.nombre AS nombre_materia,
    c.turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° "', c.paralelo, '" de ', initcap(TRIM(BOTH FROM c.grado))) AS curso_completo
   FROM ((((((public.nota n
     JOIN public.matricula m ON ((n.id_matricula = m.id)))
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona pe ON ((e.ci_persona = pe.ci)))
     JOIN public.asignacion_docente ad ON ((n.id_asignacion_docente = ad.id)))
     JOIN public.materia mat ON ((ad.id_materia = mat.id)))
     LEFT JOIN public.curso c ON ((m.id_curso = c.id)));


--
-- Name: vista_notas_estudiante_tutor; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_notas_estudiante_tutor AS
 SELECT n.id AS id_nota,
    n.trimestre,
    n.puntaje,
    m.id AS id_matricula,
    m.gestion,
    m.id_curso,
    e.id AS id_estudiante,
    e.ci_persona AS ci_estudiante,
    e.codigo_rude,
    pe.nombres AS nombres_estudiante,
    pe.apellidos AS apellidos_estudiante,
    concat(pe.nombres, ' ', pe.apellidos) AS nombre_completo_estudiante,
    te.id_tutor,
    te.parentesco,
    t.ci_persona AS ci_tutor,
    c.turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° "', c.paralelo, '" de ', initcap(TRIM(BOTH FROM c.grado))) AS curso_completo,
    ad.id AS id_asignacion_docente,
    mat.id AS id_materia,
    mat.nombre AS nombre_materia
   FROM ((((((((public.nota n
     JOIN public.matricula m ON ((n.id_matricula = m.id)))
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona pe ON ((e.ci_persona = pe.ci)))
     LEFT JOIN public.tutor_estudiante te ON ((te.id_estudiante = e.id)))
     LEFT JOIN public.tutor t ON ((te.id_tutor = t.id)))
     LEFT JOIN public.curso c ON ((m.id_curso = c.id)))
     LEFT JOIN public.asignacion_docente ad ON ((n.id_asignacion_docente = ad.id)))
     LEFT JOIN public.materia mat ON ((ad.id_materia = mat.id)));


--
-- Name: vista_perfil_estudiante_tutor; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_perfil_estudiante_tutor AS
 SELECT e.id AS id_estudiante,
    e.ci_persona,
    e.codigo_rude,
    p.nombres,
    p.apellidos,
    p.telefono,
    p.direccion,
    p.fecha_nacimiento,
    p.genero,
    te.id_tutor,
    te.parentesco,
    t.ci_persona AS ci_tutor,
    m.id AS id_matricula,
    m.gestion,
    m.estado AS estado_matricula,
    c.id AS id_curso,
    initcap(TRIM(BOTH FROM c.turno)) AS turno,
    c.grado,
    c.nivel,
    c.paralelo,
    concat(c.nivel, '° "', c.paralelo, '" de ', initcap(TRIM(BOTH FROM c.grado))) AS curso_completo
   FROM (((((public.estudiante e
     JOIN public.persona p ON ((e.ci_persona = p.ci)))
     LEFT JOIN public.tutor_estudiante te ON ((te.id_estudiante = e.id)))
     LEFT JOIN public.tutor t ON ((te.id_tutor = t.id)))
     LEFT JOIN public.matricula m ON ((m.id_estudiante = e.id)))
     LEFT JOIN public.curso c ON ((m.id_curso = c.id)));


--
-- Name: vista_perfil_tutor_estudiantes; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_perfil_tutor_estudiantes AS
 SELECT t.id AS id_tutor,
    t.ci_persona AS ci_tutor,
    pt.nombres AS nombres_tutor,
    pt.apellidos AS apellidos_tutor,
    pt.telefono AS telefono_tutor,
    pt.direccion AS direccion_tutor,
    te.id AS id_tutor_estudiante,
    te.id_estudiante,
    te.parentesco,
    e.ci_persona AS ci_estudiante,
    e.codigo_rude,
    pe.nombres AS nombres_estudiante,
    pe.apellidos AS apellidos_estudiante
   FROM ((((public.tutor t
     JOIN public.persona pt ON ((t.ci_persona = pt.ci)))
     LEFT JOIN public.tutor_estudiante te ON ((te.id_tutor = t.id)))
     LEFT JOIN public.estudiante e ON ((te.id_estudiante = e.id)))
     LEFT JOIN public.persona pe ON ((e.ci_persona = pe.ci)));


--
-- Name: vista_reporte_cursos_administrativo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_reporte_cursos_administrativo AS
 SELECT id,
    nivel,
        CASE regexp_replace(COALESCE(TRIM(BOTH FROM nivel), ''::text), '\D'::text, ''::text, 'g'::text)
            WHEN '1'::text THEN '1ro'::text
            WHEN '2'::text THEN '2do'::text
            WHEN '3'::text THEN '3ro'::text
            WHEN '4'::text THEN '4to'::text
            WHEN '5'::text THEN '5to'::text
            WHEN '6'::text THEN '6to'::text
            ELSE COALESCE(NULLIF(TRIM(BOTH FROM nivel), ''::text), '—'::text)
        END AS curso_visible,
    COALESCE(NULLIF(upper(TRIM(BOTH FROM paralelo)), ''::text), '—'::text) AS paralelo,
    COALESCE(NULLIF(TRIM(BOTH FROM grado), ''::text), ''::text) AS grado,
        CASE
            WHEN (NULLIF(TRIM(BOTH FROM grado), ''::text) IS NULL) THEN '—'::text
            ELSE initcap(lower(TRIM(BOTH FROM grado)))
        END AS grado_visible,
    COALESCE(NULLIF(TRIM(BOTH FROM turno), ''::text), ''::text) AS turno,
        CASE
            WHEN (NULLIF(TRIM(BOTH FROM turno), ''::text) IS NULL) THEN '—'::text
            ELSE initcap(lower(TRIM(BOTH FROM turno)))
        END AS turno_visible
   FROM public.curso c
  ORDER BY id;


--
-- Name: vista_reporte_general_administrativo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_reporte_general_administrativo AS
 WITH promedio_por_materia AS (
         SELECT nota.id_matricula,
            nota.id_asignacion_docente,
            avg(nota.puntaje) AS promedio_materia
           FROM public.nota
          GROUP BY nota.id_matricula, nota.id_asignacion_docente
        ), nota_final_matricula AS (
         SELECT promedio_por_materia.id_matricula,
            avg(promedio_por_materia.promedio_materia) AS nota_final
           FROM promedio_por_materia
          GROUP BY promedio_por_materia.id_matricula
        ), estudiantes_por_grado AS (
         SELECT DISTINCT ON ((lower(TRIM(BOTH FROM c.grado))), p.ci) lower(TRIM(BOTH FROM c.grado)) AS grado,
            p.ci,
            lower(TRIM(BOTH FROM p.genero)) AS genero,
            nfm.nota_final
           FROM ((((public.matricula m
             JOIN public.curso c ON ((m.id_curso = c.id)))
             JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
             JOIN public.persona p ON ((e.ci_persona = p.ci)))
             LEFT JOIN nota_final_matricula nfm ON ((m.id = nfm.id_matricula)))
          WHERE (lower(TRIM(BOTH FROM c.grado)) = ANY (ARRAY['primaria'::text, 'secundaria'::text]))
          ORDER BY (lower(TRIM(BOTH FROM c.grado))), p.ci, m.gestion DESC, m.id DESC
        )
 SELECT grado,
    (count(*))::integer AS total,
    (count(*) FILTER (WHERE ((genero ~~ 'f%'::text) OR (genero ~~ '%mujer%'::text) OR (genero ~~ '%niña%'::text))))::integer AS ninas,
    (count(*) FILTER (WHERE ((genero ~~ 'm%'::text) OR (genero ~~ '%hombre%'::text) OR (genero ~~ '%niño%'::text) OR (genero ~~ '%varon%'::text) OR (genero ~~ '%varón%'::text))))::integer AS ninos,
    (count(*) FILTER (WHERE ((nota_final IS NOT NULL) AND (nota_final < (51)::numeric))))::integer AS reprobados
   FROM estudiantes_por_grado
  GROUP BY grado;


--
-- Name: vista_reporte_profesores_administrativo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_reporte_profesores_administrativo AS
 SELECT p.ci,
    p.nombres AS nombre,
    p.apellidos AS apellido,
    COALESCE(NULLIF(TRIM(BOTH FROM m.nombre), ''::text), NULLIF(TRIM(BOTH FROM pr.especialidad), ''::text), '—'::text) AS materia,
    COALESCE(NULLIF(TRIM(BOTH FROM c.nivel), ''::text), ''::text) AS curso,
    c.paralelo,
    c.grado,
    c.turno,
    ad.gestion
   FROM ((((public.asignacion_docente ad
     JOIN public.profesor pr ON ((ad.id_profesor = pr.id)))
     JOIN public.persona p ON ((pr.ci_persona = p.ci)))
     LEFT JOIN public.materia m ON ((ad.id_materia = m.id)))
     LEFT JOIN public.curso c ON ((ad.id_curso = c.id)))
UNION ALL
 SELECT p.ci,
    p.nombres AS nombre,
    p.apellidos AS apellido,
    COALESCE(NULLIF(TRIM(BOTH FROM pr.especialidad), ''::text), '—'::text) AS materia,
    ''::text AS curso,
    NULL::character varying AS paralelo,
    NULL::character varying AS grado,
    NULL::character varying AS turno,
    NULL::integer AS gestion
   FROM (public.profesor pr
     JOIN public.persona p ON ((pr.ci_persona = p.ci)))
  WHERE (NOT (EXISTS ( SELECT 1
           FROM public.asignacion_docente ad
          WHERE (ad.id_profesor = pr.id))));


--
-- Name: vista_resumen_contaduria_administrativo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_resumen_contaduria_administrativo AS
 WITH gestion_objetivo AS (
         SELECT COALESCE(( SELECT DISTINCT matricula.gestion
                   FROM public.matricula
                  WHERE (matricula.gestion = (EXTRACT(year FROM CURRENT_DATE))::integer)
                 LIMIT 1), ( SELECT max(matricula.gestion) AS max
                   FROM public.matricula), (EXTRACT(year FROM CURRENT_DATE))::integer) AS gestion
        ), parametros_base AS (
         SELECT go.gestion,
            1000.00 AS pension_mensual_bs,
            10 AS meses_curso,
            200.00 AS sueldo_profesor_bs,
            1500.00 AS sueldo_secretaria_bs,
            ( SELECT (count(*))::integer AS count
                   FROM public.matricula m
                  WHERE (m.gestion = go.gestion)) AS cantidad_matriculas,
            ( SELECT (count(*))::integer AS count
                   FROM public.profesor) AS cantidad_profesores
           FROM gestion_objetivo go
        ), meses_lectivos AS (
         SELECT t.indice_curso,
            t.mes_calendario,
            t.nombre_mes
           FROM ( VALUES (1,2,'Febrero'::text), (2,3,'Marzo'::text), (3,4,'Abril'::text), (4,5,'Mayo'::text), (5,6,'Junio'::text), (6,7,'Julio'::text), (7,8,'Agosto'::text), (8,9,'Septiembre'::text), (9,10,'Octubre'::text), (10,11,'Noviembre'::text)) t(indice_curso, mes_calendario, nombre_mes)
        ), pagos_clasificados AS (
         SELECT p.id,
            (p.monto)::numeric AS monto,
                CASE
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~ '\mmes\s*([1-9]|10)\M'::text) THEN (("substring"(lower((p.concepto)::text), '\mmes\s*([1-9]|10)\M'::text))::integer + 1)
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%febrero%'::text) THEN 2
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%marzo%'::text) THEN 3
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%abril%'::text) THEN 4
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%mayo%'::text) THEN 5
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%junio%'::text) THEN 6
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%julio%'::text) THEN 7
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%agosto%'::text) THEN 8
                    WHEN ((lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%septiembre%'::text) OR (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%setiembre%'::text)) THEN 9
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%octubre%'::text) THEN 10
                    WHEN (lower((COALESCE(p.concepto, ''::character varying))::text) ~~ '%noviembre%'::text) THEN 11
                    WHEN (p.fecha_pago IS NOT NULL) THEN (EXTRACT(month FROM p.fecha_pago))::integer
                    ELSE NULL::integer
                END AS mes_calendario
           FROM ((public.pago p
             JOIN public.matricula m ON ((p.id_matricula = m.id)))
             CROSS JOIN gestion_objetivo go)
          WHERE (m.gestion = go.gestion)
        ), totales_pagos AS (
         SELECT (count(*))::integer AS total_pagos_gestion,
            COALESCE(sum(pagos_clasificados.monto), (0)::numeric) AS ingreso_anual_actual
           FROM pagos_clasificados
        ), detalle_mensual AS (
         SELECT pb.gestion,
            ml.indice_curso,
            ml.mes_calendario,
            ml.nombre_mes AS mes,
            (((pb.cantidad_matriculas)::numeric * pb.pension_mensual_bs))::numeric(12,2) AS ingresos_previstos_mes,
            ((((pb.cantidad_matriculas)::numeric * pb.pension_mensual_bs) * (pb.meses_curso)::numeric))::numeric(12,2) AS ingreso_anual_previsto,
            ((((pb.cantidad_profesores)::numeric * pb.sueldo_profesor_bs) + pb.sueldo_secretaria_bs))::numeric(12,2) AS salidas_previstas_mes,
            (((((pb.cantidad_profesores)::numeric * pb.sueldo_profesor_bs) + pb.sueldo_secretaria_bs) * (pb.meses_curso)::numeric))::numeric(12,2) AS salidas_anuales,
            (tp.ingreso_anual_actual)::numeric(12,2) AS ingreso_anual_actual,
            tp.total_pagos_gestion,
            (COALESCE(sum(pc.monto), (0)::numeric))::numeric(12,2) AS ingresos_actual_mes,
            (GREATEST((0)::numeric, (((pb.cantidad_matriculas)::numeric * pb.pension_mensual_bs) - COALESCE(sum(pc.monto), (0)::numeric))))::numeric(12,2) AS matriculas_adeudadas_mes
           FROM (((meses_lectivos ml
             CROSS JOIN parametros_base pb)
             CROSS JOIN totales_pagos tp)
             LEFT JOIN pagos_clasificados pc ON ((pc.mes_calendario = ml.mes_calendario)))
          GROUP BY pb.gestion, ml.indice_curso, ml.mes_calendario, ml.nombre_mes, pb.cantidad_matriculas, pb.pension_mensual_bs, pb.meses_curso, pb.cantidad_profesores, pb.sueldo_profesor_bs, pb.sueldo_secretaria_bs, tp.ingreso_anual_actual, tp.total_pagos_gestion
        )
 SELECT gestion,
    indice_curso,
    mes_calendario,
    mes,
    ingreso_anual_previsto,
    ingreso_anual_actual,
    salidas_anuales,
    (
        CASE
            WHEN (total_pagos_gestion > 0) THEN sum(matriculas_adeudadas_mes) OVER ()
            ELSE GREATEST((0)::numeric, (ingreso_anual_previsto - ingreso_anual_actual))
        END)::numeric(12,2) AS matriculas_adeudadas_total,
    ingresos_previstos_mes,
    salidas_previstas_mes,
    ingresos_actual_mes AS ingresos_actual,
    matriculas_adeudadas_mes AS matriculas_adeudadas
   FROM detalle_mensual
  ORDER BY indice_curso;


--
-- Name: vista_ver_notas_administrativo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_ver_notas_administrativo AS
 WITH notas_agregadas AS (
         SELECT n.id_matricula,
            n.id_asignacion_docente,
            avg(n.puntaje) FILTER (WHERE (n.trimestre = 1)) AS t1,
            avg(n.puntaje) FILTER (WHERE (n.trimestre = 2)) AS t2,
            avg(n.puntaje) FILTER (WHERE (n.trimestre = 3)) AS t3,
            avg(n.puntaje) AS nota_final
           FROM public.nota n
          GROUP BY n.id_matricula, n.id_asignacion_docente
        )
 SELECT ad.id AS id_asignacion,
    ad.id_curso,
    ad.id_materia,
    ad.gestion,
    COALESCE(NULLIF(TRIM(BOTH FROM mat.nombre), ''::text), '—'::text) AS materia,
    c.nivel,
    c.paralelo,
    c.grado,
    c.turno,
    m.id AS id_matricula,
    e.id AS id_estudiante,
    p.ci AS ci_estudiante,
        CASE
            WHEN ((NULLIF(TRIM(BOTH FROM p.apellidos), ''::text) IS NOT NULL) AND (NULLIF(TRIM(BOTH FROM p.nombres), ''::text) IS NOT NULL)) THEN ((TRIM(BOTH FROM p.apellidos) || ', '::text) || TRIM(BOTH FROM p.nombres))
            ELSE COALESCE(NULLIF(TRIM(BOTH FROM p.apellidos), ''::text), NULLIF(TRIM(BOTH FROM p.nombres), ''::text), '—'::text)
        END AS nombre_estudiante,
    p.apellidos,
    p.nombres,
    na.t1,
    na.t2,
    na.t3,
    na.nota_final
   FROM ((((((public.asignacion_docente ad
     JOIN public.curso c ON ((ad.id_curso = c.id)))
     LEFT JOIN public.materia mat ON ((ad.id_materia = mat.id)))
     JOIN public.matricula m ON ((m.id_curso = c.id)))
     JOIN public.estudiante e ON ((m.id_estudiante = e.id)))
     JOIN public.persona p ON ((e.ci_persona = p.ci)))
     LEFT JOIN notas_agregadas na ON (((na.id_matricula = m.id) AND (na.id_asignacion_docente = ad.id))));


--
-- Name: messages; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT timezone('utc'::text, clock_timestamp()) NOT NULL,
    inserted_at timestamp without time zone DEFAULT timezone('utc'::text, clock_timestamp()) NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    binary_payload bytea,
    skip_broadcast boolean DEFAULT false NOT NULL,
    expires_at timestamp without time zone
)
PARTITION BY RANGE (inserted_at);


--
-- Name: schema_migrations; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.schema_migrations (
    version bigint NOT NULL,
    inserted_at timestamp(0) without time zone DEFAULT now()
);


--
-- Name: subscription; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.subscription (
    id bigint NOT NULL,
    subscription_id uuid NOT NULL,
    entity regclass NOT NULL,
    filters realtime.user_defined_filter[] DEFAULT '{}'::realtime.user_defined_filter[] NOT NULL,
    claims jsonb NOT NULL,
    claims_role regrole GENERATED ALWAYS AS (realtime.to_regrole((claims ->> 'role'::text))) STORED NOT NULL,
    created_at timestamp without time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    action_filter text DEFAULT '*'::text,
    selected_columns text[],
    CONSTRAINT subscription_action_filter_check CHECK ((action_filter = ANY (ARRAY['*'::text, 'INSERT'::text, 'UPDATE'::text, 'DELETE'::text])))
);


--
-- Name: subscription_id_seq; Type: SEQUENCE; Schema: realtime; Owner: -
--

ALTER TABLE realtime.subscription ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME realtime.subscription_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: bucket_lifecycle_states; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.bucket_lifecycle_states (
    bucket_id text NOT NULL,
    generation uuid,
    next_run_at timestamp with time zone,
    claim_id uuid,
    claim_until timestamp with time zone,
    continuation jsonb,
    last_started_at timestamp with time zone,
    last_completed_at timestamp with time zone,
    last_success_at timestamp with time zone,
    last_result jsonb,
    failure_count integer DEFAULT 0 NOT NULL,
    last_error jsonb,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bucket_lifecycle_continuation_object_check CHECK (((continuation IS NULL) OR (jsonb_typeof(continuation) = 'object'::text))),
    CONSTRAINT bucket_lifecycle_failure_count_check CHECK ((failure_count >= 0)),
    CONSTRAINT bucket_lifecycle_last_result_object_check CHECK (((last_result IS NULL) OR (jsonb_typeof(last_result) = 'object'::text))),
    CONSTRAINT bucket_lifecycle_recovery_due_check CHECK (((next_run_at IS NOT NULL) OR (NOT jsonb_path_exists(COALESCE(continuation, '{}'::jsonb), '$."batch"."inFlight"'::jsonpath))))
);


--
-- Name: buckets; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets (
    id text NOT NULL,
    name text NOT NULL,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    public boolean DEFAULT false,
    avif_autodetection boolean DEFAULT false,
    file_size_limit bigint,
    allowed_mime_types text[],
    owner_id text,
    type storage.buckettype DEFAULT 'STANDARD'::storage.buckettype NOT NULL,
    versioning_status text DEFAULT 'DISABLED'::text NOT NULL,
    lifecycle_configuration jsonb,
    lifecycle_configuration_generation uuid,
    CONSTRAINT buckets_lifecycle_configuration_pair_check CHECK (((lifecycle_configuration IS NULL) = (lifecycle_configuration_generation IS NULL))),
    CONSTRAINT buckets_lifecycle_configuration_shape_check CHECK (((lifecycle_configuration IS NULL) OR ((jsonb_typeof(lifecycle_configuration) = 'object'::text) AND (lifecycle_configuration ? 'rules'::text) AND
CASE
    WHEN (jsonb_typeof((lifecycle_configuration -> 'rules'::text)) = 'array'::text) THEN ((jsonb_array_length((lifecycle_configuration -> 'rules'::text)) >= 1) AND (jsonb_array_length((lifecycle_configuration -> 'rules'::text)) <= 1000))
    ELSE false
END))),
    CONSTRAINT buckets_lifecycle_configuration_standard_only_check CHECK (((type = 'STANDARD'::storage.buckettype) OR ((lifecycle_configuration IS NULL) AND (lifecycle_configuration_generation IS NULL)))),
    CONSTRAINT buckets_versioning_standard_only_check CHECK (((type = 'STANDARD'::storage.buckettype) OR (versioning_status = 'DISABLED'::text))),
    CONSTRAINT buckets_versioning_status_check CHECK ((versioning_status = ANY (ARRAY['DISABLED'::text, 'ENABLED'::text, 'SUSPENDED'::text])))
);


--
-- Name: COLUMN buckets.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.buckets.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: buckets_analytics; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_analytics (
    name text NOT NULL,
    type storage.buckettype DEFAULT 'ANALYTICS'::storage.buckettype NOT NULL,
    format text DEFAULT 'ICEBERG'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: buckets_vectors; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_vectors (
    id text NOT NULL,
    type storage.buckettype DEFAULT 'VECTOR'::storage.buckettype NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: lifecycle_abandoned_artifacts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.lifecycle_abandoned_artifacts (
    bucket_id text NOT NULL,
    key text NOT NULL,
    name text NOT NULL,
    version text,
    attempted_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: migrations; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.migrations (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    hash character varying(40) NOT NULL,
    executed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: objects; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.objects (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    bucket_id text,
    name text,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    last_accessed_at timestamp with time zone DEFAULT now(),
    metadata jsonb,
    path_tokens text[] GENERATED ALWAYS AS (string_to_array(name, '/'::text)) STORED,
    version text,
    owner_id text,
    user_metadata jsonb,
    archived_at timestamp with time zone,
    is_delete_marker boolean DEFAULT false NOT NULL,
    is_versioned boolean DEFAULT false NOT NULL
);


--
-- Name: COLUMN objects.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.objects.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: s3_multipart_uploads; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads (
    id text NOT NULL,
    in_progress_size bigint DEFAULT 0 NOT NULL,
    upload_signature text NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    version text NOT NULL,
    owner_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    user_metadata jsonb,
    metadata jsonb
);


--
-- Name: s3_multipart_uploads_parts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads_parts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    upload_id text NOT NULL,
    size bigint DEFAULT 0 NOT NULL,
    part_number integer NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    etag text NOT NULL,
    owner_id text,
    version text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: vector_indexes; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.vector_indexes (
    id text DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL COLLATE pg_catalog."C",
    bucket_id text NOT NULL,
    data_type text NOT NULL,
    dimension integer NOT NULL,
    distance_metric text NOT NULL,
    metadata_configuration jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: refresh_tokens id; Type: DEFAULT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('auth.refresh_tokens_id_seq'::regclass);


--
-- Data for Name: audit_log_entries; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.audit_log_entries (instance_id, id, payload, created_at, ip_address) FROM stdin;
\.


--
-- Data for Name: custom_oauth_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.custom_oauth_providers (id, provider_type, identifier, name, client_id, client_secret, acceptable_client_ids, scopes, pkce_enabled, attribute_mapping, authorization_params, enabled, email_optional, issuer, discovery_url, skip_nonce_check, cached_discovery, discovery_cached_at, authorization_url, token_url, userinfo_url, jwks_uri, created_at, updated_at, custom_claims_allowlist, client_auth_method, client_assertion_audience) FROM stdin;
\.


--
-- Data for Name: flow_state; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.flow_state (id, user_id, auth_code, code_challenge_method, code_challenge, provider_type, provider_access_token, provider_refresh_token, created_at, updated_at, authentication_method, auth_code_issued_at, invite_token, referrer, oauth_client_state_id, linking_target_id, email_optional) FROM stdin;
\.


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at, id) FROM stdin;
\.


--
-- Data for Name: instances; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.instances (id, uuid, raw_base_config, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_amr_claims (session_id, created_at, updated_at, authentication_method, id) FROM stdin;
\.


--
-- Data for Name: mfa_challenges; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_challenges (id, factor_id, created_at, verified_at, ip_address, otp_code, web_authn_session_data) FROM stdin;
\.


--
-- Data for Name: mfa_factors; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at, secret, phone, last_challenged_at, web_authn_credential, web_authn_aaguid, last_webauthn_challenge_data) FROM stdin;
\.


--
-- Data for Name: mfa_recovery_code_sets; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_recovery_code_sets (id, user_id, mfa_factor_id, failed_verification_count, verification_locked_until, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: mfa_recovery_codes; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_recovery_codes (id, mfa_recovery_code_set_id, code_hash, consumed_at, created_at) FROM stdin;
\.


--
-- Data for Name: oauth_authorizations; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_authorizations (id, authorization_id, client_id, user_id, redirect_uri, scope, state, resource, code_challenge, code_challenge_method, response_type, status, authorization_code, created_at, expires_at, approved_at, nonce) FROM stdin;
\.


--
-- Data for Name: oauth_client_states; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_client_states (id, provider_type, code_verifier, created_at) FROM stdin;
\.


--
-- Data for Name: oauth_clients; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_clients (id, client_secret_hash, registration_type, redirect_uris, grant_types, client_name, client_uri, logo_uri, created_at, updated_at, deleted_at, client_type, token_endpoint_auth_method) FROM stdin;
\.


--
-- Data for Name: oauth_consents; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_consents (id, user_id, client_id, scopes, granted_at, revoked_at) FROM stdin;
\.


--
-- Data for Name: one_time_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.one_time_tokens (id, user_id, token_type, token_hash, relates_to, created_at, updated_at, expires_at, link_token_hash) FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.refresh_tokens (instance_id, id, token, user_id, revoked, created_at, updated_at, parent, session_id) FROM stdin;
\.


--
-- Data for Name: saml_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.saml_providers (id, sso_provider_id, entity_id, metadata_xml, metadata_url, attribute_mapping, created_at, updated_at, name_id_format, dedicated_scope) FROM stdin;
\.


--
-- Data for Name: saml_relay_states; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.saml_relay_states (id, sso_provider_id, request_id, for_email, redirect_to, created_at, updated_at, flow_state_id) FROM stdin;
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.schema_migrations (version) FROM stdin;
20171026211738
20171026211808
20171026211834
20180103212743
20180108183307
20180119214651
20180125194653
00
20210710035447
20210722035447
20210730183235
20210909172000
20210927181326
20211122151130
20211124214934
20211202183645
20220114185221
20220114185340
20220224000811
20220323170000
20220429102000
20220531120530
20220614074223
20220811173540
20221003041349
20221003041400
20221011041400
20221020193600
20221021073300
20221021082433
20221027105023
20221114143122
20221114143410
20221125140132
20221208132122
20221215195500
20221215195800
20221215195900
20230116124310
20230116124412
20230131181311
20230322519590
20230402418590
20230411005111
20230508135423
20230523124323
20230818113222
20230914180801
20231027141322
20231114161723
20231117164230
20240115144230
20240214120130
20240306115329
20240314092811
20240427152123
20240612123726
20240729123726
20240802193726
20240806073726
20241009103726
20250717082212
20250731150234
20250804100000
20250901200500
20250903112500
20250904133000
20250925093508
20251007112900
20251104100000
20251111201300
20251201000000
20260115000000
20260121000000
20260219120000
20260302000000
20260625000000
20260821000000
20260821010000
20260824000000
20260824000001
20260831180000
20260911120000
20261030120000
20261116120000
\.


--
-- Data for Name: scim_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.scim_tokens (id, sso_provider_id, token_hash, prefix, created_at, expires_at, revoked_at, last_used_at) FROM stdin;
\.


--
-- Data for Name: scim_users; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.scim_users (id, sso_provider_id, user_id, resource, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sessions (id, user_id, created_at, updated_at, factor_id, aal, not_after, refreshed_at, user_agent, ip, tag, oauth_client_id, refresh_token_hmac_key, refresh_token_counter, scopes) FROM stdin;
\.


--
-- Data for Name: sso_domains; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sso_domains (id, sso_provider_id, domain, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: sso_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sso_providers (id, resource_id, created_at, updated_at, disabled) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, invited_at, confirmation_token, confirmation_sent_at, recovery_token, recovery_sent_at, email_change_token_new, email_change, email_change_sent_at, last_sign_in_at, raw_app_meta_data, raw_user_meta_data, is_super_admin, created_at, updated_at, phone, phone_confirmed_at, phone_change, phone_change_token, phone_change_sent_at, email_change_token_current, email_change_confirm_status, banned_until, reauthentication_token, reauthentication_sent_at, is_sso_user, deleted_at, is_anonymous) FROM stdin;
\.


--
-- Data for Name: webauthn_challenges; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.webauthn_challenges (id, user_id, challenge_type, session_data, created_at, expires_at) FROM stdin;
\.


--
-- Data for Name: webauthn_credentials; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.webauthn_credentials (id, user_id, credential_id, public_key, attestation_type, aaguid, sign_count, transports, backup_eligible, backed_up, friendly_name, created_at, updated_at, last_used_at) FROM stdin;
\.


--
-- Data for Name: administrativo; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.administrativo (id, ci_persona, cargo) FROM stdin;
1	8710469	Administradora del Sistema
2	1111111	Administrador de Pruebas
\.


--
-- Data for Name: asignacion_docente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.asignacion_docente (id, id_profesor, id_materia, id_curso, gestion) FROM stdin;
1	1	1	68	2026
2	2	2	68	2026
3	3	3	68	2026
4	4	4	68	2026
5	5	5	68	2026
6	6	6	68	2026
7	7	7	68	2026
8	8	8	68	2026
9	9	9	68	2026
10	10	10	68	2026
11	11	11	68	2026
12	1	1	70	2026
13	2	2	70	2026
14	3	3	70	2026
15	4	4	70	2026
16	5	5	70	2026
17	6	6	70	2026
18	7	7	70	2026
19	8	8	70	2026
20	9	9	70	2026
21	10	10	70	2026
22	11	11	70	2026
23	1	1	72	2026
24	2	2	72	2026
25	3	3	72	2026
26	4	4	72	2026
27	5	5	72	2026
28	6	6	72	2026
29	7	7	72	2026
30	8	8	72	2026
31	9	9	72	2026
32	10	10	72	2026
33	11	11	72	2026
\.


--
-- Data for Name: asistencia; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.asistencia (id, id_matricula, fecha, estado) FROM stdin;
631	1	2026-11-02	Presente
632	2	2026-11-02	Ausente
633	3	2026-11-02	Presente
634	4	2026-11-02	Presente
635	5	2026-11-02	Presente
636	6	2026-11-02	Presente
637	7	2026-11-02	Presente
638	8	2026-11-02	Presente
639	9	2026-11-02	Presente
640	10	2026-11-02	Presente
641	11	2026-11-02	Presente
642	12	2026-11-02	Presente
643	13	2026-11-02	Ausente
644	14	2026-11-02	Presente
645	15	2026-11-02	Presente
646	16	2026-11-02	Presente
647	17	2026-11-02	Presente
648	18	2026-11-02	Presente
649	19	2026-11-02	Presente
650	20	2026-11-02	Presente
651	21	2026-11-02	Presente
652	22	2026-11-02	Presente
653	23	2026-11-02	Presente
654	24	2026-11-02	Ausente
655	25	2026-11-02	Presente
656	26	2026-11-02	Presente
657	27	2026-11-02	Presente
658	28	2026-11-02	Presente
659	29	2026-11-02	Presente
660	30	2026-11-02	Presente
661	1	2026-11-03	Presente
662	2	2026-11-03	Presente
663	3	2026-11-03	Presente
664	4	2026-11-03	Ausente
665	5	2026-11-03	Presente
666	6	2026-11-03	Presente
667	7	2026-11-03	Presente
668	8	2026-11-03	Presente
669	9	2026-11-03	Presente
670	10	2026-11-03	Presente
671	11	2026-11-03	Presente
672	12	2026-11-03	Presente
673	13	2026-11-03	Presente
674	14	2026-11-03	Presente
675	15	2026-11-03	Ausente
676	16	2026-11-03	Presente
677	17	2026-11-03	Presente
678	18	2026-11-03	Presente
679	19	2026-11-03	Presente
680	20	2026-11-03	Presente
681	21	2026-11-03	Presente
682	22	2026-11-03	Presente
683	23	2026-11-03	Presente
684	24	2026-11-03	Presente
685	25	2026-11-03	Presente
686	26	2026-11-03	Ausente
687	27	2026-11-03	Presente
688	28	2026-11-03	Presente
689	29	2026-11-03	Presente
690	30	2026-11-03	Presente
691	1	2026-11-04	Presente
692	2	2026-11-04	Presente
693	3	2026-11-04	Presente
694	4	2026-11-04	Presente
695	5	2026-11-04	Presente
696	6	2026-11-04	Ausente
697	7	2026-11-04	Presente
698	8	2026-11-04	Presente
699	9	2026-11-04	Presente
700	10	2026-11-04	Presente
701	11	2026-11-04	Presente
702	12	2026-11-04	Presente
703	13	2026-11-04	Presente
704	14	2026-11-04	Presente
705	15	2026-11-04	Presente
706	16	2026-11-04	Presente
707	17	2026-11-04	Ausente
708	18	2026-11-04	Presente
709	19	2026-11-04	Presente
710	20	2026-11-04	Presente
711	21	2026-11-04	Presente
712	22	2026-11-04	Presente
713	23	2026-11-04	Presente
714	24	2026-11-04	Presente
715	25	2026-11-04	Presente
716	26	2026-11-04	Presente
717	27	2026-11-04	Presente
718	28	2026-11-04	Ausente
719	29	2026-11-04	Presente
720	30	2026-11-04	Presente
721	1	2026-11-05	Presente
722	2	2026-11-05	Presente
723	3	2026-11-05	Presente
724	4	2026-11-05	Presente
725	5	2026-11-05	Presente
726	6	2026-11-05	Presente
727	7	2026-11-05	Presente
728	8	2026-11-05	Ausente
729	9	2026-11-05	Presente
730	10	2026-11-05	Presente
731	11	2026-11-05	Presente
732	12	2026-11-05	Presente
733	13	2026-11-05	Presente
734	14	2026-11-05	Presente
735	15	2026-11-05	Presente
736	16	2026-11-05	Presente
737	17	2026-11-05	Presente
738	18	2026-11-05	Presente
739	19	2026-11-05	Ausente
740	20	2026-11-05	Presente
741	21	2026-11-05	Presente
742	22	2026-11-05	Presente
743	23	2026-11-05	Presente
744	24	2026-11-05	Presente
745	25	2026-11-05	Presente
746	26	2026-11-05	Presente
747	27	2026-11-05	Presente
748	28	2026-11-05	Presente
749	29	2026-11-05	Presente
750	30	2026-11-05	Ausente
751	1	2026-11-06	Presente
752	2	2026-11-06	Presente
753	3	2026-11-06	Presente
754	4	2026-11-06	Presente
755	5	2026-11-06	Presente
756	6	2026-11-06	Presente
757	7	2026-11-06	Presente
758	8	2026-11-06	Presente
759	9	2026-11-06	Presente
760	10	2026-11-06	Ausente
761	11	2026-11-06	Presente
762	12	2026-11-06	Presente
763	13	2026-11-06	Presente
764	14	2026-11-06	Presente
765	15	2026-11-06	Presente
766	16	2026-11-06	Presente
767	17	2026-11-06	Presente
768	18	2026-11-06	Presente
769	19	2026-11-06	Presente
770	20	2026-11-06	Presente
771	21	2026-11-06	Ausente
772	22	2026-11-06	Presente
773	23	2026-11-06	Presente
774	24	2026-11-06	Presente
775	25	2026-11-06	Presente
776	26	2026-11-06	Presente
777	27	2026-11-06	Presente
778	28	2026-11-06	Presente
779	29	2026-11-06	Presente
780	30	2026-11-06	Presente
781	1	2026-11-09	Presente
782	2	2026-11-09	Presente
783	3	2026-11-09	Ausente
784	4	2026-11-09	Presente
785	5	2026-11-09	Presente
786	6	2026-11-09	Presente
787	7	2026-11-09	Presente
788	8	2026-11-09	Presente
789	9	2026-11-09	Presente
790	10	2026-11-09	Presente
791	11	2026-11-09	Presente
792	12	2026-11-09	Presente
793	13	2026-11-09	Presente
794	14	2026-11-09	Ausente
795	15	2026-11-09	Presente
796	16	2026-11-09	Presente
797	17	2026-11-09	Presente
798	18	2026-11-09	Presente
799	19	2026-11-09	Presente
800	20	2026-11-09	Presente
801	21	2026-11-09	Presente
802	22	2026-11-09	Presente
803	23	2026-11-09	Presente
804	24	2026-11-09	Presente
805	25	2026-11-09	Ausente
806	26	2026-11-09	Presente
807	27	2026-11-09	Presente
808	28	2026-11-09	Presente
809	29	2026-11-09	Presente
810	30	2026-11-09	Presente
811	1	2026-11-10	Presente
812	2	2026-11-10	Presente
813	3	2026-11-10	Presente
814	4	2026-11-10	Presente
815	5	2026-11-10	Ausente
816	6	2026-11-10	Presente
817	7	2026-11-10	Presente
818	8	2026-11-10	Presente
819	9	2026-11-10	Presente
820	10	2026-11-10	Presente
821	11	2026-11-10	Presente
822	12	2026-11-10	Presente
823	13	2026-11-10	Presente
824	14	2026-11-10	Presente
825	15	2026-11-10	Presente
826	16	2026-11-10	Ausente
827	17	2026-11-10	Presente
828	18	2026-11-10	Presente
829	19	2026-11-10	Presente
830	20	2026-11-10	Presente
831	21	2026-11-10	Presente
832	22	2026-11-10	Presente
833	23	2026-11-10	Presente
834	24	2026-11-10	Presente
835	25	2026-11-10	Presente
836	26	2026-11-10	Presente
837	27	2026-11-10	Ausente
838	28	2026-11-10	Presente
839	29	2026-11-10	Presente
840	30	2026-11-10	Presente
841	1	2026-11-11	Presente
842	2	2026-11-11	Presente
843	3	2026-11-11	Presente
844	4	2026-11-11	Presente
845	5	2026-11-11	Presente
846	6	2026-11-11	Presente
847	7	2026-11-11	Ausente
848	8	2026-11-11	Presente
849	9	2026-11-11	Presente
850	10	2026-11-11	Presente
851	11	2026-11-11	Presente
852	12	2026-11-11	Presente
853	13	2026-11-11	Presente
854	14	2026-11-11	Presente
855	15	2026-11-11	Presente
856	16	2026-11-11	Presente
857	17	2026-11-11	Presente
858	18	2026-11-11	Ausente
859	19	2026-11-11	Presente
860	20	2026-11-11	Presente
861	21	2026-11-11	Presente
862	22	2026-11-11	Presente
863	23	2026-11-11	Presente
864	24	2026-11-11	Presente
865	25	2026-11-11	Presente
866	26	2026-11-11	Presente
867	27	2026-11-11	Presente
868	28	2026-11-11	Presente
869	29	2026-11-11	Ausente
870	30	2026-11-11	Presente
871	1	2026-11-12	Presente
872	2	2026-11-12	Presente
873	3	2026-11-12	Presente
874	4	2026-11-12	Presente
875	5	2026-11-12	Presente
876	6	2026-11-12	Presente
877	7	2026-11-12	Presente
878	8	2026-11-12	Presente
879	9	2026-11-12	Ausente
880	10	2026-11-12	Presente
881	11	2026-11-12	Presente
882	12	2026-11-12	Presente
883	13	2026-11-12	Presente
884	14	2026-11-12	Presente
885	15	2026-11-12	Presente
886	16	2026-11-12	Presente
887	17	2026-11-12	Presente
888	18	2026-11-12	Presente
889	19	2026-11-12	Presente
890	20	2026-11-12	Ausente
891	21	2026-11-12	Presente
892	22	2026-11-12	Presente
893	23	2026-11-12	Presente
894	24	2026-11-12	Presente
895	25	2026-11-12	Presente
896	26	2026-11-12	Presente
897	27	2026-11-12	Presente
898	28	2026-11-12	Presente
899	29	2026-11-12	Presente
900	30	2026-11-12	Presente
901	1	2026-11-13	Presente
902	2	2026-11-13	Presente
903	3	2026-11-13	Presente
904	4	2026-11-13	Presente
905	5	2026-11-13	Presente
906	6	2026-11-13	Presente
907	7	2026-11-13	Presente
908	8	2026-11-13	Presente
909	9	2026-11-13	Presente
910	10	2026-11-13	Presente
911	11	2026-11-13	Ausente
912	12	2026-11-13	Presente
913	13	2026-11-13	Presente
914	14	2026-11-13	Presente
915	15	2026-11-13	Presente
916	16	2026-11-13	Presente
917	17	2026-11-13	Presente
918	18	2026-11-13	Presente
919	19	2026-11-13	Presente
920	20	2026-11-13	Presente
921	21	2026-11-13	Presente
922	22	2026-11-13	Ausente
923	23	2026-11-13	Presente
924	24	2026-11-13	Presente
925	25	2026-11-13	Presente
926	26	2026-11-13	Presente
927	27	2026-11-13	Presente
928	28	2026-11-13	Presente
929	29	2026-11-13	Presente
930	30	2026-11-13	Presente
931	1	2026-11-16	Presente
932	2	2026-11-16	Presente
933	3	2026-11-16	Presente
934	4	2026-11-16	Ausente
935	5	2026-11-16	Presente
936	6	2026-11-16	Presente
937	7	2026-11-16	Presente
938	8	2026-11-16	Presente
939	9	2026-11-16	Presente
940	10	2026-11-16	Presente
941	11	2026-11-16	Presente
942	12	2026-11-16	Presente
943	13	2026-11-16	Presente
944	14	2026-11-16	Presente
945	15	2026-11-16	Ausente
946	16	2026-11-16	Presente
947	17	2026-11-16	Presente
948	18	2026-11-16	Presente
949	19	2026-11-16	Presente
950	20	2026-11-16	Presente
951	21	2026-11-16	Presente
952	22	2026-11-16	Presente
953	23	2026-11-16	Presente
954	24	2026-11-16	Presente
955	25	2026-11-16	Presente
956	26	2026-11-16	Ausente
957	27	2026-11-16	Presente
958	28	2026-11-16	Presente
959	29	2026-11-16	Presente
960	30	2026-11-16	Presente
961	1	2026-11-17	Presente
962	2	2026-11-17	Presente
963	3	2026-11-17	Presente
964	4	2026-11-17	Presente
965	5	2026-11-17	Presente
966	6	2026-11-17	Ausente
967	7	2026-11-17	Presente
968	8	2026-11-17	Presente
969	9	2026-11-17	Presente
970	10	2026-11-17	Presente
971	11	2026-11-17	Presente
972	12	2026-11-17	Presente
973	13	2026-11-17	Presente
974	14	2026-11-17	Presente
975	15	2026-11-17	Presente
976	16	2026-11-17	Presente
977	17	2026-11-17	Ausente
978	18	2026-11-17	Presente
979	19	2026-11-17	Presente
980	20	2026-11-17	Presente
981	21	2026-11-17	Presente
982	22	2026-11-17	Presente
983	23	2026-11-17	Presente
984	24	2026-11-17	Presente
985	25	2026-11-17	Presente
986	26	2026-11-17	Presente
987	27	2026-11-17	Presente
988	28	2026-11-17	Ausente
989	29	2026-11-17	Presente
990	30	2026-11-17	Presente
991	1	2026-11-18	Presente
992	2	2026-11-18	Presente
993	3	2026-11-18	Presente
994	4	2026-11-18	Presente
995	5	2026-11-18	Presente
996	6	2026-11-18	Presente
997	7	2026-11-18	Presente
998	8	2026-11-18	Ausente
999	9	2026-11-18	Presente
1000	10	2026-11-18	Presente
1001	11	2026-11-18	Presente
1002	12	2026-11-18	Presente
1003	13	2026-11-18	Presente
1004	14	2026-11-18	Presente
1005	15	2026-11-18	Presente
1006	16	2026-11-18	Presente
1007	17	2026-11-18	Presente
1008	18	2026-11-18	Presente
1009	19	2026-11-18	Ausente
1010	20	2026-11-18	Presente
1011	21	2026-11-18	Presente
1012	22	2026-11-18	Presente
1013	23	2026-11-18	Presente
1014	24	2026-11-18	Presente
1015	25	2026-11-18	Presente
1016	26	2026-11-18	Presente
1017	27	2026-11-18	Presente
1018	28	2026-11-18	Presente
1019	29	2026-11-18	Presente
1020	30	2026-11-18	Ausente
1021	1	2026-11-19	Presente
1022	2	2026-11-19	Presente
1023	3	2026-11-19	Presente
1024	4	2026-11-19	Presente
1025	5	2026-11-19	Presente
1026	6	2026-11-19	Presente
1027	7	2026-11-19	Presente
1028	8	2026-11-19	Presente
1029	9	2026-11-19	Presente
1030	10	2026-11-19	Ausente
1031	11	2026-11-19	Presente
1032	12	2026-11-19	Presente
1033	13	2026-11-19	Presente
1034	14	2026-11-19	Presente
1035	15	2026-11-19	Presente
1036	16	2026-11-19	Presente
1037	17	2026-11-19	Presente
1038	18	2026-11-19	Presente
1039	19	2026-11-19	Presente
1040	20	2026-11-19	Presente
1041	21	2026-11-19	Ausente
1042	22	2026-11-19	Presente
1043	23	2026-11-19	Presente
1044	24	2026-11-19	Presente
1045	25	2026-11-19	Presente
1046	26	2026-11-19	Presente
1047	27	2026-11-19	Presente
1048	28	2026-11-19	Presente
1049	29	2026-11-19	Presente
1050	30	2026-11-19	Presente
1051	1	2026-11-20	Ausente
1052	2	2026-11-20	Presente
1053	3	2026-11-20	Presente
1054	4	2026-11-20	Presente
1055	5	2026-11-20	Presente
1056	6	2026-11-20	Presente
1057	7	2026-11-20	Presente
1058	8	2026-11-20	Presente
1059	9	2026-11-20	Presente
1060	10	2026-11-20	Presente
1061	11	2026-11-20	Presente
1062	12	2026-11-20	Ausente
1063	13	2026-11-20	Presente
1064	14	2026-11-20	Presente
1065	15	2026-11-20	Presente
1066	16	2026-11-20	Presente
1067	17	2026-11-20	Presente
1068	18	2026-11-20	Presente
1069	19	2026-11-20	Presente
1070	20	2026-11-20	Presente
1071	21	2026-11-20	Presente
1072	22	2026-11-20	Presente
1073	23	2026-11-20	Ausente
1074	24	2026-11-20	Presente
1075	25	2026-11-20	Presente
1076	26	2026-11-20	Presente
1077	27	2026-11-20	Presente
1078	28	2026-11-20	Presente
1079	29	2026-11-20	Presente
1080	30	2026-11-20	Presente
1081	1	2026-11-23	Presente
1082	2	2026-11-23	Presente
1083	3	2026-11-23	Presente
1084	4	2026-11-23	Presente
1085	5	2026-11-23	Ausente
1086	6	2026-11-23	Presente
1087	7	2026-11-23	Presente
1088	8	2026-11-23	Presente
1089	9	2026-11-23	Presente
1090	10	2026-11-23	Presente
1091	11	2026-11-23	Presente
1092	12	2026-11-23	Presente
1093	13	2026-11-23	Presente
1094	14	2026-11-23	Presente
1095	15	2026-11-23	Presente
1096	16	2026-11-23	Ausente
1097	17	2026-11-23	Presente
1098	18	2026-11-23	Presente
1099	19	2026-11-23	Presente
1100	20	2026-11-23	Presente
1101	21	2026-11-23	Presente
1102	22	2026-11-23	Presente
1103	23	2026-11-23	Presente
1104	24	2026-11-23	Presente
1105	25	2026-11-23	Presente
1106	26	2026-11-23	Presente
1107	27	2026-11-23	Ausente
1108	28	2026-11-23	Presente
1109	29	2026-11-23	Presente
1110	30	2026-11-23	Presente
1111	1	2026-11-24	Presente
1112	2	2026-11-24	Presente
1113	3	2026-11-24	Presente
1114	4	2026-11-24	Presente
1115	5	2026-11-24	Presente
1116	6	2026-11-24	Presente
1117	7	2026-11-24	Ausente
1118	8	2026-11-24	Presente
1119	9	2026-11-24	Presente
1120	10	2026-11-24	Presente
1121	11	2026-11-24	Presente
1122	12	2026-11-24	Presente
1123	13	2026-11-24	Presente
1124	14	2026-11-24	Presente
1125	15	2026-11-24	Presente
1126	16	2026-11-24	Presente
1127	17	2026-11-24	Presente
1128	18	2026-11-24	Ausente
1129	19	2026-11-24	Presente
1130	20	2026-11-24	Presente
1131	21	2026-11-24	Presente
1132	22	2026-11-24	Presente
1133	23	2026-11-24	Presente
1134	24	2026-11-24	Presente
1135	25	2026-11-24	Presente
1136	26	2026-11-24	Presente
1137	27	2026-11-24	Presente
1138	28	2026-11-24	Presente
1139	29	2026-11-24	Ausente
1140	30	2026-11-24	Presente
1141	1	2026-11-25	Presente
1142	2	2026-11-25	Presente
1143	3	2026-11-25	Presente
1144	4	2026-11-25	Presente
1145	5	2026-11-25	Presente
1146	6	2026-11-25	Presente
1147	7	2026-11-25	Presente
1148	8	2026-11-25	Presente
1149	9	2026-11-25	Ausente
1150	10	2026-11-25	Presente
1151	11	2026-11-25	Presente
1152	12	2026-11-25	Presente
1153	13	2026-11-25	Presente
1154	14	2026-11-25	Presente
1155	15	2026-11-25	Presente
1156	16	2026-11-25	Presente
1157	17	2026-11-25	Presente
1158	18	2026-11-25	Presente
1159	19	2026-11-25	Presente
1160	20	2026-11-25	Ausente
1161	21	2026-11-25	Presente
1162	22	2026-11-25	Presente
1163	23	2026-11-25	Presente
1164	24	2026-11-25	Presente
1165	25	2026-11-25	Presente
1166	26	2026-11-25	Presente
1167	27	2026-11-25	Presente
1168	28	2026-11-25	Presente
1169	29	2026-11-25	Presente
1170	30	2026-11-25	Presente
1171	1	2026-11-26	Presente
1172	2	2026-11-26	Presente
1173	3	2026-11-26	Presente
1174	4	2026-11-26	Presente
1175	5	2026-11-26	Presente
1176	6	2026-11-26	Presente
1177	7	2026-11-26	Presente
1178	8	2026-11-26	Presente
1179	9	2026-11-26	Presente
1180	10	2026-11-26	Presente
1181	11	2026-11-26	Ausente
1182	12	2026-11-26	Presente
1183	13	2026-11-26	Presente
1184	14	2026-11-26	Presente
1185	15	2026-11-26	Presente
1186	16	2026-11-26	Presente
1187	17	2026-11-26	Presente
1188	18	2026-11-26	Presente
1189	19	2026-11-26	Presente
1190	20	2026-11-26	Presente
1191	21	2026-11-26	Presente
1192	22	2026-11-26	Ausente
1193	23	2026-11-26	Presente
1194	24	2026-11-26	Presente
1195	25	2026-11-26	Presente
1196	26	2026-11-26	Presente
1197	27	2026-11-26	Presente
1198	28	2026-11-26	Presente
1199	29	2026-11-26	Presente
1200	30	2026-11-26	Presente
1201	1	2026-11-27	Presente
1202	2	2026-11-27	Ausente
1203	3	2026-11-27	Presente
1204	4	2026-11-27	Presente
1205	5	2026-11-27	Presente
1206	6	2026-11-27	Presente
1207	7	2026-11-27	Presente
1208	8	2026-11-27	Presente
1209	9	2026-11-27	Presente
1210	10	2026-11-27	Presente
1211	11	2026-11-27	Presente
1212	12	2026-11-27	Presente
1213	13	2026-11-27	Ausente
1214	14	2026-11-27	Presente
1215	15	2026-11-27	Presente
1216	16	2026-11-27	Presente
1217	17	2026-11-27	Presente
1218	18	2026-11-27	Presente
1219	19	2026-11-27	Presente
1220	20	2026-11-27	Presente
1221	21	2026-11-27	Presente
1222	22	2026-11-27	Presente
1223	23	2026-11-27	Presente
1224	24	2026-11-27	Ausente
1225	25	2026-11-27	Presente
1226	26	2026-11-27	Presente
1227	27	2026-11-27	Presente
1228	28	2026-11-27	Presente
1229	29	2026-11-27	Presente
1230	30	2026-11-27	Presente
1231	1	2026-11-30	Presente
1232	2	2026-11-30	Presente
1233	3	2026-11-30	Presente
1234	4	2026-11-30	Presente
1235	5	2026-11-30	Presente
1236	6	2026-11-30	Ausente
1237	7	2026-11-30	Presente
1238	8	2026-11-30	Presente
1239	9	2026-11-30	Presente
1240	10	2026-11-30	Presente
1241	11	2026-11-30	Presente
1242	12	2026-11-30	Presente
1243	13	2026-11-30	Presente
1244	14	2026-11-30	Presente
1245	15	2026-11-30	Presente
1246	16	2026-11-30	Presente
1247	17	2026-11-30	Ausente
1248	18	2026-11-30	Presente
1249	19	2026-11-30	Presente
1250	20	2026-11-30	Presente
1251	21	2026-11-30	Presente
1252	22	2026-11-30	Presente
1253	23	2026-11-30	Presente
1254	24	2026-11-30	Presente
1255	25	2026-11-30	Presente
1256	26	2026-11-30	Presente
1257	27	2026-11-30	Presente
1258	28	2026-11-30	Ausente
1259	29	2026-11-30	Presente
1260	30	2026-11-30	Presente
\.


--
-- Data for Name: auditoria_matricula; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.auditoria_matricula (id, id_matricula, estado_anterior, estado_nuevo, id_curso_anterior, id_curso_nuevo, cambiado_en) FROM stdin;
1	22	Pendiente	Pagado	72	72	2026-12-03 23:12:06.939077+00
2	11	Pendiente	Pagado	70	70	2026-12-03 23:12:06.939077+00
3	15	Pendiente	Pagado	70	70	2026-12-03 23:12:06.939077+00
4	26	Pendiente	Pagado	72	72	2026-12-03 23:12:06.939077+00
5	21	Pendiente	Pagado	72	72	2026-12-03 23:12:06.939077+00
6	3	Pendiente	Pagado	68	68	2026-12-03 23:12:06.939077+00
7	17	Pendiente	Pagado	70	70	2026-12-03 23:12:06.939077+00
8	5	Pendiente	Pagado	68	68	2026-12-03 23:12:06.939077+00
9	4	Pendiente	Pagado	68	68	2026-12-03 23:12:06.939077+00
10	6	Pendiente	Pagado	68	68	2026-12-03 23:12:06.939077+00
11	14	Pendiente	Pagado	70	70	2026-12-03 23:12:06.939077+00
12	13	Pendiente	Pagado	70	70	2026-12-03 23:12:06.939077+00
13	2	Pendiente	Pagado	68	68	2026-12-03 23:12:06.939077+00
14	16	Pendiente	Pagado	70	70	2026-12-03 23:12:06.939077+00
15	7	Pendiente	Pagado	68	68	2026-12-03 23:12:06.939077+00
16	12	Pendiente	Pagado	70	70	2026-12-03 23:12:06.939077+00
17	24	Pendiente	Pagado	72	72	2026-12-03 23:12:06.939077+00
18	25	Pendiente	Pagado	72	72	2026-12-03 23:12:06.939077+00
19	1	Pendiente	Pagado	68	68	2026-12-03 23:12:06.939077+00
20	23	Pendiente	Pagado	72	72	2026-12-03 23:12:06.939077+00
\.


--
-- Data for Name: auditoria_nota; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.auditoria_nota (id, operacion, id_nota, id_matricula, id_asignacion_docente, trimestre, puntaje_anterior, puntaje_nuevo, cambiado_en) FROM stdin;
1	INSERT	1	1	1	1	\N	90.00	2026-12-03 23:51:46.131777+00
2	INSERT	2	1	1	2	\N	75.00	2026-12-03 23:51:46.131777+00
3	INSERT	3	1	1	3	\N	92.00	2026-12-03 23:51:46.131777+00
4	INSERT	4	1	2	1	\N	42.00	2026-12-03 23:51:46.131777+00
5	INSERT	5	1	2	2	\N	85.00	2026-12-03 23:51:46.131777+00
6	INSERT	6	1	2	3	\N	70.00	2026-12-03 23:51:46.131777+00
7	INSERT	7	1	3	1	\N	78.00	2026-12-03 23:51:46.131777+00
8	INSERT	8	1	3	2	\N	95.00	2026-12-03 23:51:46.131777+00
9	INSERT	9	1	3	3	\N	43.00	2026-12-03 23:51:46.131777+00
10	INSERT	10	1	4	1	\N	88.00	2026-12-03 23:51:46.131777+00
11	INSERT	11	1	4	2	\N	73.00	2026-12-03 23:51:46.131777+00
12	INSERT	12	1	4	3	\N	90.00	2026-12-03 23:51:46.131777+00
13	INSERT	13	1	5	1	\N	66.00	2026-12-03 23:51:46.131777+00
14	INSERT	14	1	5	2	\N	83.00	2026-12-03 23:51:46.131777+00
15	INSERT	15	1	5	3	\N	68.00	2026-12-03 23:51:46.131777+00
16	INSERT	16	1	6	1	\N	76.00	2026-12-03 23:51:46.131777+00
17	INSERT	17	1	6	2	\N	56.00	2026-12-03 23:51:46.131777+00
18	INSERT	18	1	6	3	\N	78.00	2026-12-03 23:51:46.131777+00
19	INSERT	19	1	7	1	\N	86.00	2026-12-03 23:51:46.131777+00
20	INSERT	20	1	7	2	\N	71.00	2026-12-03 23:51:46.131777+00
21	INSERT	21	1	7	3	\N	88.00	2026-12-03 23:51:46.131777+00
22	INSERT	22	1	8	1	\N	96.00	2026-12-03 23:51:46.131777+00
23	INSERT	23	1	8	2	\N	81.00	2026-12-03 23:51:46.131777+00
24	INSERT	24	1	8	3	\N	66.00	2026-12-03 23:51:46.131777+00
25	INSERT	25	1	9	1	\N	52.00	2026-12-03 23:51:46.131777+00
26	INSERT	26	1	9	2	\N	91.00	2026-12-03 23:51:46.131777+00
27	INSERT	27	1	9	3	\N	76.00	2026-12-03 23:51:46.131777+00
28	INSERT	28	1	10	1	\N	84.00	2026-12-03 23:51:46.131777+00
29	INSERT	29	1	10	2	\N	69.00	2026-12-03 23:51:46.131777+00
30	INSERT	30	1	10	3	\N	53.00	2026-12-03 23:51:46.131777+00
31	INSERT	31	1	11	1	\N	94.00	2026-12-03 23:51:46.131777+00
32	INSERT	32	1	11	2	\N	79.00	2026-12-03 23:51:46.131777+00
33	INSERT	33	1	11	3	\N	96.00	2026-12-03 23:51:46.131777+00
34	INSERT	34	2	1	1	\N	76.00	2026-12-03 23:51:46.131777+00
35	INSERT	35	2	1	2	\N	93.00	2026-12-03 23:51:46.131777+00
36	INSERT	36	2	1	3	\N	51.00	2026-12-03 23:51:46.131777+00
37	INSERT	37	2	2	1	\N	86.00	2026-12-03 23:51:46.131777+00
38	INSERT	38	2	2	2	\N	71.00	2026-12-03 23:51:46.131777+00
39	INSERT	39	2	2	3	\N	88.00	2026-12-03 23:51:46.131777+00
40	INSERT	40	2	3	1	\N	96.00	2026-12-03 23:51:46.131777+00
41	INSERT	41	2	3	2	\N	81.00	2026-12-03 23:51:46.131777+00
42	INSERT	42	2	3	3	\N	66.00	2026-12-03 23:51:46.131777+00
43	INSERT	43	2	4	1	\N	74.00	2026-12-03 23:51:46.131777+00
44	INSERT	44	2	4	2	\N	47.00	2026-12-03 23:51:46.131777+00
45	INSERT	45	2	4	3	\N	76.00	2026-12-03 23:51:46.131777+00
46	INSERT	46	2	5	1	\N	84.00	2026-12-03 23:51:46.131777+00
47	INSERT	47	2	5	2	\N	69.00	2026-12-03 23:51:46.131777+00
48	INSERT	48	2	5	3	\N	86.00	2026-12-03 23:51:46.131777+00
49	INSERT	49	2	6	1	\N	94.00	2026-12-03 23:51:46.131777+00
50	INSERT	50	2	6	2	\N	79.00	2026-12-03 23:51:46.131777+00
51	INSERT	51	2	6	3	\N	96.00	2026-12-03 23:51:46.131777+00
52	INSERT	52	2	7	1	\N	43.00	2026-12-03 23:51:46.131777+00
53	INSERT	53	2	7	2	\N	89.00	2026-12-03 23:51:46.131777+00
54	INSERT	54	2	7	3	\N	74.00	2026-12-03 23:51:46.131777+00
55	INSERT	55	2	8	1	\N	82.00	2026-12-03 23:51:46.131777+00
56	INSERT	56	2	8	2	\N	67.00	2026-12-03 23:51:46.131777+00
57	INSERT	57	2	8	3	\N	44.00	2026-12-03 23:51:46.131777+00
58	INSERT	58	2	9	1	\N	92.00	2026-12-03 23:51:46.131777+00
59	INSERT	59	2	9	2	\N	77.00	2026-12-03 23:51:46.131777+00
60	INSERT	60	2	9	3	\N	94.00	2026-12-03 23:51:46.131777+00
61	INSERT	61	2	10	1	\N	70.00	2026-12-03 23:51:46.131777+00
62	INSERT	62	2	10	2	\N	87.00	2026-12-03 23:51:46.131777+00
63	INSERT	63	2	10	3	\N	72.00	2026-12-03 23:51:46.131777+00
64	INSERT	64	2	11	1	\N	80.00	2026-12-03 23:51:46.131777+00
65	INSERT	65	2	11	2	\N	57.00	2026-12-03 23:51:46.131777+00
66	INSERT	66	2	11	3	\N	82.00	2026-12-03 23:51:46.131777+00
67	INSERT	67	3	1	1	\N	94.00	2026-12-03 23:51:46.131777+00
68	INSERT	68	3	1	2	\N	79.00	2026-12-03 23:51:46.131777+00
69	INSERT	69	3	1	3	\N	96.00	2026-12-03 23:51:46.131777+00
70	INSERT	70	3	2	1	\N	72.00	2026-12-03 23:51:46.131777+00
71	INSERT	71	3	2	2	\N	55.00	2026-12-03 23:51:46.131777+00
72	INSERT	72	3	2	3	\N	74.00	2026-12-03 23:51:46.131777+00
73	INSERT	73	3	3	1	\N	82.00	2026-12-03 23:51:46.131777+00
74	INSERT	74	3	3	2	\N	67.00	2026-12-03 23:51:46.131777+00
75	INSERT	75	3	3	3	\N	84.00	2026-12-03 23:51:46.131777+00
76	INSERT	76	3	4	1	\N	92.00	2026-12-03 23:51:46.131777+00
77	INSERT	77	3	4	2	\N	77.00	2026-12-03 23:51:46.131777+00
78	INSERT	78	3	4	3	\N	94.00	2026-12-03 23:51:46.131777+00
79	INSERT	79	3	5	1	\N	51.00	2026-12-03 23:51:46.131777+00
80	INSERT	80	3	5	2	\N	87.00	2026-12-03 23:51:46.131777+00
81	INSERT	81	3	5	3	\N	72.00	2026-12-03 23:51:46.131777+00
82	INSERT	82	3	6	1	\N	80.00	2026-12-03 23:51:46.131777+00
83	INSERT	83	3	6	2	\N	65.00	2026-12-03 23:51:46.131777+00
84	INSERT	84	3	6	3	\N	52.00	2026-12-03 23:51:46.131777+00
85	INSERT	85	3	7	1	\N	90.00	2026-12-03 23:51:46.131777+00
86	INSERT	86	3	7	2	\N	75.00	2026-12-03 23:51:46.131777+00
87	INSERT	87	3	7	3	\N	92.00	2026-12-03 23:51:46.131777+00
88	INSERT	88	3	8	1	\N	68.00	2026-12-03 23:51:46.131777+00
89	INSERT	89	3	8	2	\N	85.00	2026-12-03 23:51:46.131777+00
90	INSERT	90	3	8	3	\N	70.00	2026-12-03 23:51:46.131777+00
91	INSERT	91	3	9	1	\N	78.00	2026-12-03 23:51:46.131777+00
92	INSERT	92	3	9	2	\N	48.00	2026-12-03 23:51:46.131777+00
93	INSERT	93	3	9	3	\N	80.00	2026-12-03 23:51:46.131777+00
94	INSERT	94	3	10	1	\N	88.00	2026-12-03 23:51:46.131777+00
95	INSERT	95	3	10	2	\N	73.00	2026-12-03 23:51:46.131777+00
96	INSERT	96	3	10	3	\N	90.00	2026-12-03 23:51:46.131777+00
97	INSERT	97	3	11	1	\N	66.00	2026-12-03 23:51:46.131777+00
98	INSERT	98	3	11	2	\N	83.00	2026-12-03 23:51:46.131777+00
99	INSERT	99	3	11	3	\N	68.00	2026-12-03 23:51:46.131777+00
100	INSERT	100	4	1	1	\N	80.00	2026-12-03 23:51:46.131777+00
101	INSERT	101	4	1	2	\N	65.00	2026-12-03 23:51:46.131777+00
102	INSERT	102	4	1	3	\N	82.00	2026-12-03 23:51:46.131777+00
103	INSERT	103	4	2	1	\N	90.00	2026-12-03 23:51:46.131777+00
104	INSERT	104	4	2	2	\N	75.00	2026-12-03 23:51:46.131777+00
105	INSERT	105	4	2	3	\N	92.00	2026-12-03 23:51:46.131777+00
106	INSERT	106	4	3	1	\N	42.00	2026-12-03 23:51:46.131777+00
107	INSERT	107	4	3	2	\N	85.00	2026-12-03 23:51:46.131777+00
108	INSERT	108	4	3	3	\N	70.00	2026-12-03 23:51:46.131777+00
109	INSERT	109	4	4	1	\N	78.00	2026-12-03 23:51:46.131777+00
110	INSERT	110	4	4	2	\N	95.00	2026-12-03 23:51:46.131777+00
111	INSERT	111	4	4	3	\N	43.00	2026-12-03 23:51:46.131777+00
112	INSERT	112	4	5	1	\N	88.00	2026-12-03 23:51:46.131777+00
113	INSERT	113	4	5	2	\N	73.00	2026-12-03 23:51:46.131777+00
114	INSERT	114	4	5	3	\N	90.00	2026-12-03 23:51:46.131777+00
115	INSERT	115	4	6	1	\N	66.00	2026-12-03 23:51:46.131777+00
116	INSERT	116	4	6	2	\N	83.00	2026-12-03 23:51:46.131777+00
117	INSERT	117	4	6	3	\N	68.00	2026-12-03 23:51:46.131777+00
118	INSERT	118	4	7	1	\N	76.00	2026-12-03 23:51:46.131777+00
119	INSERT	119	4	7	2	\N	56.00	2026-12-03 23:51:46.131777+00
120	INSERT	120	4	7	3	\N	78.00	2026-12-03 23:51:46.131777+00
121	INSERT	121	4	8	1	\N	86.00	2026-12-03 23:51:46.131777+00
122	INSERT	122	4	8	2	\N	71.00	2026-12-03 23:51:46.131777+00
123	INSERT	123	4	8	3	\N	88.00	2026-12-03 23:51:46.131777+00
124	INSERT	124	4	9	1	\N	96.00	2026-12-03 23:51:46.131777+00
125	INSERT	125	4	9	2	\N	81.00	2026-12-03 23:51:46.131777+00
126	INSERT	126	4	9	3	\N	66.00	2026-12-03 23:51:46.131777+00
127	INSERT	127	4	10	1	\N	52.00	2026-12-03 23:51:46.131777+00
128	INSERT	128	4	10	2	\N	91.00	2026-12-03 23:51:46.131777+00
129	INSERT	129	4	10	3	\N	76.00	2026-12-03 23:51:46.131777+00
130	INSERT	130	4	11	1	\N	84.00	2026-12-03 23:51:46.131777+00
131	INSERT	131	4	11	2	\N	69.00	2026-12-03 23:51:46.131777+00
132	INSERT	132	4	11	3	\N	53.00	2026-12-03 23:51:46.131777+00
133	INSERT	133	5	1	1	\N	50.00	2026-12-03 23:51:46.131777+00
134	INSERT	134	5	1	2	\N	83.00	2026-12-03 23:51:46.131777+00
135	INSERT	135	5	1	3	\N	68.00	2026-12-03 23:51:46.131777+00
136	INSERT	136	5	2	1	\N	76.00	2026-12-03 23:51:46.131777+00
137	INSERT	137	5	2	2	\N	93.00	2026-12-03 23:51:46.131777+00
138	INSERT	138	5	2	3	\N	51.00	2026-12-03 23:51:46.131777+00
139	INSERT	139	5	3	1	\N	86.00	2026-12-03 23:51:46.131777+00
140	INSERT	140	5	3	2	\N	71.00	2026-12-03 23:51:46.131777+00
141	INSERT	141	5	3	3	\N	88.00	2026-12-03 23:51:46.131777+00
142	INSERT	142	5	4	1	\N	96.00	2026-12-03 23:51:46.131777+00
143	INSERT	143	5	4	2	\N	81.00	2026-12-03 23:51:46.131777+00
144	INSERT	144	5	4	3	\N	66.00	2026-12-03 23:51:46.131777+00
145	INSERT	145	5	5	1	\N	74.00	2026-12-03 23:51:46.131777+00
146	INSERT	146	5	5	2	\N	47.00	2026-12-03 23:51:46.131777+00
147	INSERT	147	5	5	3	\N	76.00	2026-12-03 23:51:46.131777+00
148	INSERT	148	5	6	1	\N	84.00	2026-12-03 23:51:46.131777+00
149	INSERT	149	5	6	2	\N	69.00	2026-12-03 23:51:46.131777+00
150	INSERT	150	5	6	3	\N	86.00	2026-12-03 23:51:46.131777+00
151	INSERT	151	5	7	1	\N	94.00	2026-12-03 23:51:46.131777+00
152	INSERT	152	5	7	2	\N	79.00	2026-12-03 23:51:46.131777+00
153	INSERT	153	5	7	3	\N	96.00	2026-12-03 23:51:46.131777+00
154	INSERT	154	5	8	1	\N	43.00	2026-12-03 23:51:46.131777+00
155	INSERT	155	5	8	2	\N	89.00	2026-12-03 23:51:46.131777+00
156	INSERT	156	5	8	3	\N	74.00	2026-12-03 23:51:46.131777+00
157	INSERT	157	5	9	1	\N	82.00	2026-12-03 23:51:46.131777+00
158	INSERT	158	5	9	2	\N	67.00	2026-12-03 23:51:46.131777+00
159	INSERT	159	5	9	3	\N	44.00	2026-12-03 23:51:46.131777+00
160	INSERT	160	5	10	1	\N	92.00	2026-12-03 23:51:46.131777+00
161	INSERT	161	5	10	2	\N	77.00	2026-12-03 23:51:46.131777+00
162	INSERT	162	5	10	3	\N	94.00	2026-12-03 23:51:46.131777+00
163	INSERT	163	5	11	1	\N	70.00	2026-12-03 23:51:46.131777+00
164	INSERT	164	5	11	2	\N	87.00	2026-12-03 23:51:46.131777+00
165	INSERT	165	5	11	3	\N	72.00	2026-12-03 23:51:46.131777+00
166	INSERT	166	6	1	1	\N	84.00	2026-12-03 23:51:46.131777+00
167	INSERT	167	6	1	2	\N	69.00	2026-12-03 23:51:46.131777+00
168	INSERT	168	6	1	3	\N	86.00	2026-12-03 23:51:46.131777+00
169	INSERT	169	6	2	1	\N	94.00	2026-12-03 23:51:46.131777+00
170	INSERT	170	6	2	2	\N	79.00	2026-12-03 23:51:46.131777+00
171	INSERT	171	6	2	3	\N	96.00	2026-12-03 23:51:46.131777+00
172	INSERT	172	6	3	1	\N	72.00	2026-12-03 23:51:46.131777+00
173	INSERT	173	6	3	2	\N	55.00	2026-12-03 23:51:46.131777+00
174	INSERT	174	6	3	3	\N	74.00	2026-12-03 23:51:46.131777+00
175	INSERT	175	6	4	1	\N	82.00	2026-12-03 23:51:46.131777+00
176	INSERT	176	6	4	2	\N	67.00	2026-12-03 23:51:46.131777+00
177	INSERT	177	6	4	3	\N	84.00	2026-12-03 23:51:46.131777+00
178	INSERT	178	6	5	1	\N	92.00	2026-12-03 23:51:46.131777+00
179	INSERT	179	6	5	2	\N	77.00	2026-12-03 23:51:46.131777+00
180	INSERT	180	6	5	3	\N	94.00	2026-12-03 23:51:46.131777+00
181	INSERT	181	6	6	1	\N	51.00	2026-12-03 23:51:46.131777+00
182	INSERT	182	6	6	2	\N	87.00	2026-12-03 23:51:46.131777+00
183	INSERT	183	6	6	3	\N	72.00	2026-12-03 23:51:46.131777+00
184	INSERT	184	6	7	1	\N	80.00	2026-12-03 23:51:46.131777+00
185	INSERT	185	6	7	2	\N	65.00	2026-12-03 23:51:46.131777+00
186	INSERT	186	6	7	3	\N	52.00	2026-12-03 23:51:46.131777+00
187	INSERT	187	6	8	1	\N	90.00	2026-12-03 23:51:46.131777+00
188	INSERT	188	6	8	2	\N	75.00	2026-12-03 23:51:46.131777+00
189	INSERT	189	6	8	3	\N	92.00	2026-12-03 23:51:46.131777+00
190	INSERT	190	6	9	1	\N	68.00	2026-12-03 23:51:46.131777+00
191	INSERT	191	6	9	2	\N	85.00	2026-12-03 23:51:46.131777+00
192	INSERT	192	6	9	3	\N	70.00	2026-12-03 23:51:46.131777+00
193	INSERT	193	6	10	1	\N	78.00	2026-12-03 23:51:46.131777+00
194	INSERT	194	6	10	2	\N	48.00	2026-12-03 23:51:46.131777+00
195	INSERT	195	6	10	3	\N	80.00	2026-12-03 23:51:46.131777+00
196	INSERT	196	6	11	1	\N	88.00	2026-12-03 23:51:46.131777+00
197	INSERT	197	6	11	2	\N	73.00	2026-12-03 23:51:46.131777+00
198	INSERT	198	6	11	3	\N	90.00	2026-12-03 23:51:46.131777+00
199	INSERT	199	7	1	1	\N	70.00	2026-12-03 23:51:46.131777+00
200	INSERT	200	7	1	2	\N	46.00	2026-12-03 23:51:46.131777+00
201	INSERT	201	7	1	3	\N	72.00	2026-12-03 23:51:46.131777+00
202	INSERT	202	7	2	1	\N	80.00	2026-12-03 23:51:46.131777+00
203	INSERT	203	7	2	2	\N	65.00	2026-12-03 23:51:46.131777+00
204	INSERT	204	7	2	3	\N	82.00	2026-12-03 23:51:46.131777+00
205	INSERT	205	7	3	1	\N	90.00	2026-12-03 23:51:46.131777+00
206	INSERT	206	7	3	2	\N	75.00	2026-12-03 23:51:46.131777+00
207	INSERT	207	7	3	3	\N	92.00	2026-12-03 23:51:46.131777+00
208	INSERT	208	7	4	1	\N	42.00	2026-12-03 23:51:46.131777+00
209	INSERT	209	7	4	2	\N	85.00	2026-12-03 23:51:46.131777+00
210	INSERT	210	7	4	3	\N	70.00	2026-12-03 23:51:46.131777+00
211	INSERT	211	7	5	1	\N	78.00	2026-12-03 23:51:46.131777+00
212	INSERT	212	7	5	2	\N	95.00	2026-12-03 23:51:46.131777+00
213	INSERT	213	7	5	3	\N	43.00	2026-12-03 23:51:46.131777+00
214	INSERT	214	7	6	1	\N	88.00	2026-12-03 23:51:46.131777+00
215	INSERT	215	7	6	2	\N	73.00	2026-12-03 23:51:46.131777+00
216	INSERT	216	7	6	3	\N	90.00	2026-12-03 23:51:46.131777+00
217	INSERT	217	7	7	1	\N	66.00	2026-12-03 23:51:46.131777+00
218	INSERT	218	7	7	2	\N	83.00	2026-12-03 23:51:46.131777+00
219	INSERT	219	7	7	3	\N	68.00	2026-12-03 23:51:46.131777+00
220	INSERT	220	7	8	1	\N	76.00	2026-12-03 23:51:46.131777+00
221	INSERT	221	7	8	2	\N	56.00	2026-12-03 23:51:46.131777+00
222	INSERT	222	7	8	3	\N	78.00	2026-12-03 23:51:46.131777+00
223	INSERT	223	7	9	1	\N	86.00	2026-12-03 23:51:46.131777+00
224	INSERT	224	7	9	2	\N	71.00	2026-12-03 23:51:46.131777+00
225	INSERT	225	7	9	3	\N	88.00	2026-12-03 23:51:46.131777+00
226	INSERT	226	7	10	1	\N	96.00	2026-12-03 23:51:46.131777+00
227	INSERT	227	7	10	2	\N	81.00	2026-12-03 23:51:46.131777+00
228	INSERT	228	7	10	3	\N	66.00	2026-12-03 23:51:46.131777+00
229	INSERT	229	7	11	1	\N	52.00	2026-12-03 23:51:46.131777+00
230	INSERT	230	7	11	2	\N	91.00	2026-12-03 23:51:46.131777+00
231	INSERT	231	7	11	3	\N	76.00	2026-12-03 23:51:46.131777+00
232	INSERT	232	8	1	1	\N	88.00	2026-12-03 23:51:46.131777+00
233	INSERT	233	8	1	2	\N	73.00	2026-12-03 23:51:46.131777+00
234	INSERT	234	8	1	3	\N	90.00	2026-12-03 23:51:46.131777+00
235	INSERT	235	8	2	1	\N	50.00	2026-12-03 23:51:46.131777+00
236	INSERT	236	8	2	2	\N	83.00	2026-12-03 23:51:46.131777+00
237	INSERT	237	8	2	3	\N	68.00	2026-12-03 23:51:46.131777+00
238	INSERT	238	8	3	1	\N	76.00	2026-12-03 23:51:46.131777+00
239	INSERT	239	8	3	2	\N	93.00	2026-12-03 23:51:46.131777+00
240	INSERT	240	8	3	3	\N	51.00	2026-12-03 23:51:46.131777+00
241	INSERT	241	8	4	1	\N	86.00	2026-12-03 23:51:46.131777+00
242	INSERT	242	8	4	2	\N	71.00	2026-12-03 23:51:46.131777+00
243	INSERT	243	8	4	3	\N	88.00	2026-12-03 23:51:46.131777+00
244	INSERT	244	8	5	1	\N	96.00	2026-12-03 23:51:46.131777+00
245	INSERT	245	8	5	2	\N	81.00	2026-12-03 23:51:46.131777+00
246	INSERT	246	8	5	3	\N	66.00	2026-12-03 23:51:46.131777+00
247	INSERT	247	8	6	1	\N	74.00	2026-12-03 23:51:46.131777+00
248	INSERT	248	8	6	2	\N	47.00	2026-12-03 23:51:46.131777+00
249	INSERT	249	8	6	3	\N	76.00	2026-12-03 23:51:46.131777+00
250	INSERT	250	8	7	1	\N	84.00	2026-12-03 23:51:46.131777+00
251	INSERT	251	8	7	2	\N	69.00	2026-12-03 23:51:46.131777+00
252	INSERT	252	8	7	3	\N	86.00	2026-12-03 23:51:46.131777+00
253	INSERT	253	8	8	1	\N	94.00	2026-12-03 23:51:46.131777+00
254	INSERT	254	8	8	2	\N	79.00	2026-12-03 23:51:46.131777+00
255	INSERT	255	8	8	3	\N	96.00	2026-12-03 23:51:46.131777+00
256	INSERT	256	8	9	1	\N	43.00	2026-12-03 23:51:46.131777+00
257	INSERT	257	8	9	2	\N	89.00	2026-12-03 23:51:46.131777+00
258	INSERT	258	8	9	3	\N	74.00	2026-12-03 23:51:46.131777+00
259	INSERT	259	8	10	1	\N	82.00	2026-12-03 23:51:46.131777+00
260	INSERT	260	8	10	2	\N	67.00	2026-12-03 23:51:46.131777+00
261	INSERT	261	8	10	3	\N	44.00	2026-12-03 23:51:46.131777+00
262	INSERT	262	8	11	1	\N	92.00	2026-12-03 23:51:46.131777+00
263	INSERT	263	8	11	2	\N	77.00	2026-12-03 23:51:46.131777+00
264	INSERT	264	8	11	3	\N	94.00	2026-12-03 23:51:46.131777+00
265	INSERT	265	9	1	1	\N	74.00	2026-12-03 23:51:46.131777+00
266	INSERT	266	9	1	2	\N	91.00	2026-12-03 23:51:46.131777+00
267	INSERT	267	9	1	3	\N	42.00	2026-12-03 23:51:46.131777+00
268	INSERT	268	9	2	1	\N	84.00	2026-12-03 23:51:46.131777+00
269	INSERT	269	9	2	2	\N	69.00	2026-12-03 23:51:46.131777+00
270	INSERT	270	9	2	3	\N	86.00	2026-12-03 23:51:46.131777+00
271	INSERT	271	9	3	1	\N	94.00	2026-12-03 23:51:46.131777+00
272	INSERT	272	9	3	2	\N	79.00	2026-12-03 23:51:46.131777+00
273	INSERT	273	9	3	3	\N	96.00	2026-12-03 23:51:46.131777+00
274	INSERT	274	9	4	1	\N	72.00	2026-12-03 23:51:46.131777+00
275	INSERT	275	9	4	2	\N	55.00	2026-12-03 23:51:46.131777+00
276	INSERT	276	9	4	3	\N	74.00	2026-12-03 23:51:46.131777+00
277	INSERT	277	9	5	1	\N	82.00	2026-12-03 23:51:46.131777+00
278	INSERT	278	9	5	2	\N	67.00	2026-12-03 23:51:46.131777+00
279	INSERT	279	9	5	3	\N	84.00	2026-12-03 23:51:46.131777+00
280	INSERT	280	9	6	1	\N	92.00	2026-12-03 23:51:46.131777+00
281	INSERT	281	9	6	2	\N	77.00	2026-12-03 23:51:46.131777+00
282	INSERT	282	9	6	3	\N	94.00	2026-12-03 23:51:46.131777+00
283	INSERT	283	9	7	1	\N	51.00	2026-12-03 23:51:46.131777+00
284	INSERT	284	9	7	2	\N	87.00	2026-12-03 23:51:46.131777+00
285	INSERT	285	9	7	3	\N	72.00	2026-12-03 23:51:46.131777+00
286	INSERT	286	9	8	1	\N	80.00	2026-12-03 23:51:46.131777+00
287	INSERT	287	9	8	2	\N	65.00	2026-12-03 23:51:46.131777+00
288	INSERT	288	9	8	3	\N	52.00	2026-12-03 23:51:46.131777+00
289	INSERT	289	9	9	1	\N	90.00	2026-12-03 23:51:46.131777+00
290	INSERT	290	9	9	2	\N	75.00	2026-12-03 23:51:46.131777+00
291	INSERT	291	9	9	3	\N	92.00	2026-12-03 23:51:46.131777+00
292	INSERT	292	9	10	1	\N	68.00	2026-12-03 23:51:46.131777+00
293	INSERT	293	9	10	2	\N	85.00	2026-12-03 23:51:46.131777+00
294	INSERT	294	9	10	3	\N	70.00	2026-12-03 23:51:46.131777+00
295	INSERT	295	9	11	1	\N	78.00	2026-12-03 23:51:46.131777+00
296	INSERT	296	9	11	2	\N	48.00	2026-12-03 23:51:46.131777+00
297	INSERT	297	9	11	3	\N	80.00	2026-12-03 23:51:46.131777+00
298	INSERT	298	10	1	1	\N	92.00	2026-12-03 23:51:46.131777+00
299	INSERT	299	10	1	2	\N	77.00	2026-12-03 23:51:46.131777+00
300	INSERT	300	10	1	3	\N	94.00	2026-12-03 23:51:46.131777+00
301	INSERT	301	10	2	1	\N	70.00	2026-12-03 23:51:46.131777+00
302	INSERT	302	10	2	2	\N	46.00	2026-12-03 23:51:46.131777+00
303	INSERT	303	10	2	3	\N	72.00	2026-12-03 23:51:46.131777+00
304	INSERT	304	10	3	1	\N	80.00	2026-12-03 23:51:46.131777+00
305	INSERT	305	10	3	2	\N	65.00	2026-12-03 23:51:46.131777+00
306	INSERT	306	10	3	3	\N	82.00	2026-12-03 23:51:46.131777+00
307	INSERT	307	10	4	1	\N	90.00	2026-12-03 23:51:46.131777+00
308	INSERT	308	10	4	2	\N	75.00	2026-12-03 23:51:46.131777+00
309	INSERT	309	10	4	3	\N	92.00	2026-12-03 23:51:46.131777+00
310	INSERT	310	10	5	1	\N	42.00	2026-12-03 23:51:46.131777+00
311	INSERT	311	10	5	2	\N	85.00	2026-12-03 23:51:46.131777+00
312	INSERT	312	10	5	3	\N	70.00	2026-12-03 23:51:46.131777+00
313	INSERT	313	10	6	1	\N	78.00	2026-12-03 23:51:46.131777+00
314	INSERT	314	10	6	2	\N	95.00	2026-12-03 23:51:46.131777+00
315	INSERT	315	10	6	3	\N	43.00	2026-12-03 23:51:46.131777+00
316	INSERT	316	10	7	1	\N	88.00	2026-12-03 23:51:46.131777+00
317	INSERT	317	10	7	2	\N	73.00	2026-12-03 23:51:46.131777+00
318	INSERT	318	10	7	3	\N	90.00	2026-12-03 23:51:46.131777+00
319	INSERT	319	10	8	1	\N	66.00	2026-12-03 23:51:46.131777+00
320	INSERT	320	10	8	2	\N	83.00	2026-12-03 23:51:46.131777+00
321	INSERT	321	10	8	3	\N	68.00	2026-12-03 23:51:46.131777+00
322	INSERT	322	10	9	1	\N	76.00	2026-12-03 23:51:46.131777+00
323	INSERT	323	10	9	2	\N	56.00	2026-12-03 23:51:46.131777+00
324	INSERT	324	10	9	3	\N	78.00	2026-12-03 23:51:46.131777+00
325	INSERT	325	10	10	1	\N	86.00	2026-12-03 23:51:46.131777+00
326	INSERT	326	10	10	2	\N	71.00	2026-12-03 23:51:46.131777+00
327	INSERT	327	10	10	3	\N	88.00	2026-12-03 23:51:46.131777+00
328	INSERT	328	10	11	1	\N	96.00	2026-12-03 23:51:46.131777+00
329	INSERT	329	10	11	2	\N	81.00	2026-12-03 23:51:46.131777+00
330	INSERT	330	10	11	3	\N	66.00	2026-12-03 23:51:46.131777+00
331	INSERT	331	11	12	1	\N	78.00	2026-12-03 23:51:46.131777+00
332	INSERT	332	11	12	2	\N	95.00	2026-12-03 23:51:46.131777+00
333	INSERT	333	11	12	3	\N	80.00	2026-12-03 23:51:46.131777+00
334	INSERT	334	11	13	1	\N	88.00	2026-12-03 23:51:46.131777+00
335	INSERT	335	11	13	2	\N	73.00	2026-12-03 23:51:46.131777+00
336	INSERT	336	11	13	3	\N	90.00	2026-12-03 23:51:46.131777+00
337	INSERT	337	11	14	1	\N	50.00	2026-12-03 23:51:46.131777+00
338	INSERT	338	11	14	2	\N	83.00	2026-12-03 23:51:46.131777+00
339	INSERT	339	11	14	3	\N	68.00	2026-12-03 23:51:46.131777+00
340	INSERT	340	11	15	1	\N	76.00	2026-12-03 23:51:46.131777+00
341	INSERT	341	11	15	2	\N	93.00	2026-12-03 23:51:46.131777+00
342	INSERT	342	11	15	3	\N	51.00	2026-12-03 23:51:46.131777+00
343	INSERT	343	11	16	1	\N	86.00	2026-12-03 23:51:46.131777+00
344	INSERT	344	11	16	2	\N	71.00	2026-12-03 23:51:46.131777+00
345	INSERT	345	11	16	3	\N	88.00	2026-12-03 23:51:46.131777+00
346	INSERT	346	11	17	1	\N	96.00	2026-12-03 23:51:46.131777+00
347	INSERT	347	11	17	2	\N	81.00	2026-12-03 23:51:46.131777+00
348	INSERT	348	11	17	3	\N	66.00	2026-12-03 23:51:46.131777+00
349	INSERT	349	11	18	1	\N	74.00	2026-12-03 23:51:46.131777+00
350	INSERT	350	11	18	2	\N	47.00	2026-12-03 23:51:46.131777+00
351	INSERT	351	11	18	3	\N	76.00	2026-12-03 23:51:46.131777+00
352	INSERT	352	11	19	1	\N	84.00	2026-12-03 23:51:46.131777+00
353	INSERT	353	11	19	2	\N	69.00	2026-12-03 23:51:46.131777+00
354	INSERT	354	11	19	3	\N	86.00	2026-12-03 23:51:46.131777+00
355	INSERT	355	11	20	1	\N	94.00	2026-12-03 23:51:46.131777+00
356	INSERT	356	11	20	2	\N	79.00	2026-12-03 23:51:46.131777+00
357	INSERT	357	11	20	3	\N	96.00	2026-12-03 23:51:46.131777+00
358	INSERT	358	11	21	1	\N	43.00	2026-12-03 23:51:46.131777+00
359	INSERT	359	11	21	2	\N	89.00	2026-12-03 23:51:46.131777+00
360	INSERT	360	11	21	3	\N	74.00	2026-12-03 23:51:46.131777+00
361	INSERT	361	11	22	1	\N	82.00	2026-12-03 23:51:46.131777+00
362	INSERT	362	11	22	2	\N	67.00	2026-12-03 23:51:46.131777+00
363	INSERT	363	11	22	3	\N	44.00	2026-12-03 23:51:46.131777+00
364	INSERT	364	12	12	1	\N	58.00	2026-12-03 23:51:46.131777+00
365	INSERT	365	12	12	2	\N	81.00	2026-12-03 23:51:46.131777+00
366	INSERT	366	12	12	3	\N	66.00	2026-12-03 23:51:46.131777+00
367	INSERT	367	12	13	1	\N	74.00	2026-12-03 23:51:46.131777+00
368	INSERT	368	12	13	2	\N	91.00	2026-12-03 23:51:46.131777+00
369	INSERT	369	12	13	3	\N	42.00	2026-12-03 23:51:46.131777+00
370	INSERT	370	12	14	1	\N	84.00	2026-12-03 23:51:46.131777+00
371	INSERT	371	12	14	2	\N	69.00	2026-12-03 23:51:46.131777+00
372	INSERT	372	12	14	3	\N	86.00	2026-12-03 23:51:46.131777+00
373	INSERT	373	12	15	1	\N	94.00	2026-12-03 23:51:46.131777+00
374	INSERT	374	12	15	2	\N	79.00	2026-12-03 23:51:46.131777+00
375	INSERT	375	12	15	3	\N	96.00	2026-12-03 23:51:46.131777+00
376	INSERT	376	12	16	1	\N	72.00	2026-12-03 23:51:46.131777+00
377	INSERT	377	12	16	2	\N	55.00	2026-12-03 23:51:46.131777+00
378	INSERT	378	12	16	3	\N	74.00	2026-12-03 23:51:46.131777+00
379	INSERT	379	12	17	1	\N	82.00	2026-12-03 23:51:46.131777+00
380	INSERT	380	12	17	2	\N	67.00	2026-12-03 23:51:46.131777+00
381	INSERT	381	12	17	3	\N	84.00	2026-12-03 23:51:46.131777+00
382	INSERT	382	12	18	1	\N	92.00	2026-12-03 23:51:46.131777+00
383	INSERT	383	12	18	2	\N	77.00	2026-12-03 23:51:46.131777+00
384	INSERT	384	12	18	3	\N	94.00	2026-12-03 23:51:46.131777+00
385	INSERT	385	12	19	1	\N	51.00	2026-12-03 23:51:46.131777+00
386	INSERT	386	12	19	2	\N	87.00	2026-12-03 23:51:46.131777+00
387	INSERT	387	12	19	3	\N	72.00	2026-12-03 23:51:46.131777+00
388	INSERT	388	12	20	1	\N	80.00	2026-12-03 23:51:46.131777+00
389	INSERT	389	12	20	2	\N	65.00	2026-12-03 23:51:46.131777+00
390	INSERT	390	12	20	3	\N	52.00	2026-12-03 23:51:46.131777+00
391	INSERT	391	12	21	1	\N	90.00	2026-12-03 23:51:46.131777+00
392	INSERT	392	12	21	2	\N	75.00	2026-12-03 23:51:46.131777+00
393	INSERT	393	12	21	3	\N	92.00	2026-12-03 23:51:46.131777+00
394	INSERT	394	12	22	1	\N	68.00	2026-12-03 23:51:46.131777+00
395	INSERT	395	12	22	2	\N	85.00	2026-12-03 23:51:46.131777+00
396	INSERT	396	12	22	3	\N	70.00	2026-12-03 23:51:46.131777+00
397	INSERT	397	13	12	1	\N	82.00	2026-12-03 23:51:46.131777+00
398	INSERT	398	13	12	2	\N	67.00	2026-12-03 23:51:46.131777+00
399	INSERT	399	13	12	3	\N	84.00	2026-12-03 23:51:46.131777+00
400	INSERT	400	13	13	1	\N	92.00	2026-12-03 23:51:46.131777+00
401	INSERT	401	13	13	2	\N	77.00	2026-12-03 23:51:46.131777+00
402	INSERT	402	13	13	3	\N	94.00	2026-12-03 23:51:46.131777+00
403	INSERT	403	13	14	1	\N	70.00	2026-12-03 23:51:46.131777+00
404	INSERT	404	13	14	2	\N	46.00	2026-12-03 23:51:46.131777+00
405	INSERT	405	13	14	3	\N	72.00	2026-12-03 23:51:46.131777+00
406	INSERT	406	13	15	1	\N	80.00	2026-12-03 23:51:46.131777+00
407	INSERT	407	13	15	2	\N	65.00	2026-12-03 23:51:46.131777+00
408	INSERT	408	13	15	3	\N	82.00	2026-12-03 23:51:46.131777+00
409	INSERT	409	13	16	1	\N	90.00	2026-12-03 23:51:46.131777+00
410	INSERT	410	13	16	2	\N	75.00	2026-12-03 23:51:46.131777+00
411	INSERT	411	13	16	3	\N	92.00	2026-12-03 23:51:46.131777+00
412	INSERT	412	13	17	1	\N	42.00	2026-12-03 23:51:46.131777+00
413	INSERT	413	13	17	2	\N	85.00	2026-12-03 23:51:46.131777+00
414	INSERT	414	13	17	3	\N	70.00	2026-12-03 23:51:46.131777+00
415	INSERT	415	13	18	1	\N	78.00	2026-12-03 23:51:46.131777+00
416	INSERT	416	13	18	2	\N	95.00	2026-12-03 23:51:46.131777+00
417	INSERT	417	13	18	3	\N	43.00	2026-12-03 23:51:46.131777+00
418	INSERT	418	13	19	1	\N	88.00	2026-12-03 23:51:46.131777+00
419	INSERT	419	13	19	2	\N	73.00	2026-12-03 23:51:46.131777+00
420	INSERT	420	13	19	3	\N	90.00	2026-12-03 23:51:46.131777+00
421	INSERT	421	13	20	1	\N	66.00	2026-12-03 23:51:46.131777+00
422	INSERT	422	13	20	2	\N	83.00	2026-12-03 23:51:46.131777+00
423	INSERT	423	13	20	3	\N	68.00	2026-12-03 23:51:46.131777+00
424	INSERT	424	13	21	1	\N	76.00	2026-12-03 23:51:46.131777+00
425	INSERT	425	13	21	2	\N	56.00	2026-12-03 23:51:46.131777+00
426	INSERT	426	13	21	3	\N	78.00	2026-12-03 23:51:46.131777+00
427	INSERT	427	13	22	1	\N	86.00	2026-12-03 23:51:46.131777+00
428	INSERT	428	13	22	2	\N	71.00	2026-12-03 23:51:46.131777+00
429	INSERT	429	13	22	3	\N	88.00	2026-12-03 23:51:46.131777+00
430	INSERT	430	14	12	1	\N	68.00	2026-12-03 23:51:46.131777+00
431	INSERT	431	14	12	2	\N	54.00	2026-12-03 23:51:46.131777+00
432	INSERT	432	14	12	3	\N	70.00	2026-12-03 23:51:46.131777+00
433	INSERT	433	14	13	1	\N	78.00	2026-12-03 23:51:46.131777+00
434	INSERT	434	14	13	2	\N	95.00	2026-12-03 23:51:46.131777+00
435	INSERT	435	14	13	3	\N	80.00	2026-12-03 23:51:46.131777+00
436	INSERT	436	14	14	1	\N	88.00	2026-12-03 23:51:46.131777+00
437	INSERT	437	14	14	2	\N	73.00	2026-12-03 23:51:46.131777+00
438	INSERT	438	14	14	3	\N	90.00	2026-12-03 23:51:46.131777+00
439	INSERT	439	14	15	1	\N	50.00	2026-12-03 23:51:46.131777+00
440	INSERT	440	14	15	2	\N	83.00	2026-12-03 23:51:46.131777+00
441	INSERT	441	14	15	3	\N	68.00	2026-12-03 23:51:46.131777+00
442	INSERT	442	14	16	1	\N	76.00	2026-12-03 23:51:46.131777+00
443	INSERT	443	14	16	2	\N	93.00	2026-12-03 23:51:46.131777+00
444	INSERT	444	14	16	3	\N	51.00	2026-12-03 23:51:46.131777+00
445	INSERT	445	14	17	1	\N	86.00	2026-12-03 23:51:46.131777+00
446	INSERT	446	14	17	2	\N	71.00	2026-12-03 23:51:46.131777+00
447	INSERT	447	14	17	3	\N	88.00	2026-12-03 23:51:46.131777+00
448	INSERT	448	14	18	1	\N	96.00	2026-12-03 23:51:46.131777+00
449	INSERT	449	14	18	2	\N	81.00	2026-12-03 23:51:46.131777+00
450	INSERT	450	14	18	3	\N	66.00	2026-12-03 23:51:46.131777+00
451	INSERT	451	14	19	1	\N	74.00	2026-12-03 23:51:46.131777+00
452	INSERT	452	14	19	2	\N	47.00	2026-12-03 23:51:46.131777+00
453	INSERT	453	14	19	3	\N	76.00	2026-12-03 23:51:46.131777+00
454	INSERT	454	14	20	1	\N	84.00	2026-12-03 23:51:46.131777+00
455	INSERT	455	14	20	2	\N	69.00	2026-12-03 23:51:46.131777+00
456	INSERT	456	14	20	3	\N	86.00	2026-12-03 23:51:46.131777+00
457	INSERT	457	14	21	1	\N	94.00	2026-12-03 23:51:46.131777+00
458	INSERT	458	14	21	2	\N	79.00	2026-12-03 23:51:46.131777+00
459	INSERT	459	14	21	3	\N	96.00	2026-12-03 23:51:46.131777+00
460	INSERT	460	14	22	1	\N	43.00	2026-12-03 23:51:46.131777+00
461	INSERT	461	14	22	2	\N	89.00	2026-12-03 23:51:46.131777+00
462	INSERT	462	14	22	3	\N	74.00	2026-12-03 23:51:46.131777+00
463	INSERT	463	15	12	1	\N	86.00	2026-12-03 23:51:46.131777+00
464	INSERT	464	15	12	2	\N	71.00	2026-12-03 23:51:46.131777+00
465	INSERT	465	15	12	3	\N	88.00	2026-12-03 23:51:46.131777+00
466	INSERT	466	15	13	1	\N	58.00	2026-12-03 23:51:46.131777+00
467	INSERT	467	15	13	2	\N	81.00	2026-12-03 23:51:46.131777+00
468	INSERT	468	15	13	3	\N	66.00	2026-12-03 23:51:46.131777+00
469	INSERT	469	15	14	1	\N	74.00	2026-12-03 23:51:46.131777+00
470	INSERT	470	15	14	2	\N	91.00	2026-12-03 23:51:46.131777+00
471	INSERT	471	15	14	3	\N	42.00	2026-12-03 23:51:46.131777+00
472	INSERT	472	15	15	1	\N	84.00	2026-12-03 23:51:46.131777+00
473	INSERT	473	15	15	2	\N	69.00	2026-12-03 23:51:46.131777+00
474	INSERT	474	15	15	3	\N	86.00	2026-12-03 23:51:46.131777+00
475	INSERT	475	15	16	1	\N	94.00	2026-12-03 23:51:46.131777+00
476	INSERT	476	15	16	2	\N	79.00	2026-12-03 23:51:46.131777+00
477	INSERT	477	15	16	3	\N	96.00	2026-12-03 23:51:46.131777+00
478	INSERT	478	15	17	1	\N	72.00	2026-12-03 23:51:46.131777+00
479	INSERT	479	15	17	2	\N	55.00	2026-12-03 23:51:46.131777+00
480	INSERT	480	15	17	3	\N	74.00	2026-12-03 23:51:46.131777+00
481	INSERT	481	15	18	1	\N	82.00	2026-12-03 23:51:46.131777+00
482	INSERT	482	15	18	2	\N	67.00	2026-12-03 23:51:46.131777+00
483	INSERT	483	15	18	3	\N	84.00	2026-12-03 23:51:46.131777+00
484	INSERT	484	15	19	1	\N	92.00	2026-12-03 23:51:46.131777+00
485	INSERT	485	15	19	2	\N	77.00	2026-12-03 23:51:46.131777+00
486	INSERT	486	15	19	3	\N	94.00	2026-12-03 23:51:46.131777+00
487	INSERT	487	15	20	1	\N	51.00	2026-12-03 23:51:46.131777+00
488	INSERT	488	15	20	2	\N	87.00	2026-12-03 23:51:46.131777+00
489	INSERT	489	15	20	3	\N	72.00	2026-12-03 23:51:46.131777+00
490	INSERT	490	15	21	1	\N	80.00	2026-12-03 23:51:46.131777+00
491	INSERT	491	15	21	2	\N	65.00	2026-12-03 23:51:46.131777+00
492	INSERT	492	15	21	3	\N	52.00	2026-12-03 23:51:46.131777+00
493	INSERT	493	15	22	1	\N	90.00	2026-12-03 23:51:46.131777+00
494	INSERT	494	15	22	2	\N	75.00	2026-12-03 23:51:46.131777+00
495	INSERT	495	15	22	3	\N	92.00	2026-12-03 23:51:46.131777+00
496	INSERT	496	16	12	1	\N	72.00	2026-12-03 23:51:46.131777+00
497	INSERT	497	16	12	2	\N	89.00	2026-12-03 23:51:46.131777+00
498	INSERT	498	16	12	3	\N	50.00	2026-12-03 23:51:46.131777+00
499	INSERT	499	16	13	1	\N	82.00	2026-12-03 23:51:46.131777+00
500	INSERT	500	16	13	2	\N	67.00	2026-12-03 23:51:46.131777+00
501	INSERT	501	16	13	3	\N	84.00	2026-12-03 23:51:46.131777+00
502	INSERT	502	16	14	1	\N	92.00	2026-12-03 23:51:46.131777+00
503	INSERT	503	16	14	2	\N	77.00	2026-12-03 23:51:46.131777+00
504	INSERT	504	16	14	3	\N	94.00	2026-12-03 23:51:46.131777+00
505	INSERT	505	16	15	1	\N	70.00	2026-12-03 23:51:46.131777+00
506	INSERT	506	16	15	2	\N	46.00	2026-12-03 23:51:46.131777+00
507	INSERT	507	16	15	3	\N	72.00	2026-12-03 23:51:46.131777+00
508	INSERT	508	16	16	1	\N	80.00	2026-12-03 23:51:46.131777+00
509	INSERT	509	16	16	2	\N	65.00	2026-12-03 23:51:46.131777+00
510	INSERT	510	16	16	3	\N	82.00	2026-12-03 23:51:46.131777+00
511	INSERT	511	16	17	1	\N	90.00	2026-12-03 23:51:46.131777+00
512	INSERT	512	16	17	2	\N	75.00	2026-12-03 23:51:46.131777+00
513	INSERT	513	16	17	3	\N	92.00	2026-12-03 23:51:46.131777+00
514	INSERT	514	16	18	1	\N	42.00	2026-12-03 23:51:46.131777+00
515	INSERT	515	16	18	2	\N	85.00	2026-12-03 23:51:46.131777+00
516	INSERT	516	16	18	3	\N	70.00	2026-12-03 23:51:46.131777+00
517	INSERT	517	16	19	1	\N	78.00	2026-12-03 23:51:46.131777+00
518	INSERT	518	16	19	2	\N	95.00	2026-12-03 23:51:46.131777+00
519	INSERT	519	16	19	3	\N	43.00	2026-12-03 23:51:46.131777+00
520	INSERT	520	16	20	1	\N	88.00	2026-12-03 23:51:46.131777+00
521	INSERT	521	16	20	2	\N	73.00	2026-12-03 23:51:46.131777+00
522	INSERT	522	16	20	3	\N	90.00	2026-12-03 23:51:46.131777+00
523	INSERT	523	16	21	1	\N	66.00	2026-12-03 23:51:46.131777+00
524	INSERT	524	16	21	2	\N	83.00	2026-12-03 23:51:46.131777+00
525	INSERT	525	16	21	3	\N	68.00	2026-12-03 23:51:46.131777+00
526	INSERT	526	16	22	1	\N	76.00	2026-12-03 23:51:46.131777+00
527	INSERT	527	16	22	2	\N	56.00	2026-12-03 23:51:46.131777+00
528	INSERT	528	16	22	3	\N	78.00	2026-12-03 23:51:46.131777+00
529	INSERT	529	17	12	1	\N	90.00	2026-12-03 23:51:46.131777+00
530	INSERT	530	17	12	2	\N	75.00	2026-12-03 23:51:46.131777+00
531	INSERT	531	17	12	3	\N	92.00	2026-12-03 23:51:46.131777+00
532	INSERT	532	17	13	1	\N	68.00	2026-12-03 23:51:46.131777+00
533	INSERT	533	17	13	2	\N	54.00	2026-12-03 23:51:46.131777+00
534	INSERT	534	17	13	3	\N	70.00	2026-12-03 23:51:46.131777+00
535	INSERT	535	17	14	1	\N	78.00	2026-12-03 23:51:46.131777+00
536	INSERT	536	17	14	2	\N	95.00	2026-12-03 23:51:46.131777+00
537	INSERT	537	17	14	3	\N	80.00	2026-12-03 23:51:46.131777+00
538	INSERT	538	17	15	1	\N	88.00	2026-12-03 23:51:46.131777+00
539	INSERT	539	17	15	2	\N	73.00	2026-12-03 23:51:46.131777+00
540	INSERT	540	17	15	3	\N	90.00	2026-12-03 23:51:46.131777+00
541	INSERT	541	17	16	1	\N	50.00	2026-12-03 23:51:46.131777+00
542	INSERT	542	17	16	2	\N	83.00	2026-12-03 23:51:46.131777+00
543	INSERT	543	17	16	3	\N	68.00	2026-12-03 23:51:46.131777+00
544	INSERT	544	17	17	1	\N	76.00	2026-12-03 23:51:46.131777+00
545	INSERT	545	17	17	2	\N	93.00	2026-12-03 23:51:46.131777+00
546	INSERT	546	17	17	3	\N	51.00	2026-12-03 23:51:46.131777+00
547	INSERT	547	17	18	1	\N	86.00	2026-12-03 23:51:46.131777+00
548	INSERT	548	17	18	2	\N	71.00	2026-12-03 23:51:46.131777+00
549	INSERT	549	17	18	3	\N	88.00	2026-12-03 23:51:46.131777+00
550	INSERT	550	17	19	1	\N	96.00	2026-12-03 23:51:46.131777+00
551	INSERT	551	17	19	2	\N	81.00	2026-12-03 23:51:46.131777+00
552	INSERT	552	17	19	3	\N	66.00	2026-12-03 23:51:46.131777+00
553	INSERT	553	17	20	1	\N	74.00	2026-12-03 23:51:46.131777+00
554	INSERT	554	17	20	2	\N	47.00	2026-12-03 23:51:46.131777+00
555	INSERT	555	17	20	3	\N	76.00	2026-12-03 23:51:46.131777+00
556	INSERT	556	17	21	1	\N	84.00	2026-12-03 23:51:46.131777+00
557	INSERT	557	17	21	2	\N	69.00	2026-12-03 23:51:46.131777+00
558	INSERT	558	17	21	3	\N	86.00	2026-12-03 23:51:46.131777+00
559	INSERT	559	17	22	1	\N	94.00	2026-12-03 23:51:46.131777+00
560	INSERT	560	17	22	2	\N	79.00	2026-12-03 23:51:46.131777+00
561	INSERT	561	17	22	3	\N	96.00	2026-12-03 23:51:46.131777+00
562	INSERT	562	18	12	1	\N	76.00	2026-12-03 23:51:46.131777+00
563	INSERT	563	18	12	2	\N	93.00	2026-12-03 23:51:46.131777+00
564	INSERT	564	18	12	3	\N	78.00	2026-12-03 23:51:46.131777+00
565	INSERT	565	18	13	1	\N	86.00	2026-12-03 23:51:46.131777+00
566	INSERT	566	18	13	2	\N	71.00	2026-12-03 23:51:46.131777+00
567	INSERT	567	18	13	3	\N	88.00	2026-12-03 23:51:46.131777+00
568	INSERT	568	18	14	1	\N	58.00	2026-12-03 23:51:46.131777+00
569	INSERT	569	18	14	2	\N	81.00	2026-12-03 23:51:46.131777+00
570	INSERT	570	18	14	3	\N	66.00	2026-12-03 23:51:46.131777+00
571	INSERT	571	18	15	1	\N	74.00	2026-12-03 23:51:46.131777+00
572	INSERT	572	18	15	2	\N	91.00	2026-12-03 23:51:46.131777+00
573	INSERT	573	18	15	3	\N	42.00	2026-12-03 23:51:46.131777+00
574	INSERT	574	18	16	1	\N	84.00	2026-12-03 23:51:46.131777+00
575	INSERT	575	18	16	2	\N	69.00	2026-12-03 23:51:46.131777+00
576	INSERT	576	18	16	3	\N	86.00	2026-12-03 23:51:46.131777+00
577	INSERT	577	18	17	1	\N	94.00	2026-12-03 23:51:46.131777+00
578	INSERT	578	18	17	2	\N	79.00	2026-12-03 23:51:46.131777+00
579	INSERT	579	18	17	3	\N	96.00	2026-12-03 23:51:46.131777+00
580	INSERT	580	18	18	1	\N	72.00	2026-12-03 23:51:46.131777+00
581	INSERT	581	18	18	2	\N	55.00	2026-12-03 23:51:46.131777+00
582	INSERT	582	18	18	3	\N	74.00	2026-12-03 23:51:46.131777+00
583	INSERT	583	18	19	1	\N	82.00	2026-12-03 23:51:46.131777+00
584	INSERT	584	18	19	2	\N	67.00	2026-12-03 23:51:46.131777+00
585	INSERT	585	18	19	3	\N	84.00	2026-12-03 23:51:46.131777+00
586	INSERT	586	18	20	1	\N	92.00	2026-12-03 23:51:46.131777+00
587	INSERT	587	18	20	2	\N	77.00	2026-12-03 23:51:46.131777+00
588	INSERT	588	18	20	3	\N	94.00	2026-12-03 23:51:46.131777+00
589	INSERT	589	18	21	1	\N	51.00	2026-12-03 23:51:46.131777+00
590	INSERT	590	18	21	2	\N	87.00	2026-12-03 23:51:46.131777+00
591	INSERT	591	18	21	3	\N	72.00	2026-12-03 23:51:46.131777+00
592	INSERT	592	18	22	1	\N	80.00	2026-12-03 23:51:46.131777+00
593	INSERT	593	18	22	2	\N	65.00	2026-12-03 23:51:46.131777+00
594	INSERT	594	18	22	3	\N	52.00	2026-12-03 23:51:46.131777+00
595	INSERT	595	19	12	1	\N	49.00	2026-12-03 23:51:46.131777+00
596	INSERT	596	19	12	2	\N	79.00	2026-12-03 23:51:46.131777+00
597	INSERT	597	19	12	3	\N	96.00	2026-12-03 23:51:46.131777+00
598	INSERT	598	19	13	1	\N	72.00	2026-12-03 23:51:46.131777+00
599	INSERT	599	19	13	2	\N	89.00	2026-12-03 23:51:46.131777+00
600	INSERT	600	19	13	3	\N	50.00	2026-12-03 23:51:46.131777+00
601	INSERT	601	19	14	1	\N	82.00	2026-12-03 23:51:46.131777+00
602	INSERT	602	19	14	2	\N	67.00	2026-12-03 23:51:46.131777+00
603	INSERT	603	19	14	3	\N	84.00	2026-12-03 23:51:46.131777+00
604	INSERT	604	19	15	1	\N	92.00	2026-12-03 23:51:46.131777+00
605	INSERT	605	19	15	2	\N	77.00	2026-12-03 23:51:46.131777+00
606	INSERT	606	19	15	3	\N	94.00	2026-12-03 23:51:46.131777+00
607	INSERT	607	19	16	1	\N	70.00	2026-12-03 23:51:46.131777+00
608	INSERT	608	19	16	2	\N	46.00	2026-12-03 23:51:46.131777+00
609	INSERT	609	19	16	3	\N	72.00	2026-12-03 23:51:46.131777+00
610	INSERT	610	19	17	1	\N	80.00	2026-12-03 23:51:46.131777+00
611	INSERT	611	19	17	2	\N	65.00	2026-12-03 23:51:46.131777+00
612	INSERT	612	19	17	3	\N	82.00	2026-12-03 23:51:46.131777+00
613	INSERT	613	19	18	1	\N	90.00	2026-12-03 23:51:46.131777+00
614	INSERT	614	19	18	2	\N	75.00	2026-12-03 23:51:46.131777+00
615	INSERT	615	19	18	3	\N	92.00	2026-12-03 23:51:46.131777+00
616	INSERT	616	19	19	1	\N	42.00	2026-12-03 23:51:46.131777+00
617	INSERT	617	19	19	2	\N	85.00	2026-12-03 23:51:46.131777+00
618	INSERT	618	19	19	3	\N	70.00	2026-12-03 23:51:46.131777+00
619	INSERT	619	19	20	1	\N	78.00	2026-12-03 23:51:46.131777+00
620	INSERT	620	19	20	2	\N	95.00	2026-12-03 23:51:46.131777+00
621	INSERT	621	19	20	3	\N	43.00	2026-12-03 23:51:46.131777+00
622	INSERT	622	19	21	1	\N	88.00	2026-12-03 23:51:46.131777+00
623	INSERT	623	19	21	2	\N	73.00	2026-12-03 23:51:46.131777+00
624	INSERT	624	19	21	3	\N	90.00	2026-12-03 23:51:46.131777+00
625	INSERT	625	19	22	1	\N	66.00	2026-12-03 23:51:46.131777+00
626	INSERT	626	19	22	2	\N	83.00	2026-12-03 23:51:46.131777+00
627	INSERT	627	19	22	3	\N	68.00	2026-12-03 23:51:46.131777+00
628	INSERT	628	20	12	1	\N	80.00	2026-12-03 23:51:46.131777+00
629	INSERT	629	20	12	2	\N	65.00	2026-12-03 23:51:46.131777+00
630	INSERT	630	20	12	3	\N	82.00	2026-12-03 23:51:46.131777+00
631	INSERT	631	20	13	1	\N	90.00	2026-12-03 23:51:46.131777+00
632	INSERT	632	20	13	2	\N	75.00	2026-12-03 23:51:46.131777+00
633	INSERT	633	20	13	3	\N	92.00	2026-12-03 23:51:46.131777+00
634	INSERT	634	20	14	1	\N	68.00	2026-12-03 23:51:46.131777+00
635	INSERT	635	20	14	2	\N	54.00	2026-12-03 23:51:46.131777+00
636	INSERT	636	20	14	3	\N	70.00	2026-12-03 23:51:46.131777+00
637	INSERT	637	20	15	1	\N	78.00	2026-12-03 23:51:46.131777+00
638	INSERT	638	20	15	2	\N	95.00	2026-12-03 23:51:46.131777+00
639	INSERT	639	20	15	3	\N	80.00	2026-12-03 23:51:46.131777+00
640	INSERT	640	20	16	1	\N	88.00	2026-12-03 23:51:46.131777+00
641	INSERT	641	20	16	2	\N	73.00	2026-12-03 23:51:46.131777+00
642	INSERT	642	20	16	3	\N	90.00	2026-12-03 23:51:46.131777+00
643	INSERT	643	20	17	1	\N	50.00	2026-12-03 23:51:46.131777+00
644	INSERT	644	20	17	2	\N	83.00	2026-12-03 23:51:46.131777+00
645	INSERT	645	20	17	3	\N	68.00	2026-12-03 23:51:46.131777+00
646	INSERT	646	20	18	1	\N	76.00	2026-12-03 23:51:46.131777+00
647	INSERT	647	20	18	2	\N	93.00	2026-12-03 23:51:46.131777+00
648	INSERT	648	20	18	3	\N	51.00	2026-12-03 23:51:46.131777+00
649	INSERT	649	20	19	1	\N	86.00	2026-12-03 23:51:46.131777+00
650	INSERT	650	20	19	2	\N	71.00	2026-12-03 23:51:46.131777+00
651	INSERT	651	20	19	3	\N	88.00	2026-12-03 23:51:46.131777+00
652	INSERT	652	20	20	1	\N	96.00	2026-12-03 23:51:46.131777+00
653	INSERT	653	20	20	2	\N	81.00	2026-12-03 23:51:46.131777+00
654	INSERT	654	20	20	3	\N	66.00	2026-12-03 23:51:46.131777+00
655	INSERT	655	20	21	1	\N	74.00	2026-12-03 23:51:46.131777+00
656	INSERT	656	20	21	2	\N	47.00	2026-12-03 23:51:46.131777+00
657	INSERT	657	20	21	3	\N	76.00	2026-12-03 23:51:46.131777+00
658	INSERT	658	20	22	1	\N	84.00	2026-12-03 23:51:46.131777+00
659	INSERT	659	20	22	2	\N	69.00	2026-12-03 23:51:46.131777+00
660	INSERT	660	20	22	3	\N	86.00	2026-12-03 23:51:46.131777+00
661	INSERT	661	21	23	1	\N	66.00	2026-12-03 23:51:46.131777+00
662	INSERT	662	21	23	2	\N	45.00	2026-12-03 23:51:46.131777+00
663	INSERT	663	21	23	3	\N	68.00	2026-12-03 23:51:46.131777+00
664	INSERT	664	21	24	1	\N	76.00	2026-12-03 23:51:46.131777+00
665	INSERT	665	21	24	2	\N	93.00	2026-12-03 23:51:46.131777+00
666	INSERT	666	21	24	3	\N	78.00	2026-12-03 23:51:46.131777+00
667	INSERT	667	21	25	1	\N	86.00	2026-12-03 23:51:46.131777+00
668	INSERT	668	21	25	2	\N	71.00	2026-12-03 23:51:46.131777+00
669	INSERT	669	21	25	3	\N	88.00	2026-12-03 23:51:46.131777+00
670	INSERT	670	21	26	1	\N	58.00	2026-12-03 23:51:46.131777+00
671	INSERT	671	21	26	2	\N	81.00	2026-12-03 23:51:46.131777+00
672	INSERT	672	21	26	3	\N	66.00	2026-12-03 23:51:46.131777+00
673	INSERT	673	21	27	1	\N	74.00	2026-12-03 23:51:46.131777+00
674	INSERT	674	21	27	2	\N	91.00	2026-12-03 23:51:46.131777+00
675	INSERT	675	21	27	3	\N	42.00	2026-12-03 23:51:46.131777+00
676	INSERT	676	21	28	1	\N	84.00	2026-12-03 23:51:46.131777+00
677	INSERT	677	21	28	2	\N	69.00	2026-12-03 23:51:46.131777+00
678	INSERT	678	21	28	3	\N	86.00	2026-12-03 23:51:46.131777+00
679	INSERT	679	21	29	1	\N	94.00	2026-12-03 23:51:46.131777+00
680	INSERT	680	21	29	2	\N	79.00	2026-12-03 23:51:46.131777+00
681	INSERT	681	21	29	3	\N	96.00	2026-12-03 23:51:46.131777+00
682	INSERT	682	21	30	1	\N	72.00	2026-12-03 23:51:46.131777+00
683	INSERT	683	21	30	2	\N	55.00	2026-12-03 23:51:46.131777+00
684	INSERT	684	21	30	3	\N	74.00	2026-12-03 23:51:46.131777+00
685	INSERT	685	21	31	1	\N	82.00	2026-12-03 23:51:46.131777+00
686	INSERT	686	21	31	2	\N	67.00	2026-12-03 23:51:46.131777+00
687	INSERT	687	21	31	3	\N	84.00	2026-12-03 23:51:46.131777+00
688	INSERT	688	21	32	1	\N	92.00	2026-12-03 23:51:46.131777+00
689	INSERT	689	21	32	2	\N	77.00	2026-12-03 23:51:46.131777+00
690	INSERT	690	21	32	3	\N	94.00	2026-12-03 23:51:46.131777+00
691	INSERT	691	21	33	1	\N	51.00	2026-12-03 23:51:46.131777+00
692	INSERT	692	21	33	2	\N	87.00	2026-12-03 23:51:46.131777+00
693	INSERT	693	21	33	3	\N	72.00	2026-12-03 23:51:46.131777+00
694	INSERT	694	22	23	1	\N	84.00	2026-12-03 23:51:46.131777+00
695	INSERT	695	22	23	2	\N	69.00	2026-12-03 23:51:46.131777+00
696	INSERT	696	22	23	3	\N	86.00	2026-12-03 23:51:46.131777+00
697	INSERT	697	22	24	1	\N	49.00	2026-12-03 23:51:46.131777+00
698	INSERT	698	22	24	2	\N	79.00	2026-12-03 23:51:46.131777+00
699	INSERT	699	22	24	3	\N	96.00	2026-12-03 23:51:46.131777+00
700	INSERT	700	22	25	1	\N	72.00	2026-12-03 23:51:46.131777+00
701	INSERT	701	22	25	2	\N	89.00	2026-12-03 23:51:46.131777+00
702	INSERT	702	22	25	3	\N	50.00	2026-12-03 23:51:46.131777+00
703	INSERT	703	22	26	1	\N	82.00	2026-12-03 23:51:46.131777+00
704	INSERT	704	22	26	2	\N	67.00	2026-12-03 23:51:46.131777+00
705	INSERT	705	22	26	3	\N	84.00	2026-12-03 23:51:46.131777+00
706	INSERT	706	22	27	1	\N	92.00	2026-12-03 23:51:46.131777+00
707	INSERT	707	22	27	2	\N	77.00	2026-12-03 23:51:46.131777+00
708	INSERT	708	22	27	3	\N	94.00	2026-12-03 23:51:46.131777+00
709	INSERT	709	22	28	1	\N	70.00	2026-12-03 23:51:46.131777+00
710	INSERT	710	22	28	2	\N	46.00	2026-12-03 23:51:46.131777+00
711	INSERT	711	22	28	3	\N	72.00	2026-12-03 23:51:46.131777+00
712	INSERT	712	22	29	1	\N	80.00	2026-12-03 23:51:46.131777+00
713	INSERT	713	22	29	2	\N	65.00	2026-12-03 23:51:46.131777+00
714	INSERT	714	22	29	3	\N	82.00	2026-12-03 23:51:46.131777+00
715	INSERT	715	22	30	1	\N	90.00	2026-12-03 23:51:46.131777+00
716	INSERT	716	22	30	2	\N	75.00	2026-12-03 23:51:46.131777+00
717	INSERT	717	22	30	3	\N	92.00	2026-12-03 23:51:46.131777+00
718	INSERT	718	22	31	1	\N	42.00	2026-12-03 23:51:46.131777+00
719	INSERT	719	22	31	2	\N	85.00	2026-12-03 23:51:46.131777+00
720	INSERT	720	22	31	3	\N	70.00	2026-12-03 23:51:46.131777+00
721	INSERT	721	22	32	1	\N	78.00	2026-12-03 23:51:46.131777+00
722	INSERT	722	22	32	2	\N	95.00	2026-12-03 23:51:46.131777+00
723	INSERT	723	22	32	3	\N	43.00	2026-12-03 23:51:46.131777+00
724	INSERT	724	22	33	1	\N	88.00	2026-12-03 23:51:46.131777+00
725	INSERT	725	22	33	2	\N	73.00	2026-12-03 23:51:46.131777+00
726	INSERT	726	22	33	3	\N	90.00	2026-12-03 23:51:46.131777+00
727	INSERT	727	23	23	1	\N	70.00	2026-12-03 23:51:46.131777+00
728	INSERT	728	23	23	2	\N	87.00	2026-12-03 23:51:46.131777+00
729	INSERT	729	23	23	3	\N	58.00	2026-12-03 23:51:46.131777+00
730	INSERT	730	23	24	1	\N	80.00	2026-12-03 23:51:46.131777+00
731	INSERT	731	23	24	2	\N	65.00	2026-12-03 23:51:46.131777+00
732	INSERT	732	23	24	3	\N	82.00	2026-12-03 23:51:46.131777+00
733	INSERT	733	23	25	1	\N	90.00	2026-12-03 23:51:46.131777+00
734	INSERT	734	23	25	2	\N	75.00	2026-12-03 23:51:46.131777+00
735	INSERT	735	23	25	3	\N	92.00	2026-12-03 23:51:46.131777+00
736	INSERT	736	23	26	1	\N	68.00	2026-12-03 23:51:46.131777+00
737	INSERT	737	23	26	2	\N	54.00	2026-12-03 23:51:46.131777+00
738	INSERT	738	23	26	3	\N	70.00	2026-12-03 23:51:46.131777+00
739	INSERT	739	23	27	1	\N	78.00	2026-12-03 23:51:46.131777+00
740	INSERT	740	23	27	2	\N	95.00	2026-12-03 23:51:46.131777+00
741	INSERT	741	23	27	3	\N	80.00	2026-12-03 23:51:46.131777+00
742	INSERT	742	23	28	1	\N	88.00	2026-12-03 23:51:46.131777+00
743	INSERT	743	23	28	2	\N	73.00	2026-12-03 23:51:46.131777+00
744	INSERT	744	23	28	3	\N	90.00	2026-12-03 23:51:46.131777+00
745	INSERT	745	23	29	1	\N	50.00	2026-12-03 23:51:46.131777+00
746	INSERT	746	23	29	2	\N	83.00	2026-12-03 23:51:46.131777+00
747	INSERT	747	23	29	3	\N	68.00	2026-12-03 23:51:46.131777+00
748	INSERT	748	23	30	1	\N	76.00	2026-12-03 23:51:46.131777+00
749	INSERT	749	23	30	2	\N	93.00	2026-12-03 23:51:46.131777+00
750	INSERT	750	23	30	3	\N	51.00	2026-12-03 23:51:46.131777+00
751	INSERT	751	23	31	1	\N	86.00	2026-12-03 23:51:46.131777+00
752	INSERT	752	23	31	2	\N	71.00	2026-12-03 23:51:46.131777+00
753	INSERT	753	23	31	3	\N	88.00	2026-12-03 23:51:46.131777+00
754	INSERT	754	23	32	1	\N	96.00	2026-12-03 23:51:46.131777+00
755	INSERT	755	23	32	2	\N	81.00	2026-12-03 23:51:46.131777+00
756	INSERT	756	23	32	3	\N	66.00	2026-12-03 23:51:46.131777+00
757	INSERT	757	23	33	1	\N	74.00	2026-12-03 23:51:46.131777+00
758	INSERT	758	23	33	2	\N	47.00	2026-12-03 23:51:46.131777+00
759	INSERT	759	23	33	3	\N	76.00	2026-12-03 23:51:46.131777+00
760	INSERT	760	24	23	1	\N	88.00	2026-12-03 23:51:46.131777+00
761	INSERT	761	24	23	2	\N	73.00	2026-12-03 23:51:46.131777+00
762	INSERT	762	24	23	3	\N	90.00	2026-12-03 23:51:46.131777+00
763	INSERT	763	24	24	1	\N	66.00	2026-12-03 23:51:46.131777+00
764	INSERT	764	24	24	2	\N	45.00	2026-12-03 23:51:46.131777+00
765	INSERT	765	24	24	3	\N	68.00	2026-12-03 23:51:46.131777+00
766	INSERT	766	24	25	1	\N	76.00	2026-12-03 23:51:46.131777+00
767	INSERT	767	24	25	2	\N	93.00	2026-12-03 23:51:46.131777+00
768	INSERT	768	24	25	3	\N	78.00	2026-12-03 23:51:46.131777+00
769	INSERT	769	24	26	1	\N	86.00	2026-12-03 23:51:46.131777+00
770	INSERT	770	24	26	2	\N	71.00	2026-12-03 23:51:46.131777+00
771	INSERT	771	24	26	3	\N	88.00	2026-12-03 23:51:46.131777+00
772	INSERT	772	24	27	1	\N	58.00	2026-12-03 23:51:46.131777+00
773	INSERT	773	24	27	2	\N	81.00	2026-12-03 23:51:46.131777+00
774	INSERT	774	24	27	3	\N	66.00	2026-12-03 23:51:46.131777+00
775	INSERT	775	24	28	1	\N	74.00	2026-12-03 23:51:46.131777+00
776	INSERT	776	24	28	2	\N	91.00	2026-12-03 23:51:46.131777+00
777	INSERT	777	24	28	3	\N	42.00	2026-12-03 23:51:46.131777+00
778	INSERT	778	24	29	1	\N	84.00	2026-12-03 23:51:46.131777+00
779	INSERT	779	24	29	2	\N	69.00	2026-12-03 23:51:46.131777+00
780	INSERT	780	24	29	3	\N	86.00	2026-12-03 23:51:46.131777+00
781	INSERT	781	24	30	1	\N	94.00	2026-12-03 23:51:46.131777+00
782	INSERT	782	24	30	2	\N	79.00	2026-12-03 23:51:46.131777+00
783	INSERT	783	24	30	3	\N	96.00	2026-12-03 23:51:46.131777+00
784	INSERT	784	24	31	1	\N	72.00	2026-12-03 23:51:46.131777+00
785	INSERT	785	24	31	2	\N	55.00	2026-12-03 23:51:46.131777+00
786	INSERT	786	24	31	3	\N	74.00	2026-12-03 23:51:46.131777+00
787	INSERT	787	24	32	1	\N	82.00	2026-12-03 23:51:46.131777+00
788	INSERT	788	24	32	2	\N	67.00	2026-12-03 23:51:46.131777+00
789	INSERT	789	24	32	3	\N	84.00	2026-12-03 23:51:46.131777+00
790	INSERT	790	24	33	1	\N	92.00	2026-12-03 23:51:46.131777+00
791	INSERT	791	24	33	2	\N	77.00	2026-12-03 23:51:46.131777+00
792	INSERT	792	24	33	3	\N	94.00	2026-12-03 23:51:46.131777+00
793	INSERT	793	25	23	1	\N	74.00	2026-12-03 23:51:46.131777+00
794	INSERT	794	25	23	2	\N	91.00	2026-12-03 23:51:46.131777+00
795	INSERT	795	25	23	3	\N	76.00	2026-12-03 23:51:46.131777+00
796	INSERT	796	25	24	1	\N	84.00	2026-12-03 23:51:46.131777+00
797	INSERT	797	25	24	2	\N	69.00	2026-12-03 23:51:46.131777+00
798	INSERT	798	25	24	3	\N	86.00	2026-12-03 23:51:46.131777+00
799	INSERT	799	25	25	1	\N	49.00	2026-12-03 23:51:46.131777+00
800	INSERT	800	25	25	2	\N	79.00	2026-12-03 23:51:46.131777+00
801	INSERT	801	25	25	3	\N	96.00	2026-12-03 23:51:46.131777+00
802	INSERT	802	25	26	1	\N	72.00	2026-12-03 23:51:46.131777+00
803	INSERT	803	25	26	2	\N	89.00	2026-12-03 23:51:46.131777+00
804	INSERT	804	25	26	3	\N	50.00	2026-12-03 23:51:46.131777+00
805	INSERT	805	25	27	1	\N	82.00	2026-12-03 23:51:46.131777+00
806	INSERT	806	25	27	2	\N	67.00	2026-12-03 23:51:46.131777+00
807	INSERT	807	25	27	3	\N	84.00	2026-12-03 23:51:46.131777+00
808	INSERT	808	25	28	1	\N	92.00	2026-12-03 23:51:46.131777+00
809	INSERT	809	25	28	2	\N	77.00	2026-12-03 23:51:46.131777+00
810	INSERT	810	25	28	3	\N	94.00	2026-12-03 23:51:46.131777+00
811	INSERT	811	25	29	1	\N	70.00	2026-12-03 23:51:46.131777+00
812	INSERT	812	25	29	2	\N	46.00	2026-12-03 23:51:46.131777+00
813	INSERT	813	25	29	3	\N	72.00	2026-12-03 23:51:46.131777+00
814	INSERT	814	25	30	1	\N	80.00	2026-12-03 23:51:46.131777+00
815	INSERT	815	25	30	2	\N	65.00	2026-12-03 23:51:46.131777+00
816	INSERT	816	25	30	3	\N	82.00	2026-12-03 23:51:46.131777+00
817	INSERT	817	25	31	1	\N	90.00	2026-12-03 23:51:46.131777+00
818	INSERT	818	25	31	2	\N	75.00	2026-12-03 23:51:46.131777+00
819	INSERT	819	25	31	3	\N	92.00	2026-12-03 23:51:46.131777+00
820	INSERT	820	25	32	1	\N	42.00	2026-12-03 23:51:46.131777+00
821	INSERT	821	25	32	2	\N	85.00	2026-12-03 23:51:46.131777+00
822	INSERT	822	25	32	3	\N	70.00	2026-12-03 23:51:46.131777+00
823	INSERT	823	25	33	1	\N	78.00	2026-12-03 23:51:46.131777+00
824	INSERT	824	25	33	2	\N	95.00	2026-12-03 23:51:46.131777+00
825	INSERT	825	25	33	3	\N	43.00	2026-12-03 23:51:46.131777+00
826	INSERT	826	26	23	1	\N	57.00	2026-12-03 23:51:46.131777+00
827	INSERT	827	26	23	2	\N	77.00	2026-12-03 23:51:46.131777+00
828	INSERT	828	26	23	3	\N	94.00	2026-12-03 23:51:46.131777+00
829	INSERT	829	26	24	1	\N	70.00	2026-12-03 23:51:46.131777+00
830	INSERT	830	26	24	2	\N	87.00	2026-12-03 23:51:46.131777+00
831	INSERT	831	26	24	3	\N	58.00	2026-12-03 23:51:46.131777+00
832	INSERT	832	26	25	1	\N	80.00	2026-12-03 23:51:46.131777+00
833	INSERT	833	26	25	2	\N	65.00	2026-12-03 23:51:46.131777+00
834	INSERT	834	26	25	3	\N	82.00	2026-12-03 23:51:46.131777+00
835	INSERT	835	26	26	1	\N	90.00	2026-12-03 23:51:46.131777+00
836	INSERT	836	26	26	2	\N	75.00	2026-12-03 23:51:46.131777+00
837	INSERT	837	26	26	3	\N	92.00	2026-12-03 23:51:46.131777+00
838	INSERT	838	26	27	1	\N	68.00	2026-12-03 23:51:46.131777+00
839	INSERT	839	26	27	2	\N	54.00	2026-12-03 23:51:46.131777+00
840	INSERT	840	26	27	3	\N	70.00	2026-12-03 23:51:46.131777+00
841	INSERT	841	26	28	1	\N	78.00	2026-12-03 23:51:46.131777+00
842	INSERT	842	26	28	2	\N	95.00	2026-12-03 23:51:46.131777+00
843	INSERT	843	26	28	3	\N	80.00	2026-12-03 23:51:46.131777+00
844	INSERT	844	26	29	1	\N	88.00	2026-12-03 23:51:46.131777+00
845	INSERT	845	26	29	2	\N	73.00	2026-12-03 23:51:46.131777+00
846	INSERT	846	26	29	3	\N	90.00	2026-12-03 23:51:46.131777+00
847	INSERT	847	26	30	1	\N	50.00	2026-12-03 23:51:46.131777+00
848	INSERT	848	26	30	2	\N	83.00	2026-12-03 23:51:46.131777+00
849	INSERT	849	26	30	3	\N	68.00	2026-12-03 23:51:46.131777+00
850	INSERT	850	26	31	1	\N	76.00	2026-12-03 23:51:46.131777+00
851	INSERT	851	26	31	2	\N	93.00	2026-12-03 23:51:46.131777+00
852	INSERT	852	26	31	3	\N	51.00	2026-12-03 23:51:46.131777+00
853	INSERT	853	26	32	1	\N	86.00	2026-12-03 23:51:46.131777+00
854	INSERT	854	26	32	2	\N	71.00	2026-12-03 23:51:46.131777+00
855	INSERT	855	26	32	3	\N	88.00	2026-12-03 23:51:46.131777+00
856	INSERT	856	26	33	1	\N	96.00	2026-12-03 23:51:46.131777+00
857	INSERT	857	26	33	2	\N	81.00	2026-12-03 23:51:46.131777+00
858	INSERT	858	26	33	3	\N	66.00	2026-12-03 23:51:46.131777+00
859	INSERT	859	27	23	1	\N	78.00	2026-12-03 23:51:46.131777+00
860	INSERT	860	27	23	2	\N	95.00	2026-12-03 23:51:46.131777+00
861	INSERT	861	27	23	3	\N	80.00	2026-12-03 23:51:46.131777+00
862	INSERT	862	27	24	1	\N	88.00	2026-12-03 23:51:46.131777+00
863	INSERT	863	27	24	2	\N	73.00	2026-12-03 23:51:46.131777+00
864	INSERT	864	27	24	3	\N	90.00	2026-12-03 23:51:46.131777+00
865	INSERT	865	27	25	1	\N	66.00	2026-12-03 23:51:46.131777+00
866	INSERT	866	27	25	2	\N	45.00	2026-12-03 23:51:46.131777+00
867	INSERT	867	27	25	3	\N	68.00	2026-12-03 23:51:46.131777+00
868	INSERT	868	27	26	1	\N	76.00	2026-12-03 23:51:46.131777+00
869	INSERT	869	27	26	2	\N	93.00	2026-12-03 23:51:46.131777+00
870	INSERT	870	27	26	3	\N	78.00	2026-12-03 23:51:46.131777+00
871	INSERT	871	27	27	1	\N	86.00	2026-12-03 23:51:46.131777+00
872	INSERT	872	27	27	2	\N	71.00	2026-12-03 23:51:46.131777+00
873	INSERT	873	27	27	3	\N	88.00	2026-12-03 23:51:46.131777+00
874	INSERT	874	27	28	1	\N	58.00	2026-12-03 23:51:46.131777+00
875	INSERT	875	27	28	2	\N	81.00	2026-12-03 23:51:46.131777+00
876	INSERT	876	27	28	3	\N	66.00	2026-12-03 23:51:46.131777+00
877	INSERT	877	27	29	1	\N	74.00	2026-12-03 23:51:46.131777+00
878	INSERT	878	27	29	2	\N	91.00	2026-12-03 23:51:46.131777+00
879	INSERT	879	27	29	3	\N	42.00	2026-12-03 23:51:46.131777+00
880	INSERT	880	27	30	1	\N	84.00	2026-12-03 23:51:46.131777+00
881	INSERT	881	27	30	2	\N	69.00	2026-12-03 23:51:46.131777+00
882	INSERT	882	27	30	3	\N	86.00	2026-12-03 23:51:46.131777+00
883	INSERT	883	27	31	1	\N	94.00	2026-12-03 23:51:46.131777+00
884	INSERT	884	27	31	2	\N	79.00	2026-12-03 23:51:46.131777+00
885	INSERT	885	27	31	3	\N	96.00	2026-12-03 23:51:46.131777+00
886	INSERT	886	27	32	1	\N	72.00	2026-12-03 23:51:46.131777+00
887	INSERT	887	27	32	2	\N	55.00	2026-12-03 23:51:46.131777+00
888	INSERT	888	27	32	3	\N	74.00	2026-12-03 23:51:46.131777+00
889	INSERT	889	27	33	1	\N	82.00	2026-12-03 23:51:46.131777+00
890	INSERT	890	27	33	2	\N	67.00	2026-12-03 23:51:46.131777+00
891	INSERT	891	27	33	3	\N	84.00	2026-12-03 23:51:46.131777+00
892	INSERT	892	28	23	1	\N	96.00	2026-12-03 23:51:46.131777+00
893	INSERT	893	28	23	2	\N	53.00	2026-12-03 23:51:46.131777+00
894	INSERT	894	28	23	3	\N	66.00	2026-12-03 23:51:46.131777+00
895	INSERT	895	28	24	1	\N	74.00	2026-12-03 23:51:46.131777+00
896	INSERT	896	28	24	2	\N	91.00	2026-12-03 23:51:46.131777+00
897	INSERT	897	28	24	3	\N	76.00	2026-12-03 23:51:46.131777+00
898	INSERT	898	28	25	1	\N	84.00	2026-12-03 23:51:46.131777+00
899	INSERT	899	28	25	2	\N	69.00	2026-12-03 23:51:46.131777+00
900	INSERT	900	28	25	3	\N	86.00	2026-12-03 23:51:46.131777+00
901	INSERT	901	28	26	1	\N	49.00	2026-12-03 23:51:46.131777+00
902	INSERT	902	28	26	2	\N	79.00	2026-12-03 23:51:46.131777+00
903	INSERT	903	28	26	3	\N	96.00	2026-12-03 23:51:46.131777+00
904	INSERT	904	28	27	1	\N	72.00	2026-12-03 23:51:46.131777+00
905	INSERT	905	28	27	2	\N	89.00	2026-12-03 23:51:46.131777+00
906	INSERT	906	28	27	3	\N	50.00	2026-12-03 23:51:46.131777+00
907	INSERT	907	28	28	1	\N	82.00	2026-12-03 23:51:46.131777+00
908	INSERT	908	28	28	2	\N	67.00	2026-12-03 23:51:46.131777+00
909	INSERT	909	28	28	3	\N	84.00	2026-12-03 23:51:46.131777+00
910	INSERT	910	28	29	1	\N	92.00	2026-12-03 23:51:46.131777+00
911	INSERT	911	28	29	2	\N	77.00	2026-12-03 23:51:46.131777+00
912	INSERT	912	28	29	3	\N	94.00	2026-12-03 23:51:46.131777+00
913	INSERT	913	28	30	1	\N	70.00	2026-12-03 23:51:46.131777+00
914	INSERT	914	28	30	2	\N	46.00	2026-12-03 23:51:46.131777+00
915	INSERT	915	28	30	3	\N	72.00	2026-12-03 23:51:46.131777+00
916	INSERT	916	28	31	1	\N	80.00	2026-12-03 23:51:46.131777+00
917	INSERT	917	28	31	2	\N	65.00	2026-12-03 23:51:46.131777+00
918	INSERT	918	28	31	3	\N	82.00	2026-12-03 23:51:46.131777+00
919	INSERT	919	28	32	1	\N	90.00	2026-12-03 23:51:46.131777+00
920	INSERT	920	28	32	2	\N	75.00	2026-12-03 23:51:46.131777+00
921	INSERT	921	28	32	3	\N	92.00	2026-12-03 23:51:46.131777+00
922	INSERT	922	28	33	1	\N	42.00	2026-12-03 23:51:46.131777+00
923	INSERT	923	28	33	2	\N	85.00	2026-12-03 23:51:46.131777+00
924	INSERT	924	28	33	3	\N	70.00	2026-12-03 23:51:46.131777+00
925	INSERT	925	29	23	1	\N	82.00	2026-12-03 23:51:46.131777+00
926	INSERT	926	29	23	2	\N	67.00	2026-12-03 23:51:46.131777+00
927	INSERT	927	29	23	3	\N	84.00	2026-12-03 23:51:46.131777+00
928	INSERT	928	29	24	1	\N	57.00	2026-12-03 23:51:46.131777+00
929	INSERT	929	29	24	2	\N	77.00	2026-12-03 23:51:46.131777+00
930	INSERT	930	29	24	3	\N	94.00	2026-12-03 23:51:46.131777+00
931	INSERT	931	29	25	1	\N	70.00	2026-12-03 23:51:46.131777+00
932	INSERT	932	29	25	2	\N	87.00	2026-12-03 23:51:46.131777+00
933	INSERT	933	29	25	3	\N	58.00	2026-12-03 23:51:46.131777+00
934	INSERT	934	29	26	1	\N	80.00	2026-12-03 23:51:46.131777+00
935	INSERT	935	29	26	2	\N	65.00	2026-12-03 23:51:46.131777+00
936	INSERT	936	29	26	3	\N	82.00	2026-12-03 23:51:46.131777+00
937	INSERT	937	29	27	1	\N	90.00	2026-12-03 23:51:46.131777+00
938	INSERT	938	29	27	2	\N	75.00	2026-12-03 23:51:46.131777+00
939	INSERT	939	29	27	3	\N	92.00	2026-12-03 23:51:46.131777+00
940	INSERT	940	29	28	1	\N	68.00	2026-12-03 23:51:46.131777+00
941	INSERT	941	29	28	2	\N	54.00	2026-12-03 23:51:46.131777+00
942	INSERT	942	29	28	3	\N	70.00	2026-12-03 23:51:46.131777+00
943	INSERT	943	29	29	1	\N	78.00	2026-12-03 23:51:46.131777+00
944	INSERT	944	29	29	2	\N	95.00	2026-12-03 23:51:46.131777+00
945	INSERT	945	29	29	3	\N	80.00	2026-12-03 23:51:46.131777+00
946	INSERT	946	29	30	1	\N	88.00	2026-12-03 23:51:46.131777+00
947	INSERT	947	29	30	2	\N	73.00	2026-12-03 23:51:46.131777+00
948	INSERT	948	29	30	3	\N	90.00	2026-12-03 23:51:46.131777+00
949	INSERT	949	29	31	1	\N	50.00	2026-12-03 23:51:46.131777+00
950	INSERT	950	29	31	2	\N	83.00	2026-12-03 23:51:46.131777+00
951	INSERT	951	29	31	3	\N	68.00	2026-12-03 23:51:46.131777+00
952	INSERT	952	29	32	1	\N	76.00	2026-12-03 23:51:46.131777+00
953	INSERT	953	29	32	2	\N	93.00	2026-12-03 23:51:46.131777+00
954	INSERT	954	29	32	3	\N	51.00	2026-12-03 23:51:46.131777+00
955	INSERT	955	29	33	1	\N	86.00	2026-12-03 23:51:46.131777+00
956	INSERT	956	29	33	2	\N	71.00	2026-12-03 23:51:46.131777+00
957	INSERT	957	29	33	3	\N	88.00	2026-12-03 23:51:46.131777+00
958	INSERT	958	30	23	1	\N	68.00	2026-12-03 23:51:46.131777+00
959	INSERT	959	30	23	2	\N	85.00	2026-12-03 23:51:46.131777+00
960	INSERT	960	30	23	3	\N	49.00	2026-12-03 23:51:46.131777+00
961	INSERT	961	30	24	1	\N	78.00	2026-12-03 23:51:46.131777+00
962	INSERT	962	30	24	2	\N	95.00	2026-12-03 23:51:46.131777+00
963	INSERT	963	30	24	3	\N	80.00	2026-12-03 23:51:46.131777+00
964	INSERT	964	30	25	1	\N	88.00	2026-12-03 23:51:46.131777+00
965	INSERT	965	30	25	2	\N	73.00	2026-12-03 23:51:46.131777+00
966	INSERT	966	30	25	3	\N	90.00	2026-12-03 23:51:46.131777+00
967	INSERT	967	30	26	1	\N	66.00	2026-12-03 23:51:46.131777+00
968	INSERT	968	30	26	2	\N	45.00	2026-12-03 23:51:46.131777+00
969	INSERT	969	30	26	3	\N	68.00	2026-12-03 23:51:46.131777+00
970	INSERT	970	30	27	1	\N	76.00	2026-12-03 23:51:46.131777+00
971	INSERT	971	30	27	2	\N	93.00	2026-12-03 23:51:46.131777+00
972	INSERT	972	30	27	3	\N	78.00	2026-12-03 23:51:46.131777+00
973	INSERT	973	30	28	1	\N	86.00	2026-12-03 23:51:46.131777+00
974	INSERT	974	30	28	2	\N	71.00	2026-12-03 23:51:46.131777+00
975	INSERT	975	30	28	3	\N	88.00	2026-12-03 23:51:46.131777+00
976	INSERT	976	30	29	1	\N	58.00	2026-12-03 23:51:46.131777+00
977	INSERT	977	30	29	2	\N	81.00	2026-12-03 23:51:46.131777+00
978	INSERT	978	30	29	3	\N	66.00	2026-12-03 23:51:46.131777+00
979	INSERT	979	30	30	1	\N	74.00	2026-12-03 23:51:46.131777+00
980	INSERT	980	30	30	2	\N	91.00	2026-12-03 23:51:46.131777+00
981	INSERT	981	30	30	3	\N	42.00	2026-12-03 23:51:46.131777+00
982	INSERT	982	30	31	1	\N	84.00	2026-12-03 23:51:46.131777+00
983	INSERT	983	30	31	2	\N	69.00	2026-12-03 23:51:46.131777+00
984	INSERT	984	30	31	3	\N	86.00	2026-12-03 23:51:46.131777+00
985	INSERT	985	30	32	1	\N	94.00	2026-12-03 23:51:46.131777+00
986	INSERT	986	30	32	2	\N	79.00	2026-12-03 23:51:46.131777+00
987	INSERT	987	30	32	3	\N	96.00	2026-12-03 23:51:46.131777+00
988	INSERT	988	30	33	1	\N	72.00	2026-12-03 23:51:46.131777+00
989	INSERT	989	30	33	2	\N	55.00	2026-12-03 23:51:46.131777+00
990	INSERT	990	30	33	3	\N	74.00	2026-12-03 23:51:46.131777+00
\.


--
-- Data for Name: auditoria_pago; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.auditoria_pago (id, operacion, id_pago, id_matricula, fecha_pago, monto, concepto, registrado_en) FROM stdin;
1	INSERT	1	1	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
2	INSERT	2	1	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
3	INSERT	3	1	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
4	INSERT	4	1	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
5	INSERT	5	1	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
6	INSERT	6	1	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
7	INSERT	7	1	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
8	INSERT	8	1	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
9	INSERT	9	1	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
10	INSERT	10	1	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
11	INSERT	11	2	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
12	INSERT	12	2	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
13	INSERT	13	2	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
14	INSERT	14	2	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
15	INSERT	15	2	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
16	INSERT	16	2	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
17	INSERT	17	2	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
18	INSERT	18	2	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
19	INSERT	19	2	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
20	INSERT	20	2	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
21	INSERT	21	3	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
22	INSERT	22	3	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
23	INSERT	23	3	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
24	INSERT	24	3	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
25	INSERT	25	3	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
26	INSERT	26	3	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
27	INSERT	27	3	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
28	INSERT	28	3	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
29	INSERT	29	3	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
30	INSERT	30	3	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
31	INSERT	31	4	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
32	INSERT	32	4	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
33	INSERT	33	4	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
34	INSERT	34	4	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
35	INSERT	35	4	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
36	INSERT	36	4	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
37	INSERT	37	4	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
38	INSERT	38	4	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
39	INSERT	39	4	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
40	INSERT	40	4	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
41	INSERT	41	5	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
42	INSERT	42	5	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
43	INSERT	43	5	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
44	INSERT	44	5	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
45	INSERT	45	5	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
46	INSERT	46	5	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
47	INSERT	47	5	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
48	INSERT	48	5	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
49	INSERT	49	5	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
50	INSERT	50	5	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
51	INSERT	51	6	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
52	INSERT	52	6	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
53	INSERT	53	6	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
54	INSERT	54	6	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
55	INSERT	55	6	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
56	INSERT	56	6	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
57	INSERT	57	6	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
58	INSERT	58	6	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
59	INSERT	59	6	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
60	INSERT	60	6	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
61	INSERT	61	7	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
62	INSERT	62	7	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
63	INSERT	63	7	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
64	INSERT	64	7	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
65	INSERT	65	7	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
66	INSERT	66	7	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
67	INSERT	67	7	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
68	INSERT	68	7	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
69	INSERT	69	7	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
70	INSERT	70	7	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
71	INSERT	71	8	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
72	INSERT	72	8	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
73	INSERT	73	8	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
74	INSERT	74	8	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
75	INSERT	75	9	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
76	INSERT	76	9	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
77	INSERT	77	11	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
78	INSERT	78	11	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
79	INSERT	79	11	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
80	INSERT	80	11	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
81	INSERT	81	11	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
82	INSERT	82	11	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
83	INSERT	83	11	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
84	INSERT	84	11	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
85	INSERT	85	11	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
86	INSERT	86	11	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
87	INSERT	87	12	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
88	INSERT	88	12	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
89	INSERT	89	12	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
90	INSERT	90	12	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
91	INSERT	91	12	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
92	INSERT	92	12	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
93	INSERT	93	12	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
94	INSERT	94	12	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
95	INSERT	95	12	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
96	INSERT	96	12	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
97	INSERT	97	13	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
98	INSERT	98	13	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
99	INSERT	99	13	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
100	INSERT	100	13	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
101	INSERT	101	13	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
102	INSERT	102	13	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
103	INSERT	103	13	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
104	INSERT	104	13	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
105	INSERT	105	13	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
106	INSERT	106	13	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
107	INSERT	107	14	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
108	INSERT	108	14	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
109	INSERT	109	14	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
110	INSERT	110	14	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
111	INSERT	111	14	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
112	INSERT	112	14	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
113	INSERT	113	14	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
114	INSERT	114	14	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
115	INSERT	115	14	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
116	INSERT	116	14	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
117	INSERT	117	15	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
118	INSERT	118	15	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
119	INSERT	119	15	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
120	INSERT	120	15	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
121	INSERT	121	15	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
122	INSERT	122	15	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
123	INSERT	123	15	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
124	INSERT	124	15	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
125	INSERT	125	15	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
126	INSERT	126	15	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
127	INSERT	127	16	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
128	INSERT	128	16	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
129	INSERT	129	16	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
130	INSERT	130	16	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
131	INSERT	131	16	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
132	INSERT	132	16	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
133	INSERT	133	16	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
134	INSERT	134	16	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
135	INSERT	135	16	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
136	INSERT	136	16	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
137	INSERT	137	17	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
138	INSERT	138	17	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
139	INSERT	139	17	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
140	INSERT	140	17	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
141	INSERT	141	17	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
142	INSERT	142	17	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
143	INSERT	143	17	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
144	INSERT	144	17	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
145	INSERT	145	17	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
146	INSERT	146	17	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
147	INSERT	147	18	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
148	INSERT	148	18	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
149	INSERT	149	18	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
150	INSERT	150	18	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
151	INSERT	151	18	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
152	INSERT	152	18	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
153	INSERT	153	21	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
154	INSERT	154	21	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
155	INSERT	155	21	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
156	INSERT	156	21	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
157	INSERT	157	21	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
158	INSERT	158	21	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
159	INSERT	159	21	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
160	INSERT	160	21	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
161	INSERT	161	21	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
162	INSERT	162	21	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
163	INSERT	163	22	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
164	INSERT	164	22	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
165	INSERT	165	22	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
166	INSERT	166	22	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
167	INSERT	167	22	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
168	INSERT	168	22	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
169	INSERT	169	22	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
170	INSERT	170	22	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
171	INSERT	171	22	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
172	INSERT	172	22	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
173	INSERT	173	23	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
174	INSERT	174	23	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
175	INSERT	175	23	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
176	INSERT	176	23	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
177	INSERT	177	23	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
178	INSERT	178	23	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
179	INSERT	179	23	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
180	INSERT	180	23	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
181	INSERT	181	23	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
182	INSERT	182	23	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
183	INSERT	183	24	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
184	INSERT	184	24	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
185	INSERT	185	24	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
186	INSERT	186	24	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
187	INSERT	187	24	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
188	INSERT	188	24	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
189	INSERT	189	24	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
190	INSERT	190	24	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
191	INSERT	191	24	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
192	INSERT	192	24	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
193	INSERT	193	25	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
194	INSERT	194	25	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
195	INSERT	195	25	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
196	INSERT	196	25	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
197	INSERT	197	25	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
198	INSERT	198	25	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
199	INSERT	199	25	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
200	INSERT	200	25	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
201	INSERT	201	25	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
202	INSERT	202	25	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
203	INSERT	203	26	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
204	INSERT	204	26	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
205	INSERT	205	26	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
206	INSERT	206	26	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
207	INSERT	207	26	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
208	INSERT	208	26	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
209	INSERT	209	26	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
210	INSERT	210	26	2026-09-05	1000.00	Pensión Mes 8 - Septiembre	2026-12-03 23:12:06.939077+00
211	INSERT	211	26	2026-10-05	1000.00	Pensión Mes 9 - Octubre	2026-12-03 23:12:06.939077+00
212	INSERT	212	26	2026-11-05	1000.00	Pensión Mes 10 - Noviembre	2026-12-03 23:12:06.939077+00
213	INSERT	213	27	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
214	INSERT	214	27	2026-03-05	1000.00	Pensión Mes 2 - Marzo	2026-12-03 23:12:06.939077+00
215	INSERT	215	27	2026-04-05	1000.00	Pensión Mes 3 - Abril	2026-12-03 23:12:06.939077+00
216	INSERT	216	27	2026-05-05	1000.00	Pensión Mes 4 - Mayo	2026-12-03 23:12:06.939077+00
217	INSERT	217	27	2026-06-05	1000.00	Pensión Mes 5 - Junio	2026-12-03 23:12:06.939077+00
218	INSERT	218	27	2026-07-05	1000.00	Pensión Mes 6 - Julio	2026-12-03 23:12:06.939077+00
219	INSERT	219	27	2026-08-05	1000.00	Pensión Mes 7 - Agosto	2026-12-03 23:12:06.939077+00
220	INSERT	220	28	2026-02-05	1000.00	Pensión Mes 1 - Febrero	2026-12-03 23:12:06.939077+00
\.


--
-- Data for Name: curso; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.curso (id, turno, grado, nivel, paralelo) FROM stdin;
1	mañana	primaria	1	A
2	tarde	primaria	1	A
3	mañana	primaria	1	B
4	tarde	primaria	1	B
5	mañana	primaria	1	C
6	tarde	primaria	1	C
7	mañana	primaria	2	A
8	tarde	primaria	2	A
9	mañana	primaria	2	B
10	tarde	primaria	2	B
11	mañana	primaria	2	C
12	tarde	primaria	2	C
13	mañana	primaria	3	A
14	tarde	primaria	3	A
15	mañana	primaria	3	B
16	tarde	primaria	3	B
17	mañana	primaria	3	C
18	tarde	primaria	3	C
19	mañana	primaria	4	A
20	tarde	primaria	4	A
21	mañana	primaria	4	B
22	tarde	primaria	4	B
23	mañana	primaria	4	C
24	tarde	primaria	4	C
25	mañana	primaria	5	A
26	tarde	primaria	5	A
27	mañana	primaria	5	B
28	tarde	primaria	5	B
29	mañana	primaria	5	C
30	tarde	primaria	5	C
31	mañana	primaria	6	A
32	tarde	primaria	6	A
33	mañana	primaria	6	B
34	tarde	primaria	6	B
35	mañana	primaria	6	C
36	tarde	primaria	6	C
37	mañana	secundaria	1	A
38	tarde	secundaria	1	A
39	mañana	secundaria	1	B
40	tarde	secundaria	1	B
41	mañana	secundaria	1	C
42	tarde	secundaria	1	C
43	mañana	secundaria	2	A
44	tarde	secundaria	2	A
45	mañana	secundaria	2	B
46	tarde	secundaria	2	B
47	mañana	secundaria	2	C
48	tarde	secundaria	2	C
49	mañana	secundaria	3	A
50	tarde	secundaria	3	A
51	mañana	secundaria	3	B
52	tarde	secundaria	3	B
53	mañana	secundaria	3	C
54	tarde	secundaria	3	C
55	mañana	secundaria	4	A
56	tarde	secundaria	4	A
57	mañana	secundaria	4	B
58	tarde	secundaria	4	B
59	mañana	secundaria	4	C
60	tarde	secundaria	4	C
61	mañana	secundaria	5	A
62	tarde	secundaria	5	A
63	mañana	secundaria	5	B
64	tarde	secundaria	5	B
65	mañana	secundaria	5	C
66	tarde	secundaria	5	C
67	mañana	secundaria	6	A
68	tarde	secundaria	6	A
69	mañana	secundaria	6	B
70	tarde	secundaria	6	B
71	mañana	secundaria	6	C
72	tarde	secundaria	6	C
\.


--
-- Data for Name: estudiante; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.estudiante (id, ci_persona, codigo_rude) FROM stdin;
1	7001001	8098001001
2	7001002	8098002001
3	7001003	8098003001
4	7001004	8098004001
5	7001005	8098005001
6	7001006	8098006001
7	7001007	8098007001
8	7001008	8098008001
9	7001009	8098009001
10	7001010	80980010001
11	7001011	80980011001
12	7001012	80980012001
13	7001013	80980013001
14	7001014	80980014001
15	7001015	80980015001
16	7001016	80980016001
17	7001017	80980017001
18	7001018	80980018001
19	7001019	80980019001
20	7001020	80980020001
21	7001021	80980021001
22	7001022	80980022001
23	7001023	80980023001
24	7001024	80980024001
25	7001025	80980025001
26	7001026	80980026001
27	7001027	80980027001
28	7001028	80980028001
29	7001029	80980029001
30	7001030	80980030001
\.


--
-- Data for Name: horario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.horario (id, id_curso, id_asignacion_docente, dia_semana, periodo) FROM stdin;
1	68	1	Jueves	1
2	70	13	Jueves	1
3	72	27	Jueves	1
4	68	2	Jueves	2
5	70	14	Jueves	2
6	72	23	Jueves	2
7	68	11	Jueves	3
8	70	12	Jueves	3
9	72	24	Jueves	3
10	68	1	Jueves	4
11	70	13	Jueves	4
12	72	25	Jueves	4
13	68	1	Lunes	1
14	70	13	Lunes	1
15	72	28	Lunes	1
16	68	2	Lunes	2
17	70	14	Lunes	2
18	72	23	Lunes	2
19	68	8	Lunes	3
20	70	12	Lunes	3
21	72	24	Lunes	3
22	68	1	Lunes	4
23	70	13	Lunes	4
24	72	25	Lunes	4
25	68	2	Martes	1
26	70	17	Martes	1
27	72	23	Martes	1
28	68	3	Martes	2
29	70	12	Martes	2
30	72	24	Martes	2
31	68	1	Martes	3
32	70	13	Martes	3
33	72	33	Martes	3
34	68	2	Martes	4
35	70	14	Martes	4
36	72	23	Martes	4
37	68	6	Miércoles	1
38	70	12	Miércoles	1
39	72	24	Miércoles	1
40	68	1	Miércoles	2
41	70	13	Miércoles	2
42	72	25	Miércoles	2
43	68	2	Miércoles	3
44	70	22	Miércoles	3
45	72	23	Miércoles	3
46	68	3	Miércoles	4
47	70	12	Miércoles	4
48	72	24	Miércoles	4
49	68	2	Viernes	1
50	70	16	Viernes	1
51	72	23	Viernes	1
52	68	3	Viernes	2
53	70	12	Viernes	2
54	72	24	Viernes	2
55	68	1	Viernes	3
56	70	13	Viernes	3
57	72	32	Viernes	3
58	68	2	Viernes	4
59	70	14	Viernes	4
60	72	23	Viernes	4
\.


--
-- Data for Name: materia; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.materia (id, nombre) FROM stdin;
1	Lenguaje
2	Matemáticas
3	Ciencias Sociales
4	Ciencias Naturales
5	Física
6	Química
7	Inglés
8	Educación Física
9	Artes Plásticas
10	Música
11	Religión
\.


--
-- Data for Name: matricula; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.matricula (id, id_estudiante, id_curso, fecha_matricula, gestion, estado) FROM stdin;
8	8	68	2026-02-02	2026	Pendiente
9	9	68	2026-02-02	2026	Pendiente
10	10	68	2026-02-02	2026	Pendiente
18	18	70	2026-02-02	2026	Pendiente
19	19	70	2026-02-02	2026	Pendiente
20	20	70	2026-02-02	2026	Pendiente
27	27	72	2026-02-02	2026	Pendiente
28	28	72	2026-02-02	2026	Pendiente
29	29	72	2026-02-02	2026	Pendiente
30	30	72	2026-02-02	2026	Pendiente
22	22	72	2026-02-02	2026	Pagado
11	11	70	2026-02-02	2026	Pagado
15	15	70	2026-02-02	2026	Pagado
26	26	72	2026-02-02	2026	Pagado
21	21	72	2026-02-02	2026	Pagado
3	3	68	2026-02-02	2026	Pagado
17	17	70	2026-02-02	2026	Pagado
5	5	68	2026-02-02	2026	Pagado
4	4	68	2026-02-02	2026	Pagado
6	6	68	2026-02-02	2026	Pagado
14	14	70	2026-02-02	2026	Pagado
13	13	70	2026-02-02	2026	Pagado
2	2	68	2026-02-02	2026	Pagado
16	16	70	2026-02-02	2026	Pagado
7	7	68	2026-02-02	2026	Pagado
12	12	70	2026-02-02	2026	Pagado
24	24	72	2026-02-02	2026	Pagado
25	25	72	2026-02-02	2026	Pagado
1	1	68	2026-02-02	2026	Pagado
23	23	72	2026-02-02	2026	Pagado
\.


--
-- Data for Name: nota; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.nota (id, id_matricula, id_asignacion_docente, trimestre, puntaje) FROM stdin;
1	1	1	1	90.00
2	1	1	2	75.00
3	1	1	3	92.00
4	1	2	1	42.00
5	1	2	2	85.00
6	1	2	3	70.00
7	1	3	1	78.00
8	1	3	2	95.00
9	1	3	3	43.00
10	1	4	1	88.00
11	1	4	2	73.00
12	1	4	3	90.00
13	1	5	1	66.00
14	1	5	2	83.00
15	1	5	3	68.00
16	1	6	1	76.00
17	1	6	2	56.00
18	1	6	3	78.00
19	1	7	1	86.00
20	1	7	2	71.00
21	1	7	3	88.00
22	1	8	1	96.00
23	1	8	2	81.00
24	1	8	3	66.00
25	1	9	1	52.00
26	1	9	2	91.00
27	1	9	3	76.00
28	1	10	1	84.00
29	1	10	2	69.00
30	1	10	3	53.00
31	1	11	1	94.00
32	1	11	2	79.00
33	1	11	3	96.00
34	2	1	1	76.00
35	2	1	2	93.00
36	2	1	3	51.00
37	2	2	1	86.00
38	2	2	2	71.00
39	2	2	3	88.00
40	2	3	1	96.00
41	2	3	2	81.00
42	2	3	3	66.00
43	2	4	1	74.00
44	2	4	2	47.00
45	2	4	3	76.00
46	2	5	1	84.00
47	2	5	2	69.00
48	2	5	3	86.00
49	2	6	1	94.00
50	2	6	2	79.00
51	2	6	3	96.00
52	2	7	1	43.00
53	2	7	2	89.00
54	2	7	3	74.00
55	2	8	1	82.00
56	2	8	2	67.00
57	2	8	3	44.00
58	2	9	1	92.00
59	2	9	2	77.00
60	2	9	3	94.00
61	2	10	1	70.00
62	2	10	2	87.00
63	2	10	3	72.00
64	2	11	1	80.00
65	2	11	2	57.00
66	2	11	3	82.00
67	3	1	1	94.00
68	3	1	2	79.00
69	3	1	3	96.00
70	3	2	1	72.00
71	3	2	2	55.00
72	3	2	3	74.00
73	3	3	1	82.00
74	3	3	2	67.00
75	3	3	3	84.00
76	3	4	1	92.00
77	3	4	2	77.00
78	3	4	3	94.00
79	3	5	1	51.00
80	3	5	2	87.00
81	3	5	3	72.00
82	3	6	1	80.00
83	3	6	2	65.00
84	3	6	3	52.00
85	3	7	1	90.00
86	3	7	2	75.00
87	3	7	3	92.00
88	3	8	1	68.00
89	3	8	2	85.00
90	3	8	3	70.00
91	3	9	1	78.00
92	3	9	2	48.00
93	3	9	3	80.00
94	3	10	1	88.00
95	3	10	2	73.00
96	3	10	3	90.00
97	3	11	1	66.00
98	3	11	2	83.00
99	3	11	3	68.00
100	4	1	1	80.00
101	4	1	2	65.00
102	4	1	3	82.00
103	4	2	1	90.00
104	4	2	2	75.00
105	4	2	3	92.00
106	4	3	1	42.00
107	4	3	2	85.00
108	4	3	3	70.00
109	4	4	1	78.00
110	4	4	2	95.00
111	4	4	3	43.00
112	4	5	1	88.00
113	4	5	2	73.00
114	4	5	3	90.00
115	4	6	1	66.00
116	4	6	2	83.00
117	4	6	3	68.00
118	4	7	1	76.00
119	4	7	2	56.00
120	4	7	3	78.00
121	4	8	1	86.00
122	4	8	2	71.00
123	4	8	3	88.00
124	4	9	1	96.00
125	4	9	2	81.00
126	4	9	3	66.00
127	4	10	1	52.00
128	4	10	2	91.00
129	4	10	3	76.00
130	4	11	1	84.00
131	4	11	2	69.00
132	4	11	3	53.00
133	5	1	1	50.00
134	5	1	2	83.00
135	5	1	3	68.00
136	5	2	1	76.00
137	5	2	2	93.00
138	5	2	3	51.00
139	5	3	1	86.00
140	5	3	2	71.00
141	5	3	3	88.00
142	5	4	1	96.00
143	5	4	2	81.00
144	5	4	3	66.00
145	5	5	1	74.00
146	5	5	2	47.00
147	5	5	3	76.00
148	5	6	1	84.00
149	5	6	2	69.00
150	5	6	3	86.00
151	5	7	1	94.00
152	5	7	2	79.00
153	5	7	3	96.00
154	5	8	1	43.00
155	5	8	2	89.00
156	5	8	3	74.00
157	5	9	1	82.00
158	5	9	2	67.00
159	5	9	3	44.00
160	5	10	1	92.00
161	5	10	2	77.00
162	5	10	3	94.00
163	5	11	1	70.00
164	5	11	2	87.00
165	5	11	3	72.00
166	6	1	1	84.00
167	6	1	2	69.00
168	6	1	3	86.00
169	6	2	1	94.00
170	6	2	2	79.00
171	6	2	3	96.00
172	6	3	1	72.00
173	6	3	2	55.00
174	6	3	3	74.00
175	6	4	1	82.00
176	6	4	2	67.00
177	6	4	3	84.00
178	6	5	1	92.00
179	6	5	2	77.00
180	6	5	3	94.00
181	6	6	1	51.00
182	6	6	2	87.00
183	6	6	3	72.00
184	6	7	1	80.00
185	6	7	2	65.00
186	6	7	3	52.00
187	6	8	1	90.00
188	6	8	2	75.00
189	6	8	3	92.00
190	6	9	1	68.00
191	6	9	2	85.00
192	6	9	3	70.00
193	6	10	1	78.00
194	6	10	2	48.00
195	6	10	3	80.00
196	6	11	1	88.00
197	6	11	2	73.00
198	6	11	3	90.00
199	7	1	1	70.00
200	7	1	2	46.00
201	7	1	3	72.00
202	7	2	1	80.00
203	7	2	2	65.00
204	7	2	3	82.00
205	7	3	1	90.00
206	7	3	2	75.00
207	7	3	3	92.00
208	7	4	1	42.00
209	7	4	2	85.00
210	7	4	3	70.00
211	7	5	1	78.00
212	7	5	2	95.00
213	7	5	3	43.00
214	7	6	1	88.00
215	7	6	2	73.00
216	7	6	3	90.00
217	7	7	1	66.00
218	7	7	2	83.00
219	7	7	3	68.00
220	7	8	1	76.00
221	7	8	2	56.00
222	7	8	3	78.00
223	7	9	1	86.00
224	7	9	2	71.00
225	7	9	3	88.00
226	7	10	1	96.00
227	7	10	2	81.00
228	7	10	3	66.00
229	7	11	1	52.00
230	7	11	2	91.00
231	7	11	3	76.00
232	8	1	1	88.00
233	8	1	2	73.00
234	8	1	3	90.00
235	8	2	1	50.00
236	8	2	2	83.00
237	8	2	3	68.00
238	8	3	1	76.00
239	8	3	2	93.00
240	8	3	3	51.00
241	8	4	1	86.00
242	8	4	2	71.00
243	8	4	3	88.00
244	8	5	1	96.00
245	8	5	2	81.00
246	8	5	3	66.00
247	8	6	1	74.00
248	8	6	2	47.00
249	8	6	3	76.00
250	8	7	1	84.00
251	8	7	2	69.00
252	8	7	3	86.00
253	8	8	1	94.00
254	8	8	2	79.00
255	8	8	3	96.00
256	8	9	1	43.00
257	8	9	2	89.00
258	8	9	3	74.00
259	8	10	1	82.00
260	8	10	2	67.00
261	8	10	3	44.00
262	8	11	1	92.00
263	8	11	2	77.00
264	8	11	3	94.00
265	9	1	1	74.00
266	9	1	2	91.00
267	9	1	3	42.00
268	9	2	1	84.00
269	9	2	2	69.00
270	9	2	3	86.00
271	9	3	1	94.00
272	9	3	2	79.00
273	9	3	3	96.00
274	9	4	1	72.00
275	9	4	2	55.00
276	9	4	3	74.00
277	9	5	1	82.00
278	9	5	2	67.00
279	9	5	3	84.00
280	9	6	1	92.00
281	9	6	2	77.00
282	9	6	3	94.00
283	9	7	1	51.00
284	9	7	2	87.00
285	9	7	3	72.00
286	9	8	1	80.00
287	9	8	2	65.00
288	9	8	3	52.00
289	9	9	1	90.00
290	9	9	2	75.00
291	9	9	3	92.00
292	9	10	1	68.00
293	9	10	2	85.00
294	9	10	3	70.00
295	9	11	1	78.00
296	9	11	2	48.00
297	9	11	3	80.00
298	10	1	1	92.00
299	10	1	2	77.00
300	10	1	3	94.00
301	10	2	1	70.00
302	10	2	2	46.00
303	10	2	3	72.00
304	10	3	1	80.00
305	10	3	2	65.00
306	10	3	3	82.00
307	10	4	1	90.00
308	10	4	2	75.00
309	10	4	3	92.00
310	10	5	1	42.00
311	10	5	2	85.00
312	10	5	3	70.00
313	10	6	1	78.00
314	10	6	2	95.00
315	10	6	3	43.00
316	10	7	1	88.00
317	10	7	2	73.00
318	10	7	3	90.00
319	10	8	1	66.00
320	10	8	2	83.00
321	10	8	3	68.00
322	10	9	1	76.00
323	10	9	2	56.00
324	10	9	3	78.00
325	10	10	1	86.00
326	10	10	2	71.00
327	10	10	3	88.00
328	10	11	1	96.00
329	10	11	2	81.00
330	10	11	3	66.00
331	11	12	1	78.00
332	11	12	2	95.00
333	11	12	3	80.00
334	11	13	1	88.00
335	11	13	2	73.00
336	11	13	3	90.00
337	11	14	1	50.00
338	11	14	2	83.00
339	11	14	3	68.00
340	11	15	1	76.00
341	11	15	2	93.00
342	11	15	3	51.00
343	11	16	1	86.00
344	11	16	2	71.00
345	11	16	3	88.00
346	11	17	1	96.00
347	11	17	2	81.00
348	11	17	3	66.00
349	11	18	1	74.00
350	11	18	2	47.00
351	11	18	3	76.00
352	11	19	1	84.00
353	11	19	2	69.00
354	11	19	3	86.00
355	11	20	1	94.00
356	11	20	2	79.00
357	11	20	3	96.00
358	11	21	1	43.00
359	11	21	2	89.00
360	11	21	3	74.00
361	11	22	1	82.00
362	11	22	2	67.00
363	11	22	3	44.00
364	12	12	1	58.00
365	12	12	2	81.00
366	12	12	3	66.00
367	12	13	1	74.00
368	12	13	2	91.00
369	12	13	3	42.00
370	12	14	1	84.00
371	12	14	2	69.00
372	12	14	3	86.00
373	12	15	1	94.00
374	12	15	2	79.00
375	12	15	3	96.00
376	12	16	1	72.00
377	12	16	2	55.00
378	12	16	3	74.00
379	12	17	1	82.00
380	12	17	2	67.00
381	12	17	3	84.00
382	12	18	1	92.00
383	12	18	2	77.00
384	12	18	3	94.00
385	12	19	1	51.00
386	12	19	2	87.00
387	12	19	3	72.00
388	12	20	1	80.00
389	12	20	2	65.00
390	12	20	3	52.00
391	12	21	1	90.00
392	12	21	2	75.00
393	12	21	3	92.00
394	12	22	1	68.00
395	12	22	2	85.00
396	12	22	3	70.00
397	13	12	1	82.00
398	13	12	2	67.00
399	13	12	3	84.00
400	13	13	1	92.00
401	13	13	2	77.00
402	13	13	3	94.00
403	13	14	1	70.00
404	13	14	2	46.00
405	13	14	3	72.00
406	13	15	1	80.00
407	13	15	2	65.00
408	13	15	3	82.00
409	13	16	1	90.00
410	13	16	2	75.00
411	13	16	3	92.00
412	13	17	1	42.00
413	13	17	2	85.00
414	13	17	3	70.00
415	13	18	1	78.00
416	13	18	2	95.00
417	13	18	3	43.00
418	13	19	1	88.00
419	13	19	2	73.00
420	13	19	3	90.00
421	13	20	1	66.00
422	13	20	2	83.00
423	13	20	3	68.00
424	13	21	1	76.00
425	13	21	2	56.00
426	13	21	3	78.00
427	13	22	1	86.00
428	13	22	2	71.00
429	13	22	3	88.00
430	14	12	1	68.00
431	14	12	2	54.00
432	14	12	3	70.00
433	14	13	1	78.00
434	14	13	2	95.00
435	14	13	3	80.00
436	14	14	1	88.00
437	14	14	2	73.00
438	14	14	3	90.00
439	14	15	1	50.00
440	14	15	2	83.00
441	14	15	3	68.00
442	14	16	1	76.00
443	14	16	2	93.00
444	14	16	3	51.00
445	14	17	1	86.00
446	14	17	2	71.00
447	14	17	3	88.00
448	14	18	1	96.00
449	14	18	2	81.00
450	14	18	3	66.00
451	14	19	1	74.00
452	14	19	2	47.00
453	14	19	3	76.00
454	14	20	1	84.00
455	14	20	2	69.00
456	14	20	3	86.00
457	14	21	1	94.00
458	14	21	2	79.00
459	14	21	3	96.00
460	14	22	1	43.00
461	14	22	2	89.00
462	14	22	3	74.00
463	15	12	1	86.00
464	15	12	2	71.00
465	15	12	3	88.00
466	15	13	1	58.00
467	15	13	2	81.00
468	15	13	3	66.00
469	15	14	1	74.00
470	15	14	2	91.00
471	15	14	3	42.00
472	15	15	1	84.00
473	15	15	2	69.00
474	15	15	3	86.00
475	15	16	1	94.00
476	15	16	2	79.00
477	15	16	3	96.00
478	15	17	1	72.00
479	15	17	2	55.00
480	15	17	3	74.00
481	15	18	1	82.00
482	15	18	2	67.00
483	15	18	3	84.00
484	15	19	1	92.00
485	15	19	2	77.00
486	15	19	3	94.00
487	15	20	1	51.00
488	15	20	2	87.00
489	15	20	3	72.00
490	15	21	1	80.00
491	15	21	2	65.00
492	15	21	3	52.00
493	15	22	1	90.00
494	15	22	2	75.00
495	15	22	3	92.00
496	16	12	1	72.00
497	16	12	2	89.00
498	16	12	3	50.00
499	16	13	1	82.00
500	16	13	2	67.00
501	16	13	3	84.00
502	16	14	1	92.00
503	16	14	2	77.00
504	16	14	3	94.00
505	16	15	1	70.00
506	16	15	2	46.00
507	16	15	3	72.00
508	16	16	1	80.00
509	16	16	2	65.00
510	16	16	3	82.00
511	16	17	1	90.00
512	16	17	2	75.00
513	16	17	3	92.00
514	16	18	1	42.00
515	16	18	2	85.00
516	16	18	3	70.00
517	16	19	1	78.00
518	16	19	2	95.00
519	16	19	3	43.00
520	16	20	1	88.00
521	16	20	2	73.00
522	16	20	3	90.00
523	16	21	1	66.00
524	16	21	2	83.00
525	16	21	3	68.00
526	16	22	1	76.00
527	16	22	2	56.00
528	16	22	3	78.00
529	17	12	1	90.00
530	17	12	2	75.00
531	17	12	3	92.00
532	17	13	1	68.00
533	17	13	2	54.00
534	17	13	3	70.00
535	17	14	1	78.00
536	17	14	2	95.00
537	17	14	3	80.00
538	17	15	1	88.00
539	17	15	2	73.00
540	17	15	3	90.00
541	17	16	1	50.00
542	17	16	2	83.00
543	17	16	3	68.00
544	17	17	1	76.00
545	17	17	2	93.00
546	17	17	3	51.00
547	17	18	1	86.00
548	17	18	2	71.00
549	17	18	3	88.00
550	17	19	1	96.00
551	17	19	2	81.00
552	17	19	3	66.00
553	17	20	1	74.00
554	17	20	2	47.00
555	17	20	3	76.00
556	17	21	1	84.00
557	17	21	2	69.00
558	17	21	3	86.00
559	17	22	1	94.00
560	17	22	2	79.00
561	17	22	3	96.00
562	18	12	1	76.00
563	18	12	2	93.00
564	18	12	3	78.00
565	18	13	1	86.00
566	18	13	2	71.00
567	18	13	3	88.00
568	18	14	1	58.00
569	18	14	2	81.00
570	18	14	3	66.00
571	18	15	1	74.00
572	18	15	2	91.00
573	18	15	3	42.00
574	18	16	1	84.00
575	18	16	2	69.00
576	18	16	3	86.00
577	18	17	1	94.00
578	18	17	2	79.00
579	18	17	3	96.00
580	18	18	1	72.00
581	18	18	2	55.00
582	18	18	3	74.00
583	18	19	1	82.00
584	18	19	2	67.00
585	18	19	3	84.00
586	18	20	1	92.00
587	18	20	2	77.00
588	18	20	3	94.00
589	18	21	1	51.00
590	18	21	2	87.00
591	18	21	3	72.00
592	18	22	1	80.00
593	18	22	2	65.00
594	18	22	3	52.00
595	19	12	1	49.00
596	19	12	2	79.00
597	19	12	3	96.00
598	19	13	1	72.00
599	19	13	2	89.00
600	19	13	3	50.00
601	19	14	1	82.00
602	19	14	2	67.00
603	19	14	3	84.00
604	19	15	1	92.00
605	19	15	2	77.00
606	19	15	3	94.00
607	19	16	1	70.00
608	19	16	2	46.00
609	19	16	3	72.00
610	19	17	1	80.00
611	19	17	2	65.00
612	19	17	3	82.00
613	19	18	1	90.00
614	19	18	2	75.00
615	19	18	3	92.00
616	19	19	1	42.00
617	19	19	2	85.00
618	19	19	3	70.00
619	19	20	1	78.00
620	19	20	2	95.00
621	19	20	3	43.00
622	19	21	1	88.00
623	19	21	2	73.00
624	19	21	3	90.00
625	19	22	1	66.00
626	19	22	2	83.00
627	19	22	3	68.00
628	20	12	1	80.00
629	20	12	2	65.00
630	20	12	3	82.00
631	20	13	1	90.00
632	20	13	2	75.00
633	20	13	3	92.00
634	20	14	1	68.00
635	20	14	2	54.00
636	20	14	3	70.00
637	20	15	1	78.00
638	20	15	2	95.00
639	20	15	3	80.00
640	20	16	1	88.00
641	20	16	2	73.00
642	20	16	3	90.00
643	20	17	1	50.00
644	20	17	2	83.00
645	20	17	3	68.00
646	20	18	1	76.00
647	20	18	2	93.00
648	20	18	3	51.00
649	20	19	1	86.00
650	20	19	2	71.00
651	20	19	3	88.00
652	20	20	1	96.00
653	20	20	2	81.00
654	20	20	3	66.00
655	20	21	1	74.00
656	20	21	2	47.00
657	20	21	3	76.00
658	20	22	1	84.00
659	20	22	2	69.00
660	20	22	3	86.00
661	21	23	1	66.00
662	21	23	2	45.00
663	21	23	3	68.00
664	21	24	1	76.00
665	21	24	2	93.00
666	21	24	3	78.00
667	21	25	1	86.00
668	21	25	2	71.00
669	21	25	3	88.00
670	21	26	1	58.00
671	21	26	2	81.00
672	21	26	3	66.00
673	21	27	1	74.00
674	21	27	2	91.00
675	21	27	3	42.00
676	21	28	1	84.00
677	21	28	2	69.00
678	21	28	3	86.00
679	21	29	1	94.00
680	21	29	2	79.00
681	21	29	3	96.00
682	21	30	1	72.00
683	21	30	2	55.00
684	21	30	3	74.00
685	21	31	1	82.00
686	21	31	2	67.00
687	21	31	3	84.00
688	21	32	1	92.00
689	21	32	2	77.00
690	21	32	3	94.00
691	21	33	1	51.00
692	21	33	2	87.00
693	21	33	3	72.00
694	22	23	1	84.00
695	22	23	2	69.00
696	22	23	3	86.00
697	22	24	1	49.00
698	22	24	2	79.00
699	22	24	3	96.00
700	22	25	1	72.00
701	22	25	2	89.00
702	22	25	3	50.00
703	22	26	1	82.00
704	22	26	2	67.00
705	22	26	3	84.00
706	22	27	1	92.00
707	22	27	2	77.00
708	22	27	3	94.00
709	22	28	1	70.00
710	22	28	2	46.00
711	22	28	3	72.00
712	22	29	1	80.00
713	22	29	2	65.00
714	22	29	3	82.00
715	22	30	1	90.00
716	22	30	2	75.00
717	22	30	3	92.00
718	22	31	1	42.00
719	22	31	2	85.00
720	22	31	3	70.00
721	22	32	1	78.00
722	22	32	2	95.00
723	22	32	3	43.00
724	22	33	1	88.00
725	22	33	2	73.00
726	22	33	3	90.00
727	23	23	1	70.00
728	23	23	2	87.00
729	23	23	3	58.00
730	23	24	1	80.00
731	23	24	2	65.00
732	23	24	3	82.00
733	23	25	1	90.00
734	23	25	2	75.00
735	23	25	3	92.00
736	23	26	1	68.00
737	23	26	2	54.00
738	23	26	3	70.00
739	23	27	1	78.00
740	23	27	2	95.00
741	23	27	3	80.00
742	23	28	1	88.00
743	23	28	2	73.00
744	23	28	3	90.00
745	23	29	1	50.00
746	23	29	2	83.00
747	23	29	3	68.00
748	23	30	1	76.00
749	23	30	2	93.00
750	23	30	3	51.00
751	23	31	1	86.00
752	23	31	2	71.00
753	23	31	3	88.00
754	23	32	1	96.00
755	23	32	2	81.00
756	23	32	3	66.00
757	23	33	1	74.00
758	23	33	2	47.00
759	23	33	3	76.00
760	24	23	1	88.00
761	24	23	2	73.00
762	24	23	3	90.00
763	24	24	1	66.00
764	24	24	2	45.00
765	24	24	3	68.00
766	24	25	1	76.00
767	24	25	2	93.00
768	24	25	3	78.00
769	24	26	1	86.00
770	24	26	2	71.00
771	24	26	3	88.00
772	24	27	1	58.00
773	24	27	2	81.00
774	24	27	3	66.00
775	24	28	1	74.00
776	24	28	2	91.00
777	24	28	3	42.00
778	24	29	1	84.00
779	24	29	2	69.00
780	24	29	3	86.00
781	24	30	1	94.00
782	24	30	2	79.00
783	24	30	3	96.00
784	24	31	1	72.00
785	24	31	2	55.00
786	24	31	3	74.00
787	24	32	1	82.00
788	24	32	2	67.00
789	24	32	3	84.00
790	24	33	1	92.00
791	24	33	2	77.00
792	24	33	3	94.00
793	25	23	1	74.00
794	25	23	2	91.00
795	25	23	3	76.00
796	25	24	1	84.00
797	25	24	2	69.00
798	25	24	3	86.00
799	25	25	1	49.00
800	25	25	2	79.00
801	25	25	3	96.00
802	25	26	1	72.00
803	25	26	2	89.00
804	25	26	3	50.00
805	25	27	1	82.00
806	25	27	2	67.00
807	25	27	3	84.00
808	25	28	1	92.00
809	25	28	2	77.00
810	25	28	3	94.00
811	25	29	1	70.00
812	25	29	2	46.00
813	25	29	3	72.00
814	25	30	1	80.00
815	25	30	2	65.00
816	25	30	3	82.00
817	25	31	1	90.00
818	25	31	2	75.00
819	25	31	3	92.00
820	25	32	1	42.00
821	25	32	2	85.00
822	25	32	3	70.00
823	25	33	1	78.00
824	25	33	2	95.00
825	25	33	3	43.00
826	26	23	1	57.00
827	26	23	2	77.00
828	26	23	3	94.00
829	26	24	1	70.00
830	26	24	2	87.00
831	26	24	3	58.00
832	26	25	1	80.00
833	26	25	2	65.00
834	26	25	3	82.00
835	26	26	1	90.00
836	26	26	2	75.00
837	26	26	3	92.00
838	26	27	1	68.00
839	26	27	2	54.00
840	26	27	3	70.00
841	26	28	1	78.00
842	26	28	2	95.00
843	26	28	3	80.00
844	26	29	1	88.00
845	26	29	2	73.00
846	26	29	3	90.00
847	26	30	1	50.00
848	26	30	2	83.00
849	26	30	3	68.00
850	26	31	1	76.00
851	26	31	2	93.00
852	26	31	3	51.00
853	26	32	1	86.00
854	26	32	2	71.00
855	26	32	3	88.00
856	26	33	1	96.00
857	26	33	2	81.00
858	26	33	3	66.00
859	27	23	1	78.00
860	27	23	2	95.00
861	27	23	3	80.00
862	27	24	1	88.00
863	27	24	2	73.00
864	27	24	3	90.00
865	27	25	1	66.00
866	27	25	2	45.00
867	27	25	3	68.00
868	27	26	1	76.00
869	27	26	2	93.00
870	27	26	3	78.00
871	27	27	1	86.00
872	27	27	2	71.00
873	27	27	3	88.00
874	27	28	1	58.00
875	27	28	2	81.00
876	27	28	3	66.00
877	27	29	1	74.00
878	27	29	2	91.00
879	27	29	3	42.00
880	27	30	1	84.00
881	27	30	2	69.00
882	27	30	3	86.00
883	27	31	1	94.00
884	27	31	2	79.00
885	27	31	3	96.00
886	27	32	1	72.00
887	27	32	2	55.00
888	27	32	3	74.00
889	27	33	1	82.00
890	27	33	2	67.00
891	27	33	3	84.00
892	28	23	1	96.00
893	28	23	2	53.00
894	28	23	3	66.00
895	28	24	1	74.00
896	28	24	2	91.00
897	28	24	3	76.00
898	28	25	1	84.00
899	28	25	2	69.00
900	28	25	3	86.00
901	28	26	1	49.00
902	28	26	2	79.00
903	28	26	3	96.00
904	28	27	1	72.00
905	28	27	2	89.00
906	28	27	3	50.00
907	28	28	1	82.00
908	28	28	2	67.00
909	28	28	3	84.00
910	28	29	1	92.00
911	28	29	2	77.00
912	28	29	3	94.00
913	28	30	1	70.00
914	28	30	2	46.00
915	28	30	3	72.00
916	28	31	1	80.00
917	28	31	2	65.00
918	28	31	3	82.00
919	28	32	1	90.00
920	28	32	2	75.00
921	28	32	3	92.00
922	28	33	1	42.00
923	28	33	2	85.00
924	28	33	3	70.00
925	29	23	1	82.00
926	29	23	2	67.00
927	29	23	3	84.00
928	29	24	1	57.00
929	29	24	2	77.00
930	29	24	3	94.00
931	29	25	1	70.00
932	29	25	2	87.00
933	29	25	3	58.00
934	29	26	1	80.00
935	29	26	2	65.00
936	29	26	3	82.00
937	29	27	1	90.00
938	29	27	2	75.00
939	29	27	3	92.00
940	29	28	1	68.00
941	29	28	2	54.00
942	29	28	3	70.00
943	29	29	1	78.00
944	29	29	2	95.00
945	29	29	3	80.00
946	29	30	1	88.00
947	29	30	2	73.00
948	29	30	3	90.00
949	29	31	1	50.00
950	29	31	2	83.00
951	29	31	3	68.00
952	29	32	1	76.00
953	29	32	2	93.00
954	29	32	3	51.00
955	29	33	1	86.00
956	29	33	2	71.00
957	29	33	3	88.00
958	30	23	1	68.00
959	30	23	2	85.00
960	30	23	3	49.00
961	30	24	1	78.00
962	30	24	2	95.00
963	30	24	3	80.00
964	30	25	1	88.00
965	30	25	2	73.00
966	30	25	3	90.00
967	30	26	1	66.00
968	30	26	2	45.00
969	30	26	3	68.00
970	30	27	1	76.00
971	30	27	2	93.00
972	30	27	3	78.00
973	30	28	1	86.00
974	30	28	2	71.00
975	30	28	3	88.00
976	30	29	1	58.00
977	30	29	2	81.00
978	30	29	3	66.00
979	30	30	1	74.00
980	30	30	2	91.00
981	30	30	3	42.00
982	30	31	1	84.00
983	30	31	2	69.00
984	30	31	3	86.00
985	30	32	1	94.00
986	30	32	2	79.00
987	30	32	3	96.00
988	30	33	1	72.00
989	30	33	2	55.00
990	30	33	3	74.00
\.


--
-- Data for Name: pago; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pago (id, id_matricula, concepto, monto, fecha_pago) FROM stdin;
1	1	Pensión Mes 1 - Febrero	1000.00	2026-02-05
2	1	Pensión Mes 2 - Marzo	1000.00	2026-03-05
3	1	Pensión Mes 3 - Abril	1000.00	2026-04-05
4	1	Pensión Mes 4 - Mayo	1000.00	2026-05-05
5	1	Pensión Mes 5 - Junio	1000.00	2026-06-05
6	1	Pensión Mes 6 - Julio	1000.00	2026-07-05
7	1	Pensión Mes 7 - Agosto	1000.00	2026-08-05
8	1	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
9	1	Pensión Mes 9 - Octubre	1000.00	2026-10-05
10	1	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
11	2	Pensión Mes 1 - Febrero	1000.00	2026-02-05
12	2	Pensión Mes 2 - Marzo	1000.00	2026-03-05
13	2	Pensión Mes 3 - Abril	1000.00	2026-04-05
14	2	Pensión Mes 4 - Mayo	1000.00	2026-05-05
15	2	Pensión Mes 5 - Junio	1000.00	2026-06-05
16	2	Pensión Mes 6 - Julio	1000.00	2026-07-05
17	2	Pensión Mes 7 - Agosto	1000.00	2026-08-05
18	2	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
19	2	Pensión Mes 9 - Octubre	1000.00	2026-10-05
20	2	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
21	3	Pensión Mes 1 - Febrero	1000.00	2026-02-05
22	3	Pensión Mes 2 - Marzo	1000.00	2026-03-05
23	3	Pensión Mes 3 - Abril	1000.00	2026-04-05
24	3	Pensión Mes 4 - Mayo	1000.00	2026-05-05
25	3	Pensión Mes 5 - Junio	1000.00	2026-06-05
26	3	Pensión Mes 6 - Julio	1000.00	2026-07-05
27	3	Pensión Mes 7 - Agosto	1000.00	2026-08-05
28	3	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
29	3	Pensión Mes 9 - Octubre	1000.00	2026-10-05
30	3	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
31	4	Pensión Mes 1 - Febrero	1000.00	2026-02-05
32	4	Pensión Mes 2 - Marzo	1000.00	2026-03-05
33	4	Pensión Mes 3 - Abril	1000.00	2026-04-05
34	4	Pensión Mes 4 - Mayo	1000.00	2026-05-05
35	4	Pensión Mes 5 - Junio	1000.00	2026-06-05
36	4	Pensión Mes 6 - Julio	1000.00	2026-07-05
37	4	Pensión Mes 7 - Agosto	1000.00	2026-08-05
38	4	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
39	4	Pensión Mes 9 - Octubre	1000.00	2026-10-05
40	4	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
41	5	Pensión Mes 1 - Febrero	1000.00	2026-02-05
42	5	Pensión Mes 2 - Marzo	1000.00	2026-03-05
43	5	Pensión Mes 3 - Abril	1000.00	2026-04-05
44	5	Pensión Mes 4 - Mayo	1000.00	2026-05-05
45	5	Pensión Mes 5 - Junio	1000.00	2026-06-05
46	5	Pensión Mes 6 - Julio	1000.00	2026-07-05
47	5	Pensión Mes 7 - Agosto	1000.00	2026-08-05
48	5	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
49	5	Pensión Mes 9 - Octubre	1000.00	2026-10-05
50	5	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
51	6	Pensión Mes 1 - Febrero	1000.00	2026-02-05
52	6	Pensión Mes 2 - Marzo	1000.00	2026-03-05
53	6	Pensión Mes 3 - Abril	1000.00	2026-04-05
54	6	Pensión Mes 4 - Mayo	1000.00	2026-05-05
55	6	Pensión Mes 5 - Junio	1000.00	2026-06-05
56	6	Pensión Mes 6 - Julio	1000.00	2026-07-05
57	6	Pensión Mes 7 - Agosto	1000.00	2026-08-05
58	6	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
59	6	Pensión Mes 9 - Octubre	1000.00	2026-10-05
60	6	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
61	7	Pensión Mes 1 - Febrero	1000.00	2026-02-05
62	7	Pensión Mes 2 - Marzo	1000.00	2026-03-05
63	7	Pensión Mes 3 - Abril	1000.00	2026-04-05
64	7	Pensión Mes 4 - Mayo	1000.00	2026-05-05
65	7	Pensión Mes 5 - Junio	1000.00	2026-06-05
66	7	Pensión Mes 6 - Julio	1000.00	2026-07-05
67	7	Pensión Mes 7 - Agosto	1000.00	2026-08-05
68	7	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
69	7	Pensión Mes 9 - Octubre	1000.00	2026-10-05
70	7	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
71	8	Pensión Mes 1 - Febrero	1000.00	2026-02-05
72	8	Pensión Mes 2 - Marzo	1000.00	2026-03-05
73	8	Pensión Mes 3 - Abril	1000.00	2026-04-05
74	8	Pensión Mes 4 - Mayo	1000.00	2026-05-05
75	9	Pensión Mes 1 - Febrero	1000.00	2026-02-05
76	9	Pensión Mes 2 - Marzo	1000.00	2026-03-05
77	11	Pensión Mes 1 - Febrero	1000.00	2026-02-05
78	11	Pensión Mes 2 - Marzo	1000.00	2026-03-05
79	11	Pensión Mes 3 - Abril	1000.00	2026-04-05
80	11	Pensión Mes 4 - Mayo	1000.00	2026-05-05
81	11	Pensión Mes 5 - Junio	1000.00	2026-06-05
82	11	Pensión Mes 6 - Julio	1000.00	2026-07-05
83	11	Pensión Mes 7 - Agosto	1000.00	2026-08-05
84	11	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
85	11	Pensión Mes 9 - Octubre	1000.00	2026-10-05
86	11	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
87	12	Pensión Mes 1 - Febrero	1000.00	2026-02-05
88	12	Pensión Mes 2 - Marzo	1000.00	2026-03-05
89	12	Pensión Mes 3 - Abril	1000.00	2026-04-05
90	12	Pensión Mes 4 - Mayo	1000.00	2026-05-05
91	12	Pensión Mes 5 - Junio	1000.00	2026-06-05
92	12	Pensión Mes 6 - Julio	1000.00	2026-07-05
93	12	Pensión Mes 7 - Agosto	1000.00	2026-08-05
94	12	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
95	12	Pensión Mes 9 - Octubre	1000.00	2026-10-05
96	12	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
97	13	Pensión Mes 1 - Febrero	1000.00	2026-02-05
98	13	Pensión Mes 2 - Marzo	1000.00	2026-03-05
99	13	Pensión Mes 3 - Abril	1000.00	2026-04-05
100	13	Pensión Mes 4 - Mayo	1000.00	2026-05-05
101	13	Pensión Mes 5 - Junio	1000.00	2026-06-05
102	13	Pensión Mes 6 - Julio	1000.00	2026-07-05
103	13	Pensión Mes 7 - Agosto	1000.00	2026-08-05
104	13	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
105	13	Pensión Mes 9 - Octubre	1000.00	2026-10-05
106	13	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
107	14	Pensión Mes 1 - Febrero	1000.00	2026-02-05
108	14	Pensión Mes 2 - Marzo	1000.00	2026-03-05
109	14	Pensión Mes 3 - Abril	1000.00	2026-04-05
110	14	Pensión Mes 4 - Mayo	1000.00	2026-05-05
111	14	Pensión Mes 5 - Junio	1000.00	2026-06-05
112	14	Pensión Mes 6 - Julio	1000.00	2026-07-05
113	14	Pensión Mes 7 - Agosto	1000.00	2026-08-05
114	14	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
115	14	Pensión Mes 9 - Octubre	1000.00	2026-10-05
116	14	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
117	15	Pensión Mes 1 - Febrero	1000.00	2026-02-05
118	15	Pensión Mes 2 - Marzo	1000.00	2026-03-05
119	15	Pensión Mes 3 - Abril	1000.00	2026-04-05
120	15	Pensión Mes 4 - Mayo	1000.00	2026-05-05
121	15	Pensión Mes 5 - Junio	1000.00	2026-06-05
122	15	Pensión Mes 6 - Julio	1000.00	2026-07-05
123	15	Pensión Mes 7 - Agosto	1000.00	2026-08-05
124	15	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
125	15	Pensión Mes 9 - Octubre	1000.00	2026-10-05
126	15	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
127	16	Pensión Mes 1 - Febrero	1000.00	2026-02-05
128	16	Pensión Mes 2 - Marzo	1000.00	2026-03-05
129	16	Pensión Mes 3 - Abril	1000.00	2026-04-05
130	16	Pensión Mes 4 - Mayo	1000.00	2026-05-05
131	16	Pensión Mes 5 - Junio	1000.00	2026-06-05
132	16	Pensión Mes 6 - Julio	1000.00	2026-07-05
133	16	Pensión Mes 7 - Agosto	1000.00	2026-08-05
134	16	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
135	16	Pensión Mes 9 - Octubre	1000.00	2026-10-05
136	16	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
137	17	Pensión Mes 1 - Febrero	1000.00	2026-02-05
138	17	Pensión Mes 2 - Marzo	1000.00	2026-03-05
139	17	Pensión Mes 3 - Abril	1000.00	2026-04-05
140	17	Pensión Mes 4 - Mayo	1000.00	2026-05-05
141	17	Pensión Mes 5 - Junio	1000.00	2026-06-05
142	17	Pensión Mes 6 - Julio	1000.00	2026-07-05
143	17	Pensión Mes 7 - Agosto	1000.00	2026-08-05
144	17	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
145	17	Pensión Mes 9 - Octubre	1000.00	2026-10-05
146	17	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
147	18	Pensión Mes 1 - Febrero	1000.00	2026-02-05
148	18	Pensión Mes 2 - Marzo	1000.00	2026-03-05
149	18	Pensión Mes 3 - Abril	1000.00	2026-04-05
150	18	Pensión Mes 4 - Mayo	1000.00	2026-05-05
151	18	Pensión Mes 5 - Junio	1000.00	2026-06-05
152	18	Pensión Mes 6 - Julio	1000.00	2026-07-05
153	21	Pensión Mes 1 - Febrero	1000.00	2026-02-05
154	21	Pensión Mes 2 - Marzo	1000.00	2026-03-05
155	21	Pensión Mes 3 - Abril	1000.00	2026-04-05
156	21	Pensión Mes 4 - Mayo	1000.00	2026-05-05
157	21	Pensión Mes 5 - Junio	1000.00	2026-06-05
158	21	Pensión Mes 6 - Julio	1000.00	2026-07-05
159	21	Pensión Mes 7 - Agosto	1000.00	2026-08-05
160	21	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
161	21	Pensión Mes 9 - Octubre	1000.00	2026-10-05
162	21	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
163	22	Pensión Mes 1 - Febrero	1000.00	2026-02-05
164	22	Pensión Mes 2 - Marzo	1000.00	2026-03-05
165	22	Pensión Mes 3 - Abril	1000.00	2026-04-05
166	22	Pensión Mes 4 - Mayo	1000.00	2026-05-05
167	22	Pensión Mes 5 - Junio	1000.00	2026-06-05
168	22	Pensión Mes 6 - Julio	1000.00	2026-07-05
169	22	Pensión Mes 7 - Agosto	1000.00	2026-08-05
170	22	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
171	22	Pensión Mes 9 - Octubre	1000.00	2026-10-05
172	22	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
173	23	Pensión Mes 1 - Febrero	1000.00	2026-02-05
174	23	Pensión Mes 2 - Marzo	1000.00	2026-03-05
175	23	Pensión Mes 3 - Abril	1000.00	2026-04-05
176	23	Pensión Mes 4 - Mayo	1000.00	2026-05-05
177	23	Pensión Mes 5 - Junio	1000.00	2026-06-05
178	23	Pensión Mes 6 - Julio	1000.00	2026-07-05
179	23	Pensión Mes 7 - Agosto	1000.00	2026-08-05
180	23	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
181	23	Pensión Mes 9 - Octubre	1000.00	2026-10-05
182	23	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
183	24	Pensión Mes 1 - Febrero	1000.00	2026-02-05
184	24	Pensión Mes 2 - Marzo	1000.00	2026-03-05
185	24	Pensión Mes 3 - Abril	1000.00	2026-04-05
186	24	Pensión Mes 4 - Mayo	1000.00	2026-05-05
187	24	Pensión Mes 5 - Junio	1000.00	2026-06-05
188	24	Pensión Mes 6 - Julio	1000.00	2026-07-05
189	24	Pensión Mes 7 - Agosto	1000.00	2026-08-05
190	24	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
191	24	Pensión Mes 9 - Octubre	1000.00	2026-10-05
192	24	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
193	25	Pensión Mes 1 - Febrero	1000.00	2026-02-05
194	25	Pensión Mes 2 - Marzo	1000.00	2026-03-05
195	25	Pensión Mes 3 - Abril	1000.00	2026-04-05
196	25	Pensión Mes 4 - Mayo	1000.00	2026-05-05
197	25	Pensión Mes 5 - Junio	1000.00	2026-06-05
198	25	Pensión Mes 6 - Julio	1000.00	2026-07-05
199	25	Pensión Mes 7 - Agosto	1000.00	2026-08-05
200	25	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
201	25	Pensión Mes 9 - Octubre	1000.00	2026-10-05
202	25	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
203	26	Pensión Mes 1 - Febrero	1000.00	2026-02-05
204	26	Pensión Mes 2 - Marzo	1000.00	2026-03-05
205	26	Pensión Mes 3 - Abril	1000.00	2026-04-05
206	26	Pensión Mes 4 - Mayo	1000.00	2026-05-05
207	26	Pensión Mes 5 - Junio	1000.00	2026-06-05
208	26	Pensión Mes 6 - Julio	1000.00	2026-07-05
209	26	Pensión Mes 7 - Agosto	1000.00	2026-08-05
210	26	Pensión Mes 8 - Septiembre	1000.00	2026-09-05
211	26	Pensión Mes 9 - Octubre	1000.00	2026-10-05
212	26	Pensión Mes 10 - Noviembre	1000.00	2026-11-05
213	27	Pensión Mes 1 - Febrero	1000.00	2026-02-05
214	27	Pensión Mes 2 - Marzo	1000.00	2026-03-05
215	27	Pensión Mes 3 - Abril	1000.00	2026-04-05
216	27	Pensión Mes 4 - Mayo	1000.00	2026-05-05
217	27	Pensión Mes 5 - Junio	1000.00	2026-06-05
218	27	Pensión Mes 6 - Julio	1000.00	2026-07-05
219	27	Pensión Mes 7 - Agosto	1000.00	2026-08-05
220	28	Pensión Mes 1 - Febrero	1000.00	2026-02-05
\.


--
-- Data for Name: persona; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.persona (ci, nombres, apellidos, telefono, direccion, fecha_nacimiento, genero) FROM stdin;
7001001	Mateo	Quispe Mamani	70112001	Av. América #142	2009-03-14	Masculino
7001002	Valeria	Condori Flores	70112002	Calle Sucre #210	2009-05-22	Femenino
7001003	Diego	Apaza Vargas	70112003	Av. Blanco Galindo Km 4	2008-11-08	Masculino
7001004	Camila	Torrico Rojas	70112004	Calle Jordán #88	2009-01-19	Femenino
7001005	Sebastián	Mendoza López	70112005	Av. Heroínas #512	2009-07-03	Masculino
7001006	Sofía	Choque Gutiérrez	70112006	Calle Bolívar #305	2009-02-27	Femenino
7001007	Lucas	Fernández Ríos	70112007	Av. Simón López #94	2008-12-15	Masculino
7001008	Isabella	Sánchez Pinto	70112008	Calle España #177	2009-06-11	Femenino
7001009	Alejandro	Huanca Soliz	70112009	Av. Beijing #420	2009-04-02	Masculino
7001010	Martina	Paredes Guzmán	70112010	Calle Ayacucho #63	2009-08-29	Femenino
7001011	Thiago	Villarroel Cruz	70112011	Av. Circunvalación #710	2008-10-21	Masculino
7001012	Luciana	Arnez Camacho	70112012	Calle Lanza #159	2009-03-30	Femenino
7001013	Gabriel	Callizaya Nina	70112013	Av. Uyuni #233	2009-01-07	Masculino
7001014	Emilia	Delgado Terceros	70112014	Calle Santiváñez #412	2009-09-16	Femenino
7001015	Joaquín	Patzi Herrera	70112015	Av. Aroma #85	2008-12-04	Masculino
7001016	Antonella	Orellana Siles	70112016	Calle Baptista #291	2009-05-12	Femenino
7001017	Nicolás	Llanos Aguilar	70112017	Av. Pando #604	2009-02-18	Masculino
7001018	Renata	Copa Castellón	70112018	Calle Colombia #118	2009-07-25	Femenino
7001019	Samuel	Zeballos Rocha	70112019	Av. Costanera #350	2008-11-30	Masculino
7001020	Abril	Bustos Morales	70112020	Calle Nataniel Aguirre #77	2009-04-14	Femenino
7001021	Tomás	Ticona Velasco	70112021	Av. Villazón Km 3	2009-06-09	Masculino
7001022	Julieta	Saavedra Tapia	70112022	Calle 25 de Mayo #502	2009-01-23	Femenino
7001023	Emiliano	Salazar Méndez	70112023	Av. Salamanca #190	2008-10-12	Masculino
7001024	Victoria	Aguilar Ferrufino	70112024	Calle Oruro #274	2009-08-05	Femenino
7001025	Bruno	Cárdenas Prado	70112025	Av. América #880	2009-03-19	Masculino
7001026	Catalina	Gutiérrez Lora	70112026	Calle Hamiraya #134	2009-09-02	Femenino
7001027	Dante	Montaño Céspedes	70112027	Av. Capitán Ustariz #445	2008-12-28	Masculino
7001028	Mía	Vargas Antezana	70112028	Calle Junín #99	2009-05-29	Femenino
7001029	Ian	Rojas Balderrama	70112029	Av. Libertador #312	2009-02-08	Masculino
7001030	Amanda	Flores Ledezma	70112030	Calle Potosí #166	2009-07-17	Femenino
8001001	Carlos	Quispe Mamani	76540001	Av. América #142	1979-04-12	Masculino
8001002	Elena	Rojas Torrico	76540002	Calle Jordán #88	1980-02-19	Femenino
8001003	Fernando	Mendoza Paz	76540003	Av. Heroínas #512	1978-06-15	Masculino
8001004	Mónica	Gutiérrez Vega	76540004	Calle Bolívar #305	1982-09-28	Femenino
8001005	Jorge	Fernández Alba	76540005	Av. Simón López #94	1975-12-09	Masculino
8001006	Claudia	Pinto Sánchez	76540006	Calle España #177	1983-03-17	Femenino
8001007	Andrés	Huanca Soliz	76540007	Av. Beijing #420	1980-07-21	Masculino
8001008	Beatriz	Guzmán Paredes	76540008	Calle Ayacucho #63	1958-05-14	Femenino
8001009	Eduardo	Villarroel Cruz	76540009	Av. Circunvalación #710	1977-10-30	Masculino
8001010	Silvia	Camacho Arnez	76540010	Calle Lanza #159	1981-01-11	Femenino
8001011	Marco	Callizaya Nina	76540011	Av. Uyuni #233	1979-08-04	Masculino
8001012	Lucía	Terceros Delgado	76540012	Calle Santiváñez #412	1984-11-27	Femenino
8001013	Javier	Patzi Herrera	76540013	Av. Aroma #85	1976-03-08	Masculino
8001014	Carmen	Orellana Siles	76540014	Calle Baptista #291	1982-06-19	Femenino
8001015	Raúl	Llanos Aguilar	76540015	Av. Pando #604	1978-09-02	Masculino
8001016	Natalia	Copa Castellón	76540016	Calle Colombia #118	1985-12-16	Femenino
8001017	Óscar	Zeballos Rocha	76540017	Av. Costanera #350	1974-02-24	Masculino
8001018	Paola	Bustos Morales	76540018	Calle Nataniel Aguirre #77	1983-07-07	Femenino
8001019	Hugo	Ticona Velasco	76540019	Av. Villazón Km 3	1977-04-29	Masculino
8001020	Valeria	Saavedra Tapia	76540020	Calle 25 de Mayo #502	1980-10-13	Femenino
8001021	Gustavo	Salazar Méndez	76540021	Av. Salamanca #190	1979-01-26	Masculino
8001022	Jimena	Aguilar Ferrufino	76540022	Calle Oruro #274	1982-05-18	Femenino
8001023	Álvaro	Cárdenas Prado	76540023	Av. América #880	1976-08-09	Masculino
8001024	Lorena	Gutiérrez Lora	76540024	Calle Hamiraya #134	1984-11-22	Femenino
8001025	Rodrigo	Montaño Céspedes	76540025	Av. Capitán Ustariz #445	1975-06-30	Masculino
8001026	Daniela	Vargas Antezana	76540026	Calle Junín #99	1986-03-12	Femenino
8001027	Mauricio	Rojas Balderrama	76540027	Av. Libertador #312	1978-12-01	Masculino
9001001	Patricia	Salinas Rocha	77410001	Av. América #215	1984-05-11	Femenino
9001002	Marcelo	Vargas Torrico	77410002	Calle Sucre #410	1981-09-23	Masculino
9001003	Verónica	Mendoza Siles	77410003	Av. Blanco Galindo Km 2	1986-02-14	Femenino
9001004	Edwin	Choque Paz	77410004	Calle Jordán #192	1980-11-30	Masculino
9001005	Natalia	Fernández Vega	77410005	Av. Heroínas #630	1985-07-08	Femenino
9001006	Gustavo	Pinto Camacho	77410006	Calle Bolívar #128	1979-03-19	Masculino
9001007	Andrea	Huanca Delgado	77410007	Av. Simón López #245	1988-10-04	Femenino
9001008	Javier	Guzmán Tapia	77410008	Calle España #309	1983-01-27	Masculino
9001009	Karina	Villarroel Nina	77410009	Av. Beijing #514	1987-06-16	Femenino
9001010	Ramiro	Callizaya Soliz	77410010	Calle Ayacucho #84	1982-12-12	Masculino
9001011	Sandra	Orellana Cruz	77410011	Av. Circunvalación #902	1978-08-29	Femenino
8710469	Cesia Alondra	Triveño Moreno	76910010	Cochabamba	2002-01-01	Femenino
1111111	Nombre Admin	Apellido Admin	76910011	Cochabamba	1990-01-01	Masculino
\.


--
-- Data for Name: profesor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.profesor (id, ci_persona, especialidad) FROM stdin;
1	9001001	Lenguaje
2	9001002	Matemáticas
3	9001003	Ciencias Sociales
4	9001004	Ciencias Naturales
5	9001005	Física
6	9001006	Química
7	9001007	Inglés
8	9001008	Educación Física
9	9001009	Artes Plásticas
10	9001010	Música
11	9001011	Religión
\.


--
-- Data for Name: rol; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rol (id, nombre_rol) FROM stdin;
1	administrativo
2	profesor
3	estudiante
4	tutor
\.


--
-- Data for Name: tutor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tutor (id, ci_persona) FROM stdin;
1	8001001
2	8001002
3	8001003
4	8001004
5	8001005
6	8001006
7	8001007
8	8001008
9	8001009
10	8001010
11	8001011
12	8001012
13	8001013
14	8001014
15	8001015
16	8001016
17	8001017
18	8001018
19	8001019
20	8001020
21	8001021
22	8001022
23	8001023
24	8001024
25	8001025
26	8001026
27	8001027
\.


--
-- Data for Name: tutor_estudiante; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tutor_estudiante (id, id_tutor, id_estudiante, parentesco) FROM stdin;
1	1	1	Padre
2	1	2	Padre
3	1	3	Padrastro
4	1	4	Tío
5	2	5	Madre
6	3	6	Padre
7	4	7	Madre
8	5	8	Tío
9	6	9	Madre
10	7	10	Padre
11	8	11	Abuela
12	9	12	Tío
13	10	13	Madre
14	11	14	Padre
15	12	15	Madre
16	13	16	Padre
17	14	17	Tía
18	15	18	Padre
19	16	19	Madre
20	17	20	Tío
21	18	21	Madre
22	19	22	Padre
23	20	23	Madre
24	21	24	Padre
25	22	25	Tía
26	23	26	Padre
27	24	27	Madre
28	25	28	Padrastro
29	26	29	Madre
30	27	30	Padre
\.


--
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuario (id, correo, password, ci_persona, id_rol) FROM stdin;
1	mateo_7001001@gmail.com	7001001	7001001	3
2	valeria_7001002@gmail.com	7001002	7001002	3
3	diego_7001003@gmail.com	7001003	7001003	3
4	camila_7001004@gmail.com	7001004	7001004	3
5	sebastian_7001005@gmail.com	7001005	7001005	3
6	sofia_7001006@gmail.com	7001006	7001006	3
7	lucas_7001007@gmail.com	7001007	7001007	3
8	isabella_7001008@gmail.com	7001008	7001008	3
9	alejandro_7001009@gmail.com	7001009	7001009	3
10	martina_7001010@gmail.com	7001010	7001010	3
11	thiago_7001011@gmail.com	7001011	7001011	3
12	luciana_7001012@gmail.com	7001012	7001012	3
13	gabriel_7001013@gmail.com	7001013	7001013	3
14	emilia_7001014@gmail.com	7001014	7001014	3
15	joaquin_7001015@gmail.com	7001015	7001015	3
16	antonella_7001016@gmail.com	7001016	7001016	3
17	nicolas_7001017@gmail.com	7001017	7001017	3
18	renata_7001018@gmail.com	7001018	7001018	3
19	samuel_7001019@gmail.com	7001019	7001019	3
20	abril_7001020@gmail.com	7001020	7001020	3
21	tomas_7001021@gmail.com	7001021	7001021	3
22	julieta_7001022@gmail.com	7001022	7001022	3
23	emiliano_7001023@gmail.com	7001023	7001023	3
24	victoria_7001024@gmail.com	7001024	7001024	3
25	bruno_7001025@gmail.com	7001025	7001025	3
26	catalina_7001026@gmail.com	7001026	7001026	3
27	dante_7001027@gmail.com	7001027	7001027	3
28	mia_7001028@gmail.com	7001028	7001028	3
29	ian_7001029@gmail.com	7001029	7001029	3
30	amanda_7001030@gmail.com	7001030	7001030	3
31	carlos_8001001@gmail.com	8001001	8001001	4
32	elena_8001002@gmail.com	8001002	8001002	4
33	fernando_8001003@gmail.com	8001003	8001003	4
34	monica_8001004@gmail.com	8001004	8001004	4
35	jorge_8001005@gmail.com	8001005	8001005	4
36	claudia_8001006@gmail.com	8001006	8001006	4
37	andres_8001007@gmail.com	8001007	8001007	4
38	beatriz_8001008@gmail.com	8001008	8001008	4
39	eduardo_8001009@gmail.com	8001009	8001009	4
40	silvia_8001010@gmail.com	8001010	8001010	4
41	marco_8001011@gmail.com	8001011	8001011	4
42	lucia_8001012@gmail.com	8001012	8001012	4
43	javier_8001013@gmail.com	8001013	8001013	4
44	carmen_8001014@gmail.com	8001014	8001014	4
45	raul_8001015@gmail.com	8001015	8001015	4
46	natalia_8001016@gmail.com	8001016	8001016	4
47	oscar_8001017@gmail.com	8001017	8001017	4
48	paola_8001018@gmail.com	8001018	8001018	4
49	hugo_8001019@gmail.com	8001019	8001019	4
50	valeria_8001020@gmail.com	8001020	8001020	4
51	gustavo_8001021@gmail.com	8001021	8001021	4
52	jimena_8001022@gmail.com	8001022	8001022	4
53	alvaro_8001023@gmail.com	8001023	8001023	4
54	lorena_8001024@gmail.com	8001024	8001024	4
55	rodrigo_8001025@gmail.com	8001025	8001025	4
56	daniela_8001026@gmail.com	8001026	8001026	4
57	mauricio_8001027@gmail.com	8001027	8001027	4
58	patricia_9001001@gmail.com	9001001	9001001	2
59	marcelo_9001002@gmail.com	9001002	9001002	2
60	veronica_9001003@gmail.com	9001003	9001003	2
61	edwin_9001004@gmail.com	9001004	9001004	2
62	natalia_9001005@gmail.com	9001005	9001005	2
63	gustavo_9001006@gmail.com	9001006	9001006	2
64	andrea_9001007@gmail.com	9001007	9001007	2
65	javier_9001008@gmail.com	9001008	9001008	2
66	karina_9001009@gmail.com	9001009	9001009	2
67	ramiro_9001010@gmail.com	9001010	9001010	2
68	sandra_9001011@gmail.com	9001011	9001011	2
69	8710469@gmail.com	8710469	8710469	1
70	prueba@gmail.com	prueba	1111111	1
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.schema_migrations (version, inserted_at) FROM stdin;
20211116024918	2026-11-07 19:39:18
20211116045059	2026-11-07 19:39:18
20211116050929	2026-11-07 19:39:18
20211116051442	2026-11-07 19:39:18
20211116212300	2026-11-07 19:39:18
20211116213355	2026-11-07 19:39:18
20211116213934	2026-11-07 19:39:18
20211116214523	2026-11-07 19:39:18
20211122062447	2026-11-07 19:39:18
20211124070109	2026-11-07 19:39:18
20211202204204	2026-11-07 19:39:18
20211202204605	2026-11-07 19:39:18
20211210212804	2026-11-07 19:39:18
20211228014915	2026-11-07 19:39:18
20220107221237	2026-11-07 19:39:18
20220228202821	2026-11-07 19:39:18
20220312004840	2026-11-07 19:39:18
20220603231003	2026-11-07 19:39:18
20220603232444	2026-11-07 19:39:18
20220615214548	2026-11-07 19:39:18
20220712093339	2026-11-07 19:39:18
20220908172859	2026-11-07 19:39:18
20220916233421	2026-11-07 19:39:18
20230119133233	2026-11-07 19:39:18
20230128025114	2026-11-07 19:39:18
20230128025212	2026-11-07 19:39:18
20230227211149	2026-11-07 19:39:18
20230228184745	2026-11-07 19:39:18
20230308225145	2026-11-07 19:39:18
20230328144023	2026-11-07 19:39:18
20231018144023	2026-11-07 19:39:18
20231204144023	2026-11-07 19:39:18
20231204144024	2026-11-07 19:39:18
20231204144025	2026-11-07 19:39:18
20240108234812	2026-11-07 19:39:18
20240109165339	2026-11-07 19:39:18
20240227174441	2026-11-07 19:39:18
20240311171622	2026-11-07 19:39:18
20240321100241	2026-11-07 19:39:18
20240401105812	2026-11-07 19:39:18
20240418121054	2026-11-07 19:39:18
20240523004032	2026-11-07 19:39:18
20240618124746	2026-11-07 19:39:18
20240801235015	2026-11-07 19:39:18
20240805133720	2026-11-07 19:39:18
20240827160934	2026-11-07 19:39:18
20240919163303	2026-11-07 19:39:18
20240919163305	2026-11-07 19:39:18
20241019105805	2026-11-07 19:39:18
20241030150047	2026-11-07 19:39:18
20241108114728	2026-11-07 19:39:18
20241121104152	2026-11-07 19:39:18
20241130184212	2026-11-07 19:39:18
20241220035512	2026-11-07 19:39:18
20241220123912	2026-11-07 19:39:18
20241224161212	2026-11-07 19:39:18
20250107150512	2026-11-07 19:39:18
20250110162412	2026-11-07 19:39:18
20250123174212	2026-11-07 19:39:18
20250128220012	2026-11-07 19:39:18
20250506224012	2026-11-07 19:39:18
20250523164012	2026-11-07 19:39:18
20250714121412	2026-11-07 19:39:18
20250905041441	2026-11-07 19:39:18
20251103001201	2026-11-07 19:39:18
20251120212548	2026-11-07 19:39:18
20251120215549	2026-11-07 19:39:18
20260218120000	2026-11-07 19:39:18
20260326120000	2026-11-07 19:39:18
20260514120000	2026-11-07 19:39:18
20260527120000	2026-11-07 19:39:18
20260528120000	2026-11-07 19:39:18
20260603120000	2026-11-07 19:39:18
20260605120000	2026-11-07 19:39:18
20260606110000	2026-11-07 19:39:18
20260616120000	2026-11-07 19:39:18
20260624120000	2026-11-07 19:39:18
20260626120000	2026-11-07 19:39:18
20260706120000	2026-11-07 19:39:18
20260707120000	2026-11-07 19:39:18
20260709120000	2026-11-07 19:39:18
20260714120000	2026-11-07 19:39:18
20260827120000	2026-11-07 19:39:18
20260914120000	2026-11-07 19:39:18
20260916120000	2026-11-07 19:39:18
20260922120000	2026-11-07 19:39:18
20260925120000	2026-11-07 19:39:18
20260928120000	2026-11-07 19:39:18
20261002120000	2026-11-07 19:39:18
20261008120000	2026-11-07 19:39:18
20261009120000	2026-11-07 19:39:18
20261007120000	2026-11-11 16:49:09
20261022120000	2026-11-11 16:49:09
20261027120000	2026-11-11 16:49:09
20261029120000	2026-11-11 16:49:09
20261103130000	2026-11-11 16:49:09
20261111120000	2026-11-16 02:28:17
20261107120000	2026-12-03 18:40:16
\.


--
-- Data for Name: subscription; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.subscription (id, subscription_id, entity, filters, claims, created_at, action_filter, selected_columns) FROM stdin;
\.


--
-- Data for Name: bucket_lifecycle_states; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.bucket_lifecycle_states (bucket_id, generation, next_run_at, claim_id, claim_until, continuation, last_started_at, last_completed_at, last_success_at, last_result, failure_count, last_error, updated_at) FROM stdin;
\.


--
-- Data for Name: buckets; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets (id, name, owner, created_at, updated_at, public, avif_autodetection, file_size_limit, allowed_mime_types, owner_id, type, versioning_status, lifecycle_configuration, lifecycle_configuration_generation) FROM stdin;
\.


--
-- Data for Name: buckets_analytics; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets_analytics (name, type, format, created_at, updated_at, id, deleted_at) FROM stdin;
\.


--
-- Data for Name: buckets_vectors; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets_vectors (id, type, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: lifecycle_abandoned_artifacts; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.lifecycle_abandoned_artifacts (bucket_id, key, name, version, attempted_at) FROM stdin;
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.migrations (id, name, hash, executed_at) FROM stdin;
0	create-migrations-table	e18db593bcde2aca2a408c4d1100f6abba2195df	2026-11-07 19:39:18.320982
1	initialmigration	6ab16121fbaa08bbd11b712d05f358f9b555d777	2026-11-07 19:39:18.334066
2	storage-schema	cdc19a79b298ce37cc730487821a1a7b06b98105	2026-11-07 19:39:18.338058
3	pathtoken-column	2cb1b0004b817b29d5b0a971af16bafeede4b70d	2026-11-07 19:39:18.355409
4	add-migrations-rls	427c5b63fe1c5937495d9c635c263ee7a5905058	2026-11-07 19:39:18.372798
5	add-size-functions	79e081a1455b63666c1294a440f8ad4b1e6a7f84	2026-11-07 19:39:18.376362
6	change-column-name-in-get-size	ded78e2f1b5d7e616117897e6443a925965b30d2	2026-11-07 19:39:18.380191
7	add-rls-to-buckets	e7e7f86adbc51049f341dfe8d30256c1abca17aa	2026-11-07 19:39:18.385947
8	add-public-to-buckets	fd670db39ed65f9d08b01db09d6202503ca2bab3	2026-11-07 19:39:18.390132
9	fix-search-function	af597a1b590c70519b464a4ab3be54490712796b	2026-11-07 19:39:18.394072
10	search-files-search-function	b595f05e92f7e91211af1bbfe9c6a13bb3391e16	2026-11-07 19:39:18.398068
11	add-trigger-to-auto-update-updated_at-column	7425bdb14366d1739fa8a18c83100636d74dcaa2	2026-11-07 19:39:18.402175
12	add-automatic-avif-detection-flag	8e92e1266eb29518b6a4c5313ab8f29dd0d08df9	2026-11-07 19:39:18.406049
13	add-bucket-custom-limits	cce962054138135cd9a8c4bcd531598684b25e7d	2026-11-07 19:39:18.411648
14	use-bytes-for-max-size	941c41b346f9802b411f06f30e972ad4744dad27	2026-11-07 19:39:18.41622
15	add-can-insert-object-function	934146bc38ead475f4ef4b555c524ee5d66799e5	2026-11-07 19:39:18.441974
16	add-version	76debf38d3fd07dcfc747ca49096457d95b1221b	2026-11-07 19:39:18.446338
17	drop-owner-foreign-key	f1cbb288f1b7a4c1eb8c38504b80ae2a0153d101	2026-11-07 19:39:18.449643
18	add_owner_id_column_deprecate_owner	e7a511b379110b08e2f214be852c35414749fe66	2026-11-07 19:39:18.454385
19	alter-default-value-objects-id	02e5e22a78626187e00d173dc45f58fa66a4f043	2026-11-07 19:39:18.459029
20	list-objects-with-delimiter	cd694ae708e51ba82bf012bba00caf4f3b6393b7	2026-11-07 19:39:18.463251
21	s3-multipart-uploads	8c804d4a566c40cd1e4cc5b3725a664a9303657f	2026-11-07 19:39:18.46977
22	s3-multipart-uploads-big-ints	9737dc258d2397953c9953d9b86920b8be0cdb73	2026-11-07 19:39:18.483385
23	optimize-search-function	9d7e604cddc4b56a5422dc68c9313f4a1b6f132c	2026-11-07 19:39:18.491873
24	operation-function	8312e37c2bf9e76bbe841aa5fda889206d2bf8aa	2026-11-07 19:39:18.495072
25	custom-metadata	d974c6057c3db1c1f847afa0e291e6165693b990	2026-11-07 19:39:18.498892
26	objects-prefixes	215cabcb7f78121892a5a2037a09fedf9a1ae322	2026-11-07 19:39:18.502846
27	search-v2	859ba38092ac96eb3964d83bf53ccc0b141663a6	2026-11-07 19:39:18.505915
28	object-bucket-name-sorting	c73a2b5b5d4041e39705814fd3a1b95502d38ce4	2026-11-07 19:39:18.509048
29	create-prefixes	ad2c1207f76703d11a9f9007f821620017a66c21	2026-11-07 19:39:18.511959
30	update-object-levels	2be814ff05c8252fdfdc7cfb4b7f5c7e17f0bed6	2026-11-07 19:39:18.515089
31	objects-level-index	b40367c14c3440ec75f19bbce2d71e914ddd3da0	2026-11-07 19:39:18.51797
32	backward-compatible-index-on-objects	e0c37182b0f7aee3efd823298fb3c76f1042c0f7	2026-11-07 19:39:18.520709
33	backward-compatible-index-on-prefixes	b480e99ed951e0900f033ec4eb34b5bdcb4e3d49	2026-11-07 19:39:18.523405
34	optimize-search-function-v1	ca80a3dc7bfef894df17108785ce29a7fc8ee456	2026-11-07 19:39:18.526355
35	add-insert-trigger-prefixes	458fe0ffd07ec53f5e3ce9df51bfdf4861929ccc	2026-11-07 19:39:18.52909
36	optimise-existing-functions	6ae5fca6af5c55abe95369cd4f93985d1814ca8f	2026-11-07 19:39:18.532013
37	add-bucket-name-length-trigger	3944135b4e3e8b22d6d4cbb568fe3b0b51df15c1	2026-11-07 19:39:18.534852
38	iceberg-catalog-flag-on-buckets	02716b81ceec9705aed84aa1501657095b32e5c5	2026-11-07 19:39:18.538679
39	add-search-v2-sort-support	6706c5f2928846abee18461279799ad12b279b78	2026-11-07 19:39:18.54611
40	fix-prefix-race-conditions-optimized	7ad69982ae2d372b21f48fc4829ae9752c518f6b	2026-11-07 19:39:18.548799
41	add-object-level-update-trigger	07fcf1a22165849b7a029deed059ffcde08d1ae0	2026-11-07 19:39:18.551643
42	rollback-prefix-triggers	771479077764adc09e2ea2043eb627503c034cd4	2026-11-07 19:39:18.555454
43	fix-object-level	84b35d6caca9d937478ad8a797491f38b8c2979f	2026-11-07 19:39:18.559436
44	vector-bucket-type	99c20c0ffd52bb1ff1f32fb992f3b351e3ef8fb3	2026-11-07 19:39:18.562577
45	vector-buckets	049e27196d77a7cb76497a85afae669d8b230953	2026-11-07 19:39:18.566427
46	buckets-objects-grants	fedeb96d60fefd8e02ab3ded9fbde05632f84aed	2026-11-07 19:39:18.577501
47	iceberg-table-metadata	649df56855c24d8b36dd4cc1aeb8251aa9ad42c2	2026-11-07 19:39:18.581204
48	iceberg-catalog-ids	e0e8b460c609b9999ccd0df9ad14294613eed939	2026-11-07 19:39:18.584234
49	buckets-objects-grants-postgres	072b1195d0d5a2f888af6b2302a1938dd94b8b3d	2026-11-07 19:39:18.599504
50	search-v2-optimised	6323ac4f850aa14e7387eb32102869578b5bd478	2026-11-07 19:39:18.604865
51	index-backward-compatible-search	2ee395d433f76e38bcd3856debaf6e0e5b674011	2026-11-07 19:39:18.880975
52	drop-not-used-indexes-and-functions	5cc44c8696749ac11dd0dc37f2a3802075f3a171	2026-11-07 19:39:18.882799
53	drop-index-lower-name	d0cb18777d9e2a98ebe0bc5cc7a42e57ebe41854	2026-11-07 19:39:18.891037
54	drop-index-object-level	6289e048b1472da17c31a7eba1ded625a6457e67	2026-11-07 19:39:18.893379
55	prevent-direct-deletes	262a4798d5e0f2e7c8970232e03ce8be695d5819	2026-11-07 19:39:18.895026
56	fix-optimized-search-function	b823ed1e418101032fa01374edc9a436e54e3ed4	2026-11-07 19:39:18.898722
57	s3-multipart-uploads-metadata	f127886e00d1b374fadbc7c6b31e09336aad5287	2026-11-07 19:39:18.903374
58	operation-ergonomics	00ca5d483b3fe0d522133d9002ccc5df98365120	2026-11-07 19:39:18.906358
59	drop-unused-functions	38456f13e39691c2bbb4b5151d0d1cdbabd4a8c4	2026-11-07 19:39:18.909749
60	optimize-existing-functions-again	db35e1c91a9201e59f4fef8d972c2f277d68b157	2026-11-07 19:39:18.912988
61	mark-filename-immutable	fe0096517ae9d60aaec1d110172ba9036dc66bb7	2026-11-07 19:39:18.917854
62	object-versioning-core	c6567e688f8c4a76887e7c1b117b2d58f4feccba	2026-11-07 19:39:18.921282
63	fix-search-name-relative-to-prefix	c7485e417624f795ce8bb2da21927f48e088904d	2026-11-07 19:39:18.926413
64	fix-search-by-timestamp-sqli	0af424ecd388a39bb1645184b222185a12149675	2026-11-07 19:39:18.931429
65	objects-key-version-index	da319c4b89ba800ce795d1b699f3a70675138058	2026-11-07 19:39:18.941574
66	objects-current-version-index	191466c93aa2c46a00e36505577c5fcab8d7cb4b	2026-11-07 19:39:18.948442
67	objects-null-version-index	15bfe8c35b66642b6c78ba60060fa8793bd2207a	2026-11-07 19:39:18.95575
68	bucket-lifecycle-configuration	3c08f6f889922f399519722a932b51007c11bebc	2026-11-07 19:39:18.958586
69	validate-bucket-lifecycle-constraints	4febacaaaa0e61e2b783bef081fe03a287e65eb3	2026-11-07 19:39:18.972764
70	list-objects-with-versions	5c17c3777616cd8d7b18b82835525fa3205af57b	2026-11-07 19:39:18.976874
71	objects-delete-marker-index	6d14858e66c66f8d6accf8a2630aefd1527fddba	2026-11-07 19:39:18.999635
72	drop-bucketid-objname-index	302beb09e1b469d7d4db19566f2389d280b64aa3	2026-11-07 19:39:19.005871
73	revoke-grants-to-unused-operations	ba9244051be09f22f714fc0170a2539f8b5f0e68	2026-11-07 19:39:19.007622
74	unlock-object-versioning	dacb58ecb37678de855505b3e1c5aec0d5df7894	2026-11-07 19:39:19.012866
75	enforce-bucket-lifecycle-update-role	8454a556116c985db857d3b99de94a31a68ad273	2026-11-07 19:39:19.02113
76	noncurrent-lifecycle	052cbe11956fd14b85861fc19537c0303b73010e	2026-11-07 19:39:19.025663
77	noncurrent-lifecycle-archived-order-index	d68b03438a987aa1324a0fca68f7078cb2ffb849	2026-11-07 19:39:19.098915
78	noncurrent-lifecycle-archived-due-index	c82ba0e577ec5c3496b1077ff385ce4645497698	2026-11-07 19:39:19.106631
79	lifecycle-writer-coordination	3b38458424d2099e6b2e3cb4233590060f527fe1	2026-11-07 19:39:19.108261
80	revoke-extra-lifecycle-postgres-grants	18cfbf5c5b356469e1e95f3aa1b59ba111d82a06	2026-11-16 02:28:18.326762
81	s3-multipart-uploads-parts-index	ffc7c8ec576435de8231e5d2f5b3f76679fde502	2026-11-26 14:41:12.416257
\.


--
-- Data for Name: objects; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.objects (id, bucket_id, name, owner, created_at, updated_at, last_accessed_at, metadata, version, owner_id, user_metadata, archived_at, is_delete_marker, is_versioned) FROM stdin;
\.


--
-- Data for Name: s3_multipart_uploads; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.s3_multipart_uploads (id, in_progress_size, upload_signature, bucket_id, key, version, owner_id, created_at, user_metadata, metadata) FROM stdin;
\.


--
-- Data for Name: s3_multipart_uploads_parts; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.s3_multipart_uploads_parts (id, upload_id, size, part_number, bucket_id, key, etag, owner_id, version, created_at) FROM stdin;
\.


--
-- Data for Name: vector_indexes; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.vector_indexes (id, name, bucket_id, data_type, dimension, distance_metric, metadata_configuration, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: secrets; Type: TABLE DATA; Schema: vault; Owner: -
--

COPY vault.secrets (id, name, description, secret, key_id, nonce, created_at, updated_at) FROM stdin;
\.


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: -
--

SELECT pg_catalog.setval('auth.refresh_tokens_id_seq', 1, false);


--
-- Name: administrativo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.administrativo_id_seq', 2, true);


--
-- Name: asignacion_docente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.asignacion_docente_id_seq', 33, true);


--
-- Name: asistencia_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.asistencia_id_seq', 1260, true);


--
-- Name: auditoria_matricula_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.auditoria_matricula_id_seq', 20, true);


--
-- Name: auditoria_nota_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.auditoria_nota_id_seq', 990, true);


--
-- Name: auditoria_pago_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.auditoria_pago_id_seq', 220, true);


--
-- Name: curso_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.curso_id_seq', 72, true);


--
-- Name: estudiante_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.estudiante_id_seq', 30, true);


--
-- Name: horario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.horario_id_seq', 60, true);


--
-- Name: materia_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.materia_id_seq', 11, true);


--
-- Name: matricula_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.matricula_id_seq', 30, true);


--
-- Name: nota_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.nota_id_seq', 990, true);


--
-- Name: pago_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pago_id_seq', 220, true);


--
-- Name: profesor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.profesor_id_seq', 11, true);


--
-- Name: rol_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rol_id_seq', 4, true);


--
-- Name: tutor_estudiante_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tutor_estudiante_id_seq', 30, true);


--
-- Name: tutor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tutor_id_seq', 27, true);


--
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_seq', 70, true);


--
-- Name: subscription_id_seq; Type: SEQUENCE SET; Schema: realtime; Owner: -
--

SELECT pg_catalog.setval('realtime.subscription_id_seq', 1, false);


--
-- Name: mfa_amr_claims amr_id_pk; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT amr_id_pk PRIMARY KEY (id);


--
-- Name: audit_log_entries audit_log_entries_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.audit_log_entries
    ADD CONSTRAINT audit_log_entries_pkey PRIMARY KEY (id);


--
-- Name: custom_oauth_providers custom_oauth_providers_identifier_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_identifier_key UNIQUE (identifier);


--
-- Name: custom_oauth_providers custom_oauth_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_pkey PRIMARY KEY (id);


--
-- Name: flow_state flow_state_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.flow_state
    ADD CONSTRAINT flow_state_pkey PRIMARY KEY (id);


--
-- Name: identities identities_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_pkey PRIMARY KEY (id);


--
-- Name: identities identities_provider_id_provider_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_provider_id_provider_unique UNIQUE (provider_id, provider);


--
-- Name: instances instances_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.instances
    ADD CONSTRAINT instances_pkey PRIMARY KEY (id);


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_authentication_method_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_authentication_method_pkey UNIQUE (session_id, authentication_method);


--
-- Name: mfa_challenges mfa_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_pkey PRIMARY KEY (id);


--
-- Name: mfa_factors mfa_factors_last_challenged_at_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_last_challenged_at_key UNIQUE (last_challenged_at);


--
-- Name: mfa_factors mfa_factors_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_pkey PRIMARY KEY (id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_mfa_factor_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_mfa_factor_id_key UNIQUE (mfa_factor_id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_pkey PRIMARY KEY (id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_user_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_user_id_key UNIQUE (user_id);


--
-- Name: mfa_recovery_codes mfa_recovery_codes_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_pkey PRIMARY KEY (id);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_code_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_code_key UNIQUE (authorization_code);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_id_key UNIQUE (authorization_id);


--
-- Name: oauth_authorizations oauth_authorizations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_pkey PRIMARY KEY (id);


--
-- Name: oauth_client_states oauth_client_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_client_states
    ADD CONSTRAINT oauth_client_states_pkey PRIMARY KEY (id);


--
-- Name: oauth_clients oauth_clients_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_clients
    ADD CONSTRAINT oauth_clients_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_user_client_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_client_unique UNIQUE (user_id, client_id);


--
-- Name: one_time_tokens one_time_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_unique UNIQUE (token);


--
-- Name: saml_providers saml_providers_entity_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_entity_id_key UNIQUE (entity_id);


--
-- Name: saml_providers saml_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_pkey PRIMARY KEY (id);


--
-- Name: saml_relay_states saml_relay_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: scim_tokens scim_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_tokens
    ADD CONSTRAINT scim_tokens_pkey PRIMARY KEY (id);


--
-- Name: scim_users scim_users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: sso_domains sso_domains_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_pkey PRIMARY KEY (id);


--
-- Name: sso_providers sso_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_providers
    ADD CONSTRAINT sso_providers_pkey PRIMARY KEY (id);


--
-- Name: users users_phone_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_phone_key UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: webauthn_challenges webauthn_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_challenges
    ADD CONSTRAINT webauthn_challenges_pkey PRIMARY KEY (id);


--
-- Name: webauthn_credentials webauthn_credentials_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_pkey PRIMARY KEY (id);


--
-- Name: administrativo administrativo_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.administrativo
    ADD CONSTRAINT administrativo_pkey PRIMARY KEY (id);


--
-- Name: asignacion_docente asignacion_docente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignacion_docente
    ADD CONSTRAINT asignacion_docente_pkey PRIMARY KEY (id);


--
-- Name: asistencia asistencia_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asistencia
    ADD CONSTRAINT asistencia_pkey PRIMARY KEY (id);


--
-- Name: auditoria_matricula auditoria_matricula_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_matricula
    ADD CONSTRAINT auditoria_matricula_pkey PRIMARY KEY (id);


--
-- Name: auditoria_nota auditoria_nota_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_nota
    ADD CONSTRAINT auditoria_nota_pkey PRIMARY KEY (id);


--
-- Name: auditoria_pago auditoria_pago_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_pago
    ADD CONSTRAINT auditoria_pago_pkey PRIMARY KEY (id);


--
-- Name: curso curso_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curso
    ADD CONSTRAINT curso_pkey PRIMARY KEY (id);


--
-- Name: estudiante estudiante_codigo_rude_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_codigo_rude_key UNIQUE (codigo_rude);


--
-- Name: estudiante estudiante_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_pkey PRIMARY KEY (id);


--
-- Name: horario horario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.horario
    ADD CONSTRAINT horario_pkey PRIMARY KEY (id);


--
-- Name: materia materia_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materia
    ADD CONSTRAINT materia_pkey PRIMARY KEY (id);


--
-- Name: matricula matricula_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matricula
    ADD CONSTRAINT matricula_pkey PRIMARY KEY (id);


--
-- Name: nota nota_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nota
    ADD CONSTRAINT nota_pkey PRIMARY KEY (id);


--
-- Name: pago pago_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pago
    ADD CONSTRAINT pago_pkey PRIMARY KEY (id);


--
-- Name: persona persona_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.persona
    ADD CONSTRAINT persona_pkey PRIMARY KEY (ci);


--
-- Name: profesor profesor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profesor
    ADD CONSTRAINT profesor_pkey PRIMARY KEY (id);


--
-- Name: rol rol_nombre_rol_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_nombre_rol_key UNIQUE (nombre_rol);


--
-- Name: rol rol_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_pkey PRIMARY KEY (id);


--
-- Name: tutor_estudiante tutor_estudiante_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutor_estudiante
    ADD CONSTRAINT tutor_estudiante_pkey PRIMARY KEY (id);


--
-- Name: tutor tutor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutor
    ADD CONSTRAINT tutor_pkey PRIMARY KEY (id);


--
-- Name: usuario usuario_correo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_correo_key UNIQUE (correo);


--
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id);


--
-- Name: messages messages_payload_exclusive; Type: CHECK CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages
    ADD CONSTRAINT messages_payload_exclusive CHECK (((payload IS NULL) OR (binary_payload IS NULL))) NOT VALID;


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: subscription pk_subscription; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.subscription
    ADD CONSTRAINT pk_subscription PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: bucket_lifecycle_states bucket_lifecycle_states_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.bucket_lifecycle_states
    ADD CONSTRAINT bucket_lifecycle_states_pkey PRIMARY KEY (bucket_id);


--
-- Name: buckets_analytics buckets_analytics_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_analytics
    ADD CONSTRAINT buckets_analytics_pkey PRIMARY KEY (id);


--
-- Name: buckets buckets_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets
    ADD CONSTRAINT buckets_pkey PRIMARY KEY (id);


--
-- Name: buckets_vectors buckets_vectors_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_vectors
    ADD CONSTRAINT buckets_vectors_pkey PRIMARY KEY (id);


--
-- Name: lifecycle_abandoned_artifacts lifecycle_abandoned_artifacts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.lifecycle_abandoned_artifacts
    ADD CONSTRAINT lifecycle_abandoned_artifacts_pkey PRIMARY KEY (bucket_id, key);


--
-- Name: migrations migrations_name_key; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_name_key UNIQUE (name);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: objects objects_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT objects_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_pkey PRIMARY KEY (id);


--
-- Name: vector_indexes vector_indexes_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_pkey PRIMARY KEY (id);


--
-- Name: audit_logs_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX audit_logs_instance_id_idx ON auth.audit_log_entries USING btree (instance_id);


--
-- Name: confirmation_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX confirmation_token_idx ON auth.users USING btree (confirmation_token) WHERE ((confirmation_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: custom_oauth_providers_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_created_at_idx ON auth.custom_oauth_providers USING btree (created_at);


--
-- Name: custom_oauth_providers_enabled_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_enabled_idx ON auth.custom_oauth_providers USING btree (enabled);


--
-- Name: custom_oauth_providers_identifier_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_identifier_idx ON auth.custom_oauth_providers USING btree (identifier);


--
-- Name: custom_oauth_providers_provider_type_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_provider_type_idx ON auth.custom_oauth_providers USING btree (provider_type);


--
-- Name: email_change_token_current_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_current_idx ON auth.users USING btree (email_change_token_current) WHERE ((email_change_token_current)::text !~ '^[0-9 ]*$'::text);


--
-- Name: email_change_token_new_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_new_idx ON auth.users USING btree (email_change_token_new) WHERE ((email_change_token_new)::text !~ '^[0-9 ]*$'::text);


--
-- Name: factor_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX factor_id_created_at_idx ON auth.mfa_factors USING btree (user_id, created_at);


--
-- Name: flow_state_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX flow_state_created_at_idx ON auth.flow_state USING btree (created_at DESC);


--
-- Name: identities_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_email_idx ON auth.identities USING btree (email text_pattern_ops);


--
-- Name: INDEX identities_email_idx; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.identities_email_idx IS 'Auth: Ensures indexed queries on the email column';


--
-- Name: identities_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_user_id_idx ON auth.identities USING btree (user_id);


--
-- Name: idx_auth_code; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_auth_code ON auth.flow_state USING btree (auth_code);


--
-- Name: idx_oauth_client_states_created_at; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_oauth_client_states_created_at ON auth.oauth_client_states USING btree (created_at);


--
-- Name: idx_user_id_auth_method; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_user_id_auth_method ON auth.flow_state USING btree (user_id, authentication_method);


--
-- Name: idx_users_created_at_desc; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_created_at_desc ON auth.users USING btree (created_at DESC);


--
-- Name: idx_users_email; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_email ON auth.users USING btree (email);


--
-- Name: idx_users_last_sign_in_at_desc; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_last_sign_in_at_desc ON auth.users USING btree (last_sign_in_at DESC);


--
-- Name: idx_users_name; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_name ON auth.users USING btree (((raw_user_meta_data ->> 'name'::text))) WHERE ((raw_user_meta_data ->> 'name'::text) IS NOT NULL);


--
-- Name: mfa_challenge_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_challenge_created_at_idx ON auth.mfa_challenges USING btree (created_at DESC);


--
-- Name: mfa_factors_user_friendly_name_unique; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX mfa_factors_user_friendly_name_unique ON auth.mfa_factors USING btree (friendly_name, user_id) WHERE (TRIM(BOTH FROM friendly_name) <> ''::text);


--
-- Name: mfa_factors_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_factors_user_id_idx ON auth.mfa_factors USING btree (user_id);


--
-- Name: mfa_recovery_codes_set_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_recovery_codes_set_id_idx ON auth.mfa_recovery_codes USING btree (mfa_recovery_code_set_id);


--
-- Name: oauth_auth_pending_exp_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_auth_pending_exp_idx ON auth.oauth_authorizations USING btree (expires_at) WHERE (status = 'pending'::auth.oauth_authorization_status);


--
-- Name: oauth_clients_deleted_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_clients_deleted_at_idx ON auth.oauth_clients USING btree (deleted_at);


--
-- Name: oauth_consents_active_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_client_idx ON auth.oauth_consents USING btree (client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_active_user_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_user_client_idx ON auth.oauth_consents USING btree (user_id, client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_user_order_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_user_order_idx ON auth.oauth_consents USING btree (user_id, granted_at DESC);


--
-- Name: one_time_tokens_link_token_hash_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_link_token_hash_hash_idx ON auth.one_time_tokens USING hash (link_token_hash);


--
-- Name: one_time_tokens_relates_to_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_relates_to_hash_idx ON auth.one_time_tokens USING hash (relates_to);


--
-- Name: one_time_tokens_token_hash_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_token_hash_hash_idx ON auth.one_time_tokens USING hash (token_hash);


--
-- Name: one_time_tokens_user_id_token_type_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX one_time_tokens_user_id_token_type_key ON auth.one_time_tokens USING btree (user_id, token_type);


--
-- Name: reauthentication_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX reauthentication_token_idx ON auth.users USING btree (reauthentication_token) WHERE ((reauthentication_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: recovery_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX recovery_token_idx ON auth.users USING btree (recovery_token) WHERE ((recovery_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: refresh_tokens_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_idx ON auth.refresh_tokens USING btree (instance_id);


--
-- Name: refresh_tokens_instance_id_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_user_id_idx ON auth.refresh_tokens USING btree (instance_id, user_id);


--
-- Name: refresh_tokens_parent_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_parent_idx ON auth.refresh_tokens USING btree (parent);


--
-- Name: refresh_tokens_session_id_revoked_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_session_id_revoked_idx ON auth.refresh_tokens USING btree (session_id, revoked);


--
-- Name: refresh_tokens_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_updated_at_idx ON auth.refresh_tokens USING btree (updated_at DESC);


--
-- Name: saml_providers_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_providers_sso_provider_id_idx ON auth.saml_providers USING btree (sso_provider_id);


--
-- Name: saml_relay_states_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_created_at_idx ON auth.saml_relay_states USING btree (created_at DESC);


--
-- Name: saml_relay_states_for_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_for_email_idx ON auth.saml_relay_states USING btree (for_email);


--
-- Name: saml_relay_states_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_sso_provider_id_idx ON auth.saml_relay_states USING btree (sso_provider_id);


--
-- Name: scim_tokens_expires_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_expires_at_idx ON auth.scim_tokens USING btree (expires_at);


--
-- Name: scim_tokens_revoked_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_revoked_at_idx ON auth.scim_tokens USING btree (revoked_at);


--
-- Name: scim_tokens_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_sso_provider_id_idx ON auth.scim_tokens USING btree (sso_provider_id);


--
-- Name: scim_tokens_token_hash_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_tokens_token_hash_key ON auth.scim_tokens USING btree (token_hash);


--
-- Name: scim_users_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_created_at_idx ON auth.scim_users USING btree (sso_provider_id, created_at, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_deleted_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_deleted_at_idx ON auth.scim_users USING btree (deleted_at);


--
-- Name: scim_users_external_id_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_users_external_id_key ON auth.scim_users USING btree (sso_provider_id, external_id) WHERE ((external_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: scim_users_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_id_idx ON auth.scim_users USING btree (sso_provider_id, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_sso_provider_id_idx ON auth.scim_users USING btree (sso_provider_id);


--
-- Name: scim_users_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_updated_at_idx ON auth.scim_users USING btree (sso_provider_id, updated_at, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_user_id_idx ON auth.scim_users USING btree (user_id);


--
-- Name: scim_users_user_name_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_user_name_idx ON auth.scim_users USING btree (sso_provider_id, user_name COLLATE "C", id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_user_name_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_users_user_name_key ON auth.scim_users USING btree (sso_provider_id, user_name) WHERE (deleted_at IS NULL);


--
-- Name: sessions_not_after_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_not_after_idx ON auth.sessions USING btree (not_after DESC);


--
-- Name: sessions_oauth_client_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_oauth_client_id_idx ON auth.sessions USING btree (oauth_client_id);


--
-- Name: sessions_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_user_id_idx ON auth.sessions USING btree (user_id);


--
-- Name: sso_domains_domain_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_domains_domain_idx ON auth.sso_domains USING btree (lower(domain));


--
-- Name: sso_domains_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_domains_sso_provider_id_idx ON auth.sso_domains USING btree (sso_provider_id);


--
-- Name: sso_providers_resource_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_providers_resource_id_idx ON auth.sso_providers USING btree (lower(resource_id));


--
-- Name: sso_providers_resource_id_pattern_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_providers_resource_id_pattern_idx ON auth.sso_providers USING btree (resource_id text_pattern_ops);


--
-- Name: unique_phone_factor_per_user; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX unique_phone_factor_per_user ON auth.mfa_factors USING btree (user_id, phone);


--
-- Name: user_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX user_id_created_at_idx ON auth.sessions USING btree (user_id, created_at);


--
-- Name: users_email_partial_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX users_email_partial_key ON auth.users USING btree (email) WHERE (is_sso_user = false);


--
-- Name: INDEX users_email_partial_key; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.users_email_partial_key IS 'Auth: A partial unique index that applies only when is_sso_user is false';


--
-- Name: users_instance_id_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_email_idx ON auth.users USING btree (instance_id, lower((email)::text));


--
-- Name: users_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_idx ON auth.users USING btree (instance_id);


--
-- Name: users_is_anonymous_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_is_anonymous_idx ON auth.users USING btree (is_anonymous);


--
-- Name: webauthn_challenges_expires_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_challenges_expires_at_idx ON auth.webauthn_challenges USING btree (expires_at);


--
-- Name: webauthn_challenges_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_challenges_user_id_idx ON auth.webauthn_challenges USING btree (user_id);


--
-- Name: webauthn_credentials_credential_id_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX webauthn_credentials_credential_id_key ON auth.webauthn_credentials USING btree (credential_id);


--
-- Name: webauthn_credentials_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_credentials_user_id_idx ON auth.webauthn_credentials USING btree (user_id);


--
-- Name: idx_asistencia_matricula_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asistencia_matricula_fecha ON public.asistencia USING btree (id_matricula, fecha);


--
-- Name: idx_nota_matricula_asignacion_trimestre; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_nota_matricula_asignacion_trimestre ON public.nota USING btree (id_matricula, id_asignacion_docente, trimestre);


--
-- Name: ix_realtime_subscription_entity; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX ix_realtime_subscription_entity ON realtime.subscription USING btree (entity);


--
-- Name: messages_replay_index; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX messages_replay_index ON ONLY realtime.messages USING btree (topic, inserted_at DESC, COALESCE(expires_at, 'infinity'::timestamp without time zone)) WHERE ((extension = 'broadcast'::text) AND (private = true));


--
-- Name: subscription_subscription_id_entity_filters_hash_key; Type: INDEX; Schema: realtime; Owner: -
--

CREATE UNIQUE INDEX subscription_subscription_id_entity_filters_hash_key ON realtime.subscription USING btree (subscription_id, entity, realtime.filters_hash(filters), action_filter, COALESCE(selected_columns, '{}'::text[]));


--
-- Name: bname; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX bname ON storage.buckets USING btree (name);


--
-- Name: bucket_lifecycle_states_due_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX bucket_lifecycle_states_due_idx ON storage.bucket_lifecycle_states USING btree (next_run_at, bucket_id) WHERE (next_run_at IS NOT NULL);


--
-- Name: buckets_analytics_unique_name_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX buckets_analytics_unique_name_idx ON storage.buckets_analytics USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: idx_multipart_uploads_list; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_multipart_uploads_list ON storage.s3_multipart_uploads USING btree (bucket_id, key, created_at);


--
-- Name: idx_multipart_uploads_parts_upload_part; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_multipart_uploads_parts_upload_part ON storage.s3_multipart_uploads_parts USING btree (upload_id, part_number);


--
-- Name: idx_objects_bucket_id_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name ON storage.objects USING btree (bucket_id, name COLLATE "C");


--
-- Name: idx_objects_bucket_id_name_lower; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name_lower ON storage.objects USING btree (bucket_id, lower(name) COLLATE "C");


--
-- Name: idx_objects_current_version; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_objects_current_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (archived_at IS NULL);


--
-- Name: idx_objects_delete_markers; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_delete_markers ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE is_delete_marker;


--
-- Name: idx_objects_null_version; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_objects_null_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (NOT is_versioned);


--
-- Name: lifecycle_abandoned_artifacts_attempted_at_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX lifecycle_abandoned_artifacts_attempted_at_idx ON storage.lifecycle_abandoned_artifacts USING btree (attempted_at);


--
-- Name: name_prefix_search; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX name_prefix_search ON storage.objects USING btree (name text_pattern_ops);


--
-- Name: objects_archived_due_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX objects_archived_due_idx ON storage.objects USING btree (bucket_id, archived_at, name COLLATE "C") INCLUDE (id, version, is_delete_marker) WHERE (archived_at IS NOT NULL);


--
-- Name: objects_archived_order_uq; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_archived_order_uq ON storage.objects USING btree (bucket_id, name COLLATE "C", archived_at) WHERE (archived_at IS NOT NULL);


--
-- Name: objects_bucket_id_name_version_key; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_bucket_id_name_version_key ON storage.objects USING btree (bucket_id, name COLLATE "C", version) NULLS NOT DISTINCT;


--
-- Name: vector_indexes_name_bucket_id_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX vector_indexes_name_bucket_id_idx ON storage.vector_indexes USING btree (name, bucket_id);


--
-- Name: matricula trg_auditar_matricula; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_auditar_matricula AFTER UPDATE ON public.matricula FOR EACH ROW EXECUTE FUNCTION public.fn_auditar_matricula();


--
-- Name: nota trg_auditar_nota; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_auditar_nota AFTER INSERT OR DELETE OR UPDATE ON public.nota FOR EACH ROW EXECUTE FUNCTION public.fn_auditar_nota();


--
-- Name: pago trg_auditar_pago; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_auditar_pago AFTER INSERT OR DELETE ON public.pago FOR EACH ROW EXECUTE FUNCTION public.fn_auditar_pago();


--
-- Name: subscription tr_check_filters; Type: TRIGGER; Schema: realtime; Owner: -
--

CREATE TRIGGER tr_check_filters BEFORE INSERT OR UPDATE ON realtime.subscription FOR EACH ROW EXECUTE FUNCTION realtime.subscription_check_filters();


--
-- Name: buckets enforce_bucket_name_length_trigger; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER enforce_bucket_name_length_trigger BEFORE INSERT OR UPDATE OF name ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_name_length();


--
-- Name: buckets enforce_versioning_status_transition; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER enforce_versioning_status_transition BEFORE UPDATE OF versioning_status ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_versioning_status_transition();


--
-- Name: buckets protect_active_lifecycle_states; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_active_lifecycle_states BEFORE DELETE ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_active_lifecycle_states();


--
-- Name: buckets protect_bucket_control_insert; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_insert BEFORE INSERT ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns('service_role');


--
-- Name: buckets protect_bucket_control_update; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_update BEFORE UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns();


--
-- Name: buckets protect_bucket_control_update_role; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_update_role AFTER UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_lifecycle_service_role('service_role');


--
-- Name: buckets protect_buckets_delete; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_buckets_delete BEFORE DELETE ON storage.buckets FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();


--
-- Name: objects protect_objects_delete; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_objects_delete BEFORE DELETE ON storage.objects FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();


--
-- Name: objects update_objects_updated_at; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER update_objects_updated_at BEFORE UPDATE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.update_updated_at_column();


--
-- Name: buckets wake_lifecycle_on_policy_write; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER wake_lifecycle_on_policy_write AFTER INSERT OR UPDATE OF lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.wake_lifecycle_state();


--
-- Name: buckets wake_lifecycle_on_versioning_enable; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER wake_lifecycle_on_versioning_enable AFTER UPDATE OF versioning_status ON storage.buckets FOR EACH ROW WHEN ((new.lifecycle_configuration IS NOT NULL)) EXECUTE FUNCTION storage.wake_lifecycle_state();


--
-- Name: identities identities_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: mfa_challenges mfa_challenges_auth_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_auth_factor_id_fkey FOREIGN KEY (factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_factors mfa_factors_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_mfa_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_mfa_factor_id_fkey FOREIGN KEY (mfa_factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_codes mfa_recovery_codes_mfa_recovery_code_set_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_mfa_recovery_code_set_id_fkey FOREIGN KEY (mfa_recovery_code_set_id) REFERENCES auth.mfa_recovery_code_sets(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: one_time_tokens one_time_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: refresh_tokens refresh_tokens_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: saml_providers saml_providers_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_flow_state_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_flow_state_id_fkey FOREIGN KEY (flow_state_id) REFERENCES auth.flow_state(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_tokens scim_tokens_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_tokens
    ADD CONSTRAINT scim_tokens_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_users scim_users_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_users scim_users_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: sessions sessions_oauth_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_oauth_client_id_fkey FOREIGN KEY (oauth_client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: sessions sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: sso_domains sso_domains_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: webauthn_challenges webauthn_challenges_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_challenges
    ADD CONSTRAINT webauthn_challenges_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: webauthn_credentials webauthn_credentials_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: administrativo administrativo_ci_persona_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.administrativo
    ADD CONSTRAINT administrativo_ci_persona_fkey FOREIGN KEY (ci_persona) REFERENCES public.persona(ci) ON DELETE CASCADE;


--
-- Name: asignacion_docente asignacion_docente_id_curso_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignacion_docente
    ADD CONSTRAINT asignacion_docente_id_curso_fkey FOREIGN KEY (id_curso) REFERENCES public.curso(id);


--
-- Name: asignacion_docente asignacion_docente_id_materia_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignacion_docente
    ADD CONSTRAINT asignacion_docente_id_materia_fkey FOREIGN KEY (id_materia) REFERENCES public.materia(id);


--
-- Name: asignacion_docente asignacion_docente_id_profesor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignacion_docente
    ADD CONSTRAINT asignacion_docente_id_profesor_fkey FOREIGN KEY (id_profesor) REFERENCES public.profesor(id);


--
-- Name: asistencia asistencia_id_matricula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asistencia
    ADD CONSTRAINT asistencia_id_matricula_fkey FOREIGN KEY (id_matricula) REFERENCES public.matricula(id);


--
-- Name: estudiante estudiante_ci_persona_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_ci_persona_fkey FOREIGN KEY (ci_persona) REFERENCES public.persona(ci) ON DELETE CASCADE;


--
-- Name: horario horario_id_asignacion_docente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.horario
    ADD CONSTRAINT horario_id_asignacion_docente_fkey FOREIGN KEY (id_asignacion_docente) REFERENCES public.asignacion_docente(id);


--
-- Name: horario horario_id_curso_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.horario
    ADD CONSTRAINT horario_id_curso_fkey FOREIGN KEY (id_curso) REFERENCES public.curso(id);


--
-- Name: matricula matricula_id_curso_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matricula
    ADD CONSTRAINT matricula_id_curso_fkey FOREIGN KEY (id_curso) REFERENCES public.curso(id);


--
-- Name: matricula matricula_id_estudiante_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.matricula
    ADD CONSTRAINT matricula_id_estudiante_fkey FOREIGN KEY (id_estudiante) REFERENCES public.estudiante(id);


--
-- Name: nota nota_id_asignacion_docente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nota
    ADD CONSTRAINT nota_id_asignacion_docente_fkey FOREIGN KEY (id_asignacion_docente) REFERENCES public.asignacion_docente(id);


--
-- Name: nota nota_id_matricula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nota
    ADD CONSTRAINT nota_id_matricula_fkey FOREIGN KEY (id_matricula) REFERENCES public.matricula(id);


--
-- Name: pago pago_id_matricula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pago
    ADD CONSTRAINT pago_id_matricula_fkey FOREIGN KEY (id_matricula) REFERENCES public.matricula(id);


--
-- Name: profesor profesor_ci_persona_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profesor
    ADD CONSTRAINT profesor_ci_persona_fkey FOREIGN KEY (ci_persona) REFERENCES public.persona(ci) ON DELETE CASCADE;


--
-- Name: tutor tutor_ci_persona_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutor
    ADD CONSTRAINT tutor_ci_persona_fkey FOREIGN KEY (ci_persona) REFERENCES public.persona(ci) ON DELETE CASCADE;


--
-- Name: tutor_estudiante tutor_estudiante_id_estudiante_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutor_estudiante
    ADD CONSTRAINT tutor_estudiante_id_estudiante_fkey FOREIGN KEY (id_estudiante) REFERENCES public.estudiante(id) ON DELETE CASCADE;


--
-- Name: tutor_estudiante tutor_estudiante_id_tutor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutor_estudiante
    ADD CONSTRAINT tutor_estudiante_id_tutor_fkey FOREIGN KEY (id_tutor) REFERENCES public.tutor(id) ON DELETE CASCADE;


--
-- Name: usuario usuario_ci_persona_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_ci_persona_fkey FOREIGN KEY (ci_persona) REFERENCES public.persona(ci) ON DELETE CASCADE;


--
-- Name: usuario usuario_id_rol_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_id_rol_fkey FOREIGN KEY (id_rol) REFERENCES public.rol(id);


--
-- Name: bucket_lifecycle_states bucket_lifecycle_states_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.bucket_lifecycle_states
    ADD CONSTRAINT bucket_lifecycle_states_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id) ON DELETE CASCADE;


--
-- Name: objects objects_bucketId_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT "objects_bucketId_fkey" FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_upload_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_upload_id_fkey FOREIGN KEY (upload_id) REFERENCES storage.s3_multipart_uploads(id) ON DELETE CASCADE;


--
-- Name: vector_indexes vector_indexes_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets_vectors(id);


--
-- Name: audit_log_entries; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.audit_log_entries ENABLE ROW LEVEL SECURITY;

--
-- Name: flow_state; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.flow_state ENABLE ROW LEVEL SECURITY;

--
-- Name: identities; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.identities ENABLE ROW LEVEL SECURITY;

--
-- Name: instances; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.instances ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_amr_claims; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_amr_claims ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_challenges; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_challenges ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_factors; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_factors ENABLE ROW LEVEL SECURITY;

--
-- Name: one_time_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.one_time_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: refresh_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.refresh_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_relay_states; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_relay_states ENABLE ROW LEVEL SECURITY;

--
-- Name: schema_migrations; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.schema_migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: sessions; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sessions ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_domains; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_domains ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: users; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.users ENABLE ROW LEVEL SECURITY;

--
-- Name: messages; Type: ROW SECURITY; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages ENABLE ROW LEVEL SECURITY;

--
-- Name: bucket_lifecycle_states; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.bucket_lifecycle_states ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_analytics; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_analytics ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_vectors; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_vectors ENABLE ROW LEVEL SECURITY;

--
-- Name: lifecycle_abandoned_artifacts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.lifecycle_abandoned_artifacts ENABLE ROW LEVEL SECURITY;

--
-- Name: migrations; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: objects; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads_parts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads_parts ENABLE ROW LEVEL SECURITY;

--
-- Name: vector_indexes; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.vector_indexes ENABLE ROW LEVEL SECURITY;

--
-- Name: supabase_realtime; Type: PUBLICATION; Schema: -; Owner: -
--

CREATE PUBLICATION supabase_realtime WITH (publish = 'insert, update, delete, truncate');


--
-- Name: ensure_rls; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER ensure_rls ON ddl_command_end
         WHEN TAG IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
   EXECUTE FUNCTION public.rls_auto_enable();


--
-- Name: issue_graphql_placeholder; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_graphql_placeholder ON sql_drop
         WHEN TAG IN ('DROP EXTENSION')
   EXECUTE FUNCTION extensions.set_graphql_placeholder();


--
-- Name: issue_pg_cron_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_cron_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_cron_access();


--
-- Name: issue_pg_graphql_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_graphql_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_graphql_access();


--
-- Name: issue_pg_net_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_net_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_net_access();


--
-- Name: pgrst_ddl_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_ddl_watch ON ddl_command_end
   EXECUTE FUNCTION extensions.pgrst_ddl_watch();


--
-- Name: pgrst_drop_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_drop_watch ON sql_drop
   EXECUTE FUNCTION extensions.pgrst_drop_watch();


--
-- PostgreSQL database dump complete
--

\unrestrict 2PMN4V8HIobR5eaHHryRdlHKytqkiiByS7ZSEEPbFVMkAaaemsuATI7dS0c8wvp

