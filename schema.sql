--
-- PostgreSQL database dump
--

-- Dumped from database version 12.22
-- Dumped by pg_dump version 14.18 (Ubuntu 14.18-1.pgdg24.04+1)

-- Started on 2025-08-04 16:30:44 PDT

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 10 (class 2615 OID 2200)
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- TOC entry 11501 (class 0 OID 0)
-- Dependencies: 10
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- TOC entry 1804 (class 1255 OID 5709938)
-- Name: awsdms_intercept_ddl(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.awsdms_intercept_ddl() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $$
  declare _qry text;
BEGIN
  if (tg_tag='CREATE TABLE' or tg_tag='ALTER TABLE' or tg_tag='DROP TABLE') then
	    SELECT current_query() into _qry;
	    insert into public.awsdms_ddl_audit
	    values
	    (
	    default,current_timestamp,current_user,cast(TXID_CURRENT()as varchar(16)),tg_tag,0,'',current_schema,_qry
	    );
	    delete from public.awsdms_ddl_audit;
 end if;
END;
$$;


--
-- TOC entry 1852 (class 1255 OID 5458846)
-- Name: refresh_username_to_client_id_view(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.refresh_username_to_client_id_view() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    refresh materialized view username_to_client_id;
    return null;
end $$;


--
-- TOC entry 1849 (class 1255 OID 2785498)
-- Name: segment_union_all_tables(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.segment_union_all_tables() RETURNS TABLE(id character varying, received_at timestamp with time zone, context_library_version text, original_timestamp timestamp with time zone, sent_at timestamp with time zone, event_timestamp timestamp with time zone, user_id text, context_library_name text, event text, event_text text, uuid_ts timestamp with time zone, original_table text)
    LANGUAGE plpgsql
    AS $$
DECLARE
  dynamic_query text = '';
  r_row         record;
BEGIN
  FOR r_row IN SELECT table_schema || '.' || table_name qualified_table_name
               FROM information_schema.tables
               WHERE table_schema = 'armoire'
                 AND table_name NOT IN ('audit', 'identifies', 'pages', 'users', 'gift_card_purchased')
    LOOP
      dynamic_query := dynamic_query || format('UNION SELECT ' ||
                                               'id, ' ||
                                               'received_at, ' ||
                                               'context_library_version, ' ||
                                               'original_timestamp, ' ||
                                               'sent_at, ' ||
                                               'timestamp, ' ||
                                               'user_id, ' ||
                                               'context_library_name, ' ||
                                               'event, ' ||
                                               'event_text, ' ||
                                               'uuid_ts, ' ||
                                               '''%s'' as original_table ' ||
                                               'FROM %s ', r_row.qualified_table_name, r_row.qualified_table_name) || E'\n'; -- adding new line for pretty print, it is not necessary
    END LOOP;

  -- before we execute the query, we need to remove first "UNION " from the string
  dynamic_query := SUBSTRING(dynamic_query, 7) || ';';

  -- printing the statement as a notice so you know that the statement is in a good format, 
  -- or you can copy paste it and try it in the console to know if that statement is working or not. 
  -- RAISE NOTICE '%', dynamic_query;
  RETURN QUERY EXECUTE dynamic_query;
END;
$$;


--
-- TOC entry 1850 (class 1255 OID 2785509)
-- Name: segment_union_all_tables(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.segment_union_all_tables(_where text) RETURNS TABLE(id character varying, received_at timestamp with time zone, context_library_version text, original_timestamp timestamp with time zone, sent_at timestamp with time zone, event_timestamp timestamp with time zone, user_id text, context_library_name text, event text, event_text text, uuid_ts timestamp with time zone, original_table text)
    LANGUAGE plpgsql
    AS $$
DECLARE
  dynamic_query text = '';
  r_row         record;
BEGIN
  FOR r_row IN SELECT table_schema || '.' || table_name qualified_table_name
               FROM information_schema.tables
               WHERE table_schema = 'armoire'
                 AND table_name NOT IN ('audit', 'identifies', 'pages', 'users', 'gift_card_purchased')
    LOOP
      dynamic_query := dynamic_query || format('UNION SELECT ' ||
                                               'id, ' ||
                                               'received_at, ' ||
                                               'context_library_version, ' ||
                                               'original_timestamp, ' ||
                                               'sent_at, ' ||
                                               'timestamp, ' ||
                                               'user_id, ' ||
                                               'context_library_name, ' ||
                                               'event, ' ||
                                               'event_text, ' ||
                                               'uuid_ts, ' ||
                                               '''%s'' as original_table ' ||
                                               'FROM %s', r_row.qualified_table_name, r_row.qualified_table_name) || E'\n'; -- adding new line for pretty print, it is not necessary
    END LOOP;

  -- before we execute the query, we need to remove first "UNION " from the string
  dynamic_query := 'SELECT * FROM (' || SUBSTRING(dynamic_query, 7) || ') a ' || format('%s', _where) || ';';

  -- printing the statement as a notice so you know that the statement is in a good format, 
  -- or you can copy paste it and try it in the console to know if that statement is working or not. 
  -- RAISE NOTICE '%', dynamic_query;
  RETURN QUERY EXECUTE dynamic_query;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 305 (class 1259 OID 106196)
-- Name: brands_brand; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands_brand (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255) NOT NULL,
    size_guide_filename character varying(255) NOT NULL,
    addon_items boolean NOT NULL,
    item_rentals boolean NOT NULL,
    description text,
    logo_url character varying(255),
    style_type character varying(255) NOT NULL,
    style_type_secondary character varying(255) NOT NULL,
    brand_tile_img_url character varying(255)
);


--
-- TOC entry 312 (class 1259 OID 106270)
-- Name: items_itemfit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemfit (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    department character varying(100) NOT NULL,
    armoire_size character varying(50) NOT NULL,
    customer_size character varying(50) NOT NULL,
    customer_sort smallint,
    item_sort smallint,
    maternity boolean NOT NULL
);


--
-- TOC entry 316 (class 1259 OID 106293)
-- Name: auth_group; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_group (
    id integer NOT NULL,
    name character varying(150) NOT NULL
);


--
-- TOC entry 317 (class 1259 OID 106296)
-- Name: auth_group_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auth_group_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11502 (class 0 OID 0)
-- Dependencies: 317
-- Name: auth_group_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auth_group_id_seq OWNED BY public.auth_group.id;


--
-- TOC entry 318 (class 1259 OID 106298)
-- Name: auth_group_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_group_permissions (
    id integer NOT NULL,
    group_id integer NOT NULL,
    permission_id integer NOT NULL
);


--
-- TOC entry 319 (class 1259 OID 106301)
-- Name: auth_group_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auth_group_permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11503 (class 0 OID 0)
-- Dependencies: 319
-- Name: auth_group_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auth_group_permissions_id_seq OWNED BY public.auth_group_permissions.id;


--
-- TOC entry 320 (class 1259 OID 106303)
-- Name: auth_permission; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_permission (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    content_type_id integer NOT NULL,
    codename character varying(100) NOT NULL
);


--
-- TOC entry 321 (class 1259 OID 106306)
-- Name: auth_permission_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auth_permission_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11504 (class 0 OID 0)
-- Dependencies: 321
-- Name: auth_permission_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auth_permission_id_seq OWNED BY public.auth_permission.id;


--
-- TOC entry 322 (class 1259 OID 106308)
-- Name: auth_user; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_user (
    id integer NOT NULL,
    password character varying(128) NOT NULL,
    last_login timestamp with time zone,
    is_superuser boolean NOT NULL,
    username character varying(150) NOT NULL,
    first_name character varying(150) NOT NULL,
    last_name character varying(150) NOT NULL,
    email character varying(254) NOT NULL,
    is_staff boolean NOT NULL,
    is_active boolean NOT NULL,
    date_joined timestamp with time zone NOT NULL
);


--
-- TOC entry 323 (class 1259 OID 106314)
-- Name: auth_user_groups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_user_groups (
    id integer NOT NULL,
    user_id integer NOT NULL,
    group_id integer NOT NULL
);


--
-- TOC entry 324 (class 1259 OID 106317)
-- Name: auth_user_groups_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auth_user_groups_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11505 (class 0 OID 0)
-- Dependencies: 324
-- Name: auth_user_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auth_user_groups_id_seq OWNED BY public.auth_user_groups.id;


--
-- TOC entry 325 (class 1259 OID 106319)
-- Name: auth_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auth_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11506 (class 0 OID 0)
-- Dependencies: 325
-- Name: auth_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auth_user_id_seq OWNED BY public.auth_user.id;


--
-- TOC entry 326 (class 1259 OID 106321)
-- Name: auth_user_user_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_user_user_permissions (
    id integer NOT NULL,
    user_id integer NOT NULL,
    permission_id integer NOT NULL
);


--
-- TOC entry 327 (class 1259 OID 106324)
-- Name: auth_user_user_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auth_user_user_permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11507 (class 0 OID 0)
-- Dependencies: 327
-- Name: auth_user_user_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auth_user_user_permissions_id_seq OWNED BY public.auth_user_user_permissions.id;


--
-- TOC entry 328 (class 1259 OID 106326)
-- Name: authtoken_token; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.authtoken_token (
    key character varying(40) NOT NULL,
    created timestamp with time zone NOT NULL,
    user_id integer NOT NULL
);


--
-- TOC entry 1504 (class 1259 OID 5709929)
-- Name: awsdms_ddl_audit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.awsdms_ddl_audit (
    c_key bigint NOT NULL,
    c_time timestamp without time zone,
    c_user character varying(64),
    c_txn character varying(16),
    c_tag character varying(24),
    c_oid integer,
    c_name character varying(64),
    c_schema character varying(64),
    c_ddlqry text
);


--
-- TOC entry 1503 (class 1259 OID 5709927)
-- Name: awsdms_ddl_audit_c_key_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.awsdms_ddl_audit_c_key_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11508 (class 0 OID 0)
-- Dependencies: 1503
-- Name: awsdms_ddl_audit_c_key_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.awsdms_ddl_audit_c_key_seq OWNED BY public.awsdms_ddl_audit.c_key;


--
-- TOC entry 329 (class 1259 OID 106329)
-- Name: bonus_item_cohorts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bonus_item_cohorts (
    client_id integer,
    email character varying(50),
    first_name character varying(50),
    last_name character varying(50),
    bonus_items integer,
    cohort character varying(25),
    trial_state character varying(50)
);


--
-- TOC entry 330 (class 1259 OID 106332)
-- Name: brands_brand_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brands_brand_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11509 (class 0 OID 0)
-- Dependencies: 330
-- Name: brands_brand_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brands_brand_id_seq OWNED BY public.brands_brand.id;


--
-- TOC entry 553 (class 1259 OID 341269)
-- Name: brands_brandcluster; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands_brandcluster (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    cluster_name character varying(255) NOT NULL,
    brand_id integer NOT NULL
);


--
-- TOC entry 552 (class 1259 OID 341267)
-- Name: brands_brandcluster_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brands_brandcluster_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11510 (class 0 OID 0)
-- Dependencies: 552
-- Name: brands_brandcluster_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brands_brandcluster_id_seq OWNED BY public.brands_brandcluster.id;


--
-- TOC entry 551 (class 1259 OID 341261)
-- Name: brands_brandclusterclient; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands_brandclusterclient (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    cluster_name character varying(255) NOT NULL,
    score double precision,
    client_id integer NOT NULL
);


--
-- TOC entry 550 (class 1259 OID 341259)
-- Name: brands_brandclusterclient_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brands_brandclusterclient_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11511 (class 0 OID 0)
-- Dependencies: 550
-- Name: brands_brandclusterclient_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brands_brandclusterclient_id_seq OWNED BY public.brands_brandclusterclient.id;


--
-- TOC entry 331 (class 1259 OID 106334)
-- Name: brands_brandlike; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands_brandlike (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    liked smallint NOT NULL,
    source character varying(255) NOT NULL,
    brand_id integer NOT NULL,
    client_id integer NOT NULL
);


--
-- TOC entry 332 (class 1259 OID 106337)
-- Name: brands_brandlike_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brands_brandlike_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11512 (class 0 OID 0)
-- Dependencies: 332
-- Name: brands_brandlike_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brands_brandlike_id_seq OWNED BY public.brands_brandlike.id;


--
-- TOC entry 931 (class 1259 OID 2448496)
-- Name: brands_vendor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands_vendor (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255) NOT NULL,
    allow_damage_returns boolean,
    average_turns_expected smallint,
    msrp_discount_percentage smallint NOT NULL,
    payment_terms character varying(255) NOT NULL,
    payment_terms_other character varying(255) NOT NULL,
    relationship character varying(255) NOT NULL,
    rep_agency_name character varying(255) NOT NULL,
    return_policy character varying(255),
    return_policy_days smallint,
    wholesale_discount_percentage smallint NOT NULL
);


--
-- TOC entry 930 (class 1259 OID 2448494)
-- Name: brands_vendor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brands_vendor_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11513 (class 0 OID 0)
-- Dependencies: 930
-- Name: brands_vendor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brands_vendor_id_seq OWNED BY public.brands_vendor.id;


--
-- TOC entry 1655 (class 1259 OID 5730102)
-- Name: brands_vendorcontact; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands_vendorcontact (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    email character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    phone_number character varying(20) NOT NULL,
    vendor_id integer NOT NULL
);


--
-- TOC entry 1654 (class 1259 OID 5730100)
-- Name: brands_vendorcontact_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brands_vendorcontact_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11514 (class 0 OID 0)
-- Dependencies: 1654
-- Name: brands_vendorcontact_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brands_vendorcontact_id_seq OWNED BY public.brands_vendorcontact.id;


--
-- TOC entry 1653 (class 1259 OID 5730089)
-- Name: brands_vendorlocation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands_vendorlocation (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    address_line1 character varying(255) NOT NULL,
    address_line2 character varying(255) NOT NULL,
    city character varying(255) NOT NULL,
    state character varying(2) NOT NULL,
    zipcode character varying(5) NOT NULL,
    vendor_id integer
);


--
-- TOC entry 1652 (class 1259 OID 5730087)
-- Name: brands_vendorlocation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brands_vendorlocation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11515 (class 0 OID 0)
-- Dependencies: 1652
-- Name: brands_vendorlocation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brands_vendorlocation_id_seq OWNED BY public.brands_vendorlocation.id;


--
-- TOC entry 1651 (class 1259 OID 5730076)
-- Name: brands_vendorrepagencylocation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands_vendorrepagencylocation (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    address_line1 character varying(255) NOT NULL,
    address_line2 character varying(255) NOT NULL,
    city character varying(255) NOT NULL,
    state character varying(2) NOT NULL,
    zipcode character varying(5) NOT NULL,
    vendor_id integer
);


--
-- TOC entry 1650 (class 1259 OID 5730074)
-- Name: brands_vendorrepagencylocation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brands_vendorrepagencylocation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11516 (class 0 OID 0)
-- Dependencies: 1650
-- Name: brands_vendorrepagencylocation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brands_vendorrepagencylocation_id_seq OWNED BY public.brands_vendorrepagencylocation.id;


--
-- TOC entry 1802 (class 1259 OID 6021280)
-- Name: checkpoint_blobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.checkpoint_blobs (
    thread_id text NOT NULL,
    checkpoint_ns text DEFAULT ''::text NOT NULL,
    channel text NOT NULL,
    version text NOT NULL,
    type text NOT NULL,
    blob bytea
);


--
-- TOC entry 1800 (class 1259 OID 6021265)
-- Name: checkpoint_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.checkpoint_migrations (
    v integer NOT NULL
);


--
-- TOC entry 1803 (class 1259 OID 6021289)
-- Name: checkpoint_writes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.checkpoint_writes (
    thread_id text NOT NULL,
    checkpoint_ns text DEFAULT ''::text NOT NULL,
    checkpoint_id text NOT NULL,
    task_id text NOT NULL,
    idx integer NOT NULL,
    channel text NOT NULL,
    type text,
    blob bytea NOT NULL,
    task_path text DEFAULT ''::text NOT NULL
);


--
-- TOC entry 1801 (class 1259 OID 6021270)
-- Name: checkpoints; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.checkpoints (
    thread_id text NOT NULL,
    checkpoint_ns text DEFAULT ''::text NOT NULL,
    checkpoint_id text NOT NULL,
    parent_checkpoint_id text,
    type text,
    checkpoint jsonb NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL
);


--
-- TOC entry 1737 (class 1259 OID 6009176)
-- Name: clients_caseslotrollover; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_caseslotrollover (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    consumed_at timestamp with time zone,
    client_id integer NOT NULL,
    consumed_by_id integer,
    notes text
);


--
-- TOC entry 1736 (class 1259 OID 6009174)
-- Name: clients_caseslotrollover_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.clients_caseslotrollover ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.clients_caseslotrollover_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 333 (class 1259 OID 106347)
-- Name: clients_client; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_client (
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    user_id integer NOT NULL,
    shipping_location_id integer,
    subscribed boolean NOT NULL,
    lead_source_detail character varying(255) NOT NULL,
    style_profile_complete boolean NOT NULL,
    promo_code character varying(100) NOT NULL,
    notes text NOT NULL,
    last_activity timestamp with time zone,
    lead_source character varying(100) NOT NULL,
    lead_stage character varying(100) NOT NULL,
    funnel_type character varying(100) NOT NULL,
    "facebookId" character varying(128),
    headline text,
    is_stylist boolean NOT NULL,
    influencer boolean NOT NULL,
    use_eco_packaging boolean NOT NULL,
    ooc_override boolean NOT NULL,
    return_carrier_preference character varying(25),
    main_phone_number character varying(20) NOT NULL,
    delivery_instructions text NOT NULL,
    address_validation_override boolean NOT NULL,
    pickup_location_id integer,
    fraudulent boolean NOT NULL,
    prevent_case_confirmation boolean NOT NULL,
    google_id character varying(128),
    bio character varying(1000),
    location character varying(200),
    referral_code character varying(100),
    ooc_override_count integer NOT NULL,
    apple_id character varying(128),
    prepayment_notification_shown boolean NOT NULL,
    show_mobile_banner boolean NOT NULL,
    attempted_immediate_cancel boolean NOT NULL,
    first_case_timeout_exempt boolean NOT NULL,
    partner boolean NOT NULL,
    first_case_timeout_notification_sent boolean NOT NULL,
    last_returning_items_reminder_sent timestamp with time zone,
    returning_items_subject_counter integer NOT NULL,
    prevent_referral_code_change boolean NOT NULL,
    internal_test boolean NOT NULL,
    report_events_override boolean NOT NULL,
    employee_override boolean NOT NULL,
    incomplete_style_profile_route character varying(200),
    gender character varying(1) DEFAULT 'f'::character varying NOT NULL,
    office_pickup boolean DEFAULT true,
    block_autocloset boolean DEFAULT false,
    block_autocloset_reason boolean DEFAULT true,
    first_positive_closet_referral_prompt_shown boolean DEFAULT false,
    new_closet_required boolean DEFAULT true,
    vip boolean DEFAULT false,
    ambassador boolean DEFAULT false,
    status character varying(25) DEFAULT 'new'::character varying,
    log_level character varying(16),
    log_to_console boolean NOT NULL,
    last_case_swap_reminder_sent timestamp with time zone,
    sms_marketing_consent boolean NOT NULL,
    last_referral_notification_reminder_sent timestamp with time zone,
    rental_value_received numeric(9,2),
    pickup_instructions text,
    experiment_session_id character varying(50),
    show_fedex_success_modal boolean NOT NULL,
    onboarding_step integer,
    credit_card_override boolean NOT NULL,
    deny_referreral_awards boolean NOT NULL
);


--
-- TOC entry 572 (class 1259 OID 502113)
-- Name: clients_clientaggregatednotificationsconfig; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientaggregatednotificationsconfig (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    notification_type smallint NOT NULL,
    frequency smallint NOT NULL,
    last_run timestamp with time zone
);


--
-- TOC entry 571 (class 1259 OID 502111)
-- Name: clients_clientaggregatednotificationsconfig_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_clientaggregatednotificationsconfig_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11517 (class 0 OID 0)
-- Dependencies: 571
-- Name: clients_clientaggregatednotificationsconfig_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_clientaggregatednotificationsconfig_id_seq OWNED BY public.clients_clientaggregatednotificationsconfig.id;


--
-- TOC entry 334 (class 1259 OID 106353)
-- Name: clients_clientbilling; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientbilling (
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    client_id integer NOT NULL,
    stripe_customer_id character varying(255) NOT NULL,
    stripe_subscription_id character varying(255) NOT NULL,
    current_subscription_id integer,
    upgrade_subscription_id integer,
    last_self_service_plan_change timestamp with time zone
);


--
-- TOC entry 1713 (class 1259 OID 6001298)
-- Name: clients_clientcard; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientcard (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    fingerprint character varying(50) NOT NULL,
    client_id integer NOT NULL
);


--
-- TOC entry 1712 (class 1259 OID 6001296)
-- Name: clients_clientcard_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_clientcard_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11518 (class 0 OID 0)
-- Dependencies: 1712
-- Name: clients_clientcard_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_clientcard_id_seq OWNED BY public.clients_clientcard.id;


--
-- TOC entry 335 (class 1259 OID 106359)
-- Name: clients_clientevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientevent (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    event character varying(50) NOT NULL,
    details text NOT NULL,
    client_id integer NOT NULL
);


--
-- TOC entry 336 (class 1259 OID 106365)
-- Name: clients_clientevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_clientevent_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11519 (class 0 OID 0)
-- Dependencies: 336
-- Name: clients_clientevent_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_clientevent_id_seq OWNED BY public.clients_clientevent.id;


--
-- TOC entry 579 (class 1259 OID 544686)
-- Name: clients_clientfollow; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientfollow (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    client_id integer NOT NULL,
    following_id integer NOT NULL
);


--
-- TOC entry 578 (class 1259 OID 544684)
-- Name: clients_clientfollow_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_clientfollow_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11520 (class 0 OID 0)
-- Dependencies: 578
-- Name: clients_clientfollow_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_clientfollow_id_seq OWNED BY public.clients_clientfollow.id;


--
-- TOC entry 337 (class 1259 OID 106367)
-- Name: clients_clientnotes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientnotes (
    id integer NOT NULL,
    note text NOT NULL,
    client_id integer,
    created_by_id integer,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL
);


--
-- TOC entry 338 (class 1259 OID 106373)
-- Name: clients_clientnotes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_clientnotes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11521 (class 0 OID 0)
-- Dependencies: 338
-- Name: clients_clientnotes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_clientnotes_id_seq OWNED BY public.clients_clientnotes.id;


--
-- TOC entry 574 (class 1259 OID 502127)
-- Name: clients_clientnotification; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientnotification (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    viewed boolean NOT NULL,
    title character varying(100),
    message character varying(500) NOT NULL,
    markdown_message character varying(500),
    primary_image_url character varying(255),
    action_type character varying(50),
    action_id integer,
    external_action_url character varying(255),
    primary_image_action_type character varying(50),
    primary_image_action_id integer,
    secondary_image_url character varying(255),
    secondary_action_type character varying(50),
    secondary_action_id integer,
    client_id integer NOT NULL,
    initiating_client_id integer,
    notification_identifier smallint,
    action_name character varying(255),
    primary_image_action_name character varying(255),
    secondary_action_name character varying(255)
);


--
-- TOC entry 573 (class 1259 OID 502125)
-- Name: clients_clientnotification_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_clientnotification_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11522 (class 0 OID 0)
-- Dependencies: 573
-- Name: clients_clientnotification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_clientnotification_id_seq OWNED BY public.clients_clientnotification.id;


--
-- TOC entry 576 (class 1259 OID 502138)
-- Name: clients_clientpendingnotification; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientpendingnotification (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    notification_type smallint NOT NULL,
    action_type character varying(50),
    action_id integer,
    processed boolean NOT NULL,
    client_id integer NOT NULL,
    initiating_client_id integer NOT NULL
);


--
-- TOC entry 575 (class 1259 OID 502136)
-- Name: clients_clientpendingnotification_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_clientpendingnotification_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11523 (class 0 OID 0)
-- Dependencies: 575
-- Name: clients_clientpendingnotification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_clientpendingnotification_id_seq OWNED BY public.clients_clientpendingnotification.id;


--
-- TOC entry 524 (class 1259 OID 223519)
-- Name: clients_clientreferral; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientreferral (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    referee_email character varying(255) NOT NULL,
    indirect boolean NOT NULL,
    source character varying(100),
    attempts smallint NOT NULL,
    referrer_id integer NOT NULL
);


--
-- TOC entry 523 (class 1259 OID 223517)
-- Name: clients_clientreferral_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_clientreferral_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11524 (class 0 OID 0)
-- Dependencies: 523
-- Name: clients_clientreferral_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_clientreferral_id_seq OWNED BY public.clients_clientreferral.id;


--
-- TOC entry 339 (class 1259 OID 106375)
-- Name: clients_clientsettings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_clientsettings (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    privacy_share_looks boolean NOT NULL,
    privacy_display_first_name_only boolean NOT NULL,
    privacy_display_location boolean NOT NULL,
    client_id integer NOT NULL,
    privacy_display_sizes boolean NOT NULL,
    notifications_feed_summary boolean NOT NULL,
    privacy_display_rental_history boolean NOT NULL,
    privacy_looks smallint NOT NULL,
    notify_announcements_email boolean NOT NULL,
    notify_announcements_push boolean NOT NULL,
    notify_membership_email boolean NOT NULL,
    notify_membership_push boolean NOT NULL,
    notify_pwr_feed_email boolean NOT NULL,
    notify_pwr_feed_push boolean NOT NULL,
    replacement_item_choice character varying(25),
    privacy_associate_profile_with_reviews boolean NOT NULL,
    apply_gift_cards_to_subscriptions boolean NOT NULL,
    show_unlimited_swaps_upgrade boolean NOT NULL
);


--
-- TOC entry 340 (class 1259 OID 106378)
-- Name: clients_clientsettings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_clientsettings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11525 (class 0 OID 0)
-- Dependencies: 340
-- Name: clients_clientsettings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_clientsettings_id_seq OWNED BY public.clients_clientsettings.id;


--
-- TOC entry 341 (class 1259 OID 106380)
-- Name: clients_profileimage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_profileimage (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    preprocessed_url character varying(255) NOT NULL,
    url character varying(255) NOT NULL,
    processed boolean NOT NULL,
    approved boolean NOT NULL,
    client_id integer NOT NULL
);


--
-- TOC entry 342 (class 1259 OID 106386)
-- Name: clients_profileimage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_profileimage_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11526 (class 0 OID 0)
-- Dependencies: 342
-- Name: clients_profileimage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_profileimage_id_seq OWNED BY public.clients_profileimage.id;


--
-- TOC entry 526 (class 1259 OID 223527)
-- Name: clients_referralcampaign; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_referralcampaign (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255) NOT NULL,
    active timestamp with time zone,
    "end" timestamp with time zone,
    email_body text NOT NULL,
    email_subject character varying(255) NOT NULL,
    text_msg_body text NOT NULL,
    facebook_msg_body text NOT NULL,
    facebook_post_body text NOT NULL,
    item_coupons_discount_percentage smallint NOT NULL,
    item_coupons_discount_dollar_amount smallint NOT NULL,
    initial_award_days smallint NOT NULL,
    referrer_credit smallint NOT NULL,
    referrer_bonus_items smallint NOT NULL,
    referrer_item_promo_codes smallint NOT NULL,
    referee_plan_percent_off smallint NOT NULL,
    referee_bonus_items smallint NOT NULL,
    referee_item_promo_codes smallint NOT NULL,
    referee_credit smallint NOT NULL,
    tenure_award_days smallint NOT NULL,
    referrer_tenure_credit smallint NOT NULL,
    referrer_tenure_bonus_items smallint NOT NULL,
    referrer_tenure_item_promo_codes smallint NOT NULL,
    referee_tenure_credit smallint NOT NULL,
    referee_tenure_bonus_items smallint NOT NULL,
    referee_tenure_item_promo_codes smallint NOT NULL,
    reward_influencers boolean NOT NULL,
    default_plan_id integer NOT NULL,
    stripe_coupon_id integer,
    short_text_msg_body text NOT NULL,
    short_text_msg_header text NOT NULL
);


--
-- TOC entry 525 (class 1259 OID 223525)
-- Name: clients_referralcampaign_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_referralcampaign_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11527 (class 0 OID 0)
-- Dependencies: 525
-- Name: clients_referralcampaign_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_referralcampaign_id_seq OWNED BY public.clients_referralcampaign.id;


--
-- TOC entry 863 (class 1259 OID 1992756)
-- Name: clients_referralcampaignplandiscount; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_referralcampaignplandiscount (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    plan_percent_off smallint NOT NULL,
    plan_amount_off smallint NOT NULL,
    campaign_id integer NOT NULL,
    plan_id integer NOT NULL,
    referee_bonus_items smallint NOT NULL,
    stripe_coupon_id integer
);


--
-- TOC entry 862 (class 1259 OID 1992754)
-- Name: clients_referralcampaignplandiscount_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_referralcampaignplandiscount_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11528 (class 0 OID 0)
-- Dependencies: 862
-- Name: clients_referralcampaignplandiscount_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_referralcampaignplandiscount_id_seq OWNED BY public.clients_referralcampaignplandiscount.id;


--
-- TOC entry 528 (class 1259 OID 223538)
-- Name: clients_referralconversion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_referralconversion (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    tenure_awarded boolean NOT NULL,
    conversion_awarded boolean NOT NULL,
    campaign_at_conversion_id integer NOT NULL,
    referee_id integer NOT NULL,
    referrer_id integer NOT NULL,
    conversion_awarded_at timestamp with time zone
);


--
-- TOC entry 527 (class 1259 OID 223536)
-- Name: clients_referralconversion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_referralconversion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11529 (class 0 OID 0)
-- Dependencies: 527
-- Name: clients_referralconversion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_referralconversion_id_seq OWNED BY public.clients_referralconversion.id;


--
-- TOC entry 1685 (class 1259 OID 5746429)
-- Name: clients_tokenimpersonation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clients_tokenimpersonation (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    stopped timestamp with time zone,
    impersonated_id integer NOT NULL,
    impersonation_token_id character varying(128),
    impersonator_id integer NOT NULL
);


--
-- TOC entry 1684 (class 1259 OID 5746427)
-- Name: clients_tokenimpersonation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clients_tokenimpersonation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11530 (class 0 OID 0)
-- Dependencies: 1684
-- Name: clients_tokenimpersonation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clients_tokenimpersonation_id_seq OWNED BY public.clients_tokenimpersonation.id;


--
-- TOC entry 343 (class 1259 OID 106396)
-- Name: closets_closet; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.closets_closet (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    ready_for_styling boolean NOT NULL,
    show_client boolean NOT NULL,
    client_id integer NOT NULL,
    viewed boolean NOT NULL,
    styling_note text NOT NULL,
    viewed_time timestamp with time zone,
    styling_time timestamp with time zone,
    autocloset boolean NOT NULL,
    show_client_last_modified_by_id integer,
    closet_requested_time timestamp with time zone,
    stylist_initiated boolean NOT NULL,
    notification_sent timestamp with time zone,
    notify_client boolean NOT NULL
);


--
-- TOC entry 344 (class 1259 OID 106402)
-- Name: closets_closet_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.closets_closet_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11531 (class 0 OID 0)
-- Dependencies: 344
-- Name: closets_closet_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.closets_closet_id_seq OWNED BY public.closets_closet.id;


--
-- TOC entry 345 (class 1259 OID 106404)
-- Name: closets_closet_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.closets_closet_items (
    id integer NOT NULL,
    closet_id integer NOT NULL,
    item_id integer NOT NULL,
    score double precision
);


--
-- TOC entry 346 (class 1259 OID 106407)
-- Name: closets_closet_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.closets_closet_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11532 (class 0 OID 0)
-- Dependencies: 346
-- Name: closets_closet_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.closets_closet_items_id_seq OWNED BY public.closets_closet_items.id;


--
-- TOC entry 347 (class 1259 OID 106414)
-- Name: closets_closetlikes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.closets_closetlikes (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    liked smallint NOT NULL,
    client_id integer NOT NULL,
    itemtype_id integer NOT NULL
);


--
-- TOC entry 348 (class 1259 OID 106417)
-- Name: closets_closetlikes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.closets_closetlikes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11533 (class 0 OID 0)
-- Dependencies: 348
-- Name: closets_closetlikes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.closets_closetlikes_id_seq OWNED BY public.closets_closetlikes.id;


--
-- TOC entry 349 (class 1259 OID 106419)
-- Name: closets_closetselected; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.closets_closetselected (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    client_id integer NOT NULL,
    itemtype_id integer NOT NULL,
    source text,
    source_index integer
);


--
-- TOC entry 350 (class 1259 OID 106422)
-- Name: closets_closetselected_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.closets_closetselected_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11534 (class 0 OID 0)
-- Dependencies: 350
-- Name: closets_closetselected_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.closets_closetselected_id_seq OWNED BY public.closets_closetselected.id;


--
-- TOC entry 1114 (class 1259 OID 3907988)
-- Name: closets_stylingrequestfullfillment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.closets_stylingrequestfullfillment (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    styling_request text,
    styling_difficulty boolean NOT NULL,
    styling_difficulty_reason character varying(25),
    closet_id integer NOT NULL,
    stylist_id integer NOT NULL
);


--
-- TOC entry 1113 (class 1259 OID 3907986)
-- Name: closets_stylingrequestfullfillment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.closets_stylingrequestfullfillment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11535 (class 0 OID 0)
-- Dependencies: 1113
-- Name: closets_stylingrequestfullfillment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.closets_stylingrequestfullfillment_id_seq OWNED BY public.closets_stylingrequestfullfillment.id;


--
-- TOC entry 351 (class 1259 OID 106432)
-- Name: community_announcement; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_announcement (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    caption text NOT NULL,
    deleted boolean NOT NULL,
    visibility smallint NOT NULL,
    client_id integer NOT NULL,
    metadata text,
    email_body text,
    email_subject character varying(60),
    notification_sent boolean NOT NULL,
    notification_text character varying(60)
);


--
-- TOC entry 352 (class 1259 OID 106438)
-- Name: community_announcement_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_announcement_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11536 (class 0 OID 0)
-- Dependencies: 352
-- Name: community_announcement_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_announcement_id_seq OWNED BY public.community_announcement.id;


--
-- TOC entry 353 (class 1259 OID 106440)
-- Name: community_announcement_style_colors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_announcement_style_colors (
    id integer NOT NULL,
    announcement_id integer NOT NULL,
    stylecolor_id integer NOT NULL
);


--
-- TOC entry 354 (class 1259 OID 106443)
-- Name: community_announcement_style_colors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_announcement_style_colors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11537 (class 0 OID 0)
-- Dependencies: 354
-- Name: community_announcement_style_colors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_announcement_style_colors_id_seq OWNED BY public.community_announcement_style_colors.id;


--
-- TOC entry 355 (class 1259 OID 106445)
-- Name: community_announcement_tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_announcement_tags (
    id integer NOT NULL,
    announcement_id integer NOT NULL,
    tag_id integer NOT NULL
);


--
-- TOC entry 356 (class 1259 OID 106448)
-- Name: community_announcement_tags_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_announcement_tags_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11538 (class 0 OID 0)
-- Dependencies: 356
-- Name: community_announcement_tags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_announcement_tags_id_seq OWNED BY public.community_announcement_tags.id;


--
-- TOC entry 357 (class 1259 OID 106450)
-- Name: community_announcementimage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_announcementimage (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    preprocessed_url character varying(255) NOT NULL,
    url character varying(255) NOT NULL,
    processed boolean NOT NULL,
    approved boolean NOT NULL,
    announcement_id integer NOT NULL,
    client_id integer NOT NULL
);


--
-- TOC entry 358 (class 1259 OID 106456)
-- Name: community_announcementimage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_announcementimage_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11539 (class 0 OID 0)
-- Dependencies: 358
-- Name: community_announcementimage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_announcementimage_id_seq OWNED BY public.community_announcementimage.id;


--
-- TOC entry 359 (class 1259 OID 106458)
-- Name: community_feeditem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_feeditem (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    caption text,
    image text,
    item_object_id integer NOT NULL,
    visibility smallint NOT NULL,
    client_id integer NOT NULL,
    item_content_type_id integer NOT NULL,
    metadata text
);


--
-- TOC entry 360 (class 1259 OID 106464)
-- Name: community_feeditem_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_feeditem_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11540 (class 0 OID 0)
-- Dependencies: 360
-- Name: community_feeditem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_feeditem_id_seq OWNED BY public.community_feeditem.id;


--
-- TOC entry 361 (class 1259 OID 106466)
-- Name: community_feeditem_style_colors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_feeditem_style_colors (
    id integer NOT NULL,
    feeditem_id integer NOT NULL,
    stylecolor_id integer NOT NULL
);


--
-- TOC entry 362 (class 1259 OID 106469)
-- Name: community_feeditem_style_colors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_feeditem_style_colors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11541 (class 0 OID 0)
-- Dependencies: 362
-- Name: community_feeditem_style_colors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_feeditem_style_colors_id_seq OWNED BY public.community_feeditem_style_colors.id;


--
-- TOC entry 363 (class 1259 OID 106471)
-- Name: community_feeditem_tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_feeditem_tags (
    id integer NOT NULL,
    feeditem_id integer NOT NULL,
    tag_id integer NOT NULL
);


--
-- TOC entry 364 (class 1259 OID 106474)
-- Name: community_feeditem_tags_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_feeditem_tags_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11542 (class 0 OID 0)
-- Dependencies: 364
-- Name: community_feeditem_tags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_feeditem_tags_id_seq OWNED BY public.community_feeditem_tags.id;


--
-- TOC entry 365 (class 1259 OID 106476)
-- Name: community_feeditemcomment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_feeditemcomment (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    deleted boolean NOT NULL,
    approved boolean NOT NULL,
    comment text NOT NULL,
    client_id integer NOT NULL,
    feed_item_id integer NOT NULL
);


--
-- TOC entry 366 (class 1259 OID 106482)
-- Name: community_feeditemcomment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_feeditemcomment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11543 (class 0 OID 0)
-- Dependencies: 366
-- Name: community_feeditemcomment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_feeditemcomment_id_seq OWNED BY public.community_feeditemcomment.id;


--
-- TOC entry 769 (class 1259 OID 1664259)
-- Name: community_feeditemcommentmembertag; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_feeditemcommentmembertag (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    client_id integer NOT NULL,
    feeditem_comment_id integer NOT NULL
);


--
-- TOC entry 768 (class 1259 OID 1664257)
-- Name: community_feeditemcommentmembertag_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_feeditemcommentmembertag_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11544 (class 0 OID 0)
-- Dependencies: 768
-- Name: community_feeditemcommentmembertag_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_feeditemcommentmembertag_id_seq OWNED BY public.community_feeditemcommentmembertag.id;


--
-- TOC entry 367 (class 1259 OID 106484)
-- Name: community_feeditemlike; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_feeditemlike (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    client_id integer NOT NULL,
    feed_item_id integer NOT NULL
);


--
-- TOC entry 368 (class 1259 OID 106487)
-- Name: community_feeditemlike_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_feeditemlike_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11545 (class 0 OID 0)
-- Dependencies: 368
-- Name: community_feeditemlike_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_feeditemlike_id_seq OWNED BY public.community_feeditemlike.id;


--
-- TOC entry 767 (class 1259 OID 1664251)
-- Name: community_feeditemmembertag; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_feeditemmembertag (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    client_id integer NOT NULL,
    feeditem_id integer NOT NULL
);


--
-- TOC entry 766 (class 1259 OID 1664249)
-- Name: community_feeditemmembertag_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_feeditemmembertag_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11546 (class 0 OID 0)
-- Dependencies: 766
-- Name: community_feeditemmembertag_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_feeditemmembertag_id_seq OWNED BY public.community_feeditemmembertag.id;


--
-- TOC entry 556 (class 1259 OID 379519)
-- Name: community_genericfeeditem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_genericfeeditem (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    caption text NOT NULL,
    deleted boolean NOT NULL,
    visibility smallint NOT NULL,
    client_id integer NOT NULL,
    metadata text
);


--
-- TOC entry 555 (class 1259 OID 379517)
-- Name: community_genericfeeditem_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_genericfeeditem_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11547 (class 0 OID 0)
-- Dependencies: 555
-- Name: community_genericfeeditem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_genericfeeditem_id_seq OWNED BY public.community_genericfeeditem.id;


--
-- TOC entry 558 (class 1259 OID 379530)
-- Name: community_genericfeeditem_style_colors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_genericfeeditem_style_colors (
    id integer NOT NULL,
    genericfeeditem_id integer NOT NULL,
    stylecolor_id integer NOT NULL
);


--
-- TOC entry 557 (class 1259 OID 379528)
-- Name: community_genericfeeditem_style_colors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_genericfeeditem_style_colors_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11548 (class 0 OID 0)
-- Dependencies: 557
-- Name: community_genericfeeditem_style_colors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_genericfeeditem_style_colors_id_seq OWNED BY public.community_genericfeeditem_style_colors.id;


--
-- TOC entry 560 (class 1259 OID 379538)
-- Name: community_genericfeeditem_tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_genericfeeditem_tags (
    id integer NOT NULL,
    genericfeeditem_id integer NOT NULL,
    tag_id integer NOT NULL
);


--
-- TOC entry 559 (class 1259 OID 379536)
-- Name: community_genericfeeditem_tags_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_genericfeeditem_tags_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11549 (class 0 OID 0)
-- Dependencies: 559
-- Name: community_genericfeeditem_tags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_genericfeeditem_tags_id_seq OWNED BY public.community_genericfeeditem_tags.id;


--
-- TOC entry 562 (class 1259 OID 379546)
-- Name: community_genericfeeditemimage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_genericfeeditemimage (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    preprocessed_url character varying(255) NOT NULL,
    url character varying(255) NOT NULL,
    processed boolean NOT NULL,
    approved boolean NOT NULL,
    client_id integer NOT NULL,
    generic_feed_item_id integer NOT NULL
);


--
-- TOC entry 561 (class 1259 OID 379544)
-- Name: community_genericfeeditemimage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_genericfeeditemimage_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11550 (class 0 OID 0)
-- Dependencies: 561
-- Name: community_genericfeeditemimage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_genericfeeditemimage_id_seq OWNED BY public.community_genericfeeditemimage.id;


--
-- TOC entry 369 (class 1259 OID 106489)
-- Name: community_look; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_look (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    caption text NOT NULL,
    deleted boolean NOT NULL,
    visibility smallint NOT NULL,
    approved boolean NOT NULL,
    client_id integer NOT NULL,
    metadata text
);


--
-- TOC entry 370 (class 1259 OID 106495)
-- Name: community_look_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_look_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11551 (class 0 OID 0)
-- Dependencies: 370
-- Name: community_look_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_look_id_seq OWNED BY public.community_look.id;


--
-- TOC entry 371 (class 1259 OID 106497)
-- Name: community_look_style_colors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_look_style_colors (
    id integer NOT NULL,
    look_id integer NOT NULL,
    stylecolor_id integer NOT NULL
);


--
-- TOC entry 372 (class 1259 OID 106500)
-- Name: community_look_style_colors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_look_style_colors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11552 (class 0 OID 0)
-- Dependencies: 372
-- Name: community_look_style_colors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_look_style_colors_id_seq OWNED BY public.community_look_style_colors.id;


--
-- TOC entry 373 (class 1259 OID 106502)
-- Name: community_look_tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_look_tags (
    id integer NOT NULL,
    look_id integer NOT NULL,
    tag_id integer NOT NULL
);


--
-- TOC entry 374 (class 1259 OID 106505)
-- Name: community_look_tags_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_look_tags_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11553 (class 0 OID 0)
-- Dependencies: 374
-- Name: community_look_tags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_look_tags_id_seq OWNED BY public.community_look_tags.id;


--
-- TOC entry 375 (class 1259 OID 106507)
-- Name: community_lookimage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_lookimage (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    preprocessed_url character varying(255) NOT NULL,
    url character varying(255) NOT NULL,
    processed boolean NOT NULL,
    approved boolean NOT NULL,
    client_id integer NOT NULL,
    look_id integer NOT NULL
);


--
-- TOC entry 376 (class 1259 OID 106513)
-- Name: community_lookimage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_lookimage_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11554 (class 0 OID 0)
-- Dependencies: 376
-- Name: community_lookimage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_lookimage_id_seq OWNED BY public.community_lookimage.id;


--
-- TOC entry 759 (class 1259 OID 1607838)
-- Name: community_memberstylecolorcollection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_memberstylecolorcollection (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    deleted boolean NOT NULL,
    visibility smallint NOT NULL,
    name character varying(255) NOT NULL,
    description text NOT NULL,
    type smallint NOT NULL,
    client_id integer NOT NULL,
    metadata text
);


--
-- TOC entry 758 (class 1259 OID 1607836)
-- Name: community_memberstylecolorcollection_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_memberstylecolorcollection_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11555 (class 0 OID 0)
-- Dependencies: 758
-- Name: community_memberstylecolorcollection_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_memberstylecolorcollection_id_seq OWNED BY public.community_memberstylecolorcollection.id;


--
-- TOC entry 763 (class 1259 OID 1607857)
-- Name: community_memberstylecolorcollection_tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_memberstylecolorcollection_tags (
    id integer NOT NULL,
    memberstylecolorcollection_id integer NOT NULL,
    tag_id integer NOT NULL
);


--
-- TOC entry 762 (class 1259 OID 1607855)
-- Name: community_memberstylecolorcollection_tags_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_memberstylecolorcollection_tags_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11556 (class 0 OID 0)
-- Dependencies: 762
-- Name: community_memberstylecolorcollection_tags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_memberstylecolorcollection_tags_id_seq OWNED BY public.community_memberstylecolorcollection_tags.id;


--
-- TOC entry 761 (class 1259 OID 1607849)
-- Name: community_memberstylecolorcollectionstylecolor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_memberstylecolorcollectionstylecolor (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    member_style_color_collection_id integer NOT NULL,
    style_color_id integer NOT NULL,
    source character varying(50) NOT NULL,
    source_id integer
);


--
-- TOC entry 760 (class 1259 OID 1607847)
-- Name: community_memberstylecolorcollectionstylecolor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_memberstylecolorcollectionstylecolor_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11557 (class 0 OID 0)
-- Dependencies: 760
-- Name: community_memberstylecolorcollectionstylecolor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_memberstylecolorcollectionstylecolor_id_seq OWNED BY public.community_memberstylecolorcollectionstylecolor.id;


--
-- TOC entry 377 (class 1259 OID 106515)
-- Name: community_systemtag; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_systemtag (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    tag character varying(100) NOT NULL,
    category character varying(100) NOT NULL,
    icon_url character varying(255),
    active boolean NOT NULL
);


--
-- TOC entry 378 (class 1259 OID 106518)
-- Name: community_systemtag_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_systemtag_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11558 (class 0 OID 0)
-- Dependencies: 378
-- Name: community_systemtag_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_systemtag_id_seq OWNED BY public.community_systemtag.id;


--
-- TOC entry 379 (class 1259 OID 106520)
-- Name: community_tag; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_tag (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    tag character varying(100) NOT NULL
);


--
-- TOC entry 380 (class 1259 OID 106523)
-- Name: community_tag_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_tag_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11559 (class 0 OID 0)
-- Dependencies: 380
-- Name: community_tag_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_tag_id_seq OWNED BY public.community_tag.id;


--
-- TOC entry 765 (class 1259 OID 1607897)
-- Name: community_waitlistnotification; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.community_waitlistnotification (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    filled boolean NOT NULL,
    member_style_color_collection_id integer NOT NULL,
    style_color_id integer NOT NULL
);


--
-- TOC entry 764 (class 1259 OID 1607895)
-- Name: community_waitlistnotification_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.community_waitlistnotification_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11560 (class 0 OID 0)
-- Dependencies: 764
-- Name: community_waitlistnotification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.community_waitlistnotification_id_seq OWNED BY public.community_waitlistnotification.id;


--
-- TOC entry 381 (class 1259 OID 106525)
-- Name: daily_item_status; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daily_item_status (
    datestamp date,
    item_id integer,
    status character varying(255),
    id bigint NOT NULL
);


--
-- TOC entry 382 (class 1259 OID 106528)
-- Name: daily_item_status_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.daily_item_status_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11561 (class 0 OID 0)
-- Dependencies: 382
-- Name: daily_item_status_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.daily_item_status_id_seq OWNED BY public.daily_item_status.id;


--
-- TOC entry 383 (class 1259 OID 106530)
-- Name: django_admin_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.django_admin_log (
    id integer NOT NULL,
    action_time timestamp with time zone NOT NULL,
    object_id text,
    object_repr character varying(200) NOT NULL,
    action_flag smallint NOT NULL,
    change_message text NOT NULL,
    content_type_id integer,
    user_id integer NOT NULL,
    CONSTRAINT django_admin_log_action_flag_check CHECK ((action_flag >= 0))
);


--
-- TOC entry 384 (class 1259 OID 106537)
-- Name: django_admin_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.django_admin_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11562 (class 0 OID 0)
-- Dependencies: 384
-- Name: django_admin_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.django_admin_log_id_seq OWNED BY public.django_admin_log.id;


--
-- TOC entry 385 (class 1259 OID 106539)
-- Name: django_content_type; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.django_content_type (
    id integer NOT NULL,
    app_label character varying(100) NOT NULL,
    model character varying(100) NOT NULL
);


--
-- TOC entry 386 (class 1259 OID 106542)
-- Name: django_content_type_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.django_content_type_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11563 (class 0 OID 0)
-- Dependencies: 386
-- Name: django_content_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.django_content_type_id_seq OWNED BY public.django_content_type.id;


--
-- TOC entry 387 (class 1259 OID 106544)
-- Name: django_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.django_migrations (
    id integer NOT NULL,
    app character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    applied timestamp with time zone NOT NULL
);


--
-- TOC entry 388 (class 1259 OID 106550)
-- Name: django_migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.django_migrations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11564 (class 0 OID 0)
-- Dependencies: 388
-- Name: django_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.django_migrations_id_seq OWNED BY public.django_migrations.id;


--
-- TOC entry 389 (class 1259 OID 106552)
-- Name: django_session; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.django_session (
    session_key character varying(40) NOT NULL,
    session_data text NOT NULL,
    expire_date timestamp with time zone NOT NULL
);


--
-- TOC entry 1649 (class 1259 OID 5728007)
-- Name: encoded_ids; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.encoded_ids (
    id integer NOT NULL,
    encoded_id text
);


--
-- TOC entry 390 (class 1259 OID 106558)
-- Name: experiments_bucket; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experiments_bucket (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    number integer NOT NULL,
    variant_id integer,
    version_id integer NOT NULL
);


--
-- TOC entry 391 (class 1259 OID 106561)
-- Name: experiments_bucket_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.experiments_bucket_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11565 (class 0 OID 0)
-- Dependencies: 391
-- Name: experiments_bucket_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.experiments_bucket_id_seq OWNED BY public.experiments_bucket.id;


--
-- TOC entry 392 (class 1259 OID 106563)
-- Name: experiments_experiment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experiments_experiment (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    activated_at timestamp with time zone,
    ended_at timestamp with time zone,
    description text NOT NULL,
    google_optimize_id character varying(100),
    identifier_type character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    status character varying(20) NOT NULL,
    activated_by_id integer,
    created_by_id integer,
    ended_by_id integer,
    environment character varying(20) NOT NULL,
    preserve_last_registered_variant boolean NOT NULL
);


--
-- TOC entry 393 (class 1259 OID 106569)
-- Name: experiments_experiment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.experiments_experiment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11566 (class 0 OID 0)
-- Dependencies: 393
-- Name: experiments_experiment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.experiments_experiment_id_seq OWNED BY public.experiments_experiment.id;


--
-- TOC entry 394 (class 1259 OID 106571)
-- Name: experiments_experimentevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experiments_experimentevent (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    identifier character varying(100) NOT NULL,
    experiment_id integer NOT NULL,
    variant_id integer
);


--
-- TOC entry 395 (class 1259 OID 106574)
-- Name: experiments_experimentevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.experiments_experimentevent_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11567 (class 0 OID 0)
-- Dependencies: 395
-- Name: experiments_experimentevent_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.experiments_experimentevent_id_seq OWNED BY public.experiments_experimentevent.id;


--
-- TOC entry 396 (class 1259 OID 106576)
-- Name: experiments_override; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experiments_override (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    identifier character varying(100) NOT NULL,
    deleted_at timestamp with time zone,
    created_by_id integer,
    deleted_by_id integer,
    experiment_id integer NOT NULL,
    variant_id integer NOT NULL
);


--
-- TOC entry 397 (class 1259 OID 106579)
-- Name: experiments_override_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.experiments_override_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11568 (class 0 OID 0)
-- Dependencies: 397
-- Name: experiments_override_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.experiments_override_id_seq OWNED BY public.experiments_override.id;


--
-- TOC entry 398 (class 1259 OID 106581)
-- Name: experiments_variant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experiments_variant (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    google_optimize_variant integer NOT NULL,
    name character varying(100) NOT NULL,
    experiment_id integer NOT NULL
);


--
-- TOC entry 399 (class 1259 OID 106584)
-- Name: experiments_variant_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.experiments_variant_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11569 (class 0 OID 0)
-- Dependencies: 399
-- Name: experiments_variant_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.experiments_variant_id_seq OWNED BY public.experiments_variant.id;


--
-- TOC entry 400 (class 1259 OID 106586)
-- Name: experiments_version; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experiments_version (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    version_number integer NOT NULL,
    created_by_id integer,
    experiment_id integer NOT NULL
);


--
-- TOC entry 401 (class 1259 OID 106589)
-- Name: experiments_version_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.experiments_version_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11570 (class 0 OID 0)
-- Dependencies: 401
-- Name: experiments_version_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.experiments_version_id_seq OWNED BY public.experiments_version.id;


--
-- TOC entry 402 (class 1259 OID 106591)
-- Name: impersonate_impersonationlog; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.impersonate_impersonationlog (
    id integer NOT NULL,
    session_key character varying(40) NOT NULL,
    session_started_at timestamp with time zone,
    session_ended_at timestamp with time zone,
    impersonating_id integer NOT NULL,
    impersonator_id integer NOT NULL
);


--
-- TOC entry 403 (class 1259 OID 106594)
-- Name: impersonate_impersonationlog_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.impersonate_impersonationlog_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11571 (class 0 OID 0)
-- Dependencies: 403
-- Name: impersonate_impersonationlog_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.impersonate_impersonationlog_id_seq OWNED BY public.impersonate_impersonationlog.id;


--
-- TOC entry 404 (class 1259 OID 106596)
-- Name: items_addonitem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_addonitem (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    title character varying(255) NOT NULL,
    description text NOT NULL,
    active boolean NOT NULL,
    display_order smallint NOT NULL,
    brand_id integer,
    category character varying(255),
    short_title character varying(32),
    version smallint
);


--
-- TOC entry 603 (class 1259 OID 865758)
-- Name: items_addonitem_attributes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_addonitem_attributes (
    id integer NOT NULL,
    addonitem_id integer NOT NULL,
    addonitemattribute_id integer NOT NULL
);


--
-- TOC entry 602 (class 1259 OID 865756)
-- Name: items_addonitem_attributes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_addonitem_attributes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11572 (class 0 OID 0)
-- Dependencies: 602
-- Name: items_addonitem_attributes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_addonitem_attributes_id_seq OWNED BY public.items_addonitem_attributes.id;


--
-- TOC entry 405 (class 1259 OID 106602)
-- Name: items_addonitem_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_addonitem_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11573 (class 0 OID 0)
-- Dependencies: 405
-- Name: items_addonitem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_addonitem_id_seq OWNED BY public.items_addonitem.id;


--
-- TOC entry 595 (class 1259 OID 865718)
-- Name: items_addonitemattribute; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_addonitemattribute (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255),
    description character varying(255) NOT NULL
);


--
-- TOC entry 594 (class 1259 OID 865716)
-- Name: items_addonitemattribute_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_addonitemattribute_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11574 (class 0 OID 0)
-- Dependencies: 594
-- Name: items_addonitemattribute_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_addonitemattribute_id_seq OWNED BY public.items_addonitemattribute.id;


--
-- TOC entry 406 (class 1259 OID 106609)
-- Name: items_addonitempurchase; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_addonitempurchase (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    stripe_charge_id character varying(255),
    quantity smallint NOT NULL,
    addon_item_id integer,
    client_id integer NOT NULL,
    package_id integer,
    add_on_item_type_id integer
);


--
-- TOC entry 407 (class 1259 OID 106612)
-- Name: items_addonitempurchase_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_addonitempurchase_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11575 (class 0 OID 0)
-- Dependencies: 407
-- Name: items_addonitempurchase_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_addonitempurchase_id_seq OWNED BY public.items_addonitempurchase.id;


--
-- TOC entry 597 (class 1259 OID 865729)
-- Name: items_addonitemstylecolor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_addonitemstylecolor (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    color_name character varying(128),
    color_hex character varying(6),
    metallic boolean NOT NULL,
    add_on_item_id integer NOT NULL
);


--
-- TOC entry 596 (class 1259 OID 865727)
-- Name: items_addonitemstylecolor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_addonitemstylecolor_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11576 (class 0 OID 0)
-- Dependencies: 596
-- Name: items_addonitemstylecolor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_addonitemstylecolor_id_seq OWNED BY public.items_addonitemstylecolor.id;


--
-- TOC entry 601 (class 1259 OID 865750)
-- Name: items_addonitemstylecolorimage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_addonitemstylecolorimage (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    url character varying(255) NOT NULL,
    add_on_item_style_color_id integer NOT NULL
);


--
-- TOC entry 600 (class 1259 OID 865748)
-- Name: items_addonitemstylecolorimage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_addonitemstylecolorimage_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11577 (class 0 OID 0)
-- Dependencies: 600
-- Name: items_addonitemstylecolorimage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_addonitemstylecolorimage_id_seq OWNED BY public.items_addonitemstylecolorimage.id;


--
-- TOC entry 599 (class 1259 OID 865742)
-- Name: items_addonitemstyletype; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_addonitemstyletype (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    current_stock integer NOT NULL,
    size character varying(50),
    price smallint NOT NULL,
    cost smallint NOT NULL,
    add_on_item_style_color_id integer NOT NULL
);


--
-- TOC entry 598 (class 1259 OID 865740)
-- Name: items_addonitemstyletype_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_addonitemstyletype_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11578 (class 0 OID 0)
-- Dependencies: 598
-- Name: items_addonitemstyletype_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_addonitemstyletype_id_seq OWNED BY public.items_addonitemstyletype.id;


--
-- TOC entry 408 (class 1259 OID 106614)
-- Name: items_categorydata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_categorydata (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    category character varying(255) NOT NULL,
    subcategory character varying(100) NOT NULL,
    weight_oz numeric(4,1)
);


--
-- TOC entry 409 (class 1259 OID 106617)
-- Name: items_categorydata_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_categorydata_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11579 (class 0 OID 0)
-- Dependencies: 409
-- Name: items_categorydata_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_categorydata_id_seq OWNED BY public.items_categorydata.id;


--
-- TOC entry 1253 (class 1259 OID 5181688)
-- Name: items_checkoutrecommendation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_checkoutrecommendation (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    slot_id integer NOT NULL,
    style_color_id integer NOT NULL
);


--
-- TOC entry 1252 (class 1259 OID 5181686)
-- Name: items_checkoutrecommendation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_checkoutrecommendation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11580 (class 0 OID 0)
-- Dependencies: 1252
-- Name: items_checkoutrecommendation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_checkoutrecommendation_id_seq OWNED BY public.items_checkoutrecommendation.id;


--
-- TOC entry 1251 (class 1259 OID 5181680)
-- Name: items_checkoutrecommendationslot; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_checkoutrecommendationslot (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255) NOT NULL,
    active boolean NOT NULL,
    max_recommendations smallint NOT NULL,
    show_similar_styles boolean NOT NULL,
    "order" smallint NOT NULL
);


--
-- TOC entry 1250 (class 1259 OID 5181678)
-- Name: items_checkoutrecommendationslot_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_checkoutrecommendationslot_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11581 (class 0 OID 0)
-- Dependencies: 1250
-- Name: items_checkoutrecommendationslot_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_checkoutrecommendationslot_id_seq OWNED BY public.items_checkoutrecommendationslot.id;


--
-- TOC entry 410 (class 1259 OID 106619)
-- Name: items_condition; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_condition (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    key character varying(50) NOT NULL,
    condition_group_id integer NOT NULL,
    "values" character varying(50)[] NOT NULL
);


--
-- TOC entry 411 (class 1259 OID 106625)
-- Name: items_condition_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_condition_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11582 (class 0 OID 0)
-- Dependencies: 411
-- Name: items_condition_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_condition_id_seq OWNED BY public.items_condition.id;


--
-- TOC entry 412 (class 1259 OID 106627)
-- Name: items_conditiongroup; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_conditiongroup (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    style_color_section_id integer NOT NULL
);


--
-- TOC entry 413 (class 1259 OID 106630)
-- Name: items_conditiongroup_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_conditiongroup_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11583 (class 0 OID 0)
-- Dependencies: 413
-- Name: items_conditiongroup_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_conditiongroup_id_seq OWNED BY public.items_conditiongroup.id;


--
-- TOC entry 1723 (class 1259 OID 6001365)
-- Name: items_functionalissue; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_functionalissue (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    issue character varying(255) NOT NULL,
    qc_feedback_id integer NOT NULL
);


--
-- TOC entry 1722 (class 1259 OID 6001363)
-- Name: items_functionalissue_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_functionalissue_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11584 (class 0 OID 0)
-- Dependencies: 1722
-- Name: items_functionalissue_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_functionalissue_id_seq OWNED BY public.items_functionalissue.id;


--
-- TOC entry 304 (class 1259 OID 106185)
-- Name: items_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_item (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    status character varying(255) NOT NULL,
    legacy_sku integer,
    type_id integer NOT NULL,
    price_paid numeric(9,2) NOT NULL,
    notes text NOT NULL,
    turns integer NOT NULL,
    vendor character varying(50) NOT NULL,
    discount_bump smallint NOT NULL,
    discount_override smallint,
    status_detail character varying(255) NOT NULL,
    received_by_id integer,
    uuid uuid NOT NULL,
    price_sold numeric(9,2),
    datetime_available timestamp with time zone,
    barcode_id integer,
    removed_by_id integer,
    retail_location_id integer,
    audit_required boolean NOT NULL,
    near_damaged boolean NOT NULL,
    sales_tax_paid numeric(9,2),
    shipping_paid numeric(9,2),
    vendor_return_date timestamp with time zone,
    is_final_sale boolean NOT NULL,
    purchase_order_str character varying(256),
    epc character varying(75),
    rack_location_id integer,
    most_recently_available timestamp with time zone,
    is_rebuy boolean NOT NULL,
    purchase_order_id bigint,
    purchase_order_extra_item boolean NOT NULL,
    upcycled boolean NOT NULL,
    issue_notes text NOT NULL,
    most_recently_passed_qc_at timestamp with time zone,
    most_recently_received_at timestamp with time zone,
    most_recent_rack_location_id integer
);


--
-- TOC entry 414 (class 1259 OID 106632)
-- Name: items_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11585 (class 0 OID 0)
-- Dependencies: 414
-- Name: items_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_item_id_seq OWNED BY public.items_item.id;


--
-- TOC entry 310 (class 1259 OID 106249)
-- Name: items_itemevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemevent (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    event character varying(255) NOT NULL,
    item_id integer NOT NULL,
    details text NOT NULL,
    created_by_id integer,
    source character varying(50)
);


--
-- TOC entry 415 (class 1259 OID 106642)
-- Name: items_itemevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemevent_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11586 (class 0 OID 0)
-- Dependencies: 415
-- Name: items_itemevent_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemevent_id_seq OWNED BY public.items_itemevent.id;


--
-- TOC entry 311 (class 1259 OID 106259)
-- Name: items_itemfeedback; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemfeedback (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    feedback_text text NOT NULL,
    client_id integer NOT NULL,
    item_id integer NOT NULL,
    itemtype_id integer NOT NULL,
    fit_rating_bust character varying(50) NOT NULL,
    fit_rating_hips character varying(50) NOT NULL,
    fit_rating_length character varying(50) NOT NULL,
    fit_rating_rear character varying(50) NOT NULL,
    fit_rating_shoulders character varying(50) NOT NULL,
    fit_rating_waist character varying(50) NOT NULL,
    n_wears character varying(50) NOT NULL,
    overall_rating character varying(50) NOT NULL,
    style_rating_color character varying(50) NOT NULL,
    style_rating_fabric character varying(50) NOT NULL,
    style_rating_pattern character varying(50) NOT NULL,
    style_rating_quality character varying(50) NOT NULL,
    style_rating_silhouette character varying(50) NOT NULL,
    feedback_text_displayable boolean NOT NULL,
    damaged boolean,
    fit_rating character varying(50) NOT NULL,
    fit_rating_bust_reason character varying(20) NOT NULL,
    fit_rating_hips_reason character varying(20) NOT NULL,
    fit_rating_length_reason character varying(20) NOT NULL,
    fit_rating_rear_reason character varying(20) NOT NULL,
    fit_rating_shoulders_reason character varying(20) NOT NULL,
    fit_rating_waist_reason character varying(20) NOT NULL,
    style_rating character varying(50) NOT NULL,
    worn boolean,
    quality_feedback_text text NOT NULL,
    entered_by_staff boolean NOT NULL,
    overall_star_rating integer,
    sizing_rating integer,
    expert_review boolean NOT NULL,
    maternity_friendly boolean,
    fit_rating_made_it_work text,
    n_wears_description character varying(50) NOT NULL,
    quality_condition_broken_zipper boolean,
    quality_condition_buttons_falling_off boolean,
    quality_condition_odors boolean,
    quality_condition_other boolean,
    quality_condition_pilling boolean,
    quality_condition_shrunken boolean,
    quality_condition_stains boolean,
    quality_condition_stretched_out boolean,
    quality_condition_torn_ripped boolean,
    quality_location_bust boolean,
    quality_location_hips boolean,
    quality_location_rear boolean,
    quality_location_shoulder boolean,
    quality_location_sleeves boolean,
    quality_location_waist boolean,
    quality_missing_item_belt boolean,
    quality_missing_item_hood boolean,
    quality_missing_item_slip boolean,
    quality_condition_wrinkled boolean
);


--
-- TOC entry 416 (class 1259 OID 106644)
-- Name: items_itemfeedback_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemfeedback_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11587 (class 0 OID 0)
-- Dependencies: 416
-- Name: items_itemfeedback_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemfeedback_id_seq OWNED BY public.items_itemfeedback.id;


--
-- TOC entry 650 (class 1259 OID 1298630)
-- Name: items_itemfeedback_system_tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemfeedback_system_tags (
    id integer NOT NULL,
    itemfeedback_id integer NOT NULL,
    systemtag_id integer NOT NULL
);


--
-- TOC entry 649 (class 1259 OID 1298628)
-- Name: items_itemfeedback_system_tags_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemfeedback_system_tags_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11588 (class 0 OID 0)
-- Dependencies: 649
-- Name: items_itemfeedback_system_tags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemfeedback_system_tags_id_seq OWNED BY public.items_itemfeedback_system_tags.id;


--
-- TOC entry 417 (class 1259 OID 106646)
-- Name: items_itemfeedbackphoto; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemfeedbackphoto (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    preprocessed_url character varying(255) NOT NULL,
    url character varying(255) NOT NULL,
    item_feedback_id integer NOT NULL,
    approved boolean NOT NULL,
    processed boolean NOT NULL,
    client_id integer NOT NULL
);


--
-- TOC entry 418 (class 1259 OID 106652)
-- Name: items_itemfeedbackphoto_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemfeedbackphoto_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11589 (class 0 OID 0)
-- Dependencies: 418
-- Name: items_itemfeedbackphoto_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemfeedbackphoto_id_seq OWNED BY public.items_itemfeedbackphoto.id;


--
-- TOC entry 753 (class 1259 OID 1489656)
-- Name: items_itemfeedbackrating; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemfeedbackrating (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    rating integer NOT NULL,
    client_id integer NOT NULL,
    item_feedback_id integer NOT NULL
);


--
-- TOC entry 752 (class 1259 OID 1489654)
-- Name: items_itemfeedbackrating_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemfeedbackrating_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11590 (class 0 OID 0)
-- Dependencies: 752
-- Name: items_itemfeedbackrating_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemfeedbackrating_id_seq OWNED BY public.items_itemfeedbackrating.id;


--
-- TOC entry 419 (class 1259 OID 106654)
-- Name: items_itemfit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemfit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11591 (class 0 OID 0)
-- Dependencies: 419
-- Name: items_itemfit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemfit_id_seq OWNED BY public.items_itemfit.id;


--
-- TOC entry 1682 (class 1259 OID 5742390)
-- Name: items_itemoccasiontag; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemoccasiontag (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    tag character varying(100) NOT NULL,
    short_description character varying(100) NOT NULL,
    long_description text
);


--
-- TOC entry 1681 (class 1259 OID 5742388)
-- Name: items_itemoccasiontag_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemoccasiontag_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11592 (class 0 OID 0)
-- Dependencies: 1681
-- Name: items_itemoccasiontag_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemoccasiontag_id_seq OWNED BY public.items_itemoccasiontag.id;


--
-- TOC entry 548 (class 1259 OID 320796)
-- Name: items_itemsale; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemsale (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255) NOT NULL,
    display_name character varying(255) NOT NULL,
    start timestamp with time zone,
    "end" timestamp with time zone,
    active boolean NOT NULL,
    item_value_price_tier_list numeric(9,2)[] NOT NULL,
    item_min_discount smallint NOT NULL,
    item_max_discount smallint NOT NULL,
    item_turns_max smallint NOT NULL,
    item_turns_min smallint NOT NULL,
    item_turns_discount smallint NOT NULL,
    stylecolor_low_rating_discount smallint NOT NULL,
    stylecolor_low_rating_max double precision NOT NULL,
    stylecolor_low_rating_turns_min smallint NOT NULL,
    stylecolor_season_discount smallint NOT NULL,
    item_value_per_price_tier_discount smallint NOT NULL,
    base_sale boolean NOT NULL,
    homepage_message character varying(255),
    homepage_message_html character varying(255),
    item_promo_duration_discount smallint NOT NULL,
    item_promo_duration_max_hold_days smallint NOT NULL,
    item_promo_duration_min_hold_days smallint NOT NULL,
    item_promo_duration_min_turns smallint NOT NULL,
    item_promo_neardamaged_discount smallint NOT NULL,
    stylecolor_underperforming_discount smallint NOT NULL,
    stylecolor_underperforming_price_min numeric(9,2) NOT NULL,
    item_value_default numeric(9,2) NOT NULL,
    item_value_price_paid_multiplier double precision NOT NULL,
    item_near_damaged_discount smallint NOT NULL,
    item_old_days_min smallint NOT NULL,
    item_old_discount smallint NOT NULL,
    item_promo_old_discount smallint NOT NULL,
    item_promo_shipped_days smallint NOT NULL,
    item_promo_turns_discount smallint NOT NULL,
    item_promo_turns_min smallint NOT NULL,
    item_promo_valid_days smallint NOT NULL,
    stylecolor_rating_count_min smallint NOT NULL,
    item_promo_low_rating_discount smallint NOT NULL,
    item_promo_late_return_enabled boolean NOT NULL,
    promo_code_message character varying(255),
    stylecolor_high_rating_discount smallint NOT NULL,
    stylecolor_high_rating_min double precision NOT NULL
);


--
-- TOC entry 1663 (class 1259 OID 5734320)
-- Name: items_itemsale_brands; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemsale_brands (
    id integer NOT NULL,
    itemsale_id integer NOT NULL,
    brand_id integer NOT NULL
);


--
-- TOC entry 1662 (class 1259 OID 5734318)
-- Name: items_itemsale_brands_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemsale_brands_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11593 (class 0 OID 0)
-- Dependencies: 1662
-- Name: items_itemsale_brands_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemsale_brands_id_seq OWNED BY public.items_itemsale_brands.id;


--
-- TOC entry 1767 (class 1259 OID 6015293)
-- Name: items_itemsale_eligible_plan_tiers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemsale_eligible_plan_tiers (
    id integer NOT NULL,
    itemsale_id integer NOT NULL,
    plantier_id integer NOT NULL
);


--
-- TOC entry 1766 (class 1259 OID 6015291)
-- Name: items_itemsale_eligible_plan_tiers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_itemsale_eligible_plan_tiers ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_itemsale_eligible_plan_tiers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 547 (class 1259 OID 320794)
-- Name: items_itemsale_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemsale_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11594 (class 0 OID 0)
-- Dependencies: 547
-- Name: items_itemsale_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemsale_id_seq OWNED BY public.items_itemsale.id;


--
-- TOC entry 1665 (class 1259 OID 5734328)
-- Name: items_itemsalecategory; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemsalecategory (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    category character varying(255),
    sale_id integer NOT NULL,
    brand_id integer,
    max_star_rating numeric(3,2),
    seasonality_cold boolean,
    seasonality_hot boolean,
    subcategory character varying(255)
);


--
-- TOC entry 1664 (class 1259 OID 5734326)
-- Name: items_itemsalecategory_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemsalecategory_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11595 (class 0 OID 0)
-- Dependencies: 1664
-- Name: items_itemsalecategory_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemsalecategory_id_seq OWNED BY public.items_itemsalecategory.id;


--
-- TOC entry 1691 (class 1259 OID 5748578)
-- Name: items_itemshopifyrecord; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemshopifyrecord (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    shopify_product_id character varying(100) NOT NULL,
    shopify_product_variant_id character varying(100) NOT NULL,
    item_id integer NOT NULL
);


--
-- TOC entry 1690 (class 1259 OID 5748576)
-- Name: items_itemshopifyrecord_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemshopifyrecord_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11596 (class 0 OID 0)
-- Dependencies: 1690
-- Name: items_itemshopifyrecord_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemshopifyrecord_id_seq OWNED BY public.items_itemshopifyrecord.id;


--
-- TOC entry 307 (class 1259 OID 106207)
-- Name: items_itemtype; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_itemtype (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    true_size character varying(50) NOT NULL,
    armoire_size character varying(50) NOT NULL,
    style_color_id integer NOT NULL
);


--
-- TOC entry 420 (class 1259 OID 106664)
-- Name: items_itemtype_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_itemtype_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11597 (class 0 OID 0)
-- Dependencies: 420
-- Name: items_itemtype_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_itemtype_id_seq OWNED BY public.items_itemtype.id;


--
-- TOC entry 1721 (class 1259 OID 6001357)
-- Name: items_missingattachment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_missingattachment (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    attachment character varying(255) NOT NULL,
    qc_feedback_id integer NOT NULL
);


--
-- TOC entry 1720 (class 1259 OID 6001355)
-- Name: items_missingattachment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_missingattachment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11598 (class 0 OID 0)
-- Dependencies: 1720
-- Name: items_missingattachment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_missingattachment_id_seq OWNED BY public.items_missingattachment.id;


--
-- TOC entry 1719 (class 1259 OID 6001349)
-- Name: items_odor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_odor (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    location character varying(255) NOT NULL,
    qc_feedback_id integer NOT NULL
);


--
-- TOC entry 1718 (class 1259 OID 6001347)
-- Name: items_odor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_odor_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11599 (class 0 OID 0)
-- Dependencies: 1718
-- Name: items_odor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_odor_id_seq OWNED BY public.items_odor.id;


--
-- TOC entry 654 (class 1259 OID 1381497)
-- Name: items_prebuystylecolor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_prebuystylecolor (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255) NOT NULL,
    category character varying(255) NOT NULL,
    subcategory character varying(100) NOT NULL,
    color character varying(50) NOT NULL,
    active boolean NOT NULL,
    expiration timestamp with time zone,
    brand_id integer,
    purchased_style_color_id integer,
    available_in_maternity_or_nursing boolean NOT NULL,
    available_in_plus_sizes boolean NOT NULL,
    available_in_standard_sizes boolean NOT NULL,
    occasion_athleisure boolean,
    occasion_casual boolean,
    occasion_night_out boolean,
    occasion_special_event boolean NOT NULL,
    occasion_vacation boolean NOT NULL,
    occasion_work boolean NOT NULL,
    purchase_url character varying(255),
    added_by_id integer,
    vendor_deprecated character varying(255),
    vendor_id integer,
    occasion_event_cocktail boolean,
    occasion_event_daytime boolean,
    occasion_event_evening boolean,
    occasion_work_casual boolean,
    occasion_work_formal boolean
);


--
-- TOC entry 653 (class 1259 OID 1381495)
-- Name: items_prebuystylecolor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_prebuystylecolor_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11600 (class 0 OID 0)
-- Dependencies: 653
-- Name: items_prebuystylecolor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_prebuystylecolor_id_seq OWNED BY public.items_prebuystylecolor.id;


--
-- TOC entry 658 (class 1259 OID 1381524)
-- Name: items_prebuystylecolorimage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_prebuystylecolorimage (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    preprocessed_url character varying(255) NOT NULL,
    processed boolean NOT NULL,
    prebuy_style_color_id integer NOT NULL
);


--
-- TOC entry 657 (class 1259 OID 1381522)
-- Name: items_prebuystylecolorimage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_prebuystylecolorimage_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11601 (class 0 OID 0)
-- Dependencies: 657
-- Name: items_prebuystylecolorimage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_prebuystylecolorimage_id_seq OWNED BY public.items_prebuystylecolorimage.id;


--
-- TOC entry 1689 (class 1259 OID 5748178)
-- Name: items_prebuystylecolorpdf; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_prebuystylecolorpdf (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    prebuy_style_color_id integer NOT NULL
);


--
-- TOC entry 1688 (class 1259 OID 5748176)
-- Name: items_prebuystylecolorpdf_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_prebuystylecolorpdf_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11602 (class 0 OID 0)
-- Dependencies: 1688
-- Name: items_prebuystylecolorpdf_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_prebuystylecolorpdf_id_seq OWNED BY public.items_prebuystylecolorpdf.id;


--
-- TOC entry 656 (class 1259 OID 1381516)
-- Name: items_prebuystylecolorrating; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_prebuystylecolorrating (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    rating smallint NOT NULL,
    client_id integer NOT NULL,
    prebuy_style_color_id integer NOT NULL
);


--
-- TOC entry 655 (class 1259 OID 1381514)
-- Name: items_prebuystylecolorrating_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_prebuystylecolorrating_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11603 (class 0 OID 0)
-- Dependencies: 655
-- Name: items_prebuystylecolorrating_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_prebuystylecolorrating_id_seq OWNED BY public.items_prebuystylecolorrating.id;


--
-- TOC entry 1715 (class 1259 OID 6001330)
-- Name: items_qcfeedback; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_qcfeedback (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    cleaner character varying(255) NOT NULL,
    cleaning_retries integer NOT NULL,
    wear_and_tear character varying(255) NOT NULL,
    status character varying(255) NOT NULL,
    status_detail character varying(255) NOT NULL,
    item_id integer NOT NULL
);


--
-- TOC entry 1714 (class 1259 OID 6001328)
-- Name: items_qcfeedback_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_qcfeedback_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11604 (class 0 OID 0)
-- Dependencies: 1714
-- Name: items_qcfeedback_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_qcfeedback_id_seq OWNED BY public.items_qcfeedback.id;


--
-- TOC entry 933 (class 1259 OID 2448646)
-- Name: items_rack; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_rack (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(64) NOT NULL,
    row_id integer
);


--
-- TOC entry 932 (class 1259 OID 2448644)
-- Name: items_rack_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_rack_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11605 (class 0 OID 0)
-- Dependencies: 932
-- Name: items_rack_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_rack_id_seq OWNED BY public.items_rack.id;


--
-- TOC entry 935 (class 1259 OID 2448656)
-- Name: items_racklocation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_racklocation (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(64) NOT NULL,
    rack_id integer NOT NULL,
    epc character varying(75)
);


--
-- TOC entry 934 (class 1259 OID 2448654)
-- Name: items_racklocation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_racklocation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11606 (class 0 OID 0)
-- Dependencies: 934
-- Name: items_racklocation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_racklocation_id_seq OWNED BY public.items_racklocation.id;


--
-- TOC entry 1769 (class 1259 OID 6017031)
-- Name: items_reviewsummaryjob; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_reviewsummaryjob (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    input_bucket character varying(255),
    input_key character varying(255),
    output_bucket character varying(255),
    output_key character varying(255),
    import_started timestamp with time zone,
    import_complete timestamp with time zone,
    import_ignored timestamp with time zone,
    styles_for_summary smallint NOT NULL,
    ignore_reason character varying(255),
    import_json_errors smallint,
    import_other_errors smallint,
    import_success smallint,
    openai_batch_id character varying(255)
);


--
-- TOC entry 1768 (class 1259 OID 6017029)
-- Name: items_reviewsummaryjob_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_reviewsummaryjob ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_reviewsummaryjob_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1693 (class 1259 OID 5749042)
-- Name: items_row; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_row (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(64) NOT NULL
);


--
-- TOC entry 1692 (class 1259 OID 5749040)
-- Name: items_row_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_row_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11607 (class 0 OID 0)
-- Dependencies: 1692
-- Name: items_row_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_row_id_seq OWNED BY public.items_row.id;


--
-- TOC entry 1697 (class 1259 OID 5751087)
-- Name: items_sizeratingssummary; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_sizeratingssummary (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    reviewer_size character varying(50) NOT NULL,
    avg_rating double precision NOT NULL,
    num_ratings integer,
    style_color_id integer NOT NULL
);


--
-- TOC entry 1696 (class 1259 OID 5751085)
-- Name: items_sizeratingssummary_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_sizeratingssummary_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11608 (class 0 OID 0)
-- Dependencies: 1696
-- Name: items_sizeratingssummary_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_sizeratingssummary_id_seq OWNED BY public.items_sizeratingssummary.id;


--
-- TOC entry 1717 (class 1259 OID 6001341)
-- Name: items_stain; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stain (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    front boolean,
    outside boolean,
    location character varying(255) NOT NULL,
    qc_feedback_id integer NOT NULL
);


--
-- TOC entry 1716 (class 1259 OID 6001339)
-- Name: items_stain_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stain_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11609 (class 0 OID 0)
-- Dependencies: 1716
-- Name: items_stain_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stain_id_seq OWNED BY public.items_stain.id;


--
-- TOC entry 308 (class 1259 OID 106210)
-- Name: items_style; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_style (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255) NOT NULL,
    full_name character varying(255) NOT NULL,
    "VPN" character varying(50) NOT NULL,
    department character varying(100) NOT NULL,
    category character varying(255) NOT NULL,
    subcategory character varying(100) NOT NULL,
    bottom_length character varying(50) NOT NULL,
    inseam numeric(5,1),
    sleeve_type character varying(50) NOT NULL,
    fit character varying(50) NOT NULL,
    fit_type character varying(50) NOT NULL,
    material character varying(50) NOT NULL,
    neckline character varying(50) NOT NULL,
    has_belt boolean,
    contains_animal boolean,
    requires_strapless_bra boolean,
    machine_wash boolean,
    revealing boolean,
    first_trimester boolean,
    second_trimester boolean,
    third_trimester boolean,
    nursing_friendly boolean,
    key_item boolean,
    retail_price numeric(9,2) NOT NULL,
    styling character varying(50) NOT NULL,
    brand_id integer NOT NULL,
    has_pockets boolean,
    has_slip boolean,
    maternity boolean NOT NULL,
    maternity_friendly boolean,
    rise numeric(5,1),
    handmade_garment boolean,
    inseam_2 numeric(5,1),
    inseam_3 numeric(5,1),
    bra_type character varying(50) NOT NULL,
    contains_wool boolean,
    reveals_midsection boolean,
    rise_type character varying(50) NOT NULL,
    sleeve_length character varying(50) NOT NULL
);


--
-- TOC entry 421 (class 1259 OID 106678)
-- Name: items_style_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_style_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11610 (class 0 OID 0)
-- Dependencies: 421
-- Name: items_style_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_style_id_seq OWNED BY public.items_style.id;


--
-- TOC entry 309 (class 1259 OID 106216)
-- Name: items_stylecolor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolor (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    color character varying(50) NOT NULL,
    pattern character varying(50) NOT NULL,
    img_link character varying(255) NOT NULL,
    discount_bump smallint NOT NULL,
    occasion_business_casual boolean,
    occasion_business_formal boolean,
    occasion_weekend_casual boolean,
    occasion_drinks boolean,
    occasion_date boolean,
    occasion_event boolean,
    style_id integer NOT NULL,
    vendor_color character varying(50) NOT NULL,
    image_approval_skipped boolean NOT NULL,
    images_approved boolean NOT NULL,
    image_link character varying(255) NOT NULL,
    upcycled boolean NOT NULL,
    occasion_athleisure boolean,
    occasion_casual boolean,
    occasion_night_out boolean,
    occasion_special_event boolean,
    occasion_vacation boolean,
    occasion_work boolean,
    do_not_rebuy boolean NOT NULL,
    model_size_caption character varying(64) NOT NULL,
    underperforming boolean NOT NULL,
    first_available timestamp with time zone,
    ugc_image_count smallint NOT NULL,
    destroyed_denim boolean,
    occasion_event_cocktail boolean,
    occasion_event_daytime boolean,
    occasion_event_evening boolean,
    occasion_work_casual boolean,
    occasion_work_formal boolean,
    seasonality_any boolean NOT NULL,
    seasonality_cold boolean NOT NULL,
    seasonality_hot boolean NOT NULL,
    taxonomy_migration boolean,
    wash character varying(50) NOT NULL,
    meets_style_bar boolean,
    style_bar_notes text NOT NULL,
    belt_removed boolean,
    pattern_variation boolean,
    new_stock_unavailable boolean,
    discount_override smallint,
    watch boolean NOT NULL,
    novelty character varying(50) NOT NULL
);


--
-- TOC entry 422 (class 1259 OID 106680)
-- Name: items_stylecolor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stylecolor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11611 (class 0 OID 0)
-- Dependencies: 422
-- Name: items_stylecolor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stylecolor_id_seq OWNED BY public.items_stylecolor.id;


--
-- TOC entry 423 (class 1259 OID 106687)
-- Name: items_stylecolorcollection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolorcollection (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    created_by_id integer NOT NULL,
    style_color_section_id integer NOT NULL
);


--
-- TOC entry 612 (class 1259 OID 1151637)
-- Name: items_stylecolorcollection_excluded_style_colors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolorcollection_excluded_style_colors (
    id integer NOT NULL,
    stylecolorcollection_id integer NOT NULL,
    stylecolor_id integer NOT NULL
);


--
-- TOC entry 611 (class 1259 OID 1151635)
-- Name: items_stylecolorcollection_excluded_style_colors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stylecolorcollection_excluded_style_colors_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11612 (class 0 OID 0)
-- Dependencies: 611
-- Name: items_stylecolorcollection_excluded_style_colors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stylecolorcollection_excluded_style_colors_id_seq OWNED BY public.items_stylecolorcollection_excluded_style_colors.id;


--
-- TOC entry 1743 (class 1259 OID 6011625)
-- Name: items_stylecolorcollection_highlighted_style_colors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolorcollection_highlighted_style_colors (
    id integer NOT NULL,
    stylecolorcollection_id integer NOT NULL,
    stylecolor_id integer NOT NULL
);


--
-- TOC entry 1742 (class 1259 OID 6011623)
-- Name: items_stylecolorcollection_highlighted_style_colors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylecolorcollection_highlighted_style_colors ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylecolorcollection_highlighted_style_colors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 424 (class 1259 OID 106690)
-- Name: items_stylecolorcollection_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stylecolorcollection_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11613 (class 0 OID 0)
-- Dependencies: 424
-- Name: items_stylecolorcollection_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stylecolorcollection_id_seq OWNED BY public.items_stylecolorcollection.id;


--
-- TOC entry 425 (class 1259 OID 106692)
-- Name: items_stylecolorcollection_style_colors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolorcollection_style_colors (
    id integer NOT NULL,
    stylecolorcollection_id integer NOT NULL,
    stylecolor_id integer NOT NULL
);


--
-- TOC entry 426 (class 1259 OID 106695)
-- Name: items_stylecolorcollection_style_colors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stylecolorcollection_style_colors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11614 (class 0 OID 0)
-- Dependencies: 426
-- Name: items_stylecolorcollection_style_colors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stylecolorcollection_style_colors_id_seq OWNED BY public.items_stylecolorcollection_style_colors.id;


--
-- TOC entry 314 (class 1259 OID 106277)
-- Name: items_stylecolorimage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolorimage (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    type character varying(1) NOT NULL,
    preprocessed_url character varying(255) NOT NULL,
    processed boolean NOT NULL,
    variation smallint NOT NULL,
    created_in_production boolean NOT NULL,
    style_color_id integer NOT NULL,
    version smallint NOT NULL,
    model_size_caption character varying(64) NOT NULL,
    height integer,
    is_43_aspect_ratio boolean NOT NULL,
    is_high_resolution boolean NOT NULL,
    last_quality_scan timestamp with time zone,
    missing_original_image boolean NOT NULL,
    width integer,
    CONSTRAINT items_stylecolorimage_variation_check CHECK ((variation >= 0)),
    CONSTRAINT items_stylecolorimage_version_check CHECK ((version >= 0))
);


--
-- TOC entry 427 (class 1259 OID 106697)
-- Name: items_stylecolorimage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stylecolorimage_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11615 (class 0 OID 0)
-- Dependencies: 427
-- Name: items_stylecolorimage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stylecolorimage_id_seq OWNED BY public.items_stylecolorimage.id;


--
-- TOC entry 315 (class 1259 OID 106286)
-- Name: items_stylecolorlike; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolorlike (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    liked smallint NOT NULL,
    source character varying(50) NOT NULL,
    client_id integer NOT NULL,
    style_color_id integer NOT NULL,
    source_id integer
);


--
-- TOC entry 428 (class 1259 OID 106699)
-- Name: items_stylecolorlike_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stylecolorlike_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11616 (class 0 OID 0)
-- Dependencies: 428
-- Name: items_stylecolorlike_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stylecolorlike_id_seq OWNED BY public.items_stylecolorlike.id;


--
-- TOC entry 583 (class 1259 OID 657521)
-- Name: items_stylecolormergeevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolormergeevent (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    from_id integer NOT NULL,
    to_id integer NOT NULL,
    details text NOT NULL
);


--
-- TOC entry 582 (class 1259 OID 657519)
-- Name: items_stylecolormergeevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stylecolormergeevent_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11617 (class 0 OID 0)
-- Dependencies: 582
-- Name: items_stylecolormergeevent_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stylecolormergeevent_id_seq OWNED BY public.items_stylecolormergeevent.id;


--
-- TOC entry 429 (class 1259 OID 106701)
-- Name: items_stylecolorsection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolorsection (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255) NOT NULL,
    description text NOT NULL,
    source character varying(50) NOT NULL,
    active boolean NOT NULL,
    start_at timestamp with time zone,
    end_at timestamp with time zone,
    created_by_id integer,
    slot integer NOT NULL,
    new_members_only boolean NOT NULL,
    subtitle text NOT NULL,
    banner_image_url character varying(255) NOT NULL,
    member_collection_id integer,
    employee_only boolean NOT NULL,
    location character varying(50) NOT NULL
);


--
-- TOC entry 430 (class 1259 OID 106707)
-- Name: items_stylecolorsection_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stylecolorsection_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11618 (class 0 OID 0)
-- Dependencies: 430
-- Name: items_stylecolorsection_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stylecolorsection_id_seq OWNED BY public.items_stylecolorsection.id;


--
-- TOC entry 1759 (class 1259 OID 6013242)
-- Name: items_stylecolorstats; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylecolorstats (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    avg_star_rating double precision NOT NULL,
    num_star_ratings integer NOT NULL,
    avg_style_star_rating double precision NOT NULL,
    num_style_star_ratings integer NOT NULL,
    likes integer NOT NULL,
    style_color_id integer NOT NULL,
    total_circulating integer NOT NULL
);


--
-- TOC entry 1758 (class 1259 OID 6013240)
-- Name: items_stylecolorstats_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylecolorstats ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylecolorstats_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1152 (class 1259 OID 4588210)
-- Name: items_stylematerial; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylematerial (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(50) NOT NULL,
    percentage smallint,
    style_id integer
);


--
-- TOC entry 1151 (class 1259 OID 4588208)
-- Name: items_stylematerial_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.items_stylematerial_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11619 (class 0 OID 0)
-- Dependencies: 1151
-- Name: items_stylematerial_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.items_stylematerial_id_seq OWNED BY public.items_stylematerial.id;


--
-- TOC entry 1771 (class 1259 OID 6017041)
-- Name: items_stylereviewattribute; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylereviewattribute (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    attribute character varying(50) NOT NULL
);


--
-- TOC entry 1770 (class 1259 OID 6017039)
-- Name: items_stylereviewattribute_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylereviewattribute ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylereviewattribute_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1785 (class 1259 OID 6017098)
-- Name: items_stylereviewfeedbackoccasion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylereviewfeedbackoccasion (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    occasion_id integer NOT NULL,
    style_review_summary_id integer NOT NULL
);


--
-- TOC entry 1787 (class 1259 OID 6017105)
-- Name: items_stylereviewfeedbackoccasion_feedbacks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylereviewfeedbackoccasion_feedbacks (
    id integer NOT NULL,
    stylereviewfeedbackoccasion_id integer NOT NULL,
    itemfeedback_id integer NOT NULL
);


--
-- TOC entry 1786 (class 1259 OID 6017103)
-- Name: items_stylereviewfeedbackoccasion_feedbacks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylereviewfeedbackoccasion_feedbacks ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylereviewfeedbackoccasion_feedbacks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1784 (class 1259 OID 6017096)
-- Name: items_stylereviewfeedbackoccasion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylereviewfeedbackoccasion ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylereviewfeedbackoccasion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1773 (class 1259 OID 6017048)
-- Name: items_stylereviewoccasion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylereviewoccasion (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    occasion character varying(100) NOT NULL
);


--
-- TOC entry 1772 (class 1259 OID 6017046)
-- Name: items_stylereviewoccasion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylereviewoccasion ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylereviewoccasion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1775 (class 1259 OID 6017055)
-- Name: items_stylereviewssummary; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylereviewssummary (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    reviewed timestamp with time zone NOT NULL,
    summary text NOT NULL,
    overall_sentiment character varying(50) NOT NULL,
    sentiment_confidence character varying(50) NOT NULL,
    reviews_positive double precision NOT NULL,
    reviews_neutral double precision NOT NULL,
    reviews_negative double precision NOT NULL,
    cuteness_score double precision NOT NULL,
    num_reviews_at_creation smallint NOT NULL,
    style_id integer NOT NULL
);


--
-- TOC entry 1774 (class 1259 OID 6017053)
-- Name: items_stylereviewssummary_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylereviewssummary ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylereviewssummary_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1781 (class 1259 OID 6017084)
-- Name: items_stylereviewssummaryattributes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylereviewssummaryattributes (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    style_review_summary_id integer NOT NULL
);


--
-- TOC entry 1783 (class 1259 OID 6017091)
-- Name: items_stylereviewssummaryattributes_attributes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylereviewssummaryattributes_attributes (
    id integer NOT NULL,
    stylereviewssummaryattributes_id integer NOT NULL,
    stylereviewattribute_id integer NOT NULL
);


--
-- TOC entry 1782 (class 1259 OID 6017089)
-- Name: items_stylereviewssummaryattributes_attributes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylereviewssummaryattributes_attributes ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylereviewssummaryattributes_attributes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1780 (class 1259 OID 6017082)
-- Name: items_stylereviewssummaryattributes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylereviewssummaryattributes ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylereviewssummaryattributes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1777 (class 1259 OID 6017067)
-- Name: items_stylereviewsummaryqualityissue; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylereviewsummaryqualityissue (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    issue text NOT NULL,
    style_review_summary_id integer NOT NULL
);


--
-- TOC entry 1779 (class 1259 OID 6017077)
-- Name: items_stylereviewsummaryqualityissue_feedbacks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylereviewsummaryqualityissue_feedbacks (
    id integer NOT NULL,
    stylereviewsummaryqualityissue_id integer NOT NULL,
    itemfeedback_id integer NOT NULL
);


--
-- TOC entry 1778 (class 1259 OID 6017075)
-- Name: items_stylereviewsummaryqualityissue_feedbacks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylereviewsummaryqualityissue_feedbacks ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylereviewsummaryqualityissue_feedbacks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1776 (class 1259 OID 6017065)
-- Name: items_stylereviewsummaryqualityissue_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylereviewsummaryqualityissue ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylereviewsummaryqualityissue_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1791 (class 1259 OID 6021193)
-- Name: items_stylingchatbothistory; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylingchatbothistory (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    checkpoint_id text,
    client_message text NOT NULL,
    llm_message text,
    response_time integer,
    tokens_used integer,
    system_prompt_version smallint,
    client_id integer NOT NULL,
    eligible_style_colors smallint,
    more_items_available boolean,
    source_tool character varying(50),
    llm_follow_up_prompt text
);


--
-- TOC entry 1790 (class 1259 OID 6021191)
-- Name: items_stylingchatbothistory_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylingchatbothistory ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylingchatbothistory_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1793 (class 1259 OID 6021203)
-- Name: items_stylingchatbothistory_llm_recommendations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylingchatbothistory_llm_recommendations (
    id integer NOT NULL,
    stylingchatbothistory_id integer NOT NULL,
    stylecolor_id integer NOT NULL
);


--
-- TOC entry 1792 (class 1259 OID 6021201)
-- Name: items_stylingchatbothistory_llm_recommendations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylingchatbothistory_llm_recommendations ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylingchatbothistory_llm_recommendations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1799 (class 1259 OID 6021227)
-- Name: items_stylingchatbothistoryrating; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylingchatbothistoryrating (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    rating smallint,
    detail smallint,
    suggestion text,
    history_id integer NOT NULL
);


--
-- TOC entry 1798 (class 1259 OID 6021225)
-- Name: items_stylingchatbothistoryrating_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylingchatbothistoryrating ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylingchatbothistoryrating_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1795 (class 1259 OID 6021210)
-- Name: items_stylingchatbotsuggestedquery; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylingchatbotsuggestedquery (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    query text NOT NULL,
    active boolean NOT NULL
);


--
-- TOC entry 1794 (class 1259 OID 6021208)
-- Name: items_stylingchatbotsuggestedquery_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylingchatbotsuggestedquery ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylingchatbotsuggestedquery_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1797 (class 1259 OID 6021220)
-- Name: items_stylingvectordbjobhistory; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.items_stylingvectordbjobhistory (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    style_colors_count integer NOT NULL,
    deleted boolean NOT NULL,
    started timestamp with time zone,
    completed timestamp with time zone,
    "timestamp" character varying(50),
    tokens_used integer
);


--
-- TOC entry 1796 (class 1259 OID 6021218)
-- Name: items_stylingvectordbjobhistory_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.items_stylingvectordbjobhistory ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.items_stylingvectordbjobhistory_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1683 (class 1259 OID 5746279)
-- Name: knox_authtoken; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.knox_authtoken (
    digest character varying(128) NOT NULL,
    created timestamp with time zone NOT NULL,
    user_id integer NOT NULL,
    expiry timestamp with time zone,
    token_key character varying(8) NOT NULL
);


--
-- TOC entry 431 (class 1259 OID 106709)
-- Name: locations_location; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.locations_location (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    address_line1 character varying(255) NOT NULL,
    address_line2 character varying(255) NOT NULL,
    city character varying(255) NOT NULL,
    state character varying(2) NOT NULL,
    zipcode character varying(5) NOT NULL,
    related_client_id integer,
    key character varying(255),
    display_name character varying(255),
    display_order_key integer NOT NULL,
    deleted boolean NOT NULL
);


--
-- TOC entry 432 (class 1259 OID 106715)
-- Name: locations_location_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.locations_location_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11620 (class 0 OID 0)
-- Dependencies: 432
-- Name: locations_location_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.locations_location_id_seq OWNED BY public.locations_location.id;


--
-- TOC entry 433 (class 1259 OID 106717)
-- Name: locations_pickuplocation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.locations_pickuplocation (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(255) NOT NULL,
    public boolean NOT NULL,
    address_line1 character varying(255) NOT NULL,
    address_line2 character varying(255) NOT NULL,
    city character varying(255) NOT NULL,
    state character varying(2) NOT NULL,
    zipcode character varying(5) NOT NULL,
    active boolean NOT NULL,
    map_link character varying(200) NOT NULL,
    key character varying(255),
    retail boolean NOT NULL,
    pickup_ready_time timestamp with time zone
);


--
-- TOC entry 434 (class 1259 OID 106723)
-- Name: locations_pickuplocation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.locations_pickuplocation_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11621 (class 0 OID 0)
-- Dependencies: 434
-- Name: locations_pickuplocation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.locations_pickuplocation_id_seq OWNED BY public.locations_pickuplocation.id;


--
-- TOC entry 946 (class 1259 OID 2569190)
-- Name: locations_pickuplocationkiosk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.locations_pickuplocationkiosk (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(64),
    key character varying(16) NOT NULL,
    enabled boolean NOT NULL,
    registered boolean NOT NULL,
    pickup_location_id integer NOT NULL,
    device_id integer,
    log_level character varying(16),
    qrcode_file_name character varying(255),
    CONSTRAINT locations_pickuplocationkiosk_device_id_check CHECK ((device_id >= 0))
);


--
-- TOC entry 945 (class 1259 OID 2569188)
-- Name: locations_pickuplocationkiosk_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.locations_pickuplocationkiosk_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11622 (class 0 OID 0)
-- Dependencies: 945
-- Name: locations_pickuplocationkiosk_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.locations_pickuplocationkiosk_id_seq OWNED BY public.locations_pickuplocationkiosk.id;


--
-- TOC entry 948 (class 1259 OID 2569198)
-- Name: locations_pickuplocationkioskcheckin; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.locations_pickuplocationkioskcheckin (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    client_id integer NOT NULL,
    pickup_location_kiosk_id integer NOT NULL,
    invalidated boolean NOT NULL
);


--
-- TOC entry 947 (class 1259 OID 2569196)
-- Name: locations_pickuplocationkioskcheckin_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.locations_pickuplocationkioskcheckin_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11623 (class 0 OID 0)
-- Dependencies: 947
-- Name: locations_pickuplocationkioskcheckin_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.locations_pickuplocationkioskcheckin_id_seq OWNED BY public.locations_pickuplocationkioskcheckin.id;


--
-- TOC entry 1291 (class 1259 OID 5406962)
-- Name: locations_pickuplocationtiming; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.locations_pickuplocationtiming (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    day_of_week smallint NOT NULL,
    start_time time without time zone NOT NULL,
    end_time time without time zone NOT NULL,
    pickup_location_id integer NOT NULL
);


--
-- TOC entry 1290 (class 1259 OID 5406960)
-- Name: locations_pickuplocationtiming_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.locations_pickuplocationtiming_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11624 (class 0 OID 0)
-- Dependencies: 1290
-- Name: locations_pickuplocationtiming_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.locations_pickuplocationtiming_id_seq OWNED BY public.locations_pickuplocationtiming.id;


--
-- TOC entry 1788 (class 1259 OID 6020610)
-- Name: luci_user_daily_mix; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.luci_user_daily_mix (
    client_id integer NOT NULL,
    date date NOT NULL,
    tenure_bucket text NOT NULL,
    mix_id text NOT NULL
);


--
-- TOC entry 1789 (class 1259 OID 6020898)
-- Name: luci_user_daily_mix_backup; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.luci_user_daily_mix_backup (
    client_id integer,
    date date,
    tenure_bucket text,
    mix_id text
);


--
-- TOC entry 435 (class 1259 OID 106725)
-- Name: month_timestamps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.month_timestamps (
    label_year double precision,
    label_month double precision,
    label_date date,
    label_timestamp timestamp with time zone,
    cutoff_date date,
    cutoff_timestamp timestamp with time zone,
    cohort text
);


--
-- TOC entry 1687 (class 1259 OID 5746851)
-- Name: ops_opsevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ops_opsevent (
    id bigint NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    source character varying(50) NOT NULL,
    action character varying(50) NOT NULL,
    count integer NOT NULL,
    status_changed_to character varying(50),
    user_id integer NOT NULL
);


--
-- TOC entry 1686 (class 1259 OID 5746849)
-- Name: ops_opsevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ops_opsevent_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11625 (class 0 OID 0)
-- Dependencies: 1686
-- Name: ops_opsevent_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ops_opsevent_id_seq OWNED BY public.ops_opsevent.id;


--
-- TOC entry 436 (class 1259 OID 106731)
-- Name: opz_stylisttask; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.opz_stylisttask (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    task text NOT NULL,
    assigned timestamp with time zone,
    completed timestamp with time zone,
    canceled timestamp with time zone,
    client_id integer NOT NULL,
    stylist_id integer,
    started timestamp with time zone
);


--
-- TOC entry 437 (class 1259 OID 106737)
-- Name: opz_stylisttask_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.opz_stylisttask_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11626 (class 0 OID 0)
-- Dependencies: 437
-- Name: opz_stylisttask_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.opz_stylisttask_id_seq OWNED BY public.opz_stylisttask.id;


--
-- TOC entry 438 (class 1259 OID 106739)
-- Name: orders_order; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders_order (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    status character varying(255) NOT NULL,
    stripe_order_id character varying(255) NOT NULL,
    client_id integer,
    stripe_invoice_id character varying(255) NOT NULL
);


--
-- TOC entry 439 (class 1259 OID 106745)
-- Name: orders_order_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.orders_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11627 (class 0 OID 0)
-- Dependencies: 439
-- Name: orders_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.orders_order_id_seq OWNED BY public.orders_order.id;


--
-- TOC entry 440 (class 1259 OID 106747)
-- Name: orders_orderitem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders_orderitem (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    status character varying(255) NOT NULL,
    item_id integer NOT NULL,
    order_id integer NOT NULL,
    price_sold numeric(9,2) NOT NULL,
    package_id integer,
    in_possession_at_purchase boolean,
    source character varying(255)
);


--
-- TOC entry 441 (class 1259 OID 106750)
-- Name: orders_orderitem_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.orders_orderitem_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11628 (class 0 OID 0)
-- Dependencies: 441
-- Name: orders_orderitem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.orders_orderitem_id_seq OWNED BY public.orders_orderitem.id;


--
-- TOC entry 1711 (class 1259 OID 6000462)
-- Name: packages_calculatedoutboundshippingoption; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_calculatedoutboundshippingoption (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(100),
    shippo_service_level character varying(50),
    shippo_carrier_account character varying(50)
);


--
-- TOC entry 1710 (class 1259 OID 6000460)
-- Name: packages_calculatedoutboundshippingoption_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_calculatedoutboundshippingoption_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11629 (class 0 OID 0)
-- Dependencies: 1710
-- Name: packages_calculatedoutboundshippingoption_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_calculatedoutboundshippingoption_id_seq OWNED BY public.packages_calculatedoutboundshippingoption.id;


--
-- TOC entry 442 (class 1259 OID 106752)
-- Name: packages_deliveryhistory; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_deliveryhistory (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    tracking_number character varying(50) NOT NULL,
    origin_zipcode character varying(5),
    destination_zipcode character varying(5),
    shipped_via character varying(20),
    eta timestamp with time zone,
    initial_eta timestamp with time zone,
    delivery timestamp with time zone,
    scanned timestamp with time zone,
    last_status character varying(50),
    last_status_datetime timestamp with time zone
);


--
-- TOC entry 443 (class 1259 OID 106755)
-- Name: packages_deliveryhistory_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_deliveryhistory_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11630 (class 0 OID 0)
-- Dependencies: 443
-- Name: packages_deliveryhistory_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_deliveryhistory_id_seq OWNED BY public.packages_deliveryhistory.id;


--
-- TOC entry 1765 (class 1259 OID 6014885)
-- Name: packages_fedexpickuprequest; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_fedexpickuprequest (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    transaction_id character varying(100) NOT NULL,
    pickup_confirmation_code character varying(64),
    error_code character varying(100),
    client_id integer
);


--
-- TOC entry 1764 (class 1259 OID 6014883)
-- Name: packages_fedexpickuprequest_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.packages_fedexpickuprequest ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.packages_fedexpickuprequest_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1739 (class 1259 OID 6010873)
-- Name: packages_latereturncharge; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_latereturncharge (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    warned timestamp with time zone,
    charged timestamp with time zone,
    do_not_charge boolean NOT NULL,
    notes text NOT NULL,
    stripe_invoice_id character varying(64),
    client_id integer,
    initial_item_warn_count smallint NOT NULL
);


--
-- TOC entry 1738 (class 1259 OID 6010871)
-- Name: packages_latereturncharge_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.packages_latereturncharge ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.packages_latereturncharge_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 859 (class 1259 OID 1887533)
-- Name: packages_outboundshippingoption; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_outboundshippingoption (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(50) NOT NULL,
    type smallint NOT NULL,
    expedited_cutoff_hour smallint,
    fixed_price_amount integer,
    fixed_price_subsidy integer,
    calculated_price_subsidy integer,
    shippo_service_level_token character varying(50),
    shippo_carrier_account character varying(50),
    return_pickup_allowed boolean NOT NULL,
    guaranteed_delivery boolean NOT NULL,
    phone_number_required boolean NOT NULL,
    delivery_instructions_supported boolean NOT NULL,
    enabled boolean NOT NULL,
    delivery_time_hour smallint NOT NULL,
    delivery_time_minutes smallint NOT NULL,
    free_shipping_minimum integer
);


--
-- TOC entry 858 (class 1259 OID 1887531)
-- Name: packages_outboundshippingoption_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_outboundshippingoption_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11631 (class 0 OID 0)
-- Dependencies: 858
-- Name: packages_outboundshippingoption_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_outboundshippingoption_id_seq OWNED BY public.packages_outboundshippingoption.id;


--
-- TOC entry 1274 (class 1259 OID 5221529)
-- Name: packages_outboundshippingoptionnoservicedate; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_outboundshippingoptionnoservicedate (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    no_service_date date NOT NULL,
    outbound_shipping_option_id integer NOT NULL
);


--
-- TOC entry 1273 (class 1259 OID 5221527)
-- Name: packages_outboundshippingoptionnoservicedate_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_outboundshippingoptionnoservicedate_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11632 (class 0 OID 0)
-- Dependencies: 1273
-- Name: packages_outboundshippingoptionnoservicedate_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_outboundshippingoptionnoservicedate_id_seq OWNED BY public.packages_outboundshippingoptionnoservicedate.id;


--
-- TOC entry 444 (class 1259 OID 106757)
-- Name: packages_package; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_package (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    client_id integer,
    datetime_returned timestamp with time zone,
    datetime_shipped timestamp with time zone,
    returned boolean NOT NULL,
    shipped boolean NOT NULL,
    datetime_selected timestamp with time zone,
    selected boolean NOT NULL,
    item_target smallint,
    notes text NOT NULL,
    labeled boolean NOT NULL,
    shippo_outgoing_id character varying(50) NOT NULL,
    shippo_return_id character varying(50) NOT NULL,
    tracking_number_outgoing character varying(50) NOT NULL,
    tracking_number_return character varying(50) NOT NULL,
    shipped_weight numeric(4,1),
    label_generating boolean NOT NULL,
    datetime_delivered timestamp with time zone,
    delivered boolean NOT NULL,
    shipped_by_id integer,
    datetime_lost timestamp with time zone,
    lost boolean NOT NULL,
    pickup_location_override_id integer,
    shippo_manifest_id character varying(50) NOT NULL,
    datetime_labeled timestamp with time zone,
    labeled_by_id integer,
    shipped_via character varying(40),
    expedited_shipping boolean NOT NULL,
    processing boolean NOT NULL,
    processing_by_id integer,
    processed_pickup_location_id integer,
    shipped_to_location_id integer,
    marking_shipped boolean NOT NULL,
    items_weight smallint NOT NULL,
    goflyy_id character varying(50),
    datetime_processing timestamp with time zone,
    stylist_curated boolean NOT NULL,
    expedited_return_pickup boolean NOT NULL,
    goflyy_return_id character varying(50),
    outbound_shipping_choice_id integer,
    pickup_notification_sent timestamp with time zone,
    pitney_bowes_return_shipment_id character varying(50),
    datetime_reviewed timestamp with time zone,
    datetime_scanned timestamp with time zone,
    datetime_transit_out timestamp with time zone,
    reviewed timestamp with time zone,
    scanned timestamp with time zone,
    transit_out timestamp with time zone,
    reusable_bag_id integer,
    last_case_payment_deprecated timestamp with time zone,
    calculated_outbound_shipping_choice_id integer,
    validated_at timestamp with time zone,
    validated_by_id integer,
    stylist_id integer,
    moovn_id character varying(50),
    moovn_return_id character varying(50),
    pulling_resolution_needed boolean NOT NULL,
    batch_id integer,
    batch_slot smallint,
    outbound_only boolean NOT NULL,
    stylist_curation_finished boolean NOT NULL,
    stylist_curation_finished_at timestamp with time zone,
    CONSTRAINT packages_package_item_target_d605eb13_check CHECK ((item_target >= 0))
);


--
-- TOC entry 445 (class 1259 OID 106763)
-- Name: packages_package_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_package_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11633 (class 0 OID 0)
-- Dependencies: 445
-- Name: packages_package_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_package_id_seq OWNED BY public.packages_package.id;


--
-- TOC entry 446 (class 1259 OID 106765)
-- Name: packages_package_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_package_items (
    id integer NOT NULL,
    package_id integer NOT NULL,
    item_id integer NOT NULL,
    datetime_closed timestamp with time zone,
    datetime_reviewed timestamp with time zone,
    datetime_scanned timestamp with time zone,
    item_feedback_id integer,
    closed boolean NOT NULL,
    reviewed boolean NOT NULL,
    scanned boolean NOT NULL,
    source character varying(255) NOT NULL,
    source_user_id integer,
    closed_reason character varying(50) NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    source_look_id integer,
    source_section_id integer,
    "returning" boolean NOT NULL,
    returned_source character varying(50) NOT NULL,
    late_return_charge_id integer,
    datetime_late_return_start timestamp with time zone
);


--
-- TOC entry 447 (class 1259 OID 106768)
-- Name: packages_package_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_package_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11634 (class 0 OID 0)
-- Dependencies: 447
-- Name: packages_package_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_package_items_id_seq OWNED BY public.packages_package_items.id;


--
-- TOC entry 1745 (class 1259 OID 6012475)
-- Name: packages_package_items_late_return_charges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_package_items_late_return_charges (
    id integer NOT NULL,
    packageitem_id integer NOT NULL,
    latereturncharge_id integer NOT NULL
);


--
-- TOC entry 1744 (class 1259 OID 6012473)
-- Name: packages_package_items_late_return_charges_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.packages_package_items_late_return_charges ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.packages_package_items_late_return_charges_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1741 (class 1259 OID 6011596)
-- Name: packages_packagebatch; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_packagebatch (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    status character varying(255) NOT NULL,
    started_at timestamp with time zone,
    finished_at timestamp with time zone,
    total_items integer NOT NULL,
    items_mia integer NOT NULL,
    picker_id integer
);


--
-- TOC entry 1740 (class 1259 OID 6011594)
-- Name: packages_packagebatch_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.packages_packagebatch ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.packages_packagebatch_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 448 (class 1259 OID 106783)
-- Name: packages_packagegift; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_packagegift (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    gift_name character varying(50) NOT NULL,
    client_id integer,
    package_id integer
);


--
-- TOC entry 449 (class 1259 OID 106786)
-- Name: packages_packagegift_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_packagegift_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11635 (class 0 OID 0)
-- Dependencies: 449
-- Name: packages_packagegift_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_packagegift_id_seq OWNED BY public.packages_packagegift.id;


--
-- TOC entry 1163 (class 1259 OID 4826873)
-- Name: packages_packageitemreplacement; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_packageitemreplacement (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    replacement_item_style character varying(25),
    credit_awarded integer,
    bonus_item_id integer,
    client_id integer NOT NULL,
    created_by_id integer,
    replaced_item_id integer NOT NULL,
    replacement_package_item_id integer,
    surprise_item boolean
);


--
-- TOC entry 1162 (class 1259 OID 4826871)
-- Name: packages_packageitemreplacement_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_packageitemreplacement_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11636 (class 0 OID 0)
-- Dependencies: 1162
-- Name: packages_packageitemreplacement_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_packageitemreplacement_id_seq OWNED BY public.packages_packageitemreplacement.id;


--
-- TOC entry 1680 (class 1259 OID 5741292)
-- Name: packages_packageitemsurvey; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_packageitemsurvey (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    response text,
    package_item_id integer NOT NULL,
    primary_choice_id integer NOT NULL,
    secondary_choice_id integer
);


--
-- TOC entry 1679 (class 1259 OID 5741290)
-- Name: packages_packageitemsurvey_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_packageitemsurvey_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11637 (class 0 OID 0)
-- Dependencies: 1679
-- Name: packages_packageitemsurvey_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_packageitemsurvey_id_seq OWNED BY public.packages_packageitemsurvey.id;


--
-- TOC entry 1676 (class 1259 OID 5741270)
-- Name: packages_packageitemsurveyprimarychoice; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_packageitemsurveyprimarychoice (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    label character varying(255) NOT NULL,
    secondary_choices_header character varying(255),
    active boolean NOT NULL
);


--
-- TOC entry 1675 (class 1259 OID 5741268)
-- Name: packages_packageitemsurveyprimarychoice_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_packageitemsurveyprimarychoice_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11638 (class 0 OID 0)
-- Dependencies: 1675
-- Name: packages_packageitemsurveyprimarychoice_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_packageitemsurveyprimarychoice_id_seq OWNED BY public.packages_packageitemsurveyprimarychoice.id;


--
-- TOC entry 1678 (class 1259 OID 5741281)
-- Name: packages_packageitemsurveysecondarychoice; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_packageitemsurveysecondarychoice (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    entered_text text,
    active boolean NOT NULL,
    primary_choice_id integer NOT NULL,
    is_text_field boolean NOT NULL,
    label character varying(255) NOT NULL
);


--
-- TOC entry 1677 (class 1259 OID 5741279)
-- Name: packages_packageitemsurveysecondarychoice_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_packageitemsurveysecondarychoice_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11639 (class 0 OID 0)
-- Dependencies: 1677
-- Name: packages_packageitemsurveysecondarychoice_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_packageitemsurveysecondarychoice_id_seq OWNED BY public.packages_packageitemsurveysecondarychoice.id;


--
-- TOC entry 1701 (class 1259 OID 5752719)
-- Name: packages_packinglistrequest; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_packinglistrequest (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    package_count smallint NOT NULL,
    filename character varying(300),
    state character varying(100) NOT NULL,
    user_id integer NOT NULL
);


--
-- TOC entry 1700 (class 1259 OID 5752717)
-- Name: packages_packinglistrequest_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_packinglistrequest_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11640 (class 0 OID 0)
-- Dependencies: 1700
-- Name: packages_packinglistrequest_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_packinglistrequest_id_seq OWNED BY public.packages_packinglistrequest.id;


--
-- TOC entry 450 (class 1259 OID 106796)
-- Name: packages_returnpackage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_returnpackage (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    tracking_number character varying(50) NOT NULL,
    shippo_id character varying(50),
    received timestamp with time zone,
    client_id integer,
    received_by_id integer,
    pitney_bowes_service_level character varying(50),
    pitney_bowes_shipment_id character varying(50),
    in_transit timestamp with time zone,
    delivered timestamp with time zone
);


--
-- TOC entry 451 (class 1259 OID 106799)
-- Name: packages_returnpackage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_returnpackage_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11641 (class 0 OID 0)
-- Dependencies: 451
-- Name: packages_returnpackage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_returnpackage_id_seq OWNED BY public.packages_returnpackage.id;


--
-- TOC entry 452 (class 1259 OID 106801)
-- Name: packages_returnpackageitem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_returnpackageitem (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    return_package_id integer NOT NULL,
    return_package_item_id integer NOT NULL
);


--
-- TOC entry 453 (class 1259 OID 106804)
-- Name: packages_returnpackageitem_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_returnpackageitem_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11642 (class 0 OID 0)
-- Dependencies: 453
-- Name: packages_returnpackageitem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_returnpackageitem_id_seq OWNED BY public.packages_returnpackageitem.id;


--
-- TOC entry 1671 (class 1259 OID 5736284)
-- Name: packages_reusablebag; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_reusablebag (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    barcode_id character varying(255) NOT NULL,
    status character varying(255) NOT NULL
);


--
-- TOC entry 1670 (class 1259 OID 5736282)
-- Name: packages_reusablebag_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_reusablebag_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11643 (class 0 OID 0)
-- Dependencies: 1670
-- Name: packages_reusablebag_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_reusablebag_id_seq OWNED BY public.packages_reusablebag.id;


--
-- TOC entry 1673 (class 1259 OID 5736297)
-- Name: packages_reusablebagevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_reusablebagevent (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    event character varying(255) NOT NULL,
    details text NOT NULL,
    created_by_id integer NOT NULL,
    reusable_bag_id integer NOT NULL
);


--
-- TOC entry 1672 (class 1259 OID 5736295)
-- Name: packages_reusablebagevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_reusablebagevent_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11644 (class 0 OID 0)
-- Dependencies: 1672
-- Name: packages_reusablebagevent_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_reusablebagevent_id_seq OWNED BY public.packages_reusablebagevent.id;


--
-- TOC entry 454 (class 1259 OID 106806)
-- Name: packages_shippingdefaults; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_shippingdefaults (
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    zipcode character varying(5) NOT NULL,
    latitude double precision,
    longitude double precision,
    city character varying(255) NOT NULL,
    state character varying(2) NOT NULL,
    county character varying(255),
    fedex_overnight_sat_delivery_ok boolean NOT NULL,
    default_outbound_shippo_carrier_account character varying(50),
    default_outbound_shippo_service_level character varying(50),
    default_return_shippo_carrier_account character varying(50),
    default_return_shippo_service_level character varying(50)
);


--
-- TOC entry 1648 (class 1259 OID 5724900)
-- Name: packages_shippingzonemap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.packages_shippingzonemap (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    source_3zip character varying(3) NOT NULL,
    destination_zip_start character varying(5) NOT NULL,
    destination_zip_end character varying(5) NOT NULL,
    zone smallint NOT NULL
);


--
-- TOC entry 1647 (class 1259 OID 5724898)
-- Name: packages_shippingzonemap_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.packages_shippingzonemap_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11645 (class 0 OID 0)
-- Dependencies: 1647
-- Name: packages_shippingzonemap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.packages_shippingzonemap_id_seq OWNED BY public.packages_shippingzonemap.id;


--
-- TOC entry 455 (class 1259 OID 106812)
-- Name: plans_bonusitem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_bonusitem (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    consumed timestamp with time zone,
    expires timestamp with time zone,
    notes text,
    active boolean NOT NULL,
    awarded_by_id integer,
    client_id integer NOT NULL,
    consumed_by_package_id integer,
    variant character varying(64) NOT NULL,
    purchased boolean NOT NULL
);


--
-- TOC entry 456 (class 1259 OID 106818)
-- Name: plans_bonusitem_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_bonusitem_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11646 (class 0 OID 0)
-- Dependencies: 456
-- Name: plans_bonusitem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_bonusitem_id_seq OWNED BY public.plans_bonusitem.id;


--
-- TOC entry 1661 (class 1259 OID 5732849)
-- Name: plans_cancelooccharge; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_cancelooccharge (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    status character varying(64) NOT NULL,
    stripe_invoice_id character varying(64),
    client_id integer NOT NULL,
    package_item_id integer NOT NULL,
    subscription_id integer NOT NULL
);


--
-- TOC entry 1660 (class 1259 OID 5732847)
-- Name: plans_cancelooccharge_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_cancelooccharge_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11647 (class 0 OID 0)
-- Dependencies: 1660
-- Name: plans_cancelooccharge_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_cancelooccharge_id_seq OWNED BY public.plans_cancelooccharge.id;


--
-- TOC entry 608 (class 1259 OID 974877)
-- Name: plans_cancelreason; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_cancelreason (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    reason character varying(64) NOT NULL,
    detail character varying(64),
    feedback text NOT NULL,
    subscription_id integer NOT NULL,
    reason_choice_secondary_id integer,
    reason_choice_primary_id integer
);


--
-- TOC entry 607 (class 1259 OID 974875)
-- Name: plans_cancelreason_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_cancelreason_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11648 (class 0 OID 0)
-- Dependencies: 607
-- Name: plans_cancelreason_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_cancelreason_id_seq OWNED BY public.plans_cancelreason.id;


--
-- TOC entry 1667 (class 1259 OID 5735106)
-- Name: plans_cancelreasonprimary; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_cancelreasonprimary (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    reason character varying(64) NOT NULL,
    active boolean NOT NULL,
    internal boolean NOT NULL
);


--
-- TOC entry 1666 (class 1259 OID 5735104)
-- Name: plans_cancelreasonprimary_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_cancelreasonprimary_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11649 (class 0 OID 0)
-- Dependencies: 1666
-- Name: plans_cancelreasonprimary_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_cancelreasonprimary_id_seq OWNED BY public.plans_cancelreasonprimary.id;


--
-- TOC entry 1669 (class 1259 OID 5735114)
-- Name: plans_cancelreasonsecondary; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_cancelreasonsecondary (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    reason character varying(64) NOT NULL,
    active boolean NOT NULL,
    primary_reason_id integer NOT NULL,
    internal boolean NOT NULL
);


--
-- TOC entry 1668 (class 1259 OID 5735112)
-- Name: plans_cancelreasonsecondary_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_cancelreasonsecondary_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11650 (class 0 OID 0)
-- Dependencies: 1668
-- Name: plans_cancelreasonsecondary_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_cancelreasonsecondary_id_seq OWNED BY public.plans_cancelreasonsecondary.id;


--
-- TOC entry 927 (class 1259 OID 2394311)
-- Name: plans_creditbalanceadjustmentevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_creditbalanceadjustmentevent (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    description text NOT NULL,
    amount integer,
    stripe_price_id character varying(64),
    period_start timestamp with time zone,
    period_end timestamp with time zone,
    created_by_id integer,
    subscription_id integer,
    client_id integer
);


--
-- TOC entry 926 (class 1259 OID 2394309)
-- Name: plans_creditbalanceadjustmentevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_creditbalanceadjustmentevent_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11651 (class 0 OID 0)
-- Dependencies: 926
-- Name: plans_creditbalanceadjustmentevent_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_creditbalanceadjustmentevent_id_seq OWNED BY public.plans_creditbalanceadjustmentevent.id;


--
-- TOC entry 614 (class 1259 OID 1154978)
-- Name: plans_leadsource; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_leadsource (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(64) NOT NULL,
    detail text,
    rejoin boolean NOT NULL,
    utm_campaign character varying(64),
    utm_medium character varying(64),
    utm_source character varying(64),
    subscription_id integer NOT NULL
);


--
-- TOC entry 613 (class 1259 OID 1154976)
-- Name: plans_leadsource_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_leadsource_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11652 (class 0 OID 0)
-- Dependencies: 613
-- Name: plans_leadsource_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_leadsource_id_seq OWNED BY public.plans_leadsource.id;


--
-- TOC entry 457 (class 1259 OID 106820)
-- Name: plans_payment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_payment (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    stripe_invoice_id character varying(64) NOT NULL,
    stripe_charge_id character varying(64) NOT NULL,
    amount_due integer NOT NULL,
    attempted boolean NOT NULL,
    succeeded boolean NOT NULL,
    time_attempted timestamp with time zone,
    time_succeeded timestamp with time zone,
    subscription_id integer,
    refund_amount integer NOT NULL,
    refunded boolean NOT NULL,
    refunded_date timestamp with time zone,
    stripe_order_id character varying(64) NOT NULL,
    discounted boolean,
    promotion_id integer,
    tax integer
);


--
-- TOC entry 458 (class 1259 OID 106823)
-- Name: plans_payment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_payment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11653 (class 0 OID 0)
-- Dependencies: 458
-- Name: plans_payment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_payment_id_seq OWNED BY public.plans_payment.id;


--
-- TOC entry 459 (class 1259 OID 106825)
-- Name: plans_plan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_plan (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(50) NOT NULL,
    n_items smallint,
    upgrade boolean NOT NULL,
    prepayment boolean NOT NULL,
    display_name character varying(50) NOT NULL,
    shipments_per_interval integer,
    display_to_client boolean NOT NULL,
    default_promo_id integer,
    client_selectable boolean NOT NULL,
    prepayment_discount integer,
    default_rejoin_promo_id integer,
    max_items_out smallint,
    tag_line character varying(150) NOT NULL,
    stripe_product_id character varying(255) NOT NULL,
    tier_id integer
);


--
-- TOC entry 460 (class 1259 OID 106828)
-- Name: plans_plan_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_plan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11654 (class 0 OID 0)
-- Dependencies: 460
-- Name: plans_plan_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_plan_id_seq OWNED BY public.plans_plan.id;


--
-- TOC entry 1699 (class 1259 OID 5751505)
-- Name: plans_planprice; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_planprice (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    stripe_price_id character varying(255) NOT NULL,
    base_price integer NOT NULL,
    charge_interval smallint NOT NULL,
    is_default boolean NOT NULL,
    plan_id integer NOT NULL,
    nickname character varying(255) NOT NULL,
    base_monthly_plan_price_id integer
);


--
-- TOC entry 1698 (class 1259 OID 5751503)
-- Name: plans_planprice_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_planprice_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11655 (class 0 OID 0)
-- Dependencies: 1698
-- Name: plans_planprice_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_planprice_id_seq OWNED BY public.plans_planprice.id;


--
-- TOC entry 1761 (class 1259 OID 6014338)
-- Name: plans_planpriceupdate; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_planpriceupdate (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    active boolean NOT NULL,
    from_price_id integer NOT NULL,
    to_price_id integer NOT NULL
);


--
-- TOC entry 1760 (class 1259 OID 6014336)
-- Name: plans_planpriceupdate_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.plans_planpriceupdate ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.plans_planpriceupdate_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 461 (class 1259 OID 106830)
-- Name: plans_planshipment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_planshipment (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    consumed timestamp with time zone,
    award_note text NOT NULL,
    awarded_by_id integer,
    client_id integer NOT NULL,
    subscription_id integer,
    consumed_by_id integer,
    provisional boolean NOT NULL,
    expires timestamp with time zone
);


--
-- TOC entry 462 (class 1259 OID 106836)
-- Name: plans_planshipment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_planshipment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11656 (class 0 OID 0)
-- Dependencies: 462
-- Name: plans_planshipment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_planshipment_id_seq OWNED BY public.plans_planshipment.id;


--
-- TOC entry 1747 (class 1259 OID 6012961)
-- Name: plans_plantier; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_plantier (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(50),
    description character varying(500),
    level smallint NOT NULL,
    customer_visible boolean NOT NULL
);


--
-- TOC entry 1746 (class 1259 OID 6012959)
-- Name: plans_plantier_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.plans_plantier ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.plans_plantier_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1753 (class 1259 OID 6012985)
-- Name: plans_plantierpermission; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_plantierpermission (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(50),
    description character varying(250),
    customer_visible boolean NOT NULL
);


--
-- TOC entry 1752 (class 1259 OID 6012983)
-- Name: plans_plantierpermission_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.plans_plantierpermission ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.plans_plantierpermission_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1755 (class 1259 OID 6012992)
-- Name: plans_plantierpermission_tiers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_plantierpermission_tiers (
    id integer NOT NULL,
    plantierpermission_id integer NOT NULL,
    plantier_id integer NOT NULL
);


--
-- TOC entry 1754 (class 1259 OID 6012990)
-- Name: plans_plantierpermission_tiers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.plans_plantierpermission_tiers ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.plans_plantierpermission_tiers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1751 (class 1259 OID 6012978)
-- Name: plans_plantiersale; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_plantiersale (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    item_discount smallint NOT NULL,
    item_min_discount smallint,
    item_max_discount smallint,
    sale_id integer,
    tier_id integer NOT NULL
);


--
-- TOC entry 1750 (class 1259 OID 6012976)
-- Name: plans_plantiersale_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.plans_plantiersale ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.plans_plantiersale_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1749 (class 1259 OID 6012971)
-- Name: plans_plantiershippingoption; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_plantiershippingoption (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    fixed_price_amount integer,
    fixed_price_subsidy integer,
    calculated_price_subsidy integer,
    outbound_shipping_option_id integer NOT NULL,
    tier_id integer NOT NULL,
    shippo_service_level_token_override character varying(50),
    shippo_carrier_account_override character varying(50),
    return_pickup_allowed_override boolean,
    free_shipping_minimum_override integer
);


--
-- TOC entry 1748 (class 1259 OID 6012969)
-- Name: plans_plantiershippingoption_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.plans_plantiershippingoption ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.plans_plantiershippingoption_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 463 (class 1259 OID 106838)
-- Name: plans_stripeorder; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_stripeorder (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    stripe_order_id text NOT NULL,
    amount integer NOT NULL,
    amount_returned integer,
    status text NOT NULL,
    client_id integer NOT NULL,
    subscription_id integer,
    order_created timestamp with time zone
);


--
-- TOC entry 464 (class 1259 OID 106844)
-- Name: plans_stripeorder_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_stripeorder_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11657 (class 0 OID 0)
-- Dependencies: 464
-- Name: plans_stripeorder_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_stripeorder_id_seq OWNED BY public.plans_stripeorder.id;


--
-- TOC entry 465 (class 1259 OID 106846)
-- Name: plans_stripeorderitem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_stripeorderitem (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    amount integer NOT NULL,
    type text NOT NULL,
    description text,
    order_id text NOT NULL
);


--
-- TOC entry 466 (class 1259 OID 106852)
-- Name: plans_stripeorderitem_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_stripeorderitem_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11658 (class 0 OID 0)
-- Dependencies: 466
-- Name: plans_stripeorderitem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_stripeorderitem_id_seq OWNED BY public.plans_stripeorderitem.id;


--
-- TOC entry 467 (class 1259 OID 106854)
-- Name: plans_stripewebhookevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_stripewebhookevent (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    stripe_event_id text NOT NULL,
    stripe_event_type text NOT NULL,
    stripe_object_id text,
    stripe_customer_id text,
    client_id integer
);


--
-- TOC entry 468 (class 1259 OID 106860)
-- Name: plans_stripewebhookevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_stripewebhookevent_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11659 (class 0 OID 0)
-- Dependencies: 468
-- Name: plans_stripewebhookevent_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_stripewebhookevent_id_seq OWNED BY public.plans_stripewebhookevent.id;


--
-- TOC entry 469 (class 1259 OID 106862)
-- Name: plans_subscription; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_subscription (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    canceled boolean NOT NULL,
    cancel_date timestamp with time zone,
    canceled_for_switch boolean NOT NULL,
    stripe_customer_id character varying(255) NOT NULL,
    stripe_subscription_id character varying(255) NOT NULL,
    paid boolean NOT NULL,
    paid_through timestamp with time zone,
    client_id integer,
    promotion_id integer,
    successor_id integer,
    start_date timestamp with time zone,
    stripe_status character varying(50) NOT NULL,
    pause_active timestamp with time zone,
    pause_note text NOT NULL,
    resume_active timestamp with time zone,
    status character varying(255) NOT NULL,
    immediate_cancel boolean NOT NULL,
    ooc_reinstated boolean NOT NULL,
    effective_start_date timestamp with time zone,
    scheduled_cancel_date timestamp with time zone,
    cancel_note text NOT NULL,
    accumulated_paused_payment_days integer NOT NULL,
    pause_days integer NOT NULL,
    payment_collection_paused boolean NOT NULL,
    plan_price_id integer
);


--
-- TOC entry 470 (class 1259 OID 106868)
-- Name: plans_subscription_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_subscription_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11660 (class 0 OID 0)
-- Dependencies: 470
-- Name: plans_subscription_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_subscription_id_seq OWNED BY public.plans_subscription.id;


--
-- TOC entry 471 (class 1259 OID 106870)
-- Name: plans_subscriptionstatusevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plans_subscriptionstatusevent (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    event character varying(255) NOT NULL,
    created_by_id integer,
    subscription_id integer NOT NULL,
    details text NOT NULL,
    period_end timestamp with time zone,
    period_start timestamp with time zone,
    plan_id integer
);


--
-- TOC entry 472 (class 1259 OID 106876)
-- Name: plans_subscriptionstatusevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plans_subscriptionstatusevent_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11661 (class 0 OID 0)
-- Dependencies: 472
-- Name: plans_subscriptionstatusevent_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plans_subscriptionstatusevent_id_seq OWNED BY public.plans_subscriptionstatusevent.id;


--
-- TOC entry 1731 (class 1259 OID 6007797)
-- Name: promotions_genericcontentblock; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_genericcontentblock (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    text text,
    slot smallint NOT NULL,
    section_id integer NOT NULL
);


--
-- TOC entry 1730 (class 1259 OID 6007795)
-- Name: promotions_genericcontentblock_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.promotions_genericcontentblock ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.promotions_genericcontentblock_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1735 (class 1259 OID 6007814)
-- Name: promotions_genericcontentblockimage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_genericcontentblockimage (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    preprocessed_url character varying(255) NOT NULL,
    processed boolean NOT NULL,
    block_id integer,
    image_alt_text character varying(200)
);


--
-- TOC entry 1734 (class 1259 OID 6007812)
-- Name: promotions_genericcontentblockimage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.promotions_genericcontentblockimage ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.promotions_genericcontentblockimage_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1733 (class 1259 OID 6007807)
-- Name: promotions_genericcontentsection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_genericcontentsection (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    title character varying(200) NOT NULL,
    minimum_blocks smallint NOT NULL,
    active boolean NOT NULL,
    location character varying(50) NOT NULL,
    name character varying(50)
);


--
-- TOC entry 1732 (class 1259 OID 6007805)
-- Name: promotions_genericcontentsection_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.promotions_genericcontentsection ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.promotions_genericcontentsection_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1725 (class 1259 OID 6003600)
-- Name: promotions_giftcard; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_giftcard (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    recipient_email character varying(500),
    recipient_first_name character varying(50),
    purchased_value integer NOT NULL,
    recipient_delivery timestamp with time zone,
    recipient_message text,
    code character varying(50) NOT NULL,
    activated_at timestamp with time zone,
    activated_by_id integer,
    buyer_id integer NOT NULL,
    awarded_by_id integer,
    internal_note text,
    send_recipient_email boolean NOT NULL,
    charged_amount integer NOT NULL
);


--
-- TOC entry 1724 (class 1259 OID 6003598)
-- Name: promotions_giftcard_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.promotions_giftcard ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.promotions_giftcard_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1729 (class 1259 OID 6003619)
-- Name: promotions_giftcardbuyer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_giftcardbuyer (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    stripe_customer_id character varying(255),
    email character varying(500),
    first_name character varying(50),
    last_name character varying(50),
    client_id integer
);


--
-- TOC entry 1728 (class 1259 OID 6003617)
-- Name: promotions_giftcardbuyer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.promotions_giftcardbuyer ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.promotions_giftcardbuyer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 1727 (class 1259 OID 6003612)
-- Name: promotions_giftcardtransaction; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_giftcardtransaction (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    redeemed_amount integer NOT NULL,
    redemption_type smallint NOT NULL,
    redemption_description character varying(255),
    gift_card_id integer NOT NULL,
    client_closing_balance integer NOT NULL
);


--
-- TOC entry 1726 (class 1259 OID 6003610)
-- Name: promotions_giftcardtransaction_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.promotions_giftcardtransaction ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.promotions_giftcardtransaction_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 473 (class 1259 OID 106878)
-- Name: promotions_itempromotion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_itempromotion (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    promo_code character varying(100) NOT NULL,
    percent_off smallint,
    description text,
    expiration timestamp with time zone,
    redeemed timestamp with time zone,
    awarded_by_id integer NOT NULL,
    client_id integer NOT NULL,
    item_purchased_id integer,
    amount_off integer,
    award_note text,
    for_item_id integer,
    type integer NOT NULL,
    expiration_reason smallint
);


--
-- TOC entry 474 (class 1259 OID 106884)
-- Name: promotions_itempromotion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.promotions_itempromotion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11662 (class 0 OID 0)
-- Dependencies: 474
-- Name: promotions_itempromotion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.promotions_itempromotion_id_seq OWNED BY public.promotions_itempromotion.id;


--
-- TOC entry 1239 (class 1259 OID 4959926)
-- Name: promotions_itemsalepromotion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_itemsalepromotion (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    promo_code character varying(100) NOT NULL,
    percent_off smallint,
    amount_off integer,
    max_redemptions smallint,
    max_redemptions_per_client smallint NOT NULL,
    expiration timestamp with time zone,
    starts timestamp with time zone,
    sale_id integer,
    loyalty_cash_banner boolean NOT NULL
);


--
-- TOC entry 1238 (class 1259 OID 4959924)
-- Name: promotions_itemsalepromotion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.promotions_itemsalepromotion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11663 (class 0 OID 0)
-- Dependencies: 1238
-- Name: promotions_itemsalepromotion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.promotions_itemsalepromotion_id_seq OWNED BY public.promotions_itemsalepromotion.id;


--
-- TOC entry 1241 (class 1259 OID 4959936)
-- Name: promotions_itemsalepromotionpurchase; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_itemsalepromotionpurchase (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    client_id integer NOT NULL,
    item_id integer NOT NULL,
    item_sale_promotion_id integer NOT NULL
);


--
-- TOC entry 1240 (class 1259 OID 4959934)
-- Name: promotions_itemsalepromotionpurchase_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.promotions_itemsalepromotionpurchase_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11664 (class 0 OID 0)
-- Dependencies: 1240
-- Name: promotions_itemsalepromotionpurchase_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.promotions_itemsalepromotionpurchase_id_seq OWNED BY public.promotions_itemsalepromotionpurchase.id;


--
-- TOC entry 475 (class 1259 OID 106886)
-- Name: promotions_promotion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_promotion (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(100) NOT NULL,
    promo_code character varying(100) NOT NULL,
    expiration timestamp with time zone,
    dollar_amount integer NOT NULL,
    duration_in_months integer NOT NULL,
    max_redemptions integer,
    dollar_amount_quarterly integer NOT NULL,
    dollar_amount_semiannual integer NOT NULL,
    referral_client_id integer,
    referral_promo boolean NOT NULL,
    initial_promo boolean NOT NULL,
    redemptions integer NOT NULL,
    base_plan_id integer,
    first_charge_override integer,
    trial_months smallint,
    influencer boolean NOT NULL,
    stripe_coupon_id integer,
    bonus_items_on_signup smallint NOT NULL,
    item_coupons_discount_dollar_amount smallint NOT NULL,
    item_coupons_discount_percentage smallint NOT NULL,
    item_coupons_on_signup smallint NOT NULL,
    item_coupons_on_trial_end smallint NOT NULL,
    rejoin_promo boolean NOT NULL,
    is_gift_card boolean NOT NULL,
    is_mx_credit boolean NOT NULL,
    trial_end_discount_amount smallint,
    percent_discount smallint NOT NULL,
    internal_use_only boolean NOT NULL,
    shipments_on_signup smallint NOT NULL
);


--
-- TOC entry 476 (class 1259 OID 106889)
-- Name: promotions_promotion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.promotions_promotion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11665 (class 0 OID 0)
-- Dependencies: 476
-- Name: promotions_promotion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.promotions_promotion_id_seq OWNED BY public.promotions_promotion.id;


--
-- TOC entry 477 (class 1259 OID 106891)
-- Name: promotions_promotion_plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_promotion_plans (
    id integer NOT NULL,
    promotion_id integer NOT NULL,
    plan_id integer NOT NULL
);


--
-- TOC entry 478 (class 1259 OID 106894)
-- Name: promotions_promotion_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.promotions_promotion_plans_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11666 (class 0 OID 0)
-- Dependencies: 478
-- Name: promotions_promotion_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.promotions_promotion_plans_id_seq OWNED BY public.promotions_promotion_plans.id;


--
-- TOC entry 479 (class 1259 OID 106896)
-- Name: promotions_stripecoupon; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.promotions_stripecoupon (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(100) NOT NULL,
    amount_off integer NOT NULL,
    currency character varying(3) NOT NULL,
    duration_in_months integer,
    percent_off smallint
);


--
-- TOC entry 480 (class 1259 OID 106899)
-- Name: promotions_stripecoupon_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.promotions_stripecoupon_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11667 (class 0 OID 0)
-- Dependencies: 480
-- Name: promotions_stripecoupon_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.promotions_stripecoupon_id_seq OWNED BY public.promotions_stripecoupon.id;


--
-- TOC entry 1657 (class 1259 OID 5730129)
-- Name: purchaseorders_purchaseorder; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchaseorders_purchaseorder (
    id bigint NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    order_number character varying(255) NOT NULL,
    status character varying(255) NOT NULL,
    high_priority boolean NOT NULL,
    ordered_at date,
    sales_tax_paid numeric(9,2) NOT NULL,
    shipping_paid numeric(9,2) NOT NULL,
    invoice_total_price numeric(9,2) NOT NULL,
    buyer_id integer NOT NULL,
    tagger_id integer,
    vendor_id integer NOT NULL,
    invoice_total_quantity integer NOT NULL,
    notes text,
    invoice_pdf_urls character varying(255)[] NOT NULL,
    buy_type character varying(255) NOT NULL,
    priority character varying(20) NOT NULL
);


--
-- TOC entry 1656 (class 1259 OID 5730127)
-- Name: purchaseorders_purchaseorder_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.purchaseorders_purchaseorder_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11668 (class 0 OID 0)
-- Dependencies: 1656
-- Name: purchaseorders_purchaseorder_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.purchaseorders_purchaseorder_id_seq OWNED BY public.purchaseorders_purchaseorder.id;


--
-- TOC entry 1695 (class 1259 OID 5749442)
-- Name: purchaseorders_purchaseordernote; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchaseorders_purchaseordernote (
    id bigint NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    text text,
    purchase_order_id bigint NOT NULL,
    user_id integer NOT NULL
);


--
-- TOC entry 1694 (class 1259 OID 5749440)
-- Name: purchaseorders_purchaseordernote_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.purchaseorders_purchaseordernote_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11669 (class 0 OID 0)
-- Dependencies: 1694
-- Name: purchaseorders_purchaseordernote_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.purchaseorders_purchaseordernote_id_seq OWNED BY public.purchaseorders_purchaseordernote.id;


--
-- TOC entry 1659 (class 1259 OID 5730140)
-- Name: purchaseorders_purchaseordershipment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchaseorders_purchaseordershipment (
    id bigint NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    status character varying(255) NOT NULL,
    tracking_number character varying(255),
    expected_shipped_at date,
    shipped_at date,
    expected_arrived_at date,
    arrived_at date,
    return_by date,
    ops_item_count integer NOT NULL,
    purchase_order_id bigint NOT NULL
);


--
-- TOC entry 1658 (class 1259 OID 5730138)
-- Name: purchaseorders_purchaseordershipment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.purchaseorders_purchaseordershipment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11670 (class 0 OID 0)
-- Dependencies: 1658
-- Name: purchaseorders_purchaseordershipment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.purchaseorders_purchaseordershipment_id_seq OWNED BY public.purchaseorders_purchaseordershipment.id;


--
-- TOC entry 481 (class 1259 OID 106901)
-- Name: scores_fitscore; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scores_fitscore (
    id integer NOT NULL,
    score numeric(5,3) NOT NULL,
    client_id integer NOT NULL,
    itemtype_id integer NOT NULL
);


--
-- TOC entry 482 (class 1259 OID 106904)
-- Name: scores_fitscore_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.scores_fitscore_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11671 (class 0 OID 0)
-- Dependencies: 482
-- Name: scores_fitscore_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.scores_fitscore_id_seq OWNED BY public.scores_fitscore.id;


--
-- TOC entry 483 (class 1259 OID 106906)
-- Name: scores_score; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scores_score (
    id integer NOT NULL,
    score numeric(5,3) NOT NULL,
    relative_score numeric(5,3) NOT NULL,
    client_id integer NOT NULL,
    itemtype_id integer NOT NULL
);


--
-- TOC entry 484 (class 1259 OID 106909)
-- Name: scores_score_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.scores_score_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11672 (class 0 OID 0)
-- Dependencies: 484
-- Name: scores_score_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.scores_score_id_seq OWNED BY public.scores_score.id;


--
-- TOC entry 1703 (class 1259 OID 5761117)
-- Name: silk_profile; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.silk_profile (
    id integer NOT NULL,
    name character varying(300) NOT NULL,
    start_time timestamp with time zone NOT NULL,
    end_time timestamp with time zone,
    time_taken double precision,
    file_path character varying(300) NOT NULL,
    line_num integer,
    end_line_num integer,
    func_name character varying(300) NOT NULL,
    exception_raised boolean NOT NULL,
    dynamic boolean NOT NULL,
    request_id character varying(36)
);


--
-- TOC entry 1702 (class 1259 OID 5761115)
-- Name: silk_profile_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.silk_profile_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11673 (class 0 OID 0)
-- Dependencies: 1702
-- Name: silk_profile_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.silk_profile_id_seq OWNED BY public.silk_profile.id;


--
-- TOC entry 1709 (class 1259 OID 5761157)
-- Name: silk_profile_queries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.silk_profile_queries (
    id integer NOT NULL,
    profile_id integer NOT NULL,
    sqlquery_id integer NOT NULL
);


--
-- TOC entry 1708 (class 1259 OID 5761155)
-- Name: silk_profile_queries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.silk_profile_queries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11674 (class 0 OID 0)
-- Dependencies: 1708
-- Name: silk_profile_queries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.silk_profile_queries_id_seq OWNED BY public.silk_profile_queries.id;


--
-- TOC entry 1704 (class 1259 OID 5761126)
-- Name: silk_request; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.silk_request (
    id character varying(36) NOT NULL,
    path character varying(190) NOT NULL,
    query_params text NOT NULL,
    raw_body text NOT NULL,
    body text NOT NULL,
    method character varying(10) NOT NULL,
    start_time timestamp with time zone NOT NULL,
    view_name character varying(190),
    end_time timestamp with time zone,
    time_taken double precision,
    encoded_headers text NOT NULL,
    meta_time double precision,
    meta_num_queries integer,
    meta_time_spent_queries double precision,
    pyprofile text NOT NULL,
    num_sql_queries integer NOT NULL,
    prof_file character varying(300) NOT NULL
);


--
-- TOC entry 1705 (class 1259 OID 5761134)
-- Name: silk_response; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.silk_response (
    id character varying(36) NOT NULL,
    status_code integer NOT NULL,
    raw_body text NOT NULL,
    body text NOT NULL,
    encoded_headers text NOT NULL,
    request_id character varying(36) NOT NULL
);


--
-- TOC entry 1707 (class 1259 OID 5761146)
-- Name: silk_sqlquery; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.silk_sqlquery (
    id integer NOT NULL,
    query text NOT NULL,
    start_time timestamp with time zone,
    end_time timestamp with time zone,
    time_taken double precision,
    traceback text NOT NULL,
    request_id character varying(36),
    identifier integer NOT NULL,
    analysis text
);


--
-- TOC entry 1706 (class 1259 OID 5761144)
-- Name: silk_sqlquery_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.silk_sqlquery_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11675 (class 0 OID 0)
-- Dependencies: 1706
-- Name: silk_sqlquery_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.silk_sqlquery_id_seq OWNED BY public.silk_sqlquery.id;


--
-- TOC entry 1156 (class 1259 OID 4674465)
-- Name: styleprofiles_clientstylistcasenote; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_clientstylistcasenote (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    bonus_items integer NOT NULL,
    categories character varying(20)[] NOT NULL,
    occasions character varying(20)[] NOT NULL,
    styles_to_try text NOT NULL,
    styles_to_avoid text NOT NULL,
    free_notes text NOT NULL,
    client_id integer NOT NULL,
    package_id integer NOT NULL,
    rollover_items integer NOT NULL
);


--
-- TOC entry 1155 (class 1259 OID 4674463)
-- Name: styleprofiles_clientstylistcasenote_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.styleprofiles_clientstylistcasenote_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11676 (class 0 OID 0)
-- Dependencies: 1155
-- Name: styleprofiles_clientstylistcasenote_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.styleprofiles_clientstylistcasenote_id_seq OWNED BY public.styleprofiles_clientstylistcasenote.id;


--
-- TOC entry 1763 (class 1259 OID 6014726)
-- Name: styleprofiles_signupevent; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_signupevent (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    event character varying(50) NOT NULL,
    style_profile_id integer NOT NULL
);


--
-- TOC entry 1762 (class 1259 OID 6014724)
-- Name: styleprofiles_signupevent_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.styleprofiles_signupevent ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.styleprofiles_signupevent_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 590 (class 1259 OID 786441)
-- Name: styleprofiles_signupreason; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_signupreason (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    reason character varying(50) NOT NULL,
    client_id integer NOT NULL
);


--
-- TOC entry 589 (class 1259 OID 786439)
-- Name: styleprofiles_signupreason_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.styleprofiles_signupreason_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11677 (class 0 OID 0)
-- Dependencies: 589
-- Name: styleprofiles_signupreason_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.styleprofiles_signupreason_id_seq OWNED BY public.styleprofiles_signupreason.id;


--
-- TOC entry 1154 (class 1259 OID 4612331)
-- Name: styleprofiles_styleclusterbrandscores; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_styleclusterbrandscores (
    id integer NOT NULL,
    cluster_id integer,
    brand_id integer,
    score double precision
);


--
-- TOC entry 1153 (class 1259 OID 4612329)
-- Name: styleprofiles_styleclusterbrandscores_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.styleprofiles_styleclusterbrandscores_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11678 (class 0 OID 0)
-- Dependencies: 1153
-- Name: styleprofiles_styleclusterbrandscores_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.styleprofiles_styleclusterbrandscores_id_seq OWNED BY public.styleprofiles_styleclusterbrandscores.id;


--
-- TOC entry 586 (class 1259 OID 786413)
-- Name: styleprofiles_stylecolorcluster; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_stylecolorcluster (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(50) NOT NULL
);


--
-- TOC entry 585 (class 1259 OID 786411)
-- Name: styleprofiles_stylecolorcluster_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.styleprofiles_stylecolorcluster_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11679 (class 0 OID 0)
-- Dependencies: 585
-- Name: styleprofiles_stylecolorcluster_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.styleprofiles_stylecolorcluster_id_seq OWNED BY public.styleprofiles_stylecolorcluster.id;


--
-- TOC entry 620 (class 1259 OID 1202821)
-- Name: styleprofiles_stylecolorclusteritems; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_stylecolorclusteritems (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    is_member smallint NOT NULL,
    annotator_id integer,
    cluster_id integer NOT NULL,
    style_color_id integer NOT NULL
);


--
-- TOC entry 619 (class 1259 OID 1202819)
-- Name: styleprofiles_stylecolorclusteritems_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.styleprofiles_stylecolorclusteritems_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11680 (class 0 OID 0)
-- Dependencies: 619
-- Name: styleprofiles_stylecolorclusteritems_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.styleprofiles_stylecolorclusteritems_id_seq OWNED BY public.styleprofiles_stylecolorclusteritems.id;


--
-- TOC entry 588 (class 1259 OID 786433)
-- Name: styleprofiles_stylecolorclusterlikes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_stylecolorclusterlikes (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    liked smallint NOT NULL,
    computed double precision,
    client_id integer NOT NULL,
    cluster_id integer NOT NULL
);


--
-- TOC entry 587 (class 1259 OID 786431)
-- Name: styleprofiles_stylecolorclusterlikes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.styleprofiles_stylecolorclusterlikes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11681 (class 0 OID 0)
-- Dependencies: 587
-- Name: styleprofiles_stylecolorclusterlikes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.styleprofiles_stylecolorclusterlikes_id_seq OWNED BY public.styleprofiles_stylecolorclusterlikes.id;


--
-- TOC entry 485 (class 1259 OID 106911)
-- Name: styleprofiles_styleprofile; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_styleprofile (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    birth_date date,
    dress_size character varying(8) NOT NULL,
    shirt_size character varying(8) NOT NULL,
    height_feet smallint,
    height_inches smallint,
    bra_size_band smallint,
    bra_size_cup character varying(4) NOT NULL,
    waist_size character varying(8) NOT NULL,
    pant_size character varying(8) NOT NULL,
    focus_category_dresses boolean NOT NULL,
    client_id integer NOT NULL,
    zipcode character varying(5) NOT NULL,
    focus_category_pants boolean NOT NULL,
    focus_category_shorts boolean NOT NULL,
    focus_category_skirts boolean NOT NULL,
    due_date date,
    bust_size_inches numeric(5,1),
    hip_size_inches numeric(5,1),
    inseam_size_inches numeric(5,1),
    waist_size_inches numeric(5,1),
    occasion_athleisure_like smallint,
    occasion_casual_like smallint,
    occasion_night_out_like smallint,
    occasion_special_event_like smallint,
    occasion_vacation_like smallint,
    occasion_work_like smallint,
    show_maternity boolean NOT NULL,
    show_nursing boolean NOT NULL,
    show_maternity_friendly boolean NOT NULL,
    show_non_maternity boolean NOT NULL,
    focus_category_accessories boolean NOT NULL,
    body_shape character varying(20),
    focus_season_any boolean NOT NULL,
    focus_season_cold boolean NOT NULL,
    focus_season_hot boolean NOT NULL,
    occasion_event_cocktail_like smallint,
    occasion_event_daytime_like smallint,
    occasion_event_evening_like smallint,
    occasion_work_casual_like smallint,
    occasion_work_formal_like smallint,
    focus_category_denim_pants boolean NOT NULL,
    focus_category_gowns boolean NOT NULL,
    focus_category_jumpsuits_rompers boolean NOT NULL,
    focus_category_outerwear boolean NOT NULL,
    focus_category_sweaters_sweatshirts boolean NOT NULL,
    focus_category_woven_tops boolean NOT NULL,
    focus_occasion_athleisure boolean NOT NULL,
    focus_occasion_casual boolean NOT NULL,
    focus_occasion_event_cocktail boolean NOT NULL,
    focus_occasion_event_daytime boolean NOT NULL,
    focus_occasion_event_evening boolean NOT NULL,
    focus_occasion_night_out boolean NOT NULL,
    focus_occasion_work_casual boolean NOT NULL,
    focus_occasion_work_formal boolean NOT NULL,
    plan_choice_frequency character varying(20),
    plan_choice_spend character varying(20)
);


--
-- TOC entry 486 (class 1259 OID 106917)
-- Name: styleprofiles_styleprofile_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.styleprofiles_styleprofile_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11682 (class 0 OID 0)
-- Dependencies: 486
-- Name: styleprofiles_styleprofile_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.styleprofiles_styleprofile_id_seq OWNED BY public.styleprofiles_styleprofile.id;


--
-- TOC entry 1757 (class 1259 OID 6013136)
-- Name: styleprofiles_styleprofileavoid; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_styleprofileavoid (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    avoid character varying(100) NOT NULL,
    style_profile_id integer NOT NULL
);


--
-- TOC entry 1756 (class 1259 OID 6013134)
-- Name: styleprofiles_styleprofileavoid_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.styleprofiles_styleprofileavoid ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.styleprofiles_styleprofileavoid_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 487 (class 1259 OID 106919)
-- Name: styleprofiles_styleprofilelikes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_styleprofilelikes (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    liked smallint NOT NULL,
    client_id integer NOT NULL,
    style_color_id integer NOT NULL
);


--
-- TOC entry 488 (class 1259 OID 106922)
-- Name: styleprofiles_styleprofilelikes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.styleprofiles_styleprofilelikes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11683 (class 0 OID 0)
-- Dependencies: 488
-- Name: styleprofiles_styleprofilelikes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.styleprofiles_styleprofilelikes_id_seq OWNED BY public.styleprofiles_styleprofilelikes.id;


--
-- TOC entry 489 (class 1259 OID 106924)
-- Name: styleprofiles_styleprofilesize; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.styleprofiles_styleprofilesize (
    id integer NOT NULL,
    created timestamp with time zone NOT NULL,
    modified timestamp with time zone NOT NULL,
    name character varying(16) NOT NULL,
    size character varying(8) NOT NULL,
    "primary" boolean NOT NULL,
    style_profile_id integer NOT NULL
);


--
-- TOC entry 490 (class 1259 OID 106927)
-- Name: styleprofiles_styleprofilesize_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.styleprofiles_styleprofilesize_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11684 (class 0 OID 0)
-- Dependencies: 490
-- Name: styleprofiles_styleprofilesize_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.styleprofiles_styleprofilesize_id_seq OWNED BY public.styleprofiles_styleprofilesize.id;


--
-- TOC entry 593 (class 1259 OID 829878)
-- Name: table_updates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.table_updates (
    update_id text NOT NULL,
    target_table text,
    inserted timestamp without time zone DEFAULT now()
);


--
-- TOC entry 646 (class 1259 OID 1234733)
-- Name: task_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.task_events (
    id integer NOT NULL,
    task_id integer,
    event_name character varying(20),
    ts timestamp without time zone NOT NULL
);


--
-- TOC entry 645 (class 1259 OID 1234731)
-- Name: task_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.task_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11685 (class 0 OID 0)
-- Dependencies: 645
-- Name: task_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.task_events_id_seq OWNED BY public.task_events.id;


--
-- TOC entry 644 (class 1259 OID 1234718)
-- Name: task_parameters; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.task_parameters (
    task_id integer NOT NULL,
    name character varying(128) NOT NULL,
    value text
);


--
-- TOC entry 643 (class 1259 OID 1234710)
-- Name: tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tasks (
    id integer NOT NULL,
    task_id character varying(200),
    name character varying(128),
    host character varying(128)
);


--
-- TOC entry 642 (class 1259 OID 1234708)
-- Name: tasks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tasks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11686 (class 0 OID 0)
-- Dependencies: 642
-- Name: tasks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tasks_id_seq OWNED BY public.tasks.id;


--
-- TOC entry 618 (class 1259 OID 1180991)
-- Name: temp_items_to_activate; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.temp_items_to_activate (
    legacy_sku integer,
    current_status character varying(255)
);


--
-- TOC entry 491 (class 1259 OID 106929)
-- Name: temp_items_to_delete; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.temp_items_to_delete (
    legacy_sku integer,
    reference_count integer
);


--
-- TOC entry 492 (class 1259 OID 106932)
-- Name: temp_items_to_hold; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.temp_items_to_hold (
    item_id integer
);


--
-- TOC entry 569 (class 1259 OID 387728)
-- Name: temp_items_to_hold_year_end; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.temp_items_to_hold_year_end (
    item_id integer
);


--
-- TOC entry 493 (class 1259 OID 106935)
-- Name: temp_nov_bonus_item_clients; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.temp_nov_bonus_item_clients (
    email character varying(100)
);


--
-- TOC entry 659 (class 1259 OID 1383400)
-- Name: temp_stocking_cleanup_9_2021; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.temp_stocking_cleanup_9_2021 (
    legacy_sku integer
);


--
-- TOC entry 1319 (class 1259 OID 5586529)
-- Name: username_to_client_id; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.username_to_client_id AS
 SELECT auth_user.username,
    auth_user.id AS client_id
   FROM public.auth_user;


--
-- TOC entry 494 (class 1259 OID 106938)
-- Name: week_timestamps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.week_timestamps (
    week_cutoff timestamp with time zone
);


--
-- TOC entry 495 (class 1259 OID 106941)
-- Name: zip_codes_states; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.zip_codes_states (
    id integer NOT NULL,
    zip_code character varying(10),
    city character varying(50),
    state character(2),
    zip_code_5digit character varying(5)
);


--
-- TOC entry 496 (class 1259 OID 106944)
-- Name: zip_codes_states_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.zip_codes_states_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 11687 (class 0 OID 0)
-- Dependencies: 496
-- Name: zip_codes_states_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.zip_codes_states_id_seq OWNED BY public.zip_codes_states.id;


--
-- TOC entry 9624 (class 2604 OID 107096)
-- Name: auth_group id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_group ALTER COLUMN id SET DEFAULT nextval('public.auth_group_id_seq'::regclass);


--
-- TOC entry 9625 (class 2604 OID 107097)
-- Name: auth_group_permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_group_permissions ALTER COLUMN id SET DEFAULT nextval('public.auth_group_permissions_id_seq'::regclass);


--
-- TOC entry 9626 (class 2604 OID 107098)
-- Name: auth_permission id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_permission ALTER COLUMN id SET DEFAULT nextval('public.auth_permission_id_seq'::regclass);


--
-- TOC entry 9627 (class 2604 OID 107099)
-- Name: auth_user id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user ALTER COLUMN id SET DEFAULT nextval('public.auth_user_id_seq'::regclass);


--
-- TOC entry 9628 (class 2604 OID 107100)
-- Name: auth_user_groups id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_groups ALTER COLUMN id SET DEFAULT nextval('public.auth_user_groups_id_seq'::regclass);


--
-- TOC entry 9629 (class 2604 OID 107101)
-- Name: auth_user_user_permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_user_permissions ALTER COLUMN id SET DEFAULT nextval('public.auth_user_user_permissions_id_seq'::regclass);


--
-- TOC entry 9776 (class 2604 OID 5709932)
-- Name: awsdms_ddl_audit c_key; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.awsdms_ddl_audit ALTER COLUMN c_key SET DEFAULT nextval('public.awsdms_ddl_audit_c_key_seq'::regclass);


--
-- TOC entry 9613 (class 2604 OID 107102)
-- Name: brands_brand id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brand ALTER COLUMN id SET DEFAULT nextval('public.brands_brand_id_seq'::regclass);


--
-- TOC entry 9720 (class 2604 OID 341272)
-- Name: brands_brandcluster id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandcluster ALTER COLUMN id SET DEFAULT nextval('public.brands_brandcluster_id_seq'::regclass);


--
-- TOC entry 9719 (class 2604 OID 341264)
-- Name: brands_brandclusterclient id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandclusterclient ALTER COLUMN id SET DEFAULT nextval('public.brands_brandclusterclient_id_seq'::regclass);


--
-- TOC entry 9630 (class 2604 OID 107103)
-- Name: brands_brandlike id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandlike ALTER COLUMN id SET DEFAULT nextval('public.brands_brandlike_id_seq'::regclass);


--
-- TOC entry 9759 (class 2604 OID 2448499)
-- Name: brands_vendor id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendor ALTER COLUMN id SET DEFAULT nextval('public.brands_vendor_id_seq'::regclass);


--
-- TOC entry 9780 (class 2604 OID 5730105)
-- Name: brands_vendorcontact id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorcontact ALTER COLUMN id SET DEFAULT nextval('public.brands_vendorcontact_id_seq'::regclass);


--
-- TOC entry 9779 (class 2604 OID 5730092)
-- Name: brands_vendorlocation id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorlocation ALTER COLUMN id SET DEFAULT nextval('public.brands_vendorlocation_id_seq'::regclass);


--
-- TOC entry 9778 (class 2604 OID 5730079)
-- Name: brands_vendorrepagencylocation id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorrepagencylocation ALTER COLUMN id SET DEFAULT nextval('public.brands_vendorrepagencylocation_id_seq'::regclass);


--
-- TOC entry 9725 (class 2604 OID 502116)
-- Name: clients_clientaggregatednotificationsconfig id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientaggregatednotificationsconfig ALTER COLUMN id SET DEFAULT nextval('public.clients_clientaggregatednotificationsconfig_id_seq'::regclass);


--
-- TOC entry 9807 (class 2604 OID 6001301)
-- Name: clients_clientcard id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientcard ALTER COLUMN id SET DEFAULT nextval('public.clients_clientcard_id_seq'::regclass);


--
-- TOC entry 9640 (class 2604 OID 107105)
-- Name: clients_clientevent id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientevent ALTER COLUMN id SET DEFAULT nextval('public.clients_clientevent_id_seq'::regclass);


--
-- TOC entry 9728 (class 2604 OID 544689)
-- Name: clients_clientfollow id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientfollow ALTER COLUMN id SET DEFAULT nextval('public.clients_clientfollow_id_seq'::regclass);


--
-- TOC entry 9641 (class 2604 OID 107106)
-- Name: clients_clientnotes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientnotes ALTER COLUMN id SET DEFAULT nextval('public.clients_clientnotes_id_seq'::regclass);


--
-- TOC entry 9726 (class 2604 OID 502130)
-- Name: clients_clientnotification id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientnotification ALTER COLUMN id SET DEFAULT nextval('public.clients_clientnotification_id_seq'::regclass);


--
-- TOC entry 9727 (class 2604 OID 502141)
-- Name: clients_clientpendingnotification id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientpendingnotification ALTER COLUMN id SET DEFAULT nextval('public.clients_clientpendingnotification_id_seq'::regclass);


--
-- TOC entry 9715 (class 2604 OID 223522)
-- Name: clients_clientreferral id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientreferral ALTER COLUMN id SET DEFAULT nextval('public.clients_clientreferral_id_seq'::regclass);


--
-- TOC entry 9642 (class 2604 OID 107107)
-- Name: clients_clientsettings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientsettings ALTER COLUMN id SET DEFAULT nextval('public.clients_clientsettings_id_seq'::regclass);


--
-- TOC entry 9643 (class 2604 OID 107108)
-- Name: clients_profileimage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_profileimage ALTER COLUMN id SET DEFAULT nextval('public.clients_profileimage_id_seq'::regclass);


--
-- TOC entry 9716 (class 2604 OID 223530)
-- Name: clients_referralcampaign id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralcampaign ALTER COLUMN id SET DEFAULT nextval('public.clients_referralcampaign_id_seq'::regclass);


--
-- TOC entry 9757 (class 2604 OID 1992759)
-- Name: clients_referralcampaignplandiscount id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralcampaignplandiscount ALTER COLUMN id SET DEFAULT nextval('public.clients_referralcampaignplandiscount_id_seq'::regclass);


--
-- TOC entry 9717 (class 2604 OID 223541)
-- Name: clients_referralconversion id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralconversion ALTER COLUMN id SET DEFAULT nextval('public.clients_referralconversion_id_seq'::regclass);


--
-- TOC entry 9794 (class 2604 OID 5746432)
-- Name: clients_tokenimpersonation id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_tokenimpersonation ALTER COLUMN id SET DEFAULT nextval('public.clients_tokenimpersonation_id_seq'::regclass);


--
-- TOC entry 9644 (class 2604 OID 107110)
-- Name: closets_closet id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closet ALTER COLUMN id SET DEFAULT nextval('public.closets_closet_id_seq'::regclass);


--
-- TOC entry 9645 (class 2604 OID 107111)
-- Name: closets_closet_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closet_items ALTER COLUMN id SET DEFAULT nextval('public.closets_closet_items_id_seq'::regclass);


--
-- TOC entry 9646 (class 2604 OID 107113)
-- Name: closets_closetlikes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closetlikes ALTER COLUMN id SET DEFAULT nextval('public.closets_closetlikes_id_seq'::regclass);


--
-- TOC entry 9647 (class 2604 OID 107114)
-- Name: closets_closetselected id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closetselected ALTER COLUMN id SET DEFAULT nextval('public.closets_closetselected_id_seq'::regclass);


--
-- TOC entry 9765 (class 2604 OID 3907991)
-- Name: closets_stylingrequestfullfillment id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_stylingrequestfullfillment ALTER COLUMN id SET DEFAULT nextval('public.closets_stylingrequestfullfillment_id_seq'::regclass);


--
-- TOC entry 9648 (class 2604 OID 107116)
-- Name: community_announcement id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement ALTER COLUMN id SET DEFAULT nextval('public.community_announcement_id_seq'::regclass);


--
-- TOC entry 9649 (class 2604 OID 107117)
-- Name: community_announcement_style_colors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_style_colors ALTER COLUMN id SET DEFAULT nextval('public.community_announcement_style_colors_id_seq'::regclass);


--
-- TOC entry 9650 (class 2604 OID 107118)
-- Name: community_announcement_tags id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_tags ALTER COLUMN id SET DEFAULT nextval('public.community_announcement_tags_id_seq'::regclass);


--
-- TOC entry 9651 (class 2604 OID 107119)
-- Name: community_announcementimage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcementimage ALTER COLUMN id SET DEFAULT nextval('public.community_announcementimage_id_seq'::regclass);


--
-- TOC entry 9652 (class 2604 OID 107120)
-- Name: community_feeditem id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem ALTER COLUMN id SET DEFAULT nextval('public.community_feeditem_id_seq'::regclass);


--
-- TOC entry 9653 (class 2604 OID 107121)
-- Name: community_feeditem_style_colors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_style_colors ALTER COLUMN id SET DEFAULT nextval('public.community_feeditem_style_colors_id_seq'::regclass);


--
-- TOC entry 9654 (class 2604 OID 107122)
-- Name: community_feeditem_tags id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_tags ALTER COLUMN id SET DEFAULT nextval('public.community_feeditem_tags_id_seq'::regclass);


--
-- TOC entry 9655 (class 2604 OID 107123)
-- Name: community_feeditemcomment id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemcomment ALTER COLUMN id SET DEFAULT nextval('public.community_feeditemcomment_id_seq'::regclass);


--
-- TOC entry 9755 (class 2604 OID 1664262)
-- Name: community_feeditemcommentmembertag id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemcommentmembertag ALTER COLUMN id SET DEFAULT nextval('public.community_feeditemcommentmembertag_id_seq'::regclass);


--
-- TOC entry 9656 (class 2604 OID 107124)
-- Name: community_feeditemlike id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemlike ALTER COLUMN id SET DEFAULT nextval('public.community_feeditemlike_id_seq'::regclass);


--
-- TOC entry 9754 (class 2604 OID 1664254)
-- Name: community_feeditemmembertag id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemmembertag ALTER COLUMN id SET DEFAULT nextval('public.community_feeditemmembertag_id_seq'::regclass);


--
-- TOC entry 9721 (class 2604 OID 379522)
-- Name: community_genericfeeditem id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem ALTER COLUMN id SET DEFAULT nextval('public.community_genericfeeditem_id_seq'::regclass);


--
-- TOC entry 9722 (class 2604 OID 379533)
-- Name: community_genericfeeditem_style_colors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_style_colors ALTER COLUMN id SET DEFAULT nextval('public.community_genericfeeditem_style_colors_id_seq'::regclass);


--
-- TOC entry 9723 (class 2604 OID 379541)
-- Name: community_genericfeeditem_tags id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_tags ALTER COLUMN id SET DEFAULT nextval('public.community_genericfeeditem_tags_id_seq'::regclass);


--
-- TOC entry 9724 (class 2604 OID 379549)
-- Name: community_genericfeeditemimage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditemimage ALTER COLUMN id SET DEFAULT nextval('public.community_genericfeeditemimage_id_seq'::regclass);


--
-- TOC entry 9657 (class 2604 OID 107125)
-- Name: community_look id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look ALTER COLUMN id SET DEFAULT nextval('public.community_look_id_seq'::regclass);


--
-- TOC entry 9658 (class 2604 OID 107126)
-- Name: community_look_style_colors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_style_colors ALTER COLUMN id SET DEFAULT nextval('public.community_look_style_colors_id_seq'::regclass);


--
-- TOC entry 9659 (class 2604 OID 107127)
-- Name: community_look_tags id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_tags ALTER COLUMN id SET DEFAULT nextval('public.community_look_tags_id_seq'::regclass);


--
-- TOC entry 9660 (class 2604 OID 107128)
-- Name: community_lookimage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_lookimage ALTER COLUMN id SET DEFAULT nextval('public.community_lookimage_id_seq'::regclass);


--
-- TOC entry 9750 (class 2604 OID 1607841)
-- Name: community_memberstylecolorcollection id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollection ALTER COLUMN id SET DEFAULT nextval('public.community_memberstylecolorcollection_id_seq'::regclass);


--
-- TOC entry 9752 (class 2604 OID 1607860)
-- Name: community_memberstylecolorcollection_tags id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollection_tags ALTER COLUMN id SET DEFAULT nextval('public.community_memberstylecolorcollection_tags_id_seq'::regclass);


--
-- TOC entry 9751 (class 2604 OID 1607852)
-- Name: community_memberstylecolorcollectionstylecolor id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollectionstylecolor ALTER COLUMN id SET DEFAULT nextval('public.community_memberstylecolorcollectionstylecolor_id_seq'::regclass);


--
-- TOC entry 9661 (class 2604 OID 107129)
-- Name: community_systemtag id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_systemtag ALTER COLUMN id SET DEFAULT nextval('public.community_systemtag_id_seq'::regclass);


--
-- TOC entry 9662 (class 2604 OID 107130)
-- Name: community_tag id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_tag ALTER COLUMN id SET DEFAULT nextval('public.community_tag_id_seq'::regclass);


--
-- TOC entry 9753 (class 2604 OID 1607900)
-- Name: community_waitlistnotification id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_waitlistnotification ALTER COLUMN id SET DEFAULT nextval('public.community_waitlistnotification_id_seq'::regclass);


--
-- TOC entry 9663 (class 2604 OID 107131)
-- Name: daily_item_status id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_item_status ALTER COLUMN id SET DEFAULT nextval('public.daily_item_status_id_seq'::regclass);


--
-- TOC entry 9664 (class 2604 OID 107132)
-- Name: django_admin_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_admin_log ALTER COLUMN id SET DEFAULT nextval('public.django_admin_log_id_seq'::regclass);


--
-- TOC entry 9666 (class 2604 OID 107133)
-- Name: django_content_type id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_content_type ALTER COLUMN id SET DEFAULT nextval('public.django_content_type_id_seq'::regclass);


--
-- TOC entry 9667 (class 2604 OID 107134)
-- Name: django_migrations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_migrations ALTER COLUMN id SET DEFAULT nextval('public.django_migrations_id_seq'::regclass);


--
-- TOC entry 9668 (class 2604 OID 107135)
-- Name: experiments_bucket id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_bucket ALTER COLUMN id SET DEFAULT nextval('public.experiments_bucket_id_seq'::regclass);


--
-- TOC entry 9669 (class 2604 OID 107136)
-- Name: experiments_experiment id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experiment ALTER COLUMN id SET DEFAULT nextval('public.experiments_experiment_id_seq'::regclass);


--
-- TOC entry 9670 (class 2604 OID 107137)
-- Name: experiments_experimentevent id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experimentevent ALTER COLUMN id SET DEFAULT nextval('public.experiments_experimentevent_id_seq'::regclass);


--
-- TOC entry 9671 (class 2604 OID 107138)
-- Name: experiments_override id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_override ALTER COLUMN id SET DEFAULT nextval('public.experiments_override_id_seq'::regclass);


--
-- TOC entry 9672 (class 2604 OID 107139)
-- Name: experiments_variant id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_variant ALTER COLUMN id SET DEFAULT nextval('public.experiments_variant_id_seq'::regclass);


--
-- TOC entry 9673 (class 2604 OID 107140)
-- Name: experiments_version id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_version ALTER COLUMN id SET DEFAULT nextval('public.experiments_version_id_seq'::regclass);


--
-- TOC entry 9674 (class 2604 OID 107141)
-- Name: impersonate_impersonationlog id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.impersonate_impersonationlog ALTER COLUMN id SET DEFAULT nextval('public.impersonate_impersonationlog_id_seq'::regclass);


--
-- TOC entry 9675 (class 2604 OID 107142)
-- Name: items_addonitem id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitem ALTER COLUMN id SET DEFAULT nextval('public.items_addonitem_id_seq'::regclass);


--
-- TOC entry 9738 (class 2604 OID 865761)
-- Name: items_addonitem_attributes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitem_attributes ALTER COLUMN id SET DEFAULT nextval('public.items_addonitem_attributes_id_seq'::regclass);


--
-- TOC entry 9734 (class 2604 OID 865721)
-- Name: items_addonitemattribute id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemattribute ALTER COLUMN id SET DEFAULT nextval('public.items_addonitemattribute_id_seq'::regclass);


--
-- TOC entry 9676 (class 2604 OID 107144)
-- Name: items_addonitempurchase id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitempurchase ALTER COLUMN id SET DEFAULT nextval('public.items_addonitempurchase_id_seq'::regclass);


--
-- TOC entry 9735 (class 2604 OID 865732)
-- Name: items_addonitemstylecolor id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemstylecolor ALTER COLUMN id SET DEFAULT nextval('public.items_addonitemstylecolor_id_seq'::regclass);


--
-- TOC entry 9737 (class 2604 OID 865753)
-- Name: items_addonitemstylecolorimage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemstylecolorimage ALTER COLUMN id SET DEFAULT nextval('public.items_addonitemstylecolorimage_id_seq'::regclass);


--
-- TOC entry 9736 (class 2604 OID 865745)
-- Name: items_addonitemstyletype id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemstyletype ALTER COLUMN id SET DEFAULT nextval('public.items_addonitemstyletype_id_seq'::regclass);


--
-- TOC entry 9677 (class 2604 OID 107145)
-- Name: items_categorydata id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_categorydata ALTER COLUMN id SET DEFAULT nextval('public.items_categorydata_id_seq'::regclass);


--
-- TOC entry 9773 (class 2604 OID 5181691)
-- Name: items_checkoutrecommendation id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_checkoutrecommendation ALTER COLUMN id SET DEFAULT nextval('public.items_checkoutrecommendation_id_seq'::regclass);


--
-- TOC entry 9772 (class 2604 OID 5181683)
-- Name: items_checkoutrecommendationslot id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_checkoutrecommendationslot ALTER COLUMN id SET DEFAULT nextval('public.items_checkoutrecommendationslot_id_seq'::regclass);


--
-- TOC entry 9678 (class 2604 OID 107146)
-- Name: items_condition id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_condition ALTER COLUMN id SET DEFAULT nextval('public.items_condition_id_seq'::regclass);


--
-- TOC entry 9679 (class 2604 OID 107147)
-- Name: items_conditiongroup id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_conditiongroup ALTER COLUMN id SET DEFAULT nextval('public.items_conditiongroup_id_seq'::regclass);


--
-- TOC entry 9812 (class 2604 OID 6001368)
-- Name: items_functionalissue id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_functionalissue ALTER COLUMN id SET DEFAULT nextval('public.items_functionalissue_id_seq'::regclass);


--
-- TOC entry 9612 (class 2604 OID 107148)
-- Name: items_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item ALTER COLUMN id SET DEFAULT nextval('public.items_item_id_seq'::regclass);


--
-- TOC entry 9617 (class 2604 OID 107150)
-- Name: items_itemevent id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemevent ALTER COLUMN id SET DEFAULT nextval('public.items_itemevent_id_seq'::regclass);


--
-- TOC entry 9618 (class 2604 OID 107151)
-- Name: items_itemfeedback id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback ALTER COLUMN id SET DEFAULT nextval('public.items_itemfeedback_id_seq'::regclass);


--
-- TOC entry 9745 (class 2604 OID 1298633)
-- Name: items_itemfeedback_system_tags id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback_system_tags ALTER COLUMN id SET DEFAULT nextval('public.items_itemfeedback_system_tags_id_seq'::regclass);


--
-- TOC entry 9680 (class 2604 OID 107152)
-- Name: items_itemfeedbackphoto id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedbackphoto ALTER COLUMN id SET DEFAULT nextval('public.items_itemfeedbackphoto_id_seq'::regclass);


--
-- TOC entry 9749 (class 2604 OID 1489659)
-- Name: items_itemfeedbackrating id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedbackrating ALTER COLUMN id SET DEFAULT nextval('public.items_itemfeedbackrating_id_seq'::regclass);


--
-- TOC entry 9619 (class 2604 OID 107153)
-- Name: items_itemfit id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfit ALTER COLUMN id SET DEFAULT nextval('public.items_itemfit_id_seq'::regclass);


--
-- TOC entry 9793 (class 2604 OID 5742393)
-- Name: items_itemoccasiontag id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemoccasiontag ALTER COLUMN id SET DEFAULT nextval('public.items_itemoccasiontag_id_seq'::regclass);


--
-- TOC entry 9718 (class 2604 OID 320799)
-- Name: items_itemsale id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale ALTER COLUMN id SET DEFAULT nextval('public.items_itemsale_id_seq'::regclass);


--
-- TOC entry 9784 (class 2604 OID 5734323)
-- Name: items_itemsale_brands id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale_brands ALTER COLUMN id SET DEFAULT nextval('public.items_itemsale_brands_id_seq'::regclass);


--
-- TOC entry 9785 (class 2604 OID 5734331)
-- Name: items_itemsalecategory id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsalecategory ALTER COLUMN id SET DEFAULT nextval('public.items_itemsalecategory_id_seq'::regclass);


--
-- TOC entry 9797 (class 2604 OID 5748581)
-- Name: items_itemshopifyrecord id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemshopifyrecord ALTER COLUMN id SET DEFAULT nextval('public.items_itemshopifyrecord_id_seq'::regclass);


--
-- TOC entry 9614 (class 2604 OID 107155)
-- Name: items_itemtype id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemtype ALTER COLUMN id SET DEFAULT nextval('public.items_itemtype_id_seq'::regclass);


--
-- TOC entry 9811 (class 2604 OID 6001360)
-- Name: items_missingattachment id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_missingattachment ALTER COLUMN id SET DEFAULT nextval('public.items_missingattachment_id_seq'::regclass);


--
-- TOC entry 9810 (class 2604 OID 6001352)
-- Name: items_odor id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_odor ALTER COLUMN id SET DEFAULT nextval('public.items_odor_id_seq'::regclass);


--
-- TOC entry 9746 (class 2604 OID 1381500)
-- Name: items_prebuystylecolor id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolor ALTER COLUMN id SET DEFAULT nextval('public.items_prebuystylecolor_id_seq'::regclass);


--
-- TOC entry 9748 (class 2604 OID 1381527)
-- Name: items_prebuystylecolorimage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorimage ALTER COLUMN id SET DEFAULT nextval('public.items_prebuystylecolorimage_id_seq'::regclass);


--
-- TOC entry 9796 (class 2604 OID 5748181)
-- Name: items_prebuystylecolorpdf id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorpdf ALTER COLUMN id SET DEFAULT nextval('public.items_prebuystylecolorpdf_id_seq'::regclass);


--
-- TOC entry 9747 (class 2604 OID 1381519)
-- Name: items_prebuystylecolorrating id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorrating ALTER COLUMN id SET DEFAULT nextval('public.items_prebuystylecolorrating_id_seq'::regclass);


--
-- TOC entry 9808 (class 2604 OID 6001333)
-- Name: items_qcfeedback id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_qcfeedback ALTER COLUMN id SET DEFAULT nextval('public.items_qcfeedback_id_seq'::regclass);


--
-- TOC entry 9760 (class 2604 OID 2448649)
-- Name: items_rack id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_rack ALTER COLUMN id SET DEFAULT nextval('public.items_rack_id_seq'::regclass);


--
-- TOC entry 9761 (class 2604 OID 2448659)
-- Name: items_racklocation id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_racklocation ALTER COLUMN id SET DEFAULT nextval('public.items_racklocation_id_seq'::regclass);


--
-- TOC entry 9798 (class 2604 OID 5749045)
-- Name: items_row id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_row ALTER COLUMN id SET DEFAULT nextval('public.items_row_id_seq'::regclass);


--
-- TOC entry 9800 (class 2604 OID 5751090)
-- Name: items_sizeratingssummary id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_sizeratingssummary ALTER COLUMN id SET DEFAULT nextval('public.items_sizeratingssummary_id_seq'::regclass);


--
-- TOC entry 9809 (class 2604 OID 6001344)
-- Name: items_stain id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stain ALTER COLUMN id SET DEFAULT nextval('public.items_stain_id_seq'::regclass);


--
-- TOC entry 9615 (class 2604 OID 107157)
-- Name: items_style id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_style ALTER COLUMN id SET DEFAULT nextval('public.items_style_id_seq'::regclass);


--
-- TOC entry 9616 (class 2604 OID 107158)
-- Name: items_stylecolor id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolor ALTER COLUMN id SET DEFAULT nextval('public.items_stylecolor_id_seq'::regclass);


--
-- TOC entry 9681 (class 2604 OID 107160)
-- Name: items_stylecolorcollection id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection ALTER COLUMN id SET DEFAULT nextval('public.items_stylecolorcollection_id_seq'::regclass);


--
-- TOC entry 9740 (class 2604 OID 1151640)
-- Name: items_stylecolorcollection_excluded_style_colors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_excluded_style_colors ALTER COLUMN id SET DEFAULT nextval('public.items_stylecolorcollection_excluded_style_colors_id_seq'::regclass);


--
-- TOC entry 9682 (class 2604 OID 107161)
-- Name: items_stylecolorcollection_style_colors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_style_colors ALTER COLUMN id SET DEFAULT nextval('public.items_stylecolorcollection_style_colors_id_seq'::regclass);


--
-- TOC entry 9620 (class 2604 OID 107162)
-- Name: items_stylecolorimage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorimage ALTER COLUMN id SET DEFAULT nextval('public.items_stylecolorimage_id_seq'::regclass);


--
-- TOC entry 9623 (class 2604 OID 107163)
-- Name: items_stylecolorlike id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorlike ALTER COLUMN id SET DEFAULT nextval('public.items_stylecolorlike_id_seq'::regclass);


--
-- TOC entry 9729 (class 2604 OID 657524)
-- Name: items_stylecolormergeevent id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolormergeevent ALTER COLUMN id SET DEFAULT nextval('public.items_stylecolormergeevent_id_seq'::regclass);


--
-- TOC entry 9683 (class 2604 OID 107164)
-- Name: items_stylecolorsection id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorsection ALTER COLUMN id SET DEFAULT nextval('public.items_stylecolorsection_id_seq'::regclass);


--
-- TOC entry 9766 (class 2604 OID 4588213)
-- Name: items_stylematerial id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylematerial ALTER COLUMN id SET DEFAULT nextval('public.items_stylematerial_id_seq'::regclass);


--
-- TOC entry 9684 (class 2604 OID 107165)
-- Name: locations_location id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_location ALTER COLUMN id SET DEFAULT nextval('public.locations_location_id_seq'::regclass);


--
-- TOC entry 9685 (class 2604 OID 107166)
-- Name: locations_pickuplocation id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocation ALTER COLUMN id SET DEFAULT nextval('public.locations_pickuplocation_id_seq'::regclass);


--
-- TOC entry 9762 (class 2604 OID 2569193)
-- Name: locations_pickuplocationkiosk id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationkiosk ALTER COLUMN id SET DEFAULT nextval('public.locations_pickuplocationkiosk_id_seq'::regclass);


--
-- TOC entry 9764 (class 2604 OID 2569201)
-- Name: locations_pickuplocationkioskcheckin id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationkioskcheckin ALTER COLUMN id SET DEFAULT nextval('public.locations_pickuplocationkioskcheckin_id_seq'::regclass);


--
-- TOC entry 9775 (class 2604 OID 5406965)
-- Name: locations_pickuplocationtiming id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationtiming ALTER COLUMN id SET DEFAULT nextval('public.locations_pickuplocationtiming_id_seq'::regclass);


--
-- TOC entry 9795 (class 2604 OID 5746854)
-- Name: ops_opsevent id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ops_opsevent ALTER COLUMN id SET DEFAULT nextval('public.ops_opsevent_id_seq'::regclass);


--
-- TOC entry 9686 (class 2604 OID 107167)
-- Name: opz_stylisttask id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.opz_stylisttask ALTER COLUMN id SET DEFAULT nextval('public.opz_stylisttask_id_seq'::regclass);


--
-- TOC entry 9687 (class 2604 OID 107168)
-- Name: orders_order id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders_order ALTER COLUMN id SET DEFAULT nextval('public.orders_order_id_seq'::regclass);


--
-- TOC entry 9688 (class 2604 OID 107169)
-- Name: orders_orderitem id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders_orderitem ALTER COLUMN id SET DEFAULT nextval('public.orders_orderitem_id_seq'::regclass);


--
-- TOC entry 9806 (class 2604 OID 6000465)
-- Name: packages_calculatedoutboundshippingoption id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_calculatedoutboundshippingoption ALTER COLUMN id SET DEFAULT nextval('public.packages_calculatedoutboundshippingoption_id_seq'::regclass);


--
-- TOC entry 9689 (class 2604 OID 107170)
-- Name: packages_deliveryhistory id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_deliveryhistory ALTER COLUMN id SET DEFAULT nextval('public.packages_deliveryhistory_id_seq'::regclass);


--
-- TOC entry 9756 (class 2604 OID 1887536)
-- Name: packages_outboundshippingoption id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_outboundshippingoption ALTER COLUMN id SET DEFAULT nextval('public.packages_outboundshippingoption_id_seq'::regclass);


--
-- TOC entry 9774 (class 2604 OID 5221532)
-- Name: packages_outboundshippingoptionnoservicedate id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_outboundshippingoptionnoservicedate ALTER COLUMN id SET DEFAULT nextval('public.packages_outboundshippingoptionnoservicedate_id_seq'::regclass);


--
-- TOC entry 9690 (class 2604 OID 107171)
-- Name: packages_package id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package ALTER COLUMN id SET DEFAULT nextval('public.packages_package_id_seq'::regclass);


--
-- TOC entry 9692 (class 2604 OID 107172)
-- Name: packages_package_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items ALTER COLUMN id SET DEFAULT nextval('public.packages_package_items_id_seq'::regclass);


--
-- TOC entry 9693 (class 2604 OID 107175)
-- Name: packages_packagegift id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packagegift ALTER COLUMN id SET DEFAULT nextval('public.packages_packagegift_id_seq'::regclass);


--
-- TOC entry 9769 (class 2604 OID 4826876)
-- Name: packages_packageitemreplacement id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemreplacement ALTER COLUMN id SET DEFAULT nextval('public.packages_packageitemreplacement_id_seq'::regclass);


--
-- TOC entry 9792 (class 2604 OID 5741295)
-- Name: packages_packageitemsurvey id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurvey ALTER COLUMN id SET DEFAULT nextval('public.packages_packageitemsurvey_id_seq'::regclass);


--
-- TOC entry 9790 (class 2604 OID 5741273)
-- Name: packages_packageitemsurveyprimarychoice id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurveyprimarychoice ALTER COLUMN id SET DEFAULT nextval('public.packages_packageitemsurveyprimarychoice_id_seq'::regclass);


--
-- TOC entry 9791 (class 2604 OID 5741284)
-- Name: packages_packageitemsurveysecondarychoice id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurveysecondarychoice ALTER COLUMN id SET DEFAULT nextval('public.packages_packageitemsurveysecondarychoice_id_seq'::regclass);


--
-- TOC entry 9802 (class 2604 OID 5752722)
-- Name: packages_packinglistrequest id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packinglistrequest ALTER COLUMN id SET DEFAULT nextval('public.packages_packinglistrequest_id_seq'::regclass);


--
-- TOC entry 9694 (class 2604 OID 107177)
-- Name: packages_returnpackage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_returnpackage ALTER COLUMN id SET DEFAULT nextval('public.packages_returnpackage_id_seq'::regclass);


--
-- TOC entry 9695 (class 2604 OID 107178)
-- Name: packages_returnpackageitem id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_returnpackageitem ALTER COLUMN id SET DEFAULT nextval('public.packages_returnpackageitem_id_seq'::regclass);


--
-- TOC entry 9788 (class 2604 OID 5736287)
-- Name: packages_reusablebag id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_reusablebag ALTER COLUMN id SET DEFAULT nextval('public.packages_reusablebag_id_seq'::regclass);


--
-- TOC entry 9789 (class 2604 OID 5736300)
-- Name: packages_reusablebagevent id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_reusablebagevent ALTER COLUMN id SET DEFAULT nextval('public.packages_reusablebagevent_id_seq'::regclass);


--
-- TOC entry 9777 (class 2604 OID 5724903)
-- Name: packages_shippingzonemap id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_shippingzonemap ALTER COLUMN id SET DEFAULT nextval('public.packages_shippingzonemap_id_seq'::regclass);


--
-- TOC entry 9696 (class 2604 OID 107179)
-- Name: plans_bonusitem id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_bonusitem ALTER COLUMN id SET DEFAULT nextval('public.plans_bonusitem_id_seq'::regclass);


--
-- TOC entry 9783 (class 2604 OID 5732852)
-- Name: plans_cancelooccharge id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelooccharge ALTER COLUMN id SET DEFAULT nextval('public.plans_cancelooccharge_id_seq'::regclass);


--
-- TOC entry 9739 (class 2604 OID 974880)
-- Name: plans_cancelreason id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreason ALTER COLUMN id SET DEFAULT nextval('public.plans_cancelreason_id_seq'::regclass);


--
-- TOC entry 9786 (class 2604 OID 5735109)
-- Name: plans_cancelreasonprimary id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreasonprimary ALTER COLUMN id SET DEFAULT nextval('public.plans_cancelreasonprimary_id_seq'::regclass);


--
-- TOC entry 9787 (class 2604 OID 5735117)
-- Name: plans_cancelreasonsecondary id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreasonsecondary ALTER COLUMN id SET DEFAULT nextval('public.plans_cancelreasonsecondary_id_seq'::regclass);


--
-- TOC entry 9758 (class 2604 OID 2394314)
-- Name: plans_creditbalanceadjustmentevent id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_creditbalanceadjustmentevent ALTER COLUMN id SET DEFAULT nextval('public.plans_creditbalanceadjustmentevent_id_seq'::regclass);


--
-- TOC entry 9741 (class 2604 OID 1154981)
-- Name: plans_leadsource id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_leadsource ALTER COLUMN id SET DEFAULT nextval('public.plans_leadsource_id_seq'::regclass);


--
-- TOC entry 9697 (class 2604 OID 107180)
-- Name: plans_payment id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_payment ALTER COLUMN id SET DEFAULT nextval('public.plans_payment_id_seq'::regclass);


--
-- TOC entry 9698 (class 2604 OID 107181)
-- Name: plans_plan id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plan ALTER COLUMN id SET DEFAULT nextval('public.plans_plan_id_seq'::regclass);


--
-- TOC entry 9801 (class 2604 OID 5751508)
-- Name: plans_planprice id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planprice ALTER COLUMN id SET DEFAULT nextval('public.plans_planprice_id_seq'::regclass);


--
-- TOC entry 9699 (class 2604 OID 107182)
-- Name: plans_planshipment id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planshipment ALTER COLUMN id SET DEFAULT nextval('public.plans_planshipment_id_seq'::regclass);


--
-- TOC entry 9700 (class 2604 OID 107183)
-- Name: plans_stripeorder id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripeorder ALTER COLUMN id SET DEFAULT nextval('public.plans_stripeorder_id_seq'::regclass);


--
-- TOC entry 9701 (class 2604 OID 107184)
-- Name: plans_stripeorderitem id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripeorderitem ALTER COLUMN id SET DEFAULT nextval('public.plans_stripeorderitem_id_seq'::regclass);


--
-- TOC entry 9702 (class 2604 OID 107185)
-- Name: plans_stripewebhookevent id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripewebhookevent ALTER COLUMN id SET DEFAULT nextval('public.plans_stripewebhookevent_id_seq'::regclass);


--
-- TOC entry 9703 (class 2604 OID 107186)
-- Name: plans_subscription id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscription ALTER COLUMN id SET DEFAULT nextval('public.plans_subscription_id_seq'::regclass);


--
-- TOC entry 9704 (class 2604 OID 107187)
-- Name: plans_subscriptionstatusevent id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscriptionstatusevent ALTER COLUMN id SET DEFAULT nextval('public.plans_subscriptionstatusevent_id_seq'::regclass);


--
-- TOC entry 9705 (class 2604 OID 107188)
-- Name: promotions_itempromotion id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itempromotion ALTER COLUMN id SET DEFAULT nextval('public.promotions_itempromotion_id_seq'::regclass);


--
-- TOC entry 9770 (class 2604 OID 4959929)
-- Name: promotions_itemsalepromotion id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itemsalepromotion ALTER COLUMN id SET DEFAULT nextval('public.promotions_itemsalepromotion_id_seq'::regclass);


--
-- TOC entry 9771 (class 2604 OID 4959939)
-- Name: promotions_itemsalepromotionpurchase id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itemsalepromotionpurchase ALTER COLUMN id SET DEFAULT nextval('public.promotions_itemsalepromotionpurchase_id_seq'::regclass);


--
-- TOC entry 9706 (class 2604 OID 107189)
-- Name: promotions_promotion id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion ALTER COLUMN id SET DEFAULT nextval('public.promotions_promotion_id_seq'::regclass);


--
-- TOC entry 9707 (class 2604 OID 107190)
-- Name: promotions_promotion_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion_plans ALTER COLUMN id SET DEFAULT nextval('public.promotions_promotion_plans_id_seq'::regclass);


--
-- TOC entry 9708 (class 2604 OID 107191)
-- Name: promotions_stripecoupon id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_stripecoupon ALTER COLUMN id SET DEFAULT nextval('public.promotions_stripecoupon_id_seq'::regclass);


--
-- TOC entry 9781 (class 2604 OID 5730132)
-- Name: purchaseorders_purchaseorder id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseorder ALTER COLUMN id SET DEFAULT nextval('public.purchaseorders_purchaseorder_id_seq'::regclass);


--
-- TOC entry 9799 (class 2604 OID 5749445)
-- Name: purchaseorders_purchaseordernote id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseordernote ALTER COLUMN id SET DEFAULT nextval('public.purchaseorders_purchaseordernote_id_seq'::regclass);


--
-- TOC entry 9782 (class 2604 OID 5730143)
-- Name: purchaseorders_purchaseordershipment id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseordershipment ALTER COLUMN id SET DEFAULT nextval('public.purchaseorders_purchaseordershipment_id_seq'::regclass);


--
-- TOC entry 9709 (class 2604 OID 107192)
-- Name: scores_fitscore id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scores_fitscore ALTER COLUMN id SET DEFAULT nextval('public.scores_fitscore_id_seq'::regclass);


--
-- TOC entry 9710 (class 2604 OID 107193)
-- Name: scores_score id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scores_score ALTER COLUMN id SET DEFAULT nextval('public.scores_score_id_seq'::regclass);


--
-- TOC entry 9803 (class 2604 OID 5761120)
-- Name: silk_profile id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_profile ALTER COLUMN id SET DEFAULT nextval('public.silk_profile_id_seq'::regclass);


--
-- TOC entry 9805 (class 2604 OID 5761160)
-- Name: silk_profile_queries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_profile_queries ALTER COLUMN id SET DEFAULT nextval('public.silk_profile_queries_id_seq'::regclass);


--
-- TOC entry 9804 (class 2604 OID 5761149)
-- Name: silk_sqlquery id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_sqlquery ALTER COLUMN id SET DEFAULT nextval('public.silk_sqlquery_id_seq'::regclass);


--
-- TOC entry 9768 (class 2604 OID 4674468)
-- Name: styleprofiles_clientstylistcasenote id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_clientstylistcasenote ALTER COLUMN id SET DEFAULT nextval('public.styleprofiles_clientstylistcasenote_id_seq'::regclass);


--
-- TOC entry 9732 (class 2604 OID 786444)
-- Name: styleprofiles_signupreason id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_signupreason ALTER COLUMN id SET DEFAULT nextval('public.styleprofiles_signupreason_id_seq'::regclass);


--
-- TOC entry 9767 (class 2604 OID 4612334)
-- Name: styleprofiles_styleclusterbrandscores id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleclusterbrandscores ALTER COLUMN id SET DEFAULT nextval('public.styleprofiles_styleclusterbrandscores_id_seq'::regclass);


--
-- TOC entry 9730 (class 2604 OID 786416)
-- Name: styleprofiles_stylecolorcluster id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorcluster ALTER COLUMN id SET DEFAULT nextval('public.styleprofiles_stylecolorcluster_id_seq'::regclass);


--
-- TOC entry 9742 (class 2604 OID 1202824)
-- Name: styleprofiles_stylecolorclusteritems id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusteritems ALTER COLUMN id SET DEFAULT nextval('public.styleprofiles_stylecolorclusteritems_id_seq'::regclass);


--
-- TOC entry 9731 (class 2604 OID 786436)
-- Name: styleprofiles_stylecolorclusterlikes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusterlikes ALTER COLUMN id SET DEFAULT nextval('public.styleprofiles_stylecolorclusterlikes_id_seq'::regclass);


--
-- TOC entry 9711 (class 2604 OID 107194)
-- Name: styleprofiles_styleprofile id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofile ALTER COLUMN id SET DEFAULT nextval('public.styleprofiles_styleprofile_id_seq'::regclass);


--
-- TOC entry 9712 (class 2604 OID 107195)
-- Name: styleprofiles_styleprofilelikes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofilelikes ALTER COLUMN id SET DEFAULT nextval('public.styleprofiles_styleprofilelikes_id_seq'::regclass);


--
-- TOC entry 9713 (class 2604 OID 107196)
-- Name: styleprofiles_styleprofilesize id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofilesize ALTER COLUMN id SET DEFAULT nextval('public.styleprofiles_styleprofilesize_id_seq'::regclass);


--
-- TOC entry 9744 (class 2604 OID 1234736)
-- Name: task_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_events ALTER COLUMN id SET DEFAULT nextval('public.task_events_id_seq'::regclass);


--
-- TOC entry 9743 (class 2604 OID 1234713)
-- Name: tasks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks ALTER COLUMN id SET DEFAULT nextval('public.tasks_id_seq'::regclass);


--
-- TOC entry 9714 (class 2604 OID 107197)
-- Name: zip_codes_states id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.zip_codes_states ALTER COLUMN id SET DEFAULT nextval('public.zip_codes_states_id_seq'::regclass);


--
-- TOC entry 9885 (class 2606 OID 198128)
-- Name: auth_group auth_group_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_group
    ADD CONSTRAINT auth_group_name_key UNIQUE (name);


--
-- TOC entry 9891 (class 2606 OID 198037)
-- Name: auth_group_permissions auth_group_permissions_group_id_0cd325b0_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_group_permissions
    ADD CONSTRAINT auth_group_permissions_group_id_0cd325b0_uniq UNIQUE (group_id, permission_id);


--
-- TOC entry 9893 (class 2606 OID 198039)
-- Name: auth_group_permissions auth_group_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_group_permissions
    ADD CONSTRAINT auth_group_permissions_pkey PRIMARY KEY (id);


--
-- TOC entry 9887 (class 2606 OID 198130)
-- Name: auth_group auth_group_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_group
    ADD CONSTRAINT auth_group_pkey PRIMARY KEY (id);


--
-- TOC entry 9896 (class 2606 OID 197693)
-- Name: auth_permission auth_permission_content_type_id_01ab375a_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_permission
    ADD CONSTRAINT auth_permission_content_type_id_01ab375a_uniq UNIQUE (content_type_id, codename);


--
-- TOC entry 9898 (class 2606 OID 197695)
-- Name: auth_permission auth_permission_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_permission
    ADD CONSTRAINT auth_permission_pkey PRIMARY KEY (id);


--
-- TOC entry 9900 (class 2606 OID 948369)
-- Name: auth_user auth_user_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user
    ADD CONSTRAINT auth_user_email_key UNIQUE (email);


--
-- TOC entry 9909 (class 2606 OID 197863)
-- Name: auth_user_groups auth_user_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_groups
    ADD CONSTRAINT auth_user_groups_pkey PRIMARY KEY (id);


--
-- TOC entry 9911 (class 2606 OID 197865)
-- Name: auth_user_groups auth_user_groups_user_id_94350c0c_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_groups
    ADD CONSTRAINT auth_user_groups_user_id_94350c0c_uniq UNIQUE (user_id, group_id);


--
-- TOC entry 9902 (class 2606 OID 195554)
-- Name: auth_user auth_user_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user
    ADD CONSTRAINT auth_user_pkey PRIMARY KEY (id);


--
-- TOC entry 9915 (class 2606 OID 198008)
-- Name: auth_user_user_permissions auth_user_user_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_user_permissions
    ADD CONSTRAINT auth_user_user_permissions_pkey PRIMARY KEY (id);


--
-- TOC entry 9917 (class 2606 OID 198010)
-- Name: auth_user_user_permissions auth_user_user_permissions_user_id_14a6b632_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_user_permissions
    ADD CONSTRAINT auth_user_user_permissions_user_id_14a6b632_uniq UNIQUE (user_id, permission_id);


--
-- TOC entry 9905 (class 2606 OID 195625)
-- Name: auth_user auth_user_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user
    ADD CONSTRAINT auth_user_username_key UNIQUE (username);


--
-- TOC entry 9920 (class 2606 OID 198181)
-- Name: authtoken_token authtoken_token_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authtoken_token
    ADD CONSTRAINT authtoken_token_pkey PRIMARY KEY (key);


--
-- TOC entry 9922 (class 2606 OID 198183)
-- Name: authtoken_token authtoken_token_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authtoken_token
    ADD CONSTRAINT authtoken_token_user_id_key UNIQUE (user_id);


--
-- TOC entry 10596 (class 2606 OID 5709937)
-- Name: awsdms_ddl_audit awsdms_ddl_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.awsdms_ddl_audit
    ADD CONSTRAINT awsdms_ddl_audit_pkey PRIMARY KEY (c_key);


--
-- TOC entry 9841 (class 2606 OID 197501)
-- Name: brands_brand brands_brand_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brand
    ADD CONSTRAINT brands_brand_name_key UNIQUE (name);


--
-- TOC entry 9843 (class 2606 OID 197503)
-- Name: brands_brand brands_brand_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brand
    ADD CONSTRAINT brands_brand_pkey PRIMARY KEY (id);


--
-- TOC entry 10358 (class 2606 OID 341274)
-- Name: brands_brandcluster brands_brandcluster_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandcluster
    ADD CONSTRAINT brands_brandcluster_pkey PRIMARY KEY (id);


--
-- TOC entry 10353 (class 2606 OID 341266)
-- Name: brands_brandclusterclient brands_brandclusterclient_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandclusterclient
    ADD CONSTRAINT brands_brandclusterclient_pkey PRIMARY KEY (id);


--
-- TOC entry 9926 (class 2606 OID 196235)
-- Name: brands_brandlike brands_brandlike_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandlike
    ADD CONSTRAINT brands_brandlike_pkey PRIMARY KEY (id);


--
-- TOC entry 10527 (class 2606 OID 2448501)
-- Name: brands_vendor brands_vendor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendor
    ADD CONSTRAINT brands_vendor_pkey PRIMARY KEY (id);


--
-- TOC entry 10610 (class 2606 OID 5730110)
-- Name: brands_vendorcontact brands_vendorcontact_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorcontact
    ADD CONSTRAINT brands_vendorcontact_pkey PRIMARY KEY (id);


--
-- TOC entry 10606 (class 2606 OID 5730097)
-- Name: brands_vendorlocation brands_vendorlocation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorlocation
    ADD CONSTRAINT brands_vendorlocation_pkey PRIMARY KEY (id);


--
-- TOC entry 10608 (class 2606 OID 5730099)
-- Name: brands_vendorlocation brands_vendorlocation_vendor_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorlocation
    ADD CONSTRAINT brands_vendorlocation_vendor_id_key UNIQUE (vendor_id);


--
-- TOC entry 10602 (class 2606 OID 5730084)
-- Name: brands_vendorrepagencylocation brands_vendorrepagencylocation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorrepagencylocation
    ADD CONSTRAINT brands_vendorrepagencylocation_pkey PRIMARY KEY (id);


--
-- TOC entry 10604 (class 2606 OID 5730086)
-- Name: brands_vendorrepagencylocation brands_vendorrepagencylocation_vendor_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorrepagencylocation
    ADD CONSTRAINT brands_vendorrepagencylocation_vendor_id_key UNIQUE (vendor_id);


--
-- TOC entry 10926 (class 2606 OID 6021288)
-- Name: checkpoint_blobs checkpoint_blobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.checkpoint_blobs
    ADD CONSTRAINT checkpoint_blobs_pkey PRIMARY KEY (thread_id, checkpoint_ns, channel, version);


--
-- TOC entry 10921 (class 2606 OID 6021269)
-- Name: checkpoint_migrations checkpoint_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.checkpoint_migrations
    ADD CONSTRAINT checkpoint_migrations_pkey PRIMARY KEY (v);


--
-- TOC entry 10929 (class 2606 OID 6021297)
-- Name: checkpoint_writes checkpoint_writes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.checkpoint_writes
    ADD CONSTRAINT checkpoint_writes_pkey PRIMARY KEY (thread_id, checkpoint_ns, checkpoint_id, task_id, idx);


--
-- TOC entry 10923 (class 2606 OID 6021279)
-- Name: checkpoints checkpoints_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.checkpoints
    ADD CONSTRAINT checkpoints_pkey PRIMARY KEY (thread_id, checkpoint_ns, checkpoint_id);


--
-- TOC entry 10803 (class 2606 OID 6009180)
-- Name: clients_caseslotrollover clients_caseslotrollover_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_caseslotrollover
    ADD CONSTRAINT clients_caseslotrollover_pkey PRIMARY KEY (id);


--
-- TOC entry 9930 (class 2606 OID 195774)
-- Name: clients_client clients_client_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_client
    ADD CONSTRAINT clients_client_pkey PRIMARY KEY (user_id);


--
-- TOC entry 9933 (class 2606 OID 223545)
-- Name: clients_client clients_client_referral_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_client
    ADD CONSTRAINT clients_client_referral_code_key UNIQUE (referral_code);


--
-- TOC entry 10379 (class 2606 OID 502118)
-- Name: clients_clientaggregatednotificationsconfig clients_clientaggregatednotificationsconfig_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientaggregatednotificationsconfig
    ADD CONSTRAINT clients_clientaggregatednotificationsconfig_pkey PRIMARY KEY (id);


--
-- TOC entry 9936 (class 2606 OID 196765)
-- Name: clients_clientbilling clients_clientbilling_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientbilling
    ADD CONSTRAINT clients_clientbilling_pkey PRIMARY KEY (client_id);


--
-- TOC entry 10753 (class 2606 OID 6001303)
-- Name: clients_clientcard clients_clientcard_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientcard
    ADD CONSTRAINT clients_clientcard_pkey PRIMARY KEY (id);


--
-- TOC entry 9942 (class 2606 OID 194991)
-- Name: clients_clientevent clients_clientevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientevent
    ADD CONSTRAINT clients_clientevent_pkey PRIMARY KEY (id);


--
-- TOC entry 10392 (class 2606 OID 544691)
-- Name: clients_clientfollow clients_clientfollow_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientfollow
    ADD CONSTRAINT clients_clientfollow_pkey PRIMARY KEY (id);


--
-- TOC entry 9946 (class 2606 OID 196980)
-- Name: clients_clientnotes clients_clientnotes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientnotes
    ADD CONSTRAINT clients_clientnotes_pkey PRIMARY KEY (id);


--
-- TOC entry 10383 (class 2606 OID 502135)
-- Name: clients_clientnotification clients_clientnotification_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientnotification
    ADD CONSTRAINT clients_clientnotification_pkey PRIMARY KEY (id);


--
-- TOC entry 10388 (class 2606 OID 502143)
-- Name: clients_clientpendingnotification clients_clientpendingnotification_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientpendingnotification
    ADD CONSTRAINT clients_clientpendingnotification_pkey PRIMARY KEY (id);


--
-- TOC entry 10334 (class 2606 OID 223524)
-- Name: clients_clientreferral clients_clientreferral_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientreferral
    ADD CONSTRAINT clients_clientreferral_pkey PRIMARY KEY (id);


--
-- TOC entry 9948 (class 2606 OID 197126)
-- Name: clients_clientsettings clients_clientsettings_client_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientsettings
    ADD CONSTRAINT clients_clientsettings_client_id_key UNIQUE (client_id);


--
-- TOC entry 9950 (class 2606 OID 197128)
-- Name: clients_clientsettings clients_clientsettings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientsettings
    ADD CONSTRAINT clients_clientsettings_pkey PRIMARY KEY (id);


--
-- TOC entry 9953 (class 2606 OID 197591)
-- Name: clients_profileimage clients_profileimage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_profileimage
    ADD CONSTRAINT clients_profileimage_pkey PRIMARY KEY (id);


--
-- TOC entry 10340 (class 2606 OID 223535)
-- Name: clients_referralcampaign clients_referralcampaign_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralcampaign
    ADD CONSTRAINT clients_referralcampaign_pkey PRIMARY KEY (id);


--
-- TOC entry 10518 (class 2606 OID 1992761)
-- Name: clients_referralcampaignplandiscount clients_referralcampaignplandiscount_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralcampaignplandiscount
    ADD CONSTRAINT clients_referralcampaignplandiscount_pkey PRIMARY KEY (id);


--
-- TOC entry 10344 (class 2606 OID 223543)
-- Name: clients_referralconversion clients_referralconversion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralconversion
    ADD CONSTRAINT clients_referralconversion_pkey PRIMARY KEY (id);


--
-- TOC entry 10679 (class 2606 OID 5746434)
-- Name: clients_tokenimpersonation clients_tokenimpersonation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_tokenimpersonation
    ADD CONSTRAINT clients_tokenimpersonation_pkey PRIMARY KEY (id);


--
-- TOC entry 9960 (class 2606 OID 107210)
-- Name: closets_closet_items closets_closet_items_closet_id_4084048f_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closet_items
    ADD CONSTRAINT closets_closet_items_closet_id_4084048f_uniq UNIQUE (closet_id, item_id);


--
-- TOC entry 9963 (class 2606 OID 107219)
-- Name: closets_closet_items closets_closet_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closet_items
    ADD CONSTRAINT closets_closet_items_pkey PRIMARY KEY (id);


--
-- TOC entry 9956 (class 2606 OID 195323)
-- Name: closets_closet closets_closet_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closet
    ADD CONSTRAINT closets_closet_pkey PRIMARY KEY (id);


--
-- TOC entry 9967 (class 2606 OID 195234)
-- Name: closets_closetlikes closets_closetlikes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closetlikes
    ADD CONSTRAINT closets_closetlikes_pkey PRIMARY KEY (id);


--
-- TOC entry 9971 (class 2606 OID 196828)
-- Name: closets_closetselected closets_closetselected_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closetselected
    ADD CONSTRAINT closets_closetselected_pkey PRIMARY KEY (id);


--
-- TOC entry 10550 (class 2606 OID 3907996)
-- Name: closets_stylingrequestfullfillment closets_stylingrequestfullfillment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_stylingrequestfullfillment
    ADD CONSTRAINT closets_stylingrequestfullfillment_pkey PRIMARY KEY (id);


--
-- TOC entry 9974 (class 2606 OID 197786)
-- Name: community_announcement community_announcement_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement
    ADD CONSTRAINT community_announcement_pkey PRIMARY KEY (id);


--
-- TOC entry 9976 (class 2606 OID 198156)
-- Name: community_announcement_style_colors community_announcement_s_announcement_id_stylecol_89cced8d_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_style_colors
    ADD CONSTRAINT community_announcement_s_announcement_id_stylecol_89cced8d_uniq UNIQUE (announcement_id, stylecolor_id);


--
-- TOC entry 9979 (class 2606 OID 198159)
-- Name: community_announcement_style_colors community_announcement_style_colors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_style_colors
    ADD CONSTRAINT community_announcement_style_colors_pkey PRIMARY KEY (id);


--
-- TOC entry 9982 (class 2606 OID 198199)
-- Name: community_announcement_tags community_announcement_t_announcement_id_tag_id_722a4dff_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_tags
    ADD CONSTRAINT community_announcement_t_announcement_id_tag_id_722a4dff_uniq UNIQUE (announcement_id, tag_id);


--
-- TOC entry 9985 (class 2606 OID 198202)
-- Name: community_announcement_tags community_announcement_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_tags
    ADD CONSTRAINT community_announcement_tags_pkey PRIMARY KEY (id);


--
-- TOC entry 9990 (class 2606 OID 198027)
-- Name: community_announcementimage community_announcementimage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcementimage
    ADD CONSTRAINT community_announcementimage_pkey PRIMARY KEY (id);


--
-- TOC entry 9994 (class 2606 OID 197145)
-- Name: community_feeditem community_feeditem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem
    ADD CONSTRAINT community_feeditem_pkey PRIMARY KEY (id);


--
-- TOC entry 9997 (class 2606 OID 197605)
-- Name: community_feeditem_style_colors community_feeditem_style_colors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_style_colors
    ADD CONSTRAINT community_feeditem_style_colors_pkey PRIMARY KEY (id);


--
-- TOC entry 10000 (class 2606 OID 197608)
-- Name: community_feeditem_style_colors community_feeditem_style_feeditem_id_stylecolor_i_29854bd3_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_style_colors
    ADD CONSTRAINT community_feeditem_style_feeditem_id_stylecolor_i_29854bd3_uniq UNIQUE (feeditem_id, stylecolor_id);


--
-- TOC entry 10003 (class 2606 OID 197674)
-- Name: community_feeditem_tags community_feeditem_tags_feeditem_id_tag_id_4303f1fd_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_tags
    ADD CONSTRAINT community_feeditem_tags_feeditem_id_tag_id_4303f1fd_uniq UNIQUE (feeditem_id, tag_id);


--
-- TOC entry 10005 (class 2606 OID 197676)
-- Name: community_feeditem_tags community_feeditem_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_tags
    ADD CONSTRAINT community_feeditem_tags_pkey PRIMARY KEY (id);


--
-- TOC entry 10010 (class 2606 OID 197447)
-- Name: community_feeditemcomment community_feeditemcomment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemcomment
    ADD CONSTRAINT community_feeditemcomment_pkey PRIMARY KEY (id);


--
-- TOC entry 10510 (class 2606 OID 1664264)
-- Name: community_feeditemcommentmembertag community_feeditemcommentmembertag_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemcommentmembertag
    ADD CONSTRAINT community_feeditemcommentmembertag_pkey PRIMARY KEY (id);


--
-- TOC entry 10014 (class 2606 OID 196950)
-- Name: community_feeditemlike community_feeditemlike_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemlike
    ADD CONSTRAINT community_feeditemlike_pkey PRIMARY KEY (id);


--
-- TOC entry 10506 (class 2606 OID 1664256)
-- Name: community_feeditemmembertag community_feeditemmembertag_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemmembertag
    ADD CONSTRAINT community_feeditemmembertag_pkey PRIMARY KEY (id);


--
-- TOC entry 10363 (class 2606 OID 379572)
-- Name: community_genericfeeditem_style_colors community_genericfeedite_genericfeeditem_id_style_959035b0_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_style_colors
    ADD CONSTRAINT community_genericfeedite_genericfeeditem_id_style_959035b0_uniq UNIQUE (genericfeeditem_id, stylecolor_id);


--
-- TOC entry 10369 (class 2606 OID 379586)
-- Name: community_genericfeeditem_tags community_genericfeedite_genericfeeditem_id_tag_i_faa2f5e4_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_tags
    ADD CONSTRAINT community_genericfeedite_genericfeeditem_id_tag_i_faa2f5e4_uniq UNIQUE (genericfeeditem_id, tag_id);


--
-- TOC entry 10361 (class 2606 OID 379527)
-- Name: community_genericfeeditem community_genericfeeditem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem
    ADD CONSTRAINT community_genericfeeditem_pkey PRIMARY KEY (id);


--
-- TOC entry 10366 (class 2606 OID 379535)
-- Name: community_genericfeeditem_style_colors community_genericfeeditem_style_colors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_style_colors
    ADD CONSTRAINT community_genericfeeditem_style_colors_pkey PRIMARY KEY (id);


--
-- TOC entry 10372 (class 2606 OID 379543)
-- Name: community_genericfeeditem_tags community_genericfeeditem_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_tags
    ADD CONSTRAINT community_genericfeeditem_tags_pkey PRIMARY KEY (id);


--
-- TOC entry 10377 (class 2606 OID 379554)
-- Name: community_genericfeeditemimage community_genericfeeditemimage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditemimage
    ADD CONSTRAINT community_genericfeeditemimage_pkey PRIMARY KEY (id);


--
-- TOC entry 10017 (class 2606 OID 197312)
-- Name: community_look community_look_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look
    ADD CONSTRAINT community_look_pkey PRIMARY KEY (id);


--
-- TOC entry 10020 (class 2606 OID 197622)
-- Name: community_look_style_colors community_look_style_colors_look_id_stylecolor_id_a9fac2c1_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_style_colors
    ADD CONSTRAINT community_look_style_colors_look_id_stylecolor_id_a9fac2c1_uniq UNIQUE (look_id, stylecolor_id);


--
-- TOC entry 10022 (class 2606 OID 197624)
-- Name: community_look_style_colors community_look_style_colors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_style_colors
    ADD CONSTRAINT community_look_style_colors_pkey PRIMARY KEY (id);


--
-- TOC entry 10026 (class 2606 OID 197686)
-- Name: community_look_tags community_look_tags_look_id_tag_id_6f9f2c98_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_tags
    ADD CONSTRAINT community_look_tags_look_id_tag_id_6f9f2c98_uniq UNIQUE (look_id, tag_id);


--
-- TOC entry 10028 (class 2606 OID 197688)
-- Name: community_look_tags community_look_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_tags
    ADD CONSTRAINT community_look_tags_pkey PRIMARY KEY (id);


--
-- TOC entry 10033 (class 2606 OID 197469)
-- Name: community_lookimage community_lookimage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_lookimage
    ADD CONSTRAINT community_lookimage_pkey PRIMARY KEY (id);


--
-- TOC entry 10494 (class 2606 OID 1607892)
-- Name: community_memberstylecolorcollection_tags community_memberstylecol_memberstylecolorcollecti_3247196a_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollection_tags
    ADD CONSTRAINT community_memberstylecol_memberstylecolorcollecti_3247196a_uniq UNIQUE (memberstylecolorcollection_id, tag_id);


--
-- TOC entry 10486 (class 2606 OID 1607846)
-- Name: community_memberstylecolorcollection community_memberstylecolorcollection_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollection
    ADD CONSTRAINT community_memberstylecolorcollection_pkey PRIMARY KEY (id);


--
-- TOC entry 10497 (class 2606 OID 1607862)
-- Name: community_memberstylecolorcollection_tags community_memberstylecolorcollection_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollection_tags
    ADD CONSTRAINT community_memberstylecolorcollection_tags_pkey PRIMARY KEY (id);


--
-- TOC entry 10492 (class 2606 OID 1607854)
-- Name: community_memberstylecolorcollectionstylecolor community_memberstylecolorcollectionstylecolor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollectionstylecolor
    ADD CONSTRAINT community_memberstylecolorcollectionstylecolor_pkey PRIMARY KEY (id);


--
-- TOC entry 10035 (class 2606 OID 197938)
-- Name: community_systemtag community_systemtag_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_systemtag
    ADD CONSTRAINT community_systemtag_pkey PRIMARY KEY (id);


--
-- TOC entry 10038 (class 2606 OID 1298626)
-- Name: community_systemtag community_systemtag_tag_5cec8c0e_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_systemtag
    ADD CONSTRAINT community_systemtag_tag_5cec8c0e_uniq UNIQUE (tag);


--
-- TOC entry 10040 (class 2606 OID 197983)
-- Name: community_tag community_tag_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_tag
    ADD CONSTRAINT community_tag_pkey PRIMARY KEY (id);


--
-- TOC entry 10043 (class 2606 OID 417547)
-- Name: community_tag community_tag_tag_c4d5103a_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_tag
    ADD CONSTRAINT community_tag_tag_c4d5103a_uniq UNIQUE (tag);


--
-- TOC entry 10501 (class 2606 OID 1607902)
-- Name: community_waitlistnotification community_waitlistnotification_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_waitlistnotification
    ADD CONSTRAINT community_waitlistnotification_pkey PRIMARY KEY (id);


--
-- TOC entry 10048 (class 2606 OID 195363)
-- Name: django_admin_log django_admin_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_admin_log
    ADD CONSTRAINT django_admin_log_pkey PRIMARY KEY (id);


--
-- TOC entry 10050 (class 2606 OID 197836)
-- Name: django_content_type django_content_type_app_label_76bd3d3b_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_content_type
    ADD CONSTRAINT django_content_type_app_label_76bd3d3b_uniq UNIQUE (app_label, model);


--
-- TOC entry 10052 (class 2606 OID 197838)
-- Name: django_content_type django_content_type_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_content_type
    ADD CONSTRAINT django_content_type_pkey PRIMARY KEY (id);


--
-- TOC entry 10054 (class 2606 OID 197571)
-- Name: django_migrations django_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_migrations
    ADD CONSTRAINT django_migrations_pkey PRIMARY KEY (id);


--
-- TOC entry 10057 (class 2606 OID 195194)
-- Name: django_session django_session_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_session
    ADD CONSTRAINT django_session_pkey PRIMARY KEY (session_key);


--
-- TOC entry 10600 (class 2606 OID 5728014)
-- Name: encoded_ids encoded_ids_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.encoded_ids
    ADD CONSTRAINT encoded_ids_pkey PRIMARY KEY (id);


--
-- TOC entry 10060 (class 2606 OID 197531)
-- Name: experiments_bucket experiments_bucket_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_bucket
    ADD CONSTRAINT experiments_bucket_pkey PRIMARY KEY (id);


--
-- TOC entry 10067 (class 2606 OID 6018695)
-- Name: experiments_experiment experiments_experiment_name_environment_identif_f95c5fc9_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experiment
    ADD CONSTRAINT experiments_experiment_name_environment_identif_f95c5fc9_uniq UNIQUE (name, environment, identifier_type);


--
-- TOC entry 10069 (class 2606 OID 197824)
-- Name: experiments_experiment experiments_experiment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experiment
    ADD CONSTRAINT experiments_experiment_pkey PRIMARY KEY (id);


--
-- TOC entry 10076 (class 2606 OID 196406)
-- Name: experiments_experimentevent experiments_experimentevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experimentevent
    ADD CONSTRAINT experiments_experimentevent_pkey PRIMARY KEY (id);


--
-- TOC entry 10083 (class 2606 OID 198090)
-- Name: experiments_override experiments_override_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_override
    ADD CONSTRAINT experiments_override_pkey PRIMARY KEY (id);


--
-- TOC entry 10087 (class 2606 OID 197966)
-- Name: experiments_variant experiments_variant_experiment_id_google_opt_045becc3_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_variant
    ADD CONSTRAINT experiments_variant_experiment_id_google_opt_045becc3_uniq UNIQUE (experiment_id, google_optimize_variant);


--
-- TOC entry 10089 (class 2606 OID 197968)
-- Name: experiments_variant experiments_variant_experiment_id_name_5e9cf799_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_variant
    ADD CONSTRAINT experiments_variant_experiment_id_name_5e9cf799_uniq UNIQUE (experiment_id, name);


--
-- TOC entry 10091 (class 2606 OID 197970)
-- Name: experiments_variant experiments_variant_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_variant
    ADD CONSTRAINT experiments_variant_pkey PRIMARY KEY (id);


--
-- TOC entry 10095 (class 2606 OID 198054)
-- Name: experiments_version experiments_version_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_version
    ADD CONSTRAINT experiments_version_pkey PRIMARY KEY (id);


--
-- TOC entry 10099 (class 2606 OID 196216)
-- Name: impersonate_impersonationlog impersonate_impersonationlog_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.impersonate_impersonationlog
    ADD CONSTRAINT impersonate_impersonationlog_pkey PRIMARY KEY (id);


--
-- TOC entry 10420 (class 2606 OID 865799)
-- Name: items_addonitem_attributes items_addonitem_attribut_addonitem_id_addonitemat_850f7194_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitem_attributes
    ADD CONSTRAINT items_addonitem_attribut_addonitem_id_addonitemat_850f7194_uniq UNIQUE (addonitem_id, addonitemattribute_id);


--
-- TOC entry 10424 (class 2606 OID 865763)
-- Name: items_addonitem_attributes items_addonitem_attributes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitem_attributes
    ADD CONSTRAINT items_addonitem_attributes_pkey PRIMARY KEY (id);


--
-- TOC entry 10102 (class 2606 OID 197750)
-- Name: items_addonitem items_addonitem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitem
    ADD CONSTRAINT items_addonitem_pkey PRIMARY KEY (id);


--
-- TOC entry 10409 (class 2606 OID 865726)
-- Name: items_addonitemattribute items_addonitemattribute_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemattribute
    ADD CONSTRAINT items_addonitemattribute_pkey PRIMARY KEY (id);


--
-- TOC entry 10108 (class 2606 OID 197718)
-- Name: items_addonitempurchase items_addonitempurchase_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitempurchase
    ADD CONSTRAINT items_addonitempurchase_pkey PRIMARY KEY (id);


--
-- TOC entry 10412 (class 2606 OID 865734)
-- Name: items_addonitemstylecolor items_addonitemstylecolor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemstylecolor
    ADD CONSTRAINT items_addonitemstylecolor_pkey PRIMARY KEY (id);


--
-- TOC entry 10418 (class 2606 OID 865755)
-- Name: items_addonitemstylecolorimage items_addonitemstylecolorimage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemstylecolorimage
    ADD CONSTRAINT items_addonitemstylecolorimage_pkey PRIMARY KEY (id);


--
-- TOC entry 10415 (class 2606 OID 865747)
-- Name: items_addonitemstyletype items_addonitemstyletype_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemstyletype
    ADD CONSTRAINT items_addonitemstyletype_pkey PRIMARY KEY (id);


--
-- TOC entry 10112 (class 2606 OID 197742)
-- Name: items_categorydata items_categorydata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_categorydata
    ADD CONSTRAINT items_categorydata_pkey PRIMARY KEY (id);


--
-- TOC entry 10584 (class 2606 OID 5181693)
-- Name: items_checkoutrecommendation items_checkoutrecommendation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_checkoutrecommendation
    ADD CONSTRAINT items_checkoutrecommendation_pkey PRIMARY KEY (id);


--
-- TOC entry 10582 (class 2606 OID 5181685)
-- Name: items_checkoutrecommendationslot items_checkoutrecommendationslot_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_checkoutrecommendationslot
    ADD CONSTRAINT items_checkoutrecommendationslot_pkey PRIMARY KEY (id);


--
-- TOC entry 10117 (class 2606 OID 197665)
-- Name: items_condition items_condition_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_condition
    ADD CONSTRAINT items_condition_pkey PRIMARY KEY (id);


--
-- TOC entry 10119 (class 2606 OID 197914)
-- Name: items_conditiongroup items_conditiongroup_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_conditiongroup
    ADD CONSTRAINT items_conditiongroup_pkey PRIMARY KEY (id);


--
-- TOC entry 10767 (class 2606 OID 6001370)
-- Name: items_functionalissue items_functionalissue_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_functionalissue
    ADD CONSTRAINT items_functionalissue_pkey PRIMARY KEY (id);


--
-- TOC entry 9821 (class 2606 OID 195700)
-- Name: items_item items_item_barcode_id_add50939_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_barcode_id_add50939_uniq UNIQUE (barcode_id);


--
-- TOC entry 9824 (class 2606 OID 4397596)
-- Name: items_item items_item_epc_0d497e49_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_epc_0d497e49_uniq UNIQUE (epc);


--
-- TOC entry 9826 (class 2606 OID 195702)
-- Name: items_item items_item_legacy_sku_1fe4ad2e_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_legacy_sku_1fe4ad2e_uniq UNIQUE (legacy_sku);


--
-- TOC entry 9829 (class 2606 OID 195704)
-- Name: items_item items_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_pkey PRIMARY KEY (id);


--
-- TOC entry 9838 (class 2606 OID 195840)
-- Name: items_item items_item_uuid_c9d5865e_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_uuid_c9d5865e_uniq UNIQUE (uuid);


--
-- TOC entry 9864 (class 2606 OID 185023)
-- Name: items_itemevent items_itemevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemevent
    ADD CONSTRAINT items_itemevent_pkey PRIMARY KEY (id);


--
-- TOC entry 9869 (class 2606 OID 195283)
-- Name: items_itemfeedback items_itemfeedback_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback
    ADD CONSTRAINT items_itemfeedback_pkey PRIMARY KEY (id);


--
-- TOC entry 10457 (class 2606 OID 1298647)
-- Name: items_itemfeedback_system_tags items_itemfeedback_syste_itemfeedback_id_systemta_1d058a9f_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback_system_tags
    ADD CONSTRAINT items_itemfeedback_syste_itemfeedback_id_systemta_1d058a9f_uniq UNIQUE (itemfeedback_id, systemtag_id);


--
-- TOC entry 10460 (class 2606 OID 1298635)
-- Name: items_itemfeedback_system_tags items_itemfeedback_system_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback_system_tags
    ADD CONSTRAINT items_itemfeedback_system_tags_pkey PRIMARY KEY (id);


--
-- TOC entry 10124 (class 2606 OID 197074)
-- Name: items_itemfeedbackphoto items_itemfeedbackphoto_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedbackphoto
    ADD CONSTRAINT items_itemfeedbackphoto_pkey PRIMARY KEY (id);


--
-- TOC entry 10482 (class 2606 OID 1489661)
-- Name: items_itemfeedbackrating items_itemfeedbackrating_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedbackrating
    ADD CONSTRAINT items_itemfeedbackrating_pkey PRIMARY KEY (id);


--
-- TOC entry 9872 (class 2606 OID 197575)
-- Name: items_itemfit items_itemfit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfit
    ADD CONSTRAINT items_itemfit_pkey PRIMARY KEY (id);


--
-- TOC entry 10667 (class 2606 OID 5742398)
-- Name: items_itemoccasiontag items_itemoccasiontag_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemoccasiontag
    ADD CONSTRAINT items_itemoccasiontag_pkey PRIMARY KEY (id);


--
-- TOC entry 10634 (class 2606 OID 5734335)
-- Name: items_itemsale_brands items_itemsale_brands_itemsale_id_brand_id_c6f63c23_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale_brands
    ADD CONSTRAINT items_itemsale_brands_itemsale_id_brand_id_c6f63c23_uniq UNIQUE (itemsale_id, brand_id);


--
-- TOC entry 10636 (class 2606 OID 5734325)
-- Name: items_itemsale_brands items_itemsale_brands_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale_brands
    ADD CONSTRAINT items_itemsale_brands_pkey PRIMARY KEY (id);


--
-- TOC entry 10858 (class 2606 OID 6015299)
-- Name: items_itemsale_eligible_plan_tiers items_itemsale_eligible__itemsale_id_plantier_id_eb196ac2_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale_eligible_plan_tiers
    ADD CONSTRAINT items_itemsale_eligible__itemsale_id_plantier_id_eb196ac2_uniq UNIQUE (itemsale_id, plantier_id);


--
-- TOC entry 10861 (class 2606 OID 6015297)
-- Name: items_itemsale_eligible_plan_tiers items_itemsale_eligible_plan_tiers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale_eligible_plan_tiers
    ADD CONSTRAINT items_itemsale_eligible_plan_tiers_pkey PRIMARY KEY (id);


--
-- TOC entry 10348 (class 2606 OID 320804)
-- Name: items_itemsale items_itemsale_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale
    ADD CONSTRAINT items_itemsale_pkey PRIMARY KEY (id);


--
-- TOC entry 10639 (class 2606 OID 5734333)
-- Name: items_itemsalecategory items_itemsalecategory_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsalecategory
    ADD CONSTRAINT items_itemsalecategory_pkey PRIMARY KEY (id);


--
-- TOC entry 10687 (class 2606 OID 5749168)
-- Name: items_itemshopifyrecord items_itemshopifyrecord_item_id_0e5c373b_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemshopifyrecord
    ADD CONSTRAINT items_itemshopifyrecord_item_id_0e5c373b_uniq UNIQUE (item_id);


--
-- TOC entry 10689 (class 2606 OID 5748583)
-- Name: items_itemshopifyrecord items_itemshopifyrecord_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemshopifyrecord
    ADD CONSTRAINT items_itemshopifyrecord_pkey PRIMARY KEY (id);


--
-- TOC entry 10692 (class 2606 OID 6020105)
-- Name: items_itemshopifyrecord items_itemshopifyrecord_shopify_product_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemshopifyrecord
    ADD CONSTRAINT items_itemshopifyrecord_shopify_product_id_key UNIQUE (shopify_product_id);


--
-- TOC entry 10695 (class 2606 OID 6020108)
-- Name: items_itemshopifyrecord items_itemshopifyrecord_shopify_product_variant_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemshopifyrecord
    ADD CONSTRAINT items_itemshopifyrecord_shopify_product_variant_id_key UNIQUE (shopify_product_variant_id);


--
-- TOC entry 9845 (class 2606 OID 196419)
-- Name: items_itemtype items_itemtype_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemtype
    ADD CONSTRAINT items_itemtype_pkey PRIMARY KEY (id);


--
-- TOC entry 10764 (class 2606 OID 6001362)
-- Name: items_missingattachment items_missingattachment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_missingattachment
    ADD CONSTRAINT items_missingattachment_pkey PRIMARY KEY (id);


--
-- TOC entry 10761 (class 2606 OID 6001354)
-- Name: items_odor items_odor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_odor
    ADD CONSTRAINT items_odor_pkey PRIMARY KEY (id);


--
-- TOC entry 10467 (class 2606 OID 1381505)
-- Name: items_prebuystylecolor items_prebuystylecolor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolor
    ADD CONSTRAINT items_prebuystylecolor_pkey PRIMARY KEY (id);


--
-- TOC entry 10477 (class 2606 OID 1381529)
-- Name: items_prebuystylecolorimage items_prebuystylecolorimage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorimage
    ADD CONSTRAINT items_prebuystylecolorimage_pkey PRIMARY KEY (id);


--
-- TOC entry 10684 (class 2606 OID 5748183)
-- Name: items_prebuystylecolorpdf items_prebuystylecolorpdf_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorpdf
    ADD CONSTRAINT items_prebuystylecolorpdf_pkey PRIMARY KEY (id);


--
-- TOC entry 10472 (class 2606 OID 1381521)
-- Name: items_prebuystylecolorrating items_prebuystylecolorrating_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorrating
    ADD CONSTRAINT items_prebuystylecolorrating_pkey PRIMARY KEY (id);


--
-- TOC entry 10756 (class 2606 OID 6001338)
-- Name: items_qcfeedback items_qcfeedback_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_qcfeedback
    ADD CONSTRAINT items_qcfeedback_pkey PRIMARY KEY (id);


--
-- TOC entry 10529 (class 2606 OID 2448651)
-- Name: items_rack items_rack_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_rack
    ADD CONSTRAINT items_rack_pkey PRIMARY KEY (id);


--
-- TOC entry 10532 (class 2606 OID 5749056)
-- Name: items_rack items_rack_row_id_name_02ce370c_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_rack
    ADD CONSTRAINT items_rack_row_id_name_02ce370c_uniq UNIQUE (row_id, name);


--
-- TOC entry 10535 (class 2606 OID 5744956)
-- Name: items_racklocation items_racklocation_epc_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_racklocation
    ADD CONSTRAINT items_racklocation_epc_key UNIQUE (epc);


--
-- TOC entry 10537 (class 2606 OID 2448661)
-- Name: items_racklocation items_racklocation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_racklocation
    ADD CONSTRAINT items_racklocation_pkey PRIMARY KEY (id);


--
-- TOC entry 10540 (class 2606 OID 2448669)
-- Name: items_racklocation items_racklocation_rack_id_name_e8ef9252_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_racklocation
    ADD CONSTRAINT items_racklocation_rack_id_name_e8ef9252_uniq UNIQUE (rack_id, name);


--
-- TOC entry 10864 (class 2606 OID 6017038)
-- Name: items_reviewsummaryjob items_reviewsummaryjob_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_reviewsummaryjob
    ADD CONSTRAINT items_reviewsummaryjob_pkey PRIMARY KEY (id);


--
-- TOC entry 10698 (class 2606 OID 5749049)
-- Name: items_row items_row_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_row
    ADD CONSTRAINT items_row_name_key UNIQUE (name);


--
-- TOC entry 10700 (class 2606 OID 5749047)
-- Name: items_row items_row_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_row
    ADD CONSTRAINT items_row_pkey PRIMARY KEY (id);


--
-- TOC entry 10707 (class 2606 OID 5751092)
-- Name: items_sizeratingssummary items_sizeratingssummary_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_sizeratingssummary
    ADD CONSTRAINT items_sizeratingssummary_pkey PRIMARY KEY (id);


--
-- TOC entry 10710 (class 2606 OID 5752086)
-- Name: items_sizeratingssummary items_sizeratingssummary_style_color_id_reviewer__8078ccc8_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_sizeratingssummary
    ADD CONSTRAINT items_sizeratingssummary_style_color_id_reviewer__8078ccc8_uniq UNIQUE (style_color_id, reviewer_size);


--
-- TOC entry 10758 (class 2606 OID 6001346)
-- Name: items_stain items_stain_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stain
    ADD CONSTRAINT items_stain_pkey PRIMARY KEY (id);


--
-- TOC entry 9854 (class 2606 OID 196394)
-- Name: items_style items_style_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_style
    ADD CONSTRAINT items_style_pkey PRIMARY KEY (id);


--
-- TOC entry 9858 (class 2606 OID 196694)
-- Name: items_stylecolor items_stylecolor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolor
    ADD CONSTRAINT items_stylecolor_pkey PRIMARY KEY (id);


--
-- TOC entry 10811 (class 2606 OID 6011631)
-- Name: items_stylecolorcollection_highlighted_style_colors items_stylecolorcollecti_stylecolorcollection_id__0b68ee88_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_highlighted_style_colors
    ADD CONSTRAINT items_stylecolorcollecti_stylecolorcollection_id__0b68ee88_uniq UNIQUE (stylecolorcollection_id, stylecolor_id);


--
-- TOC entry 10130 (class 2606 OID 198104)
-- Name: items_stylecolorcollection_style_colors items_stylecolorcollecti_stylecolorcollection_id__1d86371a_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_style_colors
    ADD CONSTRAINT items_stylecolorcollecti_stylecolorcollection_id__1d86371a_uniq UNIQUE (stylecolorcollection_id, stylecolor_id);


--
-- TOC entry 10432 (class 2606 OID 1151654)
-- Name: items_stylecolorcollection_excluded_style_colors items_stylecolorcollecti_stylecolorcollection_id__c6c4efbe_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_excluded_style_colors
    ADD CONSTRAINT items_stylecolorcollecti_stylecolorcollection_id__c6c4efbe_uniq UNIQUE (stylecolorcollection_id, stylecolor_id);


--
-- TOC entry 10434 (class 2606 OID 1151642)
-- Name: items_stylecolorcollection_excluded_style_colors items_stylecolorcollection_excluded_style_colors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_excluded_style_colors
    ADD CONSTRAINT items_stylecolorcollection_excluded_style_colors_pkey PRIMARY KEY (id);


--
-- TOC entry 10813 (class 2606 OID 6011629)
-- Name: items_stylecolorcollection_highlighted_style_colors items_stylecolorcollection_highlighted_style_colors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_highlighted_style_colors
    ADD CONSTRAINT items_stylecolorcollection_highlighted_style_colors_pkey PRIMARY KEY (id);


--
-- TOC entry 10127 (class 2606 OID 197934)
-- Name: items_stylecolorcollection items_stylecolorcollection_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection
    ADD CONSTRAINT items_stylecolorcollection_pkey PRIMARY KEY (id);


--
-- TOC entry 10132 (class 2606 OID 198106)
-- Name: items_stylecolorcollection_style_colors items_stylecolorcollection_style_colors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_style_colors
    ADD CONSTRAINT items_stylecolorcollection_style_colors_pkey PRIMARY KEY (id);


--
-- TOC entry 9874 (class 2606 OID 196410)
-- Name: items_stylecolorimage items_stylecolorimage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorimage
    ADD CONSTRAINT items_stylecolorimage_pkey PRIMARY KEY (id);


--
-- TOC entry 9880 (class 2606 OID 184999)
-- Name: items_stylecolorlike items_stylecolorlike_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorlike
    ADD CONSTRAINT items_stylecolorlike_pkey PRIMARY KEY (id);


--
-- TOC entry 10394 (class 2606 OID 657529)
-- Name: items_stylecolormergeevent items_stylecolormergeevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolormergeevent
    ADD CONSTRAINT items_stylecolormergeevent_pkey PRIMARY KEY (id);


--
-- TOC entry 10139 (class 2606 OID 197732)
-- Name: items_stylecolorsection items_stylecolorsection_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorsection
    ADD CONSTRAINT items_stylecolorsection_pkey PRIMARY KEY (id);


--
-- TOC entry 10844 (class 2606 OID 6013246)
-- Name: items_stylecolorstats items_stylecolorstats_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorstats
    ADD CONSTRAINT items_stylecolorstats_pkey PRIMARY KEY (id);


--
-- TOC entry 10846 (class 2606 OID 6013248)
-- Name: items_stylecolorstats items_stylecolorstats_style_color_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorstats
    ADD CONSTRAINT items_stylecolorstats_style_color_id_key UNIQUE (style_color_id);


--
-- TOC entry 10554 (class 2606 OID 4588215)
-- Name: items_stylematerial items_stylematerial_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylematerial
    ADD CONSTRAINT items_stylematerial_pkey PRIMARY KEY (id);


--
-- TOC entry 10866 (class 2606 OID 6017045)
-- Name: items_stylereviewattribute items_stylereviewattribute_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewattribute
    ADD CONSTRAINT items_stylereviewattribute_pkey PRIMARY KEY (id);


--
-- TOC entry 10896 (class 2606 OID 6017168)
-- Name: items_stylereviewfeedbackoccasion_feedbacks items_stylereviewfeedbac_stylereviewfeedbackoccas_89e62729_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewfeedbackoccasion_feedbacks
    ADD CONSTRAINT items_stylereviewfeedbac_stylereviewfeedbackoccas_89e62729_uniq UNIQUE (stylereviewfeedbackoccasion_id, itemfeedback_id);


--
-- TOC entry 10900 (class 2606 OID 6017109)
-- Name: items_stylereviewfeedbackoccasion_feedbacks items_stylereviewfeedbackoccasion_feedbacks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewfeedbackoccasion_feedbacks
    ADD CONSTRAINT items_stylereviewfeedbackoccasion_feedbacks_pkey PRIMARY KEY (id);


--
-- TOC entry 10894 (class 2606 OID 6017102)
-- Name: items_stylereviewfeedbackoccasion items_stylereviewfeedbackoccasion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewfeedbackoccasion
    ADD CONSTRAINT items_stylereviewfeedbackoccasion_pkey PRIMARY KEY (id);


--
-- TOC entry 10868 (class 2606 OID 6017052)
-- Name: items_stylereviewoccasion items_stylereviewoccasion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewoccasion
    ADD CONSTRAINT items_stylereviewoccasion_pkey PRIMARY KEY (id);


--
-- TOC entry 10886 (class 2606 OID 6017142)
-- Name: items_stylereviewssummaryattributes_attributes items_stylereviewssummar_stylereviewssummaryattri_975315b1_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewssummaryattributes_attributes
    ADD CONSTRAINT items_stylereviewssummar_stylereviewssummaryattri_975315b1_uniq UNIQUE (stylereviewssummaryattributes_id, stylereviewattribute_id);


--
-- TOC entry 10870 (class 2606 OID 6017062)
-- Name: items_stylereviewssummary items_stylereviewssummary_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewssummary
    ADD CONSTRAINT items_stylereviewssummary_pkey PRIMARY KEY (id);


--
-- TOC entry 10872 (class 2606 OID 6017064)
-- Name: items_stylereviewssummary items_stylereviewssummary_style_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewssummary
    ADD CONSTRAINT items_stylereviewssummary_style_id_key UNIQUE (style_id);


--
-- TOC entry 10890 (class 2606 OID 6017095)
-- Name: items_stylereviewssummaryattributes_attributes items_stylereviewssummaryattributes_attributes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewssummaryattributes_attributes
    ADD CONSTRAINT items_stylereviewssummaryattributes_attributes_pkey PRIMARY KEY (id);


--
-- TOC entry 10884 (class 2606 OID 6017088)
-- Name: items_stylereviewssummaryattributes items_stylereviewssummaryattributes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewssummaryattributes
    ADD CONSTRAINT items_stylereviewssummaryattributes_pkey PRIMARY KEY (id);


--
-- TOC entry 10877 (class 2606 OID 6017122)
-- Name: items_stylereviewsummaryqualityissue_feedbacks items_stylereviewsummary_stylereviewsummaryqualit_55844544_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewsummaryqualityissue_feedbacks
    ADD CONSTRAINT items_stylereviewsummary_stylereviewsummaryqualit_55844544_uniq UNIQUE (stylereviewsummaryqualityissue_id, itemfeedback_id);


--
-- TOC entry 10881 (class 2606 OID 6017081)
-- Name: items_stylereviewsummaryqualityissue_feedbacks items_stylereviewsummaryqualityissue_feedbacks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewsummaryqualityissue_feedbacks
    ADD CONSTRAINT items_stylereviewsummaryqualityissue_feedbacks_pkey PRIMARY KEY (id);


--
-- TOC entry 10875 (class 2606 OID 6017074)
-- Name: items_stylereviewsummaryqualityissue items_stylereviewsummaryqualityissue_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewsummaryqualityissue
    ADD CONSTRAINT items_stylereviewsummaryqualityissue_pkey PRIMARY KEY (id);


--
-- TOC entry 10907 (class 2606 OID 6021244)
-- Name: items_stylingchatbothistory_llm_recommendations items_stylingchatbothist_stylingchatbothistory_id_b5b52bf7_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbothistory_llm_recommendations
    ADD CONSTRAINT items_stylingchatbothist_stylingchatbothistory_id_b5b52bf7_uniq UNIQUE (stylingchatbothistory_id, stylecolor_id);


--
-- TOC entry 10911 (class 2606 OID 6021207)
-- Name: items_stylingchatbothistory_llm_recommendations items_stylingchatbothistory_llm_recommendations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbothistory_llm_recommendations
    ADD CONSTRAINT items_stylingchatbothistory_llm_recommendations_pkey PRIMARY KEY (id);


--
-- TOC entry 10905 (class 2606 OID 6021200)
-- Name: items_stylingchatbothistory items_stylingchatbothistory_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbothistory
    ADD CONSTRAINT items_stylingchatbothistory_pkey PRIMARY KEY (id);


--
-- TOC entry 10917 (class 2606 OID 6021236)
-- Name: items_stylingchatbothistoryrating items_stylingchatbothistoryrating_history_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbothistoryrating
    ADD CONSTRAINT items_stylingchatbothistoryrating_history_id_key UNIQUE (history_id);


--
-- TOC entry 10919 (class 2606 OID 6021234)
-- Name: items_stylingchatbothistoryrating items_stylingchatbothistoryrating_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbothistoryrating
    ADD CONSTRAINT items_stylingchatbothistoryrating_pkey PRIMARY KEY (id);


--
-- TOC entry 10913 (class 2606 OID 6021217)
-- Name: items_stylingchatbotsuggestedquery items_stylingchatbotsuggestedquery_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbotsuggestedquery
    ADD CONSTRAINT items_stylingchatbotsuggestedquery_pkey PRIMARY KEY (id);


--
-- TOC entry 10915 (class 2606 OID 6021224)
-- Name: items_stylingvectordbjobhistory items_stylingvectordbjobhistory_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingvectordbjobhistory
    ADD CONSTRAINT items_stylingvectordbjobhistory_pkey PRIMARY KEY (id);


--
-- TOC entry 10670 (class 2606 OID 5746295)
-- Name: knox_authtoken knox_authtoken_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.knox_authtoken
    ADD CONSTRAINT knox_authtoken_pkey PRIMARY KEY (digest);


--
-- TOC entry 10144 (class 2606 OID 196310)
-- Name: locations_location locations_location_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_location
    ADD CONSTRAINT locations_location_key_key UNIQUE (key);


--
-- TOC entry 10146 (class 2606 OID 196312)
-- Name: locations_location locations_location_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_location
    ADD CONSTRAINT locations_location_pkey PRIMARY KEY (id);


--
-- TOC entry 10149 (class 2606 OID 197884)
-- Name: locations_pickuplocation locations_pickuplocation_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocation
    ADD CONSTRAINT locations_pickuplocation_key_key UNIQUE (key);


--
-- TOC entry 10591 (class 2606 OID 5406969)
-- Name: locations_pickuplocationtiming locations_pickuplocation_pickup_location_id_day_o_d71c31dd_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationtiming
    ADD CONSTRAINT locations_pickuplocation_pickup_location_id_day_o_d71c31dd_uniq UNIQUE (pickup_location_id, day_of_week);


--
-- TOC entry 10151 (class 2606 OID 197886)
-- Name: locations_pickuplocation locations_pickuplocation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocation
    ADD CONSTRAINT locations_pickuplocation_pkey PRIMARY KEY (id);


--
-- TOC entry 10543 (class 2606 OID 2569195)
-- Name: locations_pickuplocationkiosk locations_pickuplocationkiosk_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationkiosk
    ADD CONSTRAINT locations_pickuplocationkiosk_pkey PRIMARY KEY (id);


--
-- TOC entry 10547 (class 2606 OID 2569203)
-- Name: locations_pickuplocationkioskcheckin locations_pickuplocationkioskcheckin_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationkioskcheckin
    ADD CONSTRAINT locations_pickuplocationkioskcheckin_pkey PRIMARY KEY (id);


--
-- TOC entry 10594 (class 2606 OID 5406967)
-- Name: locations_pickuplocationtiming locations_pickuplocationtiming_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationtiming
    ADD CONSTRAINT locations_pickuplocationtiming_pkey PRIMARY KEY (id);


--
-- TOC entry 10902 (class 2606 OID 6020617)
-- Name: luci_user_daily_mix luci_user_daily_mix_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.luci_user_daily_mix
    ADD CONSTRAINT luci_user_daily_mix_pkey PRIMARY KEY (client_id, date);


--
-- TOC entry 10681 (class 2606 OID 5746856)
-- Name: ops_opsevent ops_opsevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ops_opsevent
    ADD CONSTRAINT ops_opsevent_pkey PRIMARY KEY (id);


--
-- TOC entry 10154 (class 2606 OID 196300)
-- Name: opz_stylisttask opz_stylisttask_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.opz_stylisttask
    ADD CONSTRAINT opz_stylisttask_pkey PRIMARY KEY (id);


--
-- TOC entry 10159 (class 2606 OID 196962)
-- Name: orders_order orders_order_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders_order
    ADD CONSTRAINT orders_order_pkey PRIMARY KEY (id);


--
-- TOC entry 10166 (class 2606 OID 197090)
-- Name: orders_orderitem orders_orderitem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders_orderitem
    ADD CONSTRAINT orders_orderitem_pkey PRIMARY KEY (id);


--
-- TOC entry 10750 (class 2606 OID 6000467)
-- Name: packages_calculatedoutboundshippingoption packages_calculatedoutboundshippingoption_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_calculatedoutboundshippingoption
    ADD CONSTRAINT packages_calculatedoutboundshippingoption_pkey PRIMARY KEY (id);


--
-- TOC entry 10169 (class 2606 OID 195858)
-- Name: packages_deliveryhistory packages_deliveryhistory_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_deliveryhistory
    ADD CONSTRAINT packages_deliveryhistory_pkey PRIMARY KEY (id);


--
-- TOC entry 10856 (class 2606 OID 6014889)
-- Name: packages_fedexpickuprequest packages_fedexpickuprequest_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_fedexpickuprequest
    ADD CONSTRAINT packages_fedexpickuprequest_pkey PRIMARY KEY (id);


--
-- TOC entry 10806 (class 2606 OID 6010880)
-- Name: packages_latereturncharge packages_latereturncharge_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_latereturncharge
    ADD CONSTRAINT packages_latereturncharge_pkey PRIMARY KEY (id);


--
-- TOC entry 10513 (class 2606 OID 1887540)
-- Name: packages_outboundshippingoption packages_outboundshippingoption_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_outboundshippingoption
    ADD CONSTRAINT packages_outboundshippingoption_name_key UNIQUE (name);


--
-- TOC entry 10515 (class 2606 OID 1887538)
-- Name: packages_outboundshippingoption packages_outboundshippingoption_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_outboundshippingoption
    ADD CONSTRAINT packages_outboundshippingoption_pkey PRIMARY KEY (id);


--
-- TOC entry 10589 (class 2606 OID 5221534)
-- Name: packages_outboundshippingoptionnoservicedate packages_outboundshippingoptionnoservicedate_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_outboundshippingoptionnoservicedate
    ADD CONSTRAINT packages_outboundshippingoptionnoservicedate_pkey PRIMARY KEY (id);


--
-- TOC entry 10817 (class 2606 OID 6012481)
-- Name: packages_package_items_late_return_charges packages_package_items_l_packageitem_id_lateretur_ff757ace_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items_late_return_charges
    ADD CONSTRAINT packages_package_items_l_packageitem_id_lateretur_ff757ace_uniq UNIQUE (packageitem_id, latereturncharge_id);


--
-- TOC entry 10821 (class 2606 OID 6012479)
-- Name: packages_package_items_late_return_charges packages_package_items_late_return_charges_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items_late_return_charges
    ADD CONSTRAINT packages_package_items_late_return_charges_pkey PRIMARY KEY (id);


--
-- TOC entry 10192 (class 2606 OID 195249)
-- Name: packages_package_items packages_package_items_package_id_9f9176c3_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items
    ADD CONSTRAINT packages_package_items_package_id_9f9176c3_uniq UNIQUE (package_id, item_id);


--
-- TOC entry 10194 (class 2606 OID 195251)
-- Name: packages_package_items packages_package_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items
    ADD CONSTRAINT packages_package_items_pkey PRIMARY KEY (id);


--
-- TOC entry 10177 (class 2606 OID 195312)
-- Name: packages_package packages_package_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_pkey PRIMARY KEY (id);


--
-- TOC entry 10809 (class 2606 OID 6011600)
-- Name: packages_packagebatch packages_packagebatch_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packagebatch
    ADD CONSTRAINT packages_packagebatch_pkey PRIMARY KEY (id);


--
-- TOC entry 10201 (class 2606 OID 197528)
-- Name: packages_packagegift packages_packagegift_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packagegift
    ADD CONSTRAINT packages_packagegift_pkey PRIMARY KEY (id);


--
-- TOC entry 10568 (class 2606 OID 4826878)
-- Name: packages_packageitemreplacement packages_packageitemreplacement_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemreplacement
    ADD CONSTRAINT packages_packageitemreplacement_pkey PRIMARY KEY (id);


--
-- TOC entry 10661 (class 2606 OID 5741302)
-- Name: packages_packageitemsurvey packages_packageitemsurvey_package_item_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurvey
    ADD CONSTRAINT packages_packageitemsurvey_package_item_id_key UNIQUE (package_item_id);


--
-- TOC entry 10663 (class 2606 OID 5741300)
-- Name: packages_packageitemsurvey packages_packageitemsurvey_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurvey
    ADD CONSTRAINT packages_packageitemsurvey_pkey PRIMARY KEY (id);


--
-- TOC entry 10656 (class 2606 OID 5741278)
-- Name: packages_packageitemsurveyprimarychoice packages_packageitemsurveyprimarychoice_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurveyprimarychoice
    ADD CONSTRAINT packages_packageitemsurveyprimarychoice_pkey PRIMARY KEY (id);


--
-- TOC entry 10659 (class 2606 OID 5741289)
-- Name: packages_packageitemsurveysecondarychoice packages_packageitemsurveysecondarychoice_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurveysecondarychoice
    ADD CONSTRAINT packages_packageitemsurveysecondarychoice_pkey PRIMARY KEY (id);


--
-- TOC entry 10719 (class 2606 OID 5752724)
-- Name: packages_packinglistrequest packages_packinglistrequest_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packinglistrequest
    ADD CONSTRAINT packages_packinglistrequest_pkey PRIMARY KEY (id);


--
-- TOC entry 10204 (class 2606 OID 196048)
-- Name: packages_returnpackage packages_returnpackage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_returnpackage
    ADD CONSTRAINT packages_returnpackage_pkey PRIMARY KEY (id);


--
-- TOC entry 10208 (class 2606 OID 457759)
-- Name: packages_returnpackage packages_returnpackage_tracking_number_848c832a_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_returnpackage
    ADD CONSTRAINT packages_returnpackage_tracking_number_848c832a_uniq UNIQUE (tracking_number);


--
-- TOC entry 10210 (class 2606 OID 196813)
-- Name: packages_returnpackageitem packages_returnpackageitem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_returnpackageitem
    ADD CONSTRAINT packages_returnpackageitem_pkey PRIMARY KEY (id);


--
-- TOC entry 10648 (class 2606 OID 5736294)
-- Name: packages_reusablebag packages_reusablebag_barcode_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_reusablebag
    ADD CONSTRAINT packages_reusablebag_barcode_id_key UNIQUE (barcode_id);


--
-- TOC entry 10650 (class 2606 OID 5736292)
-- Name: packages_reusablebag packages_reusablebag_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_reusablebag
    ADD CONSTRAINT packages_reusablebag_pkey PRIMARY KEY (id);


--
-- TOC entry 10653 (class 2606 OID 5736305)
-- Name: packages_reusablebagevent packages_reusablebagevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_reusablebagevent
    ADD CONSTRAINT packages_reusablebagevent_pkey PRIMARY KEY (id);


--
-- TOC entry 10214 (class 2606 OID 196383)
-- Name: packages_shippingdefaults packages_shippingdefaults_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_shippingdefaults
    ADD CONSTRAINT packages_shippingdefaults_pkey PRIMARY KEY (zipcode);


--
-- TOC entry 10598 (class 2606 OID 5724905)
-- Name: packages_shippingzonemap packages_shippingzonemap_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_shippingzonemap
    ADD CONSTRAINT packages_shippingzonemap_pkey PRIMARY KEY (id);


--
-- TOC entry 10475 (class 2606 OID 1381531)
-- Name: items_prebuystylecolorrating pbsc-client; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorrating
    ADD CONSTRAINT "pbsc-client" UNIQUE (prebuy_style_color_id, client_id);


--
-- TOC entry 10220 (class 2606 OID 197052)
-- Name: plans_bonusitem plans_bonusitem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_bonusitem
    ADD CONSTRAINT plans_bonusitem_pkey PRIMARY KEY (id);


--
-- TOC entry 10629 (class 2606 OID 5732854)
-- Name: plans_cancelooccharge plans_cancelooccharge_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelooccharge
    ADD CONSTRAINT plans_cancelooccharge_pkey PRIMARY KEY (id);


--
-- TOC entry 10426 (class 2606 OID 974885)
-- Name: plans_cancelreason plans_cancelreason_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreason
    ADD CONSTRAINT plans_cancelreason_pkey PRIMARY KEY (id);


--
-- TOC entry 10430 (class 2606 OID 974887)
-- Name: plans_cancelreason plans_cancelreason_subscription_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreason
    ADD CONSTRAINT plans_cancelreason_subscription_id_key UNIQUE (subscription_id);


--
-- TOC entry 10642 (class 2606 OID 5735111)
-- Name: plans_cancelreasonprimary plans_cancelreasonprimary_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreasonprimary
    ADD CONSTRAINT plans_cancelreasonprimary_pkey PRIMARY KEY (id);


--
-- TOC entry 10644 (class 2606 OID 5735119)
-- Name: plans_cancelreasonsecondary plans_cancelreasonsecondary_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreasonsecondary
    ADD CONSTRAINT plans_cancelreasonsecondary_pkey PRIMARY KEY (id);


--
-- TOC entry 10524 (class 2606 OID 2394319)
-- Name: plans_creditbalanceadjustmentevent plans_creditbalanceadjustmentevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_creditbalanceadjustmentevent
    ADD CONSTRAINT plans_creditbalanceadjustmentevent_pkey PRIMARY KEY (id);


--
-- TOC entry 10438 (class 2606 OID 1154986)
-- Name: plans_leadsource plans_leadsource_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_leadsource
    ADD CONSTRAINT plans_leadsource_pkey PRIMARY KEY (id);


--
-- TOC entry 10440 (class 2606 OID 1154988)
-- Name: plans_leadsource plans_leadsource_subscription_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_leadsource
    ADD CONSTRAINT plans_leadsource_subscription_id_key UNIQUE (subscription_id);


--
-- TOC entry 10224 (class 2606 OID 195905)
-- Name: plans_payment plans_payment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_payment
    ADD CONSTRAINT plans_payment_pkey PRIMARY KEY (id);


--
-- TOC entry 10233 (class 2606 OID 197760)
-- Name: plans_plan plans_plan_name_7f9e0f56_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_name_7f9e0f56_uniq UNIQUE (name);


--
-- TOC entry 10235 (class 2606 OID 197762)
-- Name: plans_plan plans_plan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_pkey PRIMARY KEY (id);


--
-- TOC entry 10238 (class 2606 OID 5751526)
-- Name: plans_plan plans_plan_stripe_product_id_eae616c9_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_stripe_product_id_eae616c9_uniq UNIQUE (stripe_product_id);


--
-- TOC entry 10713 (class 2606 OID 5751513)
-- Name: plans_planprice plans_planprice_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planprice
    ADD CONSTRAINT plans_planprice_pkey PRIMARY KEY (id);


--
-- TOC entry 10717 (class 2606 OID 5751515)
-- Name: plans_planprice plans_planprice_stripe_price_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planprice
    ADD CONSTRAINT plans_planprice_stripe_price_id_key UNIQUE (stripe_price_id);


--
-- TOC entry 10849 (class 2606 OID 6014342)
-- Name: plans_planpriceupdate plans_planpriceupdate_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planpriceupdate
    ADD CONSTRAINT plans_planpriceupdate_pkey PRIMARY KEY (id);


--
-- TOC entry 10243 (class 2606 OID 339265)
-- Name: plans_planshipment plans_planshipment_consumed_by_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planshipment
    ADD CONSTRAINT plans_planshipment_consumed_by_id_key UNIQUE (consumed_by_id);


--
-- TOC entry 10245 (class 2606 OID 197367)
-- Name: plans_planshipment plans_planshipment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planshipment
    ADD CONSTRAINT plans_planshipment_pkey PRIMARY KEY (id);


--
-- TOC entry 10823 (class 2606 OID 6012968)
-- Name: plans_plantier plans_plantier_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantier
    ADD CONSTRAINT plans_plantier_pkey PRIMARY KEY (id);


--
-- TOC entry 10833 (class 2606 OID 6012989)
-- Name: plans_plantierpermission plans_plantierpermission_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantierpermission
    ADD CONSTRAINT plans_plantierpermission_pkey PRIMARY KEY (id);


--
-- TOC entry 10835 (class 2606 OID 6013027)
-- Name: plans_plantierpermission_tiers plans_plantierpermission_plantierpermission_id_pl_28c73527_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantierpermission_tiers
    ADD CONSTRAINT plans_plantierpermission_plantierpermission_id_pl_28c73527_uniq UNIQUE (plantierpermission_id, plantier_id);


--
-- TOC entry 10837 (class 2606 OID 6012996)
-- Name: plans_plantierpermission_tiers plans_plantierpermission_tiers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantierpermission_tiers
    ADD CONSTRAINT plans_plantierpermission_tiers_pkey PRIMARY KEY (id);


--
-- TOC entry 10829 (class 2606 OID 6012982)
-- Name: plans_plantiersale plans_plantiersale_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantiersale
    ADD CONSTRAINT plans_plantiersale_pkey PRIMARY KEY (id);


--
-- TOC entry 10826 (class 2606 OID 6012975)
-- Name: plans_plantiershippingoption plans_plantiershippingoption_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantiershippingoption
    ADD CONSTRAINT plans_plantiershippingoption_pkey PRIMARY KEY (id);


--
-- TOC entry 10249 (class 2606 OID 197020)
-- Name: plans_stripeorder plans_stripeorder_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripeorder
    ADD CONSTRAINT plans_stripeorder_pkey PRIMARY KEY (id);


--
-- TOC entry 10252 (class 2606 OID 197023)
-- Name: plans_stripeorder plans_stripeorder_stripe_order_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripeorder
    ADD CONSTRAINT plans_stripeorder_stripe_order_id_key UNIQUE (stripe_order_id);


--
-- TOC entry 10257 (class 2606 OID 196915)
-- Name: plans_stripeorderitem plans_stripeorderitem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripeorderitem
    ADD CONSTRAINT plans_stripeorderitem_pkey PRIMARY KEY (id);


--
-- TOC entry 10260 (class 2606 OID 195348)
-- Name: plans_stripewebhookevent plans_stripewebhookevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripewebhookevent
    ADD CONSTRAINT plans_stripewebhookevent_pkey PRIMARY KEY (id);


--
-- TOC entry 10263 (class 2606 OID 1179798)
-- Name: plans_stripewebhookevent plans_stripewebhookevent_stripe_event_id_6e0c5c77_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripewebhookevent
    ADD CONSTRAINT plans_stripewebhookevent_stripe_event_id_6e0c5c77_uniq UNIQUE (stripe_event_id);


--
-- TOC entry 10268 (class 2606 OID 196347)
-- Name: plans_subscription plans_subscription_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscription
    ADD CONSTRAINT plans_subscription_pkey PRIMARY KEY (id);


--
-- TOC entry 10272 (class 2606 OID 196355)
-- Name: plans_subscription plans_subscription_stripe_subscription_id_7cc929a3_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscription
    ADD CONSTRAINT plans_subscription_stripe_subscription_id_7cc929a3_uniq UNIQUE (stripe_subscription_id);


--
-- TOC entry 10275 (class 2606 OID 196678)
-- Name: plans_subscriptionstatusevent plans_subscriptionstatusevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscriptionstatusevent
    ADD CONSTRAINT plans_subscriptionstatusevent_pkey PRIMARY KEY (id);


--
-- TOC entry 10790 (class 2606 OID 6007804)
-- Name: promotions_genericcontentblock promotions_genericcontentblock_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_genericcontentblock
    ADD CONSTRAINT promotions_genericcontentblock_pkey PRIMARY KEY (id);


--
-- TOC entry 10799 (class 2606 OID 6007818)
-- Name: promotions_genericcontentblockimage promotions_genericcontentblockimage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_genericcontentblockimage
    ADD CONSTRAINT promotions_genericcontentblockimage_pkey PRIMARY KEY (id);


--
-- TOC entry 10794 (class 2606 OID 6012514)
-- Name: promotions_genericcontentsection promotions_genericcontentsection_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_genericcontentsection
    ADD CONSTRAINT promotions_genericcontentsection_name_key UNIQUE (name);


--
-- TOC entry 10796 (class 2606 OID 6007811)
-- Name: promotions_genericcontentsection promotions_genericcontentsection_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_genericcontentsection
    ADD CONSTRAINT promotions_genericcontentsection_pkey PRIMARY KEY (id);


--
-- TOC entry 10774 (class 2606 OID 6003609)
-- Name: promotions_giftcard promotions_giftcard_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcard
    ADD CONSTRAINT promotions_giftcard_code_key UNIQUE (code);


--
-- TOC entry 10776 (class 2606 OID 6003607)
-- Name: promotions_giftcard promotions_giftcard_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcard
    ADD CONSTRAINT promotions_giftcard_pkey PRIMARY KEY (id);


--
-- TOC entry 10783 (class 2606 OID 6003630)
-- Name: promotions_giftcardbuyer promotions_giftcardbuyer_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcardbuyer
    ADD CONSTRAINT promotions_giftcardbuyer_email_key UNIQUE (email);


--
-- TOC entry 10785 (class 2606 OID 6003626)
-- Name: promotions_giftcardbuyer promotions_giftcardbuyer_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcardbuyer
    ADD CONSTRAINT promotions_giftcardbuyer_pkey PRIMARY KEY (id);


--
-- TOC entry 10788 (class 2606 OID 6003628)
-- Name: promotions_giftcardbuyer promotions_giftcardbuyer_stripe_customer_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcardbuyer
    ADD CONSTRAINT promotions_giftcardbuyer_stripe_customer_id_key UNIQUE (stripe_customer_id);


--
-- TOC entry 10779 (class 2606 OID 6003616)
-- Name: promotions_giftcardtransaction promotions_giftcardtransaction_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcardtransaction
    ADD CONSTRAINT promotions_giftcardtransaction_pkey PRIMARY KEY (id);


--
-- TOC entry 10282 (class 2606 OID 197391)
-- Name: promotions_itempromotion promotions_itempromotion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itempromotion
    ADD CONSTRAINT promotions_itempromotion_pkey PRIMARY KEY (id);


--
-- TOC entry 10285 (class 2606 OID 197394)
-- Name: promotions_itempromotion promotions_itempromotion_promo_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itempromotion
    ADD CONSTRAINT promotions_itempromotion_promo_code_key UNIQUE (promo_code);


--
-- TOC entry 10571 (class 2606 OID 4959931)
-- Name: promotions_itemsalepromotion promotions_itemsalepromotion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itemsalepromotion
    ADD CONSTRAINT promotions_itemsalepromotion_pkey PRIMARY KEY (id);


--
-- TOC entry 10574 (class 2606 OID 4959933)
-- Name: promotions_itemsalepromotion promotions_itemsalepromotion_promo_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itemsalepromotion
    ADD CONSTRAINT promotions_itemsalepromotion_promo_code_key UNIQUE (promo_code);


--
-- TOC entry 10580 (class 2606 OID 4959941)
-- Name: promotions_itemsalepromotionpurchase promotions_itemsalepromotionpurchase_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itemsalepromotionpurchase
    ADD CONSTRAINT promotions_itemsalepromotionpurchase_pkey PRIMARY KEY (id);


--
-- TOC entry 10291 (class 2606 OID 196010)
-- Name: promotions_promotion promotions_promotion_name_9329d1de_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion
    ADD CONSTRAINT promotions_promotion_name_9329d1de_uniq UNIQUE (name);


--
-- TOC entry 10293 (class 2606 OID 196012)
-- Name: promotions_promotion promotions_promotion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion
    ADD CONSTRAINT promotions_promotion_pkey PRIMARY KEY (id);


--
-- TOC entry 10299 (class 2606 OID 197953)
-- Name: promotions_promotion_plans promotions_promotion_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion_plans
    ADD CONSTRAINT promotions_promotion_plans_pkey PRIMARY KEY (id);


--
-- TOC entry 10303 (class 2606 OID 197957)
-- Name: promotions_promotion_plans promotions_promotion_plans_promotion_id_plan_id_c54e35de_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion_plans
    ADD CONSTRAINT promotions_promotion_plans_promotion_id_plan_id_c54e35de_uniq UNIQUE (promotion_id, plan_id);


--
-- TOC entry 10296 (class 2606 OID 196015)
-- Name: promotions_promotion promotions_promotion_promo_code_74a54987_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion
    ADD CONSTRAINT promotions_promotion_promo_code_74a54987_uniq UNIQUE (promo_code);


--
-- TOC entry 10306 (class 2606 OID 198117)
-- Name: promotions_stripecoupon promotions_stripecoupon_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_stripecoupon
    ADD CONSTRAINT promotions_stripecoupon_name_key UNIQUE (name);


--
-- TOC entry 10308 (class 2606 OID 198119)
-- Name: promotions_stripecoupon promotions_stripecoupon_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_stripecoupon
    ADD CONSTRAINT promotions_stripecoupon_pkey PRIMARY KEY (id);


--
-- TOC entry 10613 (class 2606 OID 5730150)
-- Name: purchaseorders_purchaseorder purchaseorders_purchaseo_vendor_id_order_number_3effc846_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseorder
    ADD CONSTRAINT purchaseorders_purchaseo_vendor_id_order_number_3effc846_uniq UNIQUE (vendor_id, order_number);


--
-- TOC entry 10616 (class 2606 OID 5730137)
-- Name: purchaseorders_purchaseorder purchaseorders_purchaseorder_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseorder
    ADD CONSTRAINT purchaseorders_purchaseorder_pkey PRIMARY KEY (id);


--
-- TOC entry 10702 (class 2606 OID 5749450)
-- Name: purchaseorders_purchaseordernote purchaseorders_purchaseordernote_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseordernote
    ADD CONSTRAINT purchaseorders_purchaseordernote_pkey PRIMARY KEY (id);


--
-- TOC entry 10622 (class 2606 OID 5730148)
-- Name: purchaseorders_purchaseordershipment purchaseorders_purchaseordershipment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseordershipment
    ADD CONSTRAINT purchaseorders_purchaseordershipment_pkey PRIMARY KEY (id);


--
-- TOC entry 10314 (class 2606 OID 185005)
-- Name: scores_fitscore scores_fitscore_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scores_fitscore
    ADD CONSTRAINT scores_fitscore_pkey PRIMARY KEY (id);


--
-- TOC entry 10319 (class 2606 OID 107226)
-- Name: scores_score scores_score_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scores_score
    ADD CONSTRAINT scores_score_pkey PRIMARY KEY (id);


--
-- TOC entry 10722 (class 2606 OID 5761125)
-- Name: silk_profile silk_profile_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_profile
    ADD CONSTRAINT silk_profile_pkey PRIMARY KEY (id);


--
-- TOC entry 10744 (class 2606 OID 5761162)
-- Name: silk_profile_queries silk_profile_queries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_profile_queries
    ADD CONSTRAINT silk_profile_queries_pkey PRIMARY KEY (id);


--
-- TOC entry 10747 (class 2606 OID 5761189)
-- Name: silk_profile_queries silk_profile_queries_profile_id_sqlquery_id_b2403d9b_uniq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_profile_queries
    ADD CONSTRAINT silk_profile_queries_profile_id_sqlquery_id_b2403d9b_uniq UNIQUE (profile_id, sqlquery_id);


--
-- TOC entry 10729 (class 2606 OID 5761133)
-- Name: silk_request silk_request_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_request
    ADD CONSTRAINT silk_request_pkey PRIMARY KEY (id);


--
-- TOC entry 10735 (class 2606 OID 5761141)
-- Name: silk_response silk_response_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_response
    ADD CONSTRAINT silk_response_pkey PRIMARY KEY (id);


--
-- TOC entry 10738 (class 2606 OID 5761143)
-- Name: silk_response silk_response_request_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_response
    ADD CONSTRAINT silk_response_request_id_key UNIQUE (request_id);


--
-- TOC entry 10740 (class 2606 OID 5761154)
-- Name: silk_sqlquery silk_sqlquery_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_sqlquery
    ADD CONSTRAINT silk_sqlquery_pkey PRIMARY KEY (id);


--
-- TOC entry 10562 (class 2606 OID 4674473)
-- Name: styleprofiles_clientstylistcasenote styleprofiles_clientstylistcasenote_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_clientstylistcasenote
    ADD CONSTRAINT styleprofiles_clientstylistcasenote_pkey PRIMARY KEY (id);


--
-- TOC entry 10852 (class 2606 OID 6014730)
-- Name: styleprofiles_signupevent styleprofiles_signupevent_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_signupevent
    ADD CONSTRAINT styleprofiles_signupevent_pkey PRIMARY KEY (id);


--
-- TOC entry 10405 (class 2606 OID 786446)
-- Name: styleprofiles_signupreason styleprofiles_signupreason_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_signupreason
    ADD CONSTRAINT styleprofiles_signupreason_pkey PRIMARY KEY (id);


--
-- TOC entry 10558 (class 2606 OID 4612336)
-- Name: styleprofiles_styleclusterbrandscores styleprofiles_styleclusterbrandscores_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleclusterbrandscores
    ADD CONSTRAINT styleprofiles_styleclusterbrandscores_pkey PRIMARY KEY (id);


--
-- TOC entry 10396 (class 2606 OID 786418)
-- Name: styleprofiles_stylecolorcluster styleprofiles_stylecolorcluster_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorcluster
    ADD CONSTRAINT styleprofiles_stylecolorcluster_pkey PRIMARY KEY (id);


--
-- TOC entry 10444 (class 2606 OID 1202826)
-- Name: styleprofiles_stylecolorclusteritems styleprofiles_stylecolorclusteritems_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusteritems
    ADD CONSTRAINT styleprofiles_stylecolorclusteritems_pkey PRIMARY KEY (id);


--
-- TOC entry 10400 (class 2606 OID 786438)
-- Name: styleprofiles_stylecolorclusterlikes styleprofiles_stylecolorclusterlikes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusterlikes
    ADD CONSTRAINT styleprofiles_stylecolorclusterlikes_pkey PRIMARY KEY (id);


--
-- TOC entry 10321 (class 2606 OID 195671)
-- Name: styleprofiles_styleprofile styleprofiles_styleprofile_client_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofile
    ADD CONSTRAINT styleprofiles_styleprofile_client_id_key UNIQUE (client_id);


--
-- TOC entry 10323 (class 2606 OID 195673)
-- Name: styleprofiles_styleprofile styleprofiles_styleprofile_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofile
    ADD CONSTRAINT styleprofiles_styleprofile_pkey PRIMARY KEY (id);


--
-- TOC entry 10841 (class 2606 OID 6013140)
-- Name: styleprofiles_styleprofileavoid styleprofiles_styleprofileavoid_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofileavoid
    ADD CONSTRAINT styleprofiles_styleprofileavoid_pkey PRIMARY KEY (id);


--
-- TOC entry 10326 (class 2606 OID 195175)
-- Name: styleprofiles_styleprofilelikes styleprofiles_styleprofilelikes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofilelikes
    ADD CONSTRAINT styleprofiles_styleprofilelikes_pkey PRIMARY KEY (id);


--
-- TOC entry 10329 (class 2606 OID 195630)
-- Name: styleprofiles_styleprofilesize styleprofiles_styleprofilesize_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofilesize
    ADD CONSTRAINT styleprofiles_styleprofilesize_pkey PRIMARY KEY (id);


--
-- TOC entry 10407 (class 2606 OID 829886)
-- Name: table_updates table_updates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.table_updates
    ADD CONSTRAINT table_updates_pkey PRIMARY KEY (update_id);


--
-- TOC entry 10455 (class 2606 OID 1234738)
-- Name: task_events task_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_events
    ADD CONSTRAINT task_events_pkey PRIMARY KEY (id);


--
-- TOC entry 10451 (class 2606 OID 1234725)
-- Name: task_parameters task_parameters_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_parameters
    ADD CONSTRAINT task_parameters_pkey PRIMARY KEY (task_id, name);


--
-- TOC entry 10449 (class 2606 OID 1234715)
-- Name: tasks tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_pkey PRIMARY KEY (id);


--
-- TOC entry 10402 (class 2606 OID 1367009)
-- Name: styleprofiles_stylecolorclusterlikes unique client cluster; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusterlikes
    ADD CONSTRAINT "unique client cluster" UNIQUE (client_id, cluster_id);


--
-- TOC entry 10228 (class 2606 OID 195908)
-- Name: plans_payment unique payment id; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_payment
    ADD CONSTRAINT "unique payment id" UNIQUE (stripe_invoice_id, stripe_charge_id, stripe_order_id);


--
-- TOC entry 10186 (class 2606 OID 6012238)
-- Name: packages_package unique_batch_slot; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT unique_batch_slot UNIQUE (batch_id, batch_slot);


--
-- TOC entry 9883 (class 1259 OID 198126)
-- Name: auth_group_name_a6ea08ec_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auth_group_name_a6ea08ec_like ON public.auth_group USING btree (name varchar_pattern_ops);


--
-- TOC entry 9888 (class 1259 OID 198034)
-- Name: auth_group_permissions_0e939a4f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auth_group_permissions_0e939a4f ON public.auth_group_permissions USING btree (group_id);


--
-- TOC entry 9889 (class 1259 OID 198035)
-- Name: auth_group_permissions_8373b171; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auth_group_permissions_8373b171 ON public.auth_group_permissions USING btree (permission_id);


--
-- TOC entry 9894 (class 1259 OID 197691)
-- Name: auth_permission_417f1b1c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auth_permission_417f1b1c ON public.auth_permission USING btree (content_type_id);


--
-- TOC entry 9906 (class 1259 OID 197860)
-- Name: auth_user_groups_0e939a4f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auth_user_groups_0e939a4f ON public.auth_user_groups USING btree (group_id);


--
-- TOC entry 9907 (class 1259 OID 197861)
-- Name: auth_user_groups_e8701ad4; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auth_user_groups_e8701ad4 ON public.auth_user_groups USING btree (user_id);


--
-- TOC entry 9912 (class 1259 OID 198005)
-- Name: auth_user_user_permissions_8373b171; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auth_user_user_permissions_8373b171 ON public.auth_user_user_permissions USING btree (permission_id);


--
-- TOC entry 9913 (class 1259 OID 198006)
-- Name: auth_user_user_permissions_e8701ad4; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auth_user_user_permissions_e8701ad4 ON public.auth_user_user_permissions USING btree (user_id);


--
-- TOC entry 9903 (class 1259 OID 195623)
-- Name: auth_user_username_6821ab7c_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auth_user_username_6821ab7c_like ON public.auth_user USING btree (username varchar_pattern_ops);


--
-- TOC entry 9918 (class 1259 OID 198179)
-- Name: authtoken_token_key_10f0b77e_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX authtoken_token_key_10f0b77e_like ON public.authtoken_token USING btree (key varchar_pattern_ops);


--
-- TOC entry 9839 (class 1259 OID 197499)
-- Name: brands_brand_name_5759061b_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_brand_name_5759061b_like ON public.brands_brand USING btree (name varchar_pattern_ops);


--
-- TOC entry 10354 (class 1259 OID 341290)
-- Name: brands_brandcluster_brand_id_1b6e0bf6; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_brandcluster_brand_id_1b6e0bf6 ON public.brands_brandcluster USING btree (brand_id);


--
-- TOC entry 10355 (class 1259 OID 341288)
-- Name: brands_brandcluster_cluster_name_bf9eb1b3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_brandcluster_cluster_name_bf9eb1b3 ON public.brands_brandcluster USING btree (cluster_name);


--
-- TOC entry 10356 (class 1259 OID 341289)
-- Name: brands_brandcluster_cluster_name_bf9eb1b3_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_brandcluster_cluster_name_bf9eb1b3_like ON public.brands_brandcluster USING btree (cluster_name varchar_pattern_ops);


--
-- TOC entry 10349 (class 1259 OID 341282)
-- Name: brands_brandclusterclient_client_id_57dfb6be; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_brandclusterclient_client_id_57dfb6be ON public.brands_brandclusterclient USING btree (client_id);


--
-- TOC entry 10350 (class 1259 OID 341280)
-- Name: brands_brandclusterclient_cluster_name_d2f0ea9b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_brandclusterclient_cluster_name_d2f0ea9b ON public.brands_brandclusterclient USING btree (cluster_name);


--
-- TOC entry 10351 (class 1259 OID 341281)
-- Name: brands_brandclusterclient_cluster_name_d2f0ea9b_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_brandclusterclient_cluster_name_d2f0ea9b_like ON public.brands_brandclusterclient USING btree (cluster_name varchar_pattern_ops);


--
-- TOC entry 9923 (class 1259 OID 196232)
-- Name: brands_brandlike_brand_id_530675e8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_brandlike_brand_id_530675e8 ON public.brands_brandlike USING btree (brand_id);


--
-- TOC entry 9924 (class 1259 OID 196233)
-- Name: brands_brandlike_client_id_c2a6dd5f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_brandlike_client_id_c2a6dd5f ON public.brands_brandlike USING btree (client_id);


--
-- TOC entry 10611 (class 1259 OID 5730126)
-- Name: brands_vendorcontact_vendor_id_25fbbcc5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_vendorcontact_vendor_id_25fbbcc5 ON public.brands_vendorcontact USING btree (vendor_id);


--
-- TOC entry 10927 (class 1259 OID 6021299)
-- Name: checkpoint_blobs_thread_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX checkpoint_blobs_thread_id_idx ON public.checkpoint_blobs USING btree (thread_id);


--
-- TOC entry 10930 (class 1259 OID 6021300)
-- Name: checkpoint_writes_thread_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX checkpoint_writes_thread_id_idx ON public.checkpoint_writes USING btree (thread_id);


--
-- TOC entry 10924 (class 1259 OID 6021298)
-- Name: checkpoints_thread_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX checkpoints_thread_id_idx ON public.checkpoints USING btree (thread_id);


--
-- TOC entry 10800 (class 1259 OID 6009191)
-- Name: clients_caseslotrollover_client_id_06c92140; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_caseslotrollover_client_id_06c92140 ON public.clients_caseslotrollover USING btree (client_id);


--
-- TOC entry 10801 (class 1259 OID 6009192)
-- Name: clients_caseslotrollover_consumed_by_id_c1ed6924; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_caseslotrollover_consumed_by_id_c1ed6924 ON public.clients_caseslotrollover USING btree (consumed_by_id);


--
-- TOC entry 9927 (class 1259 OID 195770)
-- Name: clients_client_12e1a87c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_client_12e1a87c ON public.clients_client USING btree (shipping_location_id);


--
-- TOC entry 9928 (class 1259 OID 195772)
-- Name: clients_client_pickup_location_id_755cb469; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_client_pickup_location_id_755cb469 ON public.clients_client USING btree (pickup_location_id);


--
-- TOC entry 9931 (class 1259 OID 223560)
-- Name: clients_client_referral_code_cbef09ec_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_client_referral_code_cbef09ec_like ON public.clients_client USING btree (referral_code varchar_pattern_ops);


--
-- TOC entry 9934 (class 1259 OID 196763)
-- Name: clients_clientbilling_2ea664e3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientbilling_2ea664e3 ON public.clients_clientbilling USING btree (current_subscription_id);


--
-- TOC entry 9937 (class 1259 OID 196766)
-- Name: clients_clientbilling_upgrade_subscription_id_ed2d82de; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientbilling_upgrade_subscription_id_ed2d82de ON public.clients_clientbilling USING btree (upgrade_subscription_id);


--
-- TOC entry 10751 (class 1259 OID 6001312)
-- Name: clients_clientcard_client_id_79148091; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientcard_client_id_79148091 ON public.clients_clientcard USING btree (client_id);


--
-- TOC entry 9938 (class 1259 OID 194988)
-- Name: clients_clientevent_2bfe9d72; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientevent_2bfe9d72 ON public.clients_clientevent USING btree (client_id);


--
-- TOC entry 9939 (class 1259 OID 3127666)
-- Name: clients_clientevent_event_bf78f532; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientevent_event_bf78f532 ON public.clients_clientevent USING btree (event);


--
-- TOC entry 9940 (class 1259 OID 3127667)
-- Name: clients_clientevent_event_bf78f532_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientevent_event_bf78f532_like ON public.clients_clientevent USING btree (event varchar_pattern_ops);


--
-- TOC entry 10389 (class 1259 OID 544702)
-- Name: clients_clientfollow_client_id_84e79eda; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientfollow_client_id_84e79eda ON public.clients_clientfollow USING btree (client_id);


--
-- TOC entry 10390 (class 1259 OID 544703)
-- Name: clients_clientfollow_following_id_e55ad0f6; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientfollow_following_id_e55ad0f6 ON public.clients_clientfollow USING btree (following_id);


--
-- TOC entry 9943 (class 1259 OID 196977)
-- Name: clients_clientnotes_client_id_756ba026; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientnotes_client_id_756ba026 ON public.clients_clientnotes USING btree (client_id);


--
-- TOC entry 9944 (class 1259 OID 196978)
-- Name: clients_clientnotes_created_by_id_48305e7e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientnotes_created_by_id_48305e7e ON public.clients_clientnotes USING btree (created_by_id);


--
-- TOC entry 10380 (class 1259 OID 502154)
-- Name: clients_clientnotification_client_id_fabe5e3c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientnotification_client_id_fabe5e3c ON public.clients_clientnotification USING btree (client_id);


--
-- TOC entry 10381 (class 1259 OID 502155)
-- Name: clients_clientnotification_initiating_client_id_df1a157a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientnotification_initiating_client_id_df1a157a ON public.clients_clientnotification USING btree (initiating_client_id);


--
-- TOC entry 10384 (class 1259 OID 502168)
-- Name: clients_clientpendingnot_client_id_initiating_cli_fa13923a_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientpendingnot_client_id_initiating_cli_fa13923a_idx ON public.clients_clientpendingnotification USING btree (client_id, initiating_client_id, notification_type, action_type, action_id, processed);


--
-- TOC entry 10385 (class 1259 OID 502166)
-- Name: clients_clientpendingnotification_client_id_083c4d52; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientpendingnotification_client_id_083c4d52 ON public.clients_clientpendingnotification USING btree (client_id);


--
-- TOC entry 10386 (class 1259 OID 502167)
-- Name: clients_clientpendingnotification_initiating_client_id_f83f6d42; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientpendingnotification_initiating_client_id_f83f6d42 ON public.clients_clientpendingnotification USING btree (initiating_client_id);


--
-- TOC entry 10335 (class 1259 OID 223546)
-- Name: clients_clientreferral_referee_email_2cec5d18; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientreferral_referee_email_2cec5d18 ON public.clients_clientreferral USING btree (referee_email);


--
-- TOC entry 10336 (class 1259 OID 223547)
-- Name: clients_clientreferral_referee_email_2cec5d18_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientreferral_referee_email_2cec5d18_like ON public.clients_clientreferral USING btree (referee_email varchar_pattern_ops);


--
-- TOC entry 10337 (class 1259 OID 223573)
-- Name: clients_clientreferral_referrer_id_200558b3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_clientreferral_referrer_id_200558b3 ON public.clients_clientreferral USING btree (referrer_id);


--
-- TOC entry 9951 (class 1259 OID 197589)
-- Name: clients_profileimage_client_id_e7290f23; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_profileimage_client_id_e7290f23 ON public.clients_profileimage USING btree (client_id);


--
-- TOC entry 10338 (class 1259 OID 223553)
-- Name: clients_referralcampaign_default_plan_id_2c16a69a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_referralcampaign_default_plan_id_2c16a69a ON public.clients_referralcampaign USING btree (default_plan_id);


--
-- TOC entry 10341 (class 1259 OID 435317)
-- Name: clients_referralcampaign_stripe_coupon_id_76512ba1; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_referralcampaign_stripe_coupon_id_76512ba1 ON public.clients_referralcampaign USING btree (stripe_coupon_id);


--
-- TOC entry 10516 (class 1259 OID 1992772)
-- Name: clients_referralcampaignplandiscount_campaign_id_19d01bc4; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_referralcampaignplandiscount_campaign_id_19d01bc4 ON public.clients_referralcampaignplandiscount USING btree (campaign_id);


--
-- TOC entry 10519 (class 1259 OID 1992773)
-- Name: clients_referralcampaignplandiscount_plan_id_b1d1ab99; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_referralcampaignplandiscount_plan_id_b1d1ab99 ON public.clients_referralcampaignplandiscount USING btree (plan_id);


--
-- TOC entry 10520 (class 1259 OID 1992775)
-- Name: clients_referralcampaignplandiscount_stripe_coupon_id_953d707d; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_referralcampaignplandiscount_stripe_coupon_id_953d707d ON public.clients_referralcampaignplandiscount USING btree (stripe_coupon_id);


--
-- TOC entry 10342 (class 1259 OID 223559)
-- Name: clients_referralconversion_campaign_at_conversion_id_83bf2924; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_referralconversion_campaign_at_conversion_id_83bf2924 ON public.clients_referralconversion USING btree (campaign_at_conversion_id);


--
-- TOC entry 10345 (class 1259 OID 223561)
-- Name: clients_referralconversion_referee_id_7daa1596; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_referralconversion_referee_id_7daa1596 ON public.clients_referralconversion USING btree (referee_id);


--
-- TOC entry 10346 (class 1259 OID 223567)
-- Name: clients_referralconversion_referrer_id_3d034cac; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_referralconversion_referrer_id_3d034cac ON public.clients_referralconversion USING btree (referrer_id);


--
-- TOC entry 10674 (class 1259 OID 5746450)
-- Name: clients_tokenimpersonation_impersonated_id_393cb042; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_tokenimpersonation_impersonated_id_393cb042 ON public.clients_tokenimpersonation USING btree (impersonated_id);


--
-- TOC entry 10675 (class 1259 OID 5746451)
-- Name: clients_tokenimpersonation_impersonation_token_id_69ca6e6e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_tokenimpersonation_impersonation_token_id_69ca6e6e ON public.clients_tokenimpersonation USING btree (impersonation_token_id);


--
-- TOC entry 10676 (class 1259 OID 5746452)
-- Name: clients_tokenimpersonation_impersonation_token_id_69ca6e6e_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_tokenimpersonation_impersonation_token_id_69ca6e6e_like ON public.clients_tokenimpersonation USING btree (impersonation_token_id varchar_pattern_ops);


--
-- TOC entry 10677 (class 1259 OID 5746453)
-- Name: clients_tokenimpersonation_impersonator_id_c5b6b2a7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX clients_tokenimpersonation_impersonator_id_c5b6b2a7 ON public.clients_tokenimpersonation USING btree (impersonator_id);


--
-- TOC entry 9954 (class 1259 OID 195321)
-- Name: closets_closet_client_id_62ed65fb; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_closet_client_id_62ed65fb ON public.closets_closet USING btree (client_id);


--
-- TOC entry 9958 (class 1259 OID 107204)
-- Name: closets_closet_items_82bfda79; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_closet_items_82bfda79 ON public.closets_closet_items USING btree (item_id);


--
-- TOC entry 9961 (class 1259 OID 107217)
-- Name: closets_closet_items_f5396187; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_closet_items_f5396187 ON public.closets_closet_items USING btree (closet_id);


--
-- TOC entry 9957 (class 1259 OID 195354)
-- Name: closets_closet_show_client_last_modified_by_id_0f458ad0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_closet_show_client_last_modified_by_id_0f458ad0 ON public.closets_closet USING btree (show_client_last_modified_by_id);


--
-- TOC entry 9964 (class 1259 OID 195229)
-- Name: closets_closetlikes_client_id_9561ddf5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_closetlikes_client_id_9561ddf5 ON public.closets_closetlikes USING btree (client_id);


--
-- TOC entry 9965 (class 1259 OID 195230)
-- Name: closets_closetlikes_itemtype_id_53a50d83; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_closetlikes_itemtype_id_53a50d83 ON public.closets_closetlikes USING btree (itemtype_id);


--
-- TOC entry 9968 (class 1259 OID 196825)
-- Name: closets_closetselected_client_id_c56276c2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_closetselected_client_id_c56276c2 ON public.closets_closetselected USING btree (client_id);


--
-- TOC entry 9969 (class 1259 OID 196826)
-- Name: closets_closetselected_itemtype_id_d16bc817; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_closetselected_itemtype_id_d16bc817 ON public.closets_closetselected USING btree (itemtype_id);


--
-- TOC entry 10548 (class 1259 OID 3908007)
-- Name: closets_stylingrequestfullfillment_closet_id_a76a8d43; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_stylingrequestfullfillment_closet_id_a76a8d43 ON public.closets_stylingrequestfullfillment USING btree (closet_id);


--
-- TOC entry 10551 (class 1259 OID 3908008)
-- Name: closets_stylingrequestfullfillment_stylist_id_f9963dae; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX closets_stylingrequestfullfillment_stylist_id_f9963dae ON public.closets_stylingrequestfullfillment USING btree (stylist_id);


--
-- TOC entry 9972 (class 1259 OID 197784)
-- Name: community_announcement_client_id_eb0aa1ed; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_announcement_client_id_eb0aa1ed ON public.community_announcement USING btree (client_id);


--
-- TOC entry 9977 (class 1259 OID 198157)
-- Name: community_announcement_style_colors_announcement_id_1f3eaf89; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_announcement_style_colors_announcement_id_1f3eaf89 ON public.community_announcement_style_colors USING btree (announcement_id);


--
-- TOC entry 9980 (class 1259 OID 198160)
-- Name: community_announcement_style_colors_stylecolor_id_ada23560; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_announcement_style_colors_stylecolor_id_ada23560 ON public.community_announcement_style_colors USING btree (stylecolor_id);


--
-- TOC entry 9983 (class 1259 OID 198200)
-- Name: community_announcement_tags_announcement_id_0c8b2757; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_announcement_tags_announcement_id_0c8b2757 ON public.community_announcement_tags USING btree (announcement_id);


--
-- TOC entry 9986 (class 1259 OID 198203)
-- Name: community_announcement_tags_tag_id_8d671f2e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_announcement_tags_tag_id_8d671f2e ON public.community_announcement_tags USING btree (tag_id);


--
-- TOC entry 9987 (class 1259 OID 198024)
-- Name: community_announcementimage_announcement_id_9f754484; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_announcementimage_announcement_id_9f754484 ON public.community_announcementimage USING btree (announcement_id);


--
-- TOC entry 9988 (class 1259 OID 198025)
-- Name: community_announcementimage_client_id_6e733060; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_announcementimage_client_id_6e733060 ON public.community_announcementimage USING btree (client_id);


--
-- TOC entry 9991 (class 1259 OID 197142)
-- Name: community_feeditem_client_id_628e4483; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditem_client_id_628e4483 ON public.community_feeditem USING btree (client_id);


--
-- TOC entry 9992 (class 1259 OID 197143)
-- Name: community_feeditem_item_content_type_id_9e2f3730; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditem_item_content_type_id_9e2f3730 ON public.community_feeditem USING btree (item_content_type_id);


--
-- TOC entry 9995 (class 1259 OID 197603)
-- Name: community_feeditem_style_colors_feeditem_id_5b7abe9a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditem_style_colors_feeditem_id_5b7abe9a ON public.community_feeditem_style_colors USING btree (feeditem_id);


--
-- TOC entry 9998 (class 1259 OID 197606)
-- Name: community_feeditem_style_colors_stylecolor_id_50544db5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditem_style_colors_stylecolor_id_50544db5 ON public.community_feeditem_style_colors USING btree (stylecolor_id);


--
-- TOC entry 10001 (class 1259 OID 197672)
-- Name: community_feeditem_tags_feeditem_id_8519a186; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditem_tags_feeditem_id_8519a186 ON public.community_feeditem_tags USING btree (feeditem_id);


--
-- TOC entry 10006 (class 1259 OID 197677)
-- Name: community_feeditem_tags_tag_id_24749f5a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditem_tags_tag_id_24749f5a ON public.community_feeditem_tags USING btree (tag_id);


--
-- TOC entry 10007 (class 1259 OID 197444)
-- Name: community_feeditemcomment_client_id_07ca32f7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditemcomment_client_id_07ca32f7 ON public.community_feeditemcomment USING btree (client_id);


--
-- TOC entry 10008 (class 1259 OID 197445)
-- Name: community_feeditemcomment_feed_item_id_e302acf9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditemcomment_feed_item_id_e302acf9 ON public.community_feeditemcomment USING btree (feed_item_id);


--
-- TOC entry 10507 (class 1259 OID 1664287)
-- Name: community_feeditemcommentmembertag_client_id_d88b97b9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditemcommentmembertag_client_id_d88b97b9 ON public.community_feeditemcommentmembertag USING btree (client_id);


--
-- TOC entry 10508 (class 1259 OID 1664288)
-- Name: community_feeditemcommentmembertag_feeditem_comment_id_fe7da09d; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditemcommentmembertag_feeditem_comment_id_fe7da09d ON public.community_feeditemcommentmembertag USING btree (feeditem_comment_id);


--
-- TOC entry 10011 (class 1259 OID 196947)
-- Name: community_feeditemlike_client_id_3db7800f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditemlike_client_id_3db7800f ON public.community_feeditemlike USING btree (client_id);


--
-- TOC entry 10012 (class 1259 OID 196948)
-- Name: community_feeditemlike_feed_item_id_d303a94d; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditemlike_feed_item_id_d303a94d ON public.community_feeditemlike USING btree (feed_item_id);


--
-- TOC entry 10503 (class 1259 OID 1664275)
-- Name: community_feeditemmembertag_client_id_3761cfd8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditemmembertag_client_id_3761cfd8 ON public.community_feeditemmembertag USING btree (client_id);


--
-- TOC entry 10504 (class 1259 OID 1664276)
-- Name: community_feeditemmembertag_feeditem_id_a2ef5cfe; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_feeditemmembertag_feeditem_id_a2ef5cfe ON public.community_feeditemmembertag USING btree (feeditem_id);


--
-- TOC entry 10364 (class 1259 OID 379573)
-- Name: community_genericfeeditem__genericfeeditem_id_6f961a15; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_genericfeeditem__genericfeeditem_id_6f961a15 ON public.community_genericfeeditem_style_colors USING btree (genericfeeditem_id);


--
-- TOC entry 10359 (class 1259 OID 379560)
-- Name: community_genericfeeditem_client_id_731d1aa2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_genericfeeditem_client_id_731d1aa2 ON public.community_genericfeeditem USING btree (client_id);


--
-- TOC entry 10367 (class 1259 OID 379574)
-- Name: community_genericfeeditem_style_colors_stylecolor_id_c8b46b89; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_genericfeeditem_style_colors_stylecolor_id_c8b46b89 ON public.community_genericfeeditem_style_colors USING btree (stylecolor_id);


--
-- TOC entry 10370 (class 1259 OID 379587)
-- Name: community_genericfeeditem_tags_genericfeeditem_id_2af0300d; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_genericfeeditem_tags_genericfeeditem_id_2af0300d ON public.community_genericfeeditem_tags USING btree (genericfeeditem_id);


--
-- TOC entry 10373 (class 1259 OID 379588)
-- Name: community_genericfeeditem_tags_tag_id_fd291ec7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_genericfeeditem_tags_tag_id_fd291ec7 ON public.community_genericfeeditem_tags USING btree (tag_id);


--
-- TOC entry 10374 (class 1259 OID 379599)
-- Name: community_genericfeeditemimage_client_id_2b8f5292; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_genericfeeditemimage_client_id_2b8f5292 ON public.community_genericfeeditemimage USING btree (client_id);


--
-- TOC entry 10375 (class 1259 OID 379600)
-- Name: community_genericfeeditemimage_generic_feed_item_id_5a1961e9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_genericfeeditemimage_generic_feed_item_id_5a1961e9 ON public.community_genericfeeditemimage USING btree (generic_feed_item_id);


--
-- TOC entry 10015 (class 1259 OID 197310)
-- Name: community_look_client_id_697c45b6; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_look_client_id_697c45b6 ON public.community_look USING btree (client_id);


--
-- TOC entry 10018 (class 1259 OID 197620)
-- Name: community_look_style_colors_look_id_af064ef5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_look_style_colors_look_id_af064ef5 ON public.community_look_style_colors USING btree (look_id);


--
-- TOC entry 10023 (class 1259 OID 197625)
-- Name: community_look_style_colors_stylecolor_id_2444336f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_look_style_colors_stylecolor_id_2444336f ON public.community_look_style_colors USING btree (stylecolor_id);


--
-- TOC entry 10024 (class 1259 OID 197684)
-- Name: community_look_tags_look_id_2b3f1230; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_look_tags_look_id_2b3f1230 ON public.community_look_tags USING btree (look_id);


--
-- TOC entry 10029 (class 1259 OID 197689)
-- Name: community_look_tags_tag_id_5203d72a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_look_tags_tag_id_5203d72a ON public.community_look_tags USING btree (tag_id);


--
-- TOC entry 10030 (class 1259 OID 197466)
-- Name: community_lookimage_client_id_1531e9d4; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_lookimage_client_id_1531e9d4 ON public.community_lookimage USING btree (client_id);


--
-- TOC entry 10031 (class 1259 OID 197467)
-- Name: community_lookimage_look_id_159f576b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_lookimage_look_id_159f576b ON public.community_lookimage USING btree (look_id);


--
-- TOC entry 10488 (class 1259 OID 1607879)
-- Name: community_memberstylecolor_member_style_color_collect_8f8756b8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_memberstylecolor_member_style_color_collect_8f8756b8 ON public.community_memberstylecolorcollectionstylecolor USING btree (member_style_color_collection_id);


--
-- TOC entry 10495 (class 1259 OID 1607893)
-- Name: community_memberstylecolor_memberstylecolorcollection_6d1a0067; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_memberstylecolor_memberstylecolorcollection_6d1a0067 ON public.community_memberstylecolorcollection_tags USING btree (memberstylecolorcollection_id);


--
-- TOC entry 10489 (class 1259 OID 2217314)
-- Name: community_memberstylecolor_source_id_c3a91c8e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_memberstylecolor_source_id_c3a91c8e ON public.community_memberstylecolorcollectionstylecolor USING btree (source_id);


--
-- TOC entry 10490 (class 1259 OID 1607880)
-- Name: community_memberstylecolor_style_color_id_57ffb690; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_memberstylecolor_style_color_id_57ffb690 ON public.community_memberstylecolorcollectionstylecolor USING btree (style_color_id);


--
-- TOC entry 10483 (class 1259 OID 1607868)
-- Name: community_memberstylecolorcollection_client_id_f57b2e79; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_memberstylecolorcollection_client_id_f57b2e79 ON public.community_memberstylecolorcollection USING btree (client_id);


--
-- TOC entry 10484 (class 1259 OID 6018008)
-- Name: community_memberstylecolorcollection_name_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_memberstylecolorcollection_name_trgm_idx ON public.community_memberstylecolorcollection USING gin (name public.gin_trgm_ops);


--
-- TOC entry 10498 (class 1259 OID 1607894)
-- Name: community_memberstylecolorcollection_tags_tag_id_848509dd; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_memberstylecolorcollection_tags_tag_id_848509dd ON public.community_memberstylecolorcollection_tags USING btree (tag_id);


--
-- TOC entry 10487 (class 1259 OID 6018009)
-- Name: community_memberstylecolorcollection_upper_name_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_memberstylecolorcollection_upper_name_trgm_idx ON public.community_memberstylecolorcollection USING gin (upper((name)::text) public.gin_trgm_ops);


--
-- TOC entry 10036 (class 1259 OID 1298627)
-- Name: community_systemtag_tag_5cec8c0e_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_systemtag_tag_5cec8c0e_like ON public.community_systemtag USING btree (tag varchar_pattern_ops);


--
-- TOC entry 10041 (class 1259 OID 417548)
-- Name: community_tag_tag_c4d5103a_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_tag_tag_c4d5103a_like ON public.community_tag USING btree (tag varchar_pattern_ops);


--
-- TOC entry 10499 (class 1259 OID 1607913)
-- Name: community_waitlistnotifica_member_style_color_collect_efdfd1e9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_waitlistnotifica_member_style_color_collect_efdfd1e9 ON public.community_waitlistnotification USING btree (member_style_color_collection_id);


--
-- TOC entry 10502 (class 1259 OID 1607914)
-- Name: community_waitlistnotification_style_color_id_a77a3baf; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX community_waitlistnotification_style_color_id_a77a3baf ON public.community_waitlistnotification USING btree (style_color_id);


--
-- TOC entry 10044 (class 1259 OID 107224)
-- Name: daily_item_status_datestamp_ind; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX daily_item_status_datestamp_ind ON public.daily_item_status USING btree (datestamp);


--
-- TOC entry 10045 (class 1259 OID 195358)
-- Name: django_admin_log_417f1b1c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX django_admin_log_417f1b1c ON public.django_admin_log USING btree (content_type_id);


--
-- TOC entry 10046 (class 1259 OID 195361)
-- Name: django_admin_log_e8701ad4; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX django_admin_log_e8701ad4 ON public.django_admin_log USING btree (user_id);


--
-- TOC entry 10055 (class 1259 OID 195192)
-- Name: django_session_de54fa62; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX django_session_de54fa62 ON public.django_session USING btree (expire_date);


--
-- TOC entry 10058 (class 1259 OID 195195)
-- Name: django_session_session_key_c0390e0f_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX django_session_session_key_c0390e0f_like ON public.django_session USING btree (session_key varchar_pattern_ops);


--
-- TOC entry 10061 (class 1259 OID 197532)
-- Name: experiments_bucket_variant_id_7ba39a46; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_bucket_variant_id_7ba39a46 ON public.experiments_bucket USING btree (variant_id);


--
-- TOC entry 10062 (class 1259 OID 197533)
-- Name: experiments_bucket_version_id_50a95220; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_bucket_version_id_50a95220 ON public.experiments_bucket USING btree (version_id);


--
-- TOC entry 10063 (class 1259 OID 197820)
-- Name: experiments_experiment_activated_by_id_bef8ee9b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_experiment_activated_by_id_bef8ee9b ON public.experiments_experiment USING btree (activated_by_id);


--
-- TOC entry 10064 (class 1259 OID 197821)
-- Name: experiments_experiment_created_by_id_7a6e7047; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_experiment_created_by_id_7a6e7047 ON public.experiments_experiment USING btree (created_by_id);


--
-- TOC entry 10065 (class 1259 OID 197822)
-- Name: experiments_experiment_ended_by_id_a0f43df2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_experiment_ended_by_id_a0f43df2 ON public.experiments_experiment USING btree (ended_by_id);


--
-- TOC entry 10070 (class 1259 OID 197830)
-- Name: experiments_experiment_status_1b287e71; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_experiment_status_1b287e71 ON public.experiments_experiment USING btree (status);


--
-- TOC entry 10071 (class 1259 OID 197831)
-- Name: experiments_experiment_status_1b287e71_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_experiment_status_1b287e71_like ON public.experiments_experiment USING btree (status varchar_pattern_ops);


--
-- TOC entry 10074 (class 1259 OID 196404)
-- Name: experiments_experimentevent_experiment_id_65240235; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_experimentevent_experiment_id_65240235 ON public.experiments_experimentevent USING btree (experiment_id);


--
-- TOC entry 10077 (class 1259 OID 196407)
-- Name: experiments_experimentevent_variant_id_4fb5b9af; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_experimentevent_variant_id_4fb5b9af ON public.experiments_experimentevent USING btree (variant_id);


--
-- TOC entry 10072 (class 1259 OID 197832)
-- Name: experiments_identif_c42a47_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_identif_c42a47_idx ON public.experiments_experiment USING btree (identifier_type, status);


--
-- TOC entry 10073 (class 1259 OID 197833)
-- Name: experiments_name_512398_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_name_512398_idx ON public.experiments_experiment USING btree (name);


--
-- TOC entry 10079 (class 1259 OID 198086)
-- Name: experiments_override_created_by_id_38f0cba4; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_override_created_by_id_38f0cba4 ON public.experiments_override USING btree (created_by_id);


--
-- TOC entry 10080 (class 1259 OID 198087)
-- Name: experiments_override_deleted_by_id_ed0d3870; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_override_deleted_by_id_ed0d3870 ON public.experiments_override USING btree (deleted_by_id);


--
-- TOC entry 10081 (class 1259 OID 198088)
-- Name: experiments_override_experiment_id_9ce11fdf; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_override_experiment_id_9ce11fdf ON public.experiments_override USING btree (experiment_id);


--
-- TOC entry 10084 (class 1259 OID 198091)
-- Name: experiments_override_variant_id_260abf9c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_override_variant_id_260abf9c ON public.experiments_override USING btree (variant_id);


--
-- TOC entry 10085 (class 1259 OID 197964)
-- Name: experiments_variant_experiment_id_76682548; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_variant_experiment_id_76682548 ON public.experiments_variant USING btree (experiment_id);


--
-- TOC entry 10092 (class 1259 OID 198051)
-- Name: experiments_version_created_by_id_f4aae5d1; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_version_created_by_id_f4aae5d1 ON public.experiments_version USING btree (created_by_id);


--
-- TOC entry 10093 (class 1259 OID 198052)
-- Name: experiments_version_experiment_id_71ee921b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX experiments_version_experiment_id_71ee921b ON public.experiments_version USING btree (experiment_id);


--
-- TOC entry 10078 (class 1259 OID 6016090)
-- Name: idx_event_identifier; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_event_identifier ON public.experiments_experimentevent USING btree (identifier);


--
-- TOC entry 9847 (class 1259 OID 6018892)
-- Name: idx_items_style_category_text; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_items_style_category_text ON public.items_style USING btree (((category)::text));


--
-- TOC entry 10096 (class 1259 OID 196213)
-- Name: impersonate_impersonationlog_impersonating_id_afd114fc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX impersonate_impersonationlog_impersonating_id_afd114fc ON public.impersonate_impersonationlog USING btree (impersonating_id);


--
-- TOC entry 10097 (class 1259 OID 196214)
-- Name: impersonate_impersonationlog_impersonator_id_1ecfe8ce; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX impersonate_impersonationlog_impersonator_id_1ecfe8ce ON public.impersonate_impersonationlog USING btree (impersonator_id);


--
-- TOC entry 10421 (class 1259 OID 865800)
-- Name: items_addonitem_attributes_addonitem_id_c2b7d6ca; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitem_attributes_addonitem_id_c2b7d6ca ON public.items_addonitem_attributes USING btree (addonitem_id);


--
-- TOC entry 10422 (class 1259 OID 865801)
-- Name: items_addonitem_attributes_addonitemattribute_id_8265106a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitem_attributes_addonitemattribute_id_8265106a ON public.items_addonitem_attributes USING btree (addonitemattribute_id);


--
-- TOC entry 10100 (class 1259 OID 865764)
-- Name: items_addonitem_brand_id_43df1f64; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitem_brand_id_43df1f64 ON public.items_addonitem USING btree (brand_id);


--
-- TOC entry 10103 (class 1259 OID 865802)
-- Name: items_addonitempurchase_add_on_item_type_id_0cb618f5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitempurchase_add_on_item_type_id_0cb618f5 ON public.items_addonitempurchase USING btree (add_on_item_type_id);


--
-- TOC entry 10104 (class 1259 OID 197714)
-- Name: items_addonitempurchase_addon_item_id_f1ec3891; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitempurchase_addon_item_id_f1ec3891 ON public.items_addonitempurchase USING btree (addon_item_id);


--
-- TOC entry 10105 (class 1259 OID 197715)
-- Name: items_addonitempurchase_client_id_7e5effb2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitempurchase_client_id_7e5effb2 ON public.items_addonitempurchase USING btree (client_id);


--
-- TOC entry 10106 (class 1259 OID 197716)
-- Name: items_addonitempurchase_package_id_c2505d34; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitempurchase_package_id_c2505d34 ON public.items_addonitempurchase USING btree (package_id);


--
-- TOC entry 10410 (class 1259 OID 865782)
-- Name: items_addonitemstylecolor_add_on_item_id_54d43210; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitemstylecolor_add_on_item_id_54d43210 ON public.items_addonitemstylecolor USING btree (add_on_item_id);


--
-- TOC entry 10416 (class 1259 OID 865781)
-- Name: items_addonitemstylecolori_add_on_item_style_color_id_332875bc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitemstylecolori_add_on_item_style_color_id_332875bc ON public.items_addonitemstylecolorimage USING btree (add_on_item_style_color_id);


--
-- TOC entry 10413 (class 1259 OID 865775)
-- Name: items_addonitemstyletype_add_on_item_style_color_id_db469172; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_addonitemstyletype_add_on_item_style_color_id_db469172 ON public.items_addonitemstyletype USING btree (add_on_item_style_color_id);


--
-- TOC entry 10109 (class 1259 OID 197739)
-- Name: items_categorydata_category_08f94108; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_categorydata_category_08f94108 ON public.items_categorydata USING btree (category);


--
-- TOC entry 10110 (class 1259 OID 197740)
-- Name: items_categorydata_category_08f94108_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_categorydata_category_08f94108_like ON public.items_categorydata USING btree (category varchar_pattern_ops);


--
-- TOC entry 10113 (class 1259 OID 197743)
-- Name: items_categorydata_subcategory_452393b9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_categorydata_subcategory_452393b9 ON public.items_categorydata USING btree (subcategory);


--
-- TOC entry 10114 (class 1259 OID 197744)
-- Name: items_categorydata_subcategory_452393b9_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_categorydata_subcategory_452393b9_like ON public.items_categorydata USING btree (subcategory varchar_pattern_ops);


--
-- TOC entry 10585 (class 1259 OID 5181704)
-- Name: items_checkoutrecommendation_slot_id_e4cc5e51; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_checkoutrecommendation_slot_id_e4cc5e51 ON public.items_checkoutrecommendation USING btree (slot_id);


--
-- TOC entry 10586 (class 1259 OID 5181705)
-- Name: items_checkoutrecommendation_style_color_id_493af1c9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_checkoutrecommendation_style_color_id_493af1c9 ON public.items_checkoutrecommendation USING btree (style_color_id);


--
-- TOC entry 10115 (class 1259 OID 197663)
-- Name: items_condition_condition_group_id_aa341906; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_condition_condition_group_id_aa341906 ON public.items_condition USING btree (condition_group_id);


--
-- TOC entry 10120 (class 1259 OID 197920)
-- Name: items_conditiongroup_style_color_section_id_12f657f5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_conditiongroup_style_color_section_id_12f657f5 ON public.items_conditiongroup USING btree (style_color_section_id);


--
-- TOC entry 10768 (class 1259 OID 6001400)
-- Name: items_functionalissue_qc_feedback_id_c9b181ad; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_functionalissue_qc_feedback_id_c9b181ad ON public.items_functionalissue USING btree (qc_feedback_id);


--
-- TOC entry 9818 (class 1259 OID 195689)
-- Name: items_item_94757cae; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_94757cae ON public.items_item USING btree (type_id);


--
-- TOC entry 9819 (class 1259 OID 195690)
-- Name: items_item_9acb4454; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_9acb4454 ON public.items_item USING btree (status);


--
-- TOC entry 9822 (class 1259 OID 4397597)
-- Name: items_item_epc_0d497e49_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_epc_0d497e49_like ON public.items_item USING btree (epc varchar_pattern_ops);


--
-- TOC entry 9827 (class 1259 OID 6030135)
-- Name: items_item_most_recent_rack_location_id_14df04f7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_most_recent_rack_location_id_14df04f7 ON public.items_item USING btree (most_recent_rack_location_id);


--
-- TOC entry 9830 (class 1259 OID 5730185)
-- Name: items_item_purchase_order_id_0b58c427; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_purchase_order_id_0b58c427 ON public.items_item USING btree (purchase_order_id);


--
-- TOC entry 9831 (class 1259 OID 2448671)
-- Name: items_item_rack_location_id_fd35aaa9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_rack_location_id_fd35aaa9 ON public.items_item USING btree (rack_location_id);


--
-- TOC entry 9832 (class 1259 OID 195691)
-- Name: items_item_received_by_id_8ca2bbd5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_received_by_id_8ca2bbd5 ON public.items_item USING btree (received_by_id);


--
-- TOC entry 9833 (class 1259 OID 195692)
-- Name: items_item_removed_by_id_58e1b750; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_removed_by_id_58e1b750 ON public.items_item USING btree (removed_by_id);


--
-- TOC entry 9834 (class 1259 OID 195693)
-- Name: items_item_retail_location_id_7d60f042; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_retail_location_id_7d60f042 ON public.items_item USING btree (retail_location_id);


--
-- TOC entry 9835 (class 1259 OID 195694)
-- Name: items_item_status_caf03235_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_status_caf03235_like ON public.items_item USING btree (status varchar_pattern_ops);


--
-- TOC entry 9836 (class 1259 OID 195695)
-- Name: items_item_uuid_c9d5865e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_item_uuid_c9d5865e ON public.items_item USING btree (uuid);


--
-- TOC entry 9860 (class 1259 OID 185014)
-- Name: items_itemevent_82bfda79; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemevent_82bfda79 ON public.items_itemevent USING btree (item_id);


--
-- TOC entry 9861 (class 1259 OID 185015)
-- Name: items_itemevent_created_by_id_f37f6b5d; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemevent_created_by_id_f37f6b5d ON public.items_itemevent USING btree (created_by_id);


--
-- TOC entry 9862 (class 1259 OID 4604720)
-- Name: items_itemevent_event_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemevent_event_idx ON public.items_itemevent USING btree (event);


--
-- TOC entry 9870 (class 1259 OID 197573)
-- Name: items_itemf_departm_785d45_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemf_departm_785d45_idx ON public.items_itemfit USING btree (department, customer_size);


--
-- TOC entry 9865 (class 1259 OID 195276)
-- Name: items_itemfeedback_2bfe9d72; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemfeedback_2bfe9d72 ON public.items_itemfeedback USING btree (client_id);


--
-- TOC entry 9866 (class 1259 OID 195277)
-- Name: items_itemfeedback_82bfda79; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemfeedback_82bfda79 ON public.items_itemfeedback USING btree (item_id);


--
-- TOC entry 9867 (class 1259 OID 195278)
-- Name: items_itemfeedback_b463ee43; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemfeedback_b463ee43 ON public.items_itemfeedback USING btree (itemtype_id);


--
-- TOC entry 10458 (class 1259 OID 1298648)
-- Name: items_itemfeedback_system_tags_itemfeedback_id_2aa22fae; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemfeedback_system_tags_itemfeedback_id_2aa22fae ON public.items_itemfeedback_system_tags USING btree (itemfeedback_id);


--
-- TOC entry 10461 (class 1259 OID 1298649)
-- Name: items_itemfeedback_system_tags_systemtag_id_5d77934e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemfeedback_system_tags_systemtag_id_5d77934e ON public.items_itemfeedback_system_tags USING btree (systemtag_id);


--
-- TOC entry 10121 (class 1259 OID 197071)
-- Name: items_itemfeedbackphoto_client_id_1cf3ece4; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemfeedbackphoto_client_id_1cf3ece4 ON public.items_itemfeedbackphoto USING btree (client_id);


--
-- TOC entry 10122 (class 1259 OID 197072)
-- Name: items_itemfeedbackphoto_item_feedback_id_1205476b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemfeedbackphoto_item_feedback_id_1205476b ON public.items_itemfeedbackphoto USING btree (item_feedback_id);


--
-- TOC entry 10479 (class 1259 OID 1489672)
-- Name: items_itemfeedbackrating_client_id_d556ecde; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemfeedbackrating_client_id_d556ecde ON public.items_itemfeedbackrating USING btree (client_id);


--
-- TOC entry 10480 (class 1259 OID 1489673)
-- Name: items_itemfeedbackrating_item_feedback_id_145b9000; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemfeedbackrating_item_feedback_id_145b9000 ON public.items_itemfeedbackrating USING btree (item_feedback_id);


--
-- TOC entry 10631 (class 1259 OID 5734347)
-- Name: items_itemsale_brands_brand_id_62ab59f3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemsale_brands_brand_id_62ab59f3 ON public.items_itemsale_brands USING btree (brand_id);


--
-- TOC entry 10632 (class 1259 OID 5734346)
-- Name: items_itemsale_brands_itemsale_id_3de1daa6; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemsale_brands_itemsale_id_3de1daa6 ON public.items_itemsale_brands USING btree (itemsale_id);


--
-- TOC entry 10859 (class 1259 OID 6015310)
-- Name: items_itemsale_eligible_plan_tiers_itemsale_id_0401d322; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemsale_eligible_plan_tiers_itemsale_id_0401d322 ON public.items_itemsale_eligible_plan_tiers USING btree (itemsale_id);


--
-- TOC entry 10862 (class 1259 OID 6015311)
-- Name: items_itemsale_eligible_plan_tiers_plantier_id_dad833a9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemsale_eligible_plan_tiers_plantier_id_dad833a9 ON public.items_itemsale_eligible_plan_tiers USING btree (plantier_id);


--
-- TOC entry 10637 (class 1259 OID 6011448)
-- Name: items_itemsalecategory_brand_id_451af73a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemsalecategory_brand_id_451af73a ON public.items_itemsalecategory USING btree (brand_id);


--
-- TOC entry 10640 (class 1259 OID 5734353)
-- Name: items_itemsalecategory_sale_id_98b0200a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemsalecategory_sale_id_98b0200a ON public.items_itemsalecategory USING btree (sale_id);


--
-- TOC entry 10690 (class 1259 OID 6020106)
-- Name: items_itemshopifyrecord_shopify_product_id_fee4bf53_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemshopifyrecord_shopify_product_id_fee4bf53_like ON public.items_itemshopifyrecord USING btree (shopify_product_id varchar_pattern_ops);


--
-- TOC entry 10693 (class 1259 OID 6020109)
-- Name: items_itemshopifyrecord_shopify_product_variant__a2ec2fa4_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemshopifyrecord_shopify_product_variant__a2ec2fa4_like ON public.items_itemshopifyrecord USING btree (shopify_product_variant_id varchar_pattern_ops);


--
-- TOC entry 9846 (class 1259 OID 198685)
-- Name: items_itemtype_style_color_id_2502d662; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_itemtype_style_color_id_2502d662 ON public.items_itemtype USING btree (style_color_id);


--
-- TOC entry 10765 (class 1259 OID 6001394)
-- Name: items_missingattachment_qc_feedback_id_85d45729; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_missingattachment_qc_feedback_id_85d45729 ON public.items_missingattachment USING btree (qc_feedback_id);


--
-- TOC entry 10762 (class 1259 OID 6001388)
-- Name: items_odor_qc_feedback_id_e31f6100; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_odor_qc_feedback_id_e31f6100 ON public.items_odor USING btree (qc_feedback_id);


--
-- TOC entry 10462 (class 1259 OID 1708532)
-- Name: items_prebuystylecolor_added_by_id_f55bd0af; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolor_added_by_id_f55bd0af ON public.items_prebuystylecolor USING btree (added_by_id);


--
-- TOC entry 10463 (class 1259 OID 1381544)
-- Name: items_prebuystylecolor_brand_id_ea22d1e5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolor_brand_id_ea22d1e5 ON public.items_prebuystylecolor USING btree (brand_id);


--
-- TOC entry 10464 (class 1259 OID 1381542)
-- Name: items_prebuystylecolor_name_a7be0083; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolor_name_a7be0083 ON public.items_prebuystylecolor USING btree (name);


--
-- TOC entry 10465 (class 1259 OID 1381543)
-- Name: items_prebuystylecolor_name_a7be0083_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolor_name_a7be0083_like ON public.items_prebuystylecolor USING btree (name varchar_pattern_ops);


--
-- TOC entry 10468 (class 1259 OID 1381545)
-- Name: items_prebuystylecolor_purchased_style_color_id_6efe3b1b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolor_purchased_style_color_id_6efe3b1b ON public.items_prebuystylecolor USING btree (purchased_style_color_id);


--
-- TOC entry 10469 (class 1259 OID 2448502)
-- Name: items_prebuystylecolor_vendor_id_1750d763; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolor_vendor_id_1750d763 ON public.items_prebuystylecolor USING btree (vendor_id);


--
-- TOC entry 10478 (class 1259 OID 1381577)
-- Name: items_prebuystylecolorimage_prebuy_style_color_id_bc62fbbf; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolorimage_prebuy_style_color_id_bc62fbbf ON public.items_prebuystylecolorimage USING btree (prebuy_style_color_id);


--
-- TOC entry 10685 (class 1259 OID 5748189)
-- Name: items_prebuystylecolorpdf_prebuy_style_color_id_ffc6f1e7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolorpdf_prebuy_style_color_id_ffc6f1e7 ON public.items_prebuystylecolorpdf USING btree (prebuy_style_color_id);


--
-- TOC entry 10470 (class 1259 OID 1381570)
-- Name: items_prebuystylecolorrating_client_id_3fdc71a6; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolorrating_client_id_3fdc71a6 ON public.items_prebuystylecolorrating USING btree (client_id);


--
-- TOC entry 10473 (class 1259 OID 1381571)
-- Name: items_prebuystylecolorrating_prebuy_style_color_id_ab78b921; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_prebuystylecolorrating_prebuy_style_color_id_ab78b921 ON public.items_prebuystylecolorrating USING btree (prebuy_style_color_id);


--
-- TOC entry 10754 (class 1259 OID 6001376)
-- Name: items_qcfeedback_item_id_dd43b249; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_qcfeedback_item_id_dd43b249 ON public.items_qcfeedback USING btree (item_id);


--
-- TOC entry 10530 (class 1259 OID 5749058)
-- Name: items_rack_row_id_77ac726b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_rack_row_id_77ac726b ON public.items_rack USING btree (row_id);


--
-- TOC entry 10533 (class 1259 OID 5744957)
-- Name: items_racklocation_epc_e518765d_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_racklocation_epc_e518765d_like ON public.items_racklocation USING btree (epc varchar_pattern_ops);


--
-- TOC entry 10538 (class 1259 OID 2448670)
-- Name: items_racklocation_rack_id_ee70c2c5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_racklocation_rack_id_ee70c2c5 ON public.items_racklocation USING btree (rack_id);


--
-- TOC entry 10696 (class 1259 OID 5749057)
-- Name: items_row_name_1dcbf625_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_row_name_1dcbf625_like ON public.items_row USING btree (name varchar_pattern_ops);


--
-- TOC entry 10705 (class 1259 OID 5751098)
-- Name: items_sizeratingssummary_num_ratings_795a9d3a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_sizeratingssummary_num_ratings_795a9d3a ON public.items_sizeratingssummary USING btree (num_ratings);


--
-- TOC entry 10708 (class 1259 OID 5751099)
-- Name: items_sizeratingssummary_style_color_id_42fafbf5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_sizeratingssummary_style_color_id_42fafbf5 ON public.items_sizeratingssummary USING btree (style_color_id);


--
-- TOC entry 10759 (class 1259 OID 6001382)
-- Name: items_stain_qc_feedback_id_315a7547; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stain_qc_feedback_id_315a7547 ON public.items_stain USING btree (qc_feedback_id);


--
-- TOC entry 9848 (class 1259 OID 196388)
-- Name: items_style_brand_id_6052e8db; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_style_brand_id_6052e8db ON public.items_style USING btree (brand_id);


--
-- TOC entry 9849 (class 1259 OID 196389)
-- Name: items_style_category_51b83f27; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_style_category_51b83f27 ON public.items_style USING btree (category);


--
-- TOC entry 9850 (class 1259 OID 196390)
-- Name: items_style_category_51b83f27_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_style_category_51b83f27_like ON public.items_style USING btree (category varchar_pattern_ops);


--
-- TOC entry 9851 (class 1259 OID 196391)
-- Name: items_style_name_f4e6c683; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_style_name_f4e6c683 ON public.items_style USING btree (name);


--
-- TOC entry 9852 (class 1259 OID 196392)
-- Name: items_style_name_f4e6c683_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_style_name_f4e6c683_like ON public.items_style USING btree (name varchar_pattern_ops);


--
-- TOC entry 9855 (class 1259 OID 196395)
-- Name: items_style_subcategory_a2e4d76b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_style_subcategory_a2e4d76b ON public.items_style USING btree (subcategory);


--
-- TOC entry 9856 (class 1259 OID 196396)
-- Name: items_style_subcategory_a2e4d76b_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_style_subcategory_a2e4d76b_like ON public.items_style USING btree (subcategory varchar_pattern_ops);


--
-- TOC entry 9859 (class 1259 OID 196723)
-- Name: items_stylecolor_style_id_849f44ac; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolor_style_id_849f44ac ON public.items_stylecolor USING btree (style_id);


--
-- TOC entry 10125 (class 1259 OID 197932)
-- Name: items_stylecolorcollection_created_by_id_fec86ed0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorcollection_created_by_id_fec86ed0 ON public.items_stylecolorcollection USING btree (created_by_id);


--
-- TOC entry 10128 (class 1259 OID 197935)
-- Name: items_stylecolorcollection_style_color_section_id_d96431a1; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorcollection_style_color_section_id_d96431a1 ON public.items_stylecolorcollection USING btree (style_color_section_id);


--
-- TOC entry 10133 (class 1259 OID 198107)
-- Name: items_stylecolorcollection_style_colors_stylecolor_id_93a6cb96; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorcollection_style_colors_stylecolor_id_93a6cb96 ON public.items_stylecolorcollection_style_colors USING btree (stylecolor_id);


--
-- TOC entry 10435 (class 1259 OID 1151656)
-- Name: items_stylecolorcollection_stylecolor_id_a9461482; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorcollection_stylecolor_id_a9461482 ON public.items_stylecolorcollection_excluded_style_colors USING btree (stylecolor_id);


--
-- TOC entry 10814 (class 1259 OID 6011643)
-- Name: items_stylecolorcollection_stylecolor_id_f245dbe7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorcollection_stylecolor_id_f245dbe7 ON public.items_stylecolorcollection_highlighted_style_colors USING btree (stylecolor_id);


--
-- TOC entry 10134 (class 1259 OID 198108)
-- Name: items_stylecolorcollection_stylecolorcollection_id_7791a183; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorcollection_stylecolorcollection_id_7791a183 ON public.items_stylecolorcollection_style_colors USING btree (stylecolorcollection_id);


--
-- TOC entry 10436 (class 1259 OID 1151655)
-- Name: items_stylecolorcollection_stylecolorcollection_id_7f0f20c8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorcollection_stylecolorcollection_id_7f0f20c8 ON public.items_stylecolorcollection_excluded_style_colors USING btree (stylecolorcollection_id);


--
-- TOC entry 10815 (class 1259 OID 6011642)
-- Name: items_stylecolorcollection_stylecolorcollection_id_98457d52; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorcollection_stylecolorcollection_id_98457d52 ON public.items_stylecolorcollection_highlighted_style_colors USING btree (stylecolorcollection_id);


--
-- TOC entry 9875 (class 1259 OID 196411)
-- Name: items_stylecolorimage_style_color_id_a9c86a6d; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorimage_style_color_id_a9c86a6d ON public.items_stylecolorimage USING btree (style_color_id);


--
-- TOC entry 9876 (class 1259 OID 184997)
-- Name: items_stylecolorlike_client_id_eb0ed76f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorlike_client_id_eb0ed76f ON public.items_stylecolorlike USING btree (client_id);


--
-- TOC entry 9877 (class 1259 OID 4816810)
-- Name: items_stylecolorlike_client_id_style_color_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorlike_client_id_style_color_id_idx ON public.items_stylecolorlike USING btree (client_id, style_color_id);


--
-- TOC entry 9878 (class 1259 OID 370519)
-- Name: items_stylecolorlike_liked_created_source_ae02d414_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorlike_liked_created_source_ae02d414_idx ON public.items_stylecolorlike USING btree (liked, created, source);


--
-- TOC entry 9881 (class 1259 OID 1685445)
-- Name: items_stylecolorlike_source_id_49d2350c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorlike_source_id_49d2350c ON public.items_stylecolorlike USING btree (source_id);


--
-- TOC entry 9882 (class 1259 OID 185000)
-- Name: items_stylecolorlike_style_color_id_4d45adb0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorlike_style_color_id_4d45adb0 ON public.items_stylecolorlike USING btree (style_color_id);


--
-- TOC entry 10135 (class 1259 OID 197727)
-- Name: items_stylecolorsection_created_by_id_b469764e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorsection_created_by_id_b469764e ON public.items_stylecolorsection USING btree (created_by_id);


--
-- TOC entry 10136 (class 1259 OID 3605393)
-- Name: items_stylecolorsection_member_collection_id_e23daadd; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorsection_member_collection_id_e23daadd ON public.items_stylecolorsection USING btree (member_collection_id);


--
-- TOC entry 10137 (class 1259 OID 6018010)
-- Name: items_stylecolorsection_name_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorsection_name_trgm_idx ON public.items_stylecolorsection USING gin (name public.gin_trgm_ops);


--
-- TOC entry 10140 (class 1259 OID 6018011)
-- Name: items_stylecolorsection_upper_name_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylecolorsection_upper_name_trgm_idx ON public.items_stylecolorsection USING gin (upper((name)::text) public.gin_trgm_ops);


--
-- TOC entry 10552 (class 1259 OID 4594624)
-- Name: items_stylematerial_name_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylematerial_name_idx ON public.items_stylematerial USING btree (name);


--
-- TOC entry 10555 (class 1259 OID 4588221)
-- Name: items_stylematerial_style_id_9b6e2535; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylematerial_style_id_9b6e2535 ON public.items_stylematerial USING btree (style_id);


--
-- TOC entry 10897 (class 1259 OID 6017180)
-- Name: items_stylereviewfeedbacko_itemfeedback_id_745068e5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewfeedbacko_itemfeedback_id_745068e5 ON public.items_stylereviewfeedbackoccasion_feedbacks USING btree (itemfeedback_id);


--
-- TOC entry 10891 (class 1259 OID 6017166)
-- Name: items_stylereviewfeedbacko_style_review_summary_id_4501aa60; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewfeedbacko_style_review_summary_id_4501aa60 ON public.items_stylereviewfeedbackoccasion USING btree (style_review_summary_id);


--
-- TOC entry 10898 (class 1259 OID 6017179)
-- Name: items_stylereviewfeedbacko_stylereviewfeedbackoccasio_e4eed001; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewfeedbacko_stylereviewfeedbackoccasio_e4eed001 ON public.items_stylereviewfeedbackoccasion_feedbacks USING btree (stylereviewfeedbackoccasion_id);


--
-- TOC entry 10892 (class 1259 OID 6017165)
-- Name: items_stylereviewfeedbackoccasion_occasion_id_9f154fce; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewfeedbackoccasion_occasion_id_9f154fce ON public.items_stylereviewfeedbackoccasion USING btree (occasion_id);


--
-- TOC entry 10882 (class 1259 OID 6017140)
-- Name: items_stylereviewssummarya_style_review_summary_id_5d50990a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewssummarya_style_review_summary_id_5d50990a ON public.items_stylereviewssummaryattributes USING btree (style_review_summary_id);


--
-- TOC entry 10887 (class 1259 OID 6017154)
-- Name: items_stylereviewssummarya_stylereviewattribute_id_9ec8e20b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewssummarya_stylereviewattribute_id_9ec8e20b ON public.items_stylereviewssummaryattributes_attributes USING btree (stylereviewattribute_id);


--
-- TOC entry 10888 (class 1259 OID 6017153)
-- Name: items_stylereviewssummarya_stylereviewssummaryattribu_bac196b8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewssummarya_stylereviewssummaryattribu_bac196b8 ON public.items_stylereviewssummaryattributes_attributes USING btree (stylereviewssummaryattributes_id);


--
-- TOC entry 10878 (class 1259 OID 6017134)
-- Name: items_stylereviewsummaryqu_itemfeedback_id_719bd4b9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewsummaryqu_itemfeedback_id_719bd4b9 ON public.items_stylereviewsummaryqualityissue_feedbacks USING btree (itemfeedback_id);


--
-- TOC entry 10873 (class 1259 OID 6017120)
-- Name: items_stylereviewsummaryqu_style_review_summary_id_d1ef1492; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewsummaryqu_style_review_summary_id_d1ef1492 ON public.items_stylereviewsummaryqualityissue USING btree (style_review_summary_id);


--
-- TOC entry 10879 (class 1259 OID 6017133)
-- Name: items_stylereviewsummaryqu_stylereviewsummaryqualityi_213577cd; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylereviewsummaryqu_stylereviewsummaryqualityi_213577cd ON public.items_stylereviewsummaryqualityissue_feedbacks USING btree (stylereviewsummaryqualityissue_id);


--
-- TOC entry 10908 (class 1259 OID 6021256)
-- Name: items_stylingchatbothistor_stylecolor_id_68838611; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylingchatbothistor_stylecolor_id_68838611 ON public.items_stylingchatbothistory_llm_recommendations USING btree (stylecolor_id);


--
-- TOC entry 10909 (class 1259 OID 6021255)
-- Name: items_stylingchatbothistor_stylingchatbothistory_id_0d031a07; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylingchatbothistor_stylingchatbothistory_id_0d031a07 ON public.items_stylingchatbothistory_llm_recommendations USING btree (stylingchatbothistory_id);


--
-- TOC entry 10903 (class 1259 OID 6021242)
-- Name: items_stylingchatbothistory_client_id_92f87e49; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX items_stylingchatbothistory_client_id_92f87e49 ON public.items_stylingchatbothistory USING btree (client_id);


--
-- TOC entry 10452 (class 1259 OID 1234744)
-- Name: ix_task_events_task_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_task_events_task_id ON public.task_events USING btree (task_id);


--
-- TOC entry 10453 (class 1259 OID 1234745)
-- Name: ix_task_events_ts; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_task_events_ts ON public.task_events USING btree (ts);


--
-- TOC entry 10446 (class 1259 OID 1234717)
-- Name: ix_tasks_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_tasks_name ON public.tasks USING btree (name);


--
-- TOC entry 10447 (class 1259 OID 1234716)
-- Name: ix_tasks_task_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_tasks_task_id ON public.tasks USING btree (task_id);


--
-- TOC entry 10668 (class 1259 OID 5746296)
-- Name: knox_authtoken_digest_188c7e77_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX knox_authtoken_digest_188c7e77_like ON public.knox_authtoken USING btree (digest varchar_pattern_ops);


--
-- TOC entry 10671 (class 1259 OID 5746297)
-- Name: knox_authtoken_token_key_8f4f7d47; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX knox_authtoken_token_key_8f4f7d47 ON public.knox_authtoken USING btree (token_key);


--
-- TOC entry 10672 (class 1259 OID 5746298)
-- Name: knox_authtoken_token_key_8f4f7d47_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX knox_authtoken_token_key_8f4f7d47_like ON public.knox_authtoken USING btree (token_key varchar_pattern_ops);


--
-- TOC entry 10673 (class 1259 OID 5746293)
-- Name: knox_authtoken_user_id_e5a5d899; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX knox_authtoken_user_id_e5a5d899 ON public.knox_authtoken USING btree (user_id);


--
-- TOC entry 10141 (class 1259 OID 196307)
-- Name: locations_location_8b2711f3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX locations_location_8b2711f3 ON public.locations_location USING btree (related_client_id);


--
-- TOC entry 10142 (class 1259 OID 196308)
-- Name: locations_location_key_f8cacfd5_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX locations_location_key_f8cacfd5_like ON public.locations_location USING btree (key varchar_pattern_ops);


--
-- TOC entry 10147 (class 1259 OID 197882)
-- Name: locations_pickuplocation_key_3ed58ee3_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX locations_pickuplocation_key_3ed58ee3_like ON public.locations_pickuplocation USING btree (key varchar_pattern_ops);


--
-- TOC entry 10544 (class 1259 OID 2569221)
-- Name: locations_pickuplocationki_pickup_location_kiosk_id_688d2550; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX locations_pickuplocationki_pickup_location_kiosk_id_688d2550 ON public.locations_pickuplocationkioskcheckin USING btree (pickup_location_kiosk_id);


--
-- TOC entry 10541 (class 1259 OID 2569209)
-- Name: locations_pickuplocationkiosk_pickup_location_id_6fbd5439; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX locations_pickuplocationkiosk_pickup_location_id_6fbd5439 ON public.locations_pickuplocationkiosk USING btree (pickup_location_id);


--
-- TOC entry 10545 (class 1259 OID 2569220)
-- Name: locations_pickuplocationkioskcheckin_client_id_8a00a5b2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX locations_pickuplocationkioskcheckin_client_id_8a00a5b2 ON public.locations_pickuplocationkioskcheckin USING btree (client_id);


--
-- TOC entry 10592 (class 1259 OID 5406975)
-- Name: locations_pickuplocationtiming_pickup_location_id_a3e3bfce; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX locations_pickuplocationtiming_pickup_location_id_a3e3bfce ON public.locations_pickuplocationtiming USING btree (pickup_location_id);


--
-- TOC entry 10682 (class 1259 OID 5746862)
-- Name: ops_opsevent_user_id_c541d175; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ops_opsevent_user_id_c541d175 ON public.ops_opsevent USING btree (user_id);


--
-- TOC entry 10152 (class 1259 OID 196298)
-- Name: opz_stylisttask_client_id_020b820a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX opz_stylisttask_client_id_020b820a ON public.opz_stylisttask USING btree (client_id);


--
-- TOC entry 10155 (class 1259 OID 196301)
-- Name: opz_stylisttask_stylist_id_befe9603; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX opz_stylisttask_stylist_id_befe9603 ON public.opz_stylisttask USING btree (stylist_id);


--
-- TOC entry 10156 (class 1259 OID 196959)
-- Name: orders_order_2bfe9d72; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_order_2bfe9d72 ON public.orders_order USING btree (client_id);


--
-- TOC entry 10157 (class 1259 OID 196960)
-- Name: orders_order_9acb4454; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_order_9acb4454 ON public.orders_order USING btree (status);


--
-- TOC entry 10160 (class 1259 OID 196963)
-- Name: orders_order_status_445594e5_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_order_status_445594e5_like ON public.orders_order USING btree (status varchar_pattern_ops);


--
-- TOC entry 10161 (class 1259 OID 197086)
-- Name: orders_orderitem_69dfcb07; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_orderitem_69dfcb07 ON public.orders_orderitem USING btree (order_id);


--
-- TOC entry 10162 (class 1259 OID 197087)
-- Name: orders_orderitem_82bfda79; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_orderitem_82bfda79 ON public.orders_orderitem USING btree (item_id);


--
-- TOC entry 10163 (class 1259 OID 197088)
-- Name: orders_orderitem_9acb4454; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_orderitem_9acb4454 ON public.orders_orderitem USING btree (status);


--
-- TOC entry 10164 (class 1259 OID 944136)
-- Name: orders_orderitem_package_id_94dbf1a4; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_orderitem_package_id_94dbf1a4 ON public.orders_orderitem USING btree (package_id);


--
-- TOC entry 10167 (class 1259 OID 197091)
-- Name: orders_orderitem_status_550e19e2_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_orderitem_status_550e19e2_like ON public.orders_orderitem USING btree (status varchar_pattern_ops);


--
-- TOC entry 10854 (class 1259 OID 6014895)
-- Name: packages_fedexpickuprequest_client_id_77ef541a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_fedexpickuprequest_client_id_77ef541a ON public.packages_fedexpickuprequest USING btree (client_id);


--
-- TOC entry 10804 (class 1259 OID 6012472)
-- Name: packages_latereturncharge_client_id_894d6e46; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_latereturncharge_client_id_894d6e46 ON public.packages_latereturncharge USING btree (client_id);


--
-- TOC entry 10587 (class 1259 OID 5221540)
-- Name: packages_outboundshippingo_outbound_shipping_option_i_5af75123; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_outboundshippingo_outbound_shipping_option_i_5af75123 ON public.packages_outboundshippingoptionnoservicedate USING btree (outbound_shipping_option_id);


--
-- TOC entry 10511 (class 1259 OID 1887542)
-- Name: packages_outboundshippingoption_name_66cb1e64_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_outboundshippingoption_name_66cb1e64_like ON public.packages_outboundshippingoption USING btree (name varchar_pattern_ops);


--
-- TOC entry 10170 (class 1259 OID 195294)
-- Name: packages_package_2bfe9d72; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_2bfe9d72 ON public.packages_package USING btree (client_id);


--
-- TOC entry 10171 (class 1259 OID 6011612)
-- Name: packages_package_batch_id_48dfb765; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_batch_id_48dfb765 ON public.packages_package USING btree (batch_id);


--
-- TOC entry 10172 (class 1259 OID 6000473)
-- Name: packages_package_calculated_outbound_shippi_add3f728; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_calculated_outbound_shippi_add3f728 ON public.packages_package USING btree (calculated_outbound_shipping_choice_id);


--
-- TOC entry 10187 (class 1259 OID 195231)
-- Name: packages_package_items_82bfda79; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_items_82bfda79 ON public.packages_package_items USING btree (item_id);


--
-- TOC entry 10188 (class 1259 OID 195232)
-- Name: packages_package_items_9f1488d0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_items_9f1488d0 ON public.packages_package_items USING btree (package_id);


--
-- TOC entry 10189 (class 1259 OID 195235)
-- Name: packages_package_items_item_feedback_id_122093f7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_items_item_feedback_id_122093f7 ON public.packages_package_items USING btree (item_feedback_id);


--
-- TOC entry 10818 (class 1259 OID 6012493)
-- Name: packages_package_items_lat_latereturncharge_id_72dac72c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_items_lat_latereturncharge_id_72dac72c ON public.packages_package_items_late_return_charges USING btree (latereturncharge_id);


--
-- TOC entry 10819 (class 1259 OID 6012492)
-- Name: packages_package_items_lat_packageitem_id_8d88a9be; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_items_lat_packageitem_id_8d88a9be ON public.packages_package_items_late_return_charges USING btree (packageitem_id);


--
-- TOC entry 10190 (class 1259 OID 6010886)
-- Name: packages_package_items_late_return_charge_id_82684976; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_items_late_return_charge_id_82684976 ON public.packages_package_items USING btree (late_return_charge_id);


--
-- TOC entry 10195 (class 1259 OID 195237)
-- Name: packages_package_items_source_look_id_ca316941; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_items_source_look_id_ca316941 ON public.packages_package_items USING btree (source_look_id);


--
-- TOC entry 10196 (class 1259 OID 195236)
-- Name: packages_package_items_source_section_id_631b6d94; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_items_source_section_id_631b6d94 ON public.packages_package_items USING btree (source_section_id);


--
-- TOC entry 10197 (class 1259 OID 195238)
-- Name: packages_package_items_source_user_id_bf3dcd9f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_items_source_user_id_bf3dcd9f ON public.packages_package_items USING btree (source_user_id);


--
-- TOC entry 10173 (class 1259 OID 195295)
-- Name: packages_package_labeled_by_id_ac66c6f9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_labeled_by_id_ac66c6f9 ON public.packages_package USING btree (labeled_by_id);


--
-- TOC entry 10174 (class 1259 OID 1887543)
-- Name: packages_package_outbound_shipping_choice_id_46fe04a7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_outbound_shipping_choice_id_46fe04a7 ON public.packages_package USING btree (outbound_shipping_choice_id);


--
-- TOC entry 10175 (class 1259 OID 195303)
-- Name: packages_package_pickup_location_new_id_84396265; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_pickup_location_new_id_84396265 ON public.packages_package USING btree (pickup_location_override_id);


--
-- TOC entry 10178 (class 1259 OID 195304)
-- Name: packages_package_processed_pickup_location_id_36d44902; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_processed_pickup_location_id_36d44902 ON public.packages_package USING btree (processed_pickup_location_id);


--
-- TOC entry 10179 (class 1259 OID 195305)
-- Name: packages_package_processing_by_id_10556bbc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_processing_by_id_10556bbc ON public.packages_package USING btree (processing_by_id);


--
-- TOC entry 10180 (class 1259 OID 5736324)
-- Name: packages_package_reusable_bag_id_2922e9a2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_reusable_bag_id_2922e9a2 ON public.packages_package USING btree (reusable_bag_id);


--
-- TOC entry 10181 (class 1259 OID 195306)
-- Name: packages_package_shipped_by_id_a7bf7705; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_shipped_by_id_a7bf7705 ON public.packages_package USING btree (shipped_by_id);


--
-- TOC entry 10182 (class 1259 OID 195307)
-- Name: packages_package_shipped_to_location_id_29a99def; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_shipped_to_location_id_29a99def ON public.packages_package USING btree (shipped_to_location_id);


--
-- TOC entry 10183 (class 1259 OID 6005370)
-- Name: packages_package_stylist_id_7719d167; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_stylist_id_7719d167 ON public.packages_package USING btree (stylist_id);


--
-- TOC entry 10184 (class 1259 OID 6003715)
-- Name: packages_package_validated_by_id_0763e86e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_package_validated_by_id_0763e86e ON public.packages_package USING btree (validated_by_id);


--
-- TOC entry 10807 (class 1259 OID 6011611)
-- Name: packages_packagebatch_picker_id_10482f7d; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packagebatch_picker_id_10482f7d ON public.packages_packagebatch USING btree (picker_id);


--
-- TOC entry 10198 (class 1259 OID 197525)
-- Name: packages_packagegift_client_id_651affd2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packagegift_client_id_651affd2 ON public.packages_packagegift USING btree (client_id);


--
-- TOC entry 10199 (class 1259 OID 197526)
-- Name: packages_packagegift_package_id_d4fe958f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packagegift_package_id_d4fe958f ON public.packages_packagegift USING btree (package_id);


--
-- TOC entry 10563 (class 1259 OID 4826908)
-- Name: packages_packageitemreplac_replacement_package_item_i_cc49c86a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packageitemreplac_replacement_package_item_i_cc49c86a ON public.packages_packageitemreplacement USING btree (replacement_package_item_id);


--
-- TOC entry 10564 (class 1259 OID 4826904)
-- Name: packages_packageitemreplacement_bonus_item_id_e953762c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packageitemreplacement_bonus_item_id_e953762c ON public.packages_packageitemreplacement USING btree (bonus_item_id);


--
-- TOC entry 10565 (class 1259 OID 4826905)
-- Name: packages_packageitemreplacement_client_id_3e3f02fd; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packageitemreplacement_client_id_3e3f02fd ON public.packages_packageitemreplacement USING btree (client_id);


--
-- TOC entry 10566 (class 1259 OID 4826906)
-- Name: packages_packageitemreplacement_created_by_id_d48e8b68; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packageitemreplacement_created_by_id_d48e8b68 ON public.packages_packageitemreplacement USING btree (created_by_id);


--
-- TOC entry 10569 (class 1259 OID 4826907)
-- Name: packages_packageitemreplacement_replaced_item_id_961a1541; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packageitemreplacement_replaced_item_id_961a1541 ON public.packages_packageitemreplacement USING btree (replaced_item_id);


--
-- TOC entry 10657 (class 1259 OID 5741308)
-- Name: packages_packageitemsurvey_primary_choice_id_996f6286; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packageitemsurvey_primary_choice_id_996f6286 ON public.packages_packageitemsurveysecondarychoice USING btree (primary_choice_id);


--
-- TOC entry 10664 (class 1259 OID 5741324)
-- Name: packages_packageitemsurvey_primary_choice_id_9aa3954e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packageitemsurvey_primary_choice_id_9aa3954e ON public.packages_packageitemsurvey USING btree (primary_choice_id);


--
-- TOC entry 10665 (class 1259 OID 5741325)
-- Name: packages_packageitemsurvey_secondary_choice_id_09b21cf2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packageitemsurvey_secondary_choice_id_09b21cf2 ON public.packages_packageitemsurvey USING btree (secondary_choice_id);


--
-- TOC entry 10720 (class 1259 OID 5752730)
-- Name: packages_packinglistrequest_user_id_b17e0367; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_packinglistrequest_user_id_b17e0367 ON public.packages_packinglistrequest USING btree (user_id);


--
-- TOC entry 10202 (class 1259 OID 196046)
-- Name: packages_returnpackage_client_id_f811b003; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_returnpackage_client_id_f811b003 ON public.packages_returnpackage USING btree (client_id);


--
-- TOC entry 10205 (class 1259 OID 196049)
-- Name: packages_returnpackage_received_by_id_dad23740; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_returnpackage_received_by_id_dad23740 ON public.packages_returnpackage USING btree (received_by_id);


--
-- TOC entry 10206 (class 1259 OID 457760)
-- Name: packages_returnpackage_tracking_number_848c832a_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_returnpackage_tracking_number_848c832a_like ON public.packages_returnpackage USING btree (tracking_number varchar_pattern_ops);


--
-- TOC entry 10211 (class 1259 OID 196814)
-- Name: packages_returnpackageitem_return_package_id_0e3914e3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_returnpackageitem_return_package_id_0e3914e3 ON public.packages_returnpackageitem USING btree (return_package_id);


--
-- TOC entry 10212 (class 1259 OID 196815)
-- Name: packages_returnpackageitem_return_package_item_id_a1db57de; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_returnpackageitem_return_package_item_id_a1db57de ON public.packages_returnpackageitem USING btree (return_package_item_id);


--
-- TOC entry 10646 (class 1259 OID 5736311)
-- Name: packages_reusablebag_barcode_id_ffbe27b8_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_reusablebag_barcode_id_ffbe27b8_like ON public.packages_reusablebag USING btree (barcode_id varchar_pattern_ops);


--
-- TOC entry 10651 (class 1259 OID 5736322)
-- Name: packages_reusablebagevent_created_by_id_172f3713; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_reusablebagevent_created_by_id_172f3713 ON public.packages_reusablebagevent USING btree (created_by_id);


--
-- TOC entry 10654 (class 1259 OID 5736323)
-- Name: packages_reusablebagevent_reusable_bag_id_a05c2b19; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_reusablebagevent_reusable_bag_id_a05c2b19 ON public.packages_reusablebagevent USING btree (reusable_bag_id);


--
-- TOC entry 10215 (class 1259 OID 196384)
-- Name: packages_shippingdefaults_zipcode_82a89c27_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX packages_shippingdefaults_zipcode_82a89c27_like ON public.packages_shippingdefaults USING btree (zipcode varchar_pattern_ops);


--
-- TOC entry 10216 (class 1259 OID 197048)
-- Name: plans_bonusitem_awarded_by_id_30dd05e9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_bonusitem_awarded_by_id_30dd05e9 ON public.plans_bonusitem USING btree (awarded_by_id);


--
-- TOC entry 10217 (class 1259 OID 197049)
-- Name: plans_bonusitem_client_id_17244622; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_bonusitem_client_id_17244622 ON public.plans_bonusitem USING btree (client_id);


--
-- TOC entry 10218 (class 1259 OID 197050)
-- Name: plans_bonusitem_consumed_by_package_id_4ef3fd3a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_bonusitem_consumed_by_package_id_4ef3fd3a ON public.plans_bonusitem USING btree (consumed_by_package_id);


--
-- TOC entry 10626 (class 1259 OID 5732870)
-- Name: plans_cancelooccharge_client_id_57a2ac2b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_cancelooccharge_client_id_57a2ac2b ON public.plans_cancelooccharge USING btree (client_id);


--
-- TOC entry 10627 (class 1259 OID 5732871)
-- Name: plans_cancelooccharge_package_item_id_1b8b8136; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_cancelooccharge_package_item_id_1b8b8136 ON public.plans_cancelooccharge USING btree (package_item_id);


--
-- TOC entry 10630 (class 1259 OID 5732872)
-- Name: plans_cancelooccharge_subscription_id_7c1214c7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_cancelooccharge_subscription_id_7c1214c7 ON public.plans_cancelooccharge USING btree (subscription_id);


--
-- TOC entry 10427 (class 1259 OID 5735131)
-- Name: plans_cancelreason_reason_choice_id_e30a9f8c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_cancelreason_reason_choice_id_e30a9f8c ON public.plans_cancelreason USING btree (reason_choice_secondary_id);


--
-- TOC entry 10428 (class 1259 OID 5735955)
-- Name: plans_cancelreason_reason_choice_primary_id_31f4ab9b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_cancelreason_reason_choice_primary_id_31f4ab9b ON public.plans_cancelreason USING btree (reason_choice_primary_id);


--
-- TOC entry 10645 (class 1259 OID 5735130)
-- Name: plans_cancelreasonsecondary_primary_reason_id_59e03ad8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_cancelreasonsecondary_primary_reason_id_59e03ad8 ON public.plans_cancelreasonsecondary USING btree (primary_reason_id);


--
-- TOC entry 10521 (class 1259 OID 3113584)
-- Name: plans_creditbalanceadjustmentevent_client_id_c8f9e2f7; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_creditbalanceadjustmentevent_client_id_c8f9e2f7 ON public.plans_creditbalanceadjustmentevent USING btree (client_id);


--
-- TOC entry 10522 (class 1259 OID 2394336)
-- Name: plans_creditbalanceadjustmentevent_created_by_id_8ed58c82; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_creditbalanceadjustmentevent_created_by_id_8ed58c82 ON public.plans_creditbalanceadjustmentevent USING btree (created_by_id);


--
-- TOC entry 10525 (class 1259 OID 2394337)
-- Name: plans_creditbalanceadjustmentevent_subscription_id_988c82f9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_creditbalanceadjustmentevent_subscription_id_988c82f9 ON public.plans_creditbalanceadjustmentevent USING btree (subscription_id);


--
-- TOC entry 10221 (class 1259 OID 195902)
-- Name: plans_payment_ef42673f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_payment_ef42673f ON public.plans_payment USING btree (subscription_id);


--
-- TOC entry 10222 (class 1259 OID 195903)
-- Name: plans_payment_ff11a6a0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_payment_ff11a6a0 ON public.plans_payment USING btree (stripe_invoice_id);


--
-- TOC entry 10225 (class 1259 OID 5736411)
-- Name: plans_payment_promotion_id_ef76aeae; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_payment_promotion_id_ef76aeae ON public.plans_payment USING btree (promotion_id);


--
-- TOC entry 10226 (class 1259 OID 195906)
-- Name: plans_payment_stripe_invoice_id_6f15836c_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_payment_stripe_invoice_id_6f15836c_like ON public.plans_payment USING btree (stripe_invoice_id varchar_pattern_ops);


--
-- TOC entry 10229 (class 1259 OID 6014896)
-- Name: plans_plan_default_promo_id_befd17a0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plan_default_promo_id_befd17a0 ON public.plans_plan USING btree (default_promo_id);


--
-- TOC entry 10230 (class 1259 OID 422342)
-- Name: plans_plan_default_rejoin_promo_id_ef1569e0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plan_default_rejoin_promo_id_ef1569e0 ON public.plans_plan USING btree (default_rejoin_promo_id);


--
-- TOC entry 10231 (class 1259 OID 197758)
-- Name: plans_plan_name_7f9e0f56_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plan_name_7f9e0f56_like ON public.plans_plan USING btree (name varchar_pattern_ops);


--
-- TOC entry 10236 (class 1259 OID 5751527)
-- Name: plans_plan_stripe_product_id_eae616c9_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plan_stripe_product_id_eae616c9_like ON public.plans_plan USING btree (stripe_product_id varchar_pattern_ops);


--
-- TOC entry 10239 (class 1259 OID 6013040)
-- Name: plans_plan_tier_id_75867d42; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plan_tier_id_75867d42 ON public.plans_plan USING btree (tier_id);


--
-- TOC entry 10711 (class 1259 OID 6001596)
-- Name: plans_planprice_base_monthly_plan_price_id_0ca4f84c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_planprice_base_monthly_plan_price_id_0ca4f84c ON public.plans_planprice USING btree (base_monthly_plan_price_id);


--
-- TOC entry 10714 (class 1259 OID 5751534)
-- Name: plans_planprice_plan_id_d54837a1; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_planprice_plan_id_d54837a1 ON public.plans_planprice USING btree (plan_id);


--
-- TOC entry 10715 (class 1259 OID 5751533)
-- Name: plans_planprice_stripe_price_id_fcd53cff_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_planprice_stripe_price_id_fcd53cff_like ON public.plans_planprice USING btree (stripe_price_id varchar_pattern_ops);


--
-- TOC entry 10847 (class 1259 OID 6014353)
-- Name: plans_planpriceupdate_from_price_id_50930a04; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_planpriceupdate_from_price_id_50930a04 ON public.plans_planpriceupdate USING btree (from_price_id);


--
-- TOC entry 10850 (class 1259 OID 6014354)
-- Name: plans_planpriceupdate_to_price_id_2b8c3723; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_planpriceupdate_to_price_id_2b8c3723 ON public.plans_planpriceupdate USING btree (to_price_id);


--
-- TOC entry 10240 (class 1259 OID 197364)
-- Name: plans_planshipment_awarded_by_id_05157cb3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_planshipment_awarded_by_id_05157cb3 ON public.plans_planshipment USING btree (awarded_by_id);


--
-- TOC entry 10241 (class 1259 OID 197365)
-- Name: plans_planshipment_client_id_c9a1f91c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_planshipment_client_id_c9a1f91c ON public.plans_planshipment USING btree (client_id);


--
-- TOC entry 10246 (class 1259 OID 197368)
-- Name: plans_planshipment_subscription_id_5a2db647; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_planshipment_subscription_id_5a2db647 ON public.plans_planshipment USING btree (subscription_id);


--
-- TOC entry 10838 (class 1259 OID 6013039)
-- Name: plans_plantierpermission_tiers_plantier_id_22f42320; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plantierpermission_tiers_plantier_id_22f42320 ON public.plans_plantierpermission_tiers USING btree (plantier_id);


--
-- TOC entry 10839 (class 1259 OID 6013038)
-- Name: plans_plantierpermission_tiers_plantierpermission_id_451c0975; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plantierpermission_tiers_plantierpermission_id_451c0975 ON public.plans_plantierpermission_tiers USING btree (plantierpermission_id);


--
-- TOC entry 10830 (class 1259 OID 6013024)
-- Name: plans_plantiersale_sale_id_a80595b2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plantiersale_sale_id_a80595b2 ON public.plans_plantiersale USING btree (sale_id);


--
-- TOC entry 10831 (class 1259 OID 6013025)
-- Name: plans_plantiersale_tier_id_98f07cc4; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plantiersale_tier_id_98f07cc4 ON public.plans_plantiersale USING btree (tier_id);


--
-- TOC entry 10824 (class 1259 OID 6013012)
-- Name: plans_plantiershippingopti_outbound_shipping_option_i_b45b2fb6; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plantiershippingopti_outbound_shipping_option_i_b45b2fb6 ON public.plans_plantiershippingoption USING btree (outbound_shipping_option_id);


--
-- TOC entry 10827 (class 1259 OID 6013013)
-- Name: plans_plantiershippingoption_tier_id_9831b6ff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_plantiershippingoption_tier_id_9831b6ff ON public.plans_plantiershippingoption USING btree (tier_id);


--
-- TOC entry 10247 (class 1259 OID 197018)
-- Name: plans_stripeorder_client_id_09f9fd40; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_stripeorder_client_id_09f9fd40 ON public.plans_stripeorder USING btree (client_id);


--
-- TOC entry 10250 (class 1259 OID 197021)
-- Name: plans_stripeorder_stripe_order_id_0c9ed14a_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_stripeorder_stripe_order_id_0c9ed14a_like ON public.plans_stripeorder USING btree (stripe_order_id text_pattern_ops);


--
-- TOC entry 10253 (class 1259 OID 197029)
-- Name: plans_stripeorder_subscription_id_13fe9ef6; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_stripeorder_subscription_id_13fe9ef6 ON public.plans_stripeorder USING btree (subscription_id);


--
-- TOC entry 10254 (class 1259 OID 196912)
-- Name: plans_stripeorderitem_order_id_989e8ae9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_stripeorderitem_order_id_989e8ae9 ON public.plans_stripeorderitem USING btree (order_id);


--
-- TOC entry 10255 (class 1259 OID 196913)
-- Name: plans_stripeorderitem_order_id_989e8ae9_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_stripeorderitem_order_id_989e8ae9_like ON public.plans_stripeorderitem USING btree (order_id text_pattern_ops);


--
-- TOC entry 10258 (class 1259 OID 195346)
-- Name: plans_stripewebhookevent_client_id_e849bd46; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_stripewebhookevent_client_id_e849bd46 ON public.plans_stripewebhookevent USING btree (client_id);


--
-- TOC entry 10261 (class 1259 OID 1179799)
-- Name: plans_stripewebhookevent_stripe_event_id_6e0c5c77_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_stripewebhookevent_stripe_event_id_6e0c5c77_like ON public.plans_stripewebhookevent USING btree (stripe_event_id text_pattern_ops);


--
-- TOC entry 10264 (class 1259 OID 196342)
-- Name: plans_subscription_2bfe9d72; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_subscription_2bfe9d72 ON public.plans_subscription USING btree (client_id);


--
-- TOC entry 10265 (class 1259 OID 196344)
-- Name: plans_subscription_b3c06c3b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_subscription_b3c06c3b ON public.plans_subscription USING btree (promotion_id);


--
-- TOC entry 10266 (class 1259 OID 196345)
-- Name: plans_subscription_e5867973; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_subscription_e5867973 ON public.plans_subscription USING btree (successor_id);


--
-- TOC entry 10269 (class 1259 OID 5751535)
-- Name: plans_subscription_plan_price_id_2ff30245; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_subscription_plan_price_id_2ff30245 ON public.plans_subscription USING btree (plan_price_id);


--
-- TOC entry 10270 (class 1259 OID 196353)
-- Name: plans_subscription_stripe_subscription_id_7cc929a3_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_subscription_stripe_subscription_id_7cc929a3_like ON public.plans_subscription USING btree (stripe_subscription_id varchar_pattern_ops);


--
-- TOC entry 10273 (class 1259 OID 196676)
-- Name: plans_subscriptionstatusevent_created_by_id_67868dbf; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_subscriptionstatusevent_created_by_id_67868dbf ON public.plans_subscriptionstatusevent USING btree (created_by_id);


--
-- TOC entry 10276 (class 1259 OID 2394320)
-- Name: plans_subscriptionstatusevent_plan_id_5fcd0e98; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_subscriptionstatusevent_plan_id_5fcd0e98 ON public.plans_subscriptionstatusevent USING btree (plan_id);


--
-- TOC entry 10277 (class 1259 OID 196679)
-- Name: plans_subscriptionstatusevent_subscription_id_a3b9ec3f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plans_subscriptionstatusevent_subscription_id_a3b9ec3f ON public.plans_subscriptionstatusevent USING btree (subscription_id);


--
-- TOC entry 10791 (class 1259 OID 6007830)
-- Name: promotions_genericcontentblock_section_id_bcabc88f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_genericcontentblock_section_id_bcabc88f ON public.promotions_genericcontentblock USING btree (section_id);


--
-- TOC entry 10797 (class 1259 OID 6007829)
-- Name: promotions_genericcontentblockimage_block_id_1c54758e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_genericcontentblockimage_block_id_1c54758e ON public.promotions_genericcontentblockimage USING btree (block_id);


--
-- TOC entry 10792 (class 1259 OID 6012515)
-- Name: promotions_genericcontentsection_name_760cefd6_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_genericcontentsection_name_760cefd6_like ON public.promotions_genericcontentsection USING btree (name varchar_pattern_ops);


--
-- TOC entry 10769 (class 1259 OID 6003642)
-- Name: promotions_giftcard_activated_by_id_399ba952; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_giftcard_activated_by_id_399ba952 ON public.promotions_giftcard USING btree (activated_by_id);


--
-- TOC entry 10770 (class 1259 OID 6011243)
-- Name: promotions_giftcard_awarded_by_id_95905e6b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_giftcard_awarded_by_id_95905e6b ON public.promotions_giftcard USING btree (awarded_by_id);


--
-- TOC entry 10771 (class 1259 OID 6003657)
-- Name: promotions_giftcard_buyer_id_e973f39a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_giftcard_buyer_id_e973f39a ON public.promotions_giftcard USING btree (buyer_id);


--
-- TOC entry 10772 (class 1259 OID 6003641)
-- Name: promotions_giftcard_code_e886481f_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_giftcard_code_e886481f_like ON public.promotions_giftcard USING btree (code varchar_pattern_ops);


--
-- TOC entry 10780 (class 1259 OID 6003656)
-- Name: promotions_giftcardbuyer_client_id_481e166c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_giftcardbuyer_client_id_481e166c ON public.promotions_giftcardbuyer USING btree (client_id);


--
-- TOC entry 10781 (class 1259 OID 6003655)
-- Name: promotions_giftcardbuyer_email_1fb20376_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_giftcardbuyer_email_1fb20376_like ON public.promotions_giftcardbuyer USING btree (email varchar_pattern_ops);


--
-- TOC entry 10786 (class 1259 OID 6003654)
-- Name: promotions_giftcardbuyer_stripe_customer_id_0d51d4de_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_giftcardbuyer_stripe_customer_id_0d51d4de_like ON public.promotions_giftcardbuyer USING btree (stripe_customer_id varchar_pattern_ops);


--
-- TOC entry 10777 (class 1259 OID 6003648)
-- Name: promotions_giftcardtransaction_gift_card_id_5141adbc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_giftcardtransaction_gift_card_id_5141adbc ON public.promotions_giftcardtransaction USING btree (gift_card_id);


--
-- TOC entry 10278 (class 1259 OID 197387)
-- Name: promotions_itempromotion_awarded_by_id_7f7844a5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itempromotion_awarded_by_id_7f7844a5 ON public.promotions_itempromotion USING btree (awarded_by_id);


--
-- TOC entry 10279 (class 1259 OID 197388)
-- Name: promotions_itempromotion_client_id_25384c5b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itempromotion_client_id_25384c5b ON public.promotions_itempromotion USING btree (client_id);


--
-- TOC entry 10280 (class 1259 OID 197389)
-- Name: promotions_itempromotion_item_purchased_id_a87aab66; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itempromotion_item_purchased_id_a87aab66 ON public.promotions_itempromotion USING btree (item_purchased_id);


--
-- TOC entry 10283 (class 1259 OID 197392)
-- Name: promotions_itempromotion_promo_code_ec4901db_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itempromotion_promo_code_ec4901db_like ON public.promotions_itempromotion USING btree (promo_code varchar_pattern_ops);


--
-- TOC entry 10286 (class 1259 OID 712787)
-- Name: promotions_itempromotion_triggered_from_item_id_7a7a1724; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itempromotion_triggered_from_item_id_7a7a1724 ON public.promotions_itempromotion USING btree (for_item_id);


--
-- TOC entry 10576 (class 1259 OID 4959966)
-- Name: promotions_itemsalepromoti_item_sale_promotion_id_dc93f1f0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itemsalepromoti_item_sale_promotion_id_dc93f1f0 ON public.promotions_itemsalepromotionpurchase USING btree (item_sale_promotion_id);


--
-- TOC entry 10572 (class 1259 OID 4959947)
-- Name: promotions_itemsalepromotion_promo_code_e38082eb_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itemsalepromotion_promo_code_e38082eb_like ON public.promotions_itemsalepromotion USING btree (promo_code varchar_pattern_ops);


--
-- TOC entry 10575 (class 1259 OID 4959948)
-- Name: promotions_itemsalepromotion_sale_id_67c6d0d3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itemsalepromotion_sale_id_67c6d0d3 ON public.promotions_itemsalepromotion USING btree (sale_id);


--
-- TOC entry 10577 (class 1259 OID 4959964)
-- Name: promotions_itemsalepromotionpurchase_client_id_953fc065; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itemsalepromotionpurchase_client_id_953fc065 ON public.promotions_itemsalepromotionpurchase USING btree (client_id);


--
-- TOC entry 10578 (class 1259 OID 4959965)
-- Name: promotions_itemsalepromotionpurchase_item_id_7d855f2c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_itemsalepromotionpurchase_item_id_7d855f2c ON public.promotions_itemsalepromotionpurchase USING btree (item_id);


--
-- TOC entry 10287 (class 1259 OID 196006)
-- Name: promotions_promotion_1261c7fa; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_promotion_1261c7fa ON public.promotions_promotion USING btree (referral_client_id);


--
-- TOC entry 10288 (class 1259 OID 196007)
-- Name: promotions_promotion_base_plan_id_937c84bb; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_promotion_base_plan_id_937c84bb ON public.promotions_promotion USING btree (base_plan_id);


--
-- TOC entry 10289 (class 1259 OID 196008)
-- Name: promotions_promotion_name_9329d1de_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_promotion_name_9329d1de_like ON public.promotions_promotion USING btree (name varchar_pattern_ops);


--
-- TOC entry 10300 (class 1259 OID 197954)
-- Name: promotions_promotion_plans_plan_id_0db00fe5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_promotion_plans_plan_id_0db00fe5 ON public.promotions_promotion_plans USING btree (plan_id);


--
-- TOC entry 10301 (class 1259 OID 197955)
-- Name: promotions_promotion_plans_promotion_id_c6261cd9; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_promotion_plans_promotion_id_c6261cd9 ON public.promotions_promotion_plans USING btree (promotion_id);


--
-- TOC entry 10294 (class 1259 OID 196013)
-- Name: promotions_promotion_promo_code_74a54987_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_promotion_promo_code_74a54987_like ON public.promotions_promotion USING btree (promo_code varchar_pattern_ops);


--
-- TOC entry 10297 (class 1259 OID 196016)
-- Name: promotions_promotion_stripe_coupon_id_78ad4c10; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_promotion_stripe_coupon_id_78ad4c10 ON public.promotions_promotion USING btree (stripe_coupon_id);


--
-- TOC entry 10304 (class 1259 OID 198115)
-- Name: promotions_stripecoupon_name_e5c66d2c_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX promotions_stripecoupon_name_e5c66d2c_like ON public.promotions_stripecoupon USING btree (name varchar_pattern_ops);


--
-- TOC entry 10614 (class 1259 OID 5730168)
-- Name: purchaseorders_purchaseorder_buyer_id_eba79103; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseorder_buyer_id_eba79103 ON public.purchaseorders_purchaseorder USING btree (buyer_id);


--
-- TOC entry 10617 (class 1259 OID 5730166)
-- Name: purchaseorders_purchaseorder_status_aa8baa12; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseorder_status_aa8baa12 ON public.purchaseorders_purchaseorder USING btree (status);


--
-- TOC entry 10618 (class 1259 OID 5730167)
-- Name: purchaseorders_purchaseorder_status_aa8baa12_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseorder_status_aa8baa12_like ON public.purchaseorders_purchaseorder USING btree (status varchar_pattern_ops);


--
-- TOC entry 10619 (class 1259 OID 5730169)
-- Name: purchaseorders_purchaseorder_tagger_id_d41287eb; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseorder_tagger_id_d41287eb ON public.purchaseorders_purchaseorder USING btree (tagger_id);


--
-- TOC entry 10620 (class 1259 OID 5730170)
-- Name: purchaseorders_purchaseorder_vendor_id_3598b723; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseorder_vendor_id_3598b723 ON public.purchaseorders_purchaseorder USING btree (vendor_id);


--
-- TOC entry 10703 (class 1259 OID 5749461)
-- Name: purchaseorders_purchaseordernote_purchase_order_id_ac116369; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseordernote_purchase_order_id_ac116369 ON public.purchaseorders_purchaseordernote USING btree (purchase_order_id);


--
-- TOC entry 10704 (class 1259 OID 5749462)
-- Name: purchaseorders_purchaseordernote_user_id_cd0a8daf; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseordernote_user_id_cd0a8daf ON public.purchaseorders_purchaseordernote USING btree (user_id);


--
-- TOC entry 10623 (class 1259 OID 5730178)
-- Name: purchaseorders_purchaseordershipment_purchase_order_id_e693926a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseordershipment_purchase_order_id_e693926a ON public.purchaseorders_purchaseordershipment USING btree (purchase_order_id);


--
-- TOC entry 10624 (class 1259 OID 5730176)
-- Name: purchaseorders_purchaseordershipment_status_4aba3410; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseordershipment_status_4aba3410 ON public.purchaseorders_purchaseordershipment USING btree (status);


--
-- TOC entry 10625 (class 1259 OID 5730177)
-- Name: purchaseorders_purchaseordershipment_status_4aba3410_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchaseorders_purchaseordershipment_status_4aba3410_like ON public.purchaseorders_purchaseordershipment USING btree (status varchar_pattern_ops);


--
-- TOC entry 10309 (class 1259 OID 184977)
-- Name: scores_fitscore_client_id_876df4d3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scores_fitscore_client_id_876df4d3 ON public.scores_fitscore USING btree (client_id);


--
-- TOC entry 10310 (class 1259 OID 184994)
-- Name: scores_fitscore_client_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scores_fitscore_client_idx ON public.scores_fitscore USING btree (client_id);


--
-- TOC entry 10311 (class 1259 OID 184995)
-- Name: scores_fitscore_itemtype_id_a04ac344; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scores_fitscore_itemtype_id_a04ac344 ON public.scores_fitscore USING btree (itemtype_id);


--
-- TOC entry 10312 (class 1259 OID 184996)
-- Name: scores_fitscore_itemtype_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scores_fitscore_itemtype_idx ON public.scores_fitscore USING btree (itemtype_id);


--
-- TOC entry 10315 (class 1259 OID 107221)
-- Name: scores_score_b463ee43; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scores_score_b463ee43 ON public.scores_score USING btree (itemtype_id);


--
-- TOC entry 10316 (class 1259 OID 107222)
-- Name: scores_score_client_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scores_score_client_idx ON public.scores_score USING btree (client_id);


--
-- TOC entry 10317 (class 1259 OID 107223)
-- Name: scores_score_itemtype_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scores_score_itemtype_idx ON public.scores_score USING btree (itemtype_id);


--
-- TOC entry 10745 (class 1259 OID 5761200)
-- Name: silk_profile_queries_profile_id_a3d76db8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_profile_queries_profile_id_a3d76db8 ON public.silk_profile_queries USING btree (profile_id);


--
-- TOC entry 10748 (class 1259 OID 5761201)
-- Name: silk_profile_queries_sqlquery_id_155df455; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_profile_queries_sqlquery_id_155df455 ON public.silk_profile_queries USING btree (sqlquery_id);


--
-- TOC entry 10723 (class 1259 OID 5761202)
-- Name: silk_profile_request_id_7b81bd69; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_profile_request_id_7b81bd69 ON public.silk_profile USING btree (request_id);


--
-- TOC entry 10724 (class 1259 OID 5761203)
-- Name: silk_profile_request_id_7b81bd69_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_profile_request_id_7b81bd69_like ON public.silk_profile USING btree (request_id varchar_pattern_ops);


--
-- TOC entry 10725 (class 1259 OID 5761168)
-- Name: silk_request_id_5a356c4f_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_request_id_5a356c4f_like ON public.silk_request USING btree (id varchar_pattern_ops);


--
-- TOC entry 10726 (class 1259 OID 5761169)
-- Name: silk_request_path_9f3d798e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_request_path_9f3d798e ON public.silk_request USING btree (path);


--
-- TOC entry 10727 (class 1259 OID 5761170)
-- Name: silk_request_path_9f3d798e_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_request_path_9f3d798e_like ON public.silk_request USING btree (path varchar_pattern_ops);


--
-- TOC entry 10730 (class 1259 OID 5761171)
-- Name: silk_request_start_time_1300bc58; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_request_start_time_1300bc58 ON public.silk_request USING btree (start_time);


--
-- TOC entry 10731 (class 1259 OID 5761172)
-- Name: silk_request_view_name_68559f7b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_request_view_name_68559f7b ON public.silk_request USING btree (view_name);


--
-- TOC entry 10732 (class 1259 OID 5761173)
-- Name: silk_request_view_name_68559f7b_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_request_view_name_68559f7b_like ON public.silk_request USING btree (view_name varchar_pattern_ops);


--
-- TOC entry 10733 (class 1259 OID 5761179)
-- Name: silk_response_id_dda88710_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_response_id_dda88710_like ON public.silk_response USING btree (id varchar_pattern_ops);


--
-- TOC entry 10736 (class 1259 OID 5761180)
-- Name: silk_response_request_id_1e8e2776_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_response_request_id_1e8e2776_like ON public.silk_response USING btree (request_id varchar_pattern_ops);


--
-- TOC entry 10741 (class 1259 OID 5761186)
-- Name: silk_sqlquery_request_id_6f8f0527; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_sqlquery_request_id_6f8f0527 ON public.silk_sqlquery USING btree (request_id);


--
-- TOC entry 10742 (class 1259 OID 5761187)
-- Name: silk_sqlquery_request_id_6f8f0527_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX silk_sqlquery_request_id_6f8f0527_like ON public.silk_sqlquery USING btree (request_id varchar_pattern_ops);


--
-- TOC entry 10559 (class 1259 OID 4674489)
-- Name: styleprofiles_clientstylistcasenote_client_id_53fac234; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_clientstylistcasenote_client_id_53fac234 ON public.styleprofiles_clientstylistcasenote USING btree (client_id);


--
-- TOC entry 10560 (class 1259 OID 4674490)
-- Name: styleprofiles_clientstylistcasenote_package_id_a647f681; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_clientstylistcasenote_package_id_a647f681 ON public.styleprofiles_clientstylistcasenote USING btree (package_id);


--
-- TOC entry 10853 (class 1259 OID 6014736)
-- Name: styleprofiles_signupevent_style_profile_id_9d4ddff8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_signupevent_style_profile_id_9d4ddff8 ON public.styleprofiles_signupevent USING btree (style_profile_id);


--
-- TOC entry 10403 (class 1259 OID 786464)
-- Name: styleprofiles_signupreason_client_id_afdd72e8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_signupreason_client_id_afdd72e8 ON public.styleprofiles_signupreason USING btree (client_id);


--
-- TOC entry 10556 (class 1259 OID 4612337)
-- Name: styleprofiles_styleclusterbrandscores_cluster_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_styleclusterbrandscores_cluster_id_idx ON public.styleprofiles_styleclusterbrandscores USING btree (cluster_id);


--
-- TOC entry 10441 (class 1259 OID 1202842)
-- Name: styleprofiles_stylecolorclusteritems_annotator_id_f65f434c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_stylecolorclusteritems_annotator_id_f65f434c ON public.styleprofiles_stylecolorclusteritems USING btree (annotator_id);


--
-- TOC entry 10442 (class 1259 OID 1202843)
-- Name: styleprofiles_stylecolorclusteritems_cluster_id_bba87936; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_stylecolorclusteritems_cluster_id_bba87936 ON public.styleprofiles_stylecolorclusteritems USING btree (cluster_id);


--
-- TOC entry 10445 (class 1259 OID 1202844)
-- Name: styleprofiles_stylecolorclusteritems_style_color_id_57a571ee; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_stylecolorclusteritems_style_color_id_57a571ee ON public.styleprofiles_stylecolorclusteritems USING btree (style_color_id);


--
-- TOC entry 10397 (class 1259 OID 786457)
-- Name: styleprofiles_stylecolorclusterlikes_client_id_809d8ac6; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_stylecolorclusterlikes_client_id_809d8ac6 ON public.styleprofiles_stylecolorclusterlikes USING btree (client_id);


--
-- TOC entry 10398 (class 1259 OID 786458)
-- Name: styleprofiles_stylecolorclusterlikes_cluster_id_407c9601; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_stylecolorclusterlikes_cluster_id_407c9601 ON public.styleprofiles_stylecolorclusterlikes USING btree (cluster_id);


--
-- TOC entry 10842 (class 1259 OID 6013146)
-- Name: styleprofiles_styleprofileavoid_style_profile_id_4190057f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_styleprofileavoid_style_profile_id_4190057f ON public.styleprofiles_styleprofileavoid USING btree (style_profile_id);


--
-- TOC entry 10324 (class 1259 OID 195147)
-- Name: styleprofiles_styleprofilelikes_client_id_d2e690e6; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_styleprofilelikes_client_id_d2e690e6 ON public.styleprofiles_styleprofilelikes USING btree (client_id);


--
-- TOC entry 10327 (class 1259 OID 195178)
-- Name: styleprofiles_styleprofilelikes_style_color_id_73c0f2ed; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_styleprofilelikes_style_color_id_73c0f2ed ON public.styleprofiles_styleprofilelikes USING btree (style_color_id);


--
-- TOC entry 10330 (class 1259 OID 195640)
-- Name: styleprofiles_styleprofilesize_style_profile_id_c08ef1d2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_styleprofilesize_style_profile_id_c08ef1d2 ON public.styleprofiles_styleprofilesize USING btree (style_profile_id);


--
-- TOC entry 10331 (class 1259 OID 4816811)
-- Name: styleprofiles_styleprofilesize_style_profile_id_name_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX styleprofiles_styleprofilesize_style_profile_id_name_idx ON public.styleprofiles_styleprofilesize USING btree (style_profile_id, name);


--
-- TOC entry 10332 (class 1259 OID 5668268)
-- Name: zip_codes_states_zip_code_5digit_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX zip_codes_states_zip_code_5digit_idx ON public.zip_codes_states USING btree (zip_code_5digit);


--
-- TOC entry 10949 (class 2606 OID 198029)
-- Name: auth_group_permissions auth_group_permiss_permission_id_84c5c92e_fk_auth_permission_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_group_permissions
    ADD CONSTRAINT auth_group_permiss_permission_id_84c5c92e_fk_auth_permission_id FOREIGN KEY (permission_id) REFERENCES public.auth_permission(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10950 (class 2606 OID 198136)
-- Name: auth_group_permissions auth_group_permissions_group_id_b120cbf9_fk_auth_group_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_group_permissions
    ADD CONSTRAINT auth_group_permissions_group_id_b120cbf9_fk_auth_group_id FOREIGN KEY (group_id) REFERENCES public.auth_group(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10951 (class 2606 OID 197849)
-- Name: auth_permission auth_permiss_content_type_id_2f476e4b_fk_django_content_type_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_permission
    ADD CONSTRAINT auth_permiss_content_type_id_2f476e4b_fk_django_content_type_id FOREIGN KEY (content_type_id) REFERENCES public.django_content_type(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10952 (class 2606 OID 198131)
-- Name: auth_user_groups auth_user_groups_group_id_97559544_fk_auth_group_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_groups
    ADD CONSTRAINT auth_user_groups_group_id_97559544_fk_auth_group_id FOREIGN KEY (group_id) REFERENCES public.auth_group(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10953 (class 2606 OID 197855)
-- Name: auth_user_groups auth_user_groups_user_id_6a12ed8b_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_groups
    ADD CONSTRAINT auth_user_groups_user_id_6a12ed8b_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10954 (class 2606 OID 198000)
-- Name: auth_user_user_permissions auth_user_user_per_permission_id_1fbb5f2c_fk_auth_permission_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_user_permissions
    ADD CONSTRAINT auth_user_user_per_permission_id_1fbb5f2c_fk_auth_permission_id FOREIGN KEY (permission_id) REFERENCES public.auth_permission(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10955 (class 2606 OID 197995)
-- Name: auth_user_user_permissions auth_user_user_permissions_user_id_a95ead1b_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_user_user_permissions
    ADD CONSTRAINT auth_user_user_permissions_user_id_a95ead1b_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10956 (class 2606 OID 198174)
-- Name: authtoken_token authtoken_token_user_id_35299eff_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authtoken_token
    ADD CONSTRAINT authtoken_token_user_id_35299eff_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11115 (class 2606 OID 341283)
-- Name: brands_brandcluster brands_brandcluster_brand_id_1b6e0bf6_fk_brands_brand_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandcluster
    ADD CONSTRAINT brands_brandcluster_brand_id_1b6e0bf6_fk_brands_brand_id FOREIGN KEY (brand_id) REFERENCES public.brands_brand(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11114 (class 2606 OID 341275)
-- Name: brands_brandclusterclient brands_brandclusterc_client_id_57dfb6be_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandclusterclient
    ADD CONSTRAINT brands_brandclusterc_client_id_57dfb6be_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10957 (class 2606 OID 197504)
-- Name: brands_brandlike brands_brandlike_brand_id_530675e8_fk_brands_brand_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandlike
    ADD CONSTRAINT brands_brandlike_brand_id_530675e8_fk_brands_brand_id FOREIGN KEY (brand_id) REFERENCES public.brands_brand(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10958 (class 2606 OID 196650)
-- Name: brands_brandlike brands_brandlike_client_id_c2a6dd5f_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_brandlike
    ADD CONSTRAINT brands_brandlike_client_id_c2a6dd5f_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11201 (class 2606 OID 5730121)
-- Name: brands_vendorcontact brands_vendorcontact_vendor_id_25fbbcc5_fk_brands_vendor_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorcontact
    ADD CONSTRAINT brands_vendorcontact_vendor_id_25fbbcc5_fk_brands_vendor_id FOREIGN KEY (vendor_id) REFERENCES public.brands_vendor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11200 (class 2606 OID 5730116)
-- Name: brands_vendorlocation brands_vendorlocation_vendor_id_432b85bd_fk_brands_vendor_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorlocation
    ADD CONSTRAINT brands_vendorlocation_vendor_id_432b85bd_fk_brands_vendor_id FOREIGN KEY (vendor_id) REFERENCES public.brands_vendor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11199 (class 2606 OID 5730111)
-- Name: brands_vendorrepagencylocation brands_vendorrepagen_vendor_id_3092a2f8_fk_brands_ve; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands_vendorrepagencylocation
    ADD CONSTRAINT brands_vendorrepagen_vendor_id_3092a2f8_fk_brands_ve FOREIGN KEY (vendor_id) REFERENCES public.brands_vendor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11251 (class 2606 OID 6009181)
-- Name: clients_caseslotrollover clients_caseslotroll_client_id_06c92140_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_caseslotrollover
    ADD CONSTRAINT clients_caseslotroll_client_id_06c92140_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11252 (class 2606 OID 6009186)
-- Name: clients_caseslotrollover clients_caseslotroll_consumed_by_id_c1ed6924_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_caseslotrollover
    ADD CONSTRAINT clients_caseslotroll_consumed_by_id_c1ed6924_fk_packages_ FOREIGN KEY (consumed_by_id) REFERENCES public.packages_package(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10959 (class 2606 OID 197902)
-- Name: clients_client clients_client_pickup_location_id_755cb469_fk_locations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_client
    ADD CONSTRAINT clients_client_pickup_location_id_755cb469_fk_locations FOREIGN KEY (pickup_location_id) REFERENCES public.locations_pickuplocation(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10960 (class 2606 OID 196600)
-- Name: clients_client clients_client_shipping_location_id_269c61f3_fk_locations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_client
    ADD CONSTRAINT clients_client_shipping_location_id_269c61f3_fk_locations FOREIGN KEY (shipping_location_id) REFERENCES public.locations_location(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10961 (class 2606 OID 195764)
-- Name: clients_client clients_client_user_id_57c8fc4a_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_client
    ADD CONSTRAINT clients_client_user_id_57c8fc4a_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10962 (class 2606 OID 196747)
-- Name: clients_clientbilling clients_clientbillin_client_id_3abf38cf_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientbilling
    ADD CONSTRAINT clients_clientbillin_client_id_3abf38cf_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10963 (class 2606 OID 196758)
-- Name: clients_clientbilling clients_clientbillin_current_subscription_3ff7aa74_fk_plans_sub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientbilling
    ADD CONSTRAINT clients_clientbillin_current_subscription_3ff7aa74_fk_plans_sub FOREIGN KEY (current_subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10964 (class 2606 OID 196753)
-- Name: clients_clientbilling clients_clientbillin_upgrade_subscription_ed2d82de_fk_plans_sub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientbilling
    ADD CONSTRAINT clients_clientbillin_upgrade_subscription_ed2d82de_fk_plans_sub FOREIGN KEY (upgrade_subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11238 (class 2606 OID 6001306)
-- Name: clients_clientcard clients_clientcard_client_id_79148091_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientcard
    ADD CONSTRAINT clients_clientcard_client_id_79148091_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10965 (class 2606 OID 196443)
-- Name: clients_clientevent clients_clienteven_client_id_ca0bd997_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientevent
    ADD CONSTRAINT clients_clienteven_client_id_ca0bd997_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11127 (class 2606 OID 544692)
-- Name: clients_clientfollow clients_clientfollow_client_id_84e79eda_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientfollow
    ADD CONSTRAINT clients_clientfollow_client_id_84e79eda_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11128 (class 2606 OID 544697)
-- Name: clients_clientfollow clients_clientfollow_following_id_e55ad0f6_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientfollow
    ADD CONSTRAINT clients_clientfollow_following_id_e55ad0f6_fk_clients_c FOREIGN KEY (following_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10966 (class 2606 OID 196972)
-- Name: clients_clientnotes clients_clientnotes_client_id_756ba026_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientnotes
    ADD CONSTRAINT clients_clientnotes_client_id_756ba026_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10967 (class 2606 OID 196967)
-- Name: clients_clientnotes clients_clientnotes_created_by_id_48305e7e_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientnotes
    ADD CONSTRAINT clients_clientnotes_created_by_id_48305e7e_fk_auth_user_id FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11123 (class 2606 OID 502144)
-- Name: clients_clientnotification clients_clientnotifi_client_id_fabe5e3c_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientnotification
    ADD CONSTRAINT clients_clientnotifi_client_id_fabe5e3c_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11124 (class 2606 OID 502149)
-- Name: clients_clientnotification clients_clientnotifi_initiating_client_id_df1a157a_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientnotification
    ADD CONSTRAINT clients_clientnotifi_initiating_client_id_df1a157a_fk_clients_c FOREIGN KEY (initiating_client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11125 (class 2606 OID 502156)
-- Name: clients_clientpendingnotification clients_clientpendin_client_id_083c4d52_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientpendingnotification
    ADD CONSTRAINT clients_clientpendin_client_id_083c4d52_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11126 (class 2606 OID 502161)
-- Name: clients_clientpendingnotification clients_clientpendin_initiating_client_id_f83f6d42_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientpendingnotification
    ADD CONSTRAINT clients_clientpendin_initiating_client_id_f83f6d42_fk_clients_c FOREIGN KEY (initiating_client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11108 (class 2606 OID 223574)
-- Name: clients_clientreferral clients_clientreferr_referrer_id_200558b3_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientreferral
    ADD CONSTRAINT clients_clientreferr_referrer_id_200558b3_fk_clients_c FOREIGN KEY (referrer_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10968 (class 2606 OID 197120)
-- Name: clients_clientsettings clients_clientsettin_client_id_63cbbfbb_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_clientsettings
    ADD CONSTRAINT clients_clientsettin_client_id_63cbbfbb_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10969 (class 2606 OID 197584)
-- Name: clients_profileimage clients_profileimage_client_id_e7290f23_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_profileimage
    ADD CONSTRAINT clients_profileimage_client_id_e7290f23_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11170 (class 2606 OID 1992762)
-- Name: clients_referralcampaignplandiscount clients_referralcamp_campaign_id_19d01bc4_fk_clients_r; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralcampaignplandiscount
    ADD CONSTRAINT clients_referralcamp_campaign_id_19d01bc4_fk_clients_r FOREIGN KEY (campaign_id) REFERENCES public.clients_referralcampaign(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11109 (class 2606 OID 223548)
-- Name: clients_referralcampaign clients_referralcamp_default_plan_id_2c16a69a_fk_plans_pla; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralcampaign
    ADD CONSTRAINT clients_referralcamp_default_plan_id_2c16a69a_fk_plans_pla FOREIGN KEY (default_plan_id) REFERENCES public.plans_plan(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11171 (class 2606 OID 1992767)
-- Name: clients_referralcampaignplandiscount clients_referralcamp_plan_id_b1d1ab99_fk_plans_pla; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralcampaignplandiscount
    ADD CONSTRAINT clients_referralcamp_plan_id_b1d1ab99_fk_plans_pla FOREIGN KEY (plan_id) REFERENCES public.plans_plan(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11110 (class 2606 OID 435318)
-- Name: clients_referralcampaign clients_referralcamp_stripe_coupon_id_76512ba1_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralcampaign
    ADD CONSTRAINT clients_referralcamp_stripe_coupon_id_76512ba1_fk_promotion FOREIGN KEY (stripe_coupon_id) REFERENCES public.promotions_stripecoupon(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11172 (class 2606 OID 1992776)
-- Name: clients_referralcampaignplandiscount clients_referralcamp_stripe_coupon_id_953d707d_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralcampaignplandiscount
    ADD CONSTRAINT clients_referralcamp_stripe_coupon_id_953d707d_fk_promotion FOREIGN KEY (stripe_coupon_id) REFERENCES public.promotions_stripecoupon(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11111 (class 2606 OID 223554)
-- Name: clients_referralconversion clients_referralconv_campaign_at_conversi_83bf2924_fk_clients_r; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralconversion
    ADD CONSTRAINT clients_referralconv_campaign_at_conversi_83bf2924_fk_clients_r FOREIGN KEY (campaign_at_conversion_id) REFERENCES public.clients_referralcampaign(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11112 (class 2606 OID 223562)
-- Name: clients_referralconversion clients_referralconv_referee_id_7daa1596_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralconversion
    ADD CONSTRAINT clients_referralconv_referee_id_7daa1596_fk_clients_c FOREIGN KEY (referee_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11113 (class 2606 OID 223568)
-- Name: clients_referralconversion clients_referralconv_referrer_id_3d034cac_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_referralconversion
    ADD CONSTRAINT clients_referralconv_referrer_id_3d034cac_fk_clients_c FOREIGN KEY (referrer_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11221 (class 2606 OID 5746435)
-- Name: clients_tokenimpersonation clients_tokenimperso_impersonated_id_393cb042_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_tokenimpersonation
    ADD CONSTRAINT clients_tokenimperso_impersonated_id_393cb042_fk_clients_c FOREIGN KEY (impersonated_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11222 (class 2606 OID 5746440)
-- Name: clients_tokenimpersonation clients_tokenimperso_impersonation_token__69ca6e6e_fk_knox_auth; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_tokenimpersonation
    ADD CONSTRAINT clients_tokenimperso_impersonation_token__69ca6e6e_fk_knox_auth FOREIGN KEY (impersonation_token_id) REFERENCES public.knox_authtoken(digest) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11223 (class 2606 OID 5746445)
-- Name: clients_tokenimpersonation clients_tokenimperso_impersonator_id_c5b6b2a7_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clients_tokenimpersonation
    ADD CONSTRAINT clients_tokenimperso_impersonator_id_c5b6b2a7_fk_clients_c FOREIGN KEY (impersonator_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10970 (class 2606 OID 196563)
-- Name: closets_closet closets_closet_client_id_62ed65fb_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closet
    ADD CONSTRAINT closets_closet_client_id_62ed65fb_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10972 (class 2606 OID 195324)
-- Name: closets_closet_items closets_closet_items_closet_id_18e9b7a3_fk_closets_closet_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closet_items
    ADD CONSTRAINT closets_closet_items_closet_id_18e9b7a3_fk_closets_closet_id FOREIGN KEY (closet_id) REFERENCES public.closets_closet(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10973 (class 2606 OID 195705)
-- Name: closets_closet_items closets_closet_items_item_id_7939b3c8_fk_items_item_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closet_items
    ADD CONSTRAINT closets_closet_items_item_id_7939b3c8_fk_items_item_id FOREIGN KEY (item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10971 (class 2606 OID 195608)
-- Name: closets_closet closets_closet_show_client_last_mod_0f458ad0_fk_auth_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closet
    ADD CONSTRAINT closets_closet_show_client_last_mod_0f458ad0_fk_auth_user FOREIGN KEY (show_client_last_modified_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10974 (class 2606 OID 196535)
-- Name: closets_closetlikes closets_closetlikes_client_id_9561ddf5_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closetlikes
    ADD CONSTRAINT closets_closetlikes_client_id_9561ddf5_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10975 (class 2606 OID 198670)
-- Name: closets_closetlikes closets_closetlikes_itemtype_id_53a50d83_fk_items_itemtype_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closetlikes
    ADD CONSTRAINT closets_closetlikes_itemtype_id_53a50d83_fk_items_itemtype_id FOREIGN KEY (itemtype_id) REFERENCES public.items_itemtype(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10976 (class 2606 OID 196820)
-- Name: closets_closetselected closets_closetselect_client_id_c56276c2_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closetselected
    ADD CONSTRAINT closets_closetselect_client_id_c56276c2_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10977 (class 2606 OID 198696)
-- Name: closets_closetselected closets_closetselect_itemtype_id_d16bc817_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_closetselected
    ADD CONSTRAINT closets_closetselect_itemtype_id_d16bc817_fk_items_ite FOREIGN KEY (itemtype_id) REFERENCES public.items_itemtype(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11181 (class 2606 OID 3907997)
-- Name: closets_stylingrequestfullfillment closets_stylingreque_closet_id_a76a8d43_fk_closets_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_stylingrequestfullfillment
    ADD CONSTRAINT closets_stylingreque_closet_id_a76a8d43_fk_closets_c FOREIGN KEY (closet_id) REFERENCES public.closets_closet(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11182 (class 2606 OID 3908002)
-- Name: closets_stylingrequestfullfillment closets_stylingreque_stylist_id_f9963dae_fk_auth_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.closets_stylingrequestfullfillment
    ADD CONSTRAINT closets_stylingreque_stylist_id_f9963dae_fk_auth_user FOREIGN KEY (stylist_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10981 (class 2606 OID 198188)
-- Name: community_announcement_tags community_announceme_announcement_id_0c8b2757_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_tags
    ADD CONSTRAINT community_announceme_announcement_id_0c8b2757_fk_community FOREIGN KEY (announcement_id) REFERENCES public.community_announcement(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10979 (class 2606 OID 198150)
-- Name: community_announcement_style_colors community_announceme_announcement_id_1f3eaf89_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_style_colors
    ADD CONSTRAINT community_announceme_announcement_id_1f3eaf89_fk_community FOREIGN KEY (announcement_id) REFERENCES public.community_announcement(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10983 (class 2606 OID 198019)
-- Name: community_announcementimage community_announceme_announcement_id_9f754484_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcementimage
    ADD CONSTRAINT community_announceme_announcement_id_9f754484_fk_community FOREIGN KEY (announcement_id) REFERENCES public.community_announcement(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10984 (class 2606 OID 198014)
-- Name: community_announcementimage community_announceme_client_id_6e733060_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcementimage
    ADD CONSTRAINT community_announceme_client_id_6e733060_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10978 (class 2606 OID 197779)
-- Name: community_announcement community_announceme_client_id_eb0aa1ed_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement
    ADD CONSTRAINT community_announceme_client_id_eb0aa1ed_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10980 (class 2606 OID 198145)
-- Name: community_announcement_style_colors community_announceme_stylecolor_id_ada23560_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_style_colors
    ADD CONSTRAINT community_announceme_stylecolor_id_ada23560_fk_items_sty FOREIGN KEY (stylecolor_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10982 (class 2606 OID 198193)
-- Name: community_announcement_tags community_announcement_tags_tag_id_8d671f2e_fk_community_tag_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_announcement_tags
    ADD CONSTRAINT community_announcement_tags_tag_id_8d671f2e_fk_community_tag_id FOREIGN KEY (tag_id) REFERENCES public.community_tag(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10985 (class 2606 OID 197137)
-- Name: community_feeditem community_feeditem_client_id_628e4483_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem
    ADD CONSTRAINT community_feeditem_client_id_628e4483_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10986 (class 2606 OID 197844)
-- Name: community_feeditem community_feeditem_item_content_type_id_9e2f3730_fk_django_co; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem
    ADD CONSTRAINT community_feeditem_item_content_type_id_9e2f3730_fk_django_co FOREIGN KEY (item_content_type_id) REFERENCES public.django_content_type(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10987 (class 2606 OID 197598)
-- Name: community_feeditem_style_colors community_feeditem_s_feeditem_id_5b7abe9a_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_style_colors
    ADD CONSTRAINT community_feeditem_s_feeditem_id_5b7abe9a_fk_community FOREIGN KEY (feeditem_id) REFERENCES public.community_feeditem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10988 (class 2606 OID 197593)
-- Name: community_feeditem_style_colors community_feeditem_s_stylecolor_id_50544db5_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_style_colors
    ADD CONSTRAINT community_feeditem_s_stylecolor_id_50544db5_fk_items_sty FOREIGN KEY (stylecolor_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10989 (class 2606 OID 197667)
-- Name: community_feeditem_tags community_feeditem_t_feeditem_id_8519a186_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_tags
    ADD CONSTRAINT community_feeditem_t_feeditem_id_8519a186_fk_community FOREIGN KEY (feeditem_id) REFERENCES public.community_feeditem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10990 (class 2606 OID 197984)
-- Name: community_feeditem_tags community_feeditem_tags_tag_id_24749f5a_fk_community_tag_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditem_tags
    ADD CONSTRAINT community_feeditem_tags_tag_id_24749f5a_fk_community_tag_id FOREIGN KEY (tag_id) REFERENCES public.community_tag(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10991 (class 2606 OID 197434)
-- Name: community_feeditemcomment community_feeditemco_client_id_07ca32f7_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemcomment
    ADD CONSTRAINT community_feeditemco_client_id_07ca32f7_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11168 (class 2606 OID 1664277)
-- Name: community_feeditemcommentmembertag community_feeditemco_client_id_d88b97b9_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemcommentmembertag
    ADD CONSTRAINT community_feeditemco_client_id_d88b97b9_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10992 (class 2606 OID 197439)
-- Name: community_feeditemcomment community_feeditemco_feed_item_id_e302acf9_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemcomment
    ADD CONSTRAINT community_feeditemco_feed_item_id_e302acf9_fk_community FOREIGN KEY (feed_item_id) REFERENCES public.community_feeditem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11169 (class 2606 OID 1664282)
-- Name: community_feeditemcommentmembertag community_feeditemco_feeditem_comment_id_fe7da09d_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemcommentmembertag
    ADD CONSTRAINT community_feeditemco_feeditem_comment_id_fe7da09d_fk_community FOREIGN KEY (feeditem_comment_id) REFERENCES public.community_feeditemcomment(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10993 (class 2606 OID 196942)
-- Name: community_feeditemlike community_feeditemli_client_id_3db7800f_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemlike
    ADD CONSTRAINT community_feeditemli_client_id_3db7800f_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10994 (class 2606 OID 197146)
-- Name: community_feeditemlike community_feeditemli_feed_item_id_d303a94d_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemlike
    ADD CONSTRAINT community_feeditemli_feed_item_id_d303a94d_fk_community FOREIGN KEY (feed_item_id) REFERENCES public.community_feeditem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11166 (class 2606 OID 1664265)
-- Name: community_feeditemmembertag community_feeditemme_client_id_3761cfd8_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemmembertag
    ADD CONSTRAINT community_feeditemme_client_id_3761cfd8_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11167 (class 2606 OID 1664270)
-- Name: community_feeditemmembertag community_feeditemme_feeditem_id_a2ef5cfe_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_feeditemmembertag
    ADD CONSTRAINT community_feeditemme_feeditem_id_a2ef5cfe_fk_community FOREIGN KEY (feeditem_id) REFERENCES public.community_feeditem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11121 (class 2606 OID 379589)
-- Name: community_genericfeeditemimage community_genericfee_client_id_2b8f5292_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditemimage
    ADD CONSTRAINT community_genericfee_client_id_2b8f5292_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11116 (class 2606 OID 379555)
-- Name: community_genericfeeditem community_genericfee_client_id_731d1aa2_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem
    ADD CONSTRAINT community_genericfee_client_id_731d1aa2_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11122 (class 2606 OID 379594)
-- Name: community_genericfeeditemimage community_genericfee_generic_feed_item_id_5a1961e9_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditemimage
    ADD CONSTRAINT community_genericfee_generic_feed_item_id_5a1961e9_fk_community FOREIGN KEY (generic_feed_item_id) REFERENCES public.community_genericfeeditem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11119 (class 2606 OID 379575)
-- Name: community_genericfeeditem_tags community_genericfee_genericfeeditem_id_2af0300d_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_tags
    ADD CONSTRAINT community_genericfee_genericfeeditem_id_2af0300d_fk_community FOREIGN KEY (genericfeeditem_id) REFERENCES public.community_genericfeeditem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11117 (class 2606 OID 379561)
-- Name: community_genericfeeditem_style_colors community_genericfee_genericfeeditem_id_6f961a15_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_style_colors
    ADD CONSTRAINT community_genericfee_genericfeeditem_id_6f961a15_fk_community FOREIGN KEY (genericfeeditem_id) REFERENCES public.community_genericfeeditem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11118 (class 2606 OID 379566)
-- Name: community_genericfeeditem_style_colors community_genericfee_stylecolor_id_c8b46b89_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_style_colors
    ADD CONSTRAINT community_genericfee_stylecolor_id_c8b46b89_fk_items_sty FOREIGN KEY (stylecolor_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11120 (class 2606 OID 379580)
-- Name: community_genericfeeditem_tags community_genericfee_tag_id_fd291ec7_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_genericfeeditem_tags
    ADD CONSTRAINT community_genericfee_tag_id_fd291ec7_fk_community FOREIGN KEY (tag_id) REFERENCES public.community_tag(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10995 (class 2606 OID 197305)
-- Name: community_look community_look_client_id_697c45b6_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look
    ADD CONSTRAINT community_look_client_id_697c45b6_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10996 (class 2606 OID 197615)
-- Name: community_look_style_colors community_look_style_look_id_af064ef5_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_style_colors
    ADD CONSTRAINT community_look_style_look_id_af064ef5_fk_community FOREIGN KEY (look_id) REFERENCES public.community_look(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10997 (class 2606 OID 197610)
-- Name: community_look_style_colors community_look_style_stylecolor_id_2444336f_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_style_colors
    ADD CONSTRAINT community_look_style_stylecolor_id_2444336f_fk_items_sty FOREIGN KEY (stylecolor_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10998 (class 2606 OID 197679)
-- Name: community_look_tags community_look_tags_look_id_2b3f1230_fk_community_look_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_tags
    ADD CONSTRAINT community_look_tags_look_id_2b3f1230_fk_community_look_id FOREIGN KEY (look_id) REFERENCES public.community_look(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10999 (class 2606 OID 197989)
-- Name: community_look_tags community_look_tags_tag_id_5203d72a_fk_community_tag_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_look_tags
    ADD CONSTRAINT community_look_tags_tag_id_5203d72a_fk_community_tag_id FOREIGN KEY (tag_id) REFERENCES public.community_tag(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11000 (class 2606 OID 197456)
-- Name: community_lookimage community_lookimage_client_id_1531e9d4_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_lookimage
    ADD CONSTRAINT community_lookimage_client_id_1531e9d4_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11001 (class 2606 OID 197461)
-- Name: community_lookimage community_lookimage_look_id_159f576b_fk_community_look_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_lookimage
    ADD CONSTRAINT community_lookimage_look_id_159f576b_fk_community_look_id FOREIGN KEY (look_id) REFERENCES public.community_look(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11159 (class 2606 OID 1607863)
-- Name: community_memberstylecolorcollection community_memberstyl_client_id_f57b2e79_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollection
    ADD CONSTRAINT community_memberstyl_client_id_f57b2e79_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11160 (class 2606 OID 1607869)
-- Name: community_memberstylecolorcollectionstylecolor community_memberstyl_member_style_color_c_8f8756b8_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollectionstylecolor
    ADD CONSTRAINT community_memberstyl_member_style_color_c_8f8756b8_fk_community FOREIGN KEY (member_style_color_collection_id) REFERENCES public.community_memberstylecolorcollection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11162 (class 2606 OID 1607881)
-- Name: community_memberstylecolorcollection_tags community_memberstyl_memberstylecolorcoll_6d1a0067_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollection_tags
    ADD CONSTRAINT community_memberstyl_memberstylecolorcoll_6d1a0067_fk_community FOREIGN KEY (memberstylecolorcollection_id) REFERENCES public.community_memberstylecolorcollection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11161 (class 2606 OID 1607874)
-- Name: community_memberstylecolorcollectionstylecolor community_memberstyl_style_color_id_57ffb690_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollectionstylecolor
    ADD CONSTRAINT community_memberstyl_style_color_id_57ffb690_fk_items_sty FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11163 (class 2606 OID 1607886)
-- Name: community_memberstylecolorcollection_tags community_memberstyl_tag_id_848509dd_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_memberstylecolorcollection_tags
    ADD CONSTRAINT community_memberstyl_tag_id_848509dd_fk_community FOREIGN KEY (tag_id) REFERENCES public.community_tag(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11164 (class 2606 OID 1607903)
-- Name: community_waitlistnotification community_waitlistno_member_style_color_c_efdfd1e9_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_waitlistnotification
    ADD CONSTRAINT community_waitlistno_member_style_color_c_efdfd1e9_fk_community FOREIGN KEY (member_style_color_collection_id) REFERENCES public.community_memberstylecolorcollection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11165 (class 2606 OID 1607908)
-- Name: community_waitlistnotification community_waitlistno_style_color_id_a77a3baf_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.community_waitlistnotification
    ADD CONSTRAINT community_waitlistno_style_color_id_a77a3baf_fk_items_sty FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11002 (class 2606 OID 197839)
-- Name: django_admin_log django_admin_content_type_id_c4bce8eb_fk_django_content_type_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_admin_log
    ADD CONSTRAINT django_admin_content_type_id_c4bce8eb_fk_django_content_type_id FOREIGN KEY (content_type_id) REFERENCES public.django_content_type(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11003 (class 2606 OID 195613)
-- Name: django_admin_log django_admin_log_user_id_c564eba6_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.django_admin_log
    ADD CONSTRAINT django_admin_log_user_id_c564eba6_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11004 (class 2606 OID 197976)
-- Name: experiments_bucket experiments_bucket_variant_id_7ba39a46_fk_experimen; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_bucket
    ADD CONSTRAINT experiments_bucket_variant_id_7ba39a46_fk_experimen FOREIGN KEY (variant_id) REFERENCES public.experiments_variant(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11005 (class 2606 OID 198055)
-- Name: experiments_bucket experiments_bucket_version_id_50a95220_fk_experimen; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_bucket
    ADD CONSTRAINT experiments_bucket_version_id_50a95220_fk_experimen FOREIGN KEY (version_id) REFERENCES public.experiments_version(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11006 (class 2606 OID 197815)
-- Name: experiments_experiment experiments_experime_activated_by_id_bef8ee9b_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experiment
    ADD CONSTRAINT experiments_experime_activated_by_id_bef8ee9b_fk_clients_c FOREIGN KEY (activated_by_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11007 (class 2606 OID 197810)
-- Name: experiments_experiment experiments_experime_created_by_id_7a6e7047_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experiment
    ADD CONSTRAINT experiments_experime_created_by_id_7a6e7047_fk_clients_c FOREIGN KEY (created_by_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11008 (class 2606 OID 197805)
-- Name: experiments_experiment experiments_experime_ended_by_id_a0f43df2_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experiment
    ADD CONSTRAINT experiments_experime_ended_by_id_a0f43df2_fk_clients_c FOREIGN KEY (ended_by_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11009 (class 2606 OID 197825)
-- Name: experiments_experimentevent experiments_experime_experiment_id_65240235_fk_experimen; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experimentevent
    ADD CONSTRAINT experiments_experime_experiment_id_65240235_fk_experimen FOREIGN KEY (experiment_id) REFERENCES public.experiments_experiment(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11010 (class 2606 OID 197971)
-- Name: experiments_experimentevent experiments_experime_variant_id_4fb5b9af_fk_experimen; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_experimentevent
    ADD CONSTRAINT experiments_experime_variant_id_4fb5b9af_fk_experimen FOREIGN KEY (variant_id) REFERENCES public.experiments_variant(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11011 (class 2606 OID 6004629)
-- Name: experiments_override experiments_override_created_by_id_38f0cba4_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_override
    ADD CONSTRAINT experiments_override_created_by_id_38f0cba4_fk_auth_user_id FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11012 (class 2606 OID 6004634)
-- Name: experiments_override experiments_override_deleted_by_id_ed0d3870_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_override
    ADD CONSTRAINT experiments_override_deleted_by_id_ed0d3870_fk_auth_user_id FOREIGN KEY (deleted_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11013 (class 2606 OID 198076)
-- Name: experiments_override experiments_override_experiment_id_9ce11fdf_fk_experimen; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_override
    ADD CONSTRAINT experiments_override_experiment_id_9ce11fdf_fk_experimen FOREIGN KEY (experiment_id) REFERENCES public.experiments_experiment(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11014 (class 2606 OID 198081)
-- Name: experiments_override experiments_override_variant_id_260abf9c_fk_experimen; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_override
    ADD CONSTRAINT experiments_override_variant_id_260abf9c_fk_experimen FOREIGN KEY (variant_id) REFERENCES public.experiments_variant(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11015 (class 2606 OID 197959)
-- Name: experiments_variant experiments_variant_experiment_id_76682548_fk_experimen; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_variant
    ADD CONSTRAINT experiments_variant_experiment_id_76682548_fk_experimen FOREIGN KEY (experiment_id) REFERENCES public.experiments_experiment(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11016 (class 2606 OID 198041)
-- Name: experiments_version experiments_version_created_by_id_f4aae5d1_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_version
    ADD CONSTRAINT experiments_version_created_by_id_f4aae5d1_fk_clients_c FOREIGN KEY (created_by_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11017 (class 2606 OID 198046)
-- Name: experiments_version experiments_version_experiment_id_71ee921b_fk_experimen; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experiments_version
    ADD CONSTRAINT experiments_version_experiment_id_71ee921b_fk_experimen FOREIGN KEY (experiment_id) REFERENCES public.experiments_experiment(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11018 (class 2606 OID 196192)
-- Name: impersonate_impersonationlog impersonate_imperson_impersonating_id_afd114fc_fk_auth_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.impersonate_impersonationlog
    ADD CONSTRAINT impersonate_imperson_impersonating_id_afd114fc_fk_auth_user FOREIGN KEY (impersonating_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11019 (class 2606 OID 196187)
-- Name: impersonate_impersonationlog impersonate_imperson_impersonator_id_1ecfe8ce_fk_auth_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.impersonate_impersonationlog
    ADD CONSTRAINT impersonate_imperson_impersonator_id_1ecfe8ce_fk_auth_user FOREIGN KEY (impersonator_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11135 (class 2606 OID 865788)
-- Name: items_addonitem_attributes items_addonitem_attr_addonitem_id_c2b7d6ca_fk_items_add; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitem_attributes
    ADD CONSTRAINT items_addonitem_attr_addonitem_id_c2b7d6ca_fk_items_add FOREIGN KEY (addonitem_id) REFERENCES public.items_addonitem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11136 (class 2606 OID 865793)
-- Name: items_addonitem_attributes items_addonitem_attr_addonitemattribute_i_8265106a_fk_items_add; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitem_attributes
    ADD CONSTRAINT items_addonitem_attr_addonitemattribute_i_8265106a_fk_items_add FOREIGN KEY (addonitemattribute_id) REFERENCES public.items_addonitemattribute(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11020 (class 2606 OID 865765)
-- Name: items_addonitem items_addonitem_brand_id_43df1f64_fk_brands_brand_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitem
    ADD CONSTRAINT items_addonitem_brand_id_43df1f64_fk_brands_brand_id FOREIGN KEY (brand_id) REFERENCES public.brands_brand(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11021 (class 2606 OID 865803)
-- Name: items_addonitempurchase items_addonitempurch_add_on_item_type_id_0cb618f5_fk_items_add; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitempurchase
    ADD CONSTRAINT items_addonitempurch_add_on_item_type_id_0cb618f5_fk_items_add FOREIGN KEY (add_on_item_type_id) REFERENCES public.items_addonitemstyletype(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11022 (class 2606 OID 865735)
-- Name: items_addonitempurchase items_addonitempurch_addon_item_id_f1ec3891_fk_items_add; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitempurchase
    ADD CONSTRAINT items_addonitempurch_addon_item_id_f1ec3891_fk_items_add FOREIGN KEY (addon_item_id) REFERENCES public.items_addonitem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11023 (class 2606 OID 197709)
-- Name: items_addonitempurchase items_addonitempurch_client_id_7e5effb2_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitempurchase
    ADD CONSTRAINT items_addonitempurch_client_id_7e5effb2_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11024 (class 2606 OID 197704)
-- Name: items_addonitempurchase items_addonitempurch_package_id_c2505d34_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitempurchase
    ADD CONSTRAINT items_addonitempurch_package_id_c2505d34_fk_packages_ FOREIGN KEY (package_id) REFERENCES public.packages_package(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11132 (class 2606 OID 865783)
-- Name: items_addonitemstylecolor items_addonitemstyle_add_on_item_id_54d43210_fk_items_add; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemstylecolor
    ADD CONSTRAINT items_addonitemstyle_add_on_item_id_54d43210_fk_items_add FOREIGN KEY (add_on_item_id) REFERENCES public.items_addonitem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11134 (class 2606 OID 865776)
-- Name: items_addonitemstylecolorimage items_addonitemstyle_add_on_item_style_co_332875bc_fk_items_add; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemstylecolorimage
    ADD CONSTRAINT items_addonitemstyle_add_on_item_style_co_332875bc_fk_items_add FOREIGN KEY (add_on_item_style_color_id) REFERENCES public.items_addonitemstylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11133 (class 2606 OID 865770)
-- Name: items_addonitemstyletype items_addonitemstyle_add_on_item_style_co_db469172_fk_items_add; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_addonitemstyletype
    ADD CONSTRAINT items_addonitemstyle_add_on_item_style_co_db469172_fk_items_add FOREIGN KEY (add_on_item_style_color_id) REFERENCES public.items_addonitemstylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11195 (class 2606 OID 5181694)
-- Name: items_checkoutrecommendation items_checkoutrecomm_slot_id_e4cc5e51_fk_items_che; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_checkoutrecommendation
    ADD CONSTRAINT items_checkoutrecomm_slot_id_e4cc5e51_fk_items_che FOREIGN KEY (slot_id) REFERENCES public.items_checkoutrecommendationslot(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11196 (class 2606 OID 5181699)
-- Name: items_checkoutrecommendation items_checkoutrecomm_style_color_id_493af1c9_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_checkoutrecommendation
    ADD CONSTRAINT items_checkoutrecomm_style_color_id_493af1c9_fk_items_sty FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11025 (class 2606 OID 197915)
-- Name: items_condition items_condition_condition_group_id_aa341906_fk_items_con; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_condition
    ADD CONSTRAINT items_condition_condition_group_id_aa341906_fk_items_con FOREIGN KEY (condition_group_id) REFERENCES public.items_conditiongroup(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11026 (class 2606 OID 197908)
-- Name: items_conditiongroup items_conditiongroup_style_color_section__12f657f5_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_conditiongroup
    ADD CONSTRAINT items_conditiongroup_style_color_section__12f657f5_fk_items_sty FOREIGN KEY (style_color_section_id) REFERENCES public.items_stylecolorsection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11243 (class 2606 OID 6001395)
-- Name: items_functionalissue items_functionalissu_qc_feedback_id_c9b181ad_fk_items_qcf; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_functionalissue
    ADD CONSTRAINT items_functionalissu_qc_feedback_id_c9b181ad_fk_items_qcf FOREIGN KEY (qc_feedback_id) REFERENCES public.items_qcfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10933 (class 2606 OID 6030130)
-- Name: items_item items_item_most_recent_rack_loc_14df04f7_fk_items_rac; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_most_recent_rack_loc_14df04f7_fk_items_rac FOREIGN KEY (most_recent_rack_location_id) REFERENCES public.items_racklocation(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10936 (class 2606 OID 5730179)
-- Name: items_item items_item_purchase_order_id_0b58c427_fk_purchaseo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_purchase_order_id_0b58c427_fk_purchaseo FOREIGN KEY (purchase_order_id) REFERENCES public.purchaseorders_purchaseorder(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10937 (class 2606 OID 2448672)
-- Name: items_item items_item_rack_location_id_fd35aaa9_fk_items_racklocation_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_rack_location_id_fd35aaa9_fk_items_racklocation_id FOREIGN KEY (rack_location_id) REFERENCES public.items_racklocation(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10932 (class 2606 OID 195684)
-- Name: items_item items_item_received_by_id_8ca2bbd5_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_received_by_id_8ca2bbd5_fk_auth_user_id FOREIGN KEY (received_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10931 (class 2606 OID 195679)
-- Name: items_item items_item_removed_by_id_58e1b750_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_removed_by_id_58e1b750_fk_auth_user_id FOREIGN KEY (removed_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10934 (class 2606 OID 197897)
-- Name: items_item items_item_retail_location_id_7d60f042_fk_locations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_retail_location_id_7d60f042_fk_locations FOREIGN KEY (retail_location_id) REFERENCES public.locations_pickuplocation(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10935 (class 2606 OID 198680)
-- Name: items_item items_item_type_id_53b9d478_fk_items_itemtype_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_item
    ADD CONSTRAINT items_item_type_id_53b9d478_fk_items_itemtype_id FOREIGN KEY (type_id) REFERENCES public.items_itemtype(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10941 (class 2606 OID 195555)
-- Name: items_itemevent items_itemevent_created_by_id_f37f6b5d_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemevent
    ADD CONSTRAINT items_itemevent_created_by_id_f37f6b5d_fk_auth_user_id FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10942 (class 2606 OID 195824)
-- Name: items_itemevent items_itemevent_item_id_6453a57d_fk_items_item_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemevent
    ADD CONSTRAINT items_itemevent_item_id_6453a57d_fk_items_item_id FOREIGN KEY (item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10943 (class 2606 OID 196546)
-- Name: items_itemfeedback items_itemfeedback_client_id_cef44008_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback
    ADD CONSTRAINT items_itemfeedback_client_id_cef44008_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10944 (class 2606 OID 195834)
-- Name: items_itemfeedback items_itemfeedback_item_id_eac2cac3_fk_items_item_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback
    ADD CONSTRAINT items_itemfeedback_item_id_eac2cac3_fk_items_item_id FOREIGN KEY (item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10945 (class 2606 OID 198675)
-- Name: items_itemfeedback items_itemfeedback_itemtype_id_b0556704_fk_items_itemtype_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback
    ADD CONSTRAINT items_itemfeedback_itemtype_id_b0556704_fk_items_itemtype_id FOREIGN KEY (itemtype_id) REFERENCES public.items_itemtype(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11148 (class 2606 OID 1298636)
-- Name: items_itemfeedback_system_tags items_itemfeedback_s_itemfeedback_id_2aa22fae_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback_system_tags
    ADD CONSTRAINT items_itemfeedback_s_itemfeedback_id_2aa22fae_fk_items_ite FOREIGN KEY (itemfeedback_id) REFERENCES public.items_itemfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11149 (class 2606 OID 1298641)
-- Name: items_itemfeedback_system_tags items_itemfeedback_s_systemtag_id_5d77934e_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedback_system_tags
    ADD CONSTRAINT items_itemfeedback_s_systemtag_id_5d77934e_fk_community FOREIGN KEY (systemtag_id) REFERENCES public.community_systemtag(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11027 (class 2606 OID 197066)
-- Name: items_itemfeedbackphoto items_itemfeedbackph_client_id_1cf3ece4_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedbackphoto
    ADD CONSTRAINT items_itemfeedbackph_client_id_1cf3ece4_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11028 (class 2606 OID 197056)
-- Name: items_itemfeedbackphoto items_itemfeedbackph_item_feedback_id_1205476b_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedbackphoto
    ADD CONSTRAINT items_itemfeedbackph_item_feedback_id_1205476b_fk_items_ite FOREIGN KEY (item_feedback_id) REFERENCES public.items_itemfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11157 (class 2606 OID 1489662)
-- Name: items_itemfeedbackrating items_itemfeedbackra_client_id_d556ecde_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedbackrating
    ADD CONSTRAINT items_itemfeedbackra_client_id_d556ecde_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11158 (class 2606 OID 1489667)
-- Name: items_itemfeedbackrating items_itemfeedbackra_item_feedback_id_145b9000_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemfeedbackrating
    ADD CONSTRAINT items_itemfeedbackra_item_feedback_id_145b9000_fk_items_ite FOREIGN KEY (item_feedback_id) REFERENCES public.items_itemfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11209 (class 2606 OID 5734341)
-- Name: items_itemsale_brands items_itemsale_brands_brand_id_62ab59f3_fk_brands_brand_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale_brands
    ADD CONSTRAINT items_itemsale_brands_brand_id_62ab59f3_fk_brands_brand_id FOREIGN KEY (brand_id) REFERENCES public.brands_brand(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11210 (class 2606 OID 5734336)
-- Name: items_itemsale_brands items_itemsale_brands_itemsale_id_3de1daa6_fk_items_itemsale_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale_brands
    ADD CONSTRAINT items_itemsale_brands_itemsale_id_3de1daa6_fk_items_itemsale_id FOREIGN KEY (itemsale_id) REFERENCES public.items_itemsale(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11271 (class 2606 OID 6015300)
-- Name: items_itemsale_eligible_plan_tiers items_itemsale_eligi_itemsale_id_0401d322_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale_eligible_plan_tiers
    ADD CONSTRAINT items_itemsale_eligi_itemsale_id_0401d322_fk_items_ite FOREIGN KEY (itemsale_id) REFERENCES public.items_itemsale(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11272 (class 2606 OID 6015305)
-- Name: items_itemsale_eligible_plan_tiers items_itemsale_eligi_plantier_id_dad833a9_fk_plans_pla; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsale_eligible_plan_tiers
    ADD CONSTRAINT items_itemsale_eligi_plantier_id_dad833a9_fk_plans_pla FOREIGN KEY (plantier_id) REFERENCES public.plans_plantier(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11211 (class 2606 OID 6011440)
-- Name: items_itemsalecategory items_itemsalecategory_brand_id_451af73a_fk_brands_brand_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsalecategory
    ADD CONSTRAINT items_itemsalecategory_brand_id_451af73a_fk_brands_brand_id FOREIGN KEY (brand_id) REFERENCES public.brands_brand(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11212 (class 2606 OID 5734348)
-- Name: items_itemsalecategory items_itemsalecategory_sale_id_98b0200a_fk_items_itemsale_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemsalecategory
    ADD CONSTRAINT items_itemsalecategory_sale_id_98b0200a_fk_items_itemsale_id FOREIGN KEY (sale_id) REFERENCES public.items_itemsale(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11226 (class 2606 OID 5749169)
-- Name: items_itemshopifyrecord items_itemshopifyrecord_item_id_0e5c373b_fk_items_item_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemshopifyrecord
    ADD CONSTRAINT items_itemshopifyrecord_item_id_0e5c373b_fk_items_item_id FOREIGN KEY (item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10938 (class 2606 OID 5732072)
-- Name: items_itemtype items_itemtype_style_color_id_2502d662_fk_items_stylecolor_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_itemtype
    ADD CONSTRAINT items_itemtype_style_color_id_2502d662_fk_items_stylecolor_id FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11242 (class 2606 OID 6001389)
-- Name: items_missingattachment items_missingattachm_qc_feedback_id_85d45729_fk_items_qcf; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_missingattachment
    ADD CONSTRAINT items_missingattachm_qc_feedback_id_85d45729_fk_items_qcf FOREIGN KEY (qc_feedback_id) REFERENCES public.items_qcfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11241 (class 2606 OID 6001383)
-- Name: items_odor items_odor_qc_feedback_id_e31f6100_fk_items_qcfeedback_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_odor
    ADD CONSTRAINT items_odor_qc_feedback_id_e31f6100_fk_items_qcfeedback_id FOREIGN KEY (qc_feedback_id) REFERENCES public.items_qcfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11150 (class 2606 OID 1708533)
-- Name: items_prebuystylecolor items_prebuystylecol_added_by_id_f55bd0af_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolor
    ADD CONSTRAINT items_prebuystylecol_added_by_id_f55bd0af_fk_clients_c FOREIGN KEY (added_by_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11154 (class 2606 OID 1381560)
-- Name: items_prebuystylecolorrating items_prebuystylecol_client_id_3fdc71a6_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorrating
    ADD CONSTRAINT items_prebuystylecol_client_id_3fdc71a6_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11155 (class 2606 OID 1381565)
-- Name: items_prebuystylecolorrating items_prebuystylecol_prebuy_style_color_i_ab78b921_fk_items_pre; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorrating
    ADD CONSTRAINT items_prebuystylecol_prebuy_style_color_i_ab78b921_fk_items_pre FOREIGN KEY (prebuy_style_color_id) REFERENCES public.items_prebuystylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11156 (class 2606 OID 1381572)
-- Name: items_prebuystylecolorimage items_prebuystylecol_prebuy_style_color_i_bc62fbbf_fk_items_pre; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorimage
    ADD CONSTRAINT items_prebuystylecol_prebuy_style_color_i_bc62fbbf_fk_items_pre FOREIGN KEY (prebuy_style_color_id) REFERENCES public.items_prebuystylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11225 (class 2606 OID 5748184)
-- Name: items_prebuystylecolorpdf items_prebuystylecol_prebuy_style_color_i_ffc6f1e7_fk_items_pre; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolorpdf
    ADD CONSTRAINT items_prebuystylecol_prebuy_style_color_i_ffc6f1e7_fk_items_pre FOREIGN KEY (prebuy_style_color_id) REFERENCES public.items_prebuystylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11151 (class 2606 OID 1381537)
-- Name: items_prebuystylecolor items_prebuystylecol_purchased_style_colo_6efe3b1b_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolor
    ADD CONSTRAINT items_prebuystylecol_purchased_style_colo_6efe3b1b_fk_items_sty FOREIGN KEY (purchased_style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11152 (class 2606 OID 1381532)
-- Name: items_prebuystylecolor items_prebuystylecolor_brand_id_ea22d1e5_fk_brands_brand_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolor
    ADD CONSTRAINT items_prebuystylecolor_brand_id_ea22d1e5_fk_brands_brand_id FOREIGN KEY (brand_id) REFERENCES public.brands_brand(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11153 (class 2606 OID 2448503)
-- Name: items_prebuystylecolor items_prebuystylecolor_vendor_id_1750d763_fk_brands_vendor_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_prebuystylecolor
    ADD CONSTRAINT items_prebuystylecolor_vendor_id_1750d763_fk_brands_vendor_id FOREIGN KEY (vendor_id) REFERENCES public.brands_vendor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11239 (class 2606 OID 6001371)
-- Name: items_qcfeedback items_qcfeedback_item_id_dd43b249_fk_items_item_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_qcfeedback
    ADD CONSTRAINT items_qcfeedback_item_id_dd43b249_fk_items_item_id FOREIGN KEY (item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11176 (class 2606 OID 5749050)
-- Name: items_rack items_rack_row_id_77ac726b_fk_items_row_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_rack
    ADD CONSTRAINT items_rack_row_id_77ac726b_fk_items_row_id FOREIGN KEY (row_id) REFERENCES public.items_row(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11177 (class 2606 OID 2448663)
-- Name: items_racklocation items_racklocation_rack_id_ee70c2c5_fk_items_rack_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_racklocation
    ADD CONSTRAINT items_racklocation_rack_id_ee70c2c5_fk_items_rack_id FOREIGN KEY (rack_id) REFERENCES public.items_rack(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11229 (class 2606 OID 5751093)
-- Name: items_sizeratingssummary items_sizeratingssum_style_color_id_42fafbf5_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_sizeratingssummary
    ADD CONSTRAINT items_sizeratingssum_style_color_id_42fafbf5_fk_items_sty FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11240 (class 2606 OID 6001377)
-- Name: items_stain items_stain_qc_feedback_id_315a7547_fk_items_qcfeedback_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stain
    ADD CONSTRAINT items_stain_qc_feedback_id_315a7547_fk_items_qcfeedback_id FOREIGN KEY (qc_feedback_id) REFERENCES public.items_qcfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10939 (class 2606 OID 197509)
-- Name: items_style items_style_brand_id_6052e8db_fk_brands_brand_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_style
    ADD CONSTRAINT items_style_brand_id_6052e8db_fk_brands_brand_id FOREIGN KEY (brand_id) REFERENCES public.brands_brand(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10940 (class 2606 OID 5732077)
-- Name: items_stylecolor items_stylecolor_style_id_849f44ac_fk_items_style_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolor
    ADD CONSTRAINT items_stylecolor_style_id_849f44ac_fk_items_style_id FOREIGN KEY (style_id) REFERENCES public.items_style(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11029 (class 2606 OID 197922)
-- Name: items_stylecolorcollection items_stylecolorcoll_created_by_id_fec86ed0_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection
    ADD CONSTRAINT items_stylecolorcoll_created_by_id_fec86ed0_fk_clients_c FOREIGN KEY (created_by_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11030 (class 2606 OID 197927)
-- Name: items_stylecolorcollection items_stylecolorcoll_style_color_section__d96431a1_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection
    ADD CONSTRAINT items_stylecolorcoll_style_color_section__d96431a1_fk_items_sty FOREIGN KEY (style_color_section_id) REFERENCES public.items_stylecolorsection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11031 (class 2606 OID 198093)
-- Name: items_stylecolorcollection_style_colors items_stylecolorcoll_stylecolor_id_93a6cb96_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_style_colors
    ADD CONSTRAINT items_stylecolorcoll_stylecolor_id_93a6cb96_fk_items_sty FOREIGN KEY (stylecolor_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11140 (class 2606 OID 1151648)
-- Name: items_stylecolorcollection_excluded_style_colors items_stylecolorcoll_stylecolor_id_a9461482_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_excluded_style_colors
    ADD CONSTRAINT items_stylecolorcoll_stylecolor_id_a9461482_fk_items_sty FOREIGN KEY (stylecolor_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11255 (class 2606 OID 6011637)
-- Name: items_stylecolorcollection_highlighted_style_colors items_stylecolorcoll_stylecolor_id_f245dbe7_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_highlighted_style_colors
    ADD CONSTRAINT items_stylecolorcoll_stylecolor_id_f245dbe7_fk_items_sty FOREIGN KEY (stylecolor_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11032 (class 2606 OID 198098)
-- Name: items_stylecolorcollection_style_colors items_stylecolorcoll_stylecolorcollection_7791a183_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_style_colors
    ADD CONSTRAINT items_stylecolorcoll_stylecolorcollection_7791a183_fk_items_sty FOREIGN KEY (stylecolorcollection_id) REFERENCES public.items_stylecolorcollection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11141 (class 2606 OID 1151643)
-- Name: items_stylecolorcollection_excluded_style_colors items_stylecolorcoll_stylecolorcollection_7f0f20c8_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_excluded_style_colors
    ADD CONSTRAINT items_stylecolorcoll_stylecolorcollection_7f0f20c8_fk_items_sty FOREIGN KEY (stylecolorcollection_id) REFERENCES public.items_stylecolorcollection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11256 (class 2606 OID 6011632)
-- Name: items_stylecolorcollection_highlighted_style_colors items_stylecolorcoll_stylecolorcollection_98457d52_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorcollection_highlighted_style_colors
    ADD CONSTRAINT items_stylecolorcoll_stylecolorcollection_98457d52_fk_items_sty FOREIGN KEY (stylecolorcollection_id) REFERENCES public.items_stylecolorcollection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10946 (class 2606 OID 196718)
-- Name: items_stylecolorimage items_stylecolorimag_style_color_id_a9c86a6d_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorimage
    ADD CONSTRAINT items_stylecolorimag_style_color_id_a9c86a6d_fk_items_sty FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10947 (class 2606 OID 196413)
-- Name: items_stylecolorlike items_stylecolorlike_client_id_eb0ed76f_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorlike
    ADD CONSTRAINT items_stylecolorlike_client_id_eb0ed76f_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 10948 (class 2606 OID 196695)
-- Name: items_stylecolorlike items_stylecolorlike_style_color_id_4d45adb0_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorlike
    ADD CONSTRAINT items_stylecolorlike_style_color_id_4d45adb0_fk_items_sty FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11033 (class 2606 OID 197722)
-- Name: items_stylecolorsection items_stylecolorsect_created_by_id_b469764e_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorsection
    ADD CONSTRAINT items_stylecolorsect_created_by_id_b469764e_fk_clients_c FOREIGN KEY (created_by_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11034 (class 2606 OID 3605394)
-- Name: items_stylecolorsection items_stylecolorsect_member_collection_id_e23daadd_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorsection
    ADD CONSTRAINT items_stylecolorsect_member_collection_id_e23daadd_fk_community FOREIGN KEY (member_collection_id) REFERENCES public.community_memberstylecolorcollection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11266 (class 2606 OID 6013249)
-- Name: items_stylecolorstats items_stylecolorstat_style_color_id_badbe475_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylecolorstats
    ADD CONSTRAINT items_stylecolorstat_style_color_id_badbe475_fk_items_sty FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11183 (class 2606 OID 4588216)
-- Name: items_stylematerial items_stylematerial_style_id_9b6e2535_fk_items_style_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylematerial
    ADD CONSTRAINT items_stylematerial_style_id_9b6e2535_fk_items_style_id FOREIGN KEY (style_id) REFERENCES public.items_style(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11282 (class 2606 OID 6017174)
-- Name: items_stylereviewfeedbackoccasion_feedbacks items_stylereviewfee_itemfeedback_id_745068e5_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewfeedbackoccasion_feedbacks
    ADD CONSTRAINT items_stylereviewfee_itemfeedback_id_745068e5_fk_items_ite FOREIGN KEY (itemfeedback_id) REFERENCES public.items_itemfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11280 (class 2606 OID 6017155)
-- Name: items_stylereviewfeedbackoccasion items_stylereviewfee_occasion_id_9f154fce_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewfeedbackoccasion
    ADD CONSTRAINT items_stylereviewfee_occasion_id_9f154fce_fk_items_sty FOREIGN KEY (occasion_id) REFERENCES public.items_stylereviewoccasion(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11281 (class 2606 OID 6017160)
-- Name: items_stylereviewfeedbackoccasion items_stylereviewfee_style_review_summary_4501aa60_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewfeedbackoccasion
    ADD CONSTRAINT items_stylereviewfee_style_review_summary_4501aa60_fk_items_sty FOREIGN KEY (style_review_summary_id) REFERENCES public.items_stylereviewssummary(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11283 (class 2606 OID 6017169)
-- Name: items_stylereviewfeedbackoccasion_feedbacks items_stylereviewfee_stylereviewfeedbacko_e4eed001_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewfeedbackoccasion_feedbacks
    ADD CONSTRAINT items_stylereviewfee_stylereviewfeedbacko_e4eed001_fk_items_sty FOREIGN KEY (stylereviewfeedbackoccasion_id) REFERENCES public.items_stylereviewfeedbackoccasion(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11277 (class 2606 OID 6017135)
-- Name: items_stylereviewssummaryattributes items_stylereviewssu_style_review_summary_5d50990a_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewssummaryattributes
    ADD CONSTRAINT items_stylereviewssu_style_review_summary_5d50990a_fk_items_sty FOREIGN KEY (style_review_summary_id) REFERENCES public.items_stylereviewssummary(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11278 (class 2606 OID 6017148)
-- Name: items_stylereviewssummaryattributes_attributes items_stylereviewssu_stylereviewattribute_9ec8e20b_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewssummaryattributes_attributes
    ADD CONSTRAINT items_stylereviewssu_stylereviewattribute_9ec8e20b_fk_items_sty FOREIGN KEY (stylereviewattribute_id) REFERENCES public.items_stylereviewattribute(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11279 (class 2606 OID 6017143)
-- Name: items_stylereviewssummaryattributes_attributes items_stylereviewssu_stylereviewssummarya_bac196b8_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewssummaryattributes_attributes
    ADD CONSTRAINT items_stylereviewssu_stylereviewssummarya_bac196b8_fk_items_sty FOREIGN KEY (stylereviewssummaryattributes_id) REFERENCES public.items_stylereviewssummaryattributes(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11273 (class 2606 OID 6017110)
-- Name: items_stylereviewssummary items_stylereviewssummary_style_id_ee74d91f_fk_items_style_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewssummary
    ADD CONSTRAINT items_stylereviewssummary_style_id_ee74d91f_fk_items_style_id FOREIGN KEY (style_id) REFERENCES public.items_style(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11275 (class 2606 OID 6017128)
-- Name: items_stylereviewsummaryqualityissue_feedbacks items_stylereviewsum_itemfeedback_id_719bd4b9_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewsummaryqualityissue_feedbacks
    ADD CONSTRAINT items_stylereviewsum_itemfeedback_id_719bd4b9_fk_items_ite FOREIGN KEY (itemfeedback_id) REFERENCES public.items_itemfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11274 (class 2606 OID 6017115)
-- Name: items_stylereviewsummaryqualityissue items_stylereviewsum_style_review_summary_d1ef1492_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewsummaryqualityissue
    ADD CONSTRAINT items_stylereviewsum_style_review_summary_d1ef1492_fk_items_sty FOREIGN KEY (style_review_summary_id) REFERENCES public.items_stylereviewssummary(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11276 (class 2606 OID 6017123)
-- Name: items_stylereviewsummaryqualityissue_feedbacks items_stylereviewsum_stylereviewsummaryqu_213577cd_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylereviewsummaryqualityissue_feedbacks
    ADD CONSTRAINT items_stylereviewsum_stylereviewsummaryqu_213577cd_fk_items_sty FOREIGN KEY (stylereviewsummaryqualityissue_id) REFERENCES public.items_stylereviewsummaryqualityissue(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11284 (class 2606 OID 6021237)
-- Name: items_stylingchatbothistory items_stylingchatbot_client_id_92f87e49_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbothistory
    ADD CONSTRAINT items_stylingchatbot_client_id_92f87e49_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11287 (class 2606 OID 6021257)
-- Name: items_stylingchatbothistoryrating items_stylingchatbot_history_id_89d433ef_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbothistoryrating
    ADD CONSTRAINT items_stylingchatbot_history_id_89d433ef_fk_items_sty FOREIGN KEY (history_id) REFERENCES public.items_stylingchatbothistory(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11285 (class 2606 OID 6021250)
-- Name: items_stylingchatbothistory_llm_recommendations items_stylingchatbot_stylecolor_id_68838611_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbothistory_llm_recommendations
    ADD CONSTRAINT items_stylingchatbot_stylecolor_id_68838611_fk_items_sty FOREIGN KEY (stylecolor_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11286 (class 2606 OID 6021245)
-- Name: items_stylingchatbothistory_llm_recommendations items_stylingchatbot_stylingchatbothistor_0d031a07_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.items_stylingchatbothistory_llm_recommendations
    ADD CONSTRAINT items_stylingchatbot_stylingchatbothistor_0d031a07_fk_items_sty FOREIGN KEY (stylingchatbothistory_id) REFERENCES public.items_stylingchatbothistory(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11220 (class 2606 OID 5746286)
-- Name: knox_authtoken knox_authtoken_user_id_e5a5d899_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.knox_authtoken
    ADD CONSTRAINT knox_authtoken_user_id_e5a5d899_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11035 (class 2606 OID 196610)
-- Name: locations_location locations_location_related_client_id_c1776c43_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_location
    ADD CONSTRAINT locations_location_related_client_id_c1776c43_fk_clients_c FOREIGN KEY (related_client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11179 (class 2606 OID 2569210)
-- Name: locations_pickuplocationkioskcheckin locations_pickuploca_client_id_8a00a5b2_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationkioskcheckin
    ADD CONSTRAINT locations_pickuploca_client_id_8a00a5b2_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11178 (class 2606 OID 2569204)
-- Name: locations_pickuplocationkiosk locations_pickuploca_pickup_location_id_6fbd5439_fk_locations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationkiosk
    ADD CONSTRAINT locations_pickuploca_pickup_location_id_6fbd5439_fk_locations FOREIGN KEY (pickup_location_id) REFERENCES public.locations_pickuplocation(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11198 (class 2606 OID 5406970)
-- Name: locations_pickuplocationtiming locations_pickuploca_pickup_location_id_a3e3bfce_fk_locations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationtiming
    ADD CONSTRAINT locations_pickuploca_pickup_location_id_a3e3bfce_fk_locations FOREIGN KEY (pickup_location_id) REFERENCES public.locations_pickuplocation(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11180 (class 2606 OID 2569215)
-- Name: locations_pickuplocationkioskcheckin locations_pickuploca_pickup_location_kios_688d2550_fk_locations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.locations_pickuplocationkioskcheckin
    ADD CONSTRAINT locations_pickuploca_pickup_location_kios_688d2550_fk_locations FOREIGN KEY (pickup_location_kiosk_id) REFERENCES public.locations_pickuplocationkiosk(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11224 (class 2606 OID 5746857)
-- Name: ops_opsevent ops_opsevent_user_id_c541d175_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ops_opsevent
    ADD CONSTRAINT ops_opsevent_user_id_c541d175_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11036 (class 2606 OID 196637)
-- Name: opz_stylisttask opz_stylisttask_client_id_020b820a_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.opz_stylisttask
    ADD CONSTRAINT opz_stylisttask_client_id_020b820a_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11037 (class 2606 OID 196293)
-- Name: opz_stylisttask opz_stylisttask_stylist_id_befe9603_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.opz_stylisttask
    ADD CONSTRAINT opz_stylisttask_stylist_id_befe9603_fk_auth_user_id FOREIGN KEY (stylist_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11038 (class 2606 OID 196954)
-- Name: orders_order orders_order_client_id_67117a15_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders_order
    ADD CONSTRAINT orders_order_client_id_67117a15_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11039 (class 2606 OID 197076)
-- Name: orders_orderitem orders_orderitem_item_id_0f65da43_fk_items_item_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders_orderitem
    ADD CONSTRAINT orders_orderitem_item_id_0f65da43_fk_items_item_id FOREIGN KEY (item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11040 (class 2606 OID 197081)
-- Name: orders_orderitem orders_orderitem_order_id_fe61a34d_fk_orders_order_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders_orderitem
    ADD CONSTRAINT orders_orderitem_order_id_fe61a34d_fk_orders_order_id FOREIGN KEY (order_id) REFERENCES public.orders_order(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11041 (class 2606 OID 944137)
-- Name: orders_orderitem orders_orderitem_package_id_94dbf1a4_fk_packages_package_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders_orderitem
    ADD CONSTRAINT orders_orderitem_package_id_94dbf1a4_fk_packages_package_id FOREIGN KEY (package_id) REFERENCES public.packages_package(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11270 (class 2606 OID 6014890)
-- Name: packages_fedexpickuprequest packages_fedexpickup_client_id_77ef541a_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_fedexpickuprequest
    ADD CONSTRAINT packages_fedexpickup_client_id_77ef541a_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11253 (class 2606 OID 6012466)
-- Name: packages_latereturncharge packages_latereturnc_client_id_894d6e46_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_latereturncharge
    ADD CONSTRAINT packages_latereturnc_client_id_894d6e46_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11197 (class 2606 OID 5221535)
-- Name: packages_outboundshippingoptionnoservicedate packages_outboundshi_outbound_shipping_op_5af75123_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_outboundshippingoptionnoservicedate
    ADD CONSTRAINT packages_outboundshi_outbound_shipping_op_5af75123_fk_packages_ FOREIGN KEY (outbound_shipping_option_id) REFERENCES public.packages_outboundshippingoption(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11053 (class 2606 OID 6011601)
-- Name: packages_package packages_package_batch_id_48dfb765_fk_packages_packagebatch_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_batch_id_48dfb765_fk_packages_packagebatch_id FOREIGN KEY (batch_id) REFERENCES public.packages_packagebatch(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11051 (class 2606 OID 6000468)
-- Name: packages_package packages_package_calculated_outbound__add3f728_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_calculated_outbound__add3f728_fk_packages_ FOREIGN KEY (calculated_outbound_shipping_choice_id) REFERENCES public.packages_calculatedoutboundshippingoption(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11046 (class 2606 OID 196558)
-- Name: packages_package packages_package_client_id_3382c585_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_client_id_3382c585_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11057 (class 2606 OID 195284)
-- Name: packages_package_items packages_package_ite_item_feedback_id_122093f7_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items
    ADD CONSTRAINT packages_package_ite_item_feedback_id_122093f7_fk_items_ite FOREIGN KEY (item_feedback_id) REFERENCES public.items_itemfeedback(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11061 (class 2606 OID 6010881)
-- Name: packages_package_items packages_package_ite_late_return_charge_i_82684976_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items
    ADD CONSTRAINT packages_package_ite_late_return_charge_i_82684976_fk_packages_ FOREIGN KEY (late_return_charge_id) REFERENCES public.packages_latereturncharge(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11257 (class 2606 OID 6012487)
-- Name: packages_package_items_late_return_charges packages_package_ite_latereturncharge_id_72dac72c_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items_late_return_charges
    ADD CONSTRAINT packages_package_ite_latereturncharge_id_72dac72c_fk_packages_ FOREIGN KEY (latereturncharge_id) REFERENCES public.packages_latereturncharge(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11055 (class 2606 OID 195313)
-- Name: packages_package_items packages_package_ite_package_id_e3307e7a_fk_packages_package_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items
    ADD CONSTRAINT packages_package_ite_package_id_e3307e7a_fk_packages_package_id FOREIGN KEY (package_id) REFERENCES public.packages_package(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11258 (class 2606 OID 6012482)
-- Name: packages_package_items_late_return_charges packages_package_ite_packageitem_id_8d88a9be_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items_late_return_charges
    ADD CONSTRAINT packages_package_ite_packageitem_id_8d88a9be_fk_packages_ FOREIGN KEY (packageitem_id) REFERENCES public.packages_package_items(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11059 (class 2606 OID 197313)
-- Name: packages_package_items packages_package_ite_source_look_id_ca316941_fk_community; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items
    ADD CONSTRAINT packages_package_ite_source_look_id_ca316941_fk_community FOREIGN KEY (source_look_id) REFERENCES public.community_look(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11060 (class 2606 OID 197733)
-- Name: packages_package_items packages_package_ite_source_section_id_631b6d94_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items
    ADD CONSTRAINT packages_package_ite_source_section_id_631b6d94_fk_items_sty FOREIGN KEY (source_section_id) REFERENCES public.items_stylecolorsection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11058 (class 2606 OID 195829)
-- Name: packages_package_items packages_package_items_item_id_c37709cd_fk_items_item_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items
    ADD CONSTRAINT packages_package_items_item_id_c37709cd_fk_items_item_id FOREIGN KEY (item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11056 (class 2606 OID 195588)
-- Name: packages_package_items packages_package_items_source_user_id_bf3dcd9f_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package_items
    ADD CONSTRAINT packages_package_items_source_user_id_bf3dcd9f_fk_auth_user_id FOREIGN KEY (source_user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11043 (class 2606 OID 195598)
-- Name: packages_package packages_package_labeled_by_id_ac66c6f9_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_labeled_by_id_ac66c6f9_fk_auth_user_id FOREIGN KEY (labeled_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11050 (class 2606 OID 1887544)
-- Name: packages_package packages_package_outbound_shipping_ch_46fe04a7_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_outbound_shipping_ch_46fe04a7_fk_packages_ FOREIGN KEY (outbound_shipping_choice_id) REFERENCES public.packages_outboundshippingoption(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11048 (class 2606 OID 197892)
-- Name: packages_package packages_package_pickup_location_over_ae5b1000_fk_locations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_pickup_location_over_ae5b1000_fk_locations FOREIGN KEY (pickup_location_override_id) REFERENCES public.locations_pickuplocation(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11047 (class 2606 OID 197887)
-- Name: packages_package packages_package_processed_pickup_loc_36d44902_fk_locations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_processed_pickup_loc_36d44902_fk_locations FOREIGN KEY (processed_pickup_location_id) REFERENCES public.locations_pickuplocation(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11042 (class 2606 OID 195593)
-- Name: packages_package packages_package_processing_by_id_10556bbc_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_processing_by_id_10556bbc_fk_auth_user_id FOREIGN KEY (processing_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11054 (class 2606 OID 5736306)
-- Name: packages_package packages_package_reusable_bag_id_2922e9a2_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_reusable_bag_id_2922e9a2_fk_packages_ FOREIGN KEY (reusable_bag_id) REFERENCES public.packages_reusablebag(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11044 (class 2606 OID 195603)
-- Name: packages_package packages_package_shipped_by_id_a7bf7705_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_shipped_by_id_a7bf7705_fk_auth_user_id FOREIGN KEY (shipped_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11045 (class 2606 OID 196313)
-- Name: packages_package packages_package_shipped_to_location__29a99def_fk_locations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_shipped_to_location__29a99def_fk_locations FOREIGN KEY (shipped_to_location_id) REFERENCES public.locations_location(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11049 (class 2606 OID 6005365)
-- Name: packages_package packages_package_stylist_id_7719d167_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_stylist_id_7719d167_fk_auth_user_id FOREIGN KEY (stylist_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11052 (class 2606 OID 6003710)
-- Name: packages_package packages_package_validated_by_id_0763e86e_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_package
    ADD CONSTRAINT packages_package_validated_by_id_0763e86e_fk_auth_user_id FOREIGN KEY (validated_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11254 (class 2606 OID 6011606)
-- Name: packages_packagebatch packages_packagebatch_picker_id_10482f7d_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packagebatch
    ADD CONSTRAINT packages_packagebatch_picker_id_10482f7d_fk_auth_user_id FOREIGN KEY (picker_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11062 (class 2606 OID 197520)
-- Name: packages_packagegift packages_packagegift_client_id_651affd2_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packagegift
    ADD CONSTRAINT packages_packagegift_client_id_651affd2_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11063 (class 2606 OID 197515)
-- Name: packages_packagegift packages_packagegift_package_id_d4fe958f_fk_packages_package_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packagegift
    ADD CONSTRAINT packages_packagegift_package_id_d4fe958f_fk_packages_package_id FOREIGN KEY (package_id) REFERENCES public.packages_package(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11186 (class 2606 OID 4826879)
-- Name: packages_packageitemreplacement packages_packageitem_bonus_item_id_e953762c_fk_plans_bon; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemreplacement
    ADD CONSTRAINT packages_packageitem_bonus_item_id_e953762c_fk_plans_bon FOREIGN KEY (bonus_item_id) REFERENCES public.plans_bonusitem(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11187 (class 2606 OID 4826884)
-- Name: packages_packageitemreplacement packages_packageitem_client_id_3e3f02fd_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemreplacement
    ADD CONSTRAINT packages_packageitem_client_id_3e3f02fd_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11188 (class 2606 OID 4826889)
-- Name: packages_packageitemreplacement packages_packageitem_created_by_id_d48e8b68_fk_auth_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemreplacement
    ADD CONSTRAINT packages_packageitem_created_by_id_d48e8b68_fk_auth_user FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11217 (class 2606 OID 5741309)
-- Name: packages_packageitemsurvey packages_packageitem_package_item_id_b3185f9c_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurvey
    ADD CONSTRAINT packages_packageitem_package_item_id_b3185f9c_fk_packages_ FOREIGN KEY (package_item_id) REFERENCES public.packages_package_items(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11216 (class 2606 OID 5741303)
-- Name: packages_packageitemsurveysecondarychoice packages_packageitem_primary_choice_id_996f6286_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurveysecondarychoice
    ADD CONSTRAINT packages_packageitem_primary_choice_id_996f6286_fk_packages_ FOREIGN KEY (primary_choice_id) REFERENCES public.packages_packageitemsurveyprimarychoice(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11218 (class 2606 OID 5741314)
-- Name: packages_packageitemsurvey packages_packageitem_primary_choice_id_9aa3954e_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurvey
    ADD CONSTRAINT packages_packageitem_primary_choice_id_9aa3954e_fk_packages_ FOREIGN KEY (primary_choice_id) REFERENCES public.packages_packageitemsurveyprimarychoice(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11189 (class 2606 OID 4826894)
-- Name: packages_packageitemreplacement packages_packageitem_replaced_item_id_961a1541_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemreplacement
    ADD CONSTRAINT packages_packageitem_replaced_item_id_961a1541_fk_items_ite FOREIGN KEY (replaced_item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11190 (class 2606 OID 4826899)
-- Name: packages_packageitemreplacement packages_packageitem_replacement_package__cc49c86a_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemreplacement
    ADD CONSTRAINT packages_packageitem_replacement_package__cc49c86a_fk_packages_ FOREIGN KEY (replacement_package_item_id) REFERENCES public.packages_package_items(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11219 (class 2606 OID 5741319)
-- Name: packages_packageitemsurvey packages_packageitem_secondary_choice_id_09b21cf2_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packageitemsurvey
    ADD CONSTRAINT packages_packageitem_secondary_choice_id_09b21cf2_fk_packages_ FOREIGN KEY (secondary_choice_id) REFERENCES public.packages_packageitemsurveysecondarychoice(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11232 (class 2606 OID 5752725)
-- Name: packages_packinglistrequest packages_packinglistrequest_user_id_b17e0367_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_packinglistrequest
    ADD CONSTRAINT packages_packinglistrequest_user_id_b17e0367_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11064 (class 2606 OID 196642)
-- Name: packages_returnpackage packages_returnpacka_client_id_f811b003_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_returnpackage
    ADD CONSTRAINT packages_returnpacka_client_id_f811b003_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11066 (class 2606 OID 196807)
-- Name: packages_returnpackageitem packages_returnpacka_return_package_id_0e3914e3_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_returnpackageitem
    ADD CONSTRAINT packages_returnpacka_return_package_id_0e3914e3_fk_packages_ FOREIGN KEY (return_package_id) REFERENCES public.packages_returnpackage(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11067 (class 2606 OID 196802)
-- Name: packages_returnpackageitem packages_returnpacka_return_package_item__a1db57de_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_returnpackageitem
    ADD CONSTRAINT packages_returnpacka_return_package_item__a1db57de_fk_packages_ FOREIGN KEY (return_package_item_id) REFERENCES public.packages_package_items(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11065 (class 2606 OID 196041)
-- Name: packages_returnpackage packages_returnpackage_received_by_id_dad23740_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_returnpackage
    ADD CONSTRAINT packages_returnpackage_received_by_id_dad23740_fk_auth_user_id FOREIGN KEY (received_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11214 (class 2606 OID 5736312)
-- Name: packages_reusablebagevent packages_reusablebag_created_by_id_172f3713_fk_auth_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_reusablebagevent
    ADD CONSTRAINT packages_reusablebag_created_by_id_172f3713_fk_auth_user FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11215 (class 2606 OID 5736317)
-- Name: packages_reusablebagevent packages_reusablebag_reusable_bag_id_a05c2b19_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.packages_reusablebagevent
    ADD CONSTRAINT packages_reusablebag_reusable_bag_id_a05c2b19_fk_packages_ FOREIGN KEY (reusable_bag_id) REFERENCES public.packages_reusablebag(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11068 (class 2606 OID 197038)
-- Name: plans_bonusitem plans_bonusitem_awarded_by_id_30dd05e9_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_bonusitem
    ADD CONSTRAINT plans_bonusitem_awarded_by_id_30dd05e9_fk_auth_user_id FOREIGN KEY (awarded_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11069 (class 2606 OID 197043)
-- Name: plans_bonusitem plans_bonusitem_client_id_17244622_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_bonusitem
    ADD CONSTRAINT plans_bonusitem_client_id_17244622_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11070 (class 2606 OID 197033)
-- Name: plans_bonusitem plans_bonusitem_consumed_by_package__4ef3fd3a_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_bonusitem
    ADD CONSTRAINT plans_bonusitem_consumed_by_package__4ef3fd3a_fk_packages_ FOREIGN KEY (consumed_by_package_id) REFERENCES public.packages_package(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11206 (class 2606 OID 5732855)
-- Name: plans_cancelooccharge plans_cancelooccharg_client_id_57a2ac2b_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelooccharge
    ADD CONSTRAINT plans_cancelooccharg_client_id_57a2ac2b_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11207 (class 2606 OID 5732860)
-- Name: plans_cancelooccharge plans_cancelooccharg_package_item_id_1b8b8136_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelooccharge
    ADD CONSTRAINT plans_cancelooccharg_package_item_id_1b8b8136_fk_packages_ FOREIGN KEY (package_item_id) REFERENCES public.packages_package_items(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11208 (class 2606 OID 5732865)
-- Name: plans_cancelooccharge plans_cancelooccharg_subscription_id_7c1214c7_fk_plans_sub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelooccharge
    ADD CONSTRAINT plans_cancelooccharg_subscription_id_7c1214c7_fk_plans_sub FOREIGN KEY (subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11137 (class 2606 OID 5735950)
-- Name: plans_cancelreason plans_cancelreason_reason_choice_primar_31f4ab9b_fk_plans_can; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreason
    ADD CONSTRAINT plans_cancelreason_reason_choice_primar_31f4ab9b_fk_plans_can FOREIGN KEY (reason_choice_primary_id) REFERENCES public.plans_cancelreasonprimary(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11138 (class 2606 OID 5735945)
-- Name: plans_cancelreason plans_cancelreason_reason_choice_second_7a728d60_fk_plans_can; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreason
    ADD CONSTRAINT plans_cancelreason_reason_choice_second_7a728d60_fk_plans_can FOREIGN KEY (reason_choice_secondary_id) REFERENCES public.plans_cancelreasonsecondary(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11139 (class 2606 OID 974888)
-- Name: plans_cancelreason plans_cancelreason_subscription_id_4dc33e64_fk_plans_sub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreason
    ADD CONSTRAINT plans_cancelreason_subscription_id_4dc33e64_fk_plans_sub FOREIGN KEY (subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11213 (class 2606 OID 5735125)
-- Name: plans_cancelreasonsecondary plans_cancelreasonse_primary_reason_id_59e03ad8_fk_plans_can; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_cancelreasonsecondary
    ADD CONSTRAINT plans_cancelreasonse_primary_reason_id_59e03ad8_fk_plans_can FOREIGN KEY (primary_reason_id) REFERENCES public.plans_cancelreasonprimary(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11173 (class 2606 OID 3113585)
-- Name: plans_creditbalanceadjustmentevent plans_creditbalancea_client_id_c8f9e2f7_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_creditbalanceadjustmentevent
    ADD CONSTRAINT plans_creditbalancea_client_id_c8f9e2f7_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11174 (class 2606 OID 2394326)
-- Name: plans_creditbalanceadjustmentevent plans_creditbalancea_created_by_id_8ed58c82_fk_auth_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_creditbalanceadjustmentevent
    ADD CONSTRAINT plans_creditbalancea_created_by_id_8ed58c82_fk_auth_user FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11175 (class 2606 OID 3113579)
-- Name: plans_creditbalanceadjustmentevent plans_creditbalancea_subscription_id_988c82f9_fk_plans_sub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_creditbalanceadjustmentevent
    ADD CONSTRAINT plans_creditbalancea_subscription_id_988c82f9_fk_plans_sub FOREIGN KEY (subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11142 (class 2606 OID 1154989)
-- Name: plans_leadsource plans_leadsource_subscription_id_72b2542c_fk_plans_sub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_leadsource
    ADD CONSTRAINT plans_leadsource_subscription_id_72b2542c_fk_plans_sub FOREIGN KEY (subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11071 (class 2606 OID 5736405)
-- Name: plans_payment plans_payment_promotion_id_ef76aeae_fk_promotions_promotion_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_payment
    ADD CONSTRAINT plans_payment_promotion_id_ef76aeae_fk_promotions_promotion_id FOREIGN KEY (promotion_id) REFERENCES public.promotions_promotion(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11072 (class 2606 OID 196348)
-- Name: plans_payment plans_payment_subscription_id_80a643e6_fk_plans_subscription_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_payment
    ADD CONSTRAINT plans_payment_subscription_id_80a643e6_fk_plans_subscription_id FOREIGN KEY (subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11075 (class 2606 OID 6014897)
-- Name: plans_plan plans_plan_default_promo_id_befd17a0_fk_promotions_promotion_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_default_promo_id_befd17a0_fk_promotions_promotion_id FOREIGN KEY (default_promo_id) REFERENCES public.promotions_promotion(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11073 (class 2606 OID 422343)
-- Name: plans_plan plans_plan_default_rejoin_promo_ef1569e0_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_default_rejoin_promo_ef1569e0_fk_promotion FOREIGN KEY (default_rejoin_promo_id) REFERENCES public.promotions_promotion(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11074 (class 2606 OID 6012997)
-- Name: plans_plan plans_plan_tier_id_75867d42_fk_plans_plantier_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_tier_id_75867d42_fk_plans_plantier_id FOREIGN KEY (tier_id) REFERENCES public.plans_plantier(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11230 (class 2606 OID 6001591)
-- Name: plans_planprice plans_planprice_base_monthly_plan_pr_0ca4f84c_fk_plans_pla; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planprice
    ADD CONSTRAINT plans_planprice_base_monthly_plan_pr_0ca4f84c_fk_plans_pla FOREIGN KEY (base_monthly_plan_price_id) REFERENCES public.plans_planprice(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11231 (class 2606 OID 5751528)
-- Name: plans_planprice plans_planprice_plan_id_d54837a1_fk_plans_plan_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planprice
    ADD CONSTRAINT plans_planprice_plan_id_d54837a1_fk_plans_plan_id FOREIGN KEY (plan_id) REFERENCES public.plans_plan(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11267 (class 2606 OID 6014343)
-- Name: plans_planpriceupdate plans_planpriceupdat_from_price_id_50930a04_fk_plans_pla; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planpriceupdate
    ADD CONSTRAINT plans_planpriceupdat_from_price_id_50930a04_fk_plans_pla FOREIGN KEY (from_price_id) REFERENCES public.plans_planprice(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11268 (class 2606 OID 6014348)
-- Name: plans_planpriceupdate plans_planpriceupdat_to_price_id_2b8c3723_fk_plans_pla; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planpriceupdate
    ADD CONSTRAINT plans_planpriceupdat_to_price_id_2b8c3723_fk_plans_pla FOREIGN KEY (to_price_id) REFERENCES public.plans_planprice(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11076 (class 2606 OID 197349)
-- Name: plans_planshipment plans_planshipment_awarded_by_id_05157cb3_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planshipment
    ADD CONSTRAINT plans_planshipment_awarded_by_id_05157cb3_fk_auth_user_id FOREIGN KEY (awarded_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11077 (class 2606 OID 197354)
-- Name: plans_planshipment plans_planshipment_client_id_c9a1f91c_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planshipment
    ADD CONSTRAINT plans_planshipment_client_id_c9a1f91c_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11078 (class 2606 OID 339267)
-- Name: plans_planshipment plans_planshipment_consumed_by_id_a8505bd7_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planshipment
    ADD CONSTRAINT plans_planshipment_consumed_by_id_a8505bd7_fk_packages_ FOREIGN KEY (consumed_by_id) REFERENCES public.packages_package(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11079 (class 2606 OID 435323)
-- Name: plans_planshipment plans_planshipment_subscription_id_5a2db647_fk_plans_sub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_planshipment
    ADD CONSTRAINT plans_planshipment_subscription_id_5a2db647_fk_plans_sub FOREIGN KEY (subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11263 (class 2606 OID 6013033)
-- Name: plans_plantierpermission_tiers plans_plantierpermis_plantier_id_22f42320_fk_plans_pla; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantierpermission_tiers
    ADD CONSTRAINT plans_plantierpermis_plantier_id_22f42320_fk_plans_pla FOREIGN KEY (plantier_id) REFERENCES public.plans_plantier(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11264 (class 2606 OID 6013028)
-- Name: plans_plantierpermission_tiers plans_plantierpermis_plantierpermission_i_451c0975_fk_plans_pla; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantierpermission_tiers
    ADD CONSTRAINT plans_plantierpermis_plantierpermission_i_451c0975_fk_plans_pla FOREIGN KEY (plantierpermission_id) REFERENCES public.plans_plantierpermission(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11261 (class 2606 OID 6013014)
-- Name: plans_plantiersale plans_plantiersale_sale_id_a80595b2_fk_items_itemsale_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantiersale
    ADD CONSTRAINT plans_plantiersale_sale_id_a80595b2_fk_items_itemsale_id FOREIGN KEY (sale_id) REFERENCES public.items_itemsale(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11262 (class 2606 OID 6013019)
-- Name: plans_plantiersale plans_plantiersale_tier_id_98f07cc4_fk_plans_plantier_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantiersale
    ADD CONSTRAINT plans_plantiersale_tier_id_98f07cc4_fk_plans_plantier_id FOREIGN KEY (tier_id) REFERENCES public.plans_plantier(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11259 (class 2606 OID 6013002)
-- Name: plans_plantiershippingoption plans_plantiershippi_outbound_shipping_op_b45b2fb6_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantiershippingoption
    ADD CONSTRAINT plans_plantiershippi_outbound_shipping_op_b45b2fb6_fk_packages_ FOREIGN KEY (outbound_shipping_option_id) REFERENCES public.packages_outboundshippingoption(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11260 (class 2606 OID 6013007)
-- Name: plans_plantiershippingoption plans_plantiershippi_tier_id_9831b6ff_fk_plans_pla; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_plantiershippingoption
    ADD CONSTRAINT plans_plantiershippi_tier_id_9831b6ff_fk_plans_pla FOREIGN KEY (tier_id) REFERENCES public.plans_plantier(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11080 (class 2606 OID 197008)
-- Name: plans_stripeorder plans_stripeorder_client_id_09f9fd40_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripeorder
    ADD CONSTRAINT plans_stripeorder_client_id_09f9fd40_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11081 (class 2606 OID 197013)
-- Name: plans_stripeorder plans_stripeorder_subscription_id_13fe9ef6_fk_plans_sub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripeorder
    ADD CONSTRAINT plans_stripeorder_subscription_id_13fe9ef6_fk_plans_sub FOREIGN KEY (subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11082 (class 2606 OID 197024)
-- Name: plans_stripeorderitem plans_stripeorderite_order_id_989e8ae9_fk_plans_str; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripeorderitem
    ADD CONSTRAINT plans_stripeorderite_order_id_989e8ae9_fk_plans_str FOREIGN KEY (order_id) REFERENCES public.plans_stripeorder(stripe_order_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11083 (class 2606 OID 196568)
-- Name: plans_stripewebhookevent plans_stripewebhooke_client_id_e849bd46_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_stripewebhookevent
    ADD CONSTRAINT plans_stripewebhooke_client_id_e849bd46_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11084 (class 2606 OID 196337)
-- Name: plans_subscription plans_subscrip_promotion_id_3d068f5b_fk_promotions_promotion_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscription
    ADD CONSTRAINT plans_subscrip_promotion_id_3d068f5b_fk_promotions_promotion_id FOREIGN KEY (promotion_id) REFERENCES public.promotions_promotion(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11085 (class 2606 OID 196356)
-- Name: plans_subscription plans_subscripti_successor_id_3b583fcc_fk_plans_subscription_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscription
    ADD CONSTRAINT plans_subscripti_successor_id_3b583fcc_fk_plans_subscription_id FOREIGN KEY (successor_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11086 (class 2606 OID 196620)
-- Name: plans_subscription plans_subscription_client_id_58120091_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscription
    ADD CONSTRAINT plans_subscription_client_id_58120091_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11087 (class 2606 OID 5751516)
-- Name: plans_subscription plans_subscription_plan_price_id_2ff30245_fk_plans_planprice_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscription
    ADD CONSTRAINT plans_subscription_plan_price_id_2ff30245_fk_plans_planprice_id FOREIGN KEY (plan_price_id) REFERENCES public.plans_planprice(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11088 (class 2606 OID 196666)
-- Name: plans_subscriptionstatusevent plans_subscriptionst_created_by_id_67868dbf_fk_auth_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscriptionstatusevent
    ADD CONSTRAINT plans_subscriptionst_created_by_id_67868dbf_fk_auth_user FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11089 (class 2606 OID 196671)
-- Name: plans_subscriptionstatusevent plans_subscriptionst_subscription_id_a3b9ec3f_fk_plans_sub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscriptionstatusevent
    ADD CONSTRAINT plans_subscriptionst_subscription_id_a3b9ec3f_fk_plans_sub FOREIGN KEY (subscription_id) REFERENCES public.plans_subscription(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11090 (class 2606 OID 2394321)
-- Name: plans_subscriptionstatusevent plans_subscriptionstatusevent_plan_id_5fcd0e98_fk_plans_plan_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plans_subscriptionstatusevent
    ADD CONSTRAINT plans_subscriptionstatusevent_plan_id_5fcd0e98_fk_plans_plan_id FOREIGN KEY (plan_id) REFERENCES public.plans_plan(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11095 (class 2606 OID 196632)
-- Name: promotions_promotion promotion_referral_client_id_d7baa57a_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion
    ADD CONSTRAINT promotion_referral_client_id_d7baa57a_fk_clients_client_user_id FOREIGN KEY (referral_client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11250 (class 2606 OID 6007824)
-- Name: promotions_genericcontentblockimage promotions_genericco_block_id_1c54758e_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_genericcontentblockimage
    ADD CONSTRAINT promotions_genericco_block_id_1c54758e_fk_promotion FOREIGN KEY (block_id) REFERENCES public.promotions_genericcontentblock(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11249 (class 2606 OID 6007819)
-- Name: promotions_genericcontentblock promotions_genericco_section_id_bcabc88f_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_genericcontentblock
    ADD CONSTRAINT promotions_genericco_section_id_bcabc88f_fk_promotion FOREIGN KEY (section_id) REFERENCES public.promotions_genericcontentsection(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11244 (class 2606 OID 6003636)
-- Name: promotions_giftcard promotions_giftcard_activated_by_id_399ba952_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcard
    ADD CONSTRAINT promotions_giftcard_activated_by_id_399ba952_fk_clients_c FOREIGN KEY (activated_by_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11245 (class 2606 OID 6011236)
-- Name: promotions_giftcard promotions_giftcard_awarded_by_id_95905e6b_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcard
    ADD CONSTRAINT promotions_giftcard_awarded_by_id_95905e6b_fk_auth_user_id FOREIGN KEY (awarded_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11246 (class 2606 OID 6003631)
-- Name: promotions_giftcard promotions_giftcard_buyer_id_e973f39a_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcard
    ADD CONSTRAINT promotions_giftcard_buyer_id_e973f39a_fk_promotion FOREIGN KEY (buyer_id) REFERENCES public.promotions_giftcardbuyer(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11248 (class 2606 OID 6003649)
-- Name: promotions_giftcardbuyer promotions_giftcardb_client_id_481e166c_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcardbuyer
    ADD CONSTRAINT promotions_giftcardb_client_id_481e166c_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11247 (class 2606 OID 6003643)
-- Name: promotions_giftcardtransaction promotions_giftcardt_gift_card_id_5141adbc_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_giftcardtransaction
    ADD CONSTRAINT promotions_giftcardt_gift_card_id_5141adbc_fk_promotion FOREIGN KEY (gift_card_id) REFERENCES public.promotions_giftcard(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11093 (class 2606 OID 197382)
-- Name: promotions_itempromotion promotions_itempromo_client_id_25384c5b_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itempromotion
    ADD CONSTRAINT promotions_itempromo_client_id_25384c5b_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11092 (class 2606 OID 197377)
-- Name: promotions_itempromotion promotions_itempromo_item_purchased_id_a87aab66_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itempromotion
    ADD CONSTRAINT promotions_itempromo_item_purchased_id_a87aab66_fk_items_ite FOREIGN KEY (item_purchased_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11091 (class 2606 OID 197372)
-- Name: promotions_itempromotion promotions_itempromotion_awarded_by_id_7f7844a5_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itempromotion
    ADD CONSTRAINT promotions_itempromotion_awarded_by_id_7f7844a5_fk_auth_user_id FOREIGN KEY (awarded_by_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11094 (class 2606 OID 6008080)
-- Name: promotions_itempromotion promotions_itempromotion_for_item_id_5bbf9b2f_fk_items_item_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itempromotion
    ADD CONSTRAINT promotions_itempromotion_for_item_id_5bbf9b2f_fk_items_item_id FOREIGN KEY (for_item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11192 (class 2606 OID 4959949)
-- Name: promotions_itemsalepromotionpurchase promotions_itemsalep_client_id_953fc065_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itemsalepromotionpurchase
    ADD CONSTRAINT promotions_itemsalep_client_id_953fc065_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11193 (class 2606 OID 4959954)
-- Name: promotions_itemsalepromotionpurchase promotions_itemsalep_item_id_7d855f2c_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itemsalepromotionpurchase
    ADD CONSTRAINT promotions_itemsalep_item_id_7d855f2c_fk_items_ite FOREIGN KEY (item_id) REFERENCES public.items_item(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11194 (class 2606 OID 4959959)
-- Name: promotions_itemsalepromotionpurchase promotions_itemsalep_item_sale_promotion__dc93f1f0_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itemsalepromotionpurchase
    ADD CONSTRAINT promotions_itemsalep_item_sale_promotion__dc93f1f0_fk_promotion FOREIGN KEY (item_sale_promotion_id) REFERENCES public.promotions_itemsalepromotion(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11191 (class 2606 OID 4959942)
-- Name: promotions_itemsalepromotion promotions_itemsalep_sale_id_67c6d0d3_fk_items_ite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_itemsalepromotion
    ADD CONSTRAINT promotions_itemsalep_sale_id_67c6d0d3_fk_items_ite FOREIGN KEY (sale_id) REFERENCES public.items_itemsale(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11096 (class 2606 OID 197763)
-- Name: promotions_promotion promotions_promotion_base_plan_id_937c84bb_fk_plans_plan_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion
    ADD CONSTRAINT promotions_promotion_base_plan_id_937c84bb_fk_plans_plan_id FOREIGN KEY (base_plan_id) REFERENCES public.plans_plan(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11098 (class 2606 OID 197947)
-- Name: promotions_promotion_plans promotions_promotion_plans_plan_id_0db00fe5_fk_plans_plan_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion_plans
    ADD CONSTRAINT promotions_promotion_plans_plan_id_0db00fe5_fk_plans_plan_id FOREIGN KEY (plan_id) REFERENCES public.plans_plan(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11099 (class 2606 OID 197942)
-- Name: promotions_promotion_plans promotions_promotion_promotion_id_c6261cd9_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion_plans
    ADD CONSTRAINT promotions_promotion_promotion_id_c6261cd9_fk_promotion FOREIGN KEY (promotion_id) REFERENCES public.promotions_promotion(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11097 (class 2606 OID 198120)
-- Name: promotions_promotion promotions_promotion_stripe_coupon_id_78ad4c10_fk_promotion; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.promotions_promotion
    ADD CONSTRAINT promotions_promotion_stripe_coupon_id_78ad4c10_fk_promotion FOREIGN KEY (stripe_coupon_id) REFERENCES public.promotions_stripecoupon(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11227 (class 2606 OID 5749451)
-- Name: purchaseorders_purchaseordernote purchaseorders_purch_purchase_order_id_ac116369_fk_purchaseo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseordernote
    ADD CONSTRAINT purchaseorders_purch_purchase_order_id_ac116369_fk_purchaseo FOREIGN KEY (purchase_order_id) REFERENCES public.purchaseorders_purchaseorder(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11205 (class 2606 OID 5730171)
-- Name: purchaseorders_purchaseordershipment purchaseorders_purch_purchase_order_id_e693926a_fk_purchaseo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseordershipment
    ADD CONSTRAINT purchaseorders_purch_purchase_order_id_e693926a_fk_purchaseo FOREIGN KEY (purchase_order_id) REFERENCES public.purchaseorders_purchaseorder(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11228 (class 2606 OID 5749456)
-- Name: purchaseorders_purchaseordernote purchaseorders_purch_user_id_cd0a8daf_fk_auth_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseordernote
    ADD CONSTRAINT purchaseorders_purch_user_id_cd0a8daf_fk_auth_user FOREIGN KEY (user_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11202 (class 2606 OID 5730161)
-- Name: purchaseorders_purchaseorder purchaseorders_purch_vendor_id_3598b723_fk_brands_ve; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseorder
    ADD CONSTRAINT purchaseorders_purch_vendor_id_3598b723_fk_brands_ve FOREIGN KEY (vendor_id) REFERENCES public.brands_vendor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11203 (class 2606 OID 5730151)
-- Name: purchaseorders_purchaseorder purchaseorders_purchaseorder_buyer_id_eba79103_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseorder
    ADD CONSTRAINT purchaseorders_purchaseorder_buyer_id_eba79103_fk_auth_user_id FOREIGN KEY (buyer_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11204 (class 2606 OID 5730156)
-- Name: purchaseorders_purchaseorder purchaseorders_purchaseorder_tagger_id_d41287eb_fk_auth_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchaseorders_purchaseorder
    ADD CONSTRAINT purchaseorders_purchaseorder_tagger_id_d41287eb_fk_auth_user_id FOREIGN KEY (tagger_id) REFERENCES public.auth_user(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11100 (class 2606 OID 196102)
-- Name: scores_fitscore scores_fitscore_client_id_876df4d3_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scores_fitscore
    ADD CONSTRAINT scores_fitscore_client_id_876df4d3_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11101 (class 2606 OID 198238)
-- Name: scores_fitscore scores_fitscore_itemtype_id_a04ac344_fk_items_itemtype_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scores_fitscore
    ADD CONSTRAINT scores_fitscore_itemtype_id_a04ac344_fk_items_itemtype_id FOREIGN KEY (itemtype_id) REFERENCES public.items_itemtype(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11102 (class 2606 OID 195775)
-- Name: scores_score scores_score_client_id_3fac579b_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scores_score
    ADD CONSTRAINT scores_score_client_id_3fac579b_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11103 (class 2606 OID 196420)
-- Name: scores_score scores_score_itemtype_id_66c57c61_fk_items_itemtype_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scores_score
    ADD CONSTRAINT scores_score_itemtype_id_66c57c61_fk_items_itemtype_id FOREIGN KEY (itemtype_id) REFERENCES public.items_itemtype(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11236 (class 2606 OID 5761190)
-- Name: silk_profile_queries silk_profile_queries_profile_id_a3d76db8_fk_silk_profile_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_profile_queries
    ADD CONSTRAINT silk_profile_queries_profile_id_a3d76db8_fk_silk_profile_id FOREIGN KEY (profile_id) REFERENCES public.silk_profile(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11237 (class 2606 OID 5761195)
-- Name: silk_profile_queries silk_profile_queries_sqlquery_id_155df455_fk_silk_sqlquery_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_profile_queries
    ADD CONSTRAINT silk_profile_queries_sqlquery_id_155df455_fk_silk_sqlquery_id FOREIGN KEY (sqlquery_id) REFERENCES public.silk_sqlquery(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11233 (class 2606 OID 5761163)
-- Name: silk_profile silk_profile_request_id_7b81bd69_fk_silk_request_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_profile
    ADD CONSTRAINT silk_profile_request_id_7b81bd69_fk_silk_request_id FOREIGN KEY (request_id) REFERENCES public.silk_request(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11234 (class 2606 OID 5761174)
-- Name: silk_response silk_response_request_id_1e8e2776_fk_silk_request_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_response
    ADD CONSTRAINT silk_response_request_id_1e8e2776_fk_silk_request_id FOREIGN KEY (request_id) REFERENCES public.silk_request(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11235 (class 2606 OID 5761181)
-- Name: silk_sqlquery silk_sqlquery_request_id_6f8f0527_fk_silk_request_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.silk_sqlquery
    ADD CONSTRAINT silk_sqlquery_request_id_6f8f0527_fk_silk_request_id FOREIGN KEY (request_id) REFERENCES public.silk_request(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11184 (class 2606 OID 4674474)
-- Name: styleprofiles_clientstylistcasenote styleprofiles_client_client_id_53fac234_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_clientstylistcasenote
    ADD CONSTRAINT styleprofiles_client_client_id_53fac234_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11185 (class 2606 OID 4674479)
-- Name: styleprofiles_clientstylistcasenote styleprofiles_client_package_id_a647f681_fk_packages_; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_clientstylistcasenote
    ADD CONSTRAINT styleprofiles_client_package_id_a647f681_fk_packages_ FOREIGN KEY (package_id) REFERENCES public.packages_package(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11131 (class 2606 OID 786459)
-- Name: styleprofiles_signupreason styleprofiles_signup_client_id_afdd72e8_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_signupreason
    ADD CONSTRAINT styleprofiles_signup_client_id_afdd72e8_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11269 (class 2606 OID 6014731)
-- Name: styleprofiles_signupevent styleprofiles_signup_style_profile_id_9d4ddff8_fk_styleprof; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_signupevent
    ADD CONSTRAINT styleprofiles_signup_style_profile_id_9d4ddff8_fk_styleprof FOREIGN KEY (style_profile_id) REFERENCES public.styleprofiles_styleprofile(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11104 (class 2606 OID 196593)
-- Name: styleprofiles_styleprofile styleprofiles_styl_client_id_e0a6b83f_fk_clients_client_user_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofile
    ADD CONSTRAINT styleprofiles_styl_client_id_e0a6b83f_fk_clients_client_user_id FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11143 (class 2606 OID 1202827)
-- Name: styleprofiles_stylecolorclusteritems styleprofiles_stylec_annotator_id_f65f434c_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusteritems
    ADD CONSTRAINT styleprofiles_stylec_annotator_id_f65f434c_fk_clients_c FOREIGN KEY (annotator_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11129 (class 2606 OID 786447)
-- Name: styleprofiles_stylecolorclusterlikes styleprofiles_stylec_client_id_809d8ac6_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusterlikes
    ADD CONSTRAINT styleprofiles_stylec_client_id_809d8ac6_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11130 (class 2606 OID 786452)
-- Name: styleprofiles_stylecolorclusterlikes styleprofiles_stylec_cluster_id_407c9601_fk_styleprof; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusterlikes
    ADD CONSTRAINT styleprofiles_stylec_cluster_id_407c9601_fk_styleprof FOREIGN KEY (cluster_id) REFERENCES public.styleprofiles_stylecolorcluster(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11144 (class 2606 OID 1202832)
-- Name: styleprofiles_stylecolorclusteritems styleprofiles_stylec_cluster_id_bba87936_fk_styleprof; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusteritems
    ADD CONSTRAINT styleprofiles_stylec_cluster_id_bba87936_fk_styleprof FOREIGN KEY (cluster_id) REFERENCES public.styleprofiles_stylecolorcluster(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11145 (class 2606 OID 1202837)
-- Name: styleprofiles_stylecolorclusteritems styleprofiles_stylec_style_color_id_57a571ee_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_stylecolorclusteritems
    ADD CONSTRAINT styleprofiles_stylec_style_color_id_57a571ee_fk_items_sty FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11105 (class 2606 OID 196481)
-- Name: styleprofiles_styleprofilelikes styleprofiles_stylep_client_id_d2e690e6_fk_clients_c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofilelikes
    ADD CONSTRAINT styleprofiles_stylep_client_id_d2e690e6_fk_clients_c FOREIGN KEY (client_id) REFERENCES public.clients_client(user_id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11106 (class 2606 OID 196712)
-- Name: styleprofiles_styleprofilelikes styleprofiles_stylep_style_color_id_73c0f2ed_fk_items_sty; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofilelikes
    ADD CONSTRAINT styleprofiles_stylep_style_color_id_73c0f2ed_fk_items_sty FOREIGN KEY (style_color_id) REFERENCES public.items_stylecolor(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11265 (class 2606 OID 6013141)
-- Name: styleprofiles_styleprofileavoid styleprofiles_stylep_style_profile_id_4190057f_fk_styleprof; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofileavoid
    ADD CONSTRAINT styleprofiles_stylep_style_profile_id_4190057f_fk_styleprof FOREIGN KEY (style_profile_id) REFERENCES public.styleprofiles_styleprofile(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11107 (class 2606 OID 195674)
-- Name: styleprofiles_styleprofilesize styleprofiles_stylep_style_profile_id_c08ef1d2_fk_styleprof; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.styleprofiles_styleprofilesize
    ADD CONSTRAINT styleprofiles_stylep_style_profile_id_c08ef1d2_fk_styleprof FOREIGN KEY (style_profile_id) REFERENCES public.styleprofiles_styleprofile(id) DEFERRABLE INITIALLY DEFERRED;


--
-- TOC entry 11147 (class 2606 OID 1234739)
-- Name: task_events task_events_task_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_events
    ADD CONSTRAINT task_events_task_id_fkey FOREIGN KEY (task_id) REFERENCES public.tasks(id);


--
-- TOC entry 11146 (class 2606 OID 1234726)
-- Name: task_parameters task_parameters_task_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_parameters
    ADD CONSTRAINT task_parameters_task_id_fkey FOREIGN KEY (task_id) REFERENCES public.tasks(id);


-- Completed on 2025-08-04 16:31:18 PDT

--
-- PostgreSQL database dump complete
--

