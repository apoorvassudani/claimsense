--
-- PostgreSQL database dump
--

\restrict R8O9fZvUcEWTImQIVVBeIfdlgyqGY7VJUOVbEUeQPiXRt9kfMOOCJfzn80H9pvP

-- Dumped from database version 16.16 (Debian 16.16-1.pgdg13+1)
-- Dumped by pg_dump version 16.16 (Debian 16.16-1.pgdg13+1)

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ai_runs; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.ai_runs (
    run_id character varying(36) NOT NULL,
    claim_id integer NOT NULL,
    document_id integer,
    task character varying(20) NOT NULL,
    trace_id character varying(32) NOT NULL,
    model_id character varying(80) NOT NULL,
    prompt_version character varying(20) NOT NULL,
    status character varying(10) NOT NULL,
    latency_ms integer,
    error_type character varying(40),
    input_tokens integer,
    output_tokens integer,
    created_at timestamp with time zone NOT NULL,
    CONSTRAINT ck_run_status CHECK (((status)::text = ANY ((ARRAY['RUNNING'::character varying, 'SUCCESS'::character varying, 'FAILED'::character varying])::text[])))
);


ALTER TABLE public.ai_runs OWNER TO claimsense;

--
-- Name: audit_events; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.audit_events (
    audit_id integer NOT NULL,
    actor_code character varying(20) NOT NULL,
    entity_type character varying(30) NOT NULL,
    entity_id character varying(40) NOT NULL,
    action character varying(40) NOT NULL,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.audit_events OWNER TO claimsense;

--
-- Name: audit_events_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.audit_events_audit_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.audit_events_audit_id_seq OWNER TO claimsense;

--
-- Name: audit_events_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.audit_events_audit_id_seq OWNED BY public.audit_events.audit_id;


--
-- Name: claimants; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.claimants (
    claimant_id integer NOT NULL,
    claimant_code character varying(20) NOT NULL,
    full_name character varying(100) NOT NULL,
    phone character varying(20) NOT NULL,
    address character varying(200) NOT NULL,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.claimants OWNER TO claimsense;

--
-- Name: claimants_claimant_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.claimants_claimant_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.claimants_claimant_id_seq OWNER TO claimsense;

--
-- Name: claimants_claimant_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.claimants_claimant_id_seq OWNED BY public.claimants.claimant_id;


--
-- Name: claims; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.claims (
    claim_id integer NOT NULL,
    claim_number character varying(30) NOT NULL,
    policy_id integer NOT NULL,
    claimant_id integer NOT NULL,
    claim_type character varying(20) NOT NULL,
    incident_date date NOT NULL,
    reported_date date NOT NULL,
    claimed_amount numeric(12,2) NOT NULL,
    description text NOT NULL,
    status character varying(20) NOT NULL,
    risk_score integer,
    risk_level character varying(10),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT ck_claim_amount CHECK ((claimed_amount > (0)::numeric)),
    CONSTRAINT ck_claim_status CHECK (((status)::text = ANY ((ARRAY['SUBMITTED'::character varying, 'VALIDATED'::character varying, 'NEEDS_REVIEW'::character varying, 'CLEARED'::character varying, 'ESCALATED'::character varying, 'INFO_REQUESTED'::character varying])::text[])))
);


ALTER TABLE public.claims OWNER TO claimsense;

--
-- Name: claims_claim_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.claims_claim_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.claims_claim_id_seq OWNER TO claimsense;

--
-- Name: claims_claim_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.claims_claim_id_seq OWNED BY public.claims.claim_id;


--
-- Name: documents; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.documents (
    document_id integer NOT NULL,
    claim_id integer NOT NULL,
    doc_type character varying(20) NOT NULL,
    filename character varying(200) NOT NULL,
    sha256 character varying(64) NOT NULL,
    text_content text NOT NULL,
    ocr_engine character varying(80),
    uploaded_at timestamp with time zone NOT NULL,
    CONSTRAINT ck_doc_type CHECK (((doc_type)::text = ANY ((ARRAY['CLAIM_FORM'::character varying, 'INVOICE'::character varying, 'POLICE_REPORT'::character varying, 'MEDICAL_BILL'::character varying, 'OTHER'::character varying])::text[])))
);


ALTER TABLE public.documents OWNER TO claimsense;

--
-- Name: documents_document_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.documents_document_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.documents_document_id_seq OWNER TO claimsense;

--
-- Name: documents_document_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.documents_document_id_seq OWNED BY public.documents.document_id;


--
-- Name: extractions; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.extractions (
    extraction_id integer NOT NULL,
    document_id integer NOT NULL,
    run_id character varying(36) NOT NULL,
    fields json NOT NULL,
    is_valid boolean NOT NULL,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.extractions OWNER TO claimsense;

--
-- Name: extractions_extraction_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.extractions_extraction_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.extractions_extraction_id_seq OWNER TO claimsense;

--
-- Name: extractions_extraction_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.extractions_extraction_id_seq OWNED BY public.extractions.extraction_id;


--
-- Name: graph_edges; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.graph_edges (
    edge_id integer NOT NULL,
    src_node_id integer NOT NULL,
    dst_node_id integer NOT NULL,
    relation character varying(30) NOT NULL,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.graph_edges OWNER TO claimsense;

--
-- Name: graph_edges_edge_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.graph_edges_edge_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.graph_edges_edge_id_seq OWNER TO claimsense;

--
-- Name: graph_edges_edge_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.graph_edges_edge_id_seq OWNED BY public.graph_edges.edge_id;


--
-- Name: graph_nodes; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.graph_nodes (
    node_id integer NOT NULL,
    node_type character varying(20) NOT NULL,
    node_key character varying(200) NOT NULL,
    label character varying(200) NOT NULL
);


ALTER TABLE public.graph_nodes OWNER TO claimsense;

--
-- Name: graph_nodes_node_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.graph_nodes_node_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.graph_nodes_node_id_seq OWNER TO claimsense;

--
-- Name: graph_nodes_node_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.graph_nodes_node_id_seq OWNED BY public.graph_nodes.node_id;


--
-- Name: policies; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.policies (
    policy_id integer NOT NULL,
    policy_number character varying(30) NOT NULL,
    holder_code character varying(20) NOT NULL,
    product_type character varying(20) NOT NULL,
    sum_insured numeric(12,2) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    created_at timestamp with time zone NOT NULL,
    CONSTRAINT ck_policy_dates CHECK ((end_date > start_date)),
    CONSTRAINT ck_policy_product CHECK (((product_type)::text = ANY ((ARRAY['MOTOR'::character varying, 'HEALTH'::character varying, 'PROPERTY'::character varying])::text[])))
);


ALTER TABLE public.policies OWNER TO claimsense;

--
-- Name: policies_policy_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.policies_policy_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.policies_policy_id_seq OWNER TO claimsense;

--
-- Name: policies_policy_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.policies_policy_id_seq OWNED BY public.policies.policy_id;


--
-- Name: reviewer_summaries; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.reviewer_summaries (
    summary_id integer NOT NULL,
    claim_id integer NOT NULL,
    run_id character varying(36) NOT NULL,
    findings_signature character varying(64) NOT NULL,
    summary text NOT NULL,
    next_steps json NOT NULL,
    citations json NOT NULL,
    clauses json NOT NULL,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.reviewer_summaries OWNER TO claimsense;

--
-- Name: reviewer_summaries_summary_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.reviewer_summaries_summary_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.reviewer_summaries_summary_id_seq OWNER TO claimsense;

--
-- Name: reviewer_summaries_summary_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.reviewer_summaries_summary_id_seq OWNED BY public.reviewer_summaries.summary_id;


--
-- Name: reviews; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.reviews (
    review_id integer NOT NULL,
    claim_id integer NOT NULL,
    run_id character varying(36),
    reviewer_code character varying(20) NOT NULL,
    decision character varying(20) NOT NULL,
    ai_helpful boolean,
    comment text NOT NULL,
    reviewed_at timestamp with time zone NOT NULL,
    CONSTRAINT ck_review CHECK (((decision)::text = ANY ((ARRAY['CLEAR'::character varying, 'ESCALATE'::character varying, 'REQUEST_INFO'::character varying])::text[])))
);


ALTER TABLE public.reviews OWNER TO claimsense;

--
-- Name: reviews_review_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.reviews_review_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.reviews_review_id_seq OWNER TO claimsense;

--
-- Name: reviews_review_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.reviews_review_id_seq OWNED BY public.reviews.review_id;


--
-- Name: trace_events; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.trace_events (
    event_id integer NOT NULL,
    trace_id character varying(32) NOT NULL,
    run_id character varying(36),
    span_name character varying(60) NOT NULL,
    started_at timestamp with time zone NOT NULL,
    duration_ms integer NOT NULL,
    status character varying(10) NOT NULL,
    error_category character varying(40)
);


ALTER TABLE public.trace_events OWNER TO claimsense;

--
-- Name: trace_events_event_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.trace_events_event_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.trace_events_event_id_seq OWNER TO claimsense;

--
-- Name: trace_events_event_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.trace_events_event_id_seq OWNED BY public.trace_events.event_id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    username character varying(20) NOT NULL,
    full_name character varying(100) NOT NULL,
    role character varying(10) NOT NULL,
    password_hash character varying(200) NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    CONSTRAINT ck_user_role CHECK (((role)::text = ANY ((ARRAY['INTAKE'::character varying, 'REVIEWER'::character varying, 'ADMIN'::character varying])::text[])))
);


ALTER TABLE public.users OWNER TO claimsense;

--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_user_id_seq OWNER TO claimsense;

--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: validation_findings; Type: TABLE; Schema: public; Owner: claimsense
--

CREATE TABLE public.validation_findings (
    finding_id integer NOT NULL,
    claim_id integer NOT NULL,
    rule_code character varying(40) NOT NULL,
    severity character varying(10) NOT NULL,
    message character varying(300) NOT NULL,
    evidence json NOT NULL,
    created_at timestamp with time zone NOT NULL,
    CONSTRAINT ck_finding_sev CHECK (((severity)::text = ANY ((ARRAY['LOW'::character varying, 'MEDIUM'::character varying, 'HIGH'::character varying])::text[])))
);


ALTER TABLE public.validation_findings OWNER TO claimsense;

--
-- Name: validation_findings_finding_id_seq; Type: SEQUENCE; Schema: public; Owner: claimsense
--

CREATE SEQUENCE public.validation_findings_finding_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.validation_findings_finding_id_seq OWNER TO claimsense;

--
-- Name: validation_findings_finding_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claimsense
--

ALTER SEQUENCE public.validation_findings_finding_id_seq OWNED BY public.validation_findings.finding_id;


--
-- Name: audit_events audit_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.audit_events ALTER COLUMN audit_id SET DEFAULT nextval('public.audit_events_audit_id_seq'::regclass);


--
-- Name: claimants claimant_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.claimants ALTER COLUMN claimant_id SET DEFAULT nextval('public.claimants_claimant_id_seq'::regclass);


--
-- Name: claims claim_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.claims ALTER COLUMN claim_id SET DEFAULT nextval('public.claims_claim_id_seq'::regclass);


--
-- Name: documents document_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.documents ALTER COLUMN document_id SET DEFAULT nextval('public.documents_document_id_seq'::regclass);


--
-- Name: extractions extraction_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.extractions ALTER COLUMN extraction_id SET DEFAULT nextval('public.extractions_extraction_id_seq'::regclass);


--
-- Name: graph_edges edge_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.graph_edges ALTER COLUMN edge_id SET DEFAULT nextval('public.graph_edges_edge_id_seq'::regclass);


--
-- Name: graph_nodes node_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.graph_nodes ALTER COLUMN node_id SET DEFAULT nextval('public.graph_nodes_node_id_seq'::regclass);


--
-- Name: policies policy_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.policies ALTER COLUMN policy_id SET DEFAULT nextval('public.policies_policy_id_seq'::regclass);


--
-- Name: reviewer_summaries summary_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.reviewer_summaries ALTER COLUMN summary_id SET DEFAULT nextval('public.reviewer_summaries_summary_id_seq'::regclass);


--
-- Name: reviews review_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.reviews ALTER COLUMN review_id SET DEFAULT nextval('public.reviews_review_id_seq'::regclass);


--
-- Name: trace_events event_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.trace_events ALTER COLUMN event_id SET DEFAULT nextval('public.trace_events_event_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Name: validation_findings finding_id; Type: DEFAULT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.validation_findings ALTER COLUMN finding_id SET DEFAULT nextval('public.validation_findings_finding_id_seq'::regclass);


--
-- Data for Name: ai_runs; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.ai_runs (run_id, claim_id, document_id, task, trace_id, model_id, prompt_version, status, latency_ms, error_type, input_tokens, output_tokens, created_at) FROM stdin;
05cffaa9-7375-4400-99d2-758d8deb7935	1	1	EXTRACTION	a103ba3c679f04b116433ca38f3f93ec	mock:offline-extractor	extract-v3	FAILED	2	timeout	\N	\N	2026-11-24 19:21:43.170211+00
e1b6b466-4b0c-4179-b832-6c1d145170c4	1	2	EXTRACTION	a103ba3c679f04b116433ca38f3f93ec	mock:offline-extractor	extract-v3	FAILED	0	timeout	\N	\N	2026-11-24 19:21:43.181456+00
1683442f-81c2-4413-8f43-1e1fd1dcec22	1	1	EXTRACTION	c858fa036ac491f6d867c98bdacdd5ba	mock:offline-extractor	extract-v3	SUCCESS	2	\N	\N	\N	2026-11-24 19:21:43.223333+00
77d69635-6128-4586-bfff-5a9c78beb7bd	1	2	EXTRACTION	c858fa036ac491f6d867c98bdacdd5ba	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.233419+00
32b40bc4-794d-4378-8e6a-1d5d0b6f2c76	2	3	EXTRACTION	63ccdce86fe1e8804c0618c7a9e10097	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.26371+00
817013ac-1e1f-475d-ad86-f092c4b98887	2	4	EXTRACTION	63ccdce86fe1e8804c0618c7a9e10097	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.270631+00
a67a24d3-d8db-4896-92dc-72dcb1f19bc9	3	5	EXTRACTION	0d018e297ceaf4fc37e1c39c95383e1b	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.306598+00
a59cae7b-8c73-475b-920d-1ebf1675df69	3	6	EXTRACTION	0d018e297ceaf4fc37e1c39c95383e1b	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.313346+00
d269c7da-0c85-4445-954b-fe5504740111	3	7	EXTRACTION	0d018e297ceaf4fc37e1c39c95383e1b	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.320017+00
38bd7f19-0df9-4325-a325-3f9276e9789f	4	8	EXTRACTION	a18fc56278378c905eee09f23582ca36	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:43.760623+00
168c7a4f-1913-4a2f-9cd5-52978000ec8c	4	9	EXTRACTION	a18fc56278378c905eee09f23582ca36	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.767325+00
6e0d4c44-bf8c-494d-b7fd-80bab03cd2ff	5	10	EXTRACTION	acb1fbffa87faf12ece4a5f3bd6b72e1	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.801451+00
03dfee86-7e81-4cec-9e41-5aef83659783	5	11	EXTRACTION	acb1fbffa87faf12ece4a5f3bd6b72e1	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.807502+00
a9c02dfb-a3ad-46a5-a7b0-8475f72b5e7e	5	12	EXTRACTION	acb1fbffa87faf12ece4a5f3bd6b72e1	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:43.813711+00
cd9c7b8d-6435-49f9-b05b-7f9e9c4f68ab	6	13	EXTRACTION	8e4d01828e4099f9c5ff3442bbea3828	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:44.166934+00
303e99a6-2727-43ec-be94-6c1624499058	6	14	EXTRACTION	8e4d01828e4099f9c5ff3442bbea3828	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.173356+00
6bfc51fd-70e6-4357-b0fb-ca9a699aea82	7	15	EXTRACTION	7d4760385d58868f3d1ef3833756fed4	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:44.502717+00
c46bd84c-0ba0-4a06-be1e-61a6ff8dfe32	7	16	EXTRACTION	7d4760385d58868f3d1ef3833756fed4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.509708+00
a1dc3183-2739-4b4f-81d4-4884c63fd716	8	17	EXTRACTION	45a3ade29c48d14771bfb7d0461894b9	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.540284+00
2b009b83-7fbd-41df-ace3-78a9ffdbf27d	8	18	EXTRACTION	45a3ade29c48d14771bfb7d0461894b9	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.546244+00
2e2ca20e-3f26-4020-9c89-edf5e3c094d4	8	19	EXTRACTION	45a3ade29c48d14771bfb7d0461894b9	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.55245+00
1297dcca-f6d0-4683-9b79-f0271834c052	9	20	EXTRACTION	6a105378c0ba72477c70251ceb2e10d7	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:44.588857+00
711e16b3-9744-44f9-81fe-1c5ee891acf1	9	21	EXTRACTION	6a105378c0ba72477c70251ceb2e10d7	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.595129+00
5789e8ae-6c3a-4933-af58-02dd47c886f5	10	22	EXTRACTION	45f06b0696e893fbeb78b6f420832d3d	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:44.624569+00
f4e88c74-b55f-40d9-8170-ecc2daa1c7bd	10	23	EXTRACTION	45f06b0696e893fbeb78b6f420832d3d	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.63083+00
6923c59b-ac8a-4f1a-bb87-a0f8170eb1ed	10	24	EXTRACTION	45f06b0696e893fbeb78b6f420832d3d	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.636754+00
08dacd85-2708-4e93-bcca-4b25f7882282	11	25	EXTRACTION	a6a2c9848a9823170074e044bcdd1c88	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.671535+00
f7511254-ac2c-4e5c-a1b5-73184feca4bb	11	26	EXTRACTION	a6a2c9848a9823170074e044bcdd1c88	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.679869+00
bcf83b4f-35ba-41e1-bfb6-4af6474b638b	11	27	EXTRACTION	a6a2c9848a9823170074e044bcdd1c88	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.686265+00
88c4ed46-0080-499e-95b2-25051b307bcf	12	28	EXTRACTION	e10194000e913163660348398fcd86f0	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.721071+00
cb725cf5-7690-46d1-a09b-09d96d175578	12	29	EXTRACTION	e10194000e913163660348398fcd86f0	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.727365+00
7069cc4c-0033-44d6-857c-14f7acfe7f48	13	30	EXTRACTION	5b13c8229b55282fcc0c3b5a5e1ff0a2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.757158+00
c71dc9e6-b954-4f78-aacf-93d938bd6adf	13	31	EXTRACTION	5b13c8229b55282fcc0c3b5a5e1ff0a2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.762947+00
eb3dccdf-56e9-4e50-a59e-52472afd85a0	14	32	EXTRACTION	22b461a549103a0d711a3cf292bc4d10	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.793949+00
b3a84792-82d2-4ed1-b974-77b6e2c05d6c	14	33	EXTRACTION	22b461a549103a0d711a3cf292bc4d10	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.799929+00
5387f58c-c793-468e-919c-60f6b07c5629	15	34	EXTRACTION	e54aaf113f8d37be7c31ba7876a7cc5a	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:44.830969+00
f2c64027-38c3-457f-befb-44271edda22b	16	35	EXTRACTION	5e7eb7e9c5e7c71f685c24bc45aa8ab9	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.225182+00
7ee4d9e7-7a4d-4ac6-b3e9-22e26ca123dc	16	36	EXTRACTION	5e7eb7e9c5e7c71f685c24bc45aa8ab9	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.234705+00
5849155b-a50b-4e06-b786-7eb35800fdd9	16	37	EXTRACTION	5e7eb7e9c5e7c71f685c24bc45aa8ab9	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.241393+00
2387a3a8-1a78-4d3c-a465-5ea971a31fe1	17	38	EXTRACTION	9ee9ebad4c882a0213a9e12f9163a548	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.278059+00
518376e6-396b-4844-95f0-bee13cb6aa65	17	39	EXTRACTION	9ee9ebad4c882a0213a9e12f9163a548	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.284274+00
771bc4af-f132-4e87-b0b0-8c2027ae6058	17	40	EXTRACTION	9ee9ebad4c882a0213a9e12f9163a548	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.290169+00
a58b2b01-bd83-415b-b863-0b04afec2fe9	18	41	EXTRACTION	76f76608a62261acdfa30d8d6375a245	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.325267+00
8828429e-2ea3-4845-83fd-dae6a079c3e2	18	42	EXTRACTION	76f76608a62261acdfa30d8d6375a245	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.331273+00
7eab15b9-0c77-4dd0-935d-d9ff77a9cb45	19	43	EXTRACTION	3f3e8f36a01cedfe5825e2143972b541	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.361899+00
7f5bb251-1b2a-469f-92a0-0aff5cc6ef6f	19	44	EXTRACTION	3f3e8f36a01cedfe5825e2143972b541	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.36787+00
730d700d-087e-4289-a8ff-bd139781215e	19	45	EXTRACTION	3f3e8f36a01cedfe5825e2143972b541	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.37372+00
f9bc1d7b-ecd5-43b7-a7e0-bdbdd9bba860	20	46	EXTRACTION	6b1115509cd1f9d058448aba62427a32	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.40852+00
7a6ce461-6931-42e2-a60f-3761abe76c88	20	47	EXTRACTION	6b1115509cd1f9d058448aba62427a32	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.414475+00
96154e27-d416-458a-8f04-f60ac3944421	21	48	EXTRACTION	92626cb2c6da82362fbea4ea5565c0c4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.867863+00
af4cec20-fa17-434f-bd8f-fcfaaa148d50	21	49	EXTRACTION	92626cb2c6da82362fbea4ea5565c0c4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.873897+00
e545f9da-cde4-4563-ad1b-f16d2930f512	21	50	EXTRACTION	92626cb2c6da82362fbea4ea5565c0c4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.879608+00
38c8806d-ad25-4653-87c3-91634f73d38c	22	51	EXTRACTION	66cbf57b02a8a8f3eae77be4c196c29f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.91877+00
db79a3ac-4b2e-4acc-85aa-dbbbcaf9e681	22	52	EXTRACTION	66cbf57b02a8a8f3eae77be4c196c29f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.925093+00
f60cf8cc-7778-4698-bd46-92c32c843ef3	22	53	EXTRACTION	66cbf57b02a8a8f3eae77be4c196c29f	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:45.931491+00
23b9bbb6-427a-49a5-92b0-32def522e296	23	54	EXTRACTION	9b00ae006d83b7487e141ffa06734c24	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.967639+00
209ecde7-759e-43fb-b099-60596ea03f74	23	55	EXTRACTION	9b00ae006d83b7487e141ffa06734c24	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:45.973994+00
14766ece-0aa3-42af-8d1f-06ed88de8aee	24	56	EXTRACTION	8771f93895ef97cb2527530123983bb3	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:46.036582+00
0965b627-ffc6-44bc-85f6-4846789d7c5e	24	57	EXTRACTION	8771f93895ef97cb2527530123983bb3	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.04403+00
5f9d6754-9c15-48fb-8c66-825cd5c18049	24	58	EXTRACTION	8771f93895ef97cb2527530123983bb3	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.049969+00
552d6de5-1d84-4b3d-861a-612e154a19b4	25	59	EXTRACTION	0c78779271ccfa521882269b084af608	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.084978+00
412aa581-71c2-471a-87c6-6d5fa6ad205a	25	60	EXTRACTION	0c78779271ccfa521882269b084af608	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.091236+00
c1f0be06-b7ee-42de-a6ef-8885f560a9e0	26	61	EXTRACTION	501e7d3d3d5fa34f2521d5fc17871281	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.122344+00
4f52c290-ed41-4987-ae2b-9f716f15f55b	26	62	EXTRACTION	501e7d3d3d5fa34f2521d5fc17871281	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.128241+00
6b05a449-3b4f-4015-9af8-772a1204a659	27	63	EXTRACTION	42a29ca6574aca84c5bf49aec5529c03	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:46.158279+00
04810322-4445-43c5-b3e5-110ce2bf05bd	27	64	EXTRACTION	42a29ca6574aca84c5bf49aec5529c03	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.164524+00
21228e9f-8e00-4c78-aff3-7b1d45869ad6	27	65	EXTRACTION	42a29ca6574aca84c5bf49aec5529c03	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.170367+00
f2d68f7a-87fd-458e-9b49-10d8e8e02e32	28	66	EXTRACTION	8814da216d92e814ccf7ed8357dcc177	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.205714+00
9c2ddf44-6475-4951-8141-c9d338dd0564	28	67	EXTRACTION	8814da216d92e814ccf7ed8357dcc177	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.212218+00
db4f4046-8950-44e5-9fc3-239a73f9d893	28	68	EXTRACTION	8814da216d92e814ccf7ed8357dcc177	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.21832+00
9a20c653-a43b-4498-9a9e-8344e0d5d6b1	29	69	EXTRACTION	1a903fdfd7ada0a6ce85d196acca0d43	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.255832+00
5e763a16-60d4-4ee0-9035-fc17e0f9f514	29	70	EXTRACTION	1a903fdfd7ada0a6ce85d196acca0d43	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:46.261985+00
838fb761-ec8c-4d9b-b308-5dccde65bdc9	30	71	EXTRACTION	9001bd32808007c55079317a954fc6dd	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.294102+00
0fca2352-47a2-4b45-8369-02c9c5853a5e	30	72	EXTRACTION	9001bd32808007c55079317a954fc6dd	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.299967+00
9b438d98-5eec-467b-a5d9-2e2fb044c34d	30	73	EXTRACTION	9001bd32808007c55079317a954fc6dd	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.306048+00
500e7d3d-a45c-4a3b-92d3-369bb210975a	31	74	EXTRACTION	c1c0702cbb6d17651b4eb6f4fc9e7553	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.341534+00
d12eaf90-299a-474a-a58f-a208074aef7c	31	75	EXTRACTION	c1c0702cbb6d17651b4eb6f4fc9e7553	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.347534+00
fce6d1c0-dbdf-467d-a5f8-82d8172a46e3	31	76	EXTRACTION	c1c0702cbb6d17651b4eb6f4fc9e7553	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.353658+00
78e847b1-99e5-41d2-be2d-3fb5879356d7	32	77	EXTRACTION	0c762b1a543740d23b96d9e755611d06	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.389316+00
179437e0-fd0a-4c0f-8db8-98484e2bb5b4	32	78	EXTRACTION	0c762b1a543740d23b96d9e755611d06	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.39524+00
5c819302-0eb8-4b0d-8d91-cfa13eabe4fa	32	79	EXTRACTION	0c762b1a543740d23b96d9e755611d06	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.401043+00
50e83636-14e7-4782-b327-ac767f0d222b	33	80	EXTRACTION	b28e425b9579e35dd65a2c08b15fcff2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.436869+00
8c724379-97f0-480f-bd92-ddf99861893f	33	81	EXTRACTION	b28e425b9579e35dd65a2c08b15fcff2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.442896+00
2369a624-04e2-4438-ad26-a120113a5b8e	34	82	EXTRACTION	71fcea22b699e73a695cc1e0889ceef6	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.479375+00
29b9d2e1-14fe-47b1-a803-a7d2f15573d5	34	83	EXTRACTION	71fcea22b699e73a695cc1e0889ceef6	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:46.485239+00
7e5b507d-8e72-4313-a9dc-28501c02ac5b	35	84	EXTRACTION	f49615f29d9affe90585ab9e7350f365	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.023279+00
0f4ddae6-fa76-4745-8691-022f6f35cae6	35	85	EXTRACTION	f49615f29d9affe90585ab9e7350f365	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.029495+00
ab614150-0422-40c3-b7ac-32ad23236646	36	86	EXTRACTION	de21c75789740c80a796f4ae066b0857	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:47.062921+00
42ceb668-3b66-4840-8b91-c04c221aafc3	36	87	EXTRACTION	de21c75789740c80a796f4ae066b0857	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:47.069185+00
b085745c-5ce2-40be-aeea-b342c315e711	37	88	EXTRACTION	a7eac1f619bb841c16042f1c80847d4f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.100579+00
24e4608a-fcad-421f-ab5b-5947b3cdd03e	37	89	EXTRACTION	a7eac1f619bb841c16042f1c80847d4f	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:47.106744+00
8d70e566-36d9-4599-a71f-a7c7b447a38c	37	90	EXTRACTION	a7eac1f619bb841c16042f1c80847d4f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.113764+00
8cb6d996-04ab-458e-8a3c-1d9d4133e86a	38	91	EXTRACTION	eaedb6388216445f592d26e388169cd9	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:47.164125+00
ddd04c47-aca6-42f8-a1f1-b4eb41a1baef	38	92	EXTRACTION	eaedb6388216445f592d26e388169cd9	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:47.171527+00
bb458d77-65cc-47e2-aae3-34fed9f1f53c	38	93	EXTRACTION	eaedb6388216445f592d26e388169cd9	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:47.179874+00
7546c1ef-2acb-40ed-b312-a9ecfa9e9711	39	94	EXTRACTION	a7b581db49bb8845475f82c4034404f5	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:47.22926+00
be0fc401-f6f4-4b24-822a-bd23062c6aaf	39	95	EXTRACTION	a7b581db49bb8845475f82c4034404f5	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:47.237673+00
a1b1b39e-ba4c-4b06-88c0-f8dbc0fc3342	40	96	EXTRACTION	f56cc3ff8ca69ca6581e10497251fc67	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.272688+00
10e0c8a9-df56-40d1-98b6-7abd1ecc2787	40	97	EXTRACTION	f56cc3ff8ca69ca6581e10497251fc67	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.27878+00
be8bf510-e3c2-4340-8d6c-e3de8ce5e08a	41	98	EXTRACTION	02c27d0d130312bc1c15a9cf32a49920	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.632697+00
0690f927-39c4-48b4-b25a-f1a3d29f5620	41	99	EXTRACTION	02c27d0d130312bc1c15a9cf32a49920	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.63941+00
d3a883c0-bf46-464c-829f-a3c4905aab45	42	100	EXTRACTION	5cbbcfac8ad6b64cd6ff964c3ea94828	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:47.674347+00
88d6670a-5707-4972-af61-d237899ea9d8	42	101	EXTRACTION	5cbbcfac8ad6b64cd6ff964c3ea94828	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.681233+00
53132422-ee48-4482-b5e6-8a204cbd6a3e	42	102	EXTRACTION	5cbbcfac8ad6b64cd6ff964c3ea94828	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.688863+00
94efd2c8-107e-441a-9d6c-951ee06df0ad	43	103	EXTRACTION	3341c653d392c0cfed83238d25e1e4a4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.726802+00
3d3229b0-ec9a-41fc-bd04-f5d40afb92af	43	104	EXTRACTION	3341c653d392c0cfed83238d25e1e4a4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.733283+00
fe4e5991-7159-4ffa-b6ae-76bc849a602b	43	105	EXTRACTION	3341c653d392c0cfed83238d25e1e4a4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.739178+00
aa48d5d6-08d6-4948-a5d1-a25589f558d9	44	106	EXTRACTION	f34e84dc271b9aa29ccd6a544ecaf050	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.777383+00
560f70e6-039d-43bc-a477-3e6d5f3e5f7d	44	107	EXTRACTION	f34e84dc271b9aa29ccd6a544ecaf050	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:47.783715+00
f98bab30-2373-4836-8763-acd476d92007	45	108	EXTRACTION	5990ea0385bf1cf95d39c5cf9767192a	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.187884+00
9efb4a45-436a-4220-b24f-73437978186c	45	109	EXTRACTION	5990ea0385bf1cf95d39c5cf9767192a	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.195893+00
caed3379-9d17-4506-b69b-b7692104b40c	46	110	EXTRACTION	e72b8f6cdc48a7469346419be1956fd2	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:48.57491+00
458f300b-128f-4fb4-8a95-d54e5d0659e7	46	111	EXTRACTION	e72b8f6cdc48a7469346419be1956fd2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.58123+00
a3b93659-a7a9-45b7-883a-ba509c7c740d	47	112	EXTRACTION	e7609cba1b4153f7eb57c5a0cc75e3ab	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:48.615115+00
464e46a4-3a48-4b5c-a2f1-fa568175a53f	47	113	EXTRACTION	e7609cba1b4153f7eb57c5a0cc75e3ab	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.621906+00
32fb376c-cedc-420e-81e3-edfe8ae83570	47	114	EXTRACTION	e7609cba1b4153f7eb57c5a0cc75e3ab	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.627911+00
ff42a759-fcd4-42ed-90f6-060083e936d2	48	115	EXTRACTION	eb9c85a6d511d15d97f4df830955b57d	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:48.66747+00
6892bf57-3a65-4c82-9063-b767761a8213	48	116	EXTRACTION	eb9c85a6d511d15d97f4df830955b57d	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.673558+00
96b8e4d7-6685-4c2d-ad4b-919c2474308b	48	117	EXTRACTION	eb9c85a6d511d15d97f4df830955b57d	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.679521+00
cabc22a8-37e5-4e23-b0c3-48cc16fceee4	49	118	EXTRACTION	0c65bdbe367f35f808fe4a2678590067	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.900301+00
10f835cc-beed-4bd3-aa7e-2b7cf82dd06e	49	119	EXTRACTION	0c65bdbe367f35f808fe4a2678590067	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.907106+00
ac90c2bd-3276-4057-a008-86d4c69d1419	49	120	EXTRACTION	0c65bdbe367f35f808fe4a2678590067	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:48.913635+00
8066996d-1955-4492-921d-24836ea50281	50	121	EXTRACTION	a35b10f8ee5ee7576e1fbc5f74008337	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.147306+00
11d8a3ca-4bc2-46c4-8801-d877de071e58	50	122	EXTRACTION	a35b10f8ee5ee7576e1fbc5f74008337	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.153453+00
a45f92ae-4f5b-477b-8fd2-b5d58240e507	50	123	EXTRACTION	a35b10f8ee5ee7576e1fbc5f74008337	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.159522+00
a6487663-281c-441d-9302-5e6a91861cc2	51	124	EXTRACTION	3e39c5d9bce3158f78b2c4a52771a7a1	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.541887+00
678c7ec4-cbfc-41e1-8eca-6961c3326e74	51	125	EXTRACTION	3e39c5d9bce3158f78b2c4a52771a7a1	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.548002+00
2bea21ec-d225-4698-a542-b3b4222f09a7	51	126	EXTRACTION	3e39c5d9bce3158f78b2c4a52771a7a1	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.553885+00
e25724b0-e18b-42cb-9066-3067461598ab	52	127	EXTRACTION	5361e2e419b1fe2894c5655c65177d55	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.592991+00
3cdb5363-7595-48ca-84c1-2805f45a437c	52	128	EXTRACTION	5361e2e419b1fe2894c5655c65177d55	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.599279+00
d8f6129b-3ae5-47e7-85c8-819d192a067e	52	129	EXTRACTION	5361e2e419b1fe2894c5655c65177d55	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.605515+00
db7e8ee1-c976-4aac-a37c-f6f271f808f3	53	130	EXTRACTION	a49e47a442c939b12dae580de50dcaa2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:49.994948+00
2e80220b-84cf-468e-a8a7-cc1865077f3a	53	131	EXTRACTION	a49e47a442c939b12dae580de50dcaa2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.001321+00
530c8462-c4f1-4f3d-903e-b33e55ec66d4	53	132	EXTRACTION	a49e47a442c939b12dae580de50dcaa2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.007314+00
f9245f53-6ac9-42b9-b257-e480449d9260	54	133	EXTRACTION	00967e6a47a9589524f68fd8081c36a8	mock:offline-extractor	extract-v3	SUCCESS	2	\N	\N	\N	2026-11-24 19:21:50.337408+00
6698b970-fbdc-4abe-a4a9-53fa061562d4	54	134	EXTRACTION	00967e6a47a9589524f68fd8081c36a8	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.346844+00
489bbc5c-f42a-4331-9ba1-c9cbd00a186e	54	135	EXTRACTION	00967e6a47a9589524f68fd8081c36a8	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.353067+00
2b7b1d05-114e-4686-b124-19798c2e94a3	55	136	EXTRACTION	1d8c793b75a7ab77e1c813d4099a07f9	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.392373+00
63b138fa-40e7-4543-bf44-5d3a8631e2cd	55	137	EXTRACTION	1d8c793b75a7ab77e1c813d4099a07f9	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.398226+00
40749ee7-b861-4cc2-ad22-aec82eabd881	55	138	EXTRACTION	1d8c793b75a7ab77e1c813d4099a07f9	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.403975+00
e0c0402d-9c8d-4d38-b470-5cc88d3ee317	56	139	EXTRACTION	02b1841309a20f95a5bf07d7bb929fc3	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.441677+00
69e8c24a-ae7c-4c64-a430-e53e9b366850	56	140	EXTRACTION	02b1841309a20f95a5bf07d7bb929fc3	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.448039+00
47515fa6-6de3-43b9-955c-fe511f18acb7	57	141	EXTRACTION	5c5de0663e53d52372829a2ce3faf85e	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.978075+00
06d42afe-643b-470c-be95-176eb2c0829d	57	142	EXTRACTION	5c5de0663e53d52372829a2ce3faf85e	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.984626+00
c6f2ab12-9732-4bb0-a4db-57b28c74027f	57	143	EXTRACTION	5c5de0663e53d52372829a2ce3faf85e	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:50.990614+00
8857e42a-778f-4904-b98c-a2fe8de64bad	58	144	EXTRACTION	8cf064fca254e930680776a4e34a5a56	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:51.029972+00
37c2ed49-f52d-4fbc-9f56-f50783496185	58	145	EXTRACTION	8cf064fca254e930680776a4e34a5a56	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.036564+00
060b231b-e279-42b4-b537-a7f016ace80d	59	146	EXTRACTION	9c5eb688003709fc0728842c363e92d8	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:51.071598+00
fbc561c9-b52c-423c-86d9-9db0d0771389	59	147	EXTRACTION	9c5eb688003709fc0728842c363e92d8	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.078212+00
31e67df1-1c29-4c69-9d79-e6f0aa52860c	60	148	EXTRACTION	287db4c5764bf191e683a75924a6ffaf	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:51.114011+00
55641ae1-e7e1-445e-8f47-72c5a6aadf5a	60	149	EXTRACTION	287db4c5764bf191e683a75924a6ffaf	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.120622+00
e5d0849d-44e4-4404-9c3b-87bc120c4dac	60	150	EXTRACTION	287db4c5764bf191e683a75924a6ffaf	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.130101+00
ac9d0e21-9c00-4868-9f98-af2f8c9c2b42	61	151	EXTRACTION	9fe1c6013e7b21122f2901221d2e4329	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:51.169496+00
66f72489-5f72-4211-8785-175fcfeaee20	61	152	EXTRACTION	9fe1c6013e7b21122f2901221d2e4329	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.175816+00
e82ccdb4-713d-43b9-8207-24f9fe5e199e	61	153	EXTRACTION	9fe1c6013e7b21122f2901221d2e4329	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.181899+00
bdf578fc-2827-4747-9971-1e90f95ccac3	62	154	EXTRACTION	ef90beb648b5c6393777127d523646bf	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:51.220617+00
3578ac8b-4eaa-4b3a-afc9-d84c234f204c	62	155	EXTRACTION	ef90beb648b5c6393777127d523646bf	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.227572+00
1dfb7b7b-5827-4a6e-8184-c8013258afa1	62	156	EXTRACTION	ef90beb648b5c6393777127d523646bf	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.234032+00
8a2522ca-08e0-490e-a1cd-694b617aad55	63	157	EXTRACTION	478367bbdf15c06aea915fa27fe19e3c	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.273416+00
3ecc0222-883c-410a-8f52-d832ca3de26e	63	158	EXTRACTION	478367bbdf15c06aea915fa27fe19e3c	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.279954+00
934eeff1-30a6-4804-91f2-79830a4523cf	64	159	EXTRACTION	04302f74035e7b33c8c8753486682c04	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.313003+00
667a2cc7-9fbd-49a1-9b6a-cfe12b6926f8	64	160	EXTRACTION	04302f74035e7b33c8c8753486682c04	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:51.319157+00
0546c04a-4660-43ca-85eb-70a486c46f77	64	161	EXTRACTION	04302f74035e7b33c8c8753486682c04	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.325438+00
fd2f6243-fc97-49e4-94cb-86355c497b6b	65	162	EXTRACTION	33e8e2f017c4b48c64fc5a0ff356b7b3	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.364623+00
5add9af1-ae17-4c9f-a6e6-0b267bd2b849	65	163	EXTRACTION	33e8e2f017c4b48c64fc5a0ff356b7b3	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.370977+00
6bb0d518-366b-4760-8c1f-236aba8d0e87	66	164	EXTRACTION	c7678617890ff794cce935bdb11f1645	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.4042+00
930b43ad-d3e6-42c1-9261-f59addea1af8	66	165	EXTRACTION	c7678617890ff794cce935bdb11f1645	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.411204+00
676a7c7b-656b-48d7-b551-0d278e266870	66	166	EXTRACTION	c7678617890ff794cce935bdb11f1645	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.418435+00
b57aadcb-fd23-448b-9e24-937cb9afe7a6	67	167	EXTRACTION	18b4ebae8022d90f89c8505f600620a8	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.456808+00
2dbc95e6-8f2c-401e-8d01-5337c3b0bd92	67	168	EXTRACTION	18b4ebae8022d90f89c8505f600620a8	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.462927+00
efb897a1-e986-464d-8f7e-89fecd7d6008	67	169	EXTRACTION	18b4ebae8022d90f89c8505f600620a8	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.468881+00
d37449ed-24f4-4316-a664-729c1734e39d	68	170	EXTRACTION	18af1bcea25da1be252adc164cf7c91f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.506134+00
41168e97-2764-4065-89e9-7a93331efe47	68	171	EXTRACTION	18af1bcea25da1be252adc164cf7c91f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.512407+00
88aa20c2-a971-474f-826f-534f6b96adcf	69	172	EXTRACTION	c942fa0ed9aef9ccc1a33faa1a0b5d89	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.545922+00
81a93298-4399-4919-a24b-1efaf6444762	69	173	EXTRACTION	c942fa0ed9aef9ccc1a33faa1a0b5d89	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.552007+00
9469f1b4-1ad1-4577-8651-c62f75be1f99	69	174	EXTRACTION	c942fa0ed9aef9ccc1a33faa1a0b5d89	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.558047+00
a933be60-186f-4dba-8819-673da0988fee	70	175	EXTRACTION	0620521d867bb7b9e9b36216de34a605	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.913491+00
887dca11-b2b1-4ef0-98b4-c3e7ed0c1e42	70	176	EXTRACTION	0620521d867bb7b9e9b36216de34a605	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.920087+00
dd42ca2e-a227-45e9-afd9-cf9af928fa52	70	177	EXTRACTION	0620521d867bb7b9e9b36216de34a605	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:51.926038+00
399d48db-13c9-4165-8ee7-178d3af77f39	71	178	EXTRACTION	f28d254548ba442703a902a3657229ce	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:52.396354+00
b88864f0-48f7-4b73-8285-d2b25b090a09	71	179	EXTRACTION	f28d254548ba442703a902a3657229ce	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:52.403205+00
de29ce63-611e-4414-adf9-7949ddb26b6b	71	180	EXTRACTION	f28d254548ba442703a902a3657229ce	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:52.409585+00
fb308ea8-31d6-4339-8e28-98bb64fa1c6b	72	181	EXTRACTION	53c9b294edb9d83dbae3071b16ceba79	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:52.452161+00
605c2ff1-2301-4991-868b-f776e985602f	72	182	EXTRACTION	53c9b294edb9d83dbae3071b16ceba79	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:52.460185+00
dd110fab-540e-4da3-9068-29872b1b5551	72	183	EXTRACTION	53c9b294edb9d83dbae3071b16ceba79	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:52.466647+00
c80a996c-44df-46e2-8f7c-0d1c1d3d4c17	73	184	EXTRACTION	17c486680f7faf82037a341c69ca6195	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:52.807642+00
62a4ac18-c3cd-425e-96ae-1f596f1980fb	73	185	EXTRACTION	17c486680f7faf82037a341c69ca6195	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:52.81381+00
892a0fb6-c230-4897-9c8c-b61ef4e8115b	73	186	EXTRACTION	17c486680f7faf82037a341c69ca6195	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:52.81968+00
8e32239a-4f0a-4434-ad5e-47d0ec664d55	74	187	EXTRACTION	7eac03138655779dde757e87dda0f03f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:53.318594+00
9ed1ee86-0dad-4cd1-8120-361054ce476d	74	188	EXTRACTION	7eac03138655779dde757e87dda0f03f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:53.325194+00
65923e2e-eb6d-4d9f-8237-63686be29dc8	74	189	EXTRACTION	7eac03138655779dde757e87dda0f03f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:53.331388+00
d66f97f9-f534-4ecc-a0e3-1b25b133f728	75	190	EXTRACTION	2334ccfed813f62a1d7f3a9d5aba78b4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:53.767637+00
517d9be3-6c8a-46c1-9991-5680eb405803	75	191	EXTRACTION	2334ccfed813f62a1d7f3a9d5aba78b4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:53.773899+00
27640a5a-4bba-4299-ade1-5539177d5acc	75	192	EXTRACTION	2334ccfed813f62a1d7f3a9d5aba78b4	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:53.77971+00
bede2732-e235-4236-a92f-aeaebad9aa44	76	193	EXTRACTION	6fe095c138065d437c8ddd1bebd73419	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:53.832318+00
f961dc1b-f4bd-44dc-9292-62f0616469e1	76	194	EXTRACTION	6fe095c138065d437c8ddd1bebd73419	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:53.838615+00
3543cdcf-d129-4f00-8b0c-546635af73a5	76	195	EXTRACTION	6fe095c138065d437c8ddd1bebd73419	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:53.844942+00
9952971b-3d58-44f8-9abd-a33da485609b	77	196	EXTRACTION	43d7a8684984b326c57c9a4c2ba558ea	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:54.472565+00
43267b80-46fe-464e-9258-103c42b40b50	78	197	EXTRACTION	22434c3f06c4f9a94ac36acca02c173d	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:54.808695+00
1940b247-4007-4aa4-bc4d-c0deda5af1d3	78	198	EXTRACTION	22434c3f06c4f9a94ac36acca02c173d	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:54.815267+00
c596b0c4-af1e-44a8-b0c7-1c648ac83578	79	199	EXTRACTION	ac76bba0649351d9a5f1afe09a5aadea	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:54.855385+00
e9dc4eef-84fa-4433-903c-0a23baa90211	79	200	EXTRACTION	ac76bba0649351d9a5f1afe09a5aadea	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:54.862202+00
699ea29c-af1d-448a-9552-7ba41dbc8098	80	201	EXTRACTION	f7842fc68b22404f7ffa6c63c9beee5d	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:54.899964+00
52d6927c-3cd5-4a00-a94c-93f00b0a41d8	80	202	EXTRACTION	f7842fc68b22404f7ffa6c63c9beee5d	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:54.90707+00
c315cd08-6d6f-4fd6-b238-31fb211a564f	81	203	EXTRACTION	64ef79e88ca974b410dad0915bb767eb	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:55.290222+00
96b50d2c-8eb0-4906-936e-7dbb30574555	81	204	EXTRACTION	64ef79e88ca974b410dad0915bb767eb	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:55.296782+00
d4ef5418-dda4-4d88-b907-85a6d4f35549	81	205	EXTRACTION	64ef79e88ca974b410dad0915bb767eb	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:55.303674+00
dbfdf38f-5496-44c4-a966-57165b98c39e	82	206	EXTRACTION	4fcce81f42cba40dfa5eef7e6caefc1f	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:55.744557+00
b276cfc8-33fc-4872-bca2-b3339601fa28	82	207	EXTRACTION	4fcce81f42cba40dfa5eef7e6caefc1f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:55.751182+00
52212d37-6290-4d37-8f72-82cc7011cc44	82	208	EXTRACTION	4fcce81f42cba40dfa5eef7e6caefc1f	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:55.757218+00
e3250475-0840-4def-b526-28a68014df7a	83	209	EXTRACTION	2402a87d74a621143c496cfb8148b3e5	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:56.188985+00
d80e8303-3763-427e-af8c-176c8bb2aa2c	83	210	EXTRACTION	2402a87d74a621143c496cfb8148b3e5	mock:offline-extractor	extract-v3	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:56.196131+00
e756c3f8-5233-4b77-9a83-c376fd7ae8a8	83	211	EXTRACTION	2402a87d74a621143c496cfb8148b3e5	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:56.204956+00
9a46ebf5-0156-4ebf-9971-807c234fbe41	84	212	EXTRACTION	12d43edc8a8bbb8ee98496f38aa08aa2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:56.246504+00
2f16008d-e4d8-454d-bb2b-8acf53ec5191	84	213	EXTRACTION	12d43edc8a8bbb8ee98496f38aa08aa2	mock:offline-extractor	extract-v3	SUCCESS	0	\N	\N	\N	2026-11-24 19:21:56.253339+00
6b33bea5-1b85-4473-94cf-d8cd09d593ff	3	\N	SUMMARY	e3dae87bfadc82b24518f755b828b21d	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:56.684533+00
b9f160fc-ae4c-4e28-af67-9a3a390a3bf4	5	\N	SUMMARY	73f53f456328418266d5bfef08c0dbae	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:57.123003+00
2b3db181-359c-4b2e-b6cc-5e55ec0c2ae6	6	\N	SUMMARY	a4802f29a1cbeaaffe280f2eeaa4dbdd	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:57.502746+00
937d94a8-2e55-41ac-a904-3d149f0250d6	8	\N	SUMMARY	b0a03eb815d1bb249baae4ecc9150811	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:57.9231+00
362db7ae-0b09-45ed-b984-1be0a5a46176	15	\N	SUMMARY	1e036b25ebaef3070309f48d8aa3edac	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:58.598326+00
3370b6f0-f33a-4974-bd7b-e449095f3a85	20	\N	SUMMARY	e90317b9f8c43348faa24b13ac2e8982	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:21:59.130561+00
cdf8b7a5-1716-4bfe-86f0-406dd2ec5969	34	\N	SUMMARY	62a30986f1406c60a4eb98e9f39ab01c	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:00.0492+00
278a6a15-5ec9-4633-9268-e78a2ff943c8	38	\N	SUMMARY	efbe008300619e846b66ee5b50094939	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:00.472753+00
a2aa2fb3-6f04-4364-893e-931b37c1db9b	39	\N	SUMMARY	dc7c1c863e6ab42a16452450fed96388	mock:offline-extractor	summary-v1	SUCCESS	0	\N	\N	\N	2026-11-24 19:22:00.699051+00
2864a928-bba4-4b5f-bd2c-ccace34c4375	40	\N	SUMMARY	a6f986e893fcae714af4cdf57cc9793f	mock:offline-extractor	summary-v1	SUCCESS	0	\N	\N	\N	2026-11-24 19:22:00.926534+00
ed512b36-4b4f-4ab3-a86c-d6c74424e854	44	\N	SUMMARY	94e149a4f2e30e9fe1619a20c3ffb307	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:01.357082+00
276159e2-75db-4879-b505-11a56369d40c	45	\N	SUMMARY	b1f9992b95e208769fef27801f616c9f	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:01.788958+00
76a60317-7d9d-4290-b876-661a21c31da2	48	\N	SUMMARY	6d74e88b8c513ffd0faf8f190deaee26	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:02.418893+00
7448a62f-b18d-4896-bd66-9c02bb603369	49	\N	SUMMARY	db23522f66830c1d66293a519a5e92b8	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:03.012218+00
0a85c02f-c4ae-4adf-89bc-a6b1116d8f45	50	\N	SUMMARY	e133f9530914148ab45fa1bfac55712e	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:03.3539+00
51cc9dc9-718b-4d28-8c01-b033088845c2	52	\N	SUMMARY	3b0ba2a0efb4c6d072b2e178fe82f91d	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:03.729713+00
b6950805-61a2-4b83-b632-05d0f76eab9a	53	\N	SUMMARY	7d6a940351a6db2655a9bfb4d3ead9e8	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:04.048848+00
b8b4d79f-d379-4a51-8b33-77d3593e99f8	56	\N	SUMMARY	88f30c09cd7879a1d9dab774027f2ea3	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:04.503716+00
0c1045c1-0b9f-47ab-9ced-703c1705439f	67	\N	SUMMARY	fd8c87165330f6b3db76ebee7d244b4a	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:05.334235+00
bf5c4399-aa35-45a0-8a72-67cf2e35aedd	69	\N	SUMMARY	4815dc4115a3076a1ede399e5a2e4387	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:05.82392+00
a5afd131-a564-48c9-a929-cf3092238c47	70	\N	SUMMARY	6862b6e094a1de88af2d0c44beda6cfd	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:06.262994+00
64da9e30-5d86-4ebc-85d8-11d6a8c85790	72	\N	SUMMARY	9953c1dfa90f4f9789f1850b81f21aa9	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:06.847466+00
b0cbe289-5a37-45dc-a163-6cb65d79759b	73	\N	SUMMARY	fed9fd7d98b7b76de2955dfe948d064d	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:07.448107+00
220f352c-afd6-4757-a6f0-c7580f639ffc	74	\N	SUMMARY	a7106c222b3f02cfffc9adec7c370176	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:07.962057+00
275a9efe-78c5-44a2-af2b-c6d7ea0a0002	76	\N	SUMMARY	0cf074e45fb56bc9389183d6b87029ab	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:08.313652+00
edf0ad16-6552-4e7f-9a3c-985c904fd3b2	77	\N	SUMMARY	c2a1088d6c5e42beb55d5a03d6ceae44	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:08.689514+00
6742fcb6-1ed3-4cc2-a0b0-3f378d3a706e	80	\N	SUMMARY	ec9c8714067b88dc0436add343360e30	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:09.320107+00
c2187281-2fa2-40fa-9d13-6569e25aae7a	81	\N	SUMMARY	c3c1f63d83cb66226911e77ebf647400	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:09.855702+00
5353a912-9053-4c8b-a0c8-dfd5c1e6cc7b	82	\N	SUMMARY	029f8f257b23a63ed5caab3d42f2288b	mock:offline-extractor	summary-v1	SUCCESS	1	\N	\N	\N	2026-11-24 19:22:10.243115+00
c03c895d-4110-4e1e-9d5a-1bbc60b321f0	85	214	EXTRACTION	24c440db3cc43c029ecc6905b00e9950	azure:gpt-4.1-mini	extract-v3	SUCCESS	2516	\N	585	186	2026-11-25 02:37:12.73482+00
b30e417f-eeb3-4afe-b3f4-26117c8371a9	85	\N	SUMMARY	24c440db3cc43c029ecc6905b00e9950	azure:gpt-4.1-mini	summary-v1	SUCCESS	2678	\N	379	219	2026-11-25 02:37:15.697059+00
9bfcd67a-6da0-4d7b-af77-bfce15fdc93d	86	215	EXTRACTION	77c382051b597766b236226c3c8de7ac	azure:gpt-4.1-mini	extract-v3	FAILED	1890	malformed_response	\N	\N	2026-11-25 06:08:08.710799+00
fa5a49af-b2e2-46ee-a49c-9dd56cf47630	86	\N	SUMMARY	77c382051b597766b236226c3c8de7ac	azure:gpt-4.1-mini	summary-v1	SUCCESS	2554	\N	293	196	2026-11-25 06:08:10.934489+00
0840bb9c-3209-4fcf-a640-9a5d8668f639	87	\N	SUMMARY	10a39050424c0d9791b35e145f750ef6	azure:gpt-4.1-mini	summary-v1	SUCCESS	1718	\N	324	185	2026-11-27 02:48:20.304747+00
e5efb5b0-8951-4d4e-97c2-9cbf3cc4f008	87	216	OCR	339fb5f525559880e8c0b1a93a95c0a1	azure-docintel:prebuilt-read	ocr-v1	SUCCESS	2357	\N	\N	\N	2026-11-27 02:48:13.297271+00
c7addd4c-e2df-42fe-9da5-475471313dce	87	216	EXTRACTION	10a39050424c0d9791b35e145f750ef6	azure:gpt-4.1-mini	extract-v3	SUCCESS	1815	\N	465	167	2026-11-27 02:48:17.921204+00
\.


--
-- Data for Name: audit_events; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.audit_events (audit_id, actor_code, entity_type, entity_id, action, created_at) FROM stdin;
1	reviewer01	claim	85	CREATE	2026-11-25 02:36:30.44846+00
2	reviewer01	document	214	UPLOAD	2026-11-25 02:37:10.853203+00
3	reviewer01	claim	85	PROCESS	2026-11-25 02:37:18.385419+00
4	reviewer01	claim	85	REVIEW_ESCALATE	2026-11-25 02:45:09.902626+00
5	reviewer01	claim	86	CREATE	2026-11-25 06:06:31.639409+00
6	reviewer01	document	215	UPLOAD	2026-11-25 06:08:06.384009+00
7	reviewer01	claim	86	PROCESS	2026-11-25 06:08:13.494939+00
8	reviewer01	claim	87	CREATE	2026-11-27 02:47:48.893026+00
9	reviewer01	document	216	UPLOAD	2026-11-27 02:48:15.659402+00
10	reviewer01	claim	87	PROCESS	2026-11-27 02:48:22.029867+00
11	reviewer01	claim	87	REVIEW_REQUEST_INFO	2026-11-27 02:49:03.460671+00
\.


--
-- Data for Name: claimants; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.claimants (claimant_id, claimant_code, full_name, phone, address, created_at) FROM stdin;
1	C001	Neha Joshi	+91 55844 26032	House No. 315, DLF Phase 3, Gurugram - 122002	2026-11-24 19:21:42.903512+00
2	C002	Tanvi Bose	+91 55324 26411	House No. 198, Malviya Nagar, Jaipur - 302017	2026-11-24 19:21:42.903518+00
3	C003	Sanjay Sethi	+91 55863 62307	House No. 735, Madhapur, Hyderabad - 500081	2026-11-24 19:21:42.903519+00
4	C004	Vivaan Agarwal	+91 55322 86334	House No. 325, Navrangpura, Ahmedabad - 380009	2026-11-24 19:21:42.90352+00
5	C005	Aditi Sharma	+91 55283 51244	House No. 563, Gomti Nagar, Lucknow - 226010	2026-11-24 19:21:42.903521+00
6	C006	Pooja Bose	+91 55934 69760	House No. 610, Sector 62, Noida - 201309	2026-11-24 19:21:42.903521+00
7	C007	Manish Menon	+91 55374 53119	House No. 866, Whitefield, Bengaluru - 560066	2026-11-24 19:21:42.903522+00
8	C008	Imran Sharma	+91 55373 83258	House No. 729, Gomti Nagar, Lucknow - 226010	2026-11-24 19:21:42.903522+00
9	C009	Arjun Khan	+91 55789 32384	House No. 733, Powai, Mumbai - 400076	2026-11-24 19:21:42.903523+00
10	C010	Lakshmi Reddy	+91 55476 45865	House No. 535, DLF Phase 3, Gurugram - 122002	2026-11-24 19:21:42.903524+00
11	C011	Lakshmi Patel	+91 55314 66228	House No. 531, Dwarka Sector 12, New Delhi - 110078	2026-11-24 19:21:42.903524+00
12	C012	Manish Chopra	+91 55272 34454	House No. 720, Sector 15, Faridabad - 121007	2026-11-24 19:21:42.903525+00
13	C013	Nikhil Menon	+91 55779 66771	House No. 215, Madhapur, Hyderabad - 500081	2026-11-24 19:21:42.903526+00
14	C014	Nandini Sharma	+91 55660 28989	House No. 674, Sector 62, Noida - 201309	2026-11-24 19:21:42.903526+00
15	C015	Suresh Verma	+91 55171 79158	House No. 474, Lajpat Nagar, New Delhi - 110024	2026-11-24 19:21:42.903527+00
16	C016	Meera Menon	+91 55142 74088	House No. 266, Madhapur, Hyderabad - 500081	2026-11-24 19:21:42.903527+00
17	C017	Arjun Singh	+91 55177 82700	House No. 185, Malviya Nagar, Jaipur - 302017	2026-11-24 19:21:42.903528+00
18	C018	Ishita Gupta	+91 55272 95441	House No. 78, Dwarka Sector 12, New Delhi - 110078	2026-11-24 19:21:42.903529+00
19	C019	Deepak Nair	+91 55672 36130	House No. 527, Rohini Sector 9, New Delhi - 110085	2026-11-24 19:21:42.903529+00
20	C020	Ananya Patel	+91 55218 59445	House No. 261, Whitefield, Bengaluru - 560066	2026-11-24 19:21:42.90353+00
21	C021	Suresh Mehta	+91 55198 39808	House No. 862, Powai, Mumbai - 400076	2026-11-24 19:21:42.90353+00
22	C022	Neha Das	+91 55649 61721	House No. 223, Koramangala, Bengaluru - 560034	2026-11-24 19:21:42.903531+00
23	C023	Pooja Tiwari	+91 55498 78911	House No. 236, Sector 15, Faridabad - 121007	2026-11-24 19:21:42.903532+00
24	C024	Anjali Deshpande	+91 55751 77623	House No. 652, Powai, Mumbai - 400076	2026-11-24 19:21:42.903532+00
25	C025	Karan Chopra	+91 55609 18040	House No. 470, Andheri West, Mumbai - 400058	2026-11-24 19:21:42.903533+00
26	C026	Mohit Shah	+91 55426 65957	House No. 889, Koramangala, Bengaluru - 560034	2026-11-24 19:21:42.903533+00
27	C027	Varun Bose	+91 55444 63215	House No. 673, Gomti Nagar, Lucknow - 226010	2026-11-24 19:21:42.903534+00
28	C028	Gaurav Sharma	+91 55468 64179	House No. 488, DLF Phase 3, Gurugram - 122002	2026-11-24 19:21:42.903535+00
29	C029	Imran Verma	+91 55825 58119	House No. 644, Sector 62, Noida - 201309	2026-11-24 19:21:42.903535+00
30	C030	Ishita Menon	+91 55479 82973	House No. 703, Malviya Nagar, Jaipur - 302017	2026-11-24 19:21:42.903536+00
31	C031	Aarav Joshi	+91 55896 22389	House No. 826, Malviya Nagar, Jaipur - 302017	2026-11-24 19:21:42.903536+00
32	C032	Shreya Gupta	+91 55978 11315	House No. 386, Sector 15, Faridabad - 121007	2026-11-24 19:21:42.903537+00
33	C033	Sakshi Shah	+91 55702 94766	House No. 493, Lajpat Nagar, New Delhi - 110024	2026-11-24 19:21:42.903537+00
34	C034	Aditya Sethi	+91 55412 29903	House No. 285, Navrangpura, Ahmedabad - 380009	2026-11-24 19:21:42.903538+00
35	C035	Harpreet Das	+91 55307 80808	House No. 22, Navrangpura, Ahmedabad - 380009	2026-11-24 19:21:42.903539+00
36	C036	Nandini Verma	+91 55740 95346	House No. 361, Powai, Mumbai - 400076	2026-11-24 19:21:42.903539+00
37	C037	Varun Pillai	+91 55760 56652	House No. 135, Andheri West, Mumbai - 400058	2026-11-24 19:21:42.90354+00
38	C038	Anjali Joshi	+91 55283 50337	House No. 779, Sector 62, Noida - 201309	2026-11-24 19:21:42.90354+00
39	C039	Lakshmi Nair	+91 55325 39556	House No. 327, Lajpat Nagar, New Delhi - 110024	2026-11-24 19:21:42.903541+00
40	C040	Diya Mehta	+91 55822 17229	House No. 545, Lajpat Nagar, New Delhi - 110024	2026-11-24 19:21:42.903541+00
41	C041	Mohit Deshpande	+91 55513 83216	House No. 717, Rohini Sector 9, New Delhi - 110085	2026-11-24 19:21:42.903542+00
42	C042	Kunal Verma	+91 55482 69372	House No. 44, Sector 62, Noida - 201309	2026-11-24 19:21:42.903543+00
43	C043	Vivaan Patel	+91 55623 41494	House No. 50, Rohini Sector 9, New Delhi - 110085	2026-11-24 19:21:42.903543+00
44	C044	Farah Verma	+91 55623 22264	House No. 812, Lajpat Nagar, New Delhi - 110024	2026-11-24 19:21:42.903544+00
45	C045	Manish Malhotra	+91 55800 23206	House No. 535, Madhapur, Hyderabad - 500081	2026-11-24 19:21:42.903544+00
46	C046	Nandini Rao	+91 55335 53224	House No. 109, Dwarka Sector 12, New Delhi - 110078	2026-11-24 19:21:42.903545+00
47	C047	Rakesh Rao	+91 55371 39384	House No. 844, Navrangpura, Ahmedabad - 380009	2026-11-24 19:21:42.903545+00
48	C048	Ishita Iyer	+91 55513 31382	House No. 545, Dwarka Sector 12, New Delhi - 110078	2026-11-24 19:21:42.903546+00
49	C049	Lakshmi Sethi	+91 55648 17150	House No. 851, Lajpat Nagar, New Delhi - 110024	2026-11-24 19:21:42.903546+00
50	C050	Suresh Rao	+91 55743 24312	House No. 190, Lajpat Nagar, New Delhi - 110024	2026-11-24 19:21:42.903547+00
51	C051	Harpreet Chauhan	+91 55836 73506	House No. 83, Andheri West, Mumbai - 400058	2026-11-24 19:21:42.903548+00
52	C052	Aditya Rao	+91 55708 82899	House No. 682, Koramangala, Bengaluru - 560034	2026-11-24 19:21:42.903548+00
53	C053	Tanvi Rao	+91 55658 12088	House No. 682, Koramangala, Bengaluru - 560034	2026-11-24 19:21:42.903549+00
54	C054	Kunal Deshpande	+91 55918 27311	House No. 760, Madhapur, Hyderabad - 500081	2026-11-24 19:21:42.903549+00
55	C055	Vikram Rao	+91 55473 69424	House No. 22, DLF Phase 3, Gurugram - 122002	2026-11-24 19:21:42.90355+00
56	C056	Swati Patel	+91 55939 26708	House No. 857, Dwarka Sector 12, New Delhi - 110078	2026-11-24 19:21:42.903551+00
57	C057	Deepak Singh	+91 55541 32403	House No. 836, Dwarka Sector 12, New Delhi - 110078	2026-11-24 19:21:42.903551+00
58	C058	Nandini Khan	+91 55248 90971	House No. 544, Navrangpura, Ahmedabad - 380009	2026-11-24 19:21:42.903552+00
59	C059	Rakesh Das	+91 55312 24813	House No. 453, Sector 62, Noida - 201309	2026-11-24 19:21:42.903552+00
60	C060	Nandini Pillai	+91 55505 76861	House No. 437, Gomti Nagar, Lucknow - 226010	2026-11-24 19:21:42.903553+00
61	C061	Pranav Joshi	+91 55275 54073	House No. 405, Dwarka Sector 12, New Delhi - 110078	2026-11-24 19:21:42.903554+00
62	C062	Riya Khan	+91 55873 47615	House No. 431, DLF Phase 3, Gurugram - 122002	2026-11-24 19:21:42.903554+00
63	C063	Aarav Gupta	+91 55172 18161	House No. 128, DLF Phase 3, Gurugram - 122002	2026-11-24 19:21:42.903555+00
64	C064	Aditya Bhatt	+91 55742 89994	House No. 835, Koramangala, Bengaluru - 560034	2026-11-24 19:21:42.903555+00
65	C065	Aditya Saxena	+91 55487 58404	House No. 385, Koramangala, Bengaluru - 560034	2026-11-24 19:21:42.903556+00
66	C066	Riya Sharma	+91 55480 74856	House No. 431, Sector 15, Faridabad - 121007	2026-11-24 19:21:42.903557+00
67	C067	Swati Sharma	+91 55480 74856	House No. 326, Sector 15, Faridabad - 121007	2026-11-24 19:21:42.903557+00
68	C068	Swati Mehta	+91 55607 29058	House No. 717, Sector 15, Faridabad - 121007	2026-11-24 19:21:42.903558+00
69	C069	Vikram Singh	+91 55701 62770	House No. 802, Sector 15, Faridabad - 121007	2026-11-24 19:21:42.903558+00
70	C070	Farah Shah	+91 55566 18850	House No. 544, Gomti Nagar, Lucknow - 226010	2026-11-24 19:21:42.903559+00
71	C071	Pranav Chopra	+91 55566 18850	House No. 529, Gomti Nagar, Lucknow - 226010	2026-11-24 19:21:42.903559+00
72	C072	Meera Tiwari	+91 55566 18850	House No. 137, Gomti Nagar, Lucknow - 226010	2026-11-24 19:21:42.90356+00
73	C073	Harpreet Iyer	+91 55329 21951	House No. 180, Powai, Mumbai - 400076	2026-11-24 19:21:42.903561+00
74	C074	Mohit Kulkarni	+91 55916 72203	House No. 300, Powai, Mumbai - 400076	2026-11-24 19:21:42.903561+00
75	C075	Mohit Sethi	+91 55160 33224	House No. 494, Sector 15, Faridabad - 121007	2026-11-24 19:21:42.903562+00
76	C076	Karan Joshi	+91 55943 60452	House No. 345, Powai, Mumbai - 400076	2026-11-24 19:21:42.903562+00
77	C077	Nandini Mehta	+91 55731 26668	House No. 157, Gomti Nagar, Lucknow - 226010	2026-11-24 19:21:42.903563+00
78	C078	Deepak Chopra	+91 55473 28764	House No. 892, Whitefield, Bengaluru - 560066	2026-11-24 19:21:42.903563+00
79	C079	Aarav Singh	+91 55149 80485	House No. 404, Kothrud, Pune - 411038	2026-11-24 19:21:42.903564+00
80	C080	Sanjay Chauhan	+91 55177 61919	House No. 672, Sector 15, Faridabad - 121007	2026-11-24 19:21:42.903565+00
81	C081	Gaurav Verma	+91 55717 22539	House No. 240, Powai, Mumbai - 400076	2026-11-24 19:21:42.903565+00
82	C082	Deepak Malhotra	+91 55541 76094	House No. 605, Kothrud, Pune - 411038	2026-11-24 19:21:42.903566+00
83	C083	Imran Menon	+91 55788 81833	House No. 264, Dwarka Sector 12, New Delhi - 110078	2026-11-24 19:21:42.903566+00
\.


--
-- Data for Name: claims; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.claims (claim_id, claim_number, policy_id, claimant_id, claim_type, incident_date, reported_date, claimed_amount, description, status, risk_score, risk_level, created_at, updated_at) FROM stdin;
2	CLM-2025-00002	28	28	HEALTH	2025-04-24	2025-05-06	69920.00	Community-acquired pneumonia - IV antibiotics	VALIDATED	0	LOW	2026-11-24 19:21:42.918711+00	2026-11-24 19:21:43.301997+00
3	CLM-2025-00003	58	57	MOTOR	2025-05-05	2025-05-05	131475.60	Hit by an unidentified vehicle while parked	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.921936+00	2026-11-24 19:21:43.753998+00
4	CLM-2025-00004	42	42	HEALTH	2025-05-08	2025-05-18	126840.00	Fracture of right radius - open reduction and internal fixation	VALIDATED	0	LOW	2026-11-24 19:21:42.923689+00	2026-11-24 19:21:43.796954+00
5	CLM-2025-00005	56	55	MOTOR	2025-05-20	2025-05-28	46350.40	Front damage after hitting a road divider	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.925558+00	2026-11-24 19:21:44.161159+00
6	CLM-2025-00006	76	75	HEALTH	2025-05-20	2025-05-30	48700.00	Community-acquired pneumonia - IV antibiotics	NEEDS_REVIEW	20	MEDIUM	2026-11-24 19:21:42.927238+00	2026-11-24 19:21:44.4968+00
7	CLM-2025-00007	43	43	PROPERTY	2025-05-21	2025-05-23	132750.00	Short-circuit fire in kitchen	VALIDATED	0	LOW	2026-11-24 19:21:42.929182+00	2026-11-24 19:21:44.535769+00
38	CLM-2026-00038	75	74	MOTOR	2026-01-25	2026-01-25	31116.60	Rear-ended at a traffic signal	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.975247+00	2026-11-24 19:22:00.468446+00
10	CLM-2025-00010	6	6	MOTOR	2025-06-24	2025-06-29	24225.40	Rear-ended at a traffic signal	VALIDATED	0	LOW	2026-11-24 19:21:42.933878+00	2026-11-24 19:21:44.667482+00
11	CLM-2025-00011	9	9	MOTOR	2025-06-26	2025-07-03	36084.40	Hit by an unidentified vehicle while parked	VALIDATED	0	LOW	2026-11-24 19:21:42.935542+00	2026-11-24 19:21:44.717156+00
12	CLM-2025-00012	29	29	HEALTH	2025-07-15	2025-07-20	40530.00	Community-acquired pneumonia - IV antibiotics	VALIDATED	0	LOW	2026-11-24 19:21:42.937276+00	2026-11-24 19:21:44.752533+00
13	CLM-2025-00013	49	49	PROPERTY	2025-07-17	2025-07-21	114342.00	Water seepage from overhead tank damaged walls and flooring	VALIDATED	0	LOW	2026-11-24 19:21:42.938856+00	2026-11-24 19:21:44.789515+00
14	CLM-2025-00014	37	37	HEALTH	2025-07-30	2025-08-05	40620.00	Dengue fever - supportive care	VALIDATED	0	LOW	2026-11-24 19:21:42.940258+00	2026-11-24 19:21:44.826523+00
15	CLM-2025-00015	83	82	PROPERTY	2025-07-31	2025-08-04	180068.00	Short-circuit fire in kitchen	VALIDATED	5	LOW	2026-11-24 19:21:42.941675+00	2026-11-24 19:21:45.219779+00
16	CLM-2025-00016	8	8	MOTOR	2025-08-12	2025-08-12	45300.20	Front damage after hitting a road divider	VALIDATED	0	LOW	2026-11-24 19:21:42.943084+00	2026-11-24 19:21:45.274145+00
17	CLM-2025-00017	54	54	MOTOR	2025-08-12	2025-08-18	29039.80	Side collision while turning	VALIDATED	0	LOW	2026-11-24 19:21:42.944748+00	2026-11-24 19:21:45.32096+00
18	CLM-2025-00018	44	44	PROPERTY	2025-09-01	2025-09-04	124608.00	False ceiling collapse after heavy rain	VALIDATED	0	LOW	2026-11-24 19:21:42.946381+00	2026-11-24 19:21:45.357632+00
19	CLM-2025-00019	5	5	MOTOR	2025-09-15	2025-09-17	32414.60	Rear-ended at a traffic signal	VALIDATED	0	LOW	2026-11-24 19:21:42.947855+00	2026-11-24 19:21:45.404238+00
20	CLM-2025-00020	61	60	HEALTH	2025-09-18	2025-09-26	94050.00	Cataract (left eye) - phacoemulsification with IOL	NEEDS_REVIEW	20	MEDIUM	2026-11-24 19:21:42.949326+00	2026-11-24 19:21:45.862853+00
21	CLM-2025-00021	20	20	MOTOR	2025-10-01	2025-10-03	34432.40	Front damage after hitting a road divider	VALIDATED	0	LOW	2026-11-24 19:21:42.95081+00	2026-11-24 19:21:45.912698+00
22	CLM-2025-00022	12	12	MOTOR	2025-10-08	2025-10-10	32237.60	Side collision while turning	VALIDATED	0	LOW	2026-11-24 19:21:42.952232+00	2026-11-24 19:21:45.963253+00
23	CLM-2025-00023	30	30	HEALTH	2025-10-12	2025-10-15	93400.00	Acute appendicitis - laparoscopic appendectomy	VALIDATED	0	LOW	2026-11-24 19:21:42.953745+00	2026-11-24 19:21:46.031945+00
24	CLM-2025-00024	50	50	MOTOR	2025-10-12	2025-10-17	32810.00	Hit by an unidentified vehicle while parked	VALIDATED	0	LOW	2026-11-24 19:21:42.955206+00	2026-11-24 19:21:46.080831+00
25	CLM-2025-00025	33	33	HEALTH	2025-10-13	2025-10-21	39700.00	Dengue fever - supportive care	VALIDATED	0	LOW	2026-11-24 19:21:42.956851+00	2026-11-24 19:21:46.118133+00
26	CLM-2025-00026	36	36	HEALTH	2025-10-24	2025-10-27	130380.00	Gallstones - laparoscopic cholecystectomy	VALIDATED	0	LOW	2026-11-24 19:21:42.958305+00	2026-11-24 19:21:46.154099+00
27	CLM-2025-00027	18	18	MOTOR	2025-10-27	2025-11-04	39022.60	Rear-ended at a traffic signal	VALIDATED	0	LOW	2026-11-24 19:21:42.959672+00	2026-11-24 19:21:46.201481+00
28	CLM-2025-00028	10	10	MOTOR	2025-11-10	2025-11-17	35164.00	Hit by an unidentified vehicle while parked	VALIDATED	0	LOW	2026-11-24 19:21:42.961071+00	2026-11-24 19:21:46.251255+00
29	CLM-2025-00029	48	48	PROPERTY	2025-11-16	2025-11-17	138414.00	Short-circuit fire in kitchen	VALIDATED	0	LOW	2026-11-24 19:21:42.962518+00	2026-11-24 19:21:46.289964+00
30	CLM-2025-00030	3	3	MOTOR	2025-11-25	2025-11-28	36792.40	Hit by an unidentified vehicle while parked	VALIDATED	0	LOW	2026-11-24 19:21:42.964009+00	2026-11-24 19:21:46.336651+00
31	CLM-2025-00031	26	26	MOTOR	2025-11-26	2025-11-30	21405.20	Hit by an unidentified vehicle while parked	VALIDATED	0	LOW	2026-11-24 19:21:42.96537+00	2026-11-24 19:21:46.385041+00
32	CLM-2025-00032	13	13	MOTOR	2025-12-03	2025-12-07	35553.40	Side collision while turning	VALIDATED	0	LOW	2026-11-24 19:21:42.966849+00	2026-11-24 19:21:46.432689+00
33	CLM-2025-00033	40	40	HEALTH	2025-12-10	2025-12-18	132890.00	Fracture of right radius - open reduction and internal fixation	VALIDATED	0	LOW	2026-11-24 19:21:42.968304+00	2026-11-24 19:21:46.475226+00
34	CLM-2025-00034	59	58	PROPERTY	2025-12-24	2025-12-29	309042.00	Short-circuit fire in kitchen	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.969816+00	2026-11-24 19:21:47.017772+00
35	CLM-2026-00035	32	32	HEALTH	2026-01-09	2026-01-14	103100.00	Gallstones - laparoscopic cholecystectomy	VALIDATED	0	LOW	2026-11-24 19:21:42.971149+00	2026-11-24 19:21:47.05856+00
36	CLM-2026-00036	38	38	HEALTH	2026-01-19	2026-01-27	60350.00	Cataract (left eye) - phacoemulsification with IOL	VALIDATED	0	LOW	2026-11-24 19:21:42.972472+00	2026-11-24 19:21:47.0964+00
37	CLM-2026-00037	14	14	MOTOR	2026-01-20	2026-01-25	48262.00	Front damage after hitting a road divider	VALIDATED	0	LOW	2026-11-24 19:21:42.973848+00	2026-11-24 19:21:47.159174+00
39	CLM-2026-00039	71	70	HEALTH	2026-02-04	2026-02-05	62500.00	Cataract (left eye) - phacoemulsification with IOL	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.976658+00	2026-11-24 19:22:00.694136+00
40	CLM-2026-00040	72	71	HEALTH	2026-02-14	2026-02-22	49670.00	Community-acquired pneumonia - IV antibiotics	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.978051+00	2026-11-24 19:22:00.921082+00
50	CLM-2026-00050	64	63	MOTOR	2026-03-12	2026-03-18	41819.20	Front damage after hitting a road divider	NEEDS_REVIEW	100	HIGH	2026-11-24 19:21:42.992049+00	2026-11-24 19:22:03.348598+00
41	CLM-2026-00041	35	35	HEALTH	2026-02-17	2026-02-26	38470.00	Dengue fever - supportive care	VALIDATED	0	LOW	2026-11-24 19:21:42.979385+00	2026-11-24 19:21:47.669642+00
42	CLM-2026-00042	1	1	MOTOR	2026-02-21	2026-02-22	23729.80	Hit by an unidentified vehicle while parked	VALIDATED	0	LOW	2026-11-24 19:21:42.980784+00	2026-11-24 19:21:47.722231+00
43	CLM-2026-00043	7	7	MOTOR	2026-02-22	2026-02-28	43860.60	Front damage after hitting a road divider	VALIDATED	0	LOW	2026-11-24 19:21:42.982258+00	2026-11-24 19:21:47.771225+00
44	CLM-2026-00044	62	61	PROPERTY	2026-02-23	2026-02-26	201430.00	Short-circuit fire in kitchen	NEEDS_REVIEW	20	MEDIUM	2026-11-24 19:21:42.983694+00	2026-11-24 19:21:48.182515+00
46	CLM-2026-00046	52	52	HEALTH	2026-02-27	2026-03-06	107430.00	Fracture of right radius - open reduction and internal fixation	VALIDATED	0	LOW	2026-11-24 19:21:42.986452+00	2026-11-24 19:21:48.610866+00
47	CLM-2026-00047	55	54	MOTOR	2026-02-28	2026-03-07	34526.80	Front damage after hitting a road divider	VALIDATED	0	LOW	2026-11-24 19:21:42.987816+00	2026-11-24 19:21:48.660187+00
48	CLM-2026-00048	77	76	MOTOR	2026-03-03	2026-03-05	24131.00	Windshield and bonnet damaged by a falling branch	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.989229+00	2026-11-24 19:21:48.894237+00
49	CLM-2026-00049	84	83	MOTOR	2026-03-09	2026-04-23	49265.00	Front damage after hitting a road divider	VALIDATED	5	LOW	2026-11-24 19:21:42.99063+00	2026-11-24 19:21:49.142115+00
51	CLM-2026-00051	25	25	MOTOR	2026-03-26	2026-03-27	22396.40	Rear-ended at a traffic signal	VALIDATED	0	LOW	2026-11-24 19:21:42.993482+00	2026-11-24 19:21:49.588383+00
8	CLM-2025-00008	65	64	MOTOR	2025-06-07	2025-06-10	19623.40	Hit by an unidentified vehicle while parked	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.930689+00	2026-11-24 19:21:57.91867+00
1	CLM-2025-00001	41	41	HEALTH	2025-04-01	2025-04-03	98070.00	Acute appendicitis - laparoscopic appendectomy	VALIDATED	0	LOW	2026-11-24 19:21:42.917022+00	2026-11-24 19:21:43.218939+00
9	CLM-2025-00009	51	51	HEALTH	2025-06-14	2025-07-08	45330.00	Community-acquired pneumonia - IV antibiotics	VALIDATED	0	LOW	2026-11-24 19:21:42.932253+00	2026-11-24 19:21:44.620421+00
45	CLM-2026-00045	73	72	HEALTH	2026-02-23	2026-03-07	33640.00	Dengue fever - supportive care	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.9851+00	2026-11-24 19:21:48.568354+00
52	CLM-2026-00052	78	77	MOTOR	2026-04-14	2026-04-19	30550.20	Front damage after hitting a road divider	NEEDS_REVIEW	20	MEDIUM	2026-11-24 19:21:42.994912+00	2026-11-24 19:21:49.989661+00
53	CLM-2026-00053	74	73	MOTOR	2026-04-15	2026-04-15	34161.00	Side collision while turning	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:42.996489+00	2026-11-24 19:21:50.329532+00
54	CLM-2026-00054	22	22	MOTOR	2026-04-23	2026-04-25	42267.60	Front damage after hitting a road divider	VALIDATED	0	LOW	2026-11-24 19:21:42.997975+00	2026-11-24 19:21:50.387923+00
55	CLM-2026-00055	15	15	MOTOR	2026-05-01	2026-05-01	31836.40	Hit by an unidentified vehicle while parked	VALIDATED	0	LOW	2026-11-24 19:21:42.999369+00	2026-11-24 19:21:50.437303+00
56	CLM-2026-00056	57	56	HEALTH	2026-05-04	2026-05-09	41270.00	Community-acquired pneumonia - IV antibiotics	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:43.000799+00	2026-11-24 19:21:50.973112+00
57	CLM-2026-00057	4	4	MOTOR	2026-05-08	2026-05-11	26727.00	Windshield and bonnet damaged by a falling branch	VALIDATED	0	LOW	2026-11-24 19:21:43.002172+00	2026-11-24 19:21:51.02517+00
58	CLM-2026-00058	34	34	HEALTH	2026-05-08	2026-05-19	35350.00	Community-acquired pneumonia - IV antibiotics	VALIDATED	0	LOW	2026-11-24 19:21:43.00351+00	2026-11-24 19:21:51.066702+00
59	CLM-2026-00059	46	46	PROPERTY	2026-05-10	2026-05-14	184670.00	Short-circuit fire in kitchen	VALIDATED	0	LOW	2026-11-24 19:21:43.00495+00	2026-11-24 19:21:51.10932+00
60	CLM-2026-00060	2	2	MOTOR	2026-05-12	2026-05-13	27977.80	Front damage after hitting a road divider	VALIDATED	0	LOW	2026-11-24 19:21:43.006272+00	2026-11-24 19:21:51.165027+00
61	CLM-2026-00061	19	19	MOTOR	2026-05-15	2026-05-18	30786.20	Front damage after hitting a road divider	VALIDATED	0	LOW	2026-11-24 19:21:43.00762+00	2026-11-24 19:21:51.216137+00
62	CLM-2026-00062	17	17	MOTOR	2026-05-21	2026-05-29	22195.80	Rear-ended at a traffic signal	VALIDATED	0	LOW	2026-11-24 19:21:43.009059+00	2026-11-24 19:21:51.268533+00
63	CLM-2026-00063	47	47	PROPERTY	2026-05-22	2026-05-23	155760.00	Short-circuit fire in kitchen	VALIDATED	0	LOW	2026-11-24 19:21:43.010485+00	2026-11-24 19:21:51.308682+00
64	CLM-2026-00064	24	24	MOTOR	2026-06-01	2026-06-04	36627.20	Side collision while turning	VALIDATED	0	LOW	2026-11-24 19:21:43.011891+00	2026-11-24 19:21:51.359547+00
65	CLM-2026-00065	45	45	PROPERTY	2026-06-04	2026-06-09	131216.00	Water seepage from overhead tank damaged walls and flooring	VALIDATED	0	LOW	2026-11-24 19:21:43.013236+00	2026-11-24 19:21:51.399893+00
66	CLM-2026-00066	23	23	MOTOR	2026-06-06	2026-06-09	41559.60	Hit by an unidentified vehicle while parked	VALIDATED	0	LOW	2026-11-24 19:21:43.01462+00	2026-11-24 19:21:51.451335+00
85	CLM-2026-96897	58	57	MOTOR	2025-05-05	2025-06-05	131475.60	Rear-side collision, tail lamp and door panel damaged	ESCALATED	100	HIGH	2026-11-25 02:36:30.446567+00	2026-11-25 02:45:09.900185+00
68	CLM-2026-00068	31	31	HEALTH	2026-06-15	2026-06-22	49850.00	Dengue fever - supportive care	VALIDATED	0	LOW	2026-11-24 19:21:43.017449+00	2026-11-24 19:21:51.541354+00
69	CLM-2026-00069	63	62	MOTOR	2026-06-15	2026-06-15	41819.20	Front damage after hitting a road divider	NEEDS_REVIEW	100	HIGH	2026-11-24 19:21:43.018843+00	2026-11-24 19:21:51.907926+00
71	CLM-2026-00071	16	16	MOTOR	2026-06-24	2026-06-24	16307.60	Side collision while turning	VALIDATED	0	LOW	2026-11-24 19:21:43.02163+00	2026-11-24 19:21:52.447486+00
72	CLM-2026-00072	69	68	MOTOR	2026-06-24	2026-07-02	40013.80	Hit by an unidentified vehicle while parked	NEEDS_REVIEW	20	MEDIUM	2026-11-24 19:21:43.023127+00	2026-11-24 19:21:52.802419+00
73	CLM-2026-00073	60	59	MOTOR	2026-06-25	2026-06-29	52370.00	Windshield and bonnet damaged by a falling branch	NEEDS_REVIEW	20	MEDIUM	2026-11-24 19:21:43.024522+00	2026-11-24 19:21:53.313438+00
74	CLM-2026-00074	70	69	MOTOR	2026-06-28	2026-07-06	37004.80	Hit by an unidentified vehicle while parked	NEEDS_REVIEW	20	MEDIUM	2026-11-24 19:21:43.026051+00	2026-11-24 19:21:53.762573+00
75	CLM-2026-00075	21	21	MOTOR	2026-06-29	2026-07-04	40556.60	Rear-ended at a traffic signal	VALIDATED	0	LOW	2026-11-24 19:21:43.027467+00	2026-11-24 19:21:53.827661+00
76	CLM-2026-00076	80	79	MOTOR	2026-07-02	2026-07-05	31541.40	Windshield and bonnet damaged by a falling branch	NEEDS_REVIEW	20	MEDIUM	2026-11-24 19:21:43.02898+00	2026-11-24 19:21:54.467284+00
77	CLM-2026-00077	82	81	HEALTH	2026-07-04	2026-07-13	128600.00	Fracture of right radius - open reduction and internal fixation	VALIDATED	5	LOW	2026-11-24 19:21:43.030378+00	2026-11-24 19:21:54.80361+00
78	CLM-2026-00078	27	27	HEALTH	2026-07-17	2026-07-25	112120.00	Gallstones - laparoscopic cholecystectomy	VALIDATED	0	LOW	2026-11-24 19:21:43.031718+00	2026-11-24 19:21:54.850578+00
79	CLM-2026-00079	39	39	HEALTH	2026-07-22	2026-07-30	74720.00	Cataract (left eye) - phacoemulsification with IOL	VALIDATED	0	LOW	2026-11-24 19:21:43.033023+00	2026-11-24 19:21:54.894303+00
80	CLM-2026-00080	81	80	MOTOR	2026-08-09	2026-09-28	53670.00	Windshield and bonnet damaged by a falling branch	NEEDS_REVIEW	30	MEDIUM	2026-11-24 19:21:43.034359+00	2026-11-24 19:21:55.28429+00
81	CLM-2026-00081	66	65	MOTOR	2026-08-27	2026-08-29	19623.40	Hit by an unidentified vehicle while parked	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:43.035754+00	2026-11-24 19:21:55.73924+00
82	CLM-2026-00082	79	78	MOTOR	2026-09-05	2026-09-12	59640.00	Rear-ended at a traffic signal	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:43.037119+00	2026-11-24 19:21:56.182281+00
83	CLM-2026-00083	11	11	MOTOR	2026-09-09	2026-09-12	37453.20	Side collision while turning	VALIDATED	0	LOW	2026-11-24 19:21:43.038536+00	2026-11-24 19:21:56.241693+00
84	CLM-2026-00084	53	53	HEALTH	2026-09-27	2026-10-02	42990.00	Dengue fever - supportive care	VALIDATED	0	LOW	2026-11-24 19:21:43.039975+00	2026-11-24 19:21:56.283463+00
67	CLM-2026-00067	67	66	MOTOR	2026-06-12	2026-06-15	21582.20	Hit by an unidentified vehicle while parked	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:43.016044+00	2026-11-24 19:22:05.329359+00
70	CLM-2026-00070	68	67	MOTOR	2026-06-18	2026-06-18	24461.40	Hit by an unidentified vehicle while parked	NEEDS_REVIEW	40	HIGH	2026-11-24 19:21:43.020215+00	2026-11-24 19:22:06.258422+00
86	CLM-2026-93761	64	63	MOTOR	2026-11-04	2026-11-25	89089.00	this is just for trail	NEEDS_REVIEW	45	HIGH	2026-11-25 06:06:31.638482+00	2026-11-25 06:08:10.92941+00
87	CLM-2026-91097	64	63	MOTOR	2025-10-04	2025-10-05	45000.00	collision	INFO_REQUESTED	45	HIGH	2026-11-27 02:47:48.891244+00	2026-11-27 02:49:03.459366+00
\.


--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.documents (document_id, claim_id, doc_type, filename, sha256, text_content, ocr_engine, uploaded_at) FROM stdin;
1	1	CLAIM_FORM	CLM-2025-00001_1_claim_form.txt	735c4c60459ffaf6935fb9a371366b696e75832541126e98061210c24e9c8d89	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/HLT/2025/000041\nProduct             : Individual Health Policy\nName of Insured     : MOHIT DESHPANDE\nContact Number      : +91 55513 83216\nAddress             : House No. 717, Rohini Sector 9, New Delhi - 110085\nDate of Admission   : 01 April 2025\nPlace of Loss       : Rohini Sector 9, New Delhi\nNature of Loss      : Acute appendicitis - laparoscopic appendectomy\nAmount Claimed      : ₹98,070.00\nDate of Intimation  : 03 April 2025\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.920284+00
2	1	MEDICAL_BILL	CLM-2025-00001_2_medical_bill.txt	4bc6b4133b1cfa2b3d708e867b94be3847f5dd229114e25bb9a80c164a1c72d0	LOTUSGROVE MULTISPECIALITY HOSPITAL\nRohini Sector 9, New Delhi\n\nFINAL HOSPITAL BILL\nBill No: LOB-00015     UHID: 616686\nPatient Name: Mohit Deshpande\nDate of Admission: 01 April 2025\nDate of Discharge: 03 April 2025\nDiagnosis: Acute appendicitis - laparoscopic appendectomy\n------------------------------------------------------------\nRoom charges (2 days @ 3500)                        7,000.00\nProcedure / surgeon fees                           69,500.00\nOperation theatre charges                           9,400.00\nMedicines and consumables                           7,880.00\nLaboratory and radiology                            4,290.00\n------------------------------------------------------------\nNET AMOUNT                                      Rs. 98,070/-\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.920286+00
3	2	CLAIM_FORM	CLM-2025-00002_1_claim_form.txt	f2a3a960b4039fb7313a529812e00d619b62c5e4924a3d5f8094e517d0b89581	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2025/000028\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ GAURAV SHARMA\n  Mobile ................... +91 55468 64179\nSection 3: Loss details\n  Admitted on .............. 24 Apr 2025\n  Location ................. DLF Phase 3, Gurugram\n  Description .............. Community-acquired pneumonia - IV antibiotics\n  Estimated loss ........... INR 69,920.00\n\nSigned by the insured on 06 May 2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.922528+00
4	2	MEDICAL_BILL	CLM-2025-00002_2_medical_bill.txt	99ae6b93ef87c22fce02c2afd213b0d56131924d25453f2e5a3a458297a1beb2	FAIRHAVEN MULTISPECIALITY HOSPITAL\nDLF Phase 3, Gurugram\n\nFINAL HOSPITAL BILL\nBill No: FAB-00002     UHID: 181690\nPatient Name: Gaurav Sharma\nDate of Admission: 24/04/2025\nDate of Discharge: 30/04/2025\nDiagnosis: Community-acquired pneumonia - IV antibiotics\n------------------------------------------------------------\nRoom charges (6 days @ 6000)                       36,000.00\nMedicines and consumables                          25,660.00\nLaboratory and radiology                            8,260.00\n------------------------------------------------------------\nNET AMOUNT                                        ₹69,920.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.922531+00
5	3	CLAIM_FORM	CLM-2025-00003_1_claim_form.txt	cccb8d01fd3566780361f83ec37adb5a317c4df8894a49df8a91dd4f01a48583	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2025/000058\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ Deepak Singh\n  Mobile ................... +91 55541 32403\nSection 3: Loss details\n  Incident on .............. 05.05.2025\n  Location ................. Dwarka Sector 12, New Delhi\n  Description .............. Hit by an unidentified vehicle while parked\n  Vehicle .................. DL 9C ZV 9480 (Tata Punch)\n  Estimated loss ........... ₹1,31,475.60\n\nSigned by the insured on 05.05.2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.9243+00
6	3	INVOICE	CLM-2025-00003_2_invoice.txt	8ce9502eac740552d8a40611633259a08f19162211688a71c66d78021548241a	ARCLIGHT CAR CLINIC\nDwarka Sector 12, New Delhi - 110078     GSTIN: 07AABKT1703K1Z1\n\nTAX INVOICE\nInvoice No: ARC/00031          Date: 10/05/2025\nCustomer: D. Singh     Vehicle: DL 9C ZV 9480     Model: Tata Punch\nInsurance Policy: NW/MTR/2025/000058\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Tail lamp (RH)                             1        6,180.00\n2   Quarter panel (RH)                         1       15,830.00\n3   Rear door panel (RH)                       1       24,110.00\n4   Chassis alignment and structural repair    1       54,920.00\n5   Labour charges                             1       10,380.00\n----------------------------------------------------------------\n                                       Sub-total     1,11,420.00\n                                       GST @ 18%       20,055.60\n                                     GRAND TOTAL Rs. 1,31,475.60\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.924303+00
7	3	POLICE_REPORT	CLM-2025-00003_3_police_report.txt	1b98952fb138bdf9e714b98512f56a3b4fe1bd1e257fc55f3152ddb39186d149	GENERAL DIARY ENTRY - LOCAL POLICE STATION, NEW DELHI\nG.D. No. 743B dated 05.05.2025\n\nOn 05.05.2025 at about 07:05 hrs, the complainant DEEPAK SINGH, r/o House No. 836, Dwarka Sector 12, New Delhi - 110078, reported that their vehicle DL 9C ZV 9480 (Tata Punch) was damaged near Dwarka Sector 12: hit by an unidentified vehicle while parked. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.924303+00
8	4	CLAIM_FORM	CLM-2025-00004_1_claim_form.txt	7249417650ee9a91b809bc404ecf4e58826e23a4d1d863b3eddc16034a9a22e8	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/HLT/2024/000042\nProduct             : Individual Health Policy\nName of Insured     : KUNAL VERMA\nContact Number      : +91 55482 69372\nAddress             : House No. 44, Sector 62, Noida - 201309\nDate of Admission   : 2025-05-08\nPlace of Loss       : Sector 62, Noida\nNature of Loss      : Fracture of right radius - open reduction and internal fixation\nAmount Claimed      : INR 1,26,840.00\nDate of Intimation  : 2025-05-18\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.926157+00
9	4	MEDICAL_BILL	CLM-2025-00004_2_medical_bill.txt	a27eca5180e73381df6cea19ef564f3ab7c69e2799e4fc853976811be15bf097	BRIGHTWELL MEDICAL CENTRE\nSector 62, Noida\n\nFINAL HOSPITAL BILL\nBill No: BRB-00016     UHID: 105261\nPatient Name: KUNAL VERMA\nDate of Admission: 2025-05-08\nDate of Discharge: 2025-05-12\nDiagnosis: Fracture of right radius - open reduction and internal fixation\n------------------------------------------------------------\nRoom charges (4 days @ 6000)                       24,000.00\nProcedure / surgeon fees                           71,700.00\nOperation theatre charges                          15,200.00\nMedicines and consumables                          11,860.00\nLaboratory and radiology                            4,080.00\n------------------------------------------------------------\nNET AMOUNT                                      ₹1,26,840.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.926159+00
10	5	CLAIM_FORM	CLM-2025-00005_1_claim_form.txt	86571c6767e8ed4674027264cffa3751c79db7da7b3a3371806e47ae40253805	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000056\n\nDear Sir/Madam,\n\nI, Vikram Rao, residing at House No. 22, DLF Phase 3, Gurugram - 122002, wish to intimate a claim under the above policy. On 20 May 2025, my vehicle HR 26 ZY 8612 (Hyundai i20) was damaged: front damage after hitting a road divider.\nI request reimbursement of Rs 46350.40 as per the attached documents.\n\nYours faithfully,\nVikram Rao\nDate: 28 May 2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.927974+00
11	5	INVOICE	CLM-2025-00005_2_invoice.txt	9f4e6e7599a6af094e7948a2a7344960daf16a07377b0cf365b55be4ac294d02	JOB CARD CUM BILL - Juniper Auto Repairs, DLF Phase 3, Gurugram\nBill No. JUN/00030 | Dated 22 May 2025\nVehicle HR 26 ZY 8612 (Hyundai i20), owner VIKRAM RAO\nAccident date as reported by customer: 20-05-2025\n\nWork done:\n - Radiator ........ Rs. 10,680/-\n - Front bumper assembly ........ Rs. 10,450/-\n - Headlamp assembly (RH) ........ Rs. 10,610/-\n - Labour (denting, painting, fitting) ........ Rs. 7,540/-\n\nSub-total Rs. 39,280/-; GST 18% Rs. 7,070.40\nNET PAYABLE: Rs 46350.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.927976+00
12	5	POLICE_REPORT	CLM-2025-00005_3_police_report.txt	71e57644347b3a52d318340da0bbcb8474c226625a8eeabaf919a3984ce69523	ACCIDENT REPORT - TRAFFIC POLICE, GURUGRAM\nReport No: TR/GUR/2025/3925\nDate & time of accident: 20 May 2025, 14:30\nVehicle involved: HR 26 ZY 8612 (Hyundai i20)\nReported by: Vikram Rao\nLocation: DLF Phase 3, Gurugram\nRemarks: Front damage after hitting a road divider. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.927977+00
13	6	CLAIM_FORM	CLM-2025-00006_1_claim_form.txt	29d7d07b0ec9f6b7fe709ce73504196405537499a9500af41eaa0da57fa08340	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2024/000076\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ MOHIT SETHI\n  Mobile ................... +91 55160 33224\nSection 3: Loss details\n  Admitted on .............. 2025-05-20\n  Location ................. Sector 15, Faridabad\n  Description .............. Community-acquired pneumonia - IV antibiotics\n  Estimated loss ........... INR 48,700.00\n\nSigned by the insured on 2025-05-30\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.929663+00
14	6	MEDICAL_BILL	CLM-2025-00006_2_medical_bill.txt	3f81f967e3e283bc600ed6ec56a461083bfcfee649a041448b82a9fdf07c1cdd	HOLLYFIELD MEDICAL CENTRE\nSector 15, Faridabad\n\nFINAL HOSPITAL BILL\nBill No: HOB-00025     UHID: 985723\nPatient Name: Yash Patel\nDate of Admission: 2025-05-20\nDate of Discharge: 2025-05-26\nDiagnosis: Community-acquired pneumonia - IV antibiotics\n------------------------------------------------------------\nRoom charges (6 days @ 3500)                       21,000.00\nMedicines and consumables                          19,550.00\nLaboratory and radiology                            8,150.00\n------------------------------------------------------------\nNET AMOUNT                                        ₹48,700.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.929665+00
15	7	CLAIM_FORM	CLM-2025-00007_1_claim_form.txt	4cc9919d858988dca0743ce44622fa6454fe3769e7777a2a57278ed18b8e42b9	CLAIM FORM - PROPERTY\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/PRP/2024/000043\n  Product .................. Home Shield Policy\nSection 2: Insured person\n  Full name ................ VIVAAN PATEL\n  Mobile ................... +91 55623 41494\nSection 3: Loss details\n  Incident on .............. 2025-05-21\n  Location ................. Rohini Sector 9, New Delhi\n  Description .............. Short-circuit fire in kitchen\n  Estimated loss ........... INR 1,32,750.00\n\nSigned by the insured on 2025-05-23\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.931189+00
16	7	INVOICE	CLM-2025-00007_2_invoice.txt	f7bc83ce7a902751703a44034aa253a08d578bd7fe95c88440a6cc1eafd95659	BRICKFIELD HOME REPAIRS\nNew Delhi\n\nTAX INVOICE\nInvoice No: BRI-0001    Date: 01/06/2025\nClient: V. Patel, House No. 50, Rohini Sector 9, New Delhi - 110085\n------------------------------------------------------------\nElectrical rewiring (kitchen)                      15,100.00\nModular kitchen cabinet replacement                58,400.00\nSmoke cleaning and repainting                      27,300.00\nLabour and site supervision                        11,700.00\n------------------------------------------------------------\nSub-total                                        1,12,500.00\nGST 18%                                            20,250.00\nTOTAL                                           ₹1,32,750.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.931192+00
17	8	CLAIM_FORM	CLM-2025-00008_1_claim_form.txt	c74d8e6a34f5e73fb253c5c21c563a47b21a7f0d01ed4ee4d9f036908c76fed2	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2024/000065\nProduct             : Private Car Package Policy\nName of Insured     : ADITYA BHATT\nContact Number      : +91 55742 89994\nAddress             : House No. 835, Koramangala, Bengaluru - 560034\nDate of Loss        : 07 Jun 2025\nPlace of Loss       : Koramangala, Bengaluru\nVehicle Reg. No.    : KA 01 ZY 8285\nNature of Loss      : Hit by an unidentified vehicle while parked\nAmount Claimed      : INR 19,623.40\nDate of Intimation  : 10 Jun 2025\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.932781+00
18	8	INVOICE	CLM-2025-00008_2_invoice.txt	d48b94828588b60557ba5e39b5ea115829b3874cc4c05a01f33f580711f9c5aa	KESTREL CAR CLINIC\nKoramangala, Bengaluru - 560034     GSTIN: 29AABHT1666K1Z0\n\nTAX INVOICE\nInvoice No: KES/00034          Date: 11-06-2025\nCustomer: Aditya Bhatt     Vehicle: KA 01 ZY 8285     Model: Tata Punch\nInsurance Policy: NW/MTR/2024/000065\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Quarter panel (RH)                         1        8,800.00\n2   Tail lamp (RH)                             1        2,540.00\n3   Labour charges                             1        5,290.00\n----------------------------------------------------------------\n                                       Sub-total       16,630.00\n                                       GST @ 18%        2,993.40\n                                     GRAND TOTAL     Rs 19623.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.932783+00
19	8	POLICE_REPORT	CLM-2025-00008_3_police_report.txt	7c4a9f133eb9e66e1e969fcf62f0cfb2b586f71982927aeebe8658b1bd4a23f6	ACCIDENT REPORT - TRAFFIC POLICE, BENGALURU\nReport No: TR/BEN/2025/5375\nDate & time of accident: 07 Jun 2025, 07:20\nVehicle involved: KA 01 ZY 8285 (Tata Punch)\nReported by: ADITYA BHATT\nLocation: Koramangala, Bengaluru\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.932784+00
53	22	POLICE_REPORT	CLM-2025-00022_3_police_report.txt	3e2840cb3c8f42f85f5f32440e20d30fa233082e6f8daaa47920d08d4b5b625f	ACCIDENT REPORT - TRAFFIC POLICE, FARIDABAD\nReport No: TR/FAR/2025/4134\nDate & time of accident: 08 Oct 2025, 12:40\nVehicle involved: HR 51 ZX 3386 (Hyundai Creta)\nReported by: Manish Chopra\nLocation: Sector 15, Faridabad\nRemarks: Side collision while turning. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.954216+00
20	9	CLAIM_FORM	CLM-2025-00009_1_claim_form.txt	3a0df9e68f4456571bda9b64cb45a1703ab8cc76f419e54be2f57d2608888f84	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/HLT/2025/000051\n\nDear Sir/Madam,\n\nI, Harpreet Chauhan, residing at House No. 83, Andheri West, Mumbai - 400058, wish to intimate a claim under the above policy. I was admitted to hospital on 14 June 2025 for community-acquired pneumonia - IV antibiotics.\nI request reimbursement of ₹45,330.00 as per the attached documents.\n\nYours faithfully,\nHarpreet Chauhan\nDate: 08-07-2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.934353+00
21	9	MEDICAL_BILL	CLM-2025-00009_2_medical_bill.txt	77b1eba2f3fb18f10efc58f87a971ab6a0c8d1603acac680d1cb0fff0ebfa84d	Sunvale Medical Centre\nDISCHARGE SUMMARY AND BILLING NOTE\n\nHARPREET CHAUHAN was admitted on 14 June 2025 with community-acquired pneumonia and was managed with IV antibiotics. The patient was discharged in stable condition on 18 June 2025.\n\nFinal bill no. SUB-00017 amounting to INR 45,330.00 has been settled in full.\nBreak-up: Room charges (4 days @ 3500) Rs. 14,000/-; Medicines and consumables Rs. 22,670/-; Laboratory and radiology Rs. 8,660/-.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.934356+00
22	10	CLAIM_FORM	CLM-2025-00010_1_claim_form.txt	57d8f934696aaff6a6aa616f1659095b92362fc20f1537f6c154dbc99cb25477	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2024/000006\nProduct             : Private Car Package Policy\nName of Insured     : POOJA BOSE\nContact Number      : +91 55934 69760\nAddress             : House No. 610, Sector 62, Noida - 201309\nDate of Loss        : 24 Jun 2025\nPlace of Loss       : Sector 62, Noida\nVehicle Reg. No.    : UP 16 ZY 7603\nNature of Loss      : Rear-ended at a traffic signal\nAmount Claimed      : Rs. 24,225.40\nDate of Intimation  : 29 Jun 2025\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.936085+00
23	10	INVOICE	CLM-2025-00010_2_invoice.txt	6d3c164d27247775375a2303d57bcf5651d00f021254ff8bfcd78259995ca038	JOB CARD CUM BILL - Juniper Motor Works, Sector 62, Noida\nBill No. JUN/00006 | Dated 27 Jun 2025\nVehicle UP 16 ZY 7603 (Kia Seltos), owner POOJA BOSE\nAccident date as reported by customer: 24 June 2025\n\nWork done:\n - Tail lamp (RH) ........ Rs. 2,880/-\n - Boot lid panel ........ Rs. 13,140/-\n - Labour (denting, painting, fitting) ........ Rs. 4,510/-\n\nSub-total Rs. 20,530/-; GST 18% Rs. 3,695.40\nNET PAYABLE: Rs 24225.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.936088+00
24	10	POLICE_REPORT	CLM-2025-00010_3_police_report.txt	48b661e11bef85b332fd43eb67637cc1fff668b02a2a7e02e0a7d56a4928b61c	GENERAL DIARY ENTRY - LOCAL POLICE STATION, NOIDA\nG.D. No. 680B dated 24.06.2025\n\nOn 24.06.2025 at about 21:50 hrs, the complainant Pooja Bose, r/o House No. 610, Sector 62, Noida - 201309, reported that their vehicle UP 16 ZY 7603 (Kia Seltos) was damaged near Sector 62: rear-ended at a traffic signal. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.936089+00
25	11	CLAIM_FORM	CLM-2025-00011_1_claim_form.txt	afa8c222d3c908d54d71ce5390038cfd6cedc3a5e97b7fd2aac94c5225327dcb	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000009\n\nDear Sir/Madam,\n\nI, Arjun Khan, residing at House No. 733, Powai, Mumbai - 400076, wish to intimate a claim under the above policy. On 26 June 2025, my vehicle MH 03 ZX 6628 (Kia Seltos) was damaged: hit by an unidentified vehicle while parked.\nI request reimbursement of INR 36,084.40 as per the attached documents.\n\nYours faithfully,\nArjun Khan\nDate: 03 Jul 2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.937772+00
26	11	INVOICE	CLM-2025-00011_2_invoice.txt	1447f5b660ed0c379d7beaa9ff07e4e97cfac56657f4d6675c7a3a6e601a294e	JOB CARD CUM BILL - Ambergate Car Clinic, Powai, Mumbai\nBill No. AMB/00009 | Dated 30 Jun 2025\nVehicle MH 03 ZX 6628 (Kia Seltos), owner ARJUN KHAN\nAccident date as reported by customer: 26-06-2025\n\nWork done:\n - Tail lamp (RH) ........ Rs. 2,450/-\n - Rear door panel (RH) ........ Rs. 13,520/-\n - Quarter panel (RH) ........ Rs. 7,810/-\n - Labour (denting, painting, fitting) ........ Rs. 6,800/-\n\nSub-total Rs. 30,580/-; GST 18% Rs. 5,504.40\nNET PAYABLE: ₹36,084.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.937775+00
27	11	POLICE_REPORT	CLM-2025-00011_3_police_report.txt	042c2660f433ffbd0de3a92388a482d5efa20bfd02517b72bb9034121adf85f4	ACCIDENT REPORT - TRAFFIC POLICE, MUMBAI\nReport No: TR/MUM/2025/6999\nDate & time of accident: 26 Jun 2025, 07:30\nVehicle involved: MH 03 ZX 6628 (Kia Seltos)\nReported by: Arjun Khan\nLocation: Powai, Mumbai\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.937776+00
28	12	CLAIM_FORM	CLM-2025-00012_1_claim_form.txt	b2658de758186a901613e09ea8931a1981cf15a1f72629877f6a8d8d40ad29ba	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/HLT/2025/000029\nProduct             : Individual Health Policy\nName of Insured     : Imran Verma\nContact Number      : +91 55825 58119\nAddress             : House No. 644, Sector 62, Noida - 201309\nDate of Admission   : 2025-07-15\nPlace of Loss       : Sector 62, Noida\nNature of Loss      : Community-acquired pneumonia - IV antibiotics\nAmount Claimed      : Rs 40530.00\nDate of Intimation  : 2025-07-20\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.939306+00
29	12	MEDICAL_BILL	CLM-2025-00012_2_medical_bill.txt	a4c29cb2f8694062a4263a44da999f87b58e5008a00359db9c9569697d68e36e	GREENMEADOW MULTISPECIALITY HOSPITAL\nSector 62, Noida\n\nFINAL HOSPITAL BILL\nBill No: GRB-00003     UHID: 893170\nPatient Name: IMRAN VERMA\nDate of Admission: 15 July 2025\nDate of Discharge: 19 July 2025\nDiagnosis: Community-acquired pneumonia - IV antibiotics\n------------------------------------------------------------\nRoom charges (4 days @ 4500)                       18,000.00\nMedicines and consumables                          13,780.00\nLaboratory and radiology                            8,750.00\n------------------------------------------------------------\nNET AMOUNT                                        ₹40,530.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.939308+00
30	13	CLAIM_FORM	CLM-2025-00013_1_claim_form.txt	34e5a423fe5116d85591945634c3833275b6b560caed0c01e3765321a76e1232	CLAIM FORM - PROPERTY\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/PRP/2024/000049\n  Product .................. Home Shield Policy\nSection 2: Insured person\n  Full name ................ LAKSHMI SETHI\n  Mobile ................... +91 55648 17150\nSection 3: Loss details\n  Incident on .............. 17 July 2025\n  Location ................. Lajpat Nagar, New Delhi\n  Description .............. Water seepage from overhead tank damaged walls and flooring\n  Estimated loss ........... Rs. 1,14,342/-\n\nSigned by the insured on 21 July 2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.940708+00
31	13	INVOICE	CLM-2025-00013_2_invoice.txt	4d6a82feefb3435dee04e68f7de03836ce0f430049b665d9f179a68e030e6535	Brickfield Home Repairs - Repair Bill\nBill BRI-0007 dated 01 August 2025\nWork carried out at the residence of L. Sethi after the incident of 17 Jul 2025:\n  * Wall plastering and waterproofing: Rs. 23,500/-\n  * Replacement of damaged vitrified flooring: Rs. 46,500/-\n  * Repainting of affected rooms: Rs. 16,800/-\n  * Labour: Rs. 10,100/-\nTotal payable (incl. 18% GST): Rs. 1,14,342/-\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.94071+00
32	14	CLAIM_FORM	CLM-2025-00014_1_claim_form.txt	c727bac23c2f166c975df6cf340d6156898b46a44531dd443a1a9e1cbd2198da	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/HLT/2025/000037\nProduct             : Individual Health Policy\nName of Insured     : VARUN PILLAI\nContact Number      : +91 55760 56652\nAddress             : House No. 135, Andheri West, Mumbai - 400058\nDate of Admission   : 2025-07-30\nPlace of Loss       : Andheri West, Mumbai\nNature of Loss      : Dengue fever - supportive care\nAmount Claimed      : Rs 40620.00\nDate of Intimation  : 2025-08-05\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.942155+00
33	14	MEDICAL_BILL	CLM-2025-00014_2_medical_bill.txt	d7a3ea9eda016b985e1e0886908ddd889f854518e750f4c976915c7c83816d35	SUNVALE MEDICAL CENTRE\nAndheri West, Mumbai\n\nFINAL HOSPITAL BILL\nBill No: SUB-00011     UHID: 954105\nPatient Name: VARUN PILLAI\nDate of Admission: 30.07.2025\nDate of Discharge: 05.08.2025\nDiagnosis: Dengue fever - supportive care\n------------------------------------------------------------\nRoom charges (6 days @ 3500)                       21,000.00\nMedicines and consumables                          14,450.00\nLaboratory and radiology                            5,170.00\n------------------------------------------------------------\nNET AMOUNT                                      Rs. 40,620/-\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.942157+00
34	15	CLAIM_FORM	CLM-2025-00015_1_claim_form.txt	951df999ff735594e7dea13d4860b6d2a325ca72c1496f3ed9d315b5f6c26c4a	CLAIM FORM - PROPERTY\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/PRP/2025/000083\n  Product .................. Home Shield Policy\nSection 2: Insured person\n  Full name ................ DEEPAK MALHOTRA\n  Mobile ................... +91 55541 76094\nSection 3: Loss details\n  Incident on .............. 31.07.2025\n  Location ................. Kothrud, Pune\n  Description .............. Short-circuit fire in kitchen\n  Estimated loss ........... Rs 180068.00\n\nSigned by the insured on 04.08.2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.943794+00
35	16	CLAIM_FORM	CLM-2025-00016_1_claim_form.txt	9986c22354fd6da23a4e6161be2b7ca639c2e92cd56d3af1edab8c839db292e6	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000008\n\nDear Sir/Madam,\n\nI, Imran Sharma, residing at House No. 729, Gomti Nagar, Lucknow - 226010, wish to intimate a claim under the above policy. On 12 August 2025, my vehicle UP 32 ZW 8489 (Hyundai Creta) was damaged: front damage after hitting a road divider.\nI request reimbursement of INR 45,300.20 as per the attached documents.\n\nYours faithfully,\nImran Sharma\nDate: 12.08.2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.945214+00
36	16	INVOICE	CLM-2025-00016_2_invoice.txt	6d0ab8f865f63731439d1af93ee21f295b381a8f5caab42e73aee084b5ed16a6	MARIGOLD AUTO REPAIRS\nGomti Nagar, Lucknow - 226010     GSTIN: 09AABFT1777K1Z3\n\nTAX INVOICE\nInvoice No: MAR/00008          Date: 16.08.2025\nCustomer: I. Sharma     Vehicle: UP 32 ZW 8489     Model: Hyundai Creta\nInsurance Policy: NW/MTR/2025/000008\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Radiator                                   1        9,290.00\n2   Headlamp assembly (RH)                     1       10,440.00\n3   Front bumper assembly                      1       11,200.00\n4   Labour charges                             1        7,460.00\n----------------------------------------------------------------\n                                       Sub-total       38,390.00\n                                       GST @ 18%        6,910.20\n                                     GRAND TOTAL   Rs. 45,300.20\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.945217+00
37	16	POLICE_REPORT	CLM-2025-00016_3_police_report.txt	d7adb4f2446edb6fc44a5dfe7b7cfb04115d622932ef83e96a53083ea49f4ed6	GENERAL DIARY ENTRY - LOCAL POLICE STATION, LUCKNOW\nG.D. No. 324B dated 12.08.2025\n\nOn 12.08.2025 at about 11:20 hrs, the complainant Imran Sharma, r/o House No. 729, Gomti Nagar, Lucknow - 226010, reported that their vehicle UP 32 ZW 8489 (Hyundai Creta) was damaged near Gomti Nagar: front damage after hitting a road divider. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.945218+00
38	17	CLAIM_FORM	CLM-2025-00017_1_claim_form.txt	44be7d74bb1a43c56e8466fa2b1f4d7463e5ef8a809906ce260497f6da330114	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2024/000054\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ KUNAL DESHPANDE\n  Mobile ................... +91 55918 27311\nSection 3: Loss details\n  Incident on .............. 12/08/2025\n  Location ................. Madhapur, Hyderabad\n  Description .............. Side collision while turning\n  Vehicle .................. TG 07 ZV 5736 (Maruti Swift)\n  Estimated loss ........... INR 29,039.80\n\nSigned by the insured on 18/08/2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.946877+00
39	17	INVOICE	CLM-2025-00017_2_invoice.txt	e5a42246ecac209f578ae0cc69d37871f5bfe8cba7ba02c0415a5f2702d815c0	Ambergate Auto Repairs | Payment Receipt\nReceipt No: AMB/00028    Date: 16-08-2025\nReceived from K. Deshpande towards accident repairs of vehicle TG 07 ZV 5736.\nTotal received: INR 29,039.80 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.946879+00
40	17	POLICE_REPORT	CLM-2025-00017_3_police_report.txt	dfcbc116b671999933b756266686a65991b693ae8c6e153ef91b5329c58cd83b	GENERAL DIARY ENTRY - LOCAL POLICE STATION, HYDERABAD\nG.D. No. 540B dated 12.08.2025\n\nOn 12.08.2025 at about 11:30 hrs, the complainant KUNAL DESHPANDE, r/o House No. 760, Madhapur, Hyderabad - 500081, reported that their vehicle TG 07 ZV 5736 (Maruti Swift) was damaged near Madhapur: side collision while turning. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.94688+00
41	18	CLAIM_FORM	CLM-2025-00018_1_claim_form.txt	237a9f1d59a52ba5a6d40d04ea37b5c074832d9088b1e4c45aa953b842d8065e	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/PRP/2025/000044\n\nDear Sir/Madam,\n\nI, Farah Verma, residing at House No. 812, Lajpat Nagar, New Delhi - 110024, wish to intimate a claim under the above policy. On 01 September 2025, my home suffered damage: false ceiling collapse after heavy rain.\nI request reimbursement of ₹1,24,608.00 as per the attached documents.\n\nYours faithfully,\nFarah Verma\nDate: 04 September 2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.948308+00
42	18	INVOICE	CLM-2025-00018_2_invoice.txt	31cc07de2646669db4ba1332fa9ef1f3f0682c72cddb6eca45525cb6fe85da2a	BRICKFIELD HOME REPAIRS\nNew Delhi\n\nTAX INVOICE\nInvoice No: BRI-0002    Date: 09 Sep 2025\nClient: Farah Verma, House No. 812, Lajpat Nagar, New Delhi - 110024\n------------------------------------------------------------\nFalse ceiling replacement                          53,600.00\nRoof waterproofing treatment                       33,700.00\nRepair of light fixtures                            6,200.00\nLabour and site supervision                        12,100.00\n------------------------------------------------------------\nSub-total                                        1,05,600.00\nGST 18%                                            19,008.00\nTOTAL                                           ₹1,24,608.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.94831+00
43	19	CLAIM_FORM	CLM-2025-00019_1_claim_form.txt	ae5fc665968bad8c695d867ea8c067537908cb5451dbaaa52de63249276466da	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000005\n\nDear Sir/Madam,\n\nI, Aditi Sharma, residing at House No. 563, Gomti Nagar, Lucknow - 226010, wish to intimate a claim under the above policy. On 15 September 2025, my vehicle UP 32 ZV 6345 (Toyota Innova Crysta) was damaged: rear-ended at a traffic signal.\nI request reimbursement of Rs 32414.60 as per the attached documents.\n\nYours faithfully,\nAditi Sharma\nDate: 2025-09-17\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.94982+00
44	19	INVOICE	CLM-2025-00019_2_invoice.txt	707d9a9932db85f6879f156e56470b0c8bb959812eaa44dc7faf7b8d771da3ca	JOB CARD CUM BILL - Silverfern Car Clinic, Gomti Nagar, Lucknow\nBill No. SIL/00005 | Dated 17 Sep 2025\nVehicle UP 32 ZV 6345 (Toyota Innova Crysta), owner A. Sharma\nAccident date as reported by customer: 15-09-2025\n\nWork done:\n - Boot lid panel ........ Rs. 14,130/-\n - Rear bumper assembly ........ Rs. 8,020/-\n - Labour (denting, painting, fitting) ........ Rs. 5,320/-\n\nSub-total Rs. 27,470/-; GST 18% Rs. 4,944.60\nNET PAYABLE: ₹32,414.60\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.949823+00
45	19	POLICE_REPORT	CLM-2025-00019_3_police_report.txt	1eb8f3048682583e23341aa88dd4f2d44f256432c2ede815842cca45d21273ef	ACCIDENT REPORT - TRAFFIC POLICE, LUCKNOW\nReport No: TR/LUC/2025/9502\nDate & time of accident: 15 Sep 2025, 22:05\nVehicle involved: UP 32 ZV 6345 (Toyota Innova Crysta)\nReported by: ADITI SHARMA\nLocation: Gomti Nagar, Lucknow\nRemarks: Rear-ended at a traffic signal. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.949824+00
46	20	CLAIM_FORM	CLM-2025-00020_1_claim_form.txt	357b2fbc1f4e335829c63050e8a8add4176a8082f6141880aeb97684af77c1af	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/HLT/2025/000061\nProduct             : Individual Health Policy\nName of Insured     : Nandini Pillai\nContact Number      : +91 55505 76861\nAddress             : House No. 437, Gomti Nagar, Lucknow - 226010\nDate of Admission   : 18-09-2025\nPlace of Loss       : Gomti Nagar, Lucknow\nNature of Loss      : Cataract (left eye) - phacoemulsification with IOL\nAmount Claimed      : ₹94,050.00\nDate of Intimation  : 26-09-2025\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.95126+00
47	20	MEDICAL_BILL	CLM-2025-00020_2_medical_bill.txt	4385ac4ecd357e000142e1f65429f64ea090fff0bbb7d0ba33ac9542466932dd	Sunvale Multispeciality Hospital\nDISCHARGE SUMMARY AND BILLING NOTE\n\nNandini Pillai was admitted on 18 September 2025 with cataract (left eye) and was managed with phacoemulsification with IOL. The patient was discharged in stable condition on 19 September 2025.\n\nFinal bill no. SUB-00021 amounting to Rs. 69,670/- has been settled in full.\nBreak-up: Room charges (1 day @ 3500) Rs. 3,500/-; Procedure / surgeon fees Rs. 36,900/-; Operation theatre charges Rs. 17,700/-; Medicines and consumables Rs. 2,800/-; Laboratory and radiology Rs. 8,770/-.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.951262+00
48	21	CLAIM_FORM	CLM-2025-00021_1_claim_form.txt	ab0ee96e06474270137499905886cb3be05bd55727c6dedbf9667afd2de9c8c4	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2024/000020\nProduct             : Private Car Package Policy\nName of Insured     : Ananya Patel\nContact Number      : +91 55218 59445\nAddress             : House No. 261, Whitefield, Bengaluru - 560066\nDate of Loss        : 01 October 2025\nPlace of Loss       : Whitefield, Bengaluru\nVehicle Reg. No.    : KA 53 ZY 2853\nNature of Loss      : Front damage after hitting a road divider\nAmount Claimed      : INR 34,432.40\nDate of Intimation  : 03 October 2025\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.952695+00
49	21	INVOICE	CLM-2025-00021_2_invoice.txt	eb7af3e79f647db002e4c96997535f416fa0f9fe82d9f5d10be9d72f075ac1dc	JOB CARD CUM BILL - Silverfern Auto Repairs, Whitefield, Bengaluru\nBill No. SIL/00020 | Dated 04 Oct 2025\nVehicle KA 53 ZY 2853 (Hyundai i20), owner ANANYA PATEL\nAccident date as reported by customer: 2025-10-01\n\nWork done:\n - Front bumper assembly ........ Rs. 12,450/-\n - Radiator ........ Rs. 10,480/-\n - Labour (denting, painting, fitting) ........ Rs. 6,250/-\n\nSub-total Rs. 29,180/-; GST 18% Rs. 5,252.40\nNET PAYABLE: Rs 34432.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.952697+00
50	21	POLICE_REPORT	CLM-2025-00021_3_police_report.txt	bdab0d37587c14d3f774605f8fae3b88d973fde1b1ef5f51465db79b85f5aacc	ACCIDENT REPORT - TRAFFIC POLICE, BENGALURU\nReport No: TR/BEN/2025/1082\nDate & time of accident: 01 Oct 2025, 19:50\nVehicle involved: KA 53 ZY 2853 (Hyundai i20)\nReported by: Ananya Patel\nLocation: Whitefield, Bengaluru\nRemarks: Front damage after hitting a road divider. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.952698+00
51	22	CLAIM_FORM	CLM-2025-00022_1_claim_form.txt	7f87db9591e8a737a35c51b63c0d19110424520fef3856db3d79c7f7e94f964a	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2025/000012\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ Manish Chopra\n  Mobile ................... +91 55272 34454\nSection 3: Loss details\n  Incident on .............. 2025-10-08\n  Location ................. Sector 15, Faridabad\n  Description .............. Side collision while turning\n  Vehicle .................. HR 51 ZX 3386 (Hyundai Creta)\n  Estimated loss ........... ₹32,237.60\n\nSigned by the insured on 2025-10-10\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.954213+00
52	22	INVOICE	CLM-2025-00022_2_invoice.txt	2e14780a47d6076131d8d6e93d0c0e1f8c8e54854e1cf1f93cdbfe00188368ea	JOB CARD CUM BILL - Tealbrook Car Clinic, Sector 15, Faridabad\nBill No. TEA/00012 | Dated 10 Oct 2025\nVehicle HR 51 ZX 3386 (Hyundai Creta), owner M. Chopra\nAccident date as reported by customer: 08.10.2025\n\nWork done:\n - Fender (LH) ........ Rs. 5,220/-\n - ORVM assembly (LH) ........ Rs. 4,080/-\n - Front door panel (LH) ........ Rs. 13,970/-\n - Labour (denting, painting, fitting) ........ Rs. 4,050/-\n\nSub-total Rs. 27,320/-; GST 18% Rs. 4,917.60\nNET PAYABLE: INR 32,237.60\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.954215+00
54	23	CLAIM_FORM	CLM-2025-00023_1_claim_form.txt	d3a3a4c7a3500239b79701c67602698a356c2f97bf5adc79c8f5c24bfa3a92e4	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/HLT/2025/000030\nProduct             : Individual Health Policy\nName of Insured     : ISHITA MENON\nContact Number      : +91 55479 82973\nAddress             : House No. 703, Malviya Nagar, Jaipur - 302017\nDate of Admission   : 12 Oct 2025\nPlace of Loss       : Malviya Nagar, Jaipur\nNature of Loss      : Acute appendicitis - laparoscopic appendectomy\nAmount Claimed      : Rs 93400.00\nDate of Intimation  : 15 Oct 2025\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.955653+00
55	23	MEDICAL_BILL	CLM-2025-00023_2_medical_bill.txt	8ac5667647c1fdb5e4b635ccc729112d3a8e6d92538a5f52c4876f8a3e930c0c	Willowmere Medical Centre\nDISCHARGE SUMMARY AND BILLING NOTE\n\nI. Menon was admitted on 12 October 2025 with acute appendicitis and was managed with laparoscopic appendectomy. The patient was discharged in stable condition on 15 October 2025.\n\nFinal bill no. WIB-00004 amounting to Rs. 93,400/- has been settled in full.\nBreak-up: Room charges (3 days @ 4500) Rs. 13,500/-; Procedure / surgeon fees Rs. 48,700/-; Operation theatre charges Rs. 14,800/-; Medicines and consumables Rs. 11,910/-; Laboratory and radiology Rs. 4,490/-.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.955655+00
56	24	CLAIM_FORM	CLM-2025-00024_1_claim_form.txt	352683454905ac683da336ffb3060e051629662e530f5b31a6732e803d98445b	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2025/000050\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ SURESH RAO\n  Mobile ................... +91 55743 24312\nSection 3: Loss details\n  Incident on .............. 12-10-2025\n  Location ................. Lajpat Nagar, New Delhi\n  Description .............. Hit by an unidentified vehicle while parked\n  Vehicle .................. DL 3C ZW 5262 (Honda City)\n  Estimated loss ........... Rs 32810.00\n\nSigned by the insured on 17-10-2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.957312+00
57	24	INVOICE	CLM-2025-00024_2_invoice.txt	a18daeb90ff74cf5b9270c35c76e34a31d3b56d933f323cdd9d33eeb295b34da	JOB CARD CUM BILL - Harbourline Auto Care, Lajpat Nagar, New Delhi\nBill No. HAR/00027 | Dated 15 Oct 2025\nVehicle DL 3C ZW 5262 (Honda City), owner Suresh Rao\nAccident date as reported by customer: 2025-10-12\n\nWork done:\n - Quarter panel (RH) ........ Rs. 7,800/-\n - Rear door panel (RH) ........ Rs. 9,970/-\n - Tail lamp (RH) ........ Rs. 2,780/-\n - Labour (denting, painting, fitting) ........ Rs. 5,930/-\n\nSub-total Rs. 26,480/-; GST 18% Rs. 4,766.40\nNET PAYABLE: Rs. 31,246.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.957314+00
58	24	POLICE_REPORT	CLM-2025-00024_3_police_report.txt	a35f5630bdaf6e17464d36505237b69a1df08676ad0a4c46991b5d444f438b41	ACCIDENT REPORT - TRAFFIC POLICE, NEW DELHI\nReport No: TR/NEW/2025/1865\nDate & time of accident: 12 Oct 2025, 08:50\nVehicle involved: DL 3C ZW 5262 (Honda City)\nReported by: Suresh Rao\nLocation: Lajpat Nagar, New Delhi\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.957315+00
59	25	CLAIM_FORM	CLM-2025-00025_1_claim_form.txt	55e9799a152abd31158762dfcb0f3c2a0f4931f6117adb3f84b84e0492ff5d8b	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/HLT/2025/000033\n\nDear Sir/Madam,\n\nI, Sakshi Shah, residing at House No. 493, Lajpat Nagar, New Delhi - 110024, wish to intimate a claim under the above policy. I was admitted to hospital on 13 October 2025 for dengue fever - supportive care.\nI request reimbursement of INR 39,700.00 as per the attached documents.\n\nYours faithfully,\nSakshi Shah\nDate: 2025-10-21\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.958799+00
60	25	MEDICAL_BILL	CLM-2025-00025_2_medical_bill.txt	3afb47c6faecea7a2c3b1b325c80a37be07ce5356b87026bcf94bc937df37c6c	WILLOWMERE HOSPITAL\nLajpat Nagar, New Delhi\n\nFINAL HOSPITAL BILL\nBill No: WIB-00007     UHID: 765994\nPatient Name: S. Shah\nDate of Admission: 13-10-2025\nDate of Discharge: 17-10-2025\nDiagnosis: Dengue fever - supportive care\n------------------------------------------------------------\nRoom charges (4 days @ 4500)                       18,000.00\nMedicines and consumables                          12,740.00\nLaboratory and radiology                            8,960.00\n------------------------------------------------------------\nNET AMOUNT                                       Rs 39700.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.958801+00
61	26	CLAIM_FORM	CLM-2025-00026_1_claim_form.txt	8407dce4d8d716de8d967cf26b05cf30253da2708842f5fd615bccd4a974db1e	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2025/000036\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ Nandini Verma\n  Mobile ................... +91 55740 95346\nSection 3: Loss details\n  Admitted on .............. 24 Oct 2025\n  Location ................. Powai, Mumbai\n  Description .............. Gallstones - laparoscopic cholecystectomy\n  Estimated loss ........... ₹1,30,380.00\n\nSigned by the insured on 27 Oct 2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.960148+00
62	26	MEDICAL_BILL	CLM-2025-00026_2_medical_bill.txt	9b05c553611d7540a9394c467b199c12ebdd4aa44df20b3d25f7a183b02727c4	Sunvale Medical Centre\nDISCHARGE SUMMARY AND BILLING NOTE\n\nNandini Verma was admitted on 24 October 2025 with gallstones and was managed with laparoscopic cholecystectomy. The patient was discharged in stable condition on 27 October 2025.\n\nFinal bill no. SUB-00010 amounting to Rs 130380.00 has been settled in full.\nBreak-up: Room charges (3 days @ 6000) Rs. 18,000/-; Procedure / surgeon fees Rs. 82,200/-; Operation theatre charges Rs. 12,100/-; Medicines and consumables Rs. 9,420/-; Laboratory and radiology Rs. 8,660/-.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.960151+00
63	27	CLAIM_FORM	CLM-2025-00027_1_claim_form.txt	d6a9a84764bacba1a36f3926552c3d8a45108430eee7fd5510ac9923400bb89e	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2024/000018\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ ISHITA GUPTA\n  Mobile ................... +91 55272 95441\nSection 3: Loss details\n  Incident on .............. 27/10/2025\n  Location ................. Dwarka Sector 12, New Delhi\n  Description .............. Rear-ended at a traffic signal\n  Vehicle .................. DL 9C ZW 9114 (Maruti Swift)\n  Estimated loss ........... Rs 39022.60\n\nSigned by the insured on 04/11/2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.961528+00
75	31	INVOICE	CLM-2025-00031_2_invoice.txt	73de8a9b10d9273db626b567128b04bed4fd81354def4d8a786ed8cc0ab31938	JOB CARD CUM BILL - Ironbark Auto Repairs, Koramangala, Bengaluru\nBill No. IRO/00026 | Dated 30 Nov 2025\nVehicle KA 01 ZW 8237 (Tata Nexon), owner Mohit Shah\nAccident date as reported by customer: 26 November 2025\n\nWork done:\n - Tail lamp (RH) ........ Rs. 2,860/-\n - Quarter panel (RH) ........ Rs. 10,270/-\n - Labour (denting, painting, fitting) ........ Rs. 5,010/-\n\nSub-total Rs. 18,140/-; GST 18% Rs. 3,265.20\nNET PAYABLE: Rs. 21,405.20\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.967318+00
64	27	INVOICE	CLM-2025-00027_2_invoice.txt	705cafff213611b534197ad650124a4adf46ad4245efb6b1e53d19bb7ab4bb73	QUILLSTONE MOTOR WORKS\nDwarka Sector 12, New Delhi - 110078     GSTIN: 07AABGT1814K1Z4\n\nTAX INVOICE\nInvoice No: QUI/00018          Date: 2025-11-02\nCustomer: Ishita Gupta     Vehicle: DL 9C ZW 9114     Model: Maruti Swift\nInsurance Policy: NW/MTR/2024/000018\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Boot lid panel                             1       14,590.00\n2   Rear bumper assembly                       1        8,040.00\n3   Tail lamp (RH)                             1        3,660.00\n4   Labour charges                             1        6,780.00\n----------------------------------------------------------------\n                                       Sub-total       33,070.00\n                                       GST @ 18%        5,952.60\n                                     GRAND TOTAL      ₹39,022.60\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.96153+00
65	27	POLICE_REPORT	CLM-2025-00027_3_police_report.txt	954f633f89aaf05cea874c0d3d0bf2312aca60ae15dfd5d66d4c37582b909a5a	ACCIDENT REPORT - TRAFFIC POLICE, NEW DELHI\nReport No: TR/NEW/2025/3924\nDate & time of accident: 27 Oct 2025, 09:30\nVehicle involved: DL 9C ZW 9114 (Maruti Swift)\nReported by: ISHITA GUPTA\nLocation: Dwarka Sector 12, New Delhi\nRemarks: Rear-ended at a traffic signal. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.961532+00
66	28	CLAIM_FORM	CLM-2025-00028_1_claim_form.txt	3533aee6745d549cac0fa5c25048ffe427cccd5e92367146b6bd6329099eb270	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2025/000010\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ LAKSHMI REDDY\n  Mobile ................... +91 55476 45865\nSection 3: Loss details\n  Incident on .............. 10 Nov 2025\n  Location ................. DLF Phase 3, Gurugram\n  Description .............. Hit by an unidentified vehicle while parked\n  Vehicle .................. HR 26 ZV 9349 (Hyundai Creta)\n  Estimated loss ........... INR 35,164.00\n\nSigned by the insured on 17 Nov 2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.963049+00
67	28	INVOICE	CLM-2025-00028_2_invoice.txt	92edcd22dbb38bf51fc7edaf975cf639c0754e074229e1bc03afcfd62dc64de2	JOB CARD CUM BILL - Juniper Auto Repairs, DLF Phase 3, Gurugram\nBill No. JUN/00010 | Dated 16 Nov 2025\nVehicle HR 26 ZV 9349 (Hyundai Creta), owner Lakshmi Reddy\nAccident date as reported by customer: 2025-11-10\n\nWork done:\n - Quarter panel (RH) ........ Rs. 11,080/-\n - Rear door panel (RH) ........ Rs. 12,170/-\n - Labour (denting, painting, fitting) ........ Rs. 6,550/-\n\nSub-total Rs. 29,800/-; GST 18% Rs. 5,364/-\nNET PAYABLE: Rs. 35,164/-\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.963052+00
68	28	POLICE_REPORT	CLM-2025-00028_3_police_report.txt	dce0821f189e78b0a5b7991d3bc6a11629e6c1a1b95eccf878601487199afc32	ACCIDENT REPORT - TRAFFIC POLICE, GURUGRAM\nReport No: TR/GUR/2025/4519\nDate & time of accident: 10 Nov 2025, 10:40\nVehicle involved: HR 26 ZV 9349 (Hyundai Creta)\nReported by: LAKSHMI REDDY\nLocation: DLF Phase 3, Gurugram\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.963053+00
69	29	CLAIM_FORM	CLM-2025-00029_1_claim_form.txt	4846c429239ec596df692691f5f75eb4d17edd5dd11de59558c4951bbdf1f85e	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/PRP/2025/000048\nProduct             : Home Shield Policy\nName of Insured     : ISHITA IYER\nContact Number      : +91 55513 31382\nAddress             : House No. 545, Dwarka Sector 12, New Delhi - 110078\nDate of Loss        : 16.11.2025\nPlace of Loss       : Dwarka Sector 12, New Delhi\nNature of Loss      : Short-circuit fire in kitchen\nAmount Claimed      : ₹1,38,414.00\nDate of Intimation  : 17.11.2025\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.964455+00
70	29	INVOICE	CLM-2025-00029_2_invoice.txt	eea88aec2ad82000020098ca50113fb1eb30da1f7328591f33b1030a6d281bce	BRICKFIELD HOME REPAIRS\nNew Delhi\n\nTAX INVOICE\nInvoice No: BRI-0006    Date: 2025-11-27\nClient: ISHITA IYER, House No. 545, Dwarka Sector 12, New Delhi - 110078\n------------------------------------------------------------\nElectrical rewiring (kitchen)                      26,800.00\nModular kitchen cabinet replacement                46,600.00\nSmoke cleaning and repainting                      26,300.00\nLabour and site supervision                        17,600.00\n------------------------------------------------------------\nSub-total                                        1,17,300.00\nGST 18%                                            21,114.00\nTOTAL                                         INR 1,38,414.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.964457+00
71	30	CLAIM_FORM	CLM-2025-00030_1_claim_form.txt	3e037b3cdab96aae6143c690d23f69c0fa630b91890f322edf486787fa0f4a6d	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2025/000003\nProduct             : Private Car Package Policy\nName of Insured     : Sanjay Sethi\nContact Number      : +91 55863 62307\nAddress             : House No. 735, Madhapur, Hyderabad - 500081\nDate of Loss        : 25-11-2025\nPlace of Loss       : Madhapur, Hyderabad\nVehicle Reg. No.    : TG 07 ZW 7726\nNature of Loss      : Hit by an unidentified vehicle while parked\nAmount Claimed      : Rs 36792.40\nDate of Intimation  : 28-11-2025\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.965872+00
72	30	INVOICE	CLM-2025-00030_2_invoice.txt	a7b73a42b68da7dc120d4a475739e226f9ff1ba57f2a3459c9848099b9f2d01f	Redwood Auto Care | Payment Receipt\nReceipt No: RED/00003    Date: 2025-11-30\nReceived from Sanjay Sethi towards accident repairs of vehicle TG 07 ZW 7726.\nTotal received: INR 36,792.40 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.965875+00
73	30	POLICE_REPORT	CLM-2025-00030_3_police_report.txt	6ba5f9cc4a0c0df51882596235807c4dfeb3f136517433f6087fc0e6e41aff5a	ACCIDENT REPORT - TRAFFIC POLICE, HYDERABAD\nReport No: TR/HYD/2025/2650\nDate & time of accident: 25 Nov 2025, 11:50\nVehicle involved: TG 07 ZW 7726 (Tata Nexon)\nReported by: SANJAY SETHI\nLocation: Madhapur, Hyderabad\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.965875+00
74	31	CLAIM_FORM	CLM-2025-00031_1_claim_form.txt	be1e5f9cc12c2dc1dffc2f089e1c3a8c42e4833dd6a60ecc52433a0500acdcd6	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000026\n\nDear Sir/Madam,\n\nI, Mohit Shah, residing at House No. 889, Koramangala, Bengaluru - 560034, wish to intimate a claim under the above policy. On 26 November 2025, my vehicle KA 01 ZW 8237 (Tata Nexon) was damaged: hit by an unidentified vehicle while parked.\nI request reimbursement of INR 21,405.20 as per the attached documents.\n\nYours faithfully,\nMohit Shah\nDate: 30-11-2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.967316+00
76	31	POLICE_REPORT	CLM-2025-00031_3_police_report.txt	ef890a87b353734de61e959cf84af9f902243fd54991fe57054d3ee47742ee22	GENERAL DIARY ENTRY - LOCAL POLICE STATION, BENGALURU\nG.D. No. 425B dated 26.11.2025\n\nOn 26.11.2025 at about 17:50 hrs, the complainant Mohit Shah, r/o House No. 889, Koramangala, Bengaluru - 560034, reported that their vehicle KA 01 ZW 8237 (Tata Nexon) was damaged near Koramangala: hit by an unidentified vehicle while parked. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.96732+00
77	32	CLAIM_FORM	CLM-2025-00032_1_claim_form.txt	b5a1fbf91e1d7fbe7e8651d96fbb80066fe58b001de4028e7dd718badef8f79b	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000013\n\nDear Sir/Madam,\n\nI, Nikhil Menon, residing at House No. 215, Madhapur, Hyderabad - 500081, wish to intimate a claim under the above policy. On 03 December 2025, my vehicle TG 07 ZY 8893 (Hyundai i20) was damaged: side collision while turning.\nI request reimbursement of ₹35,553.40 as per the attached documents.\n\nYours faithfully,\nNikhil Menon\nDate: 07/12/2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.968791+00
78	32	INVOICE	CLM-2025-00032_2_invoice.txt	cd8c07fdef7cfefe5be4bd7ea86a83b24b89dc74fd88812d5aabd583abf81863	AMBERGATE AUTO REPAIRS\nMadhapur, Hyderabad - 500081     GSTIN: 36AABGT1814K1Z4\n\nTAX INVOICE\nInvoice No: AMB/00013          Date: 06.12.2025\nCustomer: NIKHIL MENON     Vehicle: TG 07 ZY 8893     Model: Hyundai i20\nInsurance Policy: NW/MTR/2025/000013\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Front door panel (LH)                      1       12,320.00\n2   ORVM assembly (LH)                         1        4,900.00\n3   Fender (LH)                                1        6,650.00\n4   Labour charges                             1        6,260.00\n----------------------------------------------------------------\n                                       Sub-total       30,130.00\n                                       GST @ 18%        5,423.40\n                                     GRAND TOTAL   Rs. 35,553.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.968793+00
79	32	POLICE_REPORT	CLM-2025-00032_3_police_report.txt	8516bfcea2ffb14e1db267dd0cad29dc3c74ae3fb2d778891462fb56bdf12d5a	GENERAL DIARY ENTRY - LOCAL POLICE STATION, HYDERABAD\nG.D. No. 543B dated 03.12.2025\n\nOn 03.12.2025 at about 13:50 hrs, the complainant Nikhil Menon, r/o House No. 215, Madhapur, Hyderabad - 500081, reported that their vehicle TG 07 ZY 8893 (Hyundai i20) was damaged near Madhapur: side collision while turning. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.968794+00
80	33	CLAIM_FORM	CLM-2025-00033_1_claim_form.txt	9af470d821f231c63a37de1c71ba4713d68cd229899844a2b2b3b43500955aa3	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2025/000040\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ Diya Mehta\n  Mobile ................... +91 55822 17229\nSection 3: Loss details\n  Admitted on .............. 10-12-2025\n  Location ................. Lajpat Nagar, New Delhi\n  Description .............. Fracture of right radius - open reduction and internal fixation\n  Estimated loss ........... Rs 132890.00\n\nSigned by the insured on 18-12-2025\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.970264+00
81	33	MEDICAL_BILL	CLM-2025-00033_2_medical_bill.txt	c5d03a6aed2933e41162dba4294f478cd1b001e9a7a011e25d15e9859fcbb671	LOTUSGROVE MULTISPECIALITY HOSPITAL\nLajpat Nagar, New Delhi\n\nFINAL HOSPITAL BILL\nBill No: LOB-00014     UHID: 108284\nPatient Name: DIYA MEHTA\nDate of Admission: 10-12-2025\nDate of Discharge: 14-12-2025\nDiagnosis: Fracture of right radius - open reduction and internal fixation\n------------------------------------------------------------\nRoom charges (4 days @ 4500)                       18,000.00\nProcedure / surgeon fees                           88,200.00\nOperation theatre charges                          11,400.00\nMedicines and consumables                          11,710.00\nLaboratory and radiology                            3,580.00\n------------------------------------------------------------\nNET AMOUNT                                      Rs 132890.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.970266+00
82	34	CLAIM_FORM	CLM-2025-00034_1_claim_form.txt	12feb88f513706afcd7e1c22ecbbbfb6d4d71304931d50096da08ef0fb9a6e73	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/PRP/2025/000059\nProduct             : Home Shield Policy\nName of Insured     : NANDINI KHAN\nContact Number      : +91 55248 90971\nAddress             : House No. 544, Navrangpura, Ahmedabad - 380009\nDate of Loss        : 2025-12-24\nPlace of Loss       : Navrangpura, Ahmedabad\nNature of Loss      : Short-circuit fire in kitchen\nAmount Claimed      : Rs 309042.00\nDate of Intimation  : 2025-12-29\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.971605+00
83	34	INVOICE	CLM-2025-00034_2_invoice.txt	4166672da613915d64986cf6676c8d575f7c369b23edc7f3bd569987764d40fd	Stonebridge Home Repairs - Repair Bill\nBill STO-0008 dated 02 January 2026\nWork carried out at the residence of NANDINI KHAN after the incident of 24 Dec 2025:\n  * Electrical rewiring (kitchen): Rs. 40,000/-\n  * Modular kitchen cabinet replacement: Rs. 1,70,300/-\n  * Smoke cleaning and repainting: Rs. 35,200/-\n  * Labour: Rs. 16,400/-\nTotal payable (incl. 18% GST): INR 3,09,042.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.971607+00
84	35	CLAIM_FORM	CLM-2026-00035_1_claim_form.txt	d137d4216a72c0e775c3d28b618200cfedb12a6a88c40c4ff2e58b1ddfc00bb5	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2025/000032\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ Shreya Gupta\n  Mobile ................... +91 55978 11315\nSection 3: Loss details\n  Admitted on .............. 09 January 2026\n  Location ................. Sector 15, Faridabad\n  Description .............. Gallstones - laparoscopic cholecystectomy\n  Estimated loss ........... INR 1,03,100.00\n\nSigned by the insured on 14 January 2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.972939+00
85	35	MEDICAL_BILL	CLM-2026-00035_2_medical_bill.txt	9b7390b39d97ed60c60d0e85537f827ff1e62d5731426e26bcf6b0ad5c743b60	HOLLYFIELD MEDICAL CENTRE\nSector 15, Faridabad\n\nFINAL HOSPITAL BILL\nBill No: HOB-00006     UHID: 816306\nPatient Name: Shreya Gupta\nDate of Admission: 09/01/2026\nDate of Discharge: 11/01/2026\nDiagnosis: Gallstones - laparoscopic cholecystectomy\n------------------------------------------------------------\nRoom charges (2 days @ 3500)                        7,000.00\nProcedure / surgeon fees                           71,900.00\nOperation theatre charges                           9,800.00\nMedicines and consumables                          10,230.00\nLaboratory and radiology                            4,170.00\n------------------------------------------------------------\nNET AMOUNT                                    INR 1,03,100.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.972942+00
86	36	CLAIM_FORM	CLM-2026-00036_1_claim_form.txt	44632177a686a74148cca41732419e1c0fa55f074a13f54578a4428da8e72b6b	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2025/000038\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ ANJALI JOSHI\n  Mobile ................... +91 55283 50337\nSection 3: Loss details\n  Admitted on .............. 19-01-2026\n  Location ................. Sector 62, Noida\n  Description .............. Cataract (left eye) - phacoemulsification with IOL\n  Estimated loss ........... Rs. 60,350/-\n\nSigned by the insured on 27-01-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.974292+00
87	36	MEDICAL_BILL	CLM-2026-00036_2_medical_bill.txt	5daee176114a5f0b63c7fbe7dcf9fe87ee41c43be59029fedff6aa8c7a6512f6	GREENMEADOW MULTISPECIALITY HOSPITAL\nSector 62, Noida\n\nFINAL HOSPITAL BILL\nBill No: GRB-00012     UHID: 295695\nPatient Name: Anjali Joshi\nDate of Admission: 19.01.2026\nDate of Discharge: 20.01.2026\nDiagnosis: Cataract (left eye) - phacoemulsification with IOL\n------------------------------------------------------------\nRoom charges (1 day @ 6000)                         6,000.00\nProcedure / surgeon fees                           35,400.00\nOperation theatre charges                           9,800.00\nMedicines and consumables                           3,440.00\nLaboratory and radiology                            5,710.00\n------------------------------------------------------------\nNET AMOUNT                                     INR 60,350.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.974294+00
88	37	CLAIM_FORM	CLM-2026-00037_1_claim_form.txt	53411f155dd4e61e9339b1e5755b82610e13a1b4d574cdd80d15c64ecdae6cfe	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2025/000014\nProduct             : Private Car Package Policy\nName of Insured     : NANDINI SHARMA\nContact Number      : +91 55660 28989\nAddress             : House No. 674, Sector 62, Noida - 201309\nDate of Loss        : 20.01.2026\nPlace of Loss       : Sector 62, Noida\nVehicle Reg. No.    : UP 16 ZY 7183\nNature of Loss      : Front damage after hitting a road divider\nAmount Claimed      : INR 48,262.00\nDate of Intimation  : 25.01.2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.975717+00
89	37	INVOICE	CLM-2026-00037_2_invoice.txt	e4100e89f5d21f58852a01f2dacd0915b30974abbd9bd1dd714201e0ec322033	Juniper Motor Works | Payment Receipt\nReceipt No: JUN/00014    Date: 26 Jan 2026\nReceived from Nandini Sharma towards accident repairs of vehicle UP 16 ZY 7183.\nTotal received: Rs 48262.00 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.975719+00
90	37	POLICE_REPORT	CLM-2026-00037_3_police_report.txt	55bb0f48fddd5d385e15ec90f9510e9b564fe7edf9f76dc79b873d6f7e64d377	ACCIDENT REPORT - TRAFFIC POLICE, NOIDA\nReport No: TR/NOI/2026/1609\nDate & time of accident: 20 Jan 2026, 15:20\nVehicle involved: UP 16 ZY 7183 (Tata Punch)\nReported by: Nandini Sharma\nLocation: Sector 62, Noida\nRemarks: Front damage after hitting a road divider. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.97572+00
91	38	CLAIM_FORM	CLM-2026-00038_1_claim_form.txt	604310a560074891cb078dc6bf62e8c7d14cee5cec59e2c5c586ae4607851f2c	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000075\n\nDear Sir/Madam,\n\nI, Mohit Kulkarni, residing at House No. 300, Powai, Mumbai - 400076, wish to intimate a claim under the above policy. On 25 January 2026, my vehicle MH 03 ZY 5567 (Tata Nexon) was damaged: rear-ended at a traffic signal.\nI request reimbursement of Rs 31116.60 as per the attached documents.\n\nYours faithfully,\nMohit Kulkarni\nDate: 25/01/2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.977127+00
92	38	INVOICE	CLM-2026-00038_2_invoice.txt	545e357adb912732a15e50e94808da78790000302e46a86e47680b56a236e314	JOB CARD CUM BILL - Ambergate Motor Works, Powai, Mumbai\nBill No. AMB/00040 | Dated 29 Jan 2026\nVehicle MH 03 ZY 5567 (Tata Nexon), owner Mohit Kulkarni\nAccident date as reported by customer: 2026-01-25\n\nWork done:\n - Boot lid panel ........ Rs. 10,430/-\n - Tail lamp (RH) ........ Rs. 3,570/-\n - Rear bumper assembly ........ Rs. 8,050/-\n - Labour (denting, painting, fitting) ........ Rs. 4,320/-\n\nSub-total Rs. 26,370/-; GST 18% Rs. 4,746.60\nNET PAYABLE: Rs 31116.60\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.977129+00
93	38	POLICE_REPORT	CLM-2026-00038_3_police_report.txt	d017eb2ba811530b1434844452ec3c499a7552ffe5c94d05f3dfd0ae77acb4b2	GENERAL DIARY ENTRY - LOCAL POLICE STATION, MUMBAI\nG.D. No. 340B dated 25.01.2026\n\nOn 25.01.2026 at about 17:40 hrs, the complainant MOHIT KULKARNI, r/o House No. 300, Powai, Mumbai - 400076, reported that their vehicle MH 03 ZY 5567 (Tata Nexon) was damaged near Powai: rear-ended at a traffic signal. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.97713+00
94	39	CLAIM_FORM	CLM-2026-00039_1_claim_form.txt	734e399378cc255171e823219b15f587e54bff5a7511c3aab2972b2b1c02d4b1	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/HLT/2025/000071\nProduct             : Individual Health Policy\nName of Insured     : FARAH SHAH\nContact Number      : +91 55566 18850\nAddress             : House No. 544, Gomti Nagar, Lucknow - 226010\nDate of Admission   : 04-02-2026\nPlace of Loss       : Gomti Nagar, Lucknow\nNature of Loss      : Cataract (left eye) - phacoemulsification with IOL\nAmount Claimed      : Rs 62500.00\nDate of Intimation  : 05-02-2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.978497+00
95	39	MEDICAL_BILL	CLM-2026-00039_2_medical_bill.txt	e63da4adcf74047eec77b31432a7a5fc723f4440cb45cbef56fefa80da036e30	CLEARBROOK NURSING HOME\nGomti Nagar, Lucknow\n\nFINAL HOSPITAL BILL\nBill No: CLB-00022     UHID: 598327\nPatient Name: FARAH SHAH\nDate of Admission: 04 February 2026\nDate of Discharge: 05 February 2026\nDiagnosis: Cataract (left eye) - phacoemulsification with IOL\n------------------------------------------------------------\nRoom charges (1 day @ 3500)                         3,500.00\nProcedure / surgeon fees                           42,000.00\nOperation theatre charges                          10,300.00\nMedicines and consumables                           2,680.00\nLaboratory and radiology                            4,020.00\n------------------------------------------------------------\nNET AMOUNT                                        ₹62,500.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.9785+00
96	40	CLAIM_FORM	CLM-2026-00040_1_claim_form.txt	3d7c9e125b33b4c6537d0a4503b8103d92e908d8c2ee8a2e0521b44313c98993	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/HLT/2025/000072\n\nDear Sir/Madam,\n\nI, Pranav Chopra, residing at House No. 529, Gomti Nagar, Lucknow - 226010, wish to intimate a claim under the above policy. I was admitted to hospital on 14 February 2026 for community-acquired pneumonia - IV antibiotics.\nI request reimbursement of Rs. 49,670/- as per the attached documents.\n\nYours faithfully,\nPranav Chopra\nDate: 22/02/2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.979861+00
97	40	MEDICAL_BILL	CLM-2026-00040_2_medical_bill.txt	feba77d341229c8bcea78cebde6309acb0a79e4b23721ee101ddd0c109c5e713	CLEARBROOK NURSING HOME\nGomti Nagar, Lucknow\n\nFINAL HOSPITAL BILL\nBill No: CLB-00023     UHID: 394159\nPatient Name: PRANAV CHOPRA\nDate of Admission: 2026-02-14\nDate of Discharge: 2026-02-20\nDiagnosis: Community-acquired pneumonia - IV antibiotics\n------------------------------------------------------------\nRoom charges (6 days @ 4500)                       27,000.00\nMedicines and consumables                          18,650.00\nLaboratory and radiology                            4,020.00\n------------------------------------------------------------\nNET AMOUNT                                       Rs 49670.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.979864+00
98	41	CLAIM_FORM	CLM-2026-00041_1_claim_form.txt	c061203ef8f5140109e6bdec3c28b77454e0051a2ba43d2444ab870aa9004cd2	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/HLT/2025/000035\n\nDear Sir/Madam,\n\nI, Harpreet Das, residing at House No. 22, Navrangpura, Ahmedabad - 380009, wish to intimate a claim under the above policy. I was admitted to hospital on 17 February 2026 for dengue fever - supportive care.\nI request reimbursement of Rs. 38,470/- as per the attached documents.\n\nYours faithfully,\nHarpreet Das\nDate: 26-02-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.981228+00
99	41	MEDICAL_BILL	CLM-2026-00041_2_medical_bill.txt	53fcb7f28c7f57f9861e6ae6a20dbe771a61c25053a7f1a031e94f3e39da5f44	LOTUSGROVE HOSPITAL\nNavrangpura, Ahmedabad\n\nFINAL HOSPITAL BILL\nBill No: LOB-00009     UHID: 818466\nPatient Name: HARPREET DAS\nDate of Admission: 17.02.2026\nDate of Discharge: 20.02.2026\nDiagnosis: Dengue fever - supportive care\n------------------------------------------------------------\nRoom charges (3 days @ 6000)                       18,000.00\nMedicines and consumables                          16,410.00\nLaboratory and radiology                            4,060.00\n------------------------------------------------------------\nNET AMOUNT                                       Rs 38470.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.98123+00
100	42	CLAIM_FORM	CLM-2026-00042_1_claim_form.txt	df16162209c9b19d4040581a1c51a5b0592d8c949ab71d6ad8b0f45b236f81ff	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000001\n\nDear Sir/Madam,\n\nI, Neha Joshi, residing at House No. 315, DLF Phase 3, Gurugram - 122002, wish to intimate a claim under the above policy. On 21 February 2026, my vehicle HR 26 ZV 3059 (Hyundai Creta) was damaged: hit by an unidentified vehicle while parked.\nI request reimbursement of INR 23,729.80 as per the attached documents.\n\nYours faithfully,\nNeha Joshi\nDate: 22.02.2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.982717+00
101	42	INVOICE	CLM-2026-00042_2_invoice.txt	8847dfab2aa86008806d7b5a463082fa68c9ce74d9197b00356a5cea09df0c24	JUNIPER AUTO REPAIRS\nDLF Phase 3, Gurugram - 122002     GSTIN: 06AABCT1740K1Z2\n\nTAX INVOICE\nInvoice No: JUN/00001          Date: 25 February 2026\nCustomer: NEHA JOSHI     Vehicle: HR 26 ZV 3059     Model: Hyundai Creta\nInsurance Policy: NW/MTR/2025/000001\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Tail lamp (RH)                             1        2,760.00\n2   Quarter panel (RH)                         1        7,870.00\n3   Labour charges                             1        9,480.00\n----------------------------------------------------------------\n                                       Sub-total       20,110.00\n                                       GST @ 18%        3,619.80\n                                     GRAND TOTAL   Rs. 23,729.80\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.98272+00
102	42	POLICE_REPORT	CLM-2026-00042_3_police_report.txt	1633f3ed9dba03a8a51c61e0f320f8cc952a023a6623a90d849af9cba05c3184	ACCIDENT REPORT - TRAFFIC POLICE, GURUGRAM\nReport No: TR/GUR/2026/4920\nDate & time of accident: 21 Feb 2026, 19:30\nVehicle involved: HR 26 ZV 3059 (Hyundai Creta)\nReported by: NEHA JOSHI\nLocation: DLF Phase 3, Gurugram\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.98272+00
103	43	CLAIM_FORM	CLM-2026-00043_1_claim_form.txt	5292f0f063018a506c2fc41881d8283bd41beb8fc97bd72820a3468e89c87914	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000007\n\nDear Sir/Madam,\n\nI, Manish Menon, residing at House No. 866, Whitefield, Bengaluru - 560066, wish to intimate a claim under the above policy. On 22 February 2026, my vehicle KA 53 ZY 1355 (Hyundai Creta) was damaged: front damage after hitting a road divider.\nI request reimbursement of INR 43,860.60 as per the attached documents.\n\nYours faithfully,\nManish Menon\nDate: 28 Feb 2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.984176+00
104	43	INVOICE	CLM-2026-00043_2_invoice.txt	19bb5fb4b65a6acdbd3a8513d20142aeaa622fbb993d2470a0a0d6dc74ac013e	SILVERFERN MOTOR WORKS\nWhitefield, Bengaluru - 560066     GSTIN: 29AABGT1814K1Z4\n\nTAX INVOICE\nInvoice No: SIL/00007          Date: 26 Feb 2026\nCustomer: M. Menon     Vehicle: KA 53 ZY 1355     Model: Hyundai Creta\nInsurance Policy: NW/MTR/2025/000007\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Radiator                                   1       10,910.00\n2   Front bumper assembly                      1       12,680.00\n3   Headlamp assembly (RH)                     1        9,340.00\n4   Labour charges                             1        4,240.00\n----------------------------------------------------------------\n                                       Sub-total       37,170.00\n                                       GST @ 18%        6,690.60\n                                     GRAND TOTAL   Rs. 43,860.60\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.984179+00
105	43	POLICE_REPORT	CLM-2026-00043_3_police_report.txt	e091600a51eedf736f5d5fb4315c9f36d88053b804e982ac9e8138a253b89fe0	ACCIDENT REPORT - TRAFFIC POLICE, BENGALURU\nReport No: TR/BEN/2026/7549\nDate & time of accident: 22 Feb 2026, 17:05\nVehicle involved: KA 53 ZY 1355 (Hyundai Creta)\nReported by: MANISH MENON\nLocation: Whitefield, Bengaluru\nRemarks: Front damage after hitting a road divider. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.984179+00
106	44	CLAIM_FORM	CLM-2026-00044_1_claim_form.txt	270a0c79726c9d154eb6e73360a5208fb2dabd34b13a2843950ef4c994978366	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/PRP/2025/000062\nProduct             : Home Shield Policy\nName of Insured     : PRANAV JOSHI\nContact Number      : +91 55275 54073\nAddress             : House No. 405, Dwarka Sector 12, New Delhi - 110078\nDate of Loss        : 23.02.2026\nPlace of Loss       : Dwarka Sector 12, New Delhi\nNature of Loss      : Short-circuit fire in kitchen\nAmount Claimed      : Rs 201430.00\nDate of Intimation  : 26.02.2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.985546+00
173	69	INVOICE	CLM-2026-00069_2_invoice.txt	15ae04a2ad4995f3efd8fd9d8aaa3f548a91a31f8e1b4dd04efa09f157852e6e	Redwood Motor Works | Payment Receipt\nReceipt No: RED/00033    Date: 2026-06-17\nReceived from R. Khan towards accident repairs of vehicle HR 26 ZV 4392.\nTotal received: Rs. 41,819.20 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.020677+00
107	44	INVOICE	CLM-2026-00044_2_invoice.txt	440bee2e13d6921b738d7affa3ae7115bdada53ebd39f246ee4a0c8542557afc	Brickfield Home Repairs - Repair Bill\nBill BRI-0009 dated 06 March 2026\nWork carried out at the residence of Pranav Joshi after the incident of 23 Feb 2026:\n  * Electrical rewiring (kitchen): Rs. 24,700/-\n  * Modular kitchen cabinet replacement: Rs. 57,300/-\n  * Smoke cleaning and repainting: Rs. 15,400/-\n  * Labour: Rs. 16,400/-\nTotal payable (incl. 18% GST): ₹1,34,284.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.985548+00
108	45	CLAIM_FORM	CLM-2026-00045_1_claim_form.txt	886a59ab534425b4bb62b322bfadaaa207f2c1224560cbee0b16bd6005ad10a3	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/HLT/2025/000073\nProduct             : Individual Health Policy\nName of Insured     : MEERA TIWARI\nContact Number      : +91 55566 18850\nAddress             : House No. 137, Gomti Nagar, Lucknow - 226010\nDate of Admission   : 23 Feb 2026\nPlace of Loss       : Gomti Nagar, Lucknow\nNature of Loss      : Dengue fever - supportive care\nAmount Claimed      : Rs 33640.00\nDate of Intimation  : 07 Mar 2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.986926+00
109	45	MEDICAL_BILL	CLM-2026-00045_2_medical_bill.txt	08a4204fb84c6932a24b953fb76a05874f3079437a45f72e79619d63a4bbb27d	Clearbrook Nursing Home\nDISCHARGE SUMMARY AND BILLING NOTE\n\nMEERA TIWARI was admitted on 23 February 2026 with dengue fever and was managed with supportive care. The patient was discharged in stable condition on 28 February 2026.\n\nFinal bill no. CLB-00024 amounting to INR 33,640.00 has been settled in full.\nBreak-up: Room charges (5 days @ 3500) Rs. 17,500/-; Medicines and consumables Rs. 9,190/-; Laboratory and radiology Rs. 6,950/-.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.986928+00
110	46	CLAIM_FORM	CLM-2026-00046_1_claim_form.txt	3f03d9db53fab6f4184d0d8cc9653e0c6f2485fbd890dd5ac8d558ec95c649f6	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/HLT/2025/000052\nProduct             : Individual Health Policy\nName of Insured     : ADITYA RAO\nContact Number      : +91 55708 82899\nAddress             : House No. 682, Koramangala, Bengaluru - 560034\nDate of Admission   : 27/02/2026\nPlace of Loss       : Koramangala, Bengaluru\nNature of Loss      : Fracture of right radius - open reduction and internal fixation\nAmount Claimed      : ₹1,07,430.00\nDate of Intimation  : 06/03/2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.988259+00
111	46	MEDICAL_BILL	CLM-2026-00046_2_medical_bill.txt	5218c528be409d52076ecbd654e542f198b33292aecac1e041abfffc754f4ce1	SUNVALE HOSPITAL\nKoramangala, Bengaluru\n\nFINAL HOSPITAL BILL\nBill No: SUB-00018     UHID: 188229\nPatient Name: Aditya Rao\nDate of Admission: 27-02-2026\nDate of Discharge: 01-03-2026\nDiagnosis: Fracture of right radius - open reduction and internal fixation\n------------------------------------------------------------\nRoom charges (2 days @ 3500)                        7,000.00\nProcedure / surgeon fees                           68,500.00\nOperation theatre charges                           9,400.00\nMedicines and consumables                          13,430.00\nLaboratory and radiology                            9,100.00\n------------------------------------------------------------\nNET AMOUNT                                      ₹1,07,430.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.988261+00
112	47	CLAIM_FORM	CLM-2026-00047_1_claim_form.txt	7a8c5a09e030b7500a646f28a2a3ae7ba993b770e9a9b5d20a30c81568208dff	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2025/000055\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ KUNAL DESHPANDE\n  Mobile ................... +91 55918 27311\nSection 3: Loss details\n  Incident on .............. 2026-02-28\n  Location ................. Madhapur, Hyderabad\n  Description .............. Front damage after hitting a road divider\n  Vehicle .................. TG 07 ZV 5736 (Maruti Swift)\n  Estimated loss ........... INR 34,526.80\n\nSigned by the insured on 2026-03-07\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.989686+00
113	47	INVOICE	CLM-2026-00047_2_invoice.txt	f2054b688823e96f4c3cde111b5ae5f0ba15ef7eb1d325dd3fbcba88aa40179c	REDWOOD AUTO CARE\nMadhapur, Hyderabad - 500081     GSTIN: 36AABGT1629K1Z8\n\nTAX INVOICE\nInvoice No: RED/00029          Date: 05 March 2026\nCustomer: Kunal Deshpande     Vehicle: TG 07 ZV 5736     Model: Maruti Swift\nInsurance Policy: NW/MTR/2025/000055\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Headlamp assembly (RH)                     1        9,640.00\n2   Front bumper assembly                      1       12,350.00\n3   Labour charges                             1        7,270.00\n----------------------------------------------------------------\n                                       Sub-total       29,260.00\n                                       GST @ 18%        5,266.80\n                                     GRAND TOTAL   Rs. 34,526.80\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.989688+00
114	47	POLICE_REPORT	CLM-2026-00047_3_police_report.txt	a0938df381d5801a2c7fad789a2b29f35d830079bff61281dce21e8c9cc6806c	ACCIDENT REPORT - TRAFFIC POLICE, HYDERABAD\nReport No: TR/HYD/2026/1346\nDate & time of accident: 28 Feb 2026, 18:20\nVehicle involved: TG 07 ZV 5736 (Maruti Swift)\nReported by: Kunal Deshpande\nLocation: Madhapur, Hyderabad\nRemarks: Front damage after hitting a road divider. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.989689+00
115	48	CLAIM_FORM	CLM-2026-00048_1_claim_form.txt	1c3808514fcb62c968a3a968296aece3a71d49ecf13ce1cb2c653b1f905d0898	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000074\n\nDear Sir/Madam,\n\nI, Karan Joshi, residing at House No. 345, Powai, Mumbai - 400076, wish to intimate a claim under the above policy. On 03 March 2026, my vehicle MH 03 ZW 7553 (Kia Seltos) was damaged: windshield and bonnet damaged by a falling branch.\nI request reimbursement of Rs. 24,131/- as per the attached documents.\n\nYours faithfully,\nKaran Joshi\nDate: 2026-03-05\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.991108+00
116	48	INVOICE	CLM-2026-00048_2_invoice.txt	f2050131d92e3df1003d3d035eff81d5a82f548fe501b25337bb0424971c9b37	JOB CARD CUM BILL - Ambergate Car Clinic, Powai, Mumbai\nBill No. AMB/00041 | Dated 07 Mar 2026\nVehicle MH 03 ZW 7553 (Kia Seltos), owner Karan Joshi\nAccident date as reported by customer: 03/03/2026\n\nWork done:\n - Wiper assembly ........ Rs. 1,870/-\n - Windshield glass ........ Rs. 11,860/-\n - Labour (denting, painting, fitting) ........ Rs. 6,720/-\n\nSub-total Rs. 20,450/-; GST 18% Rs. 3,681/-\nNET PAYABLE: INR 24,131.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.99111+00
117	48	POLICE_REPORT	CLM-2026-00048_3_police_report.txt	2e50eb571b981b8049ec46c4401043b64519e47b6750e9d0257f38fce742b9bd	GENERAL DIARY ENTRY - LOCAL POLICE STATION, MUMBAI\nG.D. No. 835B dated 03.03.2026\n\nOn 03.03.2026 at about 17:40 hrs, the complainant Karan Joshi, r/o House No. 345, Powai, Mumbai - 400076, reported that their vehicle MH 03 ZW 7553 (Kia Seltos) was damaged near Powai: windshield and bonnet damaged by a falling branch. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.991111+00
118	49	CLAIM_FORM	CLM-2026-00049_1_claim_form.txt	1f3c8b6832e6c39ac73eba372a83a590e229aa85fc94b862cb8704c57ab2faf8	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2025/000084\nProduct             : Private Car Package Policy\nName of Insured     : IMRAN MENON\nContact Number      : +91 55788 81833\nAddress             : House No. 264, Dwarka Sector 12, New Delhi - 110078\nDate of Loss        : 09-03-2026\nPlace of Loss       : Dwarka Sector 12, New Delhi\nVehicle Reg. No.    : DL 9C ZW 7915\nNature of Loss      : Front damage after hitting a road divider\nAmount Claimed      : INR 49,265.00\nDate of Intimation  : 23-04-2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.992507+00
119	49	INVOICE	CLM-2026-00049_2_invoice.txt	6b2246ccfd1d31669988647270910c5fb1fb13225f57d9f4410de23f22973a69	QUILLSTONE MOTOR WORKS\nDwarka Sector 12, New Delhi - 110078     GSTIN: 07AABGT1814K1Z4\n\nTAX INVOICE\nInvoice No: QUI/00046          Date: 2026-03-12\nCustomer: I. Menon     Vehicle: DL 9C ZW 7915     Model: Maruti Baleno\nInsurance Policy: NW/MTR/2025/000084\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Radiator                                   1       16,440.00\n2   Front bumper assembly                      1       10,570.00\n3   Headlamp assembly (RH)                     1        9,930.00\n4   Labour charges                             1        4,810.00\n----------------------------------------------------------------\n                                       Sub-total       41,750.00\n                                       GST @ 18%        7,515.00\n                                     GRAND TOTAL      ₹49,265.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.99251+00
120	49	POLICE_REPORT	CLM-2026-00049_3_police_report.txt	db48d96c755f24a787752c92eb1bdbe27d4510b263071114fa9c237643f238aa	GENERAL DIARY ENTRY - LOCAL POLICE STATION, NEW DELHI\nG.D. No. 648B dated 09.03.2026\n\nOn 09.03.2026 at about 10:30 hrs, the complainant Imran Menon, r/o House No. 264, Dwarka Sector 12, New Delhi - 110078, reported that their vehicle DL 9C ZW 7915 (Maruti Baleno) was damaged near Dwarka Sector 12: front damage after hitting a road divider. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.992511+00
121	50	CLAIM_FORM	CLM-2026-00050_1_claim_form.txt	fbd59141e5fc35c6ce7e175665d7ec4c0527d285cd30034de6aaa37e92bf34e3	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2025/000064\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ Aarav Gupta\n  Mobile ................... +91 55172 18161\nSection 3: Loss details\n  Incident on .............. 12-03-2026\n  Location ................. DLF Phase 3, Gurugram\n  Description .............. Front damage after hitting a road divider\n  Vehicle .................. HR 26 ZV 7005 (Hyundai i20)\n  Estimated loss ........... Rs. 41,819.20\n\nSigned by the insured on 18-03-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.993955+00
122	50	INVOICE	CLM-2026-00050_2_invoice.txt	15ae04a2ad4995f3efd8fd9d8aaa3f548a91a31f8e1b4dd04efa09f157852e6e	Redwood Motor Works | Payment Receipt\nReceipt No: RED/00033    Date: 2026-06-17\nReceived from R. Khan towards accident repairs of vehicle HR 26 ZV 4392.\nTotal received: Rs. 41,819.20 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.993957+00
123	50	POLICE_REPORT	CLM-2026-00050_3_police_report.txt	d3ea94909cf598e4f030a001f3a9a709c152b840ec1960e3a35ee2f4fdd3082c	GENERAL DIARY ENTRY - LOCAL POLICE STATION, GURUGRAM\nG.D. No. 397B dated 12.03.2026\n\nOn 12.03.2026 at about 12:20 hrs, the complainant Aarav Gupta, r/o House No. 128, DLF Phase 3, Gurugram - 122002, reported that their vehicle HR 26 ZV 7005 (Hyundai i20) was damaged near DLF Phase 3: front damage after hitting a road divider. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.993958+00
124	51	CLAIM_FORM	CLM-2026-00051_1_claim_form.txt	4428da6f527ee901e10e3de0bbfaee7692d3b8418320d0532ec440316eea0171	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000025\n\nDear Sir/Madam,\n\nI, Karan Chopra, residing at House No. 470, Andheri West, Mumbai - 400058, wish to intimate a claim under the above policy. On 26 March 2026, my vehicle MH 02 ZX 3767 (Maruti Swift) was damaged: rear-ended at a traffic signal.\nI request reimbursement of INR 22,396.40 as per the attached documents.\n\nYours faithfully,\nKaran Chopra\nDate: 27 March 2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.995516+00
125	51	INVOICE	CLM-2026-00051_2_invoice.txt	905eec93b6be8ee01964b55e1f24c873d27945258cb3ddf506ec803725dab814	JOB CARD CUM BILL - Harbourline Car Clinic, Andheri West, Mumbai\nBill No. HAR/00025 | Dated 29 Mar 2026\nVehicle MH 02 ZX 3767 (Maruti Swift), owner KARAN CHOPRA\nAccident date as reported by customer: 2026-03-26\n\nWork done:\n - Tail lamp (RH) ........ Rs. 3,170/-\n - Rear bumper assembly ........ Rs. 8,030/-\n - Labour (denting, painting, fitting) ........ Rs. 7,780/-\n\nSub-total Rs. 18,980/-; GST 18% Rs. 3,416.40\nNET PAYABLE: Rs. 22,396.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.995519+00
126	51	POLICE_REPORT	CLM-2026-00051_3_police_report.txt	63244b7acb89be8429668f25ee2d51715c377542434b6c50e3ca351070f99acc	ACCIDENT REPORT - TRAFFIC POLICE, MUMBAI\nReport No: TR/MUM/2026/2356\nDate & time of accident: 26 Mar 2026, 20:50\nVehicle involved: MH 02 ZX 3767 (Maruti Swift)\nReported by: Karan Chopra\nLocation: Andheri West, Mumbai\nRemarks: Rear-ended at a traffic signal. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.99552+00
127	52	CLAIM_FORM	CLM-2026-00052_1_claim_form.txt	d180ca08fcfd02d473e5ac49d8e9b63d17d79f9538c48610c6812aa5e69224a4	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000078\n\nDear Sir/Madam,\n\nI, Nandini Mehta, residing at House No. 157, Gomti Nagar, Lucknow - 226010, wish to intimate a claim under the above policy. On 14 April 2026, my vehicle UP 32 ZV 6235 (Kia Seltos) was damaged: front damage after hitting a road divider.\nI request reimbursement of Rs. 30,550.20 as per the attached documents.\n\nYours faithfully,\nNandini Mehta\nDate: 19/04/2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.996968+00
128	52	INVOICE	CLM-2026-00052_2_invoice.txt	bedf1ed9155c1e9c90670549ad14e37638c8935f5b1c9165a9ee00455e4b2e95	MARIGOLD AUTO REPAIRS\nGomti Nagar, Lucknow - 226010     GSTIN: 09AABFT1777K1Z3\n\nTAX INVOICE\nInvoice No: MAR/00042          Date: 20 April 2026\nCustomer: N. Mehta     Vehicle: UP 32 ZV 6235     Model: Kia Seltos\nInsurance Policy: NW/MTR/2025/000078\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Radiator                                   1       13,280.00\n2   Headlamp assembly (RH)                     1        7,530.00\n3   Labour charges                             1        5,080.00\n----------------------------------------------------------------\n                                       Sub-total       25,890.00\n                                       GST @ 18%        4,660.20\n                                     GRAND TOTAL      ₹30,550.20\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.99697+00
129	52	POLICE_REPORT	CLM-2026-00052_3_police_report.txt	84ac03be2d9e37ec4c35e3c08b5d7737f3ed56ce9599b2a87a7b16f7f1459f7c	GENERAL DIARY ENTRY - LOCAL POLICE STATION, LUCKNOW\nG.D. No. 111B dated 20.04.2026\n\nOn 20.04.2026 at about 21:15 hrs, the complainant Nandini Mehta, r/o House No. 157, Gomti Nagar, Lucknow - 226010, reported that their vehicle UP 32 ZV 6235 (Kia Seltos) was damaged near Gomti Nagar: front damage after hitting a road divider. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.996971+00
130	53	CLAIM_FORM	CLM-2026-00053_1_claim_form.txt	c161e8bc599d76b86a9021053b05d7aee2e2aed6318425f61b3004e234227dca	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2025/000074\nProduct             : Private Car Package Policy\nName of Insured     : Harpreet Iyer\nContact Number      : +91 55329 21951\nAddress             : House No. 180, Powai, Mumbai - 400076\nDate of Loss        : 15-04-2026\nPlace of Loss       : Powai, Mumbai\nVehicle Reg. No.    : MH 03 ZY 5567\nNature of Loss      : Side collision while turning\nAmount Claimed      : Rs. 34,161/-\nDate of Intimation  : 15-04-2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.998438+00
131	53	INVOICE	CLM-2026-00053_2_invoice.txt	64e24cdfefb4390e9bf7bd8dd6f7d76b63f50a5a01f803895af189688ae675de	JOB CARD CUM BILL - Ambergate Car Clinic, Powai, Mumbai\nBill No. AMB/00039 | Dated 21 Apr 2026\nVehicle MH 03 ZY 5567 (Tata Nexon), owner Harpreet Iyer\nAccident date as reported by customer: 15/04/2026\n\nWork done:\n - ORVM assembly (LH) ........ Rs. 3,300/-\n - Front door panel (LH) ........ Rs. 11,900/-\n - Fender (LH) ........ Rs. 5,060/-\n - Labour (denting, painting, fitting) ........ Rs. 8,690/-\n\nSub-total Rs. 28,950/-; GST 18% Rs. 5,211/-\nNET PAYABLE: INR 34,161.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.998441+00
132	53	POLICE_REPORT	CLM-2026-00053_3_police_report.txt	3a074c0ea99d77d89ad0d2f0cd2f8ef382f2d141484f449d209830c8fae4a7dd	GENERAL DIARY ENTRY - LOCAL POLICE STATION, MUMBAI\nG.D. No. 396B dated 15.04.2026\n\nOn 15.04.2026 at about 10:50 hrs, the complainant Harpreet Iyer, r/o House No. 180, Powai, Mumbai - 400076, reported that their vehicle MH 03 ZY 5567 (Tata Nexon) was damaged near Powai: side collision while turning. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.998442+00
133	54	CLAIM_FORM	CLM-2026-00054_1_claim_form.txt	0fa3fa35a56be2bf4fea269811a18110a054995f5031be1f2c07d4ebd9359df5	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000022\n\nDear Sir/Madam,\n\nI, Neha Das, residing at House No. 223, Koramangala, Bengaluru - 560034, wish to intimate a claim under the above policy. On 23 April 2026, my vehicle KA 01 ZY 7146 (Toyota Innova Crysta) was damaged: front damage after hitting a road divider.\nI request reimbursement of ₹42,267.60 as per the attached documents.\n\nYours faithfully,\nNeha Das\nDate: 25-04-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.999851+00
134	54	INVOICE	CLM-2026-00054_2_invoice.txt	3aaad79350d5b0140db0af3b115ff4229b948e7e223793baf5524c055310a8d1	Ironbark Auto Repairs | Payment Receipt\nReceipt No: IRO/00022    Date: 25-04-2026\nReceived from N. Das towards accident repairs of vehicle KA 01 ZY 7146.\nTotal received: INR 42,267.60 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.999853+00
135	54	POLICE_REPORT	CLM-2026-00054_3_police_report.txt	5d297a57752b62b949ca58bad7a114303bb166d62e7f5ce9cf4877b3fc5205cd	ACCIDENT REPORT - TRAFFIC POLICE, BENGALURU\nReport No: TR/BEN/2026/9290\nDate & time of accident: 23 Apr 2026, 16:50\nVehicle involved: KA 01 ZY 7146 (Toyota Innova Crysta)\nReported by: Neha Das\nLocation: Koramangala, Bengaluru\nRemarks: Front damage after hitting a road divider. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:42.999854+00
136	55	CLAIM_FORM	CLM-2026-00055_1_claim_form.txt	1f169c4322a9abf8c685fd6c6633342b05b7c2a48ae1404c1c1ff2d46f41c9d5	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2025/000015\nProduct             : Private Car Package Policy\nName of Insured     : Suresh Verma\nContact Number      : +91 55171 79158\nAddress             : House No. 474, Lajpat Nagar, New Delhi - 110024\nDate of Loss        : 01.05.2026\nPlace of Loss       : Lajpat Nagar, New Delhi\nVehicle Reg. No.    : DL 3C ZV 2165\nNature of Loss      : Hit by an unidentified vehicle while parked\nAmount Claimed      : INR 31,836.40\nDate of Intimation  : 01.05.2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.001262+00
137	55	INVOICE	CLM-2026-00055_2_invoice.txt	c73e56a58055f761f87737aed8e5f768a378b1ffc2bd1c699d0681c594508f37	JOB CARD CUM BILL - Harbourline Auto Care, Lajpat Nagar, New Delhi\nBill No. HAR/00015 | Dated 07 May 2026\nVehicle DL 3C ZV 2165 (Tata Punch), owner SURESH VERMA\nAccident date as reported by customer: 01/05/2026\n\nWork done:\n - Tail lamp (RH) ........ Rs. 2,680/-\n - Quarter panel (RH) ........ Rs. 9,130/-\n - Rear door panel (RH) ........ Rs. 9,320/-\n - Labour (denting, painting, fitting) ........ Rs. 5,850/-\n\nSub-total Rs. 26,980/-; GST 18% Rs. 4,856.40\nNET PAYABLE: INR 31,836.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.001264+00
138	55	POLICE_REPORT	CLM-2026-00055_3_police_report.txt	3126f379c803f6b4b8c9228d0f4f80e6848c6d9d34804b2a0966b0835b88b4cb	ACCIDENT REPORT - TRAFFIC POLICE, NEW DELHI\nReport No: TR/NEW/2026/9422\nDate & time of accident: 01 May 2026, 19:15\nVehicle involved: DL 3C ZV 2165 (Tata Punch)\nReported by: Suresh Verma\nLocation: Lajpat Nagar, New Delhi\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.001265+00
139	56	CLAIM_FORM	CLM-2026-00056_1_claim_form.txt	fe41ec380c96b3857bc2c8c720604ff2612661fa1b588b5dbb2676bd251858b6	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2025/000057\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ Swati Patel\n  Mobile ................... +91 55939 26708\nSection 3: Loss details\n  Admitted on .............. 04.05.2026\n  Location ................. Dwarka Sector 12, New Delhi\n  Description .............. Community-acquired pneumonia - IV antibiotics\n  Estimated loss ........... INR 41,270.00\n\nSigned by the insured on 09.05.2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.002615+00
140	56	MEDICAL_BILL	CLM-2026-00056_2_medical_bill.txt	b8384102b641cd395ce0aaa3c4b9ea572c4fc670a56df819422e70af3fad7208	Willowmere Hospital\nDISCHARGE SUMMARY AND BILLING NOTE\n\nS. Patel was admitted on 04 May 2026 with community-acquired pneumonia and was managed with IV antibiotics. The patient was discharged in stable condition on 08 May 2026.\n\nFinal bill no. WIB-00020 amounting to Rs. 41,270/- has been settled in full.\nBreak-up: Room charges (4 days @ 4500) Rs. 18,000/-; Medicines and consumables Rs. 16,750/-; Laboratory and radiology Rs. 6,520/-.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.002618+00
141	57	CLAIM_FORM	CLM-2026-00057_1_claim_form.txt	cc4291e167cf33f26e6a40adff8067fea2a1584af66eb3f65778b83ff77e1997	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2026/000004\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ VIVAAN AGARWAL\n  Mobile ................... +91 55322 86334\nSection 3: Loss details\n  Incident on .............. 08-05-2026\n  Location ................. Navrangpura, Ahmedabad\n  Description .............. Windshield and bonnet damaged by a falling branch\n  Vehicle .................. GJ 01 ZW 5799 (Mahindra XUV300)\n  Estimated loss ........... Rs. 26,727/-\n\nSigned by the insured on 11-05-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.003985+00
142	57	INVOICE	CLM-2026-00057_2_invoice.txt	ad7d437e1421f22ecff7ccb6058ba4690b83ba2f65fc736c225afb2585cfc402	TEALBROOK AUTO REPAIRS\nNavrangpura, Ahmedabad - 380009     GSTIN: 24AABGT1814K1Z4\n\nTAX INVOICE\nInvoice No: TEA/00004          Date: 14.05.2026\nCustomer: V. Agarwal     Vehicle: GJ 01 ZW 5799     Model: Mahindra XUV300\nInsurance Policy: NW/MTR/2026/000004\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Wiper assembly                             1        1,710.00\n2   Windshield glass                           1       15,440.00\n3   Labour charges                             1        5,500.00\n----------------------------------------------------------------\n                                       Sub-total       22,650.00\n                                       GST @ 18%        4,077.00\n                                     GRAND TOTAL      ₹26,727.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.003987+00
143	57	POLICE_REPORT	CLM-2026-00057_3_police_report.txt	fdd92c068f743c50f1712e5925905f05dfeaddf1260bd1b6d89c73e83c1bb85e	ACCIDENT REPORT - TRAFFIC POLICE, AHMEDABAD\nReport No: TR/AHM/2026/3799\nDate & time of accident: 08 May 2026, 18:40\nVehicle involved: GJ 01 ZW 5799 (Mahindra XUV300)\nReported by: VIVAAN AGARWAL\nLocation: Navrangpura, Ahmedabad\nRemarks: Windshield and bonnet damaged by a falling branch. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.003988+00
144	58	CLAIM_FORM	CLM-2026-00058_1_claim_form.txt	c5a1a1a2d4a8fe6fca9dda37e7463ddf3d884e04857e0f512457376fe1f9364d	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2025/000034\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ Aditya Sethi\n  Mobile ................... +91 55412 29903\nSection 3: Loss details\n  Admitted on .............. 08-05-2026\n  Location ................. Navrangpura, Ahmedabad\n  Description .............. Community-acquired pneumonia - IV antibiotics\n  Estimated loss ........... INR 35,350.00\n\nSigned by the insured on 19-05-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.005396+00
145	58	MEDICAL_BILL	CLM-2026-00058_2_medical_bill.txt	a655e83b09213e35f3d32275c5c8bd1a83ae72efa55ef3c40314d3eacbc384af	HOLLYFIELD MULTISPECIALITY HOSPITAL\nNavrangpura, Ahmedabad\n\nFINAL HOSPITAL BILL\nBill No: HOB-00008     UHID: 194452\nPatient Name: Aditya Sethi\nDate of Admission: 08-05-2026\nDate of Discharge: 12-05-2026\nDiagnosis: Community-acquired pneumonia - IV antibiotics\n------------------------------------------------------------\nRoom charges (4 days @ 3500)                       14,000.00\nMedicines and consumables                          16,300.00\nLaboratory and radiology                            5,050.00\n------------------------------------------------------------\nNET AMOUNT                                       Rs 35350.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.005398+00
146	59	CLAIM_FORM	CLM-2026-00059_1_claim_form.txt	1336d62f1f9484b6a2a33e15b3dbe43ab48eec14cd290ab68de38beba8d48938	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/PRP/2025/000046\n\nDear Sir/Madam,\n\nI, Nandini Rao, residing at House No. 109, Dwarka Sector 12, New Delhi - 110078, wish to intimate a claim under the above policy. On 10 May 2026, my home suffered damage: short-circuit fire in kitchen.\nI request reimbursement of ₹1,84,670.00 as per the attached documents.\n\nYours faithfully,\nNandini Rao\nDate: 14.05.2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.006715+00
147	59	INVOICE	CLM-2026-00059_2_invoice.txt	74ed51a27e2ecebeae954eeb824b181bfdef6c3a435e23fa0eef6a9ee3be7234	BRICKFIELD HOME REPAIRS\nNew Delhi\n\nTAX INVOICE\nInvoice No: BRI-0004    Date: 2026-05-19\nClient: NANDINI RAO, House No. 109, Dwarka Sector 12, New Delhi - 110078\n------------------------------------------------------------\nElectrical rewiring (kitchen)                      22,100.00\nModular kitchen cabinet replacement                99,500.00\nSmoke cleaning and repainting                      16,100.00\nLabour and site supervision                        18,800.00\n------------------------------------------------------------\nSub-total                                        1,56,500.00\nGST 18%                                            28,170.00\nTOTAL                                           Rs 184670.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.006718+00
148	60	CLAIM_FORM	CLM-2026-00060_1_claim_form.txt	7d0f1d90e2503c3c3b665cd3a6ccb83e2d22818f2b7b5825c72bdfe0b0e8931d	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2026/000002\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ Tanvi Bose\n  Mobile ................... +91 55324 26411\nSection 3: Loss details\n  Incident on .............. 12.05.2026\n  Location ................. Malviya Nagar, Jaipur\n  Description .............. Front damage after hitting a road divider\n  Vehicle .................. RJ 14 ZW 1622 (Hyundai Creta)\n  Estimated loss ........... INR 27,977.80\n\nSigned by the insured on 13.05.2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.008097+00
149	60	INVOICE	CLM-2026-00060_2_invoice.txt	3eceaffdaead2ed3327f10fc7fea81f481534f2bd067637be9d3410d46bf613b	Marigold Auto Care | Payment Receipt\nReceipt No: MAR/00002    Date: 16.05.2026\nReceived from Tanvi Bose towards accident repairs of vehicle RJ 14 ZW 1622.\nTotal received: Rs. 27,977.80 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.008099+00
150	60	POLICE_REPORT	CLM-2026-00060_3_police_report.txt	e36f34e567c742ac80265aa6c3df65d0968aae97fd02a338794423c2a0f20abe	ACCIDENT REPORT - TRAFFIC POLICE, JAIPUR\nReport No: TR/JAI/2026/9333\nDate & time of accident: 12 May 2026, 14:50\nVehicle involved: RJ 14 ZW 1622 (Hyundai Creta)\nReported by: Tanvi Bose\nLocation: Malviya Nagar, Jaipur\nRemarks: Front damage after hitting a road divider. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.0081+00
174	69	POLICE_REPORT	CLM-2026-00069_3_police_report.txt	de4640bc320c82a1e76e7106ace427d288b3afe455980a656ce8addc7c12b516	ACCIDENT REPORT - TRAFFIC POLICE, GURUGRAM\nReport No: TR/GUR/2026/7896\nDate & time of accident: 15 Jun 2026, 17:50\nVehicle involved: HR 26 ZV 4392 (Honda City)\nReported by: Riya Khan\nLocation: DLF Phase 3, Gurugram\nRemarks: Front damage after hitting a road divider. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.020678+00
151	61	CLAIM_FORM	CLM-2026-00061_1_claim_form.txt	14487e58b2aa06a23da1f5aa8ac7717e0af29e6e0404e7028304639feacd1c7c	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2025/000019\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ Deepak Nair\n  Mobile ................... +91 55672 36130\nSection 3: Loss details\n  Incident on .............. 15 May 2026\n  Location ................. Rohini Sector 9, New Delhi\n  Description .............. Front damage after hitting a road divider\n  Vehicle .................. DL 8C ZY 3440 (Kia Seltos)\n  Estimated loss ........... ₹30,786.20\n\nSigned by the insured on 18 May 2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.009515+00
152	61	INVOICE	CLM-2026-00061_2_invoice.txt	745f04fff29ac10d2bdedf652cb18d8c0d58194aae14dcede99c44751338472c	NORTHGATE MOTOR WORKS\nRohini Sector 9, New Delhi - 110085     GSTIN: 07AABFT1777K1Z3\n\nTAX INVOICE\nInvoice No: NOR/00019          Date: 2026-05-18\nCustomer: DEEPAK NAIR     Vehicle: DL 8C ZY 3440     Model: Kia Seltos\nInsurance Policy: NW/MTR/2025/000019\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Radiator                                   1        9,340.00\n2   Front bumper assembly                      1        8,730.00\n3   Labour charges                             1        8,020.00\n----------------------------------------------------------------\n                                       Sub-total       26,090.00\n                                       GST @ 18%        4,696.20\n                                     GRAND TOTAL     Rs 30786.20\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.009518+00
153	61	POLICE_REPORT	CLM-2026-00061_3_police_report.txt	2a56b717f769e5a964fcefcab1ffc40a83349c4b9be82456041e5117699216b2	ACCIDENT REPORT - TRAFFIC POLICE, NEW DELHI\nReport No: TR/NEW/2026/1344\nDate & time of accident: 15 May 2026, 18:05\nVehicle involved: DL 8C ZY 3440 (Kia Seltos)\nReported by: DEEPAK NAIR\nLocation: Rohini Sector 9, New Delhi\nRemarks: Front damage after hitting a road divider. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.009518+00
154	62	CLAIM_FORM	CLM-2026-00062_1_claim_form.txt	26c3233245a54a3c1db4f9d7c28acf3cfe01629127ac76d0aabebf2a9b8e0092	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2026/000017\nProduct             : Private Car Package Policy\nName of Insured     : Arjun Singh\nContact Number      : +91 55177 82700\nAddress             : House No. 185, Malviya Nagar, Jaipur - 302017\nDate of Loss        : 2026-05-21\nPlace of Loss       : Malviya Nagar, Jaipur\nVehicle Reg. No.    : RJ 14 ZX 7131\nNature of Loss      : Rear-ended at a traffic signal\nAmount Claimed      : Rs. 22,195.80\nDate of Intimation  : 2026-05-29\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.01096+00
155	62	INVOICE	CLM-2026-00062_2_invoice.txt	ad9c71e308718d8624030787b73fa06ee72593e01ba07ba5ac90585f1e66e428	JOB CARD CUM BILL - Cobalt Auto Care, Malviya Nagar, Jaipur\nBill No. COB/00017 | Dated 25 May 2026\nVehicle RJ 14 ZX 7131 (Hyundai i20), owner A. Singh\nAccident date as reported by customer: 21.05.2026\n\nWork done:\n - Tail lamp (RH) ........ Rs. 4,160/-\n - Boot lid panel ........ Rs. 10,840/-\n - Labour (denting, painting, fitting) ........ Rs. 3,810/-\n\nSub-total Rs. 18,810/-; GST 18% Rs. 3,385.80\nNET PAYABLE: ₹22,195.80\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.010962+00
156	62	POLICE_REPORT	CLM-2026-00062_3_police_report.txt	d86a9967d72faf0c3cb26162b0d445fc07f3e4664243ef273aa912d0d5d9f567	ACCIDENT REPORT - TRAFFIC POLICE, JAIPUR\nReport No: TR/JAI/2026/8888\nDate & time of accident: 21 May 2026, 08:15\nVehicle involved: RJ 14 ZX 7131 (Hyundai i20)\nReported by: ARJUN SINGH\nLocation: Malviya Nagar, Jaipur\nRemarks: Rear-ended at a traffic signal. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.010963+00
157	63	CLAIM_FORM	CLM-2026-00063_1_claim_form.txt	18eaa928977a93833d02c7517f26ab3d5ac25a580f804f68a24a059875d0535d	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/PRP/2026/000047\n\nDear Sir/Madam,\n\nI, Rakesh Rao, residing at House No. 844, Navrangpura, Ahmedabad - 380009, wish to intimate a claim under the above policy. On 22 May 2026, my home suffered damage: short-circuit fire in kitchen.\nI request reimbursement of Rs. 1,55,760/- as per the attached documents.\n\nYours faithfully,\nRakesh Rao\nDate: 23.05.2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.012337+00
158	63	INVOICE	CLM-2026-00063_2_invoice.txt	98a32785b1f25f25afed356cfac9b8af6ae3e45db233e8972e56ef9068c37902	Stonebridge Home Repairs - Repair Bill\nBill STO-0005 dated 04 June 2026\nWork carried out at the residence of Rakesh Rao after the incident of 22 May 2026:\n  * Electrical rewiring (kitchen): Rs. 28,700/-\n  * Modular kitchen cabinet replacement: Rs. 78,600/-\n  * Smoke cleaning and repainting: Rs. 16,400/-\n  * Labour: Rs. 8,300/-\nTotal payable (incl. 18% GST): Rs. 1,55,760/-\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.012339+00
159	64	CLAIM_FORM	CLM-2026-00064_1_claim_form.txt	448d210f07b24b3b8d1d362b59d725efd5dedab8077d8979a573ec1b3fa91cb9	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2026/000024\nProduct             : Private Car Package Policy\nName of Insured     : Anjali Deshpande\nContact Number      : +91 55751 77623\nAddress             : House No. 652, Powai, Mumbai - 400076\nDate of Loss        : 2026-06-01\nPlace of Loss       : Powai, Mumbai\nVehicle Reg. No.    : MH 03 ZY 6585\nNature of Loss      : Side collision while turning\nAmount Claimed      : INR 36,627.20\nDate of Intimation  : 2026-06-04\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.013692+00
160	64	INVOICE	CLM-2026-00064_2_invoice.txt	f67d5b6dca4791f8e05aaea23badceec8ad90742b44cf6bd399b5f70b7c547f0	AMBERGATE MOTOR WORKS\nPowai, Mumbai - 400076     GSTIN: 27AABFT1777K1Z3\n\nTAX INVOICE\nInvoice No: AMB/00024          Date: 04 Jun 2026\nCustomer: ANJALI DESHPANDE     Vehicle: MH 03 ZY 6585     Model: Tata Punch\nInsurance Policy: NW/MTR/2026/000024\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   ORVM assembly (LH)                         1        4,950.00\n2   Front door panel (LH)                      1       13,380.00\n3   Fender (LH)                                1        6,440.00\n4   Labour charges                             1        6,270.00\n----------------------------------------------------------------\n                                       Sub-total       31,040.00\n                                       GST @ 18%        5,587.20\n                                     GRAND TOTAL      ₹36,627.20\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.013695+00
161	64	POLICE_REPORT	CLM-2026-00064_3_police_report.txt	0e5177a7525cc0f7f038df32194728c2b1e3b0b355b5fcdf71c645a3c42075db	ACCIDENT REPORT - TRAFFIC POLICE, MUMBAI\nReport No: TR/MUM/2026/8598\nDate & time of accident: 01 Jun 2026, 09:05\nVehicle involved: MH 03 ZY 6585 (Tata Punch)\nReported by: Anjali Deshpande\nLocation: Powai, Mumbai\nRemarks: Side collision while turning. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.013696+00
162	65	CLAIM_FORM	CLM-2026-00065_1_claim_form.txt	c16201f54b77c9febef5426733f9cfcf65a9d6571d4672955262d4eaf5980fa1	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/PRP/2026/000045\nProduct             : Home Shield Policy\nName of Insured     : MANISH MALHOTRA\nContact Number      : +91 55800 23206\nAddress             : House No. 535, Madhapur, Hyderabad - 500081\nDate of Loss        : 04.06.2026\nPlace of Loss       : Madhapur, Hyderabad\nNature of Loss      : Water seepage from overhead tank damaged walls and flooring\nAmount Claimed      : Rs 131216.00\nDate of Intimation  : 09.06.2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.015087+00
163	65	INVOICE	CLM-2026-00065_2_invoice.txt	cb4aee237889567ecdde8bc98d1cad1a319e2e0ebed94e19922aa26011957c0f	Oakline Home Repairs - Repair Bill\nBill OAK-0003 dated 16 June 2026\nWork carried out at the residence of MANISH MALHOTRA after the incident of 04 Jun 2026:\n  * Wall plastering and waterproofing: Rs. 26,800/-\n  * Replacement of damaged vitrified flooring: Rs. 55,500/-\n  * Repainting of affected rooms: Rs. 13,900/-\n  * Labour: Rs. 15,000/-\nTotal payable (incl. 18% GST): INR 1,31,216.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.015089+00
164	66	CLAIM_FORM	CLM-2026-00066_1_claim_form.txt	504bc8dfe483259734a2bd6bb416413a45537bfbc871b06920d383ba95ab74b5	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2025/000023\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ Pooja Tiwari\n  Mobile ................... +91 55498 78911\nSection 3: Loss details\n  Incident on .............. 06/06/2026\n  Location ................. Sector 15, Faridabad\n  Description .............. Hit by an unidentified vehicle while parked\n  Vehicle .................. HR 51 ZW 9036 (Tata Punch)\n  Estimated loss ........... Rs 41559.60\n\nSigned by the insured on 09/06/2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.016504+00
165	66	INVOICE	CLM-2026-00066_2_invoice.txt	ae1087e5c0549ac61e77ab1d8537e6e75b7bd7d8e1135d644d00d958a197c269	JOB CARD CUM BILL - Tealbrook Car Clinic, Sector 15, Faridabad\nBill No. TEA/00023 | Dated 11 Jun 2026\nVehicle HR 51 ZW 9036 (Tata Punch), owner Pooja Tiwari\nAccident date as reported by customer: 06 June 2026\n\nWork done:\n - Quarter panel (RH) ........ Rs. 10,280/-\n - Tail lamp (RH) ........ Rs. 3,080/-\n - Rear door panel (RH) ........ Rs. 13,170/-\n - Labour (denting, painting, fitting) ........ Rs. 8,690/-\n\nSub-total Rs. 35,220/-; GST 18% Rs. 6,339.60\nNET PAYABLE: ₹41,559.60\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.016506+00
166	66	POLICE_REPORT	CLM-2026-00066_3_police_report.txt	fec66530c5f7ca1a7937b2e9028353f0b481febf42c1e48451de17f1949b34a0	GENERAL DIARY ENTRY - LOCAL POLICE STATION, FARIDABAD\nG.D. No. 226B dated 06.06.2026\n\nOn 06.06.2026 at about 13:30 hrs, the complainant Pooja Tiwari, r/o House No. 236, Sector 15, Faridabad - 121007, reported that their vehicle HR 51 ZW 9036 (Tata Punch) was damaged near Sector 15: hit by an unidentified vehicle while parked. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.016507+00
167	67	CLAIM_FORM	CLM-2026-00067_1_claim_form.txt	468eec660c83922eda6d0989b105ce6b535d1dff456732518733d797ac8d153d	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2026/000067\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ RIYA SHARMA\n  Mobile ................... +91 55480 74856\nSection 3: Loss details\n  Incident on .............. 12/06/2026\n  Location ................. Sector 15, Faridabad\n  Description .............. Hit by an unidentified vehicle while parked\n  Vehicle .................. HR 51 ZV 8638 (Tata Punch)\n  Estimated loss ........... ₹21,582.20\n\nSigned by the insured on 15/06/2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.017927+00
168	67	INVOICE	CLM-2026-00067_2_invoice.txt	08b066241919a9f7ed5d6e8cb8f7804b9cc4cd5a0e7350820e64153632ac5ffb	JOB CARD CUM BILL - Redfern Auto Hub, Sector 15, Faridabad\nBill No. RED/00035 | Dated 14 Jun 2026\nVehicle HR 51 ZV 8638 (Tata Punch), owner RIYA SHARMA\nAccident date as reported by customer: 12 Jun 2026\n\nWork done:\n - Quarter panel (RH) ........ Rs. 10,700/-\n - Tail lamp (RH) ........ Rs. 3,370/-\n - Labour (denting, painting, fitting) ........ Rs. 4,220/-\n\nSub-total Rs. 18,290/-; GST 18% Rs. 3,292.20\nNET PAYABLE: Rs 21582.20\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.017929+00
169	67	POLICE_REPORT	CLM-2026-00067_3_police_report.txt	e1d75b4abd00aaed5107c6191859741dc434dc3d3c641158be415b6114c2bfad	ACCIDENT REPORT - TRAFFIC POLICE, FARIDABAD\nReport No: TR/FAR/2026/2184\nDate & time of accident: 12 Jun 2026, 19:50\nVehicle involved: HR 51 ZV 8638 (Tata Punch)\nReported by: Riya Sharma\nLocation: Sector 15, Faridabad\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.01793+00
170	68	CLAIM_FORM	CLM-2026-00068_1_claim_form.txt	a1ff75451156d7d2b5ee85376f4cce7b4abfa55b14be041840294dd9da4ec943	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/HLT/2026/000031\n\nDear Sir/Madam,\n\nI, Aarav Joshi, residing at House No. 826, Malviya Nagar, Jaipur - 302017, wish to intimate a claim under the above policy. I was admitted to hospital on 15 June 2026 for dengue fever - supportive care.\nI request reimbursement of ₹49,850.00 as per the attached documents.\n\nYours faithfully,\nAarav Joshi\nDate: 22-06-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.019292+00
171	68	MEDICAL_BILL	CLM-2026-00068_2_medical_bill.txt	80f4540e9e615c3310f734df22458345f6f69067b3ef7b8f7ae4be125c0f4fb2	CEDARBROOK MEDICAL CENTRE\nMalviya Nagar, Jaipur\n\nFINAL HOSPITAL BILL\nBill No: CEB-00005     UHID: 180802\nPatient Name: Aarav Joshi\nDate of Admission: 15 Jun 2026\nDate of Discharge: 20 Jun 2026\nDiagnosis: Dengue fever - supportive care\n------------------------------------------------------------\nRoom charges (5 days @ 6000)                       30,000.00\nMedicines and consumables                          12,620.00\nLaboratory and radiology                            7,230.00\n------------------------------------------------------------\nNET AMOUNT                                       Rs 49850.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.019294+00
172	69	CLAIM_FORM	CLM-2026-00069_1_claim_form.txt	ed344e34ff5781451eba13499739277240b532e3a6a845ecf5893dd4ff186ded	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2026/000063\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ RIYA KHAN\n  Mobile ................... +91 55873 47615\nSection 3: Loss details\n  Incident on .............. 15 Jun 2026\n  Location ................. DLF Phase 3, Gurugram\n  Description .............. Front damage after hitting a road divider\n  Vehicle .................. HR 26 ZV 4392 (Honda City)\n  Estimated loss ........... ₹41,819.20\n\nSigned by the insured on 15 Jun 2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.020674+00
175	70	CLAIM_FORM	CLM-2026-00070_1_claim_form.txt	e4456fba9ab0661d7ebbf6bd78ef109dbc1fc0fd6d4def1c9e420f632debd4d4	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2025/000068\nProduct             : Private Car Package Policy\nName of Insured     : SWATI SHARMA\nContact Number      : +91 55480 74856\nAddress             : House No. 326, Sector 15, Faridabad - 121007\nDate of Loss        : 18-06-2026\nPlace of Loss       : Sector 15, Faridabad\nVehicle Reg. No.    : HR 51 ZY 6144\nNature of Loss      : Hit by an unidentified vehicle while parked\nAmount Claimed      : Rs. 24,461.40\nDate of Intimation  : 18-06-2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.022128+00
176	70	INVOICE	CLM-2026-00070_2_invoice.txt	32246393ee9bfef3b4fff0a4216b44f9666cdd8aa796edc44d15158b7b7476b1	JOB CARD CUM BILL - Redfern Auto Hub, Sector 15, Faridabad\nBill No. RED/00036 | Dated 21 Jun 2026\nVehicle HR 51 ZY 6144 (Maruti Baleno), owner S. Sharma\nAccident date as reported by customer: 18 Jun 2026\n\nWork done:\n - Tail lamp (RH) ........ Rs. 3,890/-\n - Quarter panel (RH) ........ Rs. 11,960/-\n - Labour (denting, painting, fitting) ........ Rs. 4,880/-\n\nSub-total Rs. 20,730/-; GST 18% Rs. 3,731.40\nNET PAYABLE: ₹24,461.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.02213+00
177	70	POLICE_REPORT	CLM-2026-00070_3_police_report.txt	83b8d1ef448f698e75608e0d3f5b69071317f1a8c4f3277bd95e7ce18533e014	GENERAL DIARY ENTRY - LOCAL POLICE STATION, FARIDABAD\nG.D. No. 548B dated 18.06.2026\n\nOn 18.06.2026 at about 18:30 hrs, the complainant SWATI SHARMA, r/o House No. 326, Sector 15, Faridabad - 121007, reported that their vehicle HR 51 ZY 6144 (Maruti Baleno) was damaged near Sector 15: hit by an unidentified vehicle while parked. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.022131+00
178	71	CLAIM_FORM	CLM-2026-00071_1_claim_form.txt	e268d2a751d085bf74b3a697fc5760b6a2be7c05574fc32998d8020ba3435a48	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000016\n\nDear Sir/Madam,\n\nI, Meera Menon, residing at House No. 266, Madhapur, Hyderabad - 500081, wish to intimate a claim under the above policy. On 24 June 2026, my vehicle TG 07 ZY 3298 (Mahindra XUV300) was damaged: side collision while turning.\nI request reimbursement of INR 16,307.60 as per the attached documents.\n\nYours faithfully,\nMeera Menon\nDate: 24-06-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.023593+00
179	71	INVOICE	CLM-2026-00071_2_invoice.txt	1c2f95daa78e1bf208f527035db2ea55a8fcb2cd35338e17171d534403ebf7c2	JOB CARD CUM BILL - Ambergate Auto Repairs, Madhapur, Hyderabad\nBill No. AMB/00016 | Dated 27 Jun 2026\nVehicle TG 07 ZY 3298 (Mahindra XUV300), owner M. Menon\nAccident date as reported by customer: 24 June 2026\n\nWork done:\n - Fender (LH) ........ Rs. 6,210/-\n - ORVM assembly (LH) ........ Rs. 4,010/-\n - Labour (denting, painting, fitting) ........ Rs. 3,600/-\n\nSub-total Rs. 13,820/-; GST 18% Rs. 2,487.60\nNET PAYABLE: ₹16,307.60\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.023596+00
180	71	POLICE_REPORT	CLM-2026-00071_3_police_report.txt	2dfa484dd2cdc26fcc9c27ddb6ac9ce567885457c9b983250dbc4c018f799085	ACCIDENT REPORT - TRAFFIC POLICE, HYDERABAD\nReport No: TR/HYD/2026/7037\nDate & time of accident: 24 Jun 2026, 10:40\nVehicle involved: TG 07 ZY 3298 (Mahindra XUV300)\nReported by: Meera Menon\nLocation: Madhapur, Hyderabad\nRemarks: Side collision while turning. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.023596+00
181	72	CLAIM_FORM	CLM-2026-00072_1_claim_form.txt	fbfa2309a1e53a17390bbd7d54bcf5687608924eb85f4a320e892d1eb4fbd7e1	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2025/000069\nProduct             : Private Car Package Policy\nName of Insured     : SWATI MEHTA\nContact Number      : +91 55607 29058\nAddress             : House No. 717, Sector 15, Faridabad - 121007\nDate of Loss        : 24/06/2026\nPlace of Loss       : Sector 15, Faridabad\nVehicle Reg. No.    : HR 51 ZX 3102\nNature of Loss      : Hit by an unidentified vehicle while parked\nAmount Claimed      : INR 40,013.80\nDate of Intimation  : 02/07/2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.025001+00
182	72	INVOICE	CLM-2026-00072_2_invoice.txt	d0c5893050660896f725be61b7e2656c16b52f9f76808d78302c3742454cb472	Redfern Auto Hub | Payment Receipt\nReceipt No: RED/00037    Date: 30 Jun 2026\nReceived from S. Mehta towards accident repairs of vehicle HR 51 ZX 3102.\nTotal received: ₹40,013.80 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.025004+00
183	72	POLICE_REPORT	CLM-2026-00072_3_police_report.txt	85f7b50bd4cea38ae21ad11064c72d2337887394bf79d843d78bb29919baf33d	ACCIDENT REPORT - TRAFFIC POLICE, FARIDABAD\nReport No: TR/FAR/2026/5155\nDate & time of accident: 24 Jun 2026, 22:40\nVehicle involved: HR 51 ZX 3102 (Kia Seltos)\nReported by: SWATI MEHTA\nLocation: Sector 15, Faridabad\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.025005+00
184	73	CLAIM_FORM	CLM-2026-00073_1_claim_form.txt	0ded3ae5d5cb32391ee48ffdb0e03e136bfe076b5e39519f9489af41d6e0c75c	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000060\n\nDear Sir/Madam,\n\nI, Rakesh Das, residing at House No. 453, Sector 62, Noida - 201309, wish to intimate a claim under the above policy. On 25 June 2026, my vehicle UP 16 ZY 7457 (Toyota Innova Crysta) was damaged: windshield and bonnet damaged by a falling branch.\nI request reimbursement of Rs. 52,370/- as per the attached documents.\n\nYours faithfully,\nRakesh Das\nDate: 29-06-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.026509+00
185	73	INVOICE	CLM-2026-00073_2_invoice.txt	052bd3fec2c5f97eba063ce5c1bf4c0fb71631ba798c8eaba60acb17fd62bd38	JUNIPER MOTOR WORKS\nSector 62, Noida - 201309     GSTIN: 09AABKT1703K1Z1\n\nTAX INVOICE\nInvoice No: JUN/00032          Date: 28 June 2026\nCustomer: R. Das     Vehicle: UP 16 ZY 7457     Model: Toyota Innova Crysta\nInsurance Policy: NW/MTR/2025/000060\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Windshield glass                           1       10,510.00\n2   Bonnet panel                               1       10,870.00\n3   Labour charges                             1        9,230.00\n----------------------------------------------------------------\n                                       Sub-total       30,610.00\n                                       GST @ 18%        5,509.80\n                                     GRAND TOTAL      ₹36,119.80\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.026512+00
186	73	POLICE_REPORT	CLM-2026-00073_3_police_report.txt	14ed9f273d76a31efdb7faecb322b7e4a1b386fd58fcbf934f68f2ed4faf0bba	GENERAL DIARY ENTRY - LOCAL POLICE STATION, NOIDA\nG.D. No. 230B dated 25.06.2026\n\nOn 25.06.2026 at about 12:05 hrs, the complainant Rakesh Das, r/o House No. 453, Sector 62, Noida - 201309, reported that their vehicle UP 16 ZY 7457 (Toyota Innova Crysta) was damaged near Sector 62: windshield and bonnet damaged by a falling branch. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.026513+00
187	74	CLAIM_FORM	CLM-2026-00074_1_claim_form.txt	bac87df38d1af7c00e8f9391ede9b1d9e9973ab4b7120d1a178e9e1ed8365c94	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000070\n\nDear Sir/Madam,\n\nI, Vikram Singh, residing at House No. 802, Sector 15, Faridabad - 121007, wish to intimate a claim under the above policy. On 28 June 2026, my vehicle HR 51 ZW 7732 (Toyota Innova Crysta) was damaged: hit by an unidentified vehicle while parked.\nI request reimbursement of Rs 37004.80 as per the attached documents.\n\nYours faithfully,\nVikram Singh\nDate: 06 July 2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.027961+00
188	74	INVOICE	CLM-2026-00074_2_invoice.txt	911c387f0d9c36106841e2e767e282f582f267f79aa7b347ddffc62f4c6738ea	Redfern Auto Hub | Payment Receipt\nReceipt No: RED/00038    Date: 30/06/2026\nReceived from VIKRAM SINGH towards accident repairs of vehicle HR 51 ZW 7732.\nTotal received: ₹37,004.80 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.027963+00
189	74	POLICE_REPORT	CLM-2026-00074_3_police_report.txt	770a1f4fa89b22233c2010f4809de42bfd63c8c92966a74cf17a170e670a3679	ACCIDENT REPORT - TRAFFIC POLICE, FARIDABAD\nReport No: TR/FAR/2026/9497\nDate & time of accident: 28 Jun 2026, 15:20\nVehicle involved: HR 51 ZW 7732 (Toyota Innova Crysta)\nReported by: Vikram Singh\nLocation: Sector 15, Faridabad\nRemarks: Hit by an unidentified vehicle while parked. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.027964+00
190	75	CLAIM_FORM	CLM-2026-00075_1_claim_form.txt	550d5798b250259f020602775553e7d149a87096ebcea01a389053b8c333dc0d	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2025/000021\nProduct             : Private Car Package Policy\nName of Insured     : SURESH MEHTA\nContact Number      : +91 55198 39808\nAddress             : House No. 862, Powai, Mumbai - 400076\nDate of Loss        : 29/06/2026\nPlace of Loss       : Powai, Mumbai\nVehicle Reg. No.    : MH 03 ZW 2665\nNature of Loss      : Rear-ended at a traffic signal\nAmount Claimed      : Rs. 40,556.60\nDate of Intimation  : 04/07/2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.02945+00
191	75	INVOICE	CLM-2026-00075_2_invoice.txt	ce741b7a8b4db4c3eda2d0cc5bfd3dc4ed24845253debdbaf6e473cca87f6828	Ambergate Car Clinic | Payment Receipt\nReceipt No: AMB/00021    Date: 05/07/2026\nReceived from SURESH MEHTA towards accident repairs of vehicle MH 03 ZW 2665.\nTotal received: INR 40,556.60 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.029453+00
192	75	POLICE_REPORT	CLM-2026-00075_3_police_report.txt	fab8e64ae1599817a7af635e9eb5112df61d19079f4e2b3ae07d7dc326920fb0	GENERAL DIARY ENTRY - LOCAL POLICE STATION, MUMBAI\nG.D. No. 231B dated 29.06.2026\n\nOn 29.06.2026 at about 14:30 hrs, the complainant Suresh Mehta, r/o House No. 862, Powai, Mumbai - 400076, reported that their vehicle MH 03 ZW 2665 (Tata Punch) was damaged near Powai: rear-ended at a traffic signal. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.029454+00
193	76	CLAIM_FORM	CLM-2026-00076_1_claim_form.txt	daef93f5e04c3a3e06f4c509489be828a335db2f7029e5882c0ad3ead5292708	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2026/000080\nProduct             : Private Car Package Policy\nName of Insured     : Aarav Singh\nContact Number      : +91 55149 80485\nAddress             : House No. 404, Kothrud, Pune - 411038\nDate of Loss        : 2026-07-02\nPlace of Loss       : Kothrud, Pune\nVehicle Reg. No.    : MH 12 ZY 1183\nNature of Loss      : Windshield and bonnet damaged by a falling branch\nAmount Claimed      : INR 31,541.40\nDate of Intimation  : 2026-07-05\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.030858+00
194	76	INVOICE	CLM-2026-00076_2_invoice.txt	4f34a80539ed58ee004690e288149c471a7db03f7a4c822fef20d269d10a85e5	JOB CARD CUM BILL - Copperleaf Auto Repairs, Kothrud, Pune\nBill No. COP/00044 | Dated 05 Jul 2026\nVehicle MH 12 ZY 1183 (Mahindra XUV300), owner Aarav Singh\nAccident date as reported by customer: 02 Jul 2026\n\nWork done:\n - Windshield glass ........ Rs. 11,910/-\n - Bonnet panel ........ Rs. 10,370/-\n - Labour (denting, painting, fitting) ........ Rs. 4,450/-\n\nSub-total Rs. 26,730/-; GST 18% Rs. 4,811.40\nNET PAYABLE: ₹31,541.40\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.03086+00
195	76	POLICE_REPORT	CLM-2026-00076_3_police_report.txt	c1fac51f338e9fa3d440b0dfb519e7a26bf9ac342facd1ae438a748c02ad5da4	ACCIDENT REPORT - TRAFFIC POLICE, PUNE\nReport No: TR/PUN/2026/2678\nDate & time of accident: 02 Jul 2026, 12:20\nVehicle involved: MH 12 ZY 1183 (Mahindra XUV300)\nReported by: Aarav Singh\nLocation: Kothrud, Pune\nRemarks: Windshield and bonnet damaged by a falling branch. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.030861+00
196	77	CLAIM_FORM	CLM-2026-00077_1_claim_form.txt	c0bbad6512e6273e93b88c5f15a8db7581a90e006baffbe3bb471d7771bceeb5	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2025/000082\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ GAURAV VERMA\n  Mobile ................... +91 55717 22539\nSection 3: Loss details\n  Admitted on .............. 04-07-2026\n  Location ................. Powai, Mumbai\n  Description .............. Fracture of right radius - open reduction and internal fixation\n  Estimated loss ........... Rs 128600.00\n\nSigned by the insured on 13-07-2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.032144+00
197	78	CLAIM_FORM	CLM-2026-00078_1_claim_form.txt	ba893ce30abd6463d8077347990686f7b64c0317b57867dc0e9430d7c2911813	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/HLT/2025/000027\n\nDear Sir/Madam,\n\nI, Varun Bose, residing at House No. 673, Gomti Nagar, Lucknow - 226010, wish to intimate a claim under the above policy. I was admitted to hospital on 17 July 2026 for gallstones - laparoscopic cholecystectomy.\nI request reimbursement of INR 1,12,120.00 as per the attached documents.\n\nYours faithfully,\nVarun Bose\nDate: 25 Jul 2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.033474+00
198	78	MEDICAL_BILL	CLM-2026-00078_2_medical_bill.txt	59bfb9800ffb701d9b6285ddbc670b00038c0e4d0251fb8552163c0e452d31ca	BRIGHTWELL HOSPITAL\nGomti Nagar, Lucknow\n\nFINAL HOSPITAL BILL\nBill No: BRB-00001     UHID: 930833\nPatient Name: VARUN BOSE\nDate of Admission: 17 Jul 2026\nDate of Discharge: 20 Jul 2026\nDiagnosis: Gallstones - laparoscopic cholecystectomy\n------------------------------------------------------------\nRoom charges (3 days @ 6000)                       18,000.00\nProcedure / surgeon fees                           63,700.00\nOperation theatre charges                          12,400.00\nMedicines and consumables                          11,940.00\nLaboratory and radiology                            6,080.00\n------------------------------------------------------------\nNET AMOUNT                                    INR 1,12,120.00\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.033476+00
199	79	CLAIM_FORM	CLM-2026-00079_1_claim_form.txt	ae8dda186fc7fca0d4d7cafbba33f7d3c62619de5ff7a7426c473a46487c6069	CLAIM FORM - HEALTH\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/HLT/2026/000039\n  Product .................. Individual Health Policy\nSection 2: Insured person\n  Full name ................ LAKSHMI NAIR\n  Mobile ................... +91 55325 39556\nSection 3: Loss details\n  Admitted on .............. 22.07.2026\n  Location ................. Lajpat Nagar, New Delhi\n  Description .............. Cataract (left eye) - phacoemulsification with IOL\n  Estimated loss ........... ₹74,720.00\n\nSigned by the insured on 30.07.2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.034822+00
200	79	MEDICAL_BILL	CLM-2026-00079_2_medical_bill.txt	b67b4690c5ea04a4271552c4d5fae74d39f0e4b73f57d9f4f3c88f1c92741e31	Willowmere Hospital\nDISCHARGE SUMMARY AND BILLING NOTE\n\nL. Nair was admitted on 22 July 2026 with cataract (left eye) and was managed with phacoemulsification with IOL. The patient was discharged in stable condition on 23 July 2026.\n\nFinal bill no. WIB-00013 amounting to Rs 74720.00 has been settled in full.\nBreak-up: Room charges (1 day @ 4500) Rs. 4,500/-; Procedure / surgeon fees Rs. 42,500/-; Operation theatre charges Rs. 15,500/-; Medicines and consumables Rs. 4,560/-; Laboratory and radiology Rs. 7,660/-.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.034824+00
201	80	CLAIM_FORM	CLM-2026-00080_1_claim_form.txt	34c6212995d60756f74b0cef92272dfe153ae5ec9a142e9a983ab28391ef4b3c	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000081\n\nDear Sir/Madam,\n\nI, Sanjay Chauhan, residing at House No. 672, Sector 15, Faridabad - 121007, wish to intimate a claim under the above policy. On 09 August 2026, my vehicle HR 51 ZX 9838 (Tata Punch) was damaged: windshield and bonnet damaged by a falling branch.\nI request reimbursement of Rs. 53,670/- as per the attached documents.\n\nYours faithfully,\nSanjay Chauhan\nDate: 28/09/2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.036204+00
202	80	INVOICE	CLM-2026-00080_2_invoice.txt	d8d3fd3fa030564c7286faf9dc38199041408a8574bda648fb1a739488e3eb6f	Northgate Auto Repairs | Payment Receipt\nReceipt No: NOR/00045    Date: 12.08.2026\nReceived from S. Chauhan towards accident repairs of vehicle HR 51 ZX 9838.\nTotal received: ₹41,288.20 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.036207+00
203	81	CLAIM_FORM	CLM-2026-00081_1_claim_form.txt	fec687330e63cc840dbf0a71b6d1fceb4f2aaed3fc629b6fbb8aa37d5161613c	CLAIM FORM - MOTOR\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSection 1: Policy details\n  Policy number ............ NW/MTR/2025/000066\n  Product .................. Private Car Package Policy\nSection 2: Insured person\n  Full name ................ ADITYA SAXENA\n  Mobile ................... +91 55487 58404\nSection 3: Loss details\n  Incident on .............. 27 Aug 2026\n  Location ................. Koramangala, Bengaluru\n  Description .............. Hit by an unidentified vehicle while parked\n  Vehicle .................. KA 01 ZX 3969 (Hyundai Creta)\n  Estimated loss ........... ₹19,623.40\n\nSigned by the insured on 29 Aug 2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.037579+00
204	81	INVOICE	CLM-2026-00081_2_invoice.txt	7485d36906b4f124dc6bbb0ab8d532e57ed350fdf935407c28c65a8d615c45fe	Kestrel Car Clinic | Payment Receipt\nReceipt No: KES/00034    Date: 31/08/2026\nReceived from A. Saxena towards accident repairs of vehicle KA 01 ZX 3969.\nTotal received: INR 19,623.40 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.037581+00
205	81	POLICE_REPORT	CLM-2026-00081_3_police_report.txt	601a9c3500dc8a54e036186ed993449cac712e84d382658445eb2a4155d65e70	GENERAL DIARY ENTRY - LOCAL POLICE STATION, BENGALURU\nG.D. No. 321B dated 27.08.2026\n\nOn 27.08.2026 at about 19:05 hrs, the complainant ADITYA SAXENA, r/o House No. 385, Koramangala, Bengaluru - 560034, reported that their vehicle KA 01 ZX 3969 (Hyundai Creta) was damaged near Koramangala: hit by an unidentified vehicle while parked. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.037582+00
206	82	CLAIM_FORM	CLM-2026-00082_1_claim_form.txt	242fd5402d1024beb0e202f1cbe3f8ed40618b65698ed5e4f907481f112483c4	Northwind General Insurance Co. Ltd. (fictional)\nCLAIM INTIMATION FORM\n\nPolicy No.          : NW/MTR/2026/000079\nProduct             : Private Car Package Policy\nName of Insured     : DEEPAK CHOPRA\nContact Number      : +91 55473 28764\nAddress             : House No. 892, Whitefield, Bengaluru - 560066\nDate of Loss        : 05 September 2026\nPlace of Loss       : Whitefield, Bengaluru\nVehicle Reg. No.    : KA 53 ZY 2868\nNature of Loss      : Rear-ended at a traffic signal\nAmount Claimed      : Rs. 59,640/-\nDate of Intimation  : 12 September 2026\n\nDeclaration: I declare that the information given above is true to the best of my knowledge.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.039005+00
207	82	INVOICE	CLM-2026-00082_2_invoice.txt	ad63d7bb00737c43da2b53130115b0504763d9541cd9f9ec7e6530016214fda9	JOB CARD CUM BILL - Silverfern Auto Repairs, Whitefield, Bengaluru\nBill No. SIL/00043 | Dated 09 Sep 2026\nVehicle KA 53 ZY 2868 (Tata Nexon), owner DEEPAK CHOPRA\nAccident date as reported by customer: 05.09.2026\n\nWork done:\n - Tail lamp (RH) ........ Rs. 2,990/-\n - Boot lid panel ........ Rs. 13,660/-\n - Rear bumper assembly ........ Rs. 11,120/-\n - Labour (denting, painting, fitting) ........ Rs. 8,330/-\n\nSub-total Rs. 36,100/-; GST 18% Rs. 6,498/-\nNET PAYABLE: Rs. 42,598/-\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.039007+00
208	82	POLICE_REPORT	CLM-2026-00082_3_police_report.txt	0fe1fff7819501f57909a81872ca621818cfe1bd7a8f37a70eab0f04557a012f	ACCIDENT REPORT - TRAFFIC POLICE, BENGALURU\nReport No: TR/BEN/2026/1435\nDate & time of accident: 05 Sep 2026, 22:15\nVehicle involved: KA 53 ZY 2868 (Tata Nexon)\nReported by: Deepak Chopra\nLocation: Whitefield, Bengaluru\nRemarks: Rear-ended at a traffic signal. Damage limited to vehicle.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.039008+00
209	83	CLAIM_FORM	CLM-2026-00083_1_claim_form.txt	7d26d76351be03a053eeb1a00e3a7c65cac9073a2e33e29e673c851fc6f5452a	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/MTR/2025/000011\n\nDear Sir/Madam,\n\nI, Lakshmi Patel, residing at House No. 531, Dwarka Sector 12, New Delhi - 110078, wish to intimate a claim under the above policy. On 09 September 2026, my vehicle DL 9C ZW 3508 (Tata Nexon) was damaged: side collision while turning.\nI request reimbursement of ₹37,453.20 as per the attached documents.\n\nYours faithfully,\nLakshmi Patel\nDate: 12 September 2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.040433+00
210	83	INVOICE	CLM-2026-00083_2_invoice.txt	eb3ba6c1b944b80945d6cd5ed8bd365ea5f5e1208580f0bbaa1b536ee0349197	Arclight Car Clinic | Payment Receipt\nReceipt No: ARC/00011    Date: 12-09-2026\nReceived from Lakshmi Patel towards accident repairs of vehicle DL 9C ZW 3508.\nTotal received: INR 37,453.20 (inclusive of GST)\nThank you for your business.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.040436+00
211	83	POLICE_REPORT	CLM-2026-00083_3_police_report.txt	a1cbdd4e9c9ac0fa4e3a0e0a5ce790b392a6d561128a470bf990e1d059166eeb	GENERAL DIARY ENTRY - LOCAL POLICE STATION, NEW DELHI\nG.D. No. 809B dated 09.09.2026\n\nOn 09.09.2026 at about 15:40 hrs, the complainant Lakshmi Patel, r/o House No. 531, Dwarka Sector 12, New Delhi - 110078, reported that their vehicle DL 9C ZW 3508 (Tata Nexon) was damaged near Dwarka Sector 12: side collision while turning. No injuries were reported. The entry has been made for record and insurance purposes.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.040436+00
212	84	CLAIM_FORM	CLM-2026-00084_1_claim_form.txt	c1e31d5bfffa6cec60c3b8ff51b6a7d98fb97655402f15a5c7d496756bc801da	To,\nThe Claims Manager,\nNorthwind General Insurance Co. Ltd. (fictional)\n\nSubject: Claim under policy NW/HLT/2026/000053\n\nDear Sir/Madam,\n\nI, Tanvi Rao, residing at House No. 682, Koramangala, Bengaluru - 560034, wish to intimate a claim under the above policy. I was admitted to hospital on 27 September 2026 for dengue fever - supportive care.\nI request reimbursement of Rs. 42,990/- as per the attached documents.\n\nYours faithfully,\nTanvi Rao\nDate: 02/10/2026\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.041288+00
213	84	MEDICAL_BILL	CLM-2026-00084_2_medical_bill.txt	97665d554baf31c2b1d221d2edd807e3eadab4ba7d4f79c506a80022bd1bd5f3	Greenmeadow Medical Centre\nDISCHARGE SUMMARY AND BILLING NOTE\n\nT. Rao was admitted on 27 September 2026 with dengue fever and was managed with supportive care. The patient was discharged in stable condition on 02 October 2026.\n\nFinal bill no. GRB-00019 amounting to ₹42,990.00 has been settled in full.\nBreak-up: Room charges (5 days @ 3500) Rs. 17,500/-; Medicines and consumables Rs. 16,080/-; Laboratory and radiology Rs. 9,410/-.\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-24 19:21:43.04129+00
214	85	INVOICE	CLM-2025-00003_2_invoice.txt	8ce9502eac740552d8a40611633259a08f19162211688a71c66d78021548241a	ARCLIGHT CAR CLINIC\nDwarka Sector 12, New Delhi - 110078     GSTIN: 07AABKT1703K1Z1\n\nTAX INVOICE\nInvoice No: ARC/00031          Date: 10/05/2025\nCustomer: D. Singh     Vehicle: DL 9C ZV 9480     Model: Tata Punch\nInsurance Policy: NW/MTR/2025/000058\n----------------------------------------------------------------\nSr  Description                              Qty          Amount\n1   Tail lamp (RH)                             1        6,180.00\n2   Quarter panel (RH)                         1       15,830.00\n3   Rear door panel (RH)                       1       24,110.00\n4   Chassis alignment and structural repair    1       54,920.00\n5   Labour charges                             1       10,380.00\n----------------------------------------------------------------\n                                       Sub-total     1,11,420.00\n                                       GST @ 18%       20,055.60\n                                     GRAND TOTAL Rs. 1,31,475.60\n\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD\n	\N	2026-11-25 02:37:10.852109+00
215	86	CLAIM_FORM	Day_31_Completed_Workbook_Employee_Onboarding_Assistant.pdf	e38b775d1b28bbf8b6e4f507623698ab41432d9f2524672b6afdf9e13e242619	EY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 1\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE PROJECT\nDAY 31\nProject Setup & Architecture\nCompleted Hands-on Workbook\nItem\nDetail\nProject\nAI Employee Onboarding Assistant (Capstone idea 5)\nParticipant\nEliksha (individual submission)\nProgramme\nEY Fresher Engineers | Week 7: Capstone Project - A Full-Stack Generative AI Application\nProject type\nDocument-grounded chatbot (RAG) with an onboarding checklist module\nStack\nStreamlit, FastAPI, OpenAI API, FAISS, SQLite, GitHub, Docker, Azure, GitHub Actions, Pytest\nData\nSynthetic handbook and FAQs for a fictional company, NovaTech Solutions (no real data)\nContents\n  1. Learning outcomes and solo workshop plan\n 2. Exercise 1 - Business problem\n 3. Exercise 2 - Project type and MVP\n 4. Exercise 3 - Architecture and data flow\n 5. Exercise 4 - Technology stack\n 6. Exercise 5 - Roles and responsibilities (solo)\n 7. Exercise 6 - GitHub repository and starter structure\n 8. Exercise 7 - Azure readiness and documentation pack\n 9. Integrated Day 31 blueprint\n 10. Five-minute presentation script and self-review\n 11. Exit quiz with answers\n 12. Submission checklist and Day 32 transition\n Appendix A-C - Contents of the three project documents\nNote on working solo: the workbook is written for teams of five. As the sole developer I hold every role in turn,\nusing time-boxed "hats" (Architect, Backend, AI/LLM, Frontend, DevOps/QA). Where the workbook mentions team\nactivities, the solo equivalent is stated explicitly.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 2\n1. Learning outcomes and solo workshop plan\nBy the end of Day 31 I can explain what I am building, whom it serves, how the components communicate and how\nthe work is organized. Day 31 is a planning and architecture day; backend implementation starts on Day 32.\nTime\nActivity\nEvidence produced (my output)\n9:30-10:00\nCapstone orientation\nUnderstood four-day journey (Day 31 design, 32 backend + AI, 33 UI +\nmiddleware, 34 deploy + test)\n10:00-11:00\nExercise 1: Define the problem\nProblem statement and project charter (Section 2, Appendix A)\n11:15-12:15\nExercise 2: Select project type\nProject type and MVP feature list (Section 3)\n12:15-1:15\nExercise 3: Draw architecture\nArchitecture diagram and data flow (Section 4)\n2:00-2:45\nExercise 4: Select technology stack\nStack decision sheet (Section 5)\n2:45-3:30\nExercise 5: Assign roles\nSolo responsibility matrix (Section 6)\n3:45-4:30\nExercise 6: Create GitHub\nrepository\nRepository and starter folders (Section 7)\n4:30-5:00\nExercise 7: Azure and\ndocumentation\nReadiness checklist and documents (Section 8, Appendices)\n5:00-5:30\nReview and presentation\nProject blueprint and 5-minute script (Sections 9-10)\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 3\n2. Exercise 1 - Define a business problem\nObjective: convert a broad idea into a specific business problem that a small Generative AI application can\naddress.\nSteps followed\n  Business area chosen: HR, with IT support as a closely related source of new-joiner questions.\n Repeated pain point: new joiners ask HR/IT the same routine questions (leave, payroll dates, benefits, laptop\nand VPN setup, policies).\n Current difficulty (without technology): answers are spread across a long handbook, FAQ sheets and\nemails; new joiners wait for replies and HR repeats the same answers.\n How AI helps: an assistant retrieves the relevant handbook passages and produces a short, sourced answer in\nplain language.\n First version limits: answers questions and shows a checklist; it does not approve, change or decide anything.\nCompleted participant worksheet\nField\nResponse\nProject title\nAI Employee Onboarding Assistant\nBusiness area\nHuman Resources (with IT support queries)\nTarget users\nPrimary: new joiners in their first 90 days. Secondary: HR and IT support staff who own the\nhandbook content and receive escalations.\nCurrent problem\nNew joiners repeatedly ask HR and IT about company processes. They must search long\nhandbooks or wait for a reply from busy teams.\nWhy it matters\nRepeated queries consume HR/IT time, delay a new joiner's productivity and can lead to\ninconsistent answers. Users may not know which document holds the current approved\ninformation.\nProposed AI solution\nA question-answering assistant that retrieves relevant passages from the approved employee\nhandbook and FAQs and uses an LLM to write a concise answer. It also shows an onboarding\nchecklist and offers escalation to HR/IT.\nExpected user outcome\nA natural-language answer within seconds, with a reference to the source document and section; a\nclear "I could not find this" message with an escalation option when the documents do not contain\nthe answer.\nOut of scope for first\nversion\nApproving leave or expenses, changing employee records, login/SSO, real HRMS integration, legal\nor medical interpretation, use of real employee data.\nModel problem statement\nNew employees find it difficult to quickly locate accurate onboarding information about leave, payroll, benefits and\nIT setup across multiple documents, and they depend on busy HR and IT teams for routine answers. We will\ndevelop an AI-powered onboarding assistant that lets new joiners ask questions in natural language and receive\nconcise answers grounded in the approved employee handbook, with source references, a safe fallback when\ninformation is missing, and an escalation path to a human.\nQuick validation\nQuestion\nAnswer\nCan I identify the user?\nYes - new joiners; HR/IT as secondary users.\nIs the problem specific and realistic?\nYes - repeated, routine onboarding questions are common in every organization.\nCan I obtain safe sample data?\nYes - I will create a synthetic handbook, FAQs and checklist for a fictional\ncompany (NovaTech Solutions).\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 4\nQuestion\nAnswer\nCan a useful first version be built in the\ncapstone period?\nYes - a RAG chatbot plus a simple checklist is achievable in four days with a\nnarrow MVP.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 5\n3. Exercise 2 - Choose the project type and define the MVP\nObjective: select the most suitable application pattern and limit the first version to three to five essential features.\nOption\nFits my project?\nReason\nChatbot / Q&A\nYes - selected\nMain user task is asking questions in natural language about company\nprocesses.\nSummarizer\nNo\nUsers need specific answers, not shortened documents.\nRecommender\nNo\nNo preference-based item suggestions are required.\nInput, processing and output\nStage\nDescription\nInput\nNew joiner's natural-language question (e.g. "How many casual leaves do I get?"); checklist tick actions;\nthumbs up/down feedback.\nProcessing\n1) Validate the question. 2) Embed it. 3) Retrieve the top-4 handbook chunks from FAISS. 4) If the best\nsimilarity score is below the threshold, return the safe fallback. 5) Otherwise send the question and\nchunks to the LLM with an instruction to answer only from the context. 6) Attach source references. 7)\nSave the exchange.\nOutput\nConcise answer with source file and section, or "not found" message with an escalate-to-HR/IT option;\nchecklist with progress.\nKnowledge source\nSynthetic employee handbook (PDF) and FAQs (Markdown) for NovaTech Solutions.\nCompleted MVP decision table\nDecision\nEmployee Onboarding Assistant\nProject type\nChatbot / document-grounded Q&A assistant (RAG)\nMVP feature 1\nQuestion input and answer display in a chat interface (Streamlit)\nMVP feature 2\nRetrieve relevant handbook passages using embeddings and FAISS\nMVP feature 3\nGenerate a concise, grounded answer with an LLM\nMVP feature 4\nShow source document/section, plus a safe fallback and escalate-to-HR/IT option when\ndocuments do not support an answer\nMVP feature 5\nOnboarding checklist (Day 1 / Week 1 / Month 1) with tick boxes and progress\nStretch (only if time)\nThumbs up/down feedback and stored conversation history view\nPostponed (out of scope\nlist)\nEmployee login/SSO; real HRMS or email integration; admin document-upload page;\nmultilingual support; analytics dashboard of unanswered questions; automated approvals of any\nkind\nWhy this scope: MVP means Minimum Viable Product - the smallest useful version that shows the core value.\nFive core features keep integration and testing effort realistic for one developer, and the stretch items are only\nadded after the core flow is tested.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 6\n4. Exercise 3 - Draft the application architecture\nObjective: draw the main components and show how information moves through the application.\nArchitecture diagram - AI Employee Onboarding Assistant\nNEW EMPLOYEE\n (new joiner)\nSTREAMLIT FRONTEND\n Chat page | Checklist page\nFASTAPI BACKEND\nMiddleware: validation, logging, errors\nRoutes: /chat /checklist /feedback /escalate\nRETRIEVAL LAYER (RAG service)\n embed question, top-k search,\n similarity threshold\nLLM API (OpenAI)\ngrounded answer from context only\nRESPONSE TO USER\nanswer + source OR safe fallback\nasks a question\nPOST /chat {question}\nvalidated question\nquestion + top-k context\ngrounded answer\nSQLITE DATABASE\n chat history, feedback,\nchecklist state, escalations\nFAISS VECTOR INDEX\n chunk vectors + metadata\n (file, page, section)\nINGESTION (offline, one-time)\n extract text > chunk > embed\nHR HANDBOOK + FAQs (synthetic)\n PDF / Markdown source documents\nsave / read records\nsimilarity search\nstores vectors\nreads\nDeployment (Day 34): Docker > Azure,\nCI/CD with GitHub Actions.\nNo API keys in code: loaded from\n.env locally / app settings in Azure.\nLeft column: online request flow (arrows labelled with the data passed). Right column: knowledge sources, offline\ningestion, vector index and database.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 7\nComponent responsibilities\nComponent\nResponsibility\nSimple explanation\nStreamlit frontend\nCollect input, display answers, sources and checklist\nThe screen the new joiner uses.\nFastAPI backend\nReceive requests, validate input, coordinate services,\nlog events, return clean errors\nThe controller that connects every part.\nMiddleware\nInput validation, request logging, exception handling,\nconfiguration\nSafety and visibility layer around every\nrequest.\nIngestion pipeline\nExtract text from handbook/FAQs, split into chunks,\nembed, store in FAISS\nPrepares the knowledge before questions\narrive.\nEmbeddings\nConvert text into numerical vectors\nLets the system compare meaning, not just\nkeywords.\nFAISS index\nFast similarity search over chunk vectors\nFinds the passages closest to the question.\nLLM API (OpenAI)\nWrite a natural-language answer from the question\nand supplied context only\nTurns retrieved passages into a readable\nanswer.\nSQLite\nStore chat history, feedback, checklist state and\nescalations\nSmall local database for app records.\nHandbook/FAQ\ndocuments\nThe only knowledge the assistant may use\nThe approved source of truth.\nWorked request flow\n  A new joiner enters: "How many casual leaves can I take in my first year?"\n Streamlit sends the question to the FastAPI POST /chat endpoint.\n Middleware validates the message (not empty, within length limit) and logs the request ID.\n The retrieval component embeds the question and searches the FAISS index for the top-4 chunks.\n If the best similarity score is below the threshold, the backend returns the safe fallback with an escalation option\n(steps below are skipped).\n Otherwise the chunks and question are sent to the LLM with the instruction: answer only from the supplied\ncontext and cite the source.\n The backend saves the exchange to SQLite and returns {answer, sources, found} to Streamlit.\n The user sees the answer with the handbook section, or a safe message instead of an invented policy.\nChecklist module flow\nStreamlit calls GET /checklist to load tasks grouped by Day 1, Week 1 and Month 1, and PATCH\n/checklist/{id} when a box is ticked. State is stored in SQLite and the progress bar is calculated from\ncompleted tasks. This path does not use the LLM or FAISS.\nArchitecture review checklist (self-review)\nCheck\nStatus / evidence\nEvery component has a clear responsibility\nYes - component table above.\nInput and output are shown\nYes - user question in; answer + source or fallback out.\nRequest and response paths are understandable\nYes - labelled arrows and the numbered request flow.\nData sources are identified\nYes - synthetic handbook, FAQs and checklist data.\nNo unnecessary services\nYes - FAISS and SQLite are local; no extra managed services.\nNo hard-coded secrets in the design\nYes - keys loaded from .env locally and app settings/secrets in Azure.\nA vector database is included because this application answers from a document collection. The checklist feature\ndoes not need one.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 8\n5. Exercise 4 - Select and justify the technology stack\nObjective: select technologies that fit the project, my skills, access and available time.\nProcess followed: (1) mapped each architecture component to a technology; (2) checked required accounts and\naccess; (3) checked compatibility between frontend, backend and AI service; (4) chose the simplest option that\nmeets each requirement; (5) recorded one reason and one dependency or risk per choice.\nCompleted technology decision sheet\nLayer\nSelected\ntechnology\nReason\nAccess / dependency or risk\nFallback\nFrontend\nStreamlit\nQuick Python UI; chat\ncomponents available\nNone; Python only. Risk: limited\nlayout control\nPlain HTML form served\nby FastAPI\nBackend/API\nFastAPI\nTyped endpoints,\nautomatic /docs for\ntesting\nImplementation on Day 32\nFlask\nLLM\nOpenAI API\nRequired by training;\nstrong grounded Q&A\nNeeds approved API key and\nusage monitoring; key kept in\n.env\nAnother approved LLM\nendpoint (e.g. Azure\nOpenAI)\nEmbeddings\nOpenAI\nembedding model\n(text-embedding-\n3-small)\nSame provider as LLM,\nlow cost\nSame key; cost per call\nLocal\nsentence-transformers\nmodel\nVector store\nFAISS (local)\nSimple, no account\nneeded, enough for a\nsmall handbook\nIndex must be persisted to disk\nand rebuilt in Docker\nPinecone if a managed\nstore is needed and\naccess exists\nApp database\nSQLite\nZero setup for history,\nfeedback, checklist\nSingle-user only; file lives inside\nthe container\nJSON files\nVersion control\nGitHub\nShared repo, PRs and\nActions in one place\nAccount access\n-\nContainerization\nDocker\nSame environment locally\nand in Azure\nUsed on Day 34; needs Docker\ninstalled\nRun with venv locally\nand document\nCloud\nAzure (Container\nApps or App\nService)\nTraining requirement\nSubscription, permissions,\nregion approval\nDocumented blocker\nplus local Docker\nreproduction\nCI/CD\nGitHub Actions\nNative to GitHub; free tier\nSecrets stored in GitHub\nSecrets\nManual build and deploy\ndocumented in runbook\nTesting\nPytest (+ Locust\nfor load)\nRepeatable unit,\nintegration and load tests\nLLM calls mocked in unit tests\nto avoid cost\nManual test table\nConfig/secrets\npython-dotenv /\npydantic-settings\nKeeps keys out of code\nNever commit .env\nAzure app settings or\nKey Vault\nA technology stack is a set of connected choices, not a shopping list. I chose FAISS over Pinecone and SQLite\nover a hosted database because they meet the requirement with the fewest accounts, lowest cost and least setup\nrisk.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 9\n6. Exercise 5 - Roles and responsibilities (solo)\nObjective: make ownership clear while ensuring I understand the complete solution end to end.\nBecause I am working individually, I am the owner of every role. To keep the discipline of a team, each "hat" has its\nown time-box, deliverable and handover point.\nHat (role)\nOwner\nDay 31 responsibility\nLater contribution\nEvidence / deliverable\nArchitecture &\nIntegration\nEliksha\nBlueprint, architecture\ndiagram, repo structure;\nintegration owner\nDay 33 integration of UI and\nAPI; final integration checks\nArchitecture diagram;\nintegration plan\nBackend Developer\nEliksha\nList API requirements and\nrequest/response fields\nBuild FastAPI routes and\nschemas (Day 32)\nAPI design (endpoint table\nbelow)\nAI/LLM Developer\nEliksha\nDefine prompt, context and\nretrieval flow\nImplement embeddings,\nFAISS, LLM calls (Day 32)\nAI flow and retrieval plan\nFrontend Developer\nEliksha\nSketch user journey and\nscreens\nBuild Streamlit interface (Day\n33)\nScreen sketch and UI flow\nDevOps & QA\nEliksha\nCheck Azure access; prepare\ntest and deployment plan\nDocker, Azure, CI/CD, tests\n(Day 34)\nDeployment and test plan\nPlanned API contract (Backend hat)\nEndpoint\nRequest\nResponse\nGET /health\n-\n{status: ok}\nPOST /chat\n{question}\n{answer, sources[], found}\nGET /checklist\n-\n[{id, phase, task, done}]\nPATCH /checklist/{id}\n{done}\nupdated task\nPOST /feedback\n{message_id, rating, comment?}\n{status}\nPOST /escalate\n{question, contact_pref?}\n{ticket_id, status}\nScreen sketch and user flow (Frontend hat)\nScreen\nElements\nFlow\nChat page\nMessage box, conversation history, source expander under each\nanswer, thumbs up/down, Escalate to HR/IT button, loading\nspinner, friendly error banner\nOpen app > ask question > read\nsourced answer > give feedback or\nescalate\nChecklist page\nTasks grouped Day 1 / Week 1 / Month 1, tick boxes, progress\nbar\nOpen tab > tick completed tasks >\nsee progress update\nTeam agreement (solo version)\nQuestion\nMy agreement\nHow often will I meet?\nA 10-minute start-of-day plan and end-of-day review each day, written on the\nproject board.\nWhere are tasks and decisions recorded?\nTasks on the GitHub Projects board; decisions in the decision log in\ndocs/project_plan.md.\nWho reviews code before merge?\nI self-review each pull request using a short checklist (tests pass, no secrets,\nREADME updated). I will ask the trainer or a batchmate to review the architecture\nand the final PR where possible.\nHow are blockers escalated?\nLogged in the blocker table (Section 8); access issues go to the trainer or lab\nadministrator the same day.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 10\nQuestion\nMy agreement\nHow are conflicting design choices\nresolved?\nTime-box the decision to 30 minutes, pick the simplest option that meets the\nrequirement, record the reason in the decision log.\nTesting and final demo participation\nI perform all testing and the live demonstration myself.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 11\n7. Exercise 6 - Create the GitHub repository and starter structure\nObjective: create a shared location for project code and documentation.\nPart A - Repository details\nSetting\nValue\nRepository name\nemployee-onboarding-assistant\nDescription\nRAG-based AI assistant that answers new-joiner questions from an employee handbook with\nsources, a checklist and HR/IT escalation.\nVisibility\nPrivate (switch to public only if the programme instructs)\nInitialize\nWith a README file; add a Python .gitignore\nBranches\nmain (stable) and dev (working); feature branches merged via pull requests\nPart B - Starter folder structure\n employee-onboarding-assistant/\n|-- frontend/\n|   |-- app.py\n|-- backend/\n|   |-- main.py\n|   |-- routes/\n|   |-- services/\n|   |-- middleware/\n|   |-- schemas/\n|-- data/\n|   |-- raw/            (synthetic handbook, FAQs, checklist)\n|-- docs/\n|   |-- problem_statement.md\n|   |-- architecture.md\n|   |-- project_plan.md\n|-- tests/\n|   |-- unit/ integration/ load/\n|-- .github/workflows/\n|-- requirements.txt\n|-- README.md\n|-- .gitignore\n|-- .env.example\nFiles may be empty placeholders on Day 31; extra folders (middleware, schemas, .github/workflows) are added\nnow because they are needed on Days 32-34.\nPart C - Clone and create folders (Git Bash / macOS / Linux)\n git clone https://github.com/<USERNAME>/employee-onboarding-assistant.git\ncd employee-onboarding-assistant\ngit checkout -b dev\nmkdir -p frontend backend/routes backend/services backend/middleware backend/schemas\nmkdir -p data/raw docs tests/unit tests/integration tests/load .github/workflows\ntouch frontend/app.py backend/main.py requirements.txt .env.example\ntouch docs/problem_statement.md docs/architecture.md docs/project_plan.md\ngit add .\ngit commit -m "Create initial capstone project structure"\ngit push -u origin dev\nPowerShell equivalent: mkdir frontend, backend, data, docs, tests and New-Item\nfrontend/app.py -ItemType File for each placeholder file, followed by the same git add / commit / push\ncommands.\nPart D - Starter README.md\n # Employee Onboarding Assistant\n## Problem\nNew joiners struggle to find approved onboarding information (leave, payroll,\nbenefits, IT setup) and depend on HR/IT for routine answers.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 12\n## Proposed solution\nA document-grounded AI assistant that answers onboarding questions from an\napproved handbook, shows sources, offers an onboarding checklist and escalates\nto HR/IT when it cannot answer.\n## Planned stack\n- Frontend: Streamlit\n- Backend: FastAPI\n- LLM: Approved OpenAI API access\n- Retrieval: Embeddings + FAISS (subject to validation)\n- Storage: SQLite | Deployment: Docker + Azure | CI/CD: GitHub Actions\n## Team\nEliksha - sole developer (architecture, backend, AI, frontend, DevOps/QA)\n## Project status\nDay 31: Project setup and architecture.\nPart E - Protect secrets\n # .env.example  (placeholders only - safe to commit)\nOPENAI_API_KEY=replace_with_local_secret\nMODEL_NAME=replace_with_approved_model_name\nEMBED_MODEL=replace_with_approved_embedding_model\nSIMILARITY_THRESHOLD=0.30\nTOP_K=4\n# .gitignore\n.env\n__pycache__/\n.venv/\n*.pyc\n.DS_Store\n*.db\ndata/index/\n.pytest_cache/\nSecurity rule: the real .env stays on my machine and is excluded by .gitignore. No API keys, passwords, tokens,\npersonal data or confidential company documents are ever committed.\nVerification checklist\nCheck\nHow I will verify\nRepository opens in the browser\nOpen the GitHub URL while signed in\nREADME explains the project\nRead the rendered README on the repo home page\nFolders and placeholder files present\nBrowse the file tree; run git ls-files\nAccess for reviewers\nAdd trainer as collaborator if required\nNo real secrets or restricted data\ngit status must not list .env; search the repo for "sk-"\nAt least one initial commit visible\nCheck the commit history on GitHub\nCommon errors and fixes\nIssue\nLikely reason\nFix\nRepository not found\nWrong URL or no access\nCheck the URL and sign-in; request access\nAuthentication failed\nCredential or sign-in issue\nUse the approved GitHub authentication (browser sign-in\nor token)\nPush rejected\nRemote has commits not present\nlocally\ngit pull, resolve differences, push again\nSecret committed\nSensitive value added to a tracked\nfile\nRevoke and rotate the key immediately; follow approved\nrepository cleanup\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 13\n8. Exercise 7 - Azure readiness and project documentation\nObjective: prepare for cloud deployment without prematurely creating resources or incurring cost.\nDay 31 is a readiness and planning step. Docker packaging, Azure deployment and CI/CD are scheduled for Day\n34. I will create Azure resources only if the lab instructions authorize it, and I will not attempt workarounds if\npermissions are missing.\nCompleted Azure readiness sheet\nCheck\nPlan / status\nSubscription\nUse the approved EY training subscription/environment - to be confirmed with the trainer.\nPermissions\nConfirm that I can create a resource group, container registry and a Container App/App\nService, and deploy to them.\nRegion\nUse the region approved for the training environment (to be confirmed; no region assumed).\nResources (after architecture\nreview)\nLikely: resource group; Azure Container Registry for the image; Azure Container Apps or App\nService to host the backend and frontend containers; optional Application Insights/log stream\nfor logs. Names to be recorded once approved, e.g. rg-onboarding-assistant.\nSecrets\nOpenAI key stored as an app setting or approved secret store (e.g. Key Vault if permitted);\nGitHub Secrets for CI/CD; never hard-coded.\nCost control\nCreate only approved resources, use the lowest tier, stop or delete temporary resources\naccording to lab instructions.\nBlockers\nNone recorded yet; see blocker log.\nBlocker log\nDate\nBlocker\nWho can resolve\nStatus\nDay 31\nAzure subscription, role and region not yet confirmed\nTrainer / lab administrator\nOpen - ask today\nDay 31\nOpenAI API key availability not yet confirmed\nTrainer / program admin\nOpen - ask today\nDay 31\nDocker Desktop installed and working locally\nSelf\nVerify with docker\n--version\nFallback plan if Azure access is limited: document the exact blocker, run the app locally with docker compose, and\nsubmit deployment notes and screenshots as reproducible evidence (accepted in the submission checklist).\nDocumentation pack\nFile\nMinimum content\nWhere completed\ndocs/problem_statement.md\nUser, business problem, proposed solution, scope and\nsuccess criteria\nAppendix A\ndocs/architecture.md\nArchitecture diagram, component roles and\nrequest/response flow\nAppendix B (diagram in Section\n4)\ndocs/project_plan.md\nMilestones, roles, risks and dependencies\nAppendix C\nREADME.md\nProject overview, planned stack, team and setup notes\nSection 7, Part D\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 14\n9. Integrated Day 31 blueprint\nBlueprint item\nCompleted answer\nProject\nAI Employee Onboarding Assistant\nProblem\nNew joiners struggle to find approved onboarding information and depend on HR/IT for routine\nanswers.\nUsers\nNew joiners (primary); HR/IT teams (secondary)\nProject type\nDocument-grounded chatbot (RAG) with checklist module\nMVP features\nAsk question; retrieve relevant handbook passages; generate grounded answer; show source with\nsafe fallback and escalation; onboarding checklist\nInput\nNatural-language question; checklist ticks; feedback\nKnowledge source\nSynthetic handbook, FAQs and checklist for NovaTech Solutions\nOutput\nConcise answer grounded in retrieved text with source, or fallback with escalation option\nFrontend / Backend\nStreamlit / FastAPI\nLLM\nApproved OpenAI API access\nRetrieval\nEmbeddings and FAISS, subject to validation\nStorage\nSQLite\nVersion control\nGitHub (main + dev, pull requests)\nCloud plan\nAzure environment, subject to access approval; Docker and CI/CD on Day 34\nRoles\nSingle developer holding architecture/integration, backend, AI/LLM, frontend and DevOps/QA hats\nDay 32 dependencies\nFastAPI environment, OpenAI key and model names, synthetic handbook/FAQs, chunking and\nretrieval approach (chunk ~500 tokens, overlap 50, top-k 4, threshold to be tuned)\nRisks\nAPI access delay; inaccurate or hallucinated answers; missing policy passages; Azure permissions;\ntime overrun for a solo build\nMitigations\nConfirm API/Azure access on Day 31; strict grounding prompt and similarity threshold; safe\nfallback; 15-question test set; narrow MVP with a cut list; documented local Docker fallback\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 15\n10. Five-minute presentation script and self-review\n#\nTime\nSection\nWhat I will say / show\n1\n0:45\nBusiness problem and\nusers\nNew joiners ask HR/IT the same questions about leave, payroll and IT setup.\nAnswers are scattered across long documents and replies take time. Users: new\njoiners; HR/IT as secondary users.\n2\n0:45\nSolution and project type\nA RAG chatbot that answers only from the approved handbook, cites its source,\nsays "I don't know" when it must, and offers escalation. Plus a Day 1 / Week 1 /\nMonth 1 checklist. Five-feature MVP.\n3\n1:15\nArchitecture and request\nflow\nWalk the diagram: Streamlit > FastAPI with middleware > retrieval (embeddings +\nFAISS) > OpenAI LLM > answer with source or fallback. SQLite stores history,\nfeedback and checklist state. Use the example question about casual leave.\n4\n0:45\nTechnology stack\njustification\nSimplest option that meets each need: FAISS and SQLite are local with no\naccounts; OpenAI for language; Docker, Azure and GitHub Actions on Day 34.\n5\n0:30\nRoles and repository\nSolo project: five time-boxed hats. Repo structure, README, .env.example and\n.gitignore are committed; no secrets in the repo.\n6\n1:00\nTechnical risk and plan\nMain risk: the LLM inventing policy. Mitigation: grounding prompt, similarity\nthreshold, source display, safe fallback and a 15-question test set (10 in-scope, 3\nout-of-scope, 2 tricky).\nSelf-review against the Day 31 trainer rubric\nAssessment area\nMarks\nHow my work addresses it\nProblem understanding and scope\n20\nClear user, problem and value; five-feature MVP with explicit\nout-of-scope list (Sections 2-3)\nProject type and features\n10\nChatbot (RAG) justified against summarizer and recommender (Section\n3)\nArchitecture and data flow\n25\nLabelled diagram, component table, request flow and ingestion flow\n(Section 4)\nTechnology stack justification\n15\nDecision sheet with reason, dependency and fallback per layer (Section\n5)\nTeam roles and collaboration plan\n10\nSolo hat matrix, integration owner, decision log and review routine\n(Section 6)\nGitHub and documentation setup\n15\nRepo, structure, README, .gitignore, .env.example, three docs\n(Sections 7-8, Appendices)\nAzure readiness and risk awareness\n5\nReadiness sheet, blocker log and fallback (Section 8)\nTOTAL\n100\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 16\n11. Day 31 exit quiz - with answers\n#\nQuestion\nAnswer\n1\nWhat is the main purpose of a problem statement?\nTo describe the user's business problem and desired outcome.\n2\nWhat does MVP stand for?\nMinimum Viable Product - the smallest useful first version.\n3\nWhich component provides the user interface in this\nsuggested stack?\nStreamlit.\n4\nWhat is FastAPI used for?\nBuilding backend APIs and coordinating application logic.\n5\nWhen is a vector database useful?\nWhen the application needs similarity-based retrieval from\nembedded text or other data.\n6\nWhat should an architecture diagram show?\nComponents, their responsibilities and the flow of information.\n7\nWhy use GitHub?\nTo store, version and collaborate on project code.\n8\nShould an actual API key be committed to GitHub?\nNo. Keep secrets out of source control and use approved\nsecret handling.\n9\nDoes every GenAI project require a vector database?\nNo. It depends on the use case and retrieval requirements.\n10\nWhat should a team do if it lacks Azure permissions?\nRecord the blocker and request authorized access; do not\nbypass controls.\n12. Submission checklist and Day 32 transition\nDone\nItem\nEvidence / location\n[ ]\nFinal problem statement approved by trainer\ndocs/problem_statement.md (Appendix A)\n[ ]\nProject type and MVP features finalized\nSection 3\n[ ]\nArchitecture diagram reviewed and saved in docs/architecture.md\nSection 4, Appendix B (export diagram as PNG)\n[ ]\nTechnology stack and dependencies documented\nSection 5\n[ ]\nRoles and integration owner confirmed\nSection 6\n[ ]\nGitHub repository created and accessible\nRepo URL screenshot\n[ ]\nREADME, .gitignore, .env.example and starter folders committed\nFirst commit on dev\n[ ]\nNo actual secrets or restricted data in the repository\ngit status and search check\n[ ]\nAzure subscription, permissions and constraints checked or\nblockers recorded\nSection 8 blocker log\n[ ]\nSample data identified and approved for use\nSynthetic NovaTech handbook, FAQs, checklist\nin data/raw/\nTick each box once the evidence actually exists in the repository.\nTransition to Day 32\n  Bring the approved blueprint, GitHub repository, synthetic handbook/FAQs and confirmed API and Azure\naccess.\n Day 32 builds the FastAPI backend, integrates the OpenAI API, creates embeddings and the FAISS index,\nimplements retrieval with the safe fallback, then tests every endpoint with the 15-question set.\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 17\nAppendix A - docs/problem_statement.md\n # Problem Statement: AI Employee Onboarding Assistant\n## Users\n- Primary: new joiners in their first 90 days\n- Secondary: HR and IT support teams (content owners, escalation receivers)\n## Business problem\nNew joiners repeatedly ask HR and IT about leave, payroll, benefits, IT setup\nand company policies. Information is spread across a long handbook and FAQ\nsheets, so people search manually or wait for replies. This costs support time,\ndelays productivity and can produce inconsistent answers.\n## Proposed solution\nA RAG-based chatbot that answers onboarding questions from an approved\nhandbook with source references, shows an onboarding checklist and escalates\nto HR/IT when the documents do not contain the answer.\n## Scope (MVP)\n1. Question input and answer display\n2. Retrieval of relevant handbook passages (embeddings + FAISS)\n3. Grounded answer generation with an LLM\n4. Source display, safe fallback and escalate-to-HR/IT option\n5. Onboarding checklist (Day 1 / Week 1 / Month 1)\n## Out of scope\nLogin/SSO, HRMS or email integration, admin upload page, multilingual support,\nanalytics, automated approvals, legal/medical interpretation, real employee data.\n## Success criteria\n- At least 80% of in-scope test questions answered correctly with a source\n- 100% of out-of-scope questions trigger the safe fallback\n- Typical response time under 5 seconds\n- Containerized, deployed (or documented blocker + local run), CI passing,\n  unit/integration/load test results recorded\n## Assumptions and constraints\nSynthetic data only (fictional company NovaTech Solutions); single user;\nlocal FAISS index; OpenAI API; four-day build window; solo developer.\n## Safety note\nOutput is decision support. Unanswered or sensitive questions are escalated to\na human (HR/IT); the assistant never approves or changes anything.\nAppendix B - docs/architecture.md\n # Architecture: AI Employee Onboarding Assistant\n## Diagram\nSee architecture.png (export of the diagram in Section 4 of the workbook).\n## Components\nStreamlit frontend | FastAPI backend + middleware | Ingestion pipeline |\nEmbeddings | FAISS index | OpenAI LLM | SQLite | Handbook/FAQ documents\n## Request flow\n1. User asks a question in Streamlit.\n2. POST /chat {question} to FastAPI.\n3. Middleware validates and logs the request.\n4. Question is embedded; FAISS returns top-4 chunks with scores.\n5. Best score below threshold -> return fallback + escalation option.\n6. Otherwise question + chunks -> LLM (answer only from context, cite source).\n7. Response {answer, sources, found} saved to SQLite and shown in Streamlit.\n## Ingestion flow (offline)\nHandbook PDF / FAQ Markdown -> extract text -> chunk (~500 tokens, overlap 50)\n-> embed -> store vectors + metadata (file, page, section) in FAISS.\n## Technology stack\nStreamlit, FastAPI, OpenAI API, FAISS, SQLite, GitHub, Docker, Azure,\n\nEY FRESHER ENGINEERS | WEEK 7 CAPSTONE | DAY 31 COMPLETED WORKBOOK\nAI Employee Onboarding Assistant - Day 31 Project Setup & Architecture\nPage 18\nGitHub Actions, Pytest/Locust.\n## Azure notes\nResource group, region, registry and hosting service to be confirmed with the\ntrainer; no resources created until authorized.\nAppendix C - docs/project_plan.md\nMilestone\nDay\nDeliverable\nM1 Design\n31\nCharter, architecture, repo, board, synthetic data plan\nM2 Backend + AI\n32\nFastAPI endpoints, embeddings, FAISS, grounded /chat, 15-question test results\nM3 UI + middleware\n33\nStreamlit chat and checklist, logging, validation, error handling, usability walkthrough\nM4 Deploy + test\n34\nDockerfile/compose, Azure deployment or documented blocker, CI/CD,\nunit/integration/load tests\nM5 Wrap-up\nAfter\nRunbook, README, storyboard, slides, live demo, final repo submission\nRisk\nImpact\nMitigation\nMissing OpenAI/Azure access\nBlocks Days 32 and 34\nConfirm on Day 31; document blocker; local Docker fallback\nHallucinated policy answers\nWrong guidance\nGrounding prompt, similarity threshold, source display, fallback\nPoor retrieval quality\nIrrelevant answers\nTune chunk size and top-k; test 15 questions\nSecret leak\nSecurity incident\n.gitignore, .env.example, GitHub Secrets; rotate if exposed\nSolo time overrun\nIncomplete MVP\nNarrow MVP, daily review, cut list (feedback, progress polish, extra\nload tests)\nDependency\nNeeded by\nOpenAI API key and approved model names\nDay 32\nSynthetic handbook, FAQs, checklist\nDay 32\nDocker installed locally\nDay 34\nAzure subscription, role and region\nDay 34\nDecision log\nDate\nDecision\nReason\nDay 31\nUse FAISS instead of Pinecone\nLocal, no account, enough for a small handbook\nDay 31\nUse SQLite for history, feedback and checklist\nZero setup; single user\nDay 31\nPostpone login, upload page, analytics\nKeep MVP achievable for one developer\n	\N	2026-11-25 06:08:06.381499+00
216	87	POLICE_REPORT	HLD-2025-00002_3_police_report.jpg	0e7a1add28320368ba98871065ab420a9ea44220df7fcef62e82ca77c910d850	ACCIDENT REPORT - TRAFFIC POLICE, NEW DELHI\nRPT NO: TR/NEW/2025/6332\nACCIDENT DT/TIME: 09 APR 2025, 10:20\nVEH. NO: DL 8C ZV 2564 (HYUNDAI I20)\nCOMPLAINANT: ANANYA DESAI\nTHANK YOU FOR YOUR BUSINESS!\nLOCATION: ROHINI SECTOR 9, NEW DELHI\nREMARKS: SIDE COLLISION WHILE TURNING. DAMAGE LIMITED TO VEHICLE.\nSYNTHETIC TEST DOCUMENT - NOT A REAL RECORD	azure-docintel:prebuilt-read	2026-11-27 02:48:15.656786+00
\.


--
-- Data for Name: extractions; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.extractions (extraction_id, document_id, run_id, fields, is_valid, created_at) FROM stdin;
1	1	1683442f-81c2-4413-8f43-1e1fd1dcec22	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000041", "claimant_name": "MOHIT DESHPANDE", "incident_date": "2025-04-01", "document_date": "2025-04-03", "amount": "98070.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55513 83216", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.22798+00
2	2	77d69635-6128-4586-bfff-5a9c78beb7bd	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Mohit Deshpande", "incident_date": "2025-04-01", "document_date": "2025-04-03", "amount": "98070.0", "invoice_number": "LOB-00015", "provider_name": "Lotusgrove Multispeciality Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.235673+00
3	3	32b40bc4-794d-4378-8e6a-1d5d0b6f2c76	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000028", "claimant_name": "GAURAV SHARMA", "incident_date": "2025-04-24", "document_date": "2025-05-06", "amount": "69920.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55468 64179", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.265997+00
4	4	817013ac-1e1f-475d-ad86-f092c4b98887	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Gaurav Sharma", "incident_date": "2025-04-24", "document_date": "2025-04-30", "amount": "69920.0", "invoice_number": "FAB-00002", "provider_name": "Fairhaven Multispeciality Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.272874+00
5	5	a67a24d3-d8db-4896-92dc-72dcb1f19bc9	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000058", "claimant_name": "Deepak Singh", "incident_date": "2025-05-05", "document_date": "2025-05-05", "amount": "131475.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 9C ZV 9480", "phone": "+91 55541 32403", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.30884+00
6	6	a59cae7b-8c73-475b-920d-1ebf1675df69	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000058", "claimant_name": "D. Singh", "incident_date": null, "document_date": "2025-05-10", "amount": "131475.6", "invoice_number": "ARC/00031", "provider_name": "Arclight Car Clinic", "vehicle_registration": "DL 9C ZV 9480", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.315582+00
7	7	d269c7da-0c85-4445-954b-fe5504740111	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "DEEPAK SINGH", "incident_date": "2025-05-05", "document_date": "2025-05-05", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 9C ZV 9480", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.322037+00
8	8	38bd7f19-0df9-4325-a325-3f9276e9789f	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2024/000042", "claimant_name": "KUNAL VERMA", "incident_date": "2025-05-08", "document_date": "2025-05-18", "amount": "126840.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55482 69372", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.763088+00
9	9	168c7a4f-1913-4a2f-9cd5-52978000ec8c	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "KUNAL VERMA", "incident_date": "2025-05-08", "document_date": "2025-05-12", "amount": "126840.0", "invoice_number": "BRB-00016", "provider_name": "Brightwell Medical Centre", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.769406+00
10	10	6e0d4c44-bf8c-494d-b7fd-80bab03cd2ff	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000056", "claimant_name": "Vikram Rao", "incident_date": "2025-05-20", "document_date": "2025-05-28", "amount": "46350.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZY 8612", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.803519+00
11	11	03dfee86-7e81-4cec-9e41-5aef83659783	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "VIKRAM RAO", "incident_date": "2025-05-20", "document_date": "2025-05-22", "amount": "46350.4", "invoice_number": "JUN/00030", "provider_name": "Juniper Auto Repairs", "vehicle_registration": "HR 26 ZY 8612", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.809557+00
12	12	a9c02dfb-a3ad-46a5-a7b0-8475f72b5e7e	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Vikram Rao", "incident_date": "2025-05-20", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZY 8612", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:43.815642+00
13	13	cd9c7b8d-6435-49f9-b05b-7f9e9c4f68ab	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2024/000076", "claimant_name": "MOHIT SETHI", "incident_date": "2025-05-20", "document_date": "2025-05-30", "amount": "48700.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55160 33224", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.169243+00
14	14	303e99a6-2727-43ec-be94-6c1624499058	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Yash Patel", "incident_date": "2025-05-20", "document_date": "2025-05-26", "amount": "48700.0", "invoice_number": "HOB-00025", "provider_name": "Hollyfield Medical Centre", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.175446+00
15	15	6bfc51fd-70e6-4357-b0fb-ca9a699aea82	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2024/000043", "claimant_name": "VIVAAN PATEL", "incident_date": "2025-05-21", "document_date": "2025-05-23", "amount": "132750.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55623 41494", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.505223+00
16	16	c46bd84c-0ba0-4a06-be1e-61a6ff8dfe32	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "V. Patel", "incident_date": null, "document_date": "2025-06-01", "amount": "132750.0", "invoice_number": "BRI-0001", "provider_name": "Brickfield Home Repairs", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.511586+00
17	17	a1dc3183-2739-4b4f-81d4-4884c63fd716	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2024/000065", "claimant_name": "ADITYA BHATT", "incident_date": "2025-06-07", "document_date": "2025-06-10", "amount": "19623.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 01 ZY 8285", "phone": "+91 55742 89994", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.542275+00
18	18	2b009b83-7fbd-41df-ace3-78a9ffdbf27d	{"document_type": "INVOICE", "policy_number": "NW/MTR/2024/000065", "claimant_name": "Aditya Bhatt", "incident_date": null, "document_date": "2025-06-11", "amount": "19623.4", "invoice_number": "KES/00034", "provider_name": "Kestrel Car Clinic", "vehicle_registration": "KA 01 ZY 8285", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.548231+00
19	19	2e2ca20e-3f26-4020-9c89-edf5e3c094d4	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "ADITYA BHATT", "incident_date": "2025-06-07", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 01 ZY 8285", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.554361+00
20	20	1297dcca-f6d0-4683-9b79-f0271834c052	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000051", "claimant_name": "Harpreet Chauhan", "incident_date": "2025-06-14", "document_date": "2025-07-08", "amount": "45330.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.591132+00
21	21	711e16b3-9744-44f9-81fe-1c5ee891acf1	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "HARPREET CHAUHAN", "incident_date": "2025-06-14", "document_date": "2025-06-18", "amount": "45330.0", "invoice_number": "SUB-00017", "provider_name": "Sunvale Medical Centre", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.597064+00
22	22	5789e8ae-6c3a-4933-af58-02dd47c886f5	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2024/000006", "claimant_name": "POOJA BOSE", "incident_date": "2025-06-24", "document_date": "2025-06-29", "amount": "24225.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 16 ZY 7603", "phone": "+91 55934 69760", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.626805+00
23	23	f4e88c74-b55f-40d9-8170-ecc2daa1c7bd	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "POOJA BOSE", "incident_date": "2025-06-24", "document_date": "2025-06-27", "amount": "24225.4", "invoice_number": "JUN/00006", "provider_name": "Juniper Motor Works", "vehicle_registration": "UP 16 ZY 7603", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.632901+00
24	24	6923c59b-ac8a-4f1a-bb87-a0f8170eb1ed	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Pooja Bose", "incident_date": "2025-06-24", "document_date": "2025-06-24", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 16 ZY 7603", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.638689+00
25	25	08dacd85-2708-4e93-bcca-4b25f7882282	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000009", "claimant_name": "Arjun Khan", "incident_date": "2025-06-26", "document_date": "2025-07-03", "amount": "36084.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZX 6628", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.673486+00
26	26	f7511254-ac2c-4e5c-a1b5-73184feca4bb	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "ARJUN KHAN", "incident_date": "2025-06-26", "document_date": "2025-06-30", "amount": "36084.4", "invoice_number": "AMB/00009", "provider_name": "Ambergate Car Clinic", "vehicle_registration": "MH 03 ZX 6628", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.682276+00
27	27	bcf83b4f-35ba-41e1-bfb6-4af6474b638b	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Arjun Khan", "incident_date": "2025-06-26", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZX 6628", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.68829+00
28	28	88c4ed46-0080-499e-95b2-25051b307bcf	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000029", "claimant_name": "Imran Verma", "incident_date": "2025-07-15", "document_date": "2025-07-20", "amount": "40530.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55825 58119", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.72314+00
29	29	cb725cf5-7690-46d1-a09b-09d96d175578	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "IMRAN VERMA", "incident_date": "2025-07-15", "document_date": "2025-07-19", "amount": "40530.0", "invoice_number": "GRB-00003", "provider_name": "Greenmeadow Multispeciality Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.729365+00
30	30	7069cc4c-0033-44d6-857c-14f7acfe7f48	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2024/000049", "claimant_name": "LAKSHMI SETHI", "incident_date": "2025-07-17", "document_date": "2025-07-21", "amount": "114342.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55648 17150", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.759177+00
31	31	c71dc9e6-b954-4f78-aacf-93d938bd6adf	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "L. Sethi", "incident_date": "2025-07-17", "document_date": "2025-08-01", "amount": "114342.0", "invoice_number": "BRI-0007", "provider_name": "Brickfield Home Repairs", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.764957+00
32	32	eb3dccdf-56e9-4e50-a59e-52472afd85a0	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000037", "claimant_name": "VARUN PILLAI", "incident_date": "2025-07-30", "document_date": "2025-08-05", "amount": "40620.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55760 56652", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.796039+00
33	33	b3a84792-82d2-4ed1-b974-77b6e2c05d6c	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "VARUN PILLAI", "incident_date": "2025-07-30", "document_date": "2025-08-05", "amount": "40620.0", "invoice_number": "SUB-00011", "provider_name": "Sunvale Medical Centre", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.802011+00
34	34	5387f58c-c793-468e-919c-60f6b07c5629	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2025/000083", "claimant_name": "DEEPAK MALHOTRA", "incident_date": "2025-07-31", "document_date": "2025-08-04", "amount": "180068.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55541 76094", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:44.833237+00
35	35	f2c64027-38c3-457f-befb-44271edda22b	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000008", "claimant_name": "Imran Sharma", "incident_date": "2025-08-12", "document_date": "2025-08-12", "amount": "45300.2", "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 32 ZW 8489", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.227311+00
36	36	7ee4d9e7-7a4d-4ac6-b3e9-22e26ca123dc	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000008", "claimant_name": "I. Sharma", "incident_date": null, "document_date": "2025-08-16", "amount": "45300.2", "invoice_number": "MAR/00008", "provider_name": "Marigold Auto Repairs", "vehicle_registration": "UP 32 ZW 8489", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.236672+00
37	37	5849155b-a50b-4e06-b786-7eb35800fdd9	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Imran Sharma", "incident_date": "2025-08-12", "document_date": "2025-08-12", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 32 ZW 8489", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.243375+00
38	38	2387a3a8-1a78-4d3c-a465-5ea971a31fe1	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2024/000054", "claimant_name": "KUNAL DESHPANDE", "incident_date": "2025-08-12", "document_date": "2025-08-18", "amount": "29039.8", "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZV 5736", "phone": "+91 55918 27311", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.280157+00
39	39	518376e6-396b-4844-95f0-bee13cb6aa65	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "K. Deshpande", "incident_date": null, "document_date": "2025-08-16", "amount": "29039.8", "invoice_number": "AMB/00028", "provider_name": "Ambergate Auto Repairs", "vehicle_registration": "TG 07 ZV 5736", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.286254+00
40	40	771bc4af-f132-4e87-b0b0-8c2027ae6058	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "KUNAL DESHPANDE", "incident_date": "2025-08-12", "document_date": "2025-08-12", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZV 5736", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.292239+00
41	41	a58b2b01-bd83-415b-b863-0b04afec2fe9	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2025/000044", "claimant_name": "Farah Verma", "incident_date": "2025-09-01", "document_date": "2025-09-04", "amount": "124608.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.327384+00
42	42	8828429e-2ea3-4845-83fd-dae6a079c3e2	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Farah Verma", "incident_date": null, "document_date": "2025-09-09", "amount": "124608.0", "invoice_number": "BRI-0002", "provider_name": "Brickfield Home Repairs", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.333236+00
43	43	7eab15b9-0c77-4dd0-935d-d9ff77a9cb45	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000005", "claimant_name": "Aditi Sharma", "incident_date": "2025-09-15", "document_date": "2025-09-17", "amount": "32414.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 32 ZV 6345", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.363902+00
44	44	7f5bb251-1b2a-469f-92a0-0aff5cc6ef6f	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "A. Sharma", "incident_date": "2025-09-15", "document_date": "2025-09-17", "amount": "32414.6", "invoice_number": "SIL/00005", "provider_name": "Silverfern Car Clinic", "vehicle_registration": "UP 32 ZV 6345", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.369856+00
45	45	730d700d-087e-4289-a8ff-bd139781215e	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "ADITI SHARMA", "incident_date": "2025-09-15", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 32 ZV 6345", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.375749+00
46	46	f9bc1d7b-ecd5-43b7-a7e0-bdbdd9bba860	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000061", "claimant_name": "Nandini Pillai", "incident_date": "2025-09-18", "document_date": "2025-09-26", "amount": "94050.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55505 76861", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.410572+00
47	47	7a6ce461-6931-42e2-a60f-3761abe76c88	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Nandini Pillai", "incident_date": "2025-09-18", "document_date": "2025-09-19", "amount": "69670.0", "invoice_number": "SUB-00021", "provider_name": "Sunvale Multispeciality Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.416493+00
48	48	96154e27-d416-458a-8f04-f60ac3944421	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2024/000020", "claimant_name": "Ananya Patel", "incident_date": "2025-10-01", "document_date": "2025-10-03", "amount": "34432.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 53 ZY 2853", "phone": "+91 55218 59445", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.86999+00
49	49	af4cec20-fa17-434f-bd8f-fcfaaa148d50	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "ANANYA PATEL", "incident_date": "2025-10-01", "document_date": "2025-10-04", "amount": "34432.4", "invoice_number": "SIL/00020", "provider_name": "Silverfern Auto Repairs", "vehicle_registration": "KA 53 ZY 2853", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.875921+00
50	50	e545f9da-cde4-4563-ad1b-f16d2930f512	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Ananya Patel", "incident_date": "2025-10-01", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 53 ZY 2853", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.881512+00
51	51	38c8806d-ad25-4653-87c3-91634f73d38c	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000012", "claimant_name": "Manish Chopra", "incident_date": "2025-10-08", "document_date": "2025-10-10", "amount": "32237.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZX 3386", "phone": "+91 55272 34454", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.9209+00
52	52	db79a3ac-4b2e-4acc-85aa-dbbbcaf9e681	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "M. Chopra", "incident_date": "2025-10-08", "document_date": "2025-10-10", "amount": "32237.6", "invoice_number": "TEA/00012", "provider_name": "Tealbrook Car Clinic", "vehicle_registration": "HR 51 ZX 3386", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.927208+00
53	53	f60cf8cc-7778-4698-bd46-92c32c843ef3	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Manish Chopra", "incident_date": "2025-10-08", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZX 3386", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.93362+00
54	54	23b9bbb6-427a-49a5-92b0-32def522e296	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000030", "claimant_name": "ISHITA MENON", "incident_date": "2025-10-12", "document_date": "2025-10-15", "amount": "93400.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55479 82973", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.969812+00
55	55	209ecde7-759e-43fb-b099-60596ea03f74	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "I. Menon", "incident_date": "2025-10-12", "document_date": "2025-10-15", "amount": "93400.0", "invoice_number": "WIB-00004", "provider_name": "Willowmere Medical Centre", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:45.976018+00
56	56	14766ece-0aa3-42af-8d1f-06ed88de8aee	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000050", "claimant_name": "SURESH RAO", "incident_date": "2025-10-12", "document_date": "2025-10-17", "amount": "32810.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 3C ZW 5262", "phone": "+91 55743 24312", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.03872+00
57	57	0965b627-ffc6-44bc-85f6-4846789d7c5e	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Suresh Rao", "incident_date": "2025-10-12", "document_date": "2025-10-15", "amount": "31246.4", "invoice_number": "HAR/00027", "provider_name": "Harbourline Auto Care", "vehicle_registration": "DL 3C ZW 5262", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.04599+00
58	58	5f9d6754-9c15-48fb-8c66-825cd5c18049	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Suresh Rao", "incident_date": "2025-10-12", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 3C ZW 5262", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.051864+00
59	59	552d6de5-1d84-4b3d-861a-612e154a19b4	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000033", "claimant_name": "Sakshi Shah", "incident_date": "2025-10-13", "document_date": "2025-10-21", "amount": "39700.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.087035+00
60	60	412aa581-71c2-471a-87c6-6d5fa6ad205a	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "S. Shah", "incident_date": "2025-10-13", "document_date": "2025-10-17", "amount": "39700.0", "invoice_number": "WIB-00007", "provider_name": "Willowmere Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.093252+00
61	61	c1f0be06-b7ee-42de-a6ef-8885f560a9e0	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000036", "claimant_name": "Nandini Verma", "incident_date": "2025-10-24", "document_date": "2025-10-27", "amount": "130380.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55740 95346", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.124303+00
62	62	4f52c290-ed41-4987-ae2b-9f716f15f55b	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Nandini Verma", "incident_date": "2025-10-24", "document_date": "2025-10-27", "amount": "130380.0", "invoice_number": "SUB-00010", "provider_name": "Sunvale Medical Centre", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.130164+00
63	63	6b05a449-3b4f-4015-9af8-772a1204a659	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2024/000018", "claimant_name": "ISHITA GUPTA", "incident_date": "2025-10-27", "document_date": "2025-11-04", "amount": "39022.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 9C ZW 9114", "phone": "+91 55272 95441", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.160506+00
64	64	04810322-4445-43c5-b3e5-110ce2bf05bd	{"document_type": "INVOICE", "policy_number": "NW/MTR/2024/000018", "claimant_name": "Ishita Gupta", "incident_date": null, "document_date": "2025-11-02", "amount": "39022.6", "invoice_number": "QUI/00018", "provider_name": "Quillstone Motor Works", "vehicle_registration": "DL 9C ZW 9114", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.166534+00
65	65	21228e9f-8e00-4c78-aff3-7b1d45869ad6	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "ISHITA GUPTA", "incident_date": "2025-10-27", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 9C ZW 9114", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.172409+00
66	66	f2d68f7a-87fd-458e-9b49-10d8e8e02e32	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000010", "claimant_name": "LAKSHMI REDDY", "incident_date": "2025-11-10", "document_date": "2025-11-17", "amount": "35164.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZV 9349", "phone": "+91 55476 45865", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.207956+00
67	67	9c2ddf44-6475-4951-8141-c9d338dd0564	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Lakshmi Reddy", "incident_date": "2025-11-10", "document_date": "2025-11-16", "amount": "35164.0", "invoice_number": "JUN/00010", "provider_name": "Juniper Auto Repairs", "vehicle_registration": "HR 26 ZV 9349", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.214363+00
68	68	db4f4046-8950-44e5-9fc3-239a73f9d893	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "LAKSHMI REDDY", "incident_date": "2025-11-10", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZV 9349", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.22033+00
69	69	9a20c653-a43b-4498-9a9e-8344e0d5d6b1	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2025/000048", "claimant_name": "ISHITA IYER", "incident_date": "2025-11-16", "document_date": "2025-11-17", "amount": "138414.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55513 31382", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.257941+00
70	70	5e763a16-60d4-4ee0-9035-fc17e0f9f514	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "ISHITA IYER", "incident_date": null, "document_date": "2025-11-27", "amount": "138414.0", "invoice_number": "BRI-0006", "provider_name": "Brickfield Home Repairs", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.264118+00
71	71	838fb761-ec8c-4d9b-b308-5dccde65bdc9	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000003", "claimant_name": "Sanjay Sethi", "incident_date": "2025-11-25", "document_date": "2025-11-28", "amount": "36792.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZW 7726", "phone": "+91 55863 62307", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.296095+00
72	72	0fca2352-47a2-4b45-8369-02c9c5853a5e	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Sanjay Sethi", "incident_date": null, "document_date": "2025-11-30", "amount": "36792.4", "invoice_number": "RED/00003", "provider_name": "Redwood Auto Care", "vehicle_registration": "TG 07 ZW 7726", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.302003+00
73	73	9b438d98-5eec-467b-a5d9-2e2fb044c34d	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "SANJAY SETHI", "incident_date": "2025-11-25", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZW 7726", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.308008+00
74	74	500e7d3d-a45c-4a3b-92d3-369bb210975a	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000026", "claimant_name": "Mohit Shah", "incident_date": "2025-11-26", "document_date": "2025-11-30", "amount": "21405.2", "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 01 ZW 8237", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.34361+00
75	75	d12eaf90-299a-474a-a58f-a208074aef7c	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Mohit Shah", "incident_date": "2025-11-26", "document_date": "2025-11-30", "amount": "21405.2", "invoice_number": "IRO/00026", "provider_name": "Ironbark Auto Repairs", "vehicle_registration": "KA 01 ZW 8237", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.349531+00
76	76	fce6d1c0-dbdf-467d-a5f8-82d8172a46e3	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Mohit Shah", "incident_date": "2025-11-26", "document_date": "2025-11-26", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 01 ZW 8237", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.355708+00
77	77	78e847b1-99e5-41d2-be2d-3fb5879356d7	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000013", "claimant_name": "Nikhil Menon", "incident_date": "2025-12-03", "document_date": "2025-12-07", "amount": "35553.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZY 8893", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.391388+00
78	78	179437e0-fd0a-4c0f-8db8-98484e2bb5b4	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000013", "claimant_name": "NIKHIL MENON", "incident_date": null, "document_date": "2025-12-06", "amount": "35553.4", "invoice_number": "AMB/00013", "provider_name": "Ambergate Auto Repairs", "vehicle_registration": "TG 07 ZY 8893", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.397275+00
79	79	5c819302-0eb8-4b0d-8d91-cfa13eabe4fa	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Nikhil Menon", "incident_date": "2025-12-03", "document_date": "2025-12-03", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZY 8893", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.403206+00
80	80	50e83636-14e7-4782-b327-ac767f0d222b	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000040", "claimant_name": "Diya Mehta", "incident_date": "2025-12-10", "document_date": "2025-12-18", "amount": "132890.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55822 17229", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.438882+00
81	81	8c724379-97f0-480f-bd92-ddf99861893f	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "DIYA MEHTA", "incident_date": "2025-12-10", "document_date": "2025-12-14", "amount": "132890.0", "invoice_number": "LOB-00014", "provider_name": "Lotusgrove Multispeciality Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.444982+00
82	82	2369a624-04e2-4438-ad26-a120113a5b8e	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2025/000059", "claimant_name": "NANDINI KHAN", "incident_date": "2025-12-24", "document_date": "2025-12-29", "amount": "309042.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55248 90971", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.481392+00
83	83	29b9d2e1-14fe-47b1-a803-a7d2f15573d5	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "NANDINI KHAN", "incident_date": "2025-12-24", "document_date": "2026-01-02", "amount": "309042.0", "invoice_number": "STO-0008", "provider_name": "Stonebridge Home Repairs", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:46.487217+00
84	84	7e5b507d-8e72-4313-a9dc-28501c02ac5b	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000032", "claimant_name": "Shreya Gupta", "incident_date": "2026-01-09", "document_date": "2026-01-14", "amount": "103100.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55978 11315", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.025385+00
85	85	0f4ddae6-fa76-4745-8691-022f6f35cae6	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Shreya Gupta", "incident_date": "2026-01-09", "document_date": "2026-01-11", "amount": "103100.0", "invoice_number": "HOB-00006", "provider_name": "Hollyfield Medical Centre", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.031444+00
86	86	ab614150-0422-40c3-b7ac-32ad23236646	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000038", "claimant_name": "ANJALI JOSHI", "incident_date": "2026-01-19", "document_date": "2026-01-27", "amount": "60350.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55283 50337", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.065127+00
87	87	42ceb668-3b66-4840-8b91-c04c221aafc3	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Anjali Joshi", "incident_date": "2026-01-19", "document_date": "2026-01-20", "amount": "60350.0", "invoice_number": "GRB-00012", "provider_name": "Greenmeadow Multispeciality Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.071348+00
88	88	b085745c-5ce2-40be-aeea-b342c315e711	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000014", "claimant_name": "NANDINI SHARMA", "incident_date": "2026-01-20", "document_date": "2026-01-25", "amount": "48262.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 16 ZY 7183", "phone": "+91 55660 28989", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.102645+00
89	89	24e4608a-fcad-421f-ab5b-5947b3cdd03e	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Nandini Sharma", "incident_date": null, "document_date": "2026-01-26", "amount": "48262.0", "invoice_number": "JUN/00014", "provider_name": "Juniper Motor Works", "vehicle_registration": "UP 16 ZY 7183", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.108882+00
90	90	8d70e566-36d9-4599-a71f-a7c7b447a38c	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Nandini Sharma", "incident_date": "2026-01-20", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 16 ZY 7183", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.115752+00
91	91	8cb6d996-04ab-458e-8a3c-1d9d4133e86a	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000075", "claimant_name": "Mohit Kulkarni", "incident_date": "2026-01-25", "document_date": "2026-01-25", "amount": "31116.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZY 5567", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.166982+00
92	92	ddd04c47-aca6-42f8-a1f1-b4eb41a1baef	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Mohit Kulkarni", "incident_date": "2026-01-25", "document_date": "2026-01-29", "amount": "31116.6", "invoice_number": "AMB/00040", "provider_name": "Ambergate Motor Works", "vehicle_registration": "MH 03 ZY 5567", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.174702+00
93	93	bb458d77-65cc-47e2-aae3-34fed9f1f53c	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "MOHIT KULKARNI", "incident_date": "2026-01-25", "document_date": "2026-01-25", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZY 5567", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.182613+00
132	132	530c8462-c4f1-4f3d-903e-b33e55ec66d4	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Harpreet Iyer", "incident_date": "2026-04-15", "document_date": "2026-04-15", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZY 5567", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.00925+00
94	94	7546c1ef-2acb-40ed-b312-a9ecfa9e9711	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000071", "claimant_name": "FARAH SHAH", "incident_date": "2026-02-04", "document_date": "2026-02-05", "amount": "62500.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55566 18850", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.231811+00
95	95	be0fc401-f6f4-4b24-822a-bd23062c6aaf	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "FARAH SHAH", "incident_date": "2026-02-04", "document_date": "2026-02-05", "amount": "62500.0", "invoice_number": "CLB-00022", "provider_name": "Clearbrook Nursing Home", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.241086+00
96	96	a1b1b39e-ba4c-4b06-88c0-f8dbc0fc3342	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000072", "claimant_name": "Pranav Chopra", "incident_date": "2026-02-14", "document_date": "2026-02-22", "amount": "49670.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.274795+00
97	97	10e0c8a9-df56-40d1-98b6-7abd1ecc2787	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "PRANAV CHOPRA", "incident_date": "2026-02-14", "document_date": "2026-02-20", "amount": "49670.0", "invoice_number": "CLB-00023", "provider_name": "Clearbrook Nursing Home", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.280789+00
98	98	be8bf510-e3c2-4340-8d6c-e3de8ce5e08a	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000035", "claimant_name": "Harpreet Das", "incident_date": "2026-02-17", "document_date": "2026-02-26", "amount": "38470.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.634909+00
99	99	0690f927-39c4-48b4-b25a-f1a3d29f5620	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "HARPREET DAS", "incident_date": "2026-02-17", "document_date": "2026-02-20", "amount": "38470.0", "invoice_number": "LOB-00009", "provider_name": "Lotusgrove Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.641587+00
100	100	d3a883c0-bf46-464c-829f-a3c4905aab45	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000001", "claimant_name": "Neha Joshi", "incident_date": "2026-02-21", "document_date": "2026-02-22", "amount": "23729.8", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZV 3059", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.676638+00
101	101	88d6670a-5707-4972-af61-d237899ea9d8	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000001", "claimant_name": "NEHA JOSHI", "incident_date": null, "document_date": "2026-02-25", "amount": "23729.8", "invoice_number": "JUN/00001", "provider_name": "Juniper Auto Repairs", "vehicle_registration": "HR 26 ZV 3059", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.683289+00
102	102	53132422-ee48-4482-b5e6-8a204cbd6a3e	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "NEHA JOSHI", "incident_date": "2026-02-21", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZV 3059", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.691055+00
103	103	94efd2c8-107e-441a-9d6c-951ee06df0ad	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000007", "claimant_name": "Manish Menon", "incident_date": "2026-02-22", "document_date": "2026-02-28", "amount": "43860.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 53 ZY 1355", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.7291+00
104	104	3d3229b0-ec9a-41fc-bd04-f5d40afb92af	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000007", "claimant_name": "M. Menon", "incident_date": null, "document_date": "2026-02-26", "amount": "43860.6", "invoice_number": "SIL/00007", "provider_name": "Silverfern Motor Works", "vehicle_registration": "KA 53 ZY 1355", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.735287+00
105	105	fe4e5991-7159-4ffa-b6ae-76bc849a602b	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "MANISH MENON", "incident_date": "2026-02-22", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 53 ZY 1355", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.741168+00
106	106	aa48d5d6-08d6-4948-a5d1-a25589f558d9	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2025/000062", "claimant_name": "PRANAV JOSHI", "incident_date": "2026-02-23", "document_date": "2026-02-26", "amount": "201430.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55275 54073", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.779547+00
107	107	560f70e6-039d-43bc-a477-3e6d5f3e5f7d	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Pranav Joshi", "incident_date": "2026-02-23", "document_date": "2026-03-06", "amount": "134284.0", "invoice_number": "BRI-0009", "provider_name": "Brickfield Home Repairs", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:47.785723+00
108	108	f98bab30-2373-4836-8763-acd476d92007	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000073", "claimant_name": "MEERA TIWARI", "incident_date": "2026-02-23", "document_date": "2026-03-07", "amount": "33640.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55566 18850", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.190145+00
109	109	9efb4a45-436a-4220-b24f-73437978186c	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "MEERA TIWARI", "incident_date": "2026-02-23", "document_date": "2026-02-28", "amount": "33640.0", "invoice_number": "CLB-00024", "provider_name": "Clearbrook Nursing Home", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.198035+00
110	110	caed3379-9d17-4506-b69b-b7692104b40c	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000052", "claimant_name": "ADITYA RAO", "incident_date": "2026-02-27", "document_date": "2026-03-06", "amount": "107430.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55708 82899", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.577175+00
111	111	458f300b-128f-4fb4-8a95-d54e5d0659e7	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Aditya Rao", "incident_date": "2026-02-27", "document_date": "2026-03-01", "amount": "107430.0", "invoice_number": "SUB-00018", "provider_name": "Sunvale Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.583288+00
112	112	a3b93659-a7a9-45b7-883a-ba509c7c740d	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000055", "claimant_name": "KUNAL DESHPANDE", "incident_date": "2026-02-28", "document_date": "2026-03-07", "amount": "34526.8", "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZV 5736", "phone": "+91 55918 27311", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.617459+00
113	113	464e46a4-3a48-4b5c-a2f1-fa568175a53f	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000055", "claimant_name": "Kunal Deshpande", "incident_date": null, "document_date": "2026-03-05", "amount": "34526.8", "invoice_number": "RED/00029", "provider_name": "Redwood Auto Care", "vehicle_registration": "TG 07 ZV 5736", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.623962+00
114	114	32fb376c-cedc-420e-81e3-edfe8ae83570	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Kunal Deshpande", "incident_date": "2026-02-28", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZV 5736", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.629895+00
115	115	ff42a759-fcd4-42ed-90f6-060083e936d2	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000074", "claimant_name": "Karan Joshi", "incident_date": "2026-03-03", "document_date": "2026-03-05", "amount": "24131.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZW 7553", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.669636+00
116	116	6892bf57-3a65-4c82-9063-b767761a8213	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Karan Joshi", "incident_date": "2026-03-03", "document_date": "2026-03-07", "amount": "24131.0", "invoice_number": "AMB/00041", "provider_name": "Ambergate Car Clinic", "vehicle_registration": "MH 03 ZW 7553", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.675638+00
117	117	96b8e4d7-6685-4c2d-ad4b-919c2474308b	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Karan Joshi", "incident_date": "2026-03-03", "document_date": "2026-03-03", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZW 7553", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.681592+00
118	118	cabc22a8-37e5-4e23-b0c3-48cc16fceee4	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000084", "claimant_name": "IMRAN MENON", "incident_date": "2026-03-09", "document_date": "2026-04-23", "amount": "49265.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 9C ZW 7915", "phone": "+91 55788 81833", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.902599+00
119	119	10f835cc-beed-4bd3-aa7e-2b7cf82dd06e	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000084", "claimant_name": "I. Menon", "incident_date": null, "document_date": "2026-03-12", "amount": "49265.0", "invoice_number": "QUI/00046", "provider_name": "Quillstone Motor Works", "vehicle_registration": "DL 9C ZW 7915", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.90926+00
120	120	ac90c2bd-3276-4057-a008-86d4c69d1419	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Imran Menon", "incident_date": "2026-03-09", "document_date": "2026-03-09", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 9C ZW 7915", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:48.915676+00
121	121	8066996d-1955-4492-921d-24836ea50281	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000064", "claimant_name": "Aarav Gupta", "incident_date": "2026-03-12", "document_date": "2026-03-18", "amount": "41819.2", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZV 7005", "phone": "+91 55172 18161", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.149515+00
122	122	11d8a3ca-4bc2-46c4-8801-d877de071e58	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "R. Khan", "incident_date": null, "document_date": "2026-06-17", "amount": "41819.2", "invoice_number": "RED/00033", "provider_name": "Redwood Motor Works", "vehicle_registration": "HR 26 ZV 4392", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.155583+00
123	123	a45f92ae-4f5b-477b-8fd2-b5d58240e507	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Aarav Gupta", "incident_date": "2026-03-12", "document_date": "2026-03-12", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZV 7005", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.161674+00
124	124	a6487663-281c-441d-9302-5e6a91861cc2	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000025", "claimant_name": "Karan Chopra", "incident_date": "2026-03-26", "document_date": "2026-03-27", "amount": "22396.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 02 ZX 3767", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.544029+00
125	125	678c7ec4-cbfc-41e1-8eca-6961c3326e74	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "KARAN CHOPRA", "incident_date": "2026-03-26", "document_date": "2026-03-29", "amount": "22396.4", "invoice_number": "HAR/00025", "provider_name": "Harbourline Car Clinic", "vehicle_registration": "MH 02 ZX 3767", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.550027+00
126	126	2bea21ec-d225-4698-a542-b3b4222f09a7	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Karan Chopra", "incident_date": "2026-03-26", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 02 ZX 3767", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.555817+00
127	127	e25724b0-e18b-42cb-9066-3067461598ab	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000078", "claimant_name": "Nandini Mehta", "incident_date": "2026-04-14", "document_date": "2026-04-19", "amount": "30550.2", "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 32 ZV 6235", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.595207+00
128	128	3cdb5363-7595-48ca-84c1-2805f45a437c	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000078", "claimant_name": "N. Mehta", "incident_date": null, "document_date": "2026-04-20", "amount": "30550.2", "invoice_number": "MAR/00042", "provider_name": "Marigold Auto Repairs", "vehicle_registration": "UP 32 ZV 6235", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.601361+00
129	129	d8f6129b-3ae5-47e7-85c8-819d192a067e	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Nandini Mehta", "incident_date": "2026-04-20", "document_date": "2026-04-20", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 32 ZV 6235", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.607617+00
130	130	db7e8ee1-c976-4aac-a37c-f6f271f808f3	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000074", "claimant_name": "Harpreet Iyer", "incident_date": "2026-04-15", "document_date": "2026-04-15", "amount": "34161.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZY 5567", "phone": "+91 55329 21951", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:49.997078+00
131	131	2e80220b-84cf-468e-a8a7-cc1865077f3a	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Harpreet Iyer", "incident_date": "2026-04-15", "document_date": "2026-04-21", "amount": "34161.0", "invoice_number": "AMB/00039", "provider_name": "Ambergate Car Clinic", "vehicle_registration": "MH 03 ZY 5567", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.003302+00
133	133	f9245f53-6ac9-42b9-b257-e480449d9260	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000022", "claimant_name": "Neha Das", "incident_date": "2026-04-23", "document_date": "2026-04-25", "amount": "42267.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 01 ZY 7146", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.341962+00
134	134	6698b970-fbdc-4abe-a4a9-53fa061562d4	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "N. Das", "incident_date": null, "document_date": "2026-04-25", "amount": "42267.6", "invoice_number": "IRO/00022", "provider_name": "Ironbark Auto Repairs", "vehicle_registration": "KA 01 ZY 7146", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.348883+00
135	135	489bbc5c-f42a-4331-9ba1-c9cbd00a186e	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Neha Das", "incident_date": "2026-04-23", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 01 ZY 7146", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.355078+00
136	136	2b7b1d05-114e-4686-b124-19798c2e94a3	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000015", "claimant_name": "Suresh Verma", "incident_date": "2026-05-01", "document_date": "2026-05-01", "amount": "31836.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 3C ZV 2165", "phone": "+91 55171 79158", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.394446+00
137	137	63b138fa-40e7-4543-bf44-5d3a8631e2cd	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "SURESH VERMA", "incident_date": "2026-05-01", "document_date": "2026-05-07", "amount": "31836.4", "invoice_number": "HAR/00015", "provider_name": "Harbourline Auto Care", "vehicle_registration": "DL 3C ZV 2165", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.400198+00
138	138	40749ee7-b861-4cc2-ad22-aec82eabd881	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Suresh Verma", "incident_date": "2026-05-01", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 3C ZV 2165", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.405997+00
139	139	e0c0402d-9c8d-4d38-b470-5cc88d3ee317	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000057", "claimant_name": "Swati Patel", "incident_date": "2026-05-04", "document_date": "2026-05-09", "amount": "41270.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55939 26708", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.443875+00
140	140	69e8c24a-ae7c-4c64-a430-e53e9b366850	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "S. Patel", "incident_date": "2026-05-04", "document_date": "2026-05-08", "amount": "41270.0", "invoice_number": "WIB-00020", "provider_name": "Willowmere Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.450127+00
141	141	47515fa6-6de3-43b9-955c-fe511f18acb7	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2026/000004", "claimant_name": "VIVAAN AGARWAL", "incident_date": "2026-05-08", "document_date": "2026-05-11", "amount": "26727.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "GJ 01 ZW 5799", "phone": "+91 55322 86334", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.980244+00
142	142	06d42afe-643b-470c-be95-176eb2c0829d	{"document_type": "INVOICE", "policy_number": "NW/MTR/2026/000004", "claimant_name": "V. Agarwal", "incident_date": null, "document_date": "2026-05-14", "amount": "26727.0", "invoice_number": "TEA/00004", "provider_name": "Tealbrook Auto Repairs", "vehicle_registration": "GJ 01 ZW 5799", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.986613+00
143	143	c6f2ab12-9732-4bb0-a4db-57b28c74027f	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "VIVAAN AGARWAL", "incident_date": "2026-05-08", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "GJ 01 ZW 5799", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:50.992561+00
144	144	8857e42a-778f-4904-b98c-a2fe8de64bad	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000034", "claimant_name": "Aditya Sethi", "incident_date": "2026-05-08", "document_date": "2026-05-19", "amount": "35350.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55412 29903", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.032355+00
145	145	37c2ed49-f52d-4fbc-9f56-f50783496185	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Aditya Sethi", "incident_date": "2026-05-08", "document_date": "2026-05-12", "amount": "35350.0", "invoice_number": "HOB-00008", "provider_name": "Hollyfield Multispeciality Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.038655+00
146	146	060b231b-e279-42b4-b537-a7f016ace80d	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2025/000046", "claimant_name": "Nandini Rao", "incident_date": "2026-05-10", "document_date": "2026-05-14", "amount": "184670.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.073926+00
147	147	fbc561c9-b52c-423c-86d9-9db0d0771389	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "NANDINI RAO", "incident_date": null, "document_date": "2026-05-19", "amount": "184670.0", "invoice_number": "BRI-0004", "provider_name": "Brickfield Home Repairs", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.080361+00
148	148	31e67df1-1c29-4c69-9d79-e6f0aa52860c	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2026/000002", "claimant_name": "Tanvi Bose", "incident_date": "2026-05-12", "document_date": "2026-05-13", "amount": "27977.8", "invoice_number": null, "provider_name": null, "vehicle_registration": "RJ 14 ZW 1622", "phone": "+91 55324 26411", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.11635+00
149	149	55641ae1-e7e1-445e-8f47-72c5a6aadf5a	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Tanvi Bose", "incident_date": null, "document_date": "2026-05-16", "amount": "27977.8", "invoice_number": "MAR/00002", "provider_name": "Marigold Auto Care", "vehicle_registration": "RJ 14 ZW 1622", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.122788+00
150	150	e5d0849d-44e4-4404-9c3b-87bc120c4dac	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Tanvi Bose", "incident_date": "2026-05-12", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "RJ 14 ZW 1622", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.132451+00
151	151	ac9d0e21-9c00-4868-9f98-af2f8c9c2b42	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000019", "claimant_name": "Deepak Nair", "incident_date": "2026-05-15", "document_date": "2026-05-18", "amount": "30786.2", "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 8C ZY 3440", "phone": "+91 55672 36130", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.171763+00
152	152	66f72489-5f72-4211-8785-175fcfeaee20	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000019", "claimant_name": "DEEPAK NAIR", "incident_date": null, "document_date": "2026-05-18", "amount": "30786.2", "invoice_number": "NOR/00019", "provider_name": "Northgate Motor Works", "vehicle_registration": "DL 8C ZY 3440", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.177902+00
153	153	e82ccdb4-713d-43b9-8207-24f9fe5e199e	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "DEEPAK NAIR", "incident_date": "2026-05-15", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 8C ZY 3440", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.183969+00
154	154	bdf578fc-2827-4747-9971-1e90f95ccac3	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2026/000017", "claimant_name": "Arjun Singh", "incident_date": "2026-05-21", "document_date": "2026-05-29", "amount": "22195.8", "invoice_number": null, "provider_name": null, "vehicle_registration": "RJ 14 ZX 7131", "phone": "+91 55177 82700", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.223089+00
155	155	3578ac8b-4eaa-4b3a-afc9-d84c234f204c	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "A. Singh", "incident_date": "2026-05-21", "document_date": "2026-05-25", "amount": "22195.8", "invoice_number": "COB/00017", "provider_name": "Cobalt Auto Care", "vehicle_registration": "RJ 14 ZX 7131", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.229883+00
156	156	1dfb7b7b-5827-4a6e-8184-c8013258afa1	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "ARJUN SINGH", "incident_date": "2026-05-21", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "RJ 14 ZX 7131", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.236147+00
157	157	8a2522ca-08e0-490e-a1cd-694b617aad55	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2026/000047", "claimant_name": "Rakesh Rao", "incident_date": "2026-05-22", "document_date": "2026-05-23", "amount": "155760.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.275682+00
158	158	3ecc0222-883c-410a-8f52-d832ca3de26e	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Rakesh Rao", "incident_date": "2026-05-22", "document_date": "2026-06-04", "amount": "155760.0", "invoice_number": "STO-0005", "provider_name": "Stonebridge Home Repairs", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.282027+00
159	159	934eeff1-30a6-4804-91f2-79830a4523cf	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2026/000024", "claimant_name": "Anjali Deshpande", "incident_date": "2026-06-01", "document_date": "2026-06-04", "amount": "36627.2", "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZY 6585", "phone": "+91 55751 77623", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.315122+00
160	160	667a2cc7-9fbd-49a1-9b6a-cfe12b6926f8	{"document_type": "INVOICE", "policy_number": "NW/MTR/2026/000024", "claimant_name": "ANJALI DESHPANDE", "incident_date": null, "document_date": "2026-06-04", "amount": "36627.2", "invoice_number": "AMB/00024", "provider_name": "Ambergate Motor Works", "vehicle_registration": "MH 03 ZY 6585", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.321366+00
161	161	0546c04a-4660-43ca-85eb-70a486c46f77	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Anjali Deshpande", "incident_date": "2026-06-01", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZY 6585", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.327464+00
162	162	fd2f6243-fc97-49e4-94cb-86355c497b6b	{"document_type": "CLAIM_FORM", "policy_number": "NW/PRP/2026/000045", "claimant_name": "MANISH MALHOTRA", "incident_date": "2026-06-04", "document_date": "2026-06-09", "amount": "131216.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55800 23206", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.366806+00
163	163	5add9af1-ae17-4c9f-a6e6-0b267bd2b849	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "MANISH MALHOTRA", "incident_date": "2026-06-04", "document_date": "2026-06-16", "amount": "131216.0", "invoice_number": "OAK-0003", "provider_name": "Oakline Home Repairs", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.373127+00
164	164	6bb0d518-366b-4760-8c1f-236aba8d0e87	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000023", "claimant_name": "Pooja Tiwari", "incident_date": "2026-06-06", "document_date": "2026-06-09", "amount": "41559.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZW 9036", "phone": "+91 55498 78911", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.406277+00
165	165	930b43ad-d3e6-42c1-9261-f59addea1af8	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Pooja Tiwari", "incident_date": "2026-06-06", "document_date": "2026-06-11", "amount": "41559.6", "invoice_number": "TEA/00023", "provider_name": "Tealbrook Car Clinic", "vehicle_registration": "HR 51 ZW 9036", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.413209+00
166	166	676a7c7b-656b-48d7-b551-0d278e266870	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Pooja Tiwari", "incident_date": "2026-06-06", "document_date": "2026-06-06", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZW 9036", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.420463+00
167	167	b57aadcb-fd23-448b-9e24-937cb9afe7a6	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2026/000067", "claimant_name": "RIYA SHARMA", "incident_date": "2026-06-12", "document_date": "2026-06-15", "amount": "21582.2", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZV 8638", "phone": "+91 55480 74856", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.458804+00
168	168	2dbc95e6-8f2c-401e-8d01-5337c3b0bd92	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "RIYA SHARMA", "incident_date": "2026-06-12", "document_date": "2026-06-14", "amount": "21582.2", "invoice_number": "RED/00035", "provider_name": "Redfern Auto Hub", "vehicle_registration": "HR 51 ZV 8638", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.46495+00
169	169	efb897a1-e986-464d-8f7e-89fecd7d6008	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Riya Sharma", "incident_date": "2026-06-12", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZV 8638", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.470901+00
170	170	d37449ed-24f4-4316-a664-729c1734e39d	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2026/000031", "claimant_name": "Aarav Joshi", "incident_date": "2026-06-15", "document_date": "2026-06-22", "amount": "49850.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.50825+00
171	171	41168e97-2764-4065-89e9-7a93331efe47	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "Aarav Joshi", "incident_date": "2026-06-15", "document_date": "2026-06-20", "amount": "49850.0", "invoice_number": "CEB-00005", "provider_name": "Cedarbrook Medical Centre", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.514477+00
172	172	88aa20c2-a971-474f-826f-534f6b96adcf	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2026/000063", "claimant_name": "RIYA KHAN", "incident_date": "2026-06-15", "document_date": "2026-06-15", "amount": "41819.2", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZV 4392", "phone": "+91 55873 47615", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.548001+00
173	173	81a93298-4399-4919-a24b-1efaf6444762	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "R. Khan", "incident_date": null, "document_date": "2026-06-17", "amount": "41819.2", "invoice_number": "RED/00033", "provider_name": "Redwood Motor Works", "vehicle_registration": "HR 26 ZV 4392", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.554123+00
174	174	9469f1b4-1ad1-4577-8651-c62f75be1f99	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Riya Khan", "incident_date": "2026-06-15", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 26 ZV 4392", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.560094+00
175	175	a933be60-186f-4dba-8819-673da0988fee	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000068", "claimant_name": "SWATI SHARMA", "incident_date": "2026-06-18", "document_date": "2026-06-18", "amount": "24461.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZY 6144", "phone": "+91 55480 74856", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.915817+00
176	176	887dca11-b2b1-4ef0-98b4-c3e7ed0c1e42	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "S. Sharma", "incident_date": "2026-06-18", "document_date": "2026-06-21", "amount": "24461.4", "invoice_number": "RED/00036", "provider_name": "Redfern Auto Hub", "vehicle_registration": "HR 51 ZY 6144", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.922103+00
177	177	dd42ca2e-a227-45e9-afd9-cf9af928fa52	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "SWATI SHARMA", "incident_date": "2026-06-18", "document_date": "2026-06-18", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZY 6144", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:51.928163+00
178	178	399d48db-13c9-4165-8ee7-178d3af77f39	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000016", "claimant_name": "Meera Menon", "incident_date": "2026-06-24", "document_date": "2026-06-24", "amount": "16307.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZY 3298", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:52.398695+00
179	179	b88864f0-48f7-4b73-8285-d2b25b090a09	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "M. Menon", "incident_date": "2026-06-24", "document_date": "2026-06-27", "amount": "16307.6", "invoice_number": "AMB/00016", "provider_name": "Ambergate Auto Repairs", "vehicle_registration": "TG 07 ZY 3298", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:52.40532+00
180	180	de29ce63-611e-4414-adf9-7949ddb26b6b	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Meera Menon", "incident_date": "2026-06-24", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "TG 07 ZY 3298", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:52.411668+00
181	181	fb308ea8-31d6-4339-8e28-98bb64fa1c6b	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000069", "claimant_name": "SWATI MEHTA", "incident_date": "2026-06-24", "document_date": "2026-07-02", "amount": "40013.8", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZX 3102", "phone": "+91 55607 29058", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:52.454472+00
182	182	605c2ff1-2301-4991-868b-f776e985602f	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "S. Mehta", "incident_date": null, "document_date": "2026-06-30", "amount": "40013.8", "invoice_number": "RED/00037", "provider_name": "Redfern Auto Hub", "vehicle_registration": "HR 51 ZX 3102", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:52.462378+00
183	183	dd110fab-540e-4da3-9068-29872b1b5551	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "SWATI MEHTA", "incident_date": "2026-06-24", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZX 3102", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:52.468778+00
184	184	c80a996c-44df-46e2-8f7c-0d1c1d3d4c17	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000060", "claimant_name": "Rakesh Das", "incident_date": "2026-06-25", "document_date": "2026-06-29", "amount": "52370.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 16 ZY 7457", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:52.809782+00
185	185	62a4ac18-c3cd-425e-96ae-1f596f1980fb	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000060", "claimant_name": "R. Das", "incident_date": null, "document_date": "2026-06-28", "amount": "36119.8", "invoice_number": "JUN/00032", "provider_name": "Juniper Motor Works", "vehicle_registration": "UP 16 ZY 7457", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:52.815811+00
186	186	892a0fb6-c230-4897-9c8c-b61ef4e8115b	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Rakesh Das", "incident_date": "2026-06-25", "document_date": "2026-06-25", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "UP 16 ZY 7457", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:52.821641+00
187	187	8e32239a-4f0a-4434-ad5e-47d0ec664d55	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000070", "claimant_name": "Vikram Singh", "incident_date": "2026-06-28", "document_date": "2026-07-06", "amount": "37004.8", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZW 7732", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:53.320816+00
188	188	9ed1ee86-0dad-4cd1-8120-361054ce476d	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "VIKRAM SINGH", "incident_date": null, "document_date": "2026-06-30", "amount": "37004.8", "invoice_number": "RED/00038", "provider_name": "Redfern Auto Hub", "vehicle_registration": "HR 51 ZW 7732", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:53.327303+00
189	189	65923e2e-eb6d-4d9f-8237-63686be29dc8	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Vikram Singh", "incident_date": "2026-06-28", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZW 7732", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:53.333434+00
190	190	d66f97f9-f534-4ecc-a0e3-1b25b133f728	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000021", "claimant_name": "SURESH MEHTA", "incident_date": "2026-06-29", "document_date": "2026-07-04", "amount": "40556.6", "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZW 2665", "phone": "+91 55198 39808", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:53.769697+00
191	191	517d9be3-6c8a-46c1-9991-5680eb405803	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "SURESH MEHTA", "incident_date": null, "document_date": "2026-07-05", "amount": "40556.6", "invoice_number": "AMB/00021", "provider_name": "Ambergate Car Clinic", "vehicle_registration": "MH 03 ZW 2665", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:53.775848+00
192	192	27640a5a-4bba-4299-ade1-5539177d5acc	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Suresh Mehta", "incident_date": "2026-06-29", "document_date": "2026-06-29", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 03 ZW 2665", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:53.781648+00
193	193	bede2732-e235-4236-a92f-aeaebad9aa44	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2026/000080", "claimant_name": "Aarav Singh", "incident_date": "2026-07-02", "document_date": "2026-07-05", "amount": "31541.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 12 ZY 1183", "phone": "+91 55149 80485", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:53.834465+00
194	194	f961dc1b-f4bd-44dc-9292-62f0616469e1	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Aarav Singh", "incident_date": "2026-07-02", "document_date": "2026-07-05", "amount": "31541.4", "invoice_number": "COP/00044", "provider_name": "Copperleaf Auto Repairs", "vehicle_registration": "MH 12 ZY 1183", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:53.840685+00
195	195	3543cdcf-d129-4f00-8b0c-546635af73a5	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Aarav Singh", "incident_date": "2026-07-02", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "MH 12 ZY 1183", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:53.846995+00
196	196	9952971b-3d58-44f8-9abd-a33da485609b	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000082", "claimant_name": "GAURAV VERMA", "incident_date": "2026-07-04", "document_date": "2026-07-13", "amount": "128600.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55717 22539", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:54.475012+00
197	197	43267b80-46fe-464e-9258-103c42b40b50	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2025/000027", "claimant_name": "Varun Bose", "incident_date": "2026-07-17", "document_date": "2026-07-25", "amount": "112120.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:54.811067+00
198	198	1940b247-4007-4aa4-bc4d-c0deda5af1d3	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "VARUN BOSE", "incident_date": "2026-07-17", "document_date": "2026-07-20", "amount": "112120.0", "invoice_number": "BRB-00001", "provider_name": "Brightwell Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:54.817387+00
199	199	c596b0c4-af1e-44a8-b0c7-1c648ac83578	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2026/000039", "claimant_name": "LAKSHMI NAIR", "incident_date": "2026-07-22", "document_date": "2026-07-30", "amount": "74720.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": "+91 55325 39556", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:54.857722+00
200	200	e9dc4eef-84fa-4433-903c-0a23baa90211	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "L. Nair", "incident_date": "2026-07-22", "document_date": "2026-07-23", "amount": "74720.0", "invoice_number": "WIB-00013", "provider_name": "Willowmere Hospital", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:54.864325+00
201	201	699ea29c-af1d-448a-9552-7ba41dbc8098	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000081", "claimant_name": "Sanjay Chauhan", "incident_date": "2026-08-09", "document_date": "2026-09-28", "amount": "53670.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "HR 51 ZX 9838", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:54.90249+00
202	202	52d6927c-3cd5-4a00-a94c-93f00b0a41d8	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "S. Chauhan", "incident_date": null, "document_date": "2026-08-12", "amount": "41288.2", "invoice_number": "NOR/00045", "provider_name": "Northgate Auto Repairs", "vehicle_registration": "HR 51 ZX 9838", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:54.909257+00
203	203	c315cd08-6d6f-4fd6-b238-31fb211a564f	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000066", "claimant_name": "ADITYA SAXENA", "incident_date": "2026-08-27", "document_date": "2026-08-29", "amount": "19623.4", "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 01 ZX 3969", "phone": "+91 55487 58404", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:55.292474+00
204	204	96b50d2c-8eb0-4906-936e-7dbb30574555	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "A. Saxena", "incident_date": null, "document_date": "2026-08-31", "amount": "19623.4", "invoice_number": "KES/00034", "provider_name": "Kestrel Car Clinic", "vehicle_registration": "KA 01 ZX 3969", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:55.299136+00
205	205	d4ef5418-dda4-4d88-b907-85a6d4f35549	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "ADITYA SAXENA", "incident_date": "2026-08-27", "document_date": "2026-08-27", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 01 ZX 3969", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:55.305699+00
206	206	dbfdf38f-5496-44c4-a966-57165b98c39e	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2026/000079", "claimant_name": "DEEPAK CHOPRA", "incident_date": "2026-09-05", "document_date": "2026-09-12", "amount": "59640.0", "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 53 ZY 2868", "phone": "+91 55473 28764", "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:55.746767+00
207	207	b276cfc8-33fc-4872-bca2-b3339601fa28	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "DEEPAK CHOPRA", "incident_date": "2026-09-05", "document_date": "2026-09-09", "amount": "42598.0", "invoice_number": "SIL/00043", "provider_name": "Silverfern Auto Repairs", "vehicle_registration": "KA 53 ZY 2868", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:55.753158+00
208	208	52212d37-6290-4d37-8f72-82cc7011cc44	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Deepak Chopra", "incident_date": "2026-09-05", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "KA 53 ZY 2868", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:55.759256+00
209	209	e3250475-0840-4def-b526-28a68014df7a	{"document_type": "CLAIM_FORM", "policy_number": "NW/MTR/2025/000011", "claimant_name": "Lakshmi Patel", "incident_date": "2026-09-09", "document_date": "2026-09-12", "amount": "37453.2", "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 9C ZW 3508", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:56.191114+00
210	210	d80e8303-3763-427e-af8c-176c8bb2aa2c	{"document_type": "INVOICE", "policy_number": null, "claimant_name": "Lakshmi Patel", "incident_date": null, "document_date": "2026-09-12", "amount": "37453.2", "invoice_number": "ARC/00011", "provider_name": "Arclight Car Clinic", "vehicle_registration": "DL 9C ZW 3508", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:56.198229+00
211	211	e756c3f8-5233-4b77-9a83-c376fd7ae8a8	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "Lakshmi Patel", "incident_date": "2026-09-09", "document_date": "2026-09-09", "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 9C ZW 3508", "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:56.207008+00
212	212	9a46ebf5-0156-4ebf-9971-807c234fbe41	{"document_type": "CLAIM_FORM", "policy_number": "NW/HLT/2026/000053", "claimant_name": "Tanvi Rao", "incident_date": "2026-09-27", "document_date": "2026-10-02", "amount": "42990.0", "invoice_number": null, "provider_name": null, "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:56.248812+00
213	213	2f16008d-e4d8-454d-bb2b-8acf53ec5191	{"document_type": "MEDICAL_BILL", "policy_number": null, "claimant_name": "T. Rao", "incident_date": "2026-09-27", "document_date": "2026-10-02", "amount": "42990.0", "invoice_number": "GRB-00019", "provider_name": "Greenmeadow Medical Centre", "vehicle_registration": null, "phone": null, "confidence_notes": ["mock: answer-key fields"]}	t	2026-11-24 19:21:56.255384+00
214	214	c03c895d-4110-4e1e-9d5a-1bbc60b321f0	{"document_type": "INVOICE", "policy_number": "NW/MTR/2025/000058", "claimant_name": "D. Singh", "incident_date": null, "document_date": "2025-05-10", "amount": "131475.6", "invoice_number": "ARC/00031", "provider_name": "ARCLIGHT CAR CLINIC", "vehicle_registration": "DL 9C ZV 9480", "phone": null, "confidence_notes": ["Document type declared as INVOICE", "Invoice number and date clearly stated", "Policy number and claimant name explicitly mentioned", "Vehicle registration present", "No incident date provided", "Provider name is the garage issuing the invoice", "Total amount matches the grand total on invoice"]}	t	2026-11-25 02:37:15.254939+00
215	216	c7addd4c-e2df-42fe-9da5-475471313dce	{"document_type": "POLICE_REPORT", "policy_number": null, "claimant_name": "ANANYA DESAI", "incident_date": "2025-04-09", "document_date": null, "amount": null, "invoice_number": null, "provider_name": null, "vehicle_registration": "DL 8C ZV 2564", "phone": null, "confidence_notes": ["Document type declared as POLICE_REPORT", "Incident date extracted from ACCIDENT DT/TIME", "Claimant name from COMPLAINANT field", "Vehicle registration from VEH. NO field", "No policy number, document date, amount, invoice number, provider name, or phone present"]}	t	2026-11-27 02:48:19.738496+00
\.


--
-- Data for Name: graph_edges; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.graph_edges (edge_id, src_node_id, dst_node_id, relation, created_at) FROM stdin;
1	1	2	FILED_BY	2026-11-24 19:21:43.197824+00
2	1	3	UNDER_POLICY	2026-11-24 19:21:43.201784+00
3	1	4	CONTACT_PHONE	2026-11-24 19:21:43.204029+00
4	1	5	CONTACT_ADDRESS	2026-11-24 19:21:43.206327+00
5	1	6	SERVICED_BY	2026-11-24 19:21:43.249936+00
6	7	8	FILED_BY	2026-11-24 19:21:43.28537+00
7	7	9	UNDER_POLICY	2026-11-24 19:21:43.287961+00
8	7	10	CONTACT_PHONE	2026-11-24 19:21:43.289804+00
9	7	11	CONTACT_ADDRESS	2026-11-24 19:21:43.291597+00
10	7	12	SERVICED_BY	2026-11-24 19:21:43.29341+00
11	13	14	FILED_BY	2026-11-24 19:21:43.33119+00
12	13	15	UNDER_POLICY	2026-11-24 19:21:43.333556+00
13	13	16	CONTACT_PHONE	2026-11-24 19:21:43.33535+00
14	13	17	CONTACT_ADDRESS	2026-11-24 19:21:43.337152+00
15	13	18	INVOLVES_VEHICLE	2026-11-24 19:21:43.33892+00
16	13	19	SERVICED_BY	2026-11-24 19:21:43.340683+00
17	20	21	FILED_BY	2026-11-24 19:21:43.778776+00
18	20	22	UNDER_POLICY	2026-11-24 19:21:43.78251+00
19	20	23	CONTACT_PHONE	2026-11-24 19:21:43.78486+00
20	20	24	CONTACT_ADDRESS	2026-11-24 19:21:43.786666+00
21	20	25	SERVICED_BY	2026-11-24 19:21:43.788477+00
22	26	27	FILED_BY	2026-11-24 19:21:43.824772+00
23	26	28	UNDER_POLICY	2026-11-24 19:21:43.827211+00
24	26	29	CONTACT_PHONE	2026-11-24 19:21:43.829+00
25	26	30	CONTACT_ADDRESS	2026-11-24 19:21:43.830842+00
26	26	31	INVOLVES_VEHICLE	2026-11-24 19:21:43.832596+00
27	26	32	SERVICED_BY	2026-11-24 19:21:43.834375+00
28	33	34	FILED_BY	2026-11-24 19:21:44.18582+00
29	33	35	UNDER_POLICY	2026-11-24 19:21:44.188175+00
30	33	36	CONTACT_PHONE	2026-11-24 19:21:44.19+00
31	33	37	CONTACT_ADDRESS	2026-11-24 19:21:44.191822+00
32	33	38	SERVICED_BY	2026-11-24 19:21:44.193617+00
33	39	40	FILED_BY	2026-11-24 19:21:44.51988+00
34	39	41	UNDER_POLICY	2026-11-24 19:21:44.522179+00
35	39	42	CONTACT_PHONE	2026-11-24 19:21:44.523946+00
36	39	43	CONTACT_ADDRESS	2026-11-24 19:21:44.525716+00
37	39	44	SERVICED_BY	2026-11-24 19:21:44.527478+00
38	45	46	FILED_BY	2026-11-24 19:21:44.56477+00
39	45	47	UNDER_POLICY	2026-11-24 19:21:44.567064+00
40	45	48	CONTACT_PHONE	2026-11-24 19:21:44.568865+00
41	45	49	CONTACT_ADDRESS	2026-11-24 19:21:44.570632+00
42	45	50	INVOLVES_VEHICLE	2026-11-24 19:21:44.572412+00
43	45	51	SERVICED_BY	2026-11-24 19:21:44.574219+00
44	52	53	FILED_BY	2026-11-24 19:21:44.605063+00
45	52	54	UNDER_POLICY	2026-11-24 19:21:44.607311+00
46	52	55	CONTACT_PHONE	2026-11-24 19:21:44.6091+00
47	52	56	CONTACT_ADDRESS	2026-11-24 19:21:44.610882+00
48	52	57	SERVICED_BY	2026-11-24 19:21:44.612641+00
49	58	59	FILED_BY	2026-11-24 19:21:44.647341+00
50	58	60	UNDER_POLICY	2026-11-24 19:21:44.649586+00
51	58	61	CONTACT_PHONE	2026-11-24 19:21:44.651361+00
52	58	62	CONTACT_ADDRESS	2026-11-24 19:21:44.653147+00
53	58	63	INVOLVES_VEHICLE	2026-11-24 19:21:44.654899+00
54	58	64	SERVICED_BY	2026-11-24 19:21:44.656636+00
55	65	66	FILED_BY	2026-11-24 19:21:44.697257+00
56	65	67	UNDER_POLICY	2026-11-24 19:21:44.699564+00
57	65	68	CONTACT_PHONE	2026-11-24 19:21:44.701354+00
58	65	69	CONTACT_ADDRESS	2026-11-24 19:21:44.703235+00
59	65	70	INVOLVES_VEHICLE	2026-11-24 19:21:44.705036+00
60	65	71	SERVICED_BY	2026-11-24 19:21:44.706823+00
61	72	73	FILED_BY	2026-11-24 19:21:44.737194+00
62	72	74	UNDER_POLICY	2026-11-24 19:21:44.739394+00
63	72	75	CONTACT_PHONE	2026-11-24 19:21:44.741182+00
64	72	76	CONTACT_ADDRESS	2026-11-24 19:21:44.742948+00
65	72	77	SERVICED_BY	2026-11-24 19:21:44.74471+00
66	78	79	FILED_BY	2026-11-24 19:21:44.772752+00
67	78	80	UNDER_POLICY	2026-11-24 19:21:44.774944+00
68	78	81	CONTACT_PHONE	2026-11-24 19:21:44.776829+00
69	78	82	CONTACT_ADDRESS	2026-11-24 19:21:44.778575+00
70	78	44	SERVICED_BY	2026-11-24 19:21:44.779939+00
71	83	84	FILED_BY	2026-11-24 19:21:44.810241+00
72	83	85	UNDER_POLICY	2026-11-24 19:21:44.812479+00
73	83	86	CONTACT_PHONE	2026-11-24 19:21:44.814287+00
74	83	87	CONTACT_ADDRESS	2026-11-24 19:21:44.816084+00
75	83	57	SERVICED_BY	2026-11-24 19:21:44.817442+00
76	88	89	FILED_BY	2026-11-24 19:21:44.841421+00
77	88	90	UNDER_POLICY	2026-11-24 19:21:44.843781+00
78	88	91	CONTACT_PHONE	2026-11-24 19:21:44.845613+00
79	88	92	CONTACT_ADDRESS	2026-11-24 19:21:44.847425+00
80	93	94	FILED_BY	2026-11-24 19:21:45.252146+00
81	93	95	UNDER_POLICY	2026-11-24 19:21:45.254345+00
82	93	96	CONTACT_PHONE	2026-11-24 19:21:45.256129+00
83	93	97	CONTACT_ADDRESS	2026-11-24 19:21:45.257875+00
84	93	98	INVOLVES_VEHICLE	2026-11-24 19:21:45.259623+00
85	93	99	SERVICED_BY	2026-11-24 19:21:45.261454+00
86	100	101	FILED_BY	2026-11-24 19:21:45.301132+00
87	100	102	UNDER_POLICY	2026-11-24 19:21:45.30335+00
88	100	103	CONTACT_PHONE	2026-11-24 19:21:45.305207+00
89	100	104	CONTACT_ADDRESS	2026-11-24 19:21:45.306986+00
90	100	105	INVOLVES_VEHICLE	2026-11-24 19:21:45.308919+00
91	100	106	SERVICED_BY	2026-11-24 19:21:45.31067+00
92	107	108	FILED_BY	2026-11-24 19:21:45.341269+00
93	107	109	UNDER_POLICY	2026-11-24 19:21:45.343479+00
94	107	110	CONTACT_PHONE	2026-11-24 19:21:45.345301+00
95	107	111	CONTACT_ADDRESS	2026-11-24 19:21:45.347107+00
96	107	44	SERVICED_BY	2026-11-24 19:21:45.348444+00
97	112	113	FILED_BY	2026-11-24 19:21:45.384431+00
98	112	114	UNDER_POLICY	2026-11-24 19:21:45.386643+00
99	112	115	CONTACT_PHONE	2026-11-24 19:21:45.388418+00
100	112	116	CONTACT_ADDRESS	2026-11-24 19:21:45.390196+00
101	112	117	INVOLVES_VEHICLE	2026-11-24 19:21:45.39195+00
102	112	118	SERVICED_BY	2026-11-24 19:21:45.393715+00
103	119	120	FILED_BY	2026-11-24 19:21:45.424695+00
104	119	121	UNDER_POLICY	2026-11-24 19:21:45.426938+00
105	119	122	CONTACT_PHONE	2026-11-24 19:21:45.428698+00
106	119	123	CONTACT_ADDRESS	2026-11-24 19:21:45.430455+00
107	119	124	SERVICED_BY	2026-11-24 19:21:45.432229+00
108	125	126	FILED_BY	2026-11-24 19:21:45.890152+00
109	125	127	UNDER_POLICY	2026-11-24 19:21:45.892416+00
110	125	128	CONTACT_PHONE	2026-11-24 19:21:45.894235+00
111	125	129	CONTACT_ADDRESS	2026-11-24 19:21:45.896007+00
112	125	130	INVOLVES_VEHICLE	2026-11-24 19:21:45.897782+00
113	125	131	SERVICED_BY	2026-11-24 19:21:45.899536+00
114	132	133	FILED_BY	2026-11-24 19:21:45.942494+00
115	132	134	UNDER_POLICY	2026-11-24 19:21:45.944707+00
116	132	135	CONTACT_PHONE	2026-11-24 19:21:45.946494+00
117	132	136	CONTACT_ADDRESS	2026-11-24 19:21:45.948283+00
118	132	137	INVOLVES_VEHICLE	2026-11-24 19:21:45.950042+00
119	132	138	SERVICED_BY	2026-11-24 19:21:45.951851+00
120	139	140	FILED_BY	2026-11-24 19:21:45.983895+00
121	139	141	UNDER_POLICY	2026-11-24 19:21:45.98613+00
122	139	142	CONTACT_PHONE	2026-11-24 19:21:45.987912+00
123	139	143	CONTACT_ADDRESS	2026-11-24 19:21:45.989723+00
124	139	144	SERVICED_BY	2026-11-24 19:21:45.991535+00
125	145	146	FILED_BY	2026-11-24 19:21:46.060488+00
126	145	147	UNDER_POLICY	2026-11-24 19:21:46.06269+00
127	145	148	CONTACT_PHONE	2026-11-24 19:21:46.064612+00
128	145	149	CONTACT_ADDRESS	2026-11-24 19:21:46.066401+00
129	145	150	INVOLVES_VEHICLE	2026-11-24 19:21:46.068205+00
130	145	151	SERVICED_BY	2026-11-24 19:21:46.069969+00
131	152	153	FILED_BY	2026-11-24 19:21:46.102154+00
132	152	154	UNDER_POLICY	2026-11-24 19:21:46.104351+00
133	152	155	CONTACT_PHONE	2026-11-24 19:21:46.106149+00
134	152	156	CONTACT_ADDRESS	2026-11-24 19:21:46.107928+00
135	152	157	SERVICED_BY	2026-11-24 19:21:46.109692+00
136	158	159	FILED_BY	2026-11-24 19:21:46.137959+00
137	158	160	UNDER_POLICY	2026-11-24 19:21:46.140187+00
138	158	161	CONTACT_PHONE	2026-11-24 19:21:46.141953+00
139	158	162	CONTACT_ADDRESS	2026-11-24 19:21:46.143777+00
140	158	57	SERVICED_BY	2026-11-24 19:21:46.145117+00
141	163	164	FILED_BY	2026-11-24 19:21:46.181129+00
142	163	165	UNDER_POLICY	2026-11-24 19:21:46.183353+00
143	163	166	CONTACT_PHONE	2026-11-24 19:21:46.185152+00
144	163	167	CONTACT_ADDRESS	2026-11-24 19:21:46.18692+00
145	163	168	INVOLVES_VEHICLE	2026-11-24 19:21:46.188677+00
146	163	169	SERVICED_BY	2026-11-24 19:21:46.190443+00
147	170	171	FILED_BY	2026-11-24 19:21:46.230675+00
148	170	172	UNDER_POLICY	2026-11-24 19:21:46.232916+00
149	170	173	CONTACT_PHONE	2026-11-24 19:21:46.234674+00
150	170	174	CONTACT_ADDRESS	2026-11-24 19:21:46.236436+00
151	170	175	INVOLVES_VEHICLE	2026-11-24 19:21:46.238215+00
152	170	32	SERVICED_BY	2026-11-24 19:21:46.239565+00
153	176	177	FILED_BY	2026-11-24 19:21:46.272706+00
154	176	178	UNDER_POLICY	2026-11-24 19:21:46.274934+00
155	176	179	CONTACT_PHONE	2026-11-24 19:21:46.276695+00
156	176	180	CONTACT_ADDRESS	2026-11-24 19:21:46.278455+00
157	176	44	SERVICED_BY	2026-11-24 19:21:46.279928+00
158	181	182	FILED_BY	2026-11-24 19:21:46.31649+00
159	181	183	UNDER_POLICY	2026-11-24 19:21:46.318681+00
160	181	184	CONTACT_PHONE	2026-11-24 19:21:46.320441+00
161	181	185	CONTACT_ADDRESS	2026-11-24 19:21:46.322201+00
162	181	186	INVOLVES_VEHICLE	2026-11-24 19:21:46.323948+00
163	181	187	SERVICED_BY	2026-11-24 19:21:46.325754+00
164	188	189	FILED_BY	2026-11-24 19:21:46.364534+00
165	188	190	UNDER_POLICY	2026-11-24 19:21:46.366778+00
166	188	191	CONTACT_PHONE	2026-11-24 19:21:46.368548+00
167	188	192	CONTACT_ADDRESS	2026-11-24 19:21:46.370371+00
168	188	193	INVOLVES_VEHICLE	2026-11-24 19:21:46.372202+00
169	188	194	SERVICED_BY	2026-11-24 19:21:46.373981+00
170	195	196	FILED_BY	2026-11-24 19:21:46.412134+00
171	195	197	UNDER_POLICY	2026-11-24 19:21:46.414354+00
172	195	198	CONTACT_PHONE	2026-11-24 19:21:46.416155+00
173	195	199	CONTACT_ADDRESS	2026-11-24 19:21:46.417951+00
174	195	200	INVOLVES_VEHICLE	2026-11-24 19:21:46.41971+00
175	195	106	SERVICED_BY	2026-11-24 19:21:46.421061+00
176	201	202	FILED_BY	2026-11-24 19:21:46.458318+00
177	201	203	UNDER_POLICY	2026-11-24 19:21:46.460548+00
178	201	204	CONTACT_PHONE	2026-11-24 19:21:46.462347+00
179	201	205	CONTACT_ADDRESS	2026-11-24 19:21:46.464145+00
180	201	6	SERVICED_BY	2026-11-24 19:21:46.4655+00
181	206	207	FILED_BY	2026-11-24 19:21:46.495187+00
182	206	208	UNDER_POLICY	2026-11-24 19:21:46.49739+00
183	206	209	CONTACT_PHONE	2026-11-24 19:21:46.499279+00
184	206	210	CONTACT_ADDRESS	2026-11-24 19:21:46.501053+00
185	206	211	SERVICED_BY	2026-11-24 19:21:46.502852+00
186	212	213	FILED_BY	2026-11-24 19:21:47.039703+00
187	212	214	UNDER_POLICY	2026-11-24 19:21:47.042005+00
188	212	215	CONTACT_PHONE	2026-11-24 19:21:47.043825+00
189	212	216	CONTACT_ADDRESS	2026-11-24 19:21:47.045598+00
190	212	38	SERVICED_BY	2026-11-24 19:21:47.046983+00
191	217	218	FILED_BY	2026-11-24 19:21:47.079549+00
192	217	219	UNDER_POLICY	2026-11-24 19:21:47.081821+00
193	217	220	CONTACT_PHONE	2026-11-24 19:21:47.083592+00
194	217	221	CONTACT_ADDRESS	2026-11-24 19:21:47.085369+00
195	217	77	SERVICED_BY	2026-11-24 19:21:47.086766+00
196	222	223	FILED_BY	2026-11-24 19:21:47.127691+00
197	222	224	UNDER_POLICY	2026-11-24 19:21:47.130591+00
198	222	225	CONTACT_PHONE	2026-11-24 19:21:47.133002+00
199	222	226	CONTACT_ADDRESS	2026-11-24 19:21:47.135263+00
200	222	227	INVOLVES_VEHICLE	2026-11-24 19:21:47.139201+00
201	222	64	SERVICED_BY	2026-11-24 19:21:47.142052+00
202	228	229	FILED_BY	2026-11-24 19:21:47.194824+00
203	228	230	UNDER_POLICY	2026-11-24 19:21:47.197772+00
204	228	231	CONTACT_PHONE	2026-11-24 19:21:47.200196+00
205	228	232	CONTACT_ADDRESS	2026-11-24 19:21:47.202657+00
206	228	233	INVOLVES_VEHICLE	2026-11-24 19:21:47.205242+00
207	228	234	SERVICED_BY	2026-11-24 19:21:47.207644+00
208	235	236	FILED_BY	2026-11-24 19:21:47.251777+00
209	235	237	UNDER_POLICY	2026-11-24 19:21:47.254034+00
210	235	238	CONTACT_PHONE	2026-11-24 19:21:47.255837+00
211	235	239	CONTACT_ADDRESS	2026-11-24 19:21:47.25759+00
212	235	240	SERVICED_BY	2026-11-24 19:21:47.259374+00
213	241	242	FILED_BY	2026-11-24 19:21:47.288867+00
214	241	243	UNDER_POLICY	2026-11-24 19:21:47.291059+00
215	241	238	CONTACT_PHONE	2026-11-24 19:21:47.292432+00
216	241	244	CONTACT_ADDRESS	2026-11-24 19:21:47.294232+00
217	241	240	SERVICED_BY	2026-11-24 19:21:47.29558+00
218	245	246	FILED_BY	2026-11-24 19:21:47.650253+00
219	245	247	UNDER_POLICY	2026-11-24 19:21:47.652513+00
220	245	248	CONTACT_PHONE	2026-11-24 19:21:47.654364+00
221	245	249	CONTACT_ADDRESS	2026-11-24 19:21:47.65618+00
222	245	250	SERVICED_BY	2026-11-24 19:21:47.657938+00
223	251	252	FILED_BY	2026-11-24 19:21:47.700255+00
224	251	253	UNDER_POLICY	2026-11-24 19:21:47.702622+00
225	251	254	CONTACT_PHONE	2026-11-24 19:21:47.70442+00
226	251	255	CONTACT_ADDRESS	2026-11-24 19:21:47.706238+00
227	251	256	INVOLVES_VEHICLE	2026-11-24 19:21:47.708057+00
228	251	32	SERVICED_BY	2026-11-24 19:21:47.709443+00
229	257	258	FILED_BY	2026-11-24 19:21:47.749846+00
230	257	259	UNDER_POLICY	2026-11-24 19:21:47.752127+00
231	257	260	CONTACT_PHONE	2026-11-24 19:21:47.753906+00
232	257	261	CONTACT_ADDRESS	2026-11-24 19:21:47.755685+00
233	257	262	INVOLVES_VEHICLE	2026-11-24 19:21:47.757446+00
234	257	263	SERVICED_BY	2026-11-24 19:21:47.75923+00
235	264	265	FILED_BY	2026-11-24 19:21:47.793871+00
236	264	266	UNDER_POLICY	2026-11-24 19:21:47.79618+00
237	264	267	CONTACT_PHONE	2026-11-24 19:21:47.797975+00
238	264	268	CONTACT_ADDRESS	2026-11-24 19:21:47.799772+00
239	264	44	SERVICED_BY	2026-11-24 19:21:47.801123+00
240	269	270	FILED_BY	2026-11-24 19:21:48.206638+00
241	269	271	UNDER_POLICY	2026-11-24 19:21:48.20897+00
242	269	238	CONTACT_PHONE	2026-11-24 19:21:48.210342+00
243	269	272	CONTACT_ADDRESS	2026-11-24 19:21:48.212125+00
244	269	240	SERVICED_BY	2026-11-24 19:21:48.213447+00
245	273	274	FILED_BY	2026-11-24 19:21:48.591871+00
246	273	275	UNDER_POLICY	2026-11-24 19:21:48.594098+00
247	273	276	CONTACT_PHONE	2026-11-24 19:21:48.595882+00
248	273	277	CONTACT_ADDRESS	2026-11-24 19:21:48.597625+00
249	273	278	SERVICED_BY	2026-11-24 19:21:48.599431+00
250	279	101	FILED_BY	2026-11-24 19:21:48.637666+00
251	279	280	UNDER_POLICY	2026-11-24 19:21:48.63991+00
252	279	103	CONTACT_PHONE	2026-11-24 19:21:48.641377+00
253	279	104	CONTACT_ADDRESS	2026-11-24 19:21:48.642832+00
254	279	105	INVOLVES_VEHICLE	2026-11-24 19:21:48.644223+00
255	279	187	SERVICED_BY	2026-11-24 19:21:48.645578+00
256	281	282	FILED_BY	2026-11-24 19:21:48.690568+00
257	281	283	UNDER_POLICY	2026-11-24 19:21:48.692822+00
258	281	284	CONTACT_PHONE	2026-11-24 19:21:48.694571+00
259	281	285	CONTACT_ADDRESS	2026-11-24 19:21:48.696376+00
260	281	286	INVOLVES_VEHICLE	2026-11-24 19:21:48.698148+00
261	281	71	SERVICED_BY	2026-11-24 19:21:48.699492+00
262	287	288	FILED_BY	2026-11-24 19:21:48.924395+00
263	287	289	UNDER_POLICY	2026-11-24 19:21:48.926675+00
264	287	290	CONTACT_PHONE	2026-11-24 19:21:48.928477+00
265	287	291	CONTACT_ADDRESS	2026-11-24 19:21:48.930266+00
266	287	292	INVOLVES_VEHICLE	2026-11-24 19:21:48.932029+00
267	287	169	SERVICED_BY	2026-11-24 19:21:48.933382+00
268	293	294	FILED_BY	2026-11-24 19:21:49.170849+00
269	293	295	UNDER_POLICY	2026-11-24 19:21:49.173131+00
270	293	296	CONTACT_PHONE	2026-11-24 19:21:49.174907+00
271	293	297	CONTACT_ADDRESS	2026-11-24 19:21:49.176758+00
272	293	298	INVOLVES_VEHICLE	2026-11-24 19:21:49.1785+00
273	293	299	SERVICED_BY	2026-11-24 19:21:49.180294+00
274	293	300	INVOLVES_VEHICLE	2026-11-24 19:21:49.182046+00
275	301	302	FILED_BY	2026-11-24 19:21:49.564446+00
276	301	303	UNDER_POLICY	2026-11-24 19:21:49.566753+00
277	301	304	CONTACT_PHONE	2026-11-24 19:21:49.568538+00
278	301	305	CONTACT_ADDRESS	2026-11-24 19:21:49.570328+00
279	301	306	INVOLVES_VEHICLE	2026-11-24 19:21:49.5721+00
280	301	307	SERVICED_BY	2026-11-24 19:21:49.573862+00
281	308	309	FILED_BY	2026-11-24 19:21:49.616835+00
282	308	310	UNDER_POLICY	2026-11-24 19:21:49.619083+00
283	308	311	CONTACT_PHONE	2026-11-24 19:21:49.620903+00
284	308	312	CONTACT_ADDRESS	2026-11-24 19:21:49.622681+00
285	308	313	INVOLVES_VEHICLE	2026-11-24 19:21:49.624433+00
286	308	99	SERVICED_BY	2026-11-24 19:21:49.625805+00
287	314	315	FILED_BY	2026-11-24 19:21:50.018312+00
288	314	316	UNDER_POLICY	2026-11-24 19:21:50.020529+00
289	314	317	CONTACT_PHONE	2026-11-24 19:21:50.022307+00
290	314	318	CONTACT_ADDRESS	2026-11-24 19:21:50.024129+00
291	314	233	INVOLVES_VEHICLE	2026-11-24 19:21:50.025468+00
292	314	71	SERVICED_BY	2026-11-24 19:21:50.026844+00
293	319	320	FILED_BY	2026-11-24 19:21:50.364225+00
294	319	321	UNDER_POLICY	2026-11-24 19:21:50.366464+00
295	319	322	CONTACT_PHONE	2026-11-24 19:21:50.368275+00
296	319	323	CONTACT_ADDRESS	2026-11-24 19:21:50.370095+00
297	319	324	INVOLVES_VEHICLE	2026-11-24 19:21:50.371858+00
298	319	194	SERVICED_BY	2026-11-24 19:21:50.373223+00
299	325	326	FILED_BY	2026-11-24 19:21:50.414673+00
300	325	327	UNDER_POLICY	2026-11-24 19:21:50.416964+00
301	325	328	CONTACT_PHONE	2026-11-24 19:21:50.418773+00
302	325	329	CONTACT_ADDRESS	2026-11-24 19:21:50.420612+00
303	325	330	INVOLVES_VEHICLE	2026-11-24 19:21:50.422381+00
304	325	151	SERVICED_BY	2026-11-24 19:21:50.423768+00
305	331	332	FILED_BY	2026-11-24 19:21:50.458394+00
306	331	333	UNDER_POLICY	2026-11-24 19:21:50.460647+00
307	331	334	CONTACT_PHONE	2026-11-24 19:21:50.462441+00
308	331	335	CONTACT_ADDRESS	2026-11-24 19:21:50.464257+00
309	331	157	SERVICED_BY	2026-11-24 19:21:50.465617+00
310	336	337	FILED_BY	2026-11-24 19:21:51.001078+00
311	336	338	UNDER_POLICY	2026-11-24 19:21:51.003313+00
312	336	339	CONTACT_PHONE	2026-11-24 19:21:51.00514+00
313	336	340	CONTACT_ADDRESS	2026-11-24 19:21:51.006922+00
314	336	341	INVOLVES_VEHICLE	2026-11-24 19:21:51.008693+00
315	336	342	SERVICED_BY	2026-11-24 19:21:51.01045+00
316	343	344	FILED_BY	2026-11-24 19:21:51.047375+00
317	343	345	UNDER_POLICY	2026-11-24 19:21:51.04977+00
318	343	346	CONTACT_PHONE	2026-11-24 19:21:51.051563+00
319	343	347	CONTACT_ADDRESS	2026-11-24 19:21:51.05338+00
320	343	348	SERVICED_BY	2026-11-24 19:21:51.055186+00
321	349	350	FILED_BY	2026-11-24 19:21:51.08914+00
322	349	351	UNDER_POLICY	2026-11-24 19:21:51.09149+00
323	349	352	CONTACT_PHONE	2026-11-24 19:21:51.093348+00
324	349	353	CONTACT_ADDRESS	2026-11-24 19:21:51.095185+00
325	349	44	SERVICED_BY	2026-11-24 19:21:51.096569+00
326	354	355	FILED_BY	2026-11-24 19:21:51.141864+00
327	354	356	UNDER_POLICY	2026-11-24 19:21:51.144176+00
328	354	357	CONTACT_PHONE	2026-11-24 19:21:51.146021+00
329	354	358	CONTACT_ADDRESS	2026-11-24 19:21:51.147834+00
330	354	359	INVOLVES_VEHICLE	2026-11-24 19:21:51.149596+00
331	354	360	SERVICED_BY	2026-11-24 19:21:51.151392+00
332	361	362	FILED_BY	2026-11-24 19:21:51.19324+00
333	361	363	UNDER_POLICY	2026-11-24 19:21:51.19555+00
334	361	364	CONTACT_PHONE	2026-11-24 19:21:51.197394+00
335	361	365	CONTACT_ADDRESS	2026-11-24 19:21:51.199223+00
336	361	366	INVOLVES_VEHICLE	2026-11-24 19:21:51.201025+00
337	361	367	SERVICED_BY	2026-11-24 19:21:51.202852+00
338	368	369	FILED_BY	2026-11-24 19:21:51.245633+00
339	368	370	UNDER_POLICY	2026-11-24 19:21:51.248022+00
340	368	371	CONTACT_PHONE	2026-11-24 19:21:51.249907+00
341	368	372	CONTACT_ADDRESS	2026-11-24 19:21:51.251719+00
342	368	373	INVOLVES_VEHICLE	2026-11-24 19:21:51.253514+00
343	368	374	SERVICED_BY	2026-11-24 19:21:51.255311+00
344	375	376	FILED_BY	2026-11-24 19:21:51.290397+00
345	375	377	UNDER_POLICY	2026-11-24 19:21:51.292653+00
346	375	378	CONTACT_PHONE	2026-11-24 19:21:51.294442+00
347	375	379	CONTACT_ADDRESS	2026-11-24 19:21:51.296255+00
348	375	211	SERVICED_BY	2026-11-24 19:21:51.297654+00
349	380	381	FILED_BY	2026-11-24 19:21:51.336816+00
350	380	382	UNDER_POLICY	2026-11-24 19:21:51.339049+00
351	380	383	CONTACT_PHONE	2026-11-24 19:21:51.340849+00
352	380	384	CONTACT_ADDRESS	2026-11-24 19:21:51.342665+00
353	380	385	INVOLVES_VEHICLE	2026-11-24 19:21:51.34441+00
354	380	234	SERVICED_BY	2026-11-24 19:21:51.345795+00
355	386	387	FILED_BY	2026-11-24 19:21:51.381485+00
356	386	388	UNDER_POLICY	2026-11-24 19:21:51.38382+00
357	386	389	CONTACT_PHONE	2026-11-24 19:21:51.385588+00
358	386	390	CONTACT_ADDRESS	2026-11-24 19:21:51.387352+00
359	386	391	SERVICED_BY	2026-11-24 19:21:51.389131+00
360	392	393	FILED_BY	2026-11-24 19:21:51.429147+00
361	392	394	UNDER_POLICY	2026-11-24 19:21:51.431346+00
362	392	395	CONTACT_PHONE	2026-11-24 19:21:51.433145+00
363	392	396	CONTACT_ADDRESS	2026-11-24 19:21:51.434903+00
364	392	397	INVOLVES_VEHICLE	2026-11-24 19:21:51.436663+00
365	392	138	SERVICED_BY	2026-11-24 19:21:51.438008+00
366	398	399	FILED_BY	2026-11-24 19:21:51.479674+00
367	398	400	UNDER_POLICY	2026-11-24 19:21:51.481889+00
368	398	401	CONTACT_PHONE	2026-11-24 19:21:51.483657+00
369	398	402	CONTACT_ADDRESS	2026-11-24 19:21:51.485402+00
370	398	403	INVOLVES_VEHICLE	2026-11-24 19:21:51.487202+00
371	398	404	SERVICED_BY	2026-11-24 19:21:51.488944+00
372	405	406	FILED_BY	2026-11-24 19:21:51.522681+00
373	405	407	UNDER_POLICY	2026-11-24 19:21:51.524965+00
374	405	408	CONTACT_PHONE	2026-11-24 19:21:51.526879+00
375	405	409	CONTACT_ADDRESS	2026-11-24 19:21:51.52866+00
376	405	410	SERVICED_BY	2026-11-24 19:21:51.530443+00
377	411	412	FILED_BY	2026-11-24 19:21:51.568826+00
378	411	413	UNDER_POLICY	2026-11-24 19:21:51.571066+00
379	411	414	CONTACT_PHONE	2026-11-24 19:21:51.572859+00
380	411	415	CONTACT_ADDRESS	2026-11-24 19:21:51.574609+00
381	411	300	INVOLVES_VEHICLE	2026-11-24 19:21:51.575981+00
382	411	299	SERVICED_BY	2026-11-24 19:21:51.577333+00
383	416	417	FILED_BY	2026-11-24 19:21:51.936672+00
384	416	418	UNDER_POLICY	2026-11-24 19:21:51.938902+00
385	416	401	CONTACT_PHONE	2026-11-24 19:21:51.940266+00
386	416	419	CONTACT_ADDRESS	2026-11-24 19:21:51.942051+00
387	416	420	INVOLVES_VEHICLE	2026-11-24 19:21:51.943839+00
388	416	404	SERVICED_BY	2026-11-24 19:21:51.945188+00
389	421	422	FILED_BY	2026-11-24 19:21:52.420974+00
390	421	423	UNDER_POLICY	2026-11-24 19:21:52.423285+00
391	421	424	CONTACT_PHONE	2026-11-24 19:21:52.425172+00
392	421	425	CONTACT_ADDRESS	2026-11-24 19:21:52.426947+00
393	421	426	INVOLVES_VEHICLE	2026-11-24 19:21:52.428694+00
394	421	106	SERVICED_BY	2026-11-24 19:21:52.430057+00
395	427	428	FILED_BY	2026-11-24 19:21:52.478102+00
396	427	429	UNDER_POLICY	2026-11-24 19:21:52.480445+00
397	427	430	CONTACT_PHONE	2026-11-24 19:21:52.482323+00
398	427	431	CONTACT_ADDRESS	2026-11-24 19:21:52.484181+00
399	427	432	INVOLVES_VEHICLE	2026-11-24 19:21:52.485993+00
400	427	404	SERVICED_BY	2026-11-24 19:21:52.487388+00
401	433	434	FILED_BY	2026-11-24 19:21:52.830292+00
402	433	435	UNDER_POLICY	2026-11-24 19:21:52.832526+00
403	433	436	CONTACT_PHONE	2026-11-24 19:21:52.834319+00
404	433	437	CONTACT_ADDRESS	2026-11-24 19:21:52.836072+00
405	433	438	INVOLVES_VEHICLE	2026-11-24 19:21:52.837838+00
406	433	64	SERVICED_BY	2026-11-24 19:21:52.839185+00
407	439	440	FILED_BY	2026-11-24 19:21:53.345049+00
408	439	441	UNDER_POLICY	2026-11-24 19:21:53.348097+00
409	439	442	CONTACT_PHONE	2026-11-24 19:21:53.35098+00
410	439	443	CONTACT_ADDRESS	2026-11-24 19:21:53.353506+00
411	439	444	INVOLVES_VEHICLE	2026-11-24 19:21:53.356599+00
412	439	404	SERVICED_BY	2026-11-24 19:21:53.359083+00
413	445	446	FILED_BY	2026-11-24 19:21:53.801808+00
414	445	447	UNDER_POLICY	2026-11-24 19:21:53.80408+00
415	445	448	CONTACT_PHONE	2026-11-24 19:21:53.80589+00
416	445	449	CONTACT_ADDRESS	2026-11-24 19:21:53.807669+00
417	445	450	INVOLVES_VEHICLE	2026-11-24 19:21:53.809439+00
418	445	71	SERVICED_BY	2026-11-24 19:21:53.810832+00
419	451	452	FILED_BY	2026-11-24 19:21:53.855842+00
420	451	453	UNDER_POLICY	2026-11-24 19:21:53.858106+00
421	451	454	CONTACT_PHONE	2026-11-24 19:21:53.85988+00
422	451	455	CONTACT_ADDRESS	2026-11-24 19:21:53.861645+00
423	451	456	INVOLVES_VEHICLE	2026-11-24 19:21:53.863509+00
424	451	457	SERVICED_BY	2026-11-24 19:21:53.865287+00
425	458	459	FILED_BY	2026-11-24 19:21:54.483213+00
426	458	460	UNDER_POLICY	2026-11-24 19:21:54.485442+00
427	458	461	CONTACT_PHONE	2026-11-24 19:21:54.487228+00
428	458	462	CONTACT_ADDRESS	2026-11-24 19:21:54.489005+00
429	463	464	FILED_BY	2026-11-24 19:21:54.82635+00
430	463	465	UNDER_POLICY	2026-11-24 19:21:54.828777+00
431	463	466	CONTACT_PHONE	2026-11-24 19:21:54.830613+00
432	463	467	CONTACT_ADDRESS	2026-11-24 19:21:54.832479+00
433	463	468	SERVICED_BY	2026-11-24 19:21:54.8379+00
434	469	470	FILED_BY	2026-11-24 19:21:54.873193+00
435	469	471	UNDER_POLICY	2026-11-24 19:21:54.875669+00
436	469	472	CONTACT_PHONE	2026-11-24 19:21:54.877511+00
437	469	473	CONTACT_ADDRESS	2026-11-24 19:21:54.879375+00
438	469	157	SERVICED_BY	2026-11-24 19:21:54.880837+00
439	474	475	FILED_BY	2026-11-24 19:21:54.918829+00
440	474	476	UNDER_POLICY	2026-11-24 19:21:54.921195+00
441	474	477	CONTACT_PHONE	2026-11-24 19:21:54.923067+00
442	474	478	CONTACT_ADDRESS	2026-11-24 19:21:54.924932+00
443	474	479	INVOLVES_VEHICLE	2026-11-24 19:21:54.92678+00
444	474	480	SERVICED_BY	2026-11-24 19:21:54.928672+00
445	481	482	FILED_BY	2026-11-24 19:21:55.31481+00
446	481	483	UNDER_POLICY	2026-11-24 19:21:55.317062+00
447	481	484	CONTACT_PHONE	2026-11-24 19:21:55.318842+00
448	481	485	CONTACT_ADDRESS	2026-11-24 19:21:55.320573+00
449	481	486	INVOLVES_VEHICLE	2026-11-24 19:21:55.322346+00
450	481	51	SERVICED_BY	2026-11-24 19:21:55.323699+00
451	487	488	FILED_BY	2026-11-24 19:21:55.774848+00
452	487	489	UNDER_POLICY	2026-11-24 19:21:55.777082+00
453	487	490	CONTACT_PHONE	2026-11-24 19:21:55.77889+00
454	487	491	CONTACT_ADDRESS	2026-11-24 19:21:55.780688+00
455	487	492	INVOLVES_VEHICLE	2026-11-24 19:21:55.782461+00
456	487	131	SERVICED_BY	2026-11-24 19:21:55.783852+00
457	493	494	FILED_BY	2026-11-24 19:21:56.216268+00
458	493	495	UNDER_POLICY	2026-11-24 19:21:56.218515+00
459	493	496	CONTACT_PHONE	2026-11-24 19:21:56.220303+00
460	493	497	CONTACT_ADDRESS	2026-11-24 19:21:56.222072+00
461	493	498	INVOLVES_VEHICLE	2026-11-24 19:21:56.223881+00
462	493	19	SERVICED_BY	2026-11-24 19:21:56.225297+00
463	499	500	FILED_BY	2026-11-24 19:21:56.263809+00
464	499	501	UNDER_POLICY	2026-11-24 19:21:56.266055+00
465	499	502	CONTACT_PHONE	2026-11-24 19:21:56.267878+00
466	499	277	CONTACT_ADDRESS	2026-11-24 19:21:56.269228+00
467	499	503	SERVICED_BY	2026-11-24 19:21:56.271014+00
468	504	14	FILED_BY	2026-11-25 02:37:15.27032+00
469	504	15	UNDER_POLICY	2026-11-25 02:37:15.272792+00
470	504	16	CONTACT_PHONE	2026-11-25 02:37:15.274482+00
471	504	17	CONTACT_ADDRESS	2026-11-25 02:37:15.276321+00
472	504	19	SERVICED_BY	2026-11-25 02:37:15.278199+00
473	504	18	INVOLVES_VEHICLE	2026-11-25 02:37:15.279978+00
474	505	294	FILED_BY	2026-11-25 06:08:10.613997+00
475	505	295	UNDER_POLICY	2026-11-25 06:08:10.616325+00
476	505	296	CONTACT_PHONE	2026-11-25 06:08:10.617977+00
477	505	297	CONTACT_ADDRESS	2026-11-25 06:08:10.6196+00
478	506	294	FILED_BY	2026-11-27 02:48:19.751779+00
479	506	295	UNDER_POLICY	2026-11-27 02:48:19.754813+00
480	506	296	CONTACT_PHONE	2026-11-27 02:48:19.75941+00
481	506	297	CONTACT_ADDRESS	2026-11-27 02:48:19.761879+00
482	506	507	INVOLVES_VEHICLE	2026-11-27 02:48:19.764856+00
\.


--
-- Data for Name: graph_nodes; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.graph_nodes (node_id, node_type, node_key, label) FROM stdin;
1	CLAIM	CLM-2025-00001	CLM-2025-00001
2	CLAIMANT	C041	Mohit Deshpande
3	POLICY	NW/HLT/2025/000041	NW/HLT/2025/000041
4	PHONE	5551383216	phone ••3216
5	ADDRESS	house no 717 rohini sector 9 new delhi 110085	address (masked)
6	PROVIDER	lotusgrove multispeciality hospital	Lotusgrove Multispeciality Hospital
7	CLAIM	CLM-2025-00002	CLM-2025-00002
8	CLAIMANT	C028	Gaurav Sharma
9	POLICY	NW/HLT/2025/000028	NW/HLT/2025/000028
10	PHONE	5546864179	phone ••4179
11	ADDRESS	house no 488 dlf phase 3 gurugram 122002	address (masked)
12	PROVIDER	fairhaven multispeciality hospital	Fairhaven Multispeciality Hospital
13	CLAIM	CLM-2025-00003	CLM-2025-00003
14	CLAIMANT	C057	Deepak Singh
15	POLICY	NW/MTR/2025/000058	NW/MTR/2025/000058
16	PHONE	5554132403	phone ••2403
17	ADDRESS	house no 836 dwarka sector 12 new delhi 110078	address (masked)
18	VEHICLE	dl9czv9480	DL 9C ZV 9480
19	PROVIDER	arclight car clinic	Arclight Car Clinic
20	CLAIM	CLM-2025-00004	CLM-2025-00004
21	CLAIMANT	C042	Kunal Verma
22	POLICY	NW/HLT/2024/000042	NW/HLT/2024/000042
23	PHONE	5548269372	phone ••9372
24	ADDRESS	house no 44 sector 62 noida 201309	address (masked)
25	PROVIDER	brightwell medical centre	Brightwell Medical Centre
26	CLAIM	CLM-2025-00005	CLM-2025-00005
27	CLAIMANT	C055	Vikram Rao
28	POLICY	NW/MTR/2025/000056	NW/MTR/2025/000056
29	PHONE	5547369424	phone ••9424
30	ADDRESS	house no 22 dlf phase 3 gurugram 122002	address (masked)
31	VEHICLE	hr26zy8612	HR 26 ZY 8612
32	PROVIDER	juniper auto repairs	Juniper Auto Repairs
33	CLAIM	CLM-2025-00006	CLM-2025-00006
34	CLAIMANT	C075	Mohit Sethi
35	POLICY	NW/HLT/2024/000076	NW/HLT/2024/000076
36	PHONE	5516033224	phone ••3224
37	ADDRESS	house no 494 sector 15 faridabad 121007	address (masked)
38	PROVIDER	hollyfield medical centre	Hollyfield Medical Centre
39	CLAIM	CLM-2025-00007	CLM-2025-00007
40	CLAIMANT	C043	Vivaan Patel
41	POLICY	NW/PRP/2024/000043	NW/PRP/2024/000043
42	PHONE	5562341494	phone ••1494
43	ADDRESS	house no 50 rohini sector 9 new delhi 110085	address (masked)
44	PROVIDER	brickfield home repairs	Brickfield Home Repairs
45	CLAIM	CLM-2025-00008	CLM-2025-00008
46	CLAIMANT	C064	Aditya Bhatt
47	POLICY	NW/MTR/2024/000065	NW/MTR/2024/000065
48	PHONE	5574289994	phone ••9994
49	ADDRESS	house no 835 koramangala bengaluru 560034	address (masked)
50	VEHICLE	ka01zy8285	KA 01 ZY 8285
51	PROVIDER	kestrel car clinic	Kestrel Car Clinic
52	CLAIM	CLM-2025-00009	CLM-2025-00009
53	CLAIMANT	C051	Harpreet Chauhan
54	POLICY	NW/HLT/2025/000051	NW/HLT/2025/000051
55	PHONE	5583673506	phone ••3506
56	ADDRESS	house no 83 andheri west mumbai 400058	address (masked)
57	PROVIDER	sunvale medical centre	Sunvale Medical Centre
58	CLAIM	CLM-2025-00010	CLM-2025-00010
59	CLAIMANT	C006	Pooja Bose
60	POLICY	NW/MTR/2024/000006	NW/MTR/2024/000006
61	PHONE	5593469760	phone ••9760
62	ADDRESS	house no 610 sector 62 noida 201309	address (masked)
63	VEHICLE	up16zy7603	UP 16 ZY 7603
64	PROVIDER	juniper motor works	Juniper Motor Works
65	CLAIM	CLM-2025-00011	CLM-2025-00011
66	CLAIMANT	C009	Arjun Khan
67	POLICY	NW/MTR/2025/000009	NW/MTR/2025/000009
68	PHONE	5578932384	phone ••2384
69	ADDRESS	house no 733 powai mumbai 400076	address (masked)
70	VEHICLE	mh03zx6628	MH 03 ZX 6628
71	PROVIDER	ambergate car clinic	Ambergate Car Clinic
72	CLAIM	CLM-2025-00012	CLM-2025-00012
73	CLAIMANT	C029	Imran Verma
74	POLICY	NW/HLT/2025/000029	NW/HLT/2025/000029
75	PHONE	5582558119	phone ••8119
76	ADDRESS	house no 644 sector 62 noida 201309	address (masked)
77	PROVIDER	greenmeadow multispeciality hospital	Greenmeadow Multispeciality Hospital
78	CLAIM	CLM-2025-00013	CLM-2025-00013
79	CLAIMANT	C049	Lakshmi Sethi
80	POLICY	NW/PRP/2024/000049	NW/PRP/2024/000049
81	PHONE	5564817150	phone ••7150
82	ADDRESS	house no 851 lajpat nagar new delhi 110024	address (masked)
83	CLAIM	CLM-2025-00014	CLM-2025-00014
84	CLAIMANT	C037	Varun Pillai
85	POLICY	NW/HLT/2025/000037	NW/HLT/2025/000037
86	PHONE	5576056652	phone ••6652
87	ADDRESS	house no 135 andheri west mumbai 400058	address (masked)
88	CLAIM	CLM-2025-00015	CLM-2025-00015
89	CLAIMANT	C082	Deepak Malhotra
90	POLICY	NW/PRP/2025/000083	NW/PRP/2025/000083
91	PHONE	5554176094	phone ••6094
92	ADDRESS	house no 605 kothrud pune 411038	address (masked)
93	CLAIM	CLM-2025-00016	CLM-2025-00016
94	CLAIMANT	C008	Imran Sharma
95	POLICY	NW/MTR/2025/000008	NW/MTR/2025/000008
96	PHONE	5537383258	phone ••3258
97	ADDRESS	house no 729 gomti nagar lucknow 226010	address (masked)
98	VEHICLE	up32zw8489	UP 32 ZW 8489
99	PROVIDER	marigold auto repairs	Marigold Auto Repairs
100	CLAIM	CLM-2025-00017	CLM-2025-00017
101	CLAIMANT	C054	Kunal Deshpande
102	POLICY	NW/MTR/2024/000054	NW/MTR/2024/000054
103	PHONE	5591827311	phone ••7311
104	ADDRESS	house no 760 madhapur hyderabad 500081	address (masked)
105	VEHICLE	tg07zv5736	TG 07 ZV 5736
106	PROVIDER	ambergate auto repairs	Ambergate Auto Repairs
107	CLAIM	CLM-2025-00018	CLM-2025-00018
108	CLAIMANT	C044	Farah Verma
109	POLICY	NW/PRP/2025/000044	NW/PRP/2025/000044
110	PHONE	5562322264	phone ••2264
111	ADDRESS	house no 812 lajpat nagar new delhi 110024	address (masked)
112	CLAIM	CLM-2025-00019	CLM-2025-00019
113	CLAIMANT	C005	Aditi Sharma
114	POLICY	NW/MTR/2025/000005	NW/MTR/2025/000005
115	PHONE	5528351244	phone ••1244
116	ADDRESS	house no 563 gomti nagar lucknow 226010	address (masked)
117	VEHICLE	up32zv6345	UP 32 ZV 6345
118	PROVIDER	silverfern car clinic	Silverfern Car Clinic
119	CLAIM	CLM-2025-00020	CLM-2025-00020
120	CLAIMANT	C060	Nandini Pillai
121	POLICY	NW/HLT/2025/000061	NW/HLT/2025/000061
122	PHONE	5550576861	phone ••6861
123	ADDRESS	house no 437 gomti nagar lucknow 226010	address (masked)
124	PROVIDER	sunvale multispeciality hospital	Sunvale Multispeciality Hospital
125	CLAIM	CLM-2025-00021	CLM-2025-00021
126	CLAIMANT	C020	Ananya Patel
127	POLICY	NW/MTR/2024/000020	NW/MTR/2024/000020
128	PHONE	5521859445	phone ••9445
129	ADDRESS	house no 261 whitefield bengaluru 560066	address (masked)
130	VEHICLE	ka53zy2853	KA 53 ZY 2853
131	PROVIDER	silverfern auto repairs	Silverfern Auto Repairs
132	CLAIM	CLM-2025-00022	CLM-2025-00022
133	CLAIMANT	C012	Manish Chopra
134	POLICY	NW/MTR/2025/000012	NW/MTR/2025/000012
135	PHONE	5527234454	phone ••4454
136	ADDRESS	house no 720 sector 15 faridabad 121007	address (masked)
137	VEHICLE	hr51zx3386	HR 51 ZX 3386
138	PROVIDER	tealbrook car clinic	Tealbrook Car Clinic
139	CLAIM	CLM-2025-00023	CLM-2025-00023
140	CLAIMANT	C030	Ishita Menon
141	POLICY	NW/HLT/2025/000030	NW/HLT/2025/000030
142	PHONE	5547982973	phone ••2973
143	ADDRESS	house no 703 malviya nagar jaipur 302017	address (masked)
144	PROVIDER	willowmere medical centre	Willowmere Medical Centre
145	CLAIM	CLM-2025-00024	CLM-2025-00024
146	CLAIMANT	C050	Suresh Rao
147	POLICY	NW/MTR/2025/000050	NW/MTR/2025/000050
148	PHONE	5574324312	phone ••4312
149	ADDRESS	house no 190 lajpat nagar new delhi 110024	address (masked)
150	VEHICLE	dl3czw5262	DL 3C ZW 5262
151	PROVIDER	harbourline auto care	Harbourline Auto Care
152	CLAIM	CLM-2025-00025	CLM-2025-00025
153	CLAIMANT	C033	Sakshi Shah
154	POLICY	NW/HLT/2025/000033	NW/HLT/2025/000033
155	PHONE	5570294766	phone ••4766
156	ADDRESS	house no 493 lajpat nagar new delhi 110024	address (masked)
157	PROVIDER	willowmere hospital	Willowmere Hospital
158	CLAIM	CLM-2025-00026	CLM-2025-00026
159	CLAIMANT	C036	Nandini Verma
160	POLICY	NW/HLT/2025/000036	NW/HLT/2025/000036
161	PHONE	5574095346	phone ••5346
162	ADDRESS	house no 361 powai mumbai 400076	address (masked)
163	CLAIM	CLM-2025-00027	CLM-2025-00027
164	CLAIMANT	C018	Ishita Gupta
165	POLICY	NW/MTR/2024/000018	NW/MTR/2024/000018
166	PHONE	5527295441	phone ••5441
167	ADDRESS	house no 78 dwarka sector 12 new delhi 110078	address (masked)
168	VEHICLE	dl9czw9114	DL 9C ZW 9114
169	PROVIDER	quillstone motor works	Quillstone Motor Works
170	CLAIM	CLM-2025-00028	CLM-2025-00028
171	CLAIMANT	C010	Lakshmi Reddy
172	POLICY	NW/MTR/2025/000010	NW/MTR/2025/000010
173	PHONE	5547645865	phone ••5865
174	ADDRESS	house no 535 dlf phase 3 gurugram 122002	address (masked)
175	VEHICLE	hr26zv9349	HR 26 ZV 9349
176	CLAIM	CLM-2025-00029	CLM-2025-00029
177	CLAIMANT	C048	Ishita Iyer
178	POLICY	NW/PRP/2025/000048	NW/PRP/2025/000048
179	PHONE	5551331382	phone ••1382
180	ADDRESS	house no 545 dwarka sector 12 new delhi 110078	address (masked)
181	CLAIM	CLM-2025-00030	CLM-2025-00030
182	CLAIMANT	C003	Sanjay Sethi
183	POLICY	NW/MTR/2025/000003	NW/MTR/2025/000003
184	PHONE	5586362307	phone ••2307
185	ADDRESS	house no 735 madhapur hyderabad 500081	address (masked)
186	VEHICLE	tg07zw7726	TG 07 ZW 7726
187	PROVIDER	redwood auto care	Redwood Auto Care
188	CLAIM	CLM-2025-00031	CLM-2025-00031
189	CLAIMANT	C026	Mohit Shah
190	POLICY	NW/MTR/2025/000026	NW/MTR/2025/000026
191	PHONE	5542665957	phone ••5957
192	ADDRESS	house no 889 koramangala bengaluru 560034	address (masked)
193	VEHICLE	ka01zw8237	KA 01 ZW 8237
194	PROVIDER	ironbark auto repairs	Ironbark Auto Repairs
195	CLAIM	CLM-2025-00032	CLM-2025-00032
196	CLAIMANT	C013	Nikhil Menon
197	POLICY	NW/MTR/2025/000013	NW/MTR/2025/000013
198	PHONE	5577966771	phone ••6771
199	ADDRESS	house no 215 madhapur hyderabad 500081	address (masked)
200	VEHICLE	tg07zy8893	TG 07 ZY 8893
201	CLAIM	CLM-2025-00033	CLM-2025-00033
202	CLAIMANT	C040	Diya Mehta
203	POLICY	NW/HLT/2025/000040	NW/HLT/2025/000040
204	PHONE	5582217229	phone ••7229
205	ADDRESS	house no 545 lajpat nagar new delhi 110024	address (masked)
206	CLAIM	CLM-2025-00034	CLM-2025-00034
207	CLAIMANT	C058	Nandini Khan
208	POLICY	NW/PRP/2025/000059	NW/PRP/2025/000059
209	PHONE	5524890971	phone ••0971
210	ADDRESS	house no 544 navrangpura ahmedabad 380009	address (masked)
211	PROVIDER	stonebridge home repairs	Stonebridge Home Repairs
212	CLAIM	CLM-2026-00035	CLM-2026-00035
213	CLAIMANT	C032	Shreya Gupta
214	POLICY	NW/HLT/2025/000032	NW/HLT/2025/000032
215	PHONE	5597811315	phone ••1315
216	ADDRESS	house no 386 sector 15 faridabad 121007	address (masked)
217	CLAIM	CLM-2026-00036	CLM-2026-00036
218	CLAIMANT	C038	Anjali Joshi
219	POLICY	NW/HLT/2025/000038	NW/HLT/2025/000038
220	PHONE	5528350337	phone ••0337
221	ADDRESS	house no 779 sector 62 noida 201309	address (masked)
222	CLAIM	CLM-2026-00037	CLM-2026-00037
223	CLAIMANT	C014	Nandini Sharma
224	POLICY	NW/MTR/2025/000014	NW/MTR/2025/000014
225	PHONE	5566028989	phone ••8989
226	ADDRESS	house no 674 sector 62 noida 201309	address (masked)
227	VEHICLE	up16zy7183	UP 16 ZY 7183
228	CLAIM	CLM-2026-00038	CLM-2026-00038
229	CLAIMANT	C074	Mohit Kulkarni
230	POLICY	NW/MTR/2025/000075	NW/MTR/2025/000075
231	PHONE	5591672203	phone ••2203
232	ADDRESS	house no 300 powai mumbai 400076	address (masked)
233	VEHICLE	mh03zy5567	MH 03 ZY 5567
234	PROVIDER	ambergate motor works	Ambergate Motor Works
235	CLAIM	CLM-2026-00039	CLM-2026-00039
236	CLAIMANT	C070	Farah Shah
237	POLICY	NW/HLT/2025/000071	NW/HLT/2025/000071
238	PHONE	5556618850	phone ••8850
239	ADDRESS	house no 544 gomti nagar lucknow 226010	address (masked)
240	PROVIDER	clearbrook nursing home	Clearbrook Nursing Home
241	CLAIM	CLM-2026-00040	CLM-2026-00040
242	CLAIMANT	C071	Pranav Chopra
243	POLICY	NW/HLT/2025/000072	NW/HLT/2025/000072
244	ADDRESS	house no 529 gomti nagar lucknow 226010	address (masked)
245	CLAIM	CLM-2026-00041	CLM-2026-00041
246	CLAIMANT	C035	Harpreet Das
247	POLICY	NW/HLT/2025/000035	NW/HLT/2025/000035
248	PHONE	5530780808	phone ••0808
249	ADDRESS	house no 22 navrangpura ahmedabad 380009	address (masked)
250	PROVIDER	lotusgrove hospital	Lotusgrove Hospital
251	CLAIM	CLM-2026-00042	CLM-2026-00042
252	CLAIMANT	C001	Neha Joshi
253	POLICY	NW/MTR/2025/000001	NW/MTR/2025/000001
254	PHONE	5584426032	phone ••6032
255	ADDRESS	house no 315 dlf phase 3 gurugram 122002	address (masked)
256	VEHICLE	hr26zv3059	HR 26 ZV 3059
257	CLAIM	CLM-2026-00043	CLM-2026-00043
258	CLAIMANT	C007	Manish Menon
259	POLICY	NW/MTR/2025/000007	NW/MTR/2025/000007
260	PHONE	5537453119	phone ••3119
261	ADDRESS	house no 866 whitefield bengaluru 560066	address (masked)
262	VEHICLE	ka53zy1355	KA 53 ZY 1355
263	PROVIDER	silverfern motor works	Silverfern Motor Works
264	CLAIM	CLM-2026-00044	CLM-2026-00044
265	CLAIMANT	C061	Pranav Joshi
266	POLICY	NW/PRP/2025/000062	NW/PRP/2025/000062
267	PHONE	5527554073	phone ••4073
268	ADDRESS	house no 405 dwarka sector 12 new delhi 110078	address (masked)
269	CLAIM	CLM-2026-00045	CLM-2026-00045
270	CLAIMANT	C072	Meera Tiwari
271	POLICY	NW/HLT/2025/000073	NW/HLT/2025/000073
272	ADDRESS	house no 137 gomti nagar lucknow 226010	address (masked)
273	CLAIM	CLM-2026-00046	CLM-2026-00046
274	CLAIMANT	C052	Aditya Rao
275	POLICY	NW/HLT/2025/000052	NW/HLT/2025/000052
276	PHONE	5570882899	phone ••2899
277	ADDRESS	house no 682 koramangala bengaluru 560034	address (masked)
278	PROVIDER	sunvale hospital	Sunvale Hospital
279	CLAIM	CLM-2026-00047	CLM-2026-00047
280	POLICY	NW/MTR/2025/000055	NW/MTR/2025/000055
281	CLAIM	CLM-2026-00048	CLM-2026-00048
282	CLAIMANT	C076	Karan Joshi
283	POLICY	NW/MTR/2025/000077	NW/MTR/2025/000077
284	PHONE	5594360452	phone ••0452
285	ADDRESS	house no 345 powai mumbai 400076	address (masked)
286	VEHICLE	mh03zw7553	MH 03 ZW 7553
287	CLAIM	CLM-2026-00049	CLM-2026-00049
288	CLAIMANT	C083	Imran Menon
289	POLICY	NW/MTR/2025/000084	NW/MTR/2025/000084
290	PHONE	5578881833	phone ••1833
291	ADDRESS	house no 264 dwarka sector 12 new delhi 110078	address (masked)
292	VEHICLE	dl9czw7915	DL 9C ZW 7915
293	CLAIM	CLM-2026-00050	CLM-2026-00050
294	CLAIMANT	C063	Aarav Gupta
295	POLICY	NW/MTR/2025/000064	NW/MTR/2025/000064
296	PHONE	5517218161	phone ••8161
297	ADDRESS	house no 128 dlf phase 3 gurugram 122002	address (masked)
298	VEHICLE	hr26zv7005	HR 26 ZV 7005
299	PROVIDER	redwood motor works	Redwood Motor Works
300	VEHICLE	hr26zv4392	HR 26 ZV 4392
301	CLAIM	CLM-2026-00051	CLM-2026-00051
302	CLAIMANT	C025	Karan Chopra
303	POLICY	NW/MTR/2025/000025	NW/MTR/2025/000025
304	PHONE	5560918040	phone ••8040
305	ADDRESS	house no 470 andheri west mumbai 400058	address (masked)
306	VEHICLE	mh02zx3767	MH 02 ZX 3767
307	PROVIDER	harbourline car clinic	Harbourline Car Clinic
308	CLAIM	CLM-2026-00052	CLM-2026-00052
309	CLAIMANT	C077	Nandini Mehta
310	POLICY	NW/MTR/2025/000078	NW/MTR/2025/000078
311	PHONE	5573126668	phone ••6668
312	ADDRESS	house no 157 gomti nagar lucknow 226010	address (masked)
313	VEHICLE	up32zv6235	UP 32 ZV 6235
314	CLAIM	CLM-2026-00053	CLM-2026-00053
315	CLAIMANT	C073	Harpreet Iyer
316	POLICY	NW/MTR/2025/000074	NW/MTR/2025/000074
317	PHONE	5532921951	phone ••1951
318	ADDRESS	house no 180 powai mumbai 400076	address (masked)
319	CLAIM	CLM-2026-00054	CLM-2026-00054
320	CLAIMANT	C022	Neha Das
321	POLICY	NW/MTR/2025/000022	NW/MTR/2025/000022
322	PHONE	5564961721	phone ••1721
323	ADDRESS	house no 223 koramangala bengaluru 560034	address (masked)
324	VEHICLE	ka01zy7146	KA 01 ZY 7146
325	CLAIM	CLM-2026-00055	CLM-2026-00055
326	CLAIMANT	C015	Suresh Verma
327	POLICY	NW/MTR/2025/000015	NW/MTR/2025/000015
328	PHONE	5517179158	phone ••9158
329	ADDRESS	house no 474 lajpat nagar new delhi 110024	address (masked)
330	VEHICLE	dl3czv2165	DL 3C ZV 2165
331	CLAIM	CLM-2026-00056	CLM-2026-00056
332	CLAIMANT	C056	Swati Patel
333	POLICY	NW/HLT/2025/000057	NW/HLT/2025/000057
334	PHONE	5593926708	phone ••6708
335	ADDRESS	house no 857 dwarka sector 12 new delhi 110078	address (masked)
336	CLAIM	CLM-2026-00057	CLM-2026-00057
337	CLAIMANT	C004	Vivaan Agarwal
338	POLICY	NW/MTR/2026/000004	NW/MTR/2026/000004
339	PHONE	5532286334	phone ••6334
340	ADDRESS	house no 325 navrangpura ahmedabad 380009	address (masked)
341	VEHICLE	gj01zw5799	GJ 01 ZW 5799
342	PROVIDER	tealbrook auto repairs	Tealbrook Auto Repairs
343	CLAIM	CLM-2026-00058	CLM-2026-00058
344	CLAIMANT	C034	Aditya Sethi
345	POLICY	NW/HLT/2025/000034	NW/HLT/2025/000034
346	PHONE	5541229903	phone ••9903
347	ADDRESS	house no 285 navrangpura ahmedabad 380009	address (masked)
348	PROVIDER	hollyfield multispeciality hospital	Hollyfield Multispeciality Hospital
349	CLAIM	CLM-2026-00059	CLM-2026-00059
350	CLAIMANT	C046	Nandini Rao
351	POLICY	NW/PRP/2025/000046	NW/PRP/2025/000046
352	PHONE	5533553224	phone ••3224
353	ADDRESS	house no 109 dwarka sector 12 new delhi 110078	address (masked)
354	CLAIM	CLM-2026-00060	CLM-2026-00060
355	CLAIMANT	C002	Tanvi Bose
356	POLICY	NW/MTR/2026/000002	NW/MTR/2026/000002
357	PHONE	5532426411	phone ••6411
358	ADDRESS	house no 198 malviya nagar jaipur 302017	address (masked)
359	VEHICLE	rj14zw1622	RJ 14 ZW 1622
360	PROVIDER	marigold auto care	Marigold Auto Care
361	CLAIM	CLM-2026-00061	CLM-2026-00061
362	CLAIMANT	C019	Deepak Nair
363	POLICY	NW/MTR/2025/000019	NW/MTR/2025/000019
364	PHONE	5567236130	phone ••6130
365	ADDRESS	house no 527 rohini sector 9 new delhi 110085	address (masked)
366	VEHICLE	dl8czy3440	DL 8C ZY 3440
367	PROVIDER	northgate motor works	Northgate Motor Works
368	CLAIM	CLM-2026-00062	CLM-2026-00062
369	CLAIMANT	C017	Arjun Singh
370	POLICY	NW/MTR/2026/000017	NW/MTR/2026/000017
371	PHONE	5517782700	phone ••2700
372	ADDRESS	house no 185 malviya nagar jaipur 302017	address (masked)
373	VEHICLE	rj14zx7131	RJ 14 ZX 7131
374	PROVIDER	cobalt auto care	Cobalt Auto Care
375	CLAIM	CLM-2026-00063	CLM-2026-00063
376	CLAIMANT	C047	Rakesh Rao
377	POLICY	NW/PRP/2026/000047	NW/PRP/2026/000047
378	PHONE	5537139384	phone ••9384
379	ADDRESS	house no 844 navrangpura ahmedabad 380009	address (masked)
380	CLAIM	CLM-2026-00064	CLM-2026-00064
381	CLAIMANT	C024	Anjali Deshpande
382	POLICY	NW/MTR/2026/000024	NW/MTR/2026/000024
383	PHONE	5575177623	phone ••7623
384	ADDRESS	house no 652 powai mumbai 400076	address (masked)
385	VEHICLE	mh03zy6585	MH 03 ZY 6585
386	CLAIM	CLM-2026-00065	CLM-2026-00065
387	CLAIMANT	C045	Manish Malhotra
388	POLICY	NW/PRP/2026/000045	NW/PRP/2026/000045
389	PHONE	5580023206	phone ••3206
390	ADDRESS	house no 535 madhapur hyderabad 500081	address (masked)
391	PROVIDER	oakline home repairs	Oakline Home Repairs
392	CLAIM	CLM-2026-00066	CLM-2026-00066
393	CLAIMANT	C023	Pooja Tiwari
394	POLICY	NW/MTR/2025/000023	NW/MTR/2025/000023
395	PHONE	5549878911	phone ••8911
396	ADDRESS	house no 236 sector 15 faridabad 121007	address (masked)
397	VEHICLE	hr51zw9036	HR 51 ZW 9036
398	CLAIM	CLM-2026-00067	CLM-2026-00067
399	CLAIMANT	C066	Riya Sharma
400	POLICY	NW/MTR/2026/000067	NW/MTR/2026/000067
401	PHONE	5548074856	phone ••4856
402	ADDRESS	house no 431 sector 15 faridabad 121007	address (masked)
403	VEHICLE	hr51zv8638	HR 51 ZV 8638
404	PROVIDER	redfern auto hub	Redfern Auto Hub
405	CLAIM	CLM-2026-00068	CLM-2026-00068
406	CLAIMANT	C031	Aarav Joshi
407	POLICY	NW/HLT/2026/000031	NW/HLT/2026/000031
408	PHONE	5589622389	phone ••2389
409	ADDRESS	house no 826 malviya nagar jaipur 302017	address (masked)
410	PROVIDER	cedarbrook medical centre	Cedarbrook Medical Centre
411	CLAIM	CLM-2026-00069	CLM-2026-00069
412	CLAIMANT	C062	Riya Khan
413	POLICY	NW/MTR/2026/000063	NW/MTR/2026/000063
414	PHONE	5587347615	phone ••7615
415	ADDRESS	house no 431 dlf phase 3 gurugram 122002	address (masked)
416	CLAIM	CLM-2026-00070	CLM-2026-00070
417	CLAIMANT	C067	Swati Sharma
418	POLICY	NW/MTR/2025/000068	NW/MTR/2025/000068
419	ADDRESS	house no 326 sector 15 faridabad 121007	address (masked)
420	VEHICLE	hr51zy6144	HR 51 ZY 6144
421	CLAIM	CLM-2026-00071	CLM-2026-00071
422	CLAIMANT	C016	Meera Menon
423	POLICY	NW/MTR/2025/000016	NW/MTR/2025/000016
424	PHONE	5514274088	phone ••4088
425	ADDRESS	house no 266 madhapur hyderabad 500081	address (masked)
426	VEHICLE	tg07zy3298	TG 07 ZY 3298
427	CLAIM	CLM-2026-00072	CLM-2026-00072
428	CLAIMANT	C068	Swati Mehta
429	POLICY	NW/MTR/2025/000069	NW/MTR/2025/000069
430	PHONE	5560729058	phone ••9058
431	ADDRESS	house no 717 sector 15 faridabad 121007	address (masked)
432	VEHICLE	hr51zx3102	HR 51 ZX 3102
433	CLAIM	CLM-2026-00073	CLM-2026-00073
434	CLAIMANT	C059	Rakesh Das
435	POLICY	NW/MTR/2025/000060	NW/MTR/2025/000060
436	PHONE	5531224813	phone ••4813
437	ADDRESS	house no 453 sector 62 noida 201309	address (masked)
438	VEHICLE	up16zy7457	UP 16 ZY 7457
439	CLAIM	CLM-2026-00074	CLM-2026-00074
440	CLAIMANT	C069	Vikram Singh
441	POLICY	NW/MTR/2025/000070	NW/MTR/2025/000070
442	PHONE	5570162770	phone ••2770
443	ADDRESS	house no 802 sector 15 faridabad 121007	address (masked)
444	VEHICLE	hr51zw7732	HR 51 ZW 7732
445	CLAIM	CLM-2026-00075	CLM-2026-00075
446	CLAIMANT	C021	Suresh Mehta
447	POLICY	NW/MTR/2025/000021	NW/MTR/2025/000021
448	PHONE	5519839808	phone ••9808
449	ADDRESS	house no 862 powai mumbai 400076	address (masked)
450	VEHICLE	mh03zw2665	MH 03 ZW 2665
451	CLAIM	CLM-2026-00076	CLM-2026-00076
452	CLAIMANT	C079	Aarav Singh
453	POLICY	NW/MTR/2026/000080	NW/MTR/2026/000080
454	PHONE	5514980485	phone ••0485
455	ADDRESS	house no 404 kothrud pune 411038	address (masked)
456	VEHICLE	mh12zy1183	MH 12 ZY 1183
457	PROVIDER	copperleaf auto repairs	Copperleaf Auto Repairs
458	CLAIM	CLM-2026-00077	CLM-2026-00077
459	CLAIMANT	C081	Gaurav Verma
460	POLICY	NW/HLT/2025/000082	NW/HLT/2025/000082
461	PHONE	5571722539	phone ••2539
462	ADDRESS	house no 240 powai mumbai 400076	address (masked)
463	CLAIM	CLM-2026-00078	CLM-2026-00078
464	CLAIMANT	C027	Varun Bose
465	POLICY	NW/HLT/2025/000027	NW/HLT/2025/000027
466	PHONE	5544463215	phone ••3215
467	ADDRESS	house no 673 gomti nagar lucknow 226010	address (masked)
468	PROVIDER	brightwell hospital	Brightwell Hospital
469	CLAIM	CLM-2026-00079	CLM-2026-00079
470	CLAIMANT	C039	Lakshmi Nair
471	POLICY	NW/HLT/2026/000039	NW/HLT/2026/000039
472	PHONE	5532539556	phone ••9556
473	ADDRESS	house no 327 lajpat nagar new delhi 110024	address (masked)
474	CLAIM	CLM-2026-00080	CLM-2026-00080
475	CLAIMANT	C080	Sanjay Chauhan
476	POLICY	NW/MTR/2025/000081	NW/MTR/2025/000081
477	PHONE	5517761919	phone ••1919
478	ADDRESS	house no 672 sector 15 faridabad 121007	address (masked)
479	VEHICLE	hr51zx9838	HR 51 ZX 9838
480	PROVIDER	northgate auto repairs	Northgate Auto Repairs
481	CLAIM	CLM-2026-00081	CLM-2026-00081
482	CLAIMANT	C065	Aditya Saxena
483	POLICY	NW/MTR/2025/000066	NW/MTR/2025/000066
484	PHONE	5548758404	phone ••8404
485	ADDRESS	house no 385 koramangala bengaluru 560034	address (masked)
486	VEHICLE	ka01zx3969	KA 01 ZX 3969
487	CLAIM	CLM-2026-00082	CLM-2026-00082
488	CLAIMANT	C078	Deepak Chopra
489	POLICY	NW/MTR/2026/000079	NW/MTR/2026/000079
490	PHONE	5547328764	phone ••8764
491	ADDRESS	house no 892 whitefield bengaluru 560066	address (masked)
492	VEHICLE	ka53zy2868	KA 53 ZY 2868
493	CLAIM	CLM-2026-00083	CLM-2026-00083
494	CLAIMANT	C011	Lakshmi Patel
495	POLICY	NW/MTR/2025/000011	NW/MTR/2025/000011
496	PHONE	5531466228	phone ••6228
497	ADDRESS	house no 531 dwarka sector 12 new delhi 110078	address (masked)
498	VEHICLE	dl9czw3508	DL 9C ZW 3508
499	CLAIM	CLM-2026-00084	CLM-2026-00084
500	CLAIMANT	C053	Tanvi Rao
501	POLICY	NW/HLT/2026/000053	NW/HLT/2026/000053
502	PHONE	5565812088	phone ••2088
503	PROVIDER	greenmeadow medical centre	Greenmeadow Medical Centre
504	CLAIM	CLM-2026-96897	CLM-2026-96897
505	CLAIM	CLM-2026-93761	CLM-2026-93761
506	CLAIM	CLM-2026-91097	CLM-2026-91097
507	VEHICLE	dl8czv2564	DL 8C ZV 2564
\.


--
-- Data for Name: policies; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.policies (policy_id, policy_number, holder_code, product_type, sum_insured, start_date, end_date, created_at) FROM stdin;
1	NW/MTR/2025/000001	C001	MOTOR	440000.00	2025-11-06	2026-11-05	2026-11-24 19:21:42.909944+00
2	NW/MTR/2026/000002	C002	MOTOR	880000.00	2026-01-17	2027-01-16	2026-11-24 19:21:42.909947+00
3	NW/MTR/2025/000003	C003	MOTOR	780000.00	2025-05-05	2026-05-04	2026-11-24 19:21:42.909947+00
4	NW/MTR/2026/000004	C004	MOTOR	490000.00	2026-03-03	2027-03-02	2026-11-24 19:21:42.909948+00
5	NW/MTR/2025/000005	C005	MOTOR	640000.00	2025-03-27	2026-03-26	2026-11-24 19:21:42.909949+00
6	NW/MTR/2024/000006	C006	MOTOR	590000.00	2024-11-22	2025-11-21	2026-11-24 19:21:42.909949+00
7	NW/MTR/2025/000007	C007	MOTOR	510000.00	2025-05-19	2026-05-18	2026-11-24 19:21:42.90995+00
8	NW/MTR/2025/000008	C008	MOTOR	870000.00	2025-01-12	2026-01-11	2026-11-24 19:21:42.909951+00
9	NW/MTR/2025/000009	C009	MOTOR	630000.00	2025-01-14	2026-01-13	2026-11-24 19:21:42.909951+00
10	NW/MTR/2025/000010	C010	MOTOR	640000.00	2025-04-27	2026-04-26	2026-11-24 19:21:42.909952+00
11	NW/MTR/2025/000011	C011	MOTOR	570000.00	2025-10-23	2026-10-22	2026-11-24 19:21:42.909952+00
12	NW/MTR/2025/000012	C012	MOTOR	720000.00	2025-01-28	2026-01-27	2026-11-24 19:21:42.909953+00
13	NW/MTR/2025/000013	C013	MOTOR	550000.00	2025-07-04	2026-07-03	2026-11-24 19:21:42.909954+00
14	NW/MTR/2025/000014	C014	MOTOR	790000.00	2025-08-15	2026-08-14	2026-11-24 19:21:42.909954+00
15	NW/MTR/2025/000015	C015	MOTOR	440000.00	2025-11-07	2026-11-06	2026-11-24 19:21:42.909955+00
16	NW/MTR/2025/000016	C016	MOTOR	870000.00	2025-10-26	2026-10-25	2026-11-24 19:21:42.909955+00
17	NW/MTR/2026/000017	C017	MOTOR	760000.00	2026-01-10	2027-01-09	2026-11-24 19:21:42.909956+00
18	NW/MTR/2024/000018	C018	MOTOR	650000.00	2024-12-22	2025-12-21	2026-11-24 19:21:42.909957+00
19	NW/MTR/2025/000019	C019	MOTOR	890000.00	2025-07-10	2026-07-09	2026-11-24 19:21:42.909957+00
20	NW/MTR/2024/000020	C020	MOTOR	400000.00	2024-12-19	2025-12-18	2026-11-24 19:21:42.909958+00
21	NW/MTR/2025/000021	C021	MOTOR	580000.00	2025-12-15	2026-12-14	2026-11-24 19:21:42.909958+00
22	NW/MTR/2025/000022	C022	MOTOR	440000.00	2025-08-01	2026-07-31	2026-11-24 19:21:42.909959+00
23	NW/MTR/2025/000023	C023	MOTOR	370000.00	2025-12-23	2026-12-22	2026-11-24 19:21:42.90996+00
24	NW/MTR/2026/000024	C024	MOTOR	580000.00	2026-02-22	2027-02-21	2026-11-24 19:21:42.90996+00
25	NW/MTR/2025/000025	C025	MOTOR	640000.00	2025-07-07	2026-07-06	2026-11-24 19:21:42.909961+00
26	NW/MTR/2025/000026	C026	MOTOR	600000.00	2025-03-15	2026-03-14	2026-11-24 19:21:42.909961+00
27	NW/HLT/2025/000027	C027	HEALTH	1000000.00	2025-10-14	2026-10-13	2026-11-24 19:21:42.909962+00
28	NW/HLT/2025/000028	C028	HEALTH	500000.00	2025-01-10	2026-01-09	2026-11-24 19:21:42.909963+00
29	NW/HLT/2025/000029	C029	HEALTH	300000.00	2025-02-03	2026-02-02	2026-11-24 19:21:42.909963+00
30	NW/HLT/2025/000030	C030	HEALTH	1000000.00	2025-02-06	2026-02-05	2026-11-24 19:21:42.909964+00
31	NW/HLT/2026/000031	C031	HEALTH	500000.00	2026-01-16	2027-01-15	2026-11-24 19:21:42.909964+00
32	NW/HLT/2025/000032	C032	HEALTH	300000.00	2025-02-20	2026-02-19	2026-11-24 19:21:42.909965+00
33	NW/HLT/2025/000033	C033	HEALTH	1000000.00	2025-06-21	2026-06-20	2026-11-24 19:21:42.909966+00
34	NW/HLT/2025/000034	C034	HEALTH	300000.00	2025-08-24	2026-08-23	2026-11-24 19:21:42.909966+00
35	NW/HLT/2025/000035	C035	HEALTH	1000000.00	2025-04-23	2026-04-22	2026-11-24 19:21:42.909967+00
36	NW/HLT/2025/000036	C036	HEALTH	1000000.00	2025-07-30	2026-07-29	2026-11-24 19:21:42.909967+00
37	NW/HLT/2025/000037	C037	HEALTH	500000.00	2025-02-26	2026-02-25	2026-11-24 19:21:42.909968+00
38	NW/HLT/2025/000038	C038	HEALTH	1000000.00	2025-08-17	2026-08-16	2026-11-24 19:21:42.909969+00
39	NW/HLT/2026/000039	C039	HEALTH	500000.00	2026-05-15	2027-05-14	2026-11-24 19:21:42.909969+00
40	NW/HLT/2025/000040	C040	HEALTH	300000.00	2025-06-03	2026-06-02	2026-11-24 19:21:42.90997+00
41	NW/HLT/2025/000041	C041	HEALTH	500000.00	2025-02-05	2026-02-04	2026-11-24 19:21:42.909971+00
42	NW/HLT/2024/000042	C042	HEALTH	1000000.00	2024-08-21	2025-08-20	2026-11-24 19:21:42.909971+00
43	NW/PRP/2024/000043	C043	PROPERTY	2600000.00	2024-08-23	2025-08-22	2026-11-24 19:21:42.909972+00
44	NW/PRP/2025/000044	C044	PROPERTY	3000000.00	2025-04-21	2026-04-20	2026-11-24 19:21:42.909972+00
45	NW/PRP/2026/000045	C045	PROPERTY	4500000.00	2026-02-25	2027-02-24	2026-11-24 19:21:42.909973+00
46	NW/PRP/2025/000046	C046	PROPERTY	2300000.00	2025-08-01	2026-07-31	2026-11-24 19:21:42.909973+00
47	NW/PRP/2026/000047	C047	PROPERTY	3600000.00	2026-01-08	2027-01-07	2026-11-24 19:21:42.909974+00
48	NW/PRP/2025/000048	C048	PROPERTY	3500000.00	2025-03-30	2026-03-29	2026-11-24 19:21:42.909975+00
49	NW/PRP/2024/000049	C049	PROPERTY	3400000.00	2024-10-22	2025-10-21	2026-11-24 19:21:42.909975+00
50	NW/MTR/2025/000050	C050	MOTOR	770000.00	2025-02-08	2026-02-07	2026-11-24 19:21:42.909976+00
51	NW/HLT/2025/000051	C051	HEALTH	300000.00	2025-01-05	2026-01-04	2026-11-24 19:21:42.909976+00
52	NW/HLT/2025/000052	C052	HEALTH	300000.00	2025-10-31	2026-10-30	2026-11-24 19:21:42.909977+00
53	NW/HLT/2026/000053	C053	HEALTH	300000.00	2026-03-19	2027-03-18	2026-11-24 19:21:42.909978+00
54	NW/MTR/2024/000054	C054	MOTOR	640000.00	2024-10-23	2025-10-22	2026-11-24 19:21:42.909978+00
55	NW/MTR/2025/000055	C054	MOTOR	620000.00	2025-09-06	2026-09-05	2026-11-24 19:21:42.909979+00
56	NW/MTR/2025/000056	C055	MOTOR	440000.00	2025-05-21	2026-05-20	2026-11-24 19:21:42.90998+00
57	NW/HLT/2025/000057	C056	HEALTH	500000.00	2025-04-26	2026-04-25	2026-11-24 19:21:42.90998+00
58	NW/MTR/2025/000058	C057	MOTOR	105000.00	2025-01-23	2026-01-22	2026-11-24 19:21:42.909981+00
59	NW/PRP/2025/000059	C058	PROPERTY	232000.00	2025-08-23	2026-08-22	2026-11-24 19:21:42.909981+00
60	NW/MTR/2025/000060	C059	MOTOR	820000.00	2025-12-14	2026-12-13	2026-11-24 19:21:42.909982+00
61	NW/HLT/2025/000061	C060	HEALTH	1000000.00	2025-03-18	2026-03-17	2026-11-24 19:21:42.909982+00
62	NW/PRP/2025/000062	C061	PROPERTY	1900000.00	2025-07-26	2026-07-25	2026-11-24 19:21:42.909983+00
63	NW/MTR/2026/000063	C062	MOTOR	510000.00	2026-03-03	2027-03-02	2026-11-24 19:21:42.909984+00
64	NW/MTR/2025/000064	C063	MOTOR	870000.00	2025-08-21	2026-08-20	2026-11-24 19:21:42.909984+00
65	NW/MTR/2024/000065	C064	MOTOR	470000.00	2024-12-27	2025-12-26	2026-11-24 19:21:42.909985+00
66	NW/MTR/2025/000066	C065	MOTOR	820000.00	2025-12-02	2026-12-01	2026-11-24 19:21:42.909985+00
67	NW/MTR/2026/000067	C066	MOTOR	520000.00	2026-01-11	2027-01-10	2026-11-24 19:21:42.909986+00
68	NW/MTR/2025/000068	C067	MOTOR	890000.00	2025-12-26	2026-12-25	2026-11-24 19:21:42.909987+00
69	NW/MTR/2025/000069	C068	MOTOR	450000.00	2025-12-24	2026-12-23	2026-11-24 19:21:42.909987+00
70	NW/MTR/2025/000070	C069	MOTOR	550000.00	2025-12-16	2026-12-15	2026-11-24 19:21:42.909988+00
71	NW/HLT/2025/000071	C070	HEALTH	300000.00	2025-09-25	2026-09-24	2026-11-24 19:21:42.909988+00
72	NW/HLT/2025/000072	C071	HEALTH	500000.00	2025-11-05	2026-11-04	2026-11-24 19:21:42.909989+00
73	NW/HLT/2025/000073	C072	HEALTH	1000000.00	2025-04-29	2026-04-28	2026-11-24 19:21:42.90999+00
74	NW/MTR/2025/000074	C073	MOTOR	360000.00	2025-11-07	2026-11-06	2026-11-24 19:21:42.90999+00
75	NW/MTR/2025/000075	C074	MOTOR	730000.00	2025-09-26	2026-09-25	2026-11-24 19:21:42.909991+00
76	NW/HLT/2024/000076	C075	HEALTH	1000000.00	2024-10-06	2025-10-05	2026-11-24 19:21:42.909991+00
77	NW/MTR/2025/000077	C076	MOTOR	870000.00	2025-12-24	2026-12-23	2026-11-24 19:21:42.909992+00
78	NW/MTR/2025/000078	C077	MOTOR	620000.00	2025-09-24	2026-09-23	2026-11-24 19:21:42.909993+00
79	NW/MTR/2026/000079	C078	MOTOR	650000.00	2026-08-27	2027-08-26	2026-11-24 19:21:42.909993+00
80	NW/MTR/2026/000080	C079	MOTOR	510000.00	2026-06-12	2027-06-11	2026-11-24 19:21:42.909994+00
81	NW/MTR/2025/000081	C080	MOTOR	400000.00	2025-10-08	2026-10-07	2026-11-24 19:21:42.909994+00
82	NW/HLT/2025/000082	C081	HEALTH	500000.00	2025-11-08	2026-11-07	2026-11-24 19:21:42.909995+00
83	NW/PRP/2025/000083	C082	PROPERTY	2200000.00	2025-04-13	2026-04-12	2026-11-24 19:21:42.909995+00
84	NW/MTR/2025/000084	C083	MOTOR	450000.00	2025-09-01	2026-08-31	2026-11-24 19:21:42.909996+00
\.


--
-- Data for Name: reviewer_summaries; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.reviewer_summaries (summary_id, claim_id, run_id, findings_signature, summary, next_steps, citations, clauses, created_at) FROM stdin;
1	3	6b33bea5-1b85-4473-94cf-d8cd09d593ff	41529127150f0df36a417df47bffb926f18935cfccef3865936add8ba84cb6d1	The rules raised these points for review. Claimed amount exceeds sum insured.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:21:56.688914+00
2	5	b9f160fc-ae4c-4e28-af67-9a3a390a3bf4	1c0e2037c0a49bb573ad1a7baeee829ba8d6326c061fee86909197769e047655	The rules raised these points for review. Incident date is outside the policy period.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:21:57.125358+00
3	6	2b3db181-359c-4b2e-b6cc-5e55ec0c2ae6	0d6103a8ebdae6ad6a3d141361b5ec16c5ad3fc7034dcaafb9970b87b3f5cd2d	The rules raised these points for review. The hospital bill shows a different person's name.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:21:57.505091+00
4	8	937d94a8-2e55-41ac-a904-3d149f0250d6	b175b247bb6e4a20e8d02eb90f2cfd4309a8cdacd5a6df14e351fce1bd567aee	The rules raised these points for review. Same invoice number and provider used on another claim.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:21:57.925507+00
5	15	362db7ae-0b09-45ed-b984-1be0a5a46176	dbf6fa4b11890bd58ebeb96bc2c9f7cc2e6dc50bb7cb681993b3f1ade6a646fa	The rules raised these points for review. Required documents missing.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:21:58.600574+00
6	20	3370b6f0-f33a-4974-bd7b-e449095f3a85	bdc22b6a686e964e026bf83ce90ee91e65efee8b8e85d6084abdfbc1d63865c7	The rules raised these points for review. Invoice/bill total differs from claimed amount by more than 10%.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:21:59.133001+00
7	34	cdf8b7a5-1716-4bfe-86f0-406dd2ec5969	41529127150f0df36a417df47bffb926f18935cfccef3865936add8ba84cb6d1	The rules raised these points for review. Claimed amount exceeds sum insured.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:00.051406+00
8	38	278a6a15-5ec9-4633-9268-e78a2ff943c8	5dec658fc039480cdbb72e0ec3a87c07dfcc871415ab1f48245d1dd7d5e25faa	The rules raised these points for review. Same vehicle appears on a claim by a different claimant.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:00.475078+00
9	39	a2aa2fb3-6f04-4364-893e-931b37c1db9b	6e6c936a929e6c8e3f655f0e01984a6b0884ee258371c660497ef7af74157a00	The rules raised these points for review. Contact phone also used by a different claimant. Provider handled 2 other claims within 30 days.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:00.701088+00
10	40	2864a928-bba4-4b5f-bd2c-ccace34c4375	6e6c936a929e6c8e3f655f0e01984a6b0884ee258371c660497ef7af74157a00	The rules raised these points for review. Contact phone also used by a different claimant. Provider handled 2 other claims within 30 days.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:00.928655+00
11	44	ed512b36-4b4f-4ab3-a86c-d6c74424e854	bdc22b6a686e964e026bf83ce90ee91e65efee8b8e85d6084abdfbc1d63865c7	The rules raised these points for review. Invoice/bill total differs from claimed amount by more than 10%.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:01.359441+00
12	45	276159e2-75db-4879-b505-11a56369d40c	6e6c936a929e6c8e3f655f0e01984a6b0884ee258371c660497ef7af74157a00	The rules raised these points for review. Contact phone also used by a different claimant. Provider handled 2 other claims within 30 days.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:01.791235+00
13	48	76a60317-7d9d-4290-b876-661a21c31da2	f2657c077109ce487868bb6715328fe17ca2916196dadbc004283dc5de1e7c18	The rules raised these points for review. The claim form shows a different policy number.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:02.421351+00
14	49	7448a62f-b18d-4896-bd66-9c02bb603369	c12183597bc7304d534800b4a6330061740602269ecc6149d5c68823c1ef9ac3	The rules raised these points for review. Claim reported more than 30 days after incident.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:03.01446+00
15	50	0a85c02f-c4ae-4adf-89bc-a6b1116d8f45	7dda3d8ce17b3e909ada134b66e050b84a17d7865591a001b22e2fda5b0a118f	The rules raised these points for review. The invoice shows a different person's name. Identical document file already submitted on another claim. Same invoice number and provider used on another claim. Same vehicle appears on a claim by a different claimant.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:03.356179+00
16	52	51cc9dc9-718b-4d28-8c01-b033088845c2	ab0c67960056a624d4a4d740e215c286eac82a2eb14efb530a30a97a72798a51	The rules raised these points for review. The police report shows a different incident date.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:03.731989+00
17	53	b6950805-61a2-4b83-b632-05d0f76eab9a	5dec658fc039480cdbb72e0ec3a87c07dfcc871415ab1f48245d1dd7d5e25faa	The rules raised these points for review. Same vehicle appears on a claim by a different claimant.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:04.051101+00
18	56	b8b4d79f-d379-4a51-8b33-77d3593e99f8	1c0e2037c0a49bb573ad1a7baeee829ba8d6326c061fee86909197769e047655	The rules raised these points for review. Incident date is outside the policy period.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:04.506+00
19	67	0c1045c1-0b9f-47ab-9ced-703c1705439f	4071b346fbb09ce4cbca7d5e6e8563d0b4383e317a19abf68459b1e6d8e15e1a	The rules raised these points for review. Contact phone also used by a different claimant. Provider handled 3 other claims within 30 days.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:05.336663+00
20	69	bf5c4399-aa35-45a0-8a72-67cf2e35aedd	815de3eee7a76a126a39d5cf85476d1164a75d86279d72c506b83dbc3c1a19b4	The rules raised these points for review. Identical document file already submitted on another claim. Same invoice number and provider used on another claim. Same vehicle appears on a claim by a different claimant.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:05.826212+00
21	70	a5afd131-a564-48c9-a929-cf3092238c47	4071b346fbb09ce4cbca7d5e6e8563d0b4383e317a19abf68459b1e6d8e15e1a	The rules raised these points for review. Contact phone also used by a different claimant. Provider handled 3 other claims within 30 days.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:06.265271+00
22	72	64da9e30-5d86-4ebc-85d8-11d6a8c85790	17da54c6ea74b160f40985436944509554cc98665209c9e6b5a4bf516259febe	The rules raised these points for review. Provider handled 3 other claims within 30 days.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:06.84978+00
23	73	b0cbe289-5a37-45dc-a163-6cb65d79759b	bdc22b6a686e964e026bf83ce90ee91e65efee8b8e85d6084abdfbc1d63865c7	The rules raised these points for review. Invoice/bill total differs from claimed amount by more than 10%.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:07.450409+00
24	74	220f352c-afd6-4757-a6f0-c7580f639ffc	17da54c6ea74b160f40985436944509554cc98665209c9e6b5a4bf516259febe	The rules raised these points for review. Provider handled 3 other claims within 30 days.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:07.964301+00
25	76	275a9efe-78c5-44a2-af2b-c6d7ea0a0002	b4a0b23604d76377e3e1b59ce1635011dcc8b1f293e821a530de6f1cb81ab2c5	The rules raised these points for review. Incident within 30 days of policy start.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:08.316173+00
26	77	edf0ad16-6552-4e7f-9a3c-985c904fd3b2	dbf6fa4b11890bd58ebeb96bc2c9f7cc2e6dc50bb7cb681993b3f1ade6a646fa	The rules raised these points for review. Required documents missing.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:08.691812+00
27	80	6742fcb6-1ed3-4cc2-a0b0-3f378d3a706e	2c26cbdbab6c0bb27a34771bb81c165da326dcfcd568bd8ee54b6626215f5562	The rules raised these points for review. Claim reported more than 30 days after incident. Required documents missing. Invoice/bill total differs from claimed amount by more than 10%.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:09.322414+00
28	81	c2187281-2fa2-40fa-9d13-6569e25aae7a	b175b247bb6e4a20e8d02eb90f2cfd4309a8cdacd5a6df14e351fce1bd567aee	The rules raised these points for review. Same invoice number and provider used on another claim.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:09.857998+00
29	82	5353a912-9053-4c8b-a0c8-dfd5c1e6cc7b	bf2024da610049ef28065c7abf1cbf3ce5c7205480bbb92eef2549a4cabaf6b2	The rules raised these points for review. Incident within 30 days of policy start. Invoice/bill total differs from claimed amount by more than 10%.	["Check each flagged document against the claim form."]	[]	[]	2026-11-24 19:22:10.245393+00
30	85	b30e417f-eeb3-4afe-b3f4-26117c8371a9	35ec1595e70e2a3b25b7aba52ee5fc03770d9343ff4dbeae40d6510b00eb1deb	The claim was reported 31 days after the incident, which is beyond the typical 30-day reporting period, potentially affecting the claim's validity. The claimed amount of 131,475.6 exceeds the policy's sum insured limit of 105,000, which may result in partial or no coverage. Required documents such as the claim form and police report are missing, which are usually necessary to process the claim. Additionally, there are duplicate documents and invoices previously submitted in another claim, raising concerns about the originality and legitimacy of the current claim. However, no specific policy clauses were provided to support these findings.	["Verify the policy's reporting period requirements to confirm the impact of late reporting.", "Check the policy limits and coverage details to assess the implications of the over sum insured claim.", "Request the missing documents from the claimant to complete the claim file.", "Investigate the duplicate documents and invoices by comparing with the other claim CLM-2025-00003."]	[]	[]	2026-11-25 02:37:18.378295+00
31	86	fa5a49af-b2e2-46ee-a49c-9dd56cf47630	decb9b519ceaf7691f50283735ddf703dfcd8c13a795c6c8564f96f04eef78ab	The claim involves an incident that occurred on November 4, 2026, which is outside the active policy period that ended on August 20, 2026. This means the policy was not in effect at the time of the incident, which is a critical factor in determining coverage. Additionally, the claim is missing important documents, specifically the invoice and police report, which are typically required to process motor insurance claims. These missing documents are necessary to verify the details and legitimacy of the claim. However, no specific policy clauses were provided to directly support these findings.	["Verify the exact policy period dates and confirm the incident date against them.", "Request the claimant to provide the missing invoice and police report.", "Check the policy wording for clauses related to coverage periods and required documentation.", "Contact the claimant for any additional information or clarification regarding the incident date."]	[]	[]	2026-11-25 06:08:13.490442+00
32	87	0840bb9c-3209-4fcf-a640-9a5d8668f639	e0246fde0a9caed1314e4acf08366dbb7d983b54ac57f78d2993279658693ffe	The claim is missing essential documents such as the claim form and invoice, which are typically required to process and verify the claim details. There is a discrepancy in the claimant's name between the police report and the claim form, which raises concerns about the identity of the claimant. Additionally, the incident date reported in the police report does not match the date provided in the claim, which could affect the validity of the claim. These findings are important because accurate documentation and consistent information are necessary to assess the legitimacy and coverage of the claim.	["Request the claimant to submit the missing claim form and invoice.", "Verify the claimant's identity by cross-checking with official identification documents.", "Contact the police department to confirm the correct incident date and details.", "Review the policy terms related to documentation and claimant identity requirements."]	[]	[]	2026-11-27 02:48:22.025075+00
\.


--
-- Data for Name: reviews; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.reviews (review_id, claim_id, run_id, reviewer_code, decision, ai_helpful, comment, reviewed_at) FROM stdin;
1	85	b30e417f-eeb3-4afe-b3f4-26117c8371a9	reviewer01	ESCALATE	t		2026-11-25 02:45:09.901297+00
2	87	0840bb9c-3209-4fcf-a640-9a5d8668f639	reviewer01	REQUEST_INFO	t		2026-11-27 02:49:03.459851+00
\.


--
-- Data for Name: trace_events; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.trace_events (event_id, trace_id, run_id, span_name, started_at, duration_ms, status, error_category) FROM stdin;
1	a103ba3c679f04b116433ca38f3f93ec	05cffaa9-7375-4400-99d2-758d8deb7935	db.read_document	2026-11-24 19:21:43.171355+00	0	OK	\N
2	a103ba3c679f04b116433ca38f3f93ec	05cffaa9-7375-4400-99d2-758d8deb7935	ai.inference	2026-11-24 19:21:43.171752+00	0	ERROR	timeout
3	a103ba3c679f04b116433ca38f3f93ec	e1b6b466-4b0c-4179-b832-6c1d145170c4	db.read_document	2026-11-24 19:21:43.182008+00	0	OK	\N
4	a103ba3c679f04b116433ca38f3f93ec	e1b6b466-4b0c-4179-b832-6c1d145170c4	ai.inference	2026-11-24 19:21:43.182218+00	0	ERROR	timeout
5	a103ba3c679f04b116433ca38f3f93ec	\N	graph.build	2026-11-24 19:21:43.188669+00	18	OK	\N
6	a103ba3c679f04b116433ca38f3f93ec	\N	rules.evaluate	2026-11-24 19:21:43.206986+00	7	OK	\N
7	a103ba3c679f04b116433ca38f3f93ec	\N	db.save_findings	2026-11-24 19:21:43.214543+00	1	OK	\N
8	c858fa036ac491f6d867c98bdacdd5ba	1683442f-81c2-4413-8f43-1e1fd1dcec22	db.read_document	2026-11-24 19:21:43.223861+00	0	OK	\N
9	c858fa036ac491f6d867c98bdacdd5ba	1683442f-81c2-4413-8f43-1e1fd1dcec22	ai.inference	2026-11-24 19:21:43.224066+00	1	OK	\N
10	c858fa036ac491f6d867c98bdacdd5ba	1683442f-81c2-4413-8f43-1e1fd1dcec22	output.validation	2026-11-24 19:21:43.225569+00	0	OK	\N
11	c858fa036ac491f6d867c98bdacdd5ba	1683442f-81c2-4413-8f43-1e1fd1dcec22	db.save_extraction	2026-11-24 19:21:43.225887+00	0	OK	\N
12	c858fa036ac491f6d867c98bdacdd5ba	77d69635-6128-4586-bfff-5a9c78beb7bd	db.read_document	2026-11-24 19:21:43.233863+00	0	OK	\N
13	c858fa036ac491f6d867c98bdacdd5ba	77d69635-6128-4586-bfff-5a9c78beb7bd	ai.inference	2026-11-24 19:21:43.234045+00	0	OK	\N
14	c858fa036ac491f6d867c98bdacdd5ba	77d69635-6128-4586-bfff-5a9c78beb7bd	output.validation	2026-11-24 19:21:43.234278+00	0	OK	\N
15	c858fa036ac491f6d867c98bdacdd5ba	77d69635-6128-4586-bfff-5a9c78beb7bd	db.save_extraction	2026-11-24 19:21:43.234535+00	0	OK	\N
16	c858fa036ac491f6d867c98bdacdd5ba	\N	graph.build	2026-11-24 19:21:43.240292+00	10	OK	\N
17	c858fa036ac491f6d867c98bdacdd5ba	\N	rules.evaluate	2026-11-24 19:21:43.250551+00	6	OK	\N
18	c858fa036ac491f6d867c98bdacdd5ba	\N	db.save_findings	2026-11-24 19:21:43.257128+00	0	OK	\N
19	63ccdce86fe1e8804c0618c7a9e10097	32b40bc4-794d-4378-8e6a-1d5d0b6f2c76	db.read_document	2026-11-24 19:21:43.264168+00	0	OK	\N
20	63ccdce86fe1e8804c0618c7a9e10097	32b40bc4-794d-4378-8e6a-1d5d0b6f2c76	ai.inference	2026-11-24 19:21:43.264341+00	0	OK	\N
21	63ccdce86fe1e8804c0618c7a9e10097	32b40bc4-794d-4378-8e6a-1d5d0b6f2c76	output.validation	2026-11-24 19:21:43.264571+00	0	OK	\N
22	63ccdce86fe1e8804c0618c7a9e10097	32b40bc4-794d-4378-8e6a-1d5d0b6f2c76	db.save_extraction	2026-11-24 19:21:43.264843+00	0	OK	\N
23	63ccdce86fe1e8804c0618c7a9e10097	817013ac-1e1f-475d-ad86-f092c4b98887	db.read_document	2026-11-24 19:21:43.27114+00	0	OK	\N
24	63ccdce86fe1e8804c0618c7a9e10097	817013ac-1e1f-475d-ad86-f092c4b98887	ai.inference	2026-11-24 19:21:43.27131+00	0	OK	\N
25	63ccdce86fe1e8804c0618c7a9e10097	817013ac-1e1f-475d-ad86-f092c4b98887	output.validation	2026-11-24 19:21:43.271525+00	0	OK	\N
26	63ccdce86fe1e8804c0618c7a9e10097	817013ac-1e1f-475d-ad86-f092c4b98887	db.save_extraction	2026-11-24 19:21:43.271769+00	0	OK	\N
27	63ccdce86fe1e8804c0618c7a9e10097	\N	graph.build	2026-11-24 19:21:43.280466+00	13	OK	\N
28	63ccdce86fe1e8804c0618c7a9e10097	\N	rules.evaluate	2026-11-24 19:21:43.293905+00	5	OK	\N
29	63ccdce86fe1e8804c0618c7a9e10097	\N	db.save_findings	2026-11-24 19:21:43.299576+00	0	OK	\N
30	0d018e297ceaf4fc37e1c39c95383e1b	a67a24d3-d8db-4896-92dc-72dcb1f19bc9	db.read_document	2026-11-24 19:21:43.306991+00	0	OK	\N
31	0d018e297ceaf4fc37e1c39c95383e1b	a67a24d3-d8db-4896-92dc-72dcb1f19bc9	ai.inference	2026-11-24 19:21:43.307185+00	0	OK	\N
32	0d018e297ceaf4fc37e1c39c95383e1b	a67a24d3-d8db-4896-92dc-72dcb1f19bc9	output.validation	2026-11-24 19:21:43.307402+00	0	OK	\N
33	0d018e297ceaf4fc37e1c39c95383e1b	a67a24d3-d8db-4896-92dc-72dcb1f19bc9	db.save_extraction	2026-11-24 19:21:43.307631+00	0	OK	\N
34	0d018e297ceaf4fc37e1c39c95383e1b	a59cae7b-8c73-475b-920d-1ebf1675df69	db.read_document	2026-11-24 19:21:43.313713+00	0	OK	\N
35	0d018e297ceaf4fc37e1c39c95383e1b	a59cae7b-8c73-475b-920d-1ebf1675df69	ai.inference	2026-11-24 19:21:43.313913+00	0	OK	\N
36	0d018e297ceaf4fc37e1c39c95383e1b	a59cae7b-8c73-475b-920d-1ebf1675df69	output.validation	2026-11-24 19:21:43.31415+00	0	OK	\N
37	0d018e297ceaf4fc37e1c39c95383e1b	a59cae7b-8c73-475b-920d-1ebf1675df69	db.save_extraction	2026-11-24 19:21:43.314394+00	0	OK	\N
38	0d018e297ceaf4fc37e1c39c95383e1b	d269c7da-0c85-4445-954b-fe5504740111	db.read_document	2026-11-24 19:21:43.320382+00	0	OK	\N
39	0d018e297ceaf4fc37e1c39c95383e1b	d269c7da-0c85-4445-954b-fe5504740111	ai.inference	2026-11-24 19:21:43.320552+00	0	OK	\N
40	0d018e297ceaf4fc37e1c39c95383e1b	d269c7da-0c85-4445-954b-fe5504740111	output.validation	2026-11-24 19:21:43.32079+00	0	OK	\N
41	0d018e297ceaf4fc37e1c39c95383e1b	d269c7da-0c85-4445-954b-fe5504740111	db.save_extraction	2026-11-24 19:21:43.321005+00	0	OK	\N
42	0d018e297ceaf4fc37e1c39c95383e1b	\N	graph.build	2026-11-24 19:21:43.326051+00	16	OK	\N
43	0d018e297ceaf4fc37e1c39c95383e1b	\N	rules.evaluate	2026-11-24 19:21:43.343004+00	6	OK	\N
44	0d018e297ceaf4fc37e1c39c95383e1b	\N	rag.retrieve	2026-11-24 19:21:43.349389+00	397	ERROR	search_error
45	0d018e297ceaf4fc37e1c39c95383e1b	\N	db.save_findings	2026-11-24 19:21:43.750708+00	1	OK	\N
46	a18fc56278378c905eee09f23582ca36	38bd7f19-0df9-4325-a325-3f9276e9789f	db.read_document	2026-11-24 19:21:43.761067+00	0	OK	\N
47	a18fc56278378c905eee09f23582ca36	38bd7f19-0df9-4325-a325-3f9276e9789f	ai.inference	2026-11-24 19:21:43.761266+00	0	OK	\N
48	a18fc56278378c905eee09f23582ca36	38bd7f19-0df9-4325-a325-3f9276e9789f	output.validation	2026-11-24 19:21:43.761511+00	0	OK	\N
49	a18fc56278378c905eee09f23582ca36	38bd7f19-0df9-4325-a325-3f9276e9789f	db.save_extraction	2026-11-24 19:21:43.761807+00	0	OK	\N
50	a18fc56278378c905eee09f23582ca36	168c7a4f-1913-4a2f-9cd5-52978000ec8c	db.read_document	2026-11-24 19:21:43.767703+00	0	OK	\N
51	a18fc56278378c905eee09f23582ca36	168c7a4f-1913-4a2f-9cd5-52978000ec8c	ai.inference	2026-11-24 19:21:43.767901+00	0	OK	\N
52	a18fc56278378c905eee09f23582ca36	168c7a4f-1913-4a2f-9cd5-52978000ec8c	output.validation	2026-11-24 19:21:43.76811+00	0	OK	\N
53	a18fc56278378c905eee09f23582ca36	168c7a4f-1913-4a2f-9cd5-52978000ec8c	db.save_extraction	2026-11-24 19:21:43.76835+00	0	OK	\N
54	a18fc56278378c905eee09f23582ca36	\N	graph.build	2026-11-24 19:21:43.774084+00	14	OK	\N
55	a18fc56278378c905eee09f23582ca36	\N	rules.evaluate	2026-11-24 19:21:43.788973+00	5	OK	\N
56	a18fc56278378c905eee09f23582ca36	\N	db.save_findings	2026-11-24 19:21:43.794508+00	0	OK	\N
57	acb1fbffa87faf12ece4a5f3bd6b72e1	6e0d4c44-bf8c-494d-b7fd-80bab03cd2ff	db.read_document	2026-11-24 19:21:43.801835+00	0	OK	\N
58	acb1fbffa87faf12ece4a5f3bd6b72e1	6e0d4c44-bf8c-494d-b7fd-80bab03cd2ff	ai.inference	2026-11-24 19:21:43.802011+00	0	OK	\N
59	acb1fbffa87faf12ece4a5f3bd6b72e1	6e0d4c44-bf8c-494d-b7fd-80bab03cd2ff	output.validation	2026-11-24 19:21:43.802225+00	0	OK	\N
60	acb1fbffa87faf12ece4a5f3bd6b72e1	6e0d4c44-bf8c-494d-b7fd-80bab03cd2ff	db.save_extraction	2026-11-24 19:21:43.802468+00	0	OK	\N
61	acb1fbffa87faf12ece4a5f3bd6b72e1	03dfee86-7e81-4cec-9e41-5aef83659783	db.read_document	2026-11-24 19:21:43.807862+00	0	OK	\N
62	acb1fbffa87faf12ece4a5f3bd6b72e1	03dfee86-7e81-4cec-9e41-5aef83659783	ai.inference	2026-11-24 19:21:43.80803+00	0	OK	\N
63	acb1fbffa87faf12ece4a5f3bd6b72e1	03dfee86-7e81-4cec-9e41-5aef83659783	output.validation	2026-11-24 19:21:43.808247+00	0	OK	\N
64	acb1fbffa87faf12ece4a5f3bd6b72e1	03dfee86-7e81-4cec-9e41-5aef83659783	db.save_extraction	2026-11-24 19:21:43.808479+00	0	OK	\N
65	acb1fbffa87faf12ece4a5f3bd6b72e1	a9c02dfb-a3ad-46a5-a7b0-8475f72b5e7e	db.read_document	2026-11-24 19:21:43.814077+00	0	OK	\N
66	acb1fbffa87faf12ece4a5f3bd6b72e1	a9c02dfb-a3ad-46a5-a7b0-8475f72b5e7e	ai.inference	2026-11-24 19:21:43.814244+00	0	OK	\N
67	acb1fbffa87faf12ece4a5f3bd6b72e1	a9c02dfb-a3ad-46a5-a7b0-8475f72b5e7e	output.validation	2026-11-24 19:21:43.814448+00	0	OK	\N
68	acb1fbffa87faf12ece4a5f3bd6b72e1	a9c02dfb-a3ad-46a5-a7b0-8475f72b5e7e	db.save_extraction	2026-11-24 19:21:43.814655+00	0	OK	\N
69	acb1fbffa87faf12ece4a5f3bd6b72e1	\N	graph.build	2026-11-24 19:21:43.819487+00	17	OK	\N
70	acb1fbffa87faf12ece4a5f3bd6b72e1	\N	rules.evaluate	2026-11-24 19:21:43.836656+00	6	OK	\N
71	acb1fbffa87faf12ece4a5f3bd6b72e1	\N	rag.retrieve	2026-11-24 19:21:43.843054+00	312	ERROR	search_error
72	acb1fbffa87faf12ece4a5f3bd6b72e1	\N	db.save_findings	2026-11-24 19:21:44.157657+00	1	OK	\N
73	8e4d01828e4099f9c5ff3442bbea3828	cd9c7b8d-6435-49f9-b05b-7f9e9c4f68ab	db.read_document	2026-11-24 19:21:44.167328+00	0	OK	\N
74	8e4d01828e4099f9c5ff3442bbea3828	cd9c7b8d-6435-49f9-b05b-7f9e9c4f68ab	ai.inference	2026-11-24 19:21:44.167537+00	0	OK	\N
75	8e4d01828e4099f9c5ff3442bbea3828	cd9c7b8d-6435-49f9-b05b-7f9e9c4f68ab	output.validation	2026-11-24 19:21:44.167803+00	0	OK	\N
76	8e4d01828e4099f9c5ff3442bbea3828	cd9c7b8d-6435-49f9-b05b-7f9e9c4f68ab	db.save_extraction	2026-11-24 19:21:44.168065+00	0	OK	\N
77	8e4d01828e4099f9c5ff3442bbea3828	303e99a6-2727-43ec-be94-6c1624499058	db.read_document	2026-11-24 19:21:44.173713+00	0	OK	\N
78	8e4d01828e4099f9c5ff3442bbea3828	303e99a6-2727-43ec-be94-6c1624499058	ai.inference	2026-11-24 19:21:44.173911+00	0	OK	\N
79	8e4d01828e4099f9c5ff3442bbea3828	303e99a6-2727-43ec-be94-6c1624499058	output.validation	2026-11-24 19:21:44.174131+00	0	OK	\N
80	8e4d01828e4099f9c5ff3442bbea3828	303e99a6-2727-43ec-be94-6c1624499058	db.save_extraction	2026-11-24 19:21:44.174356+00	0	OK	\N
81	8e4d01828e4099f9c5ff3442bbea3828	\N	graph.build	2026-11-24 19:21:44.181049+00	12	OK	\N
82	8e4d01828e4099f9c5ff3442bbea3828	\N	rules.evaluate	2026-11-24 19:21:44.194108+00	5	OK	\N
83	8e4d01828e4099f9c5ff3442bbea3828	\N	rag.retrieve	2026-11-24 19:21:44.199885+00	291	ERROR	search_error
84	8e4d01828e4099f9c5ff3442bbea3828	\N	db.save_findings	2026-11-24 19:21:44.493653+00	1	OK	\N
85	7d4760385d58868f3d1ef3833756fed4	6bfc51fd-70e6-4357-b0fb-ca9a699aea82	db.read_document	2026-11-24 19:21:44.503128+00	0	OK	\N
86	7d4760385d58868f3d1ef3833756fed4	6bfc51fd-70e6-4357-b0fb-ca9a699aea82	ai.inference	2026-11-24 19:21:44.503308+00	0	OK	\N
87	7d4760385d58868f3d1ef3833756fed4	6bfc51fd-70e6-4357-b0fb-ca9a699aea82	output.validation	2026-11-24 19:21:44.503679+00	0	OK	\N
88	7d4760385d58868f3d1ef3833756fed4	6bfc51fd-70e6-4357-b0fb-ca9a699aea82	db.save_extraction	2026-11-24 19:21:44.504063+00	0	OK	\N
89	7d4760385d58868f3d1ef3833756fed4	c46bd84c-0ba0-4a06-be1e-61a6ff8dfe32	db.read_document	2026-11-24 19:21:44.510082+00	0	OK	\N
90	7d4760385d58868f3d1ef3833756fed4	c46bd84c-0ba0-4a06-be1e-61a6ff8dfe32	ai.inference	2026-11-24 19:21:44.510259+00	0	OK	\N
91	7d4760385d58868f3d1ef3833756fed4	c46bd84c-0ba0-4a06-be1e-61a6ff8dfe32	output.validation	2026-11-24 19:21:44.510428+00	0	OK	\N
92	7d4760385d58868f3d1ef3833756fed4	c46bd84c-0ba0-4a06-be1e-61a6ff8dfe32	db.save_extraction	2026-11-24 19:21:44.510597+00	0	OK	\N
93	7d4760385d58868f3d1ef3833756fed4	\N	graph.build	2026-11-24 19:21:44.515288+00	12	OK	\N
94	7d4760385d58868f3d1ef3833756fed4	\N	rules.evaluate	2026-11-24 19:21:44.527943+00	5	OK	\N
95	7d4760385d58868f3d1ef3833756fed4	\N	db.save_findings	2026-11-24 19:21:44.533431+00	0	OK	\N
96	45a3ade29c48d14771bfb7d0461894b9	a1dc3183-2739-4b4f-81d4-4884c63fd716	db.read_document	2026-11-24 19:21:44.54063+00	0	OK	\N
97	45a3ade29c48d14771bfb7d0461894b9	a1dc3183-2739-4b4f-81d4-4884c63fd716	ai.inference	2026-11-24 19:21:44.540824+00	0	OK	\N
98	45a3ade29c48d14771bfb7d0461894b9	a1dc3183-2739-4b4f-81d4-4884c63fd716	output.validation	2026-11-24 19:21:44.541034+00	0	OK	\N
99	45a3ade29c48d14771bfb7d0461894b9	a1dc3183-2739-4b4f-81d4-4884c63fd716	db.save_extraction	2026-11-24 19:21:44.541253+00	0	OK	\N
100	45a3ade29c48d14771bfb7d0461894b9	2b009b83-7fbd-41df-ace3-78a9ffdbf27d	db.read_document	2026-11-24 19:21:44.546609+00	0	OK	\N
101	45a3ade29c48d14771bfb7d0461894b9	2b009b83-7fbd-41df-ace3-78a9ffdbf27d	ai.inference	2026-11-24 19:21:44.546789+00	0	OK	\N
102	45a3ade29c48d14771bfb7d0461894b9	2b009b83-7fbd-41df-ace3-78a9ffdbf27d	output.validation	2026-11-24 19:21:44.546991+00	0	OK	\N
103	45a3ade29c48d14771bfb7d0461894b9	2b009b83-7fbd-41df-ace3-78a9ffdbf27d	db.save_extraction	2026-11-24 19:21:44.547211+00	0	OK	\N
104	45a3ade29c48d14771bfb7d0461894b9	2e2ca20e-3f26-4020-9c89-edf5e3c094d4	db.read_document	2026-11-24 19:21:44.55281+00	0	OK	\N
105	45a3ade29c48d14771bfb7d0461894b9	2e2ca20e-3f26-4020-9c89-edf5e3c094d4	ai.inference	2026-11-24 19:21:44.552976+00	0	OK	\N
106	45a3ade29c48d14771bfb7d0461894b9	2e2ca20e-3f26-4020-9c89-edf5e3c094d4	output.validation	2026-11-24 19:21:44.553175+00	0	OK	\N
107	45a3ade29c48d14771bfb7d0461894b9	2e2ca20e-3f26-4020-9c89-edf5e3c094d4	db.save_extraction	2026-11-24 19:21:44.553381+00	0	OK	\N
108	45a3ade29c48d14771bfb7d0461894b9	\N	graph.build	2026-11-24 19:21:44.558133+00	18	OK	\N
109	45a3ade29c48d14771bfb7d0461894b9	\N	rules.evaluate	2026-11-24 19:21:44.576485+00	5	OK	\N
110	45a3ade29c48d14771bfb7d0461894b9	\N	db.save_findings	2026-11-24 19:21:44.582316+00	0	OK	\N
111	6a105378c0ba72477c70251ceb2e10d7	1297dcca-f6d0-4683-9b79-f0271834c052	db.read_document	2026-11-24 19:21:44.589258+00	0	OK	\N
112	6a105378c0ba72477c70251ceb2e10d7	1297dcca-f6d0-4683-9b79-f0271834c052	ai.inference	2026-11-24 19:21:44.589452+00	0	OK	\N
113	6a105378c0ba72477c70251ceb2e10d7	1297dcca-f6d0-4683-9b79-f0271834c052	output.validation	2026-11-24 19:21:44.589706+00	0	OK	\N
114	6a105378c0ba72477c70251ceb2e10d7	1297dcca-f6d0-4683-9b79-f0271834c052	db.save_extraction	2026-11-24 19:21:44.589981+00	0	OK	\N
115	6a105378c0ba72477c70251ceb2e10d7	711e16b3-9744-44f9-81fe-1c5ee891acf1	db.read_document	2026-11-24 19:21:44.595466+00	0	OK	\N
116	6a105378c0ba72477c70251ceb2e10d7	711e16b3-9744-44f9-81fe-1c5ee891acf1	ai.inference	2026-11-24 19:21:44.595632+00	0	OK	\N
117	6a105378c0ba72477c70251ceb2e10d7	711e16b3-9744-44f9-81fe-1c5ee891acf1	output.validation	2026-11-24 19:21:44.595855+00	0	OK	\N
118	6a105378c0ba72477c70251ceb2e10d7	711e16b3-9744-44f9-81fe-1c5ee891acf1	db.save_extraction	2026-11-24 19:21:44.596064+00	0	OK	\N
119	6a105378c0ba72477c70251ceb2e10d7	\N	graph.build	2026-11-24 19:21:44.600704+00	12	OK	\N
120	6a105378c0ba72477c70251ceb2e10d7	\N	rules.evaluate	2026-11-24 19:21:44.613114+00	5	OK	\N
121	6a105378c0ba72477c70251ceb2e10d7	\N	db.save_findings	2026-11-24 19:21:44.618437+00	0	OK	\N
122	45f06b0696e893fbeb78b6f420832d3d	5789e8ae-6c3a-4933-af58-02dd47c886f5	db.read_document	2026-11-24 19:21:44.624938+00	0	OK	\N
123	45f06b0696e893fbeb78b6f420832d3d	5789e8ae-6c3a-4933-af58-02dd47c886f5	ai.inference	2026-11-24 19:21:44.625106+00	0	OK	\N
124	45f06b0696e893fbeb78b6f420832d3d	5789e8ae-6c3a-4933-af58-02dd47c886f5	output.validation	2026-11-24 19:21:44.625375+00	0	OK	\N
125	45f06b0696e893fbeb78b6f420832d3d	5789e8ae-6c3a-4933-af58-02dd47c886f5	db.save_extraction	2026-11-24 19:21:44.625676+00	0	OK	\N
126	45f06b0696e893fbeb78b6f420832d3d	f4e88c74-b55f-40d9-8170-ecc2daa1c7bd	db.read_document	2026-11-24 19:21:44.631189+00	0	OK	\N
127	45f06b0696e893fbeb78b6f420832d3d	f4e88c74-b55f-40d9-8170-ecc2daa1c7bd	ai.inference	2026-11-24 19:21:44.631357+00	0	OK	\N
128	45f06b0696e893fbeb78b6f420832d3d	f4e88c74-b55f-40d9-8170-ecc2daa1c7bd	output.validation	2026-11-24 19:21:44.631604+00	0	OK	\N
129	45f06b0696e893fbeb78b6f420832d3d	f4e88c74-b55f-40d9-8170-ecc2daa1c7bd	db.save_extraction	2026-11-24 19:21:44.631873+00	0	OK	\N
130	45f06b0696e893fbeb78b6f420832d3d	6923c59b-ac8a-4f1a-bb87-a0f8170eb1ed	db.read_document	2026-11-24 19:21:44.637101+00	0	OK	\N
131	45f06b0696e893fbeb78b6f420832d3d	6923c59b-ac8a-4f1a-bb87-a0f8170eb1ed	ai.inference	2026-11-24 19:21:44.637268+00	0	OK	\N
132	45f06b0696e893fbeb78b6f420832d3d	6923c59b-ac8a-4f1a-bb87-a0f8170eb1ed	output.validation	2026-11-24 19:21:44.637468+00	0	OK	\N
133	45f06b0696e893fbeb78b6f420832d3d	6923c59b-ac8a-4f1a-bb87-a0f8170eb1ed	db.save_extraction	2026-11-24 19:21:44.63768+00	0	OK	\N
134	45f06b0696e893fbeb78b6f420832d3d	\N	graph.build	2026-11-24 19:21:44.642486+00	16	OK	\N
135	45f06b0696e893fbeb78b6f420832d3d	\N	rules.evaluate	2026-11-24 19:21:44.658895+00	6	OK	\N
136	45f06b0696e893fbeb78b6f420832d3d	\N	db.save_findings	2026-11-24 19:21:44.665457+00	0	OK	\N
137	a6a2c9848a9823170074e044bcdd1c88	08dacd85-2708-4e93-bcca-4b25f7882282	db.read_document	2026-11-24 19:21:44.671888+00	0	OK	\N
138	a6a2c9848a9823170074e044bcdd1c88	08dacd85-2708-4e93-bcca-4b25f7882282	ai.inference	2026-11-24 19:21:44.672055+00	0	OK	\N
139	a6a2c9848a9823170074e044bcdd1c88	08dacd85-2708-4e93-bcca-4b25f7882282	output.validation	2026-11-24 19:21:44.67226+00	0	OK	\N
140	a6a2c9848a9823170074e044bcdd1c88	08dacd85-2708-4e93-bcca-4b25f7882282	db.save_extraction	2026-11-24 19:21:44.672484+00	0	OK	\N
141	a6a2c9848a9823170074e044bcdd1c88	f7511254-ac2c-4e5c-a1b5-73184feca4bb	db.read_document	2026-11-24 19:21:44.680391+00	0	OK	\N
142	a6a2c9848a9823170074e044bcdd1c88	f7511254-ac2c-4e5c-a1b5-73184feca4bb	ai.inference	2026-11-24 19:21:44.68059+00	0	OK	\N
143	a6a2c9848a9823170074e044bcdd1c88	f7511254-ac2c-4e5c-a1b5-73184feca4bb	output.validation	2026-11-24 19:21:44.680918+00	0	OK	\N
144	a6a2c9848a9823170074e044bcdd1c88	f7511254-ac2c-4e5c-a1b5-73184feca4bb	db.save_extraction	2026-11-24 19:21:44.68115+00	0	OK	\N
145	a6a2c9848a9823170074e044bcdd1c88	bcf83b4f-35ba-41e1-bfb6-4af6474b638b	db.read_document	2026-11-24 19:21:44.6866+00	0	OK	\N
146	a6a2c9848a9823170074e044bcdd1c88	bcf83b4f-35ba-41e1-bfb6-4af6474b638b	ai.inference	2026-11-24 19:21:44.686785+00	0	OK	\N
147	a6a2c9848a9823170074e044bcdd1c88	bcf83b4f-35ba-41e1-bfb6-4af6474b638b	output.validation	2026-11-24 19:21:44.686986+00	0	OK	\N
148	a6a2c9848a9823170074e044bcdd1c88	bcf83b4f-35ba-41e1-bfb6-4af6474b638b	db.save_extraction	2026-11-24 19:21:44.687201+00	0	OK	\N
149	a6a2c9848a9823170074e044bcdd1c88	\N	graph.build	2026-11-24 19:21:44.6923+00	16	OK	\N
150	a6a2c9848a9823170074e044bcdd1c88	\N	rules.evaluate	2026-11-24 19:21:44.709112+00	5	OK	\N
151	a6a2c9848a9823170074e044bcdd1c88	\N	db.save_findings	2026-11-24 19:21:44.715184+00	0	OK	\N
152	e10194000e913163660348398fcd86f0	88c4ed46-0080-499e-95b2-25051b307bcf	db.read_document	2026-11-24 19:21:44.721415+00	0	OK	\N
153	e10194000e913163660348398fcd86f0	88c4ed46-0080-499e-95b2-25051b307bcf	ai.inference	2026-11-24 19:21:44.721584+00	0	OK	\N
154	e10194000e913163660348398fcd86f0	88c4ed46-0080-499e-95b2-25051b307bcf	output.validation	2026-11-24 19:21:44.721811+00	0	OK	\N
155	e10194000e913163660348398fcd86f0	88c4ed46-0080-499e-95b2-25051b307bcf	db.save_extraction	2026-11-24 19:21:44.722028+00	0	OK	\N
156	e10194000e913163660348398fcd86f0	cb725cf5-7690-46d1-a09b-09d96d175578	db.read_document	2026-11-24 19:21:44.727717+00	0	OK	\N
157	e10194000e913163660348398fcd86f0	cb725cf5-7690-46d1-a09b-09d96d175578	ai.inference	2026-11-24 19:21:44.72791+00	0	OK	\N
158	e10194000e913163660348398fcd86f0	cb725cf5-7690-46d1-a09b-09d96d175578	output.validation	2026-11-24 19:21:44.728112+00	0	OK	\N
159	e10194000e913163660348398fcd86f0	cb725cf5-7690-46d1-a09b-09d96d175578	db.save_extraction	2026-11-24 19:21:44.728324+00	0	OK	\N
160	e10194000e913163660348398fcd86f0	\N	graph.build	2026-11-24 19:21:44.732916+00	12	OK	\N
161	e10194000e913163660348398fcd86f0	\N	rules.evaluate	2026-11-24 19:21:44.74518+00	5	OK	\N
162	e10194000e913163660348398fcd86f0	\N	db.save_findings	2026-11-24 19:21:44.750447+00	0	OK	\N
163	5b13c8229b55282fcc0c3b5a5e1ff0a2	7069cc4c-0033-44d6-857c-14f7acfe7f48	db.read_document	2026-11-24 19:21:44.757504+00	0	OK	\N
164	5b13c8229b55282fcc0c3b5a5e1ff0a2	7069cc4c-0033-44d6-857c-14f7acfe7f48	ai.inference	2026-11-24 19:21:44.757696+00	0	OK	\N
165	5b13c8229b55282fcc0c3b5a5e1ff0a2	7069cc4c-0033-44d6-857c-14f7acfe7f48	output.validation	2026-11-24 19:21:44.757931+00	0	OK	\N
166	5b13c8229b55282fcc0c3b5a5e1ff0a2	7069cc4c-0033-44d6-857c-14f7acfe7f48	db.save_extraction	2026-11-24 19:21:44.758144+00	0	OK	\N
167	5b13c8229b55282fcc0c3b5a5e1ff0a2	c71dc9e6-b954-4f78-aacf-93d938bd6adf	db.read_document	2026-11-24 19:21:44.76329+00	0	OK	\N
168	5b13c8229b55282fcc0c3b5a5e1ff0a2	c71dc9e6-b954-4f78-aacf-93d938bd6adf	ai.inference	2026-11-24 19:21:44.763457+00	0	OK	\N
169	5b13c8229b55282fcc0c3b5a5e1ff0a2	c71dc9e6-b954-4f78-aacf-93d938bd6adf	output.validation	2026-11-24 19:21:44.763661+00	0	OK	\N
170	5b13c8229b55282fcc0c3b5a5e1ff0a2	c71dc9e6-b954-4f78-aacf-93d938bd6adf	db.save_extraction	2026-11-24 19:21:44.763902+00	0	OK	\N
171	5b13c8229b55282fcc0c3b5a5e1ff0a2	\N	graph.build	2026-11-24 19:21:44.768385+00	11	OK	\N
172	5b13c8229b55282fcc0c3b5a5e1ff0a2	\N	rules.evaluate	2026-11-24 19:21:44.780394+00	6	OK	\N
173	5b13c8229b55282fcc0c3b5a5e1ff0a2	\N	db.save_findings	2026-11-24 19:21:44.787288+00	0	OK	\N
174	22b461a549103a0d711a3cf292bc4d10	eb3dccdf-56e9-4e50-a59e-52472afd85a0	db.read_document	2026-11-24 19:21:44.794344+00	0	OK	\N
175	22b461a549103a0d711a3cf292bc4d10	eb3dccdf-56e9-4e50-a59e-52472afd85a0	ai.inference	2026-11-24 19:21:44.794518+00	0	OK	\N
176	22b461a549103a0d711a3cf292bc4d10	eb3dccdf-56e9-4e50-a59e-52472afd85a0	output.validation	2026-11-24 19:21:44.794759+00	0	OK	\N
177	22b461a549103a0d711a3cf292bc4d10	eb3dccdf-56e9-4e50-a59e-52472afd85a0	db.save_extraction	2026-11-24 19:21:44.795007+00	0	OK	\N
178	22b461a549103a0d711a3cf292bc4d10	b3a84792-82d2-4ed1-b974-77b6e2c05d6c	db.read_document	2026-11-24 19:21:44.800285+00	0	OK	\N
179	22b461a549103a0d711a3cf292bc4d10	b3a84792-82d2-4ed1-b974-77b6e2c05d6c	ai.inference	2026-11-24 19:21:44.800466+00	0	OK	\N
180	22b461a549103a0d711a3cf292bc4d10	b3a84792-82d2-4ed1-b974-77b6e2c05d6c	output.validation	2026-11-24 19:21:44.800684+00	0	OK	\N
181	22b461a549103a0d711a3cf292bc4d10	b3a84792-82d2-4ed1-b974-77b6e2c05d6c	db.save_extraction	2026-11-24 19:21:44.800943+00	0	OK	\N
182	22b461a549103a0d711a3cf292bc4d10	\N	graph.build	2026-11-24 19:21:44.805704+00	12	OK	\N
183	22b461a549103a0d711a3cf292bc4d10	\N	rules.evaluate	2026-11-24 19:21:44.817921+00	6	OK	\N
184	22b461a549103a0d711a3cf292bc4d10	\N	db.save_findings	2026-11-24 19:21:44.824502+00	0	OK	\N
185	e54aaf113f8d37be7c31ba7876a7cc5a	5387f58c-c793-468e-919c-60f6b07c5629	db.read_document	2026-11-24 19:21:44.831411+00	0	OK	\N
186	e54aaf113f8d37be7c31ba7876a7cc5a	5387f58c-c793-468e-919c-60f6b07c5629	ai.inference	2026-11-24 19:21:44.831612+00	0	OK	\N
187	e54aaf113f8d37be7c31ba7876a7cc5a	5387f58c-c793-468e-919c-60f6b07c5629	output.validation	2026-11-24 19:21:44.831868+00	0	OK	\N
188	e54aaf113f8d37be7c31ba7876a7cc5a	5387f58c-c793-468e-919c-60f6b07c5629	db.save_extraction	2026-11-24 19:21:44.832108+00	0	OK	\N
189	e54aaf113f8d37be7c31ba7876a7cc5a	\N	graph.build	2026-11-24 19:21:44.837433+00	10	OK	\N
190	e54aaf113f8d37be7c31ba7876a7cc5a	\N	rules.evaluate	2026-11-24 19:21:44.847924+00	3	OK	\N
191	e54aaf113f8d37be7c31ba7876a7cc5a	\N	rag.retrieve	2026-11-24 19:21:44.852022+00	362	ERROR	search_error
192	e54aaf113f8d37be7c31ba7876a7cc5a	\N	db.save_findings	2026-11-24 19:21:45.216816+00	1	OK	\N
193	5e7eb7e9c5e7c71f685c24bc45aa8ab9	f2c64027-38c3-457f-befb-44271edda22b	db.read_document	2026-11-24 19:21:45.225575+00	0	OK	\N
194	5e7eb7e9c5e7c71f685c24bc45aa8ab9	f2c64027-38c3-457f-befb-44271edda22b	ai.inference	2026-11-24 19:21:45.225771+00	0	OK	\N
195	5e7eb7e9c5e7c71f685c24bc45aa8ab9	f2c64027-38c3-457f-befb-44271edda22b	output.validation	2026-11-24 19:21:45.225992+00	0	OK	\N
196	5e7eb7e9c5e7c71f685c24bc45aa8ab9	f2c64027-38c3-457f-befb-44271edda22b	db.save_extraction	2026-11-24 19:21:45.226249+00	0	OK	\N
197	5e7eb7e9c5e7c71f685c24bc45aa8ab9	7ee4d9e7-7a4d-4ac6-b3e9-22e26ca123dc	db.read_document	2026-11-24 19:21:45.235068+00	0	OK	\N
198	5e7eb7e9c5e7c71f685c24bc45aa8ab9	7ee4d9e7-7a4d-4ac6-b3e9-22e26ca123dc	ai.inference	2026-11-24 19:21:45.235235+00	0	OK	\N
199	5e7eb7e9c5e7c71f685c24bc45aa8ab9	7ee4d9e7-7a4d-4ac6-b3e9-22e26ca123dc	output.validation	2026-11-24 19:21:45.235438+00	0	OK	\N
200	5e7eb7e9c5e7c71f685c24bc45aa8ab9	7ee4d9e7-7a4d-4ac6-b3e9-22e26ca123dc	db.save_extraction	2026-11-24 19:21:45.23566+00	0	OK	\N
201	5e7eb7e9c5e7c71f685c24bc45aa8ab9	5849155b-a50b-4e06-b786-7eb35800fdd9	db.read_document	2026-11-24 19:21:45.241745+00	0	OK	\N
202	5e7eb7e9c5e7c71f685c24bc45aa8ab9	5849155b-a50b-4e06-b786-7eb35800fdd9	ai.inference	2026-11-24 19:21:45.241916+00	0	OK	\N
203	5e7eb7e9c5e7c71f685c24bc45aa8ab9	5849155b-a50b-4e06-b786-7eb35800fdd9	output.validation	2026-11-24 19:21:45.242126+00	0	OK	\N
204	5e7eb7e9c5e7c71f685c24bc45aa8ab9	5849155b-a50b-4e06-b786-7eb35800fdd9	db.save_extraction	2026-11-24 19:21:45.242329+00	0	OK	\N
205	5e7eb7e9c5e7c71f685c24bc45aa8ab9	\N	graph.build	2026-11-24 19:21:45.247236+00	16	OK	\N
206	5e7eb7e9c5e7c71f685c24bc45aa8ab9	\N	rules.evaluate	2026-11-24 19:21:45.263693+00	8	OK	\N
207	5e7eb7e9c5e7c71f685c24bc45aa8ab9	\N	db.save_findings	2026-11-24 19:21:45.272257+00	0	OK	\N
208	9ee9ebad4c882a0213a9e12f9163a548	2387a3a8-1a78-4d3c-a465-5ea971a31fe1	db.read_document	2026-11-24 19:21:45.278419+00	0	OK	\N
209	9ee9ebad4c882a0213a9e12f9163a548	2387a3a8-1a78-4d3c-a465-5ea971a31fe1	ai.inference	2026-11-24 19:21:45.278598+00	0	OK	\N
210	9ee9ebad4c882a0213a9e12f9163a548	2387a3a8-1a78-4d3c-a465-5ea971a31fe1	output.validation	2026-11-24 19:21:45.278825+00	0	OK	\N
211	9ee9ebad4c882a0213a9e12f9163a548	2387a3a8-1a78-4d3c-a465-5ea971a31fe1	db.save_extraction	2026-11-24 19:21:45.279055+00	0	OK	\N
212	9ee9ebad4c882a0213a9e12f9163a548	518376e6-396b-4844-95f0-bee13cb6aa65	db.read_document	2026-11-24 19:21:45.284632+00	0	OK	\N
213	9ee9ebad4c882a0213a9e12f9163a548	518376e6-396b-4844-95f0-bee13cb6aa65	ai.inference	2026-11-24 19:21:45.284821+00	0	OK	\N
214	9ee9ebad4c882a0213a9e12f9163a548	518376e6-396b-4844-95f0-bee13cb6aa65	output.validation	2026-11-24 19:21:45.285024+00	0	OK	\N
215	9ee9ebad4c882a0213a9e12f9163a548	518376e6-396b-4844-95f0-bee13cb6aa65	db.save_extraction	2026-11-24 19:21:45.285249+00	0	OK	\N
216	9ee9ebad4c882a0213a9e12f9163a548	771bc4af-f132-4e87-b0b0-8c2027ae6058	db.read_document	2026-11-24 19:21:45.290646+00	0	OK	\N
217	9ee9ebad4c882a0213a9e12f9163a548	771bc4af-f132-4e87-b0b0-8c2027ae6058	ai.inference	2026-11-24 19:21:45.290833+00	0	OK	\N
218	9ee9ebad4c882a0213a9e12f9163a548	771bc4af-f132-4e87-b0b0-8c2027ae6058	output.validation	2026-11-24 19:21:45.291034+00	0	OK	\N
219	9ee9ebad4c882a0213a9e12f9163a548	771bc4af-f132-4e87-b0b0-8c2027ae6058	db.save_extraction	2026-11-24 19:21:45.291233+00	0	OK	\N
220	9ee9ebad4c882a0213a9e12f9163a548	\N	graph.build	2026-11-24 19:21:45.296261+00	16	OK	\N
221	9ee9ebad4c882a0213a9e12f9163a548	\N	rules.evaluate	2026-11-24 19:21:45.312892+00	5	OK	\N
222	9ee9ebad4c882a0213a9e12f9163a548	\N	db.save_findings	2026-11-24 19:21:45.318894+00	0	OK	\N
223	76f76608a62261acdfa30d8d6375a245	a58b2b01-bd83-415b-b863-0b04afec2fe9	db.read_document	2026-11-24 19:21:45.325634+00	0	OK	\N
224	76f76608a62261acdfa30d8d6375a245	a58b2b01-bd83-415b-b863-0b04afec2fe9	ai.inference	2026-11-24 19:21:45.325842+00	0	OK	\N
225	76f76608a62261acdfa30d8d6375a245	a58b2b01-bd83-415b-b863-0b04afec2fe9	output.validation	2026-11-24 19:21:45.326064+00	0	OK	\N
226	76f76608a62261acdfa30d8d6375a245	a58b2b01-bd83-415b-b863-0b04afec2fe9	db.save_extraction	2026-11-24 19:21:45.326302+00	0	OK	\N
227	76f76608a62261acdfa30d8d6375a245	8828429e-2ea3-4845-83fd-dae6a079c3e2	db.read_document	2026-11-24 19:21:45.331614+00	0	OK	\N
228	76f76608a62261acdfa30d8d6375a245	8828429e-2ea3-4845-83fd-dae6a079c3e2	ai.inference	2026-11-24 19:21:45.331801+00	0	OK	\N
229	76f76608a62261acdfa30d8d6375a245	8828429e-2ea3-4845-83fd-dae6a079c3e2	output.validation	2026-11-24 19:21:45.332014+00	0	OK	\N
230	76f76608a62261acdfa30d8d6375a245	8828429e-2ea3-4845-83fd-dae6a079c3e2	db.save_extraction	2026-11-24 19:21:45.33223+00	0	OK	\N
231	76f76608a62261acdfa30d8d6375a245	\N	graph.build	2026-11-24 19:21:45.336892+00	11	OK	\N
232	76f76608a62261acdfa30d8d6375a245	\N	rules.evaluate	2026-11-24 19:21:45.348917+00	6	OK	\N
233	76f76608a62261acdfa30d8d6375a245	\N	db.save_findings	2026-11-24 19:21:45.3555+00	0	OK	\N
234	3f3e8f36a01cedfe5825e2143972b541	7eab15b9-0c77-4dd0-935d-d9ff77a9cb45	db.read_document	2026-11-24 19:21:45.362249+00	0	OK	\N
235	3f3e8f36a01cedfe5825e2143972b541	7eab15b9-0c77-4dd0-935d-d9ff77a9cb45	ai.inference	2026-11-24 19:21:45.36243+00	0	OK	\N
236	3f3e8f36a01cedfe5825e2143972b541	7eab15b9-0c77-4dd0-935d-d9ff77a9cb45	output.validation	2026-11-24 19:21:45.362654+00	0	OK	\N
237	3f3e8f36a01cedfe5825e2143972b541	7eab15b9-0c77-4dd0-935d-d9ff77a9cb45	db.save_extraction	2026-11-24 19:21:45.362888+00	0	OK	\N
238	3f3e8f36a01cedfe5825e2143972b541	7f5bb251-1b2a-469f-92a0-0aff5cc6ef6f	db.read_document	2026-11-24 19:21:45.368222+00	0	OK	\N
239	3f3e8f36a01cedfe5825e2143972b541	7f5bb251-1b2a-469f-92a0-0aff5cc6ef6f	ai.inference	2026-11-24 19:21:45.368399+00	0	OK	\N
240	3f3e8f36a01cedfe5825e2143972b541	7f5bb251-1b2a-469f-92a0-0aff5cc6ef6f	output.validation	2026-11-24 19:21:45.368606+00	0	OK	\N
241	3f3e8f36a01cedfe5825e2143972b541	7f5bb251-1b2a-469f-92a0-0aff5cc6ef6f	db.save_extraction	2026-11-24 19:21:45.368832+00	0	OK	\N
242	3f3e8f36a01cedfe5825e2143972b541	730d700d-087e-4289-a8ff-bd139781215e	db.read_document	2026-11-24 19:21:45.374097+00	0	OK	\N
243	3f3e8f36a01cedfe5825e2143972b541	730d700d-087e-4289-a8ff-bd139781215e	ai.inference	2026-11-24 19:21:45.374262+00	0	OK	\N
244	3f3e8f36a01cedfe5825e2143972b541	730d700d-087e-4289-a8ff-bd139781215e	output.validation	2026-11-24 19:21:45.374458+00	0	OK	\N
245	3f3e8f36a01cedfe5825e2143972b541	730d700d-087e-4289-a8ff-bd139781215e	db.save_extraction	2026-11-24 19:21:45.374672+00	0	OK	\N
246	3f3e8f36a01cedfe5825e2143972b541	\N	graph.build	2026-11-24 19:21:45.379577+00	16	OK	\N
247	3f3e8f36a01cedfe5825e2143972b541	\N	rules.evaluate	2026-11-24 19:21:45.395955+00	6	OK	\N
248	3f3e8f36a01cedfe5825e2143972b541	\N	db.save_findings	2026-11-24 19:21:45.402122+00	0	OK	\N
249	6b1115509cd1f9d058448aba62427a32	f9bc1d7b-ecd5-43b7-a7e0-bdbdd9bba860	db.read_document	2026-11-24 19:21:45.408906+00	0	OK	\N
250	6b1115509cd1f9d058448aba62427a32	f9bc1d7b-ecd5-43b7-a7e0-bdbdd9bba860	ai.inference	2026-11-24 19:21:45.409078+00	0	OK	\N
251	6b1115509cd1f9d058448aba62427a32	f9bc1d7b-ecd5-43b7-a7e0-bdbdd9bba860	output.validation	2026-11-24 19:21:45.409306+00	0	OK	\N
252	6b1115509cd1f9d058448aba62427a32	f9bc1d7b-ecd5-43b7-a7e0-bdbdd9bba860	db.save_extraction	2026-11-24 19:21:45.409524+00	0	OK	\N
253	6b1115509cd1f9d058448aba62427a32	7a6ce461-6931-42e2-a60f-3761abe76c88	db.read_document	2026-11-24 19:21:45.414834+00	0	OK	\N
254	6b1115509cd1f9d058448aba62427a32	7a6ce461-6931-42e2-a60f-3761abe76c88	ai.inference	2026-11-24 19:21:45.415012+00	0	OK	\N
255	6b1115509cd1f9d058448aba62427a32	7a6ce461-6931-42e2-a60f-3761abe76c88	output.validation	2026-11-24 19:21:45.41522+00	0	OK	\N
256	6b1115509cd1f9d058448aba62427a32	7a6ce461-6931-42e2-a60f-3761abe76c88	db.save_extraction	2026-11-24 19:21:45.415433+00	0	OK	\N
257	6b1115509cd1f9d058448aba62427a32	\N	graph.build	2026-11-24 19:21:45.420275+00	12	OK	\N
258	6b1115509cd1f9d058448aba62427a32	\N	rules.evaluate	2026-11-24 19:21:45.432702+00	5	OK	\N
259	6b1115509cd1f9d058448aba62427a32	\N	rag.retrieve	2026-11-24 19:21:45.438556+00	419	ERROR	search_error
260	6b1115509cd1f9d058448aba62427a32	\N	db.save_findings	2026-11-24 19:21:45.860009+00	1	OK	\N
261	92626cb2c6da82362fbea4ea5565c0c4	96154e27-d416-458a-8f04-f60ac3944421	db.read_document	2026-11-24 19:21:45.868236+00	0	OK	\N
262	92626cb2c6da82362fbea4ea5565c0c4	96154e27-d416-458a-8f04-f60ac3944421	ai.inference	2026-11-24 19:21:45.868402+00	0	OK	\N
263	92626cb2c6da82362fbea4ea5565c0c4	96154e27-d416-458a-8f04-f60ac3944421	output.validation	2026-11-24 19:21:45.868621+00	0	OK	\N
264	92626cb2c6da82362fbea4ea5565c0c4	96154e27-d416-458a-8f04-f60ac3944421	db.save_extraction	2026-11-24 19:21:45.868893+00	0	OK	\N
265	92626cb2c6da82362fbea4ea5565c0c4	af4cec20-fa17-434f-bd8f-fcfaaa148d50	db.read_document	2026-11-24 19:21:45.874238+00	0	OK	\N
266	92626cb2c6da82362fbea4ea5565c0c4	af4cec20-fa17-434f-bd8f-fcfaaa148d50	ai.inference	2026-11-24 19:21:45.874402+00	0	OK	\N
267	92626cb2c6da82362fbea4ea5565c0c4	af4cec20-fa17-434f-bd8f-fcfaaa148d50	output.validation	2026-11-24 19:21:45.87461+00	0	OK	\N
268	92626cb2c6da82362fbea4ea5565c0c4	af4cec20-fa17-434f-bd8f-fcfaaa148d50	db.save_extraction	2026-11-24 19:21:45.874861+00	0	OK	\N
269	92626cb2c6da82362fbea4ea5565c0c4	e545f9da-cde4-4563-ad1b-f16d2930f512	db.read_document	2026-11-24 19:21:45.879972+00	0	OK	\N
270	92626cb2c6da82362fbea4ea5565c0c4	e545f9da-cde4-4563-ad1b-f16d2930f512	ai.inference	2026-11-24 19:21:45.88014+00	0	OK	\N
271	92626cb2c6da82362fbea4ea5565c0c4	e545f9da-cde4-4563-ad1b-f16d2930f512	output.validation	2026-11-24 19:21:45.880338+00	0	OK	\N
272	92626cb2c6da82362fbea4ea5565c0c4	e545f9da-cde4-4563-ad1b-f16d2930f512	db.save_extraction	2026-11-24 19:21:45.880543+00	0	OK	\N
273	92626cb2c6da82362fbea4ea5565c0c4	\N	graph.build	2026-11-24 19:21:45.885073+00	16	OK	\N
274	92626cb2c6da82362fbea4ea5565c0c4	\N	rules.evaluate	2026-11-24 19:21:45.901885+00	8	OK	\N
275	92626cb2c6da82362fbea4ea5565c0c4	\N	db.save_findings	2026-11-24 19:21:45.910359+00	0	OK	\N
276	66cbf57b02a8a8f3eae77be4c196c29f	38c8806d-ad25-4653-87c3-91634f73d38c	db.read_document	2026-11-24 19:21:45.919147+00	0	OK	\N
277	66cbf57b02a8a8f3eae77be4c196c29f	38c8806d-ad25-4653-87c3-91634f73d38c	ai.inference	2026-11-24 19:21:45.919326+00	0	OK	\N
278	66cbf57b02a8a8f3eae77be4c196c29f	38c8806d-ad25-4653-87c3-91634f73d38c	output.validation	2026-11-24 19:21:45.919557+00	0	OK	\N
279	66cbf57b02a8a8f3eae77be4c196c29f	38c8806d-ad25-4653-87c3-91634f73d38c	db.save_extraction	2026-11-24 19:21:45.919828+00	0	OK	\N
280	66cbf57b02a8a8f3eae77be4c196c29f	db79a3ac-4b2e-4acc-85aa-dbbbcaf9e681	db.read_document	2026-11-24 19:21:45.925444+00	0	OK	\N
281	66cbf57b02a8a8f3eae77be4c196c29f	db79a3ac-4b2e-4acc-85aa-dbbbcaf9e681	ai.inference	2026-11-24 19:21:45.925639+00	0	OK	\N
282	66cbf57b02a8a8f3eae77be4c196c29f	db79a3ac-4b2e-4acc-85aa-dbbbcaf9e681	output.validation	2026-11-24 19:21:45.925865+00	0	OK	\N
283	66cbf57b02a8a8f3eae77be4c196c29f	db79a3ac-4b2e-4acc-85aa-dbbbcaf9e681	db.save_extraction	2026-11-24 19:21:45.926097+00	0	OK	\N
284	66cbf57b02a8a8f3eae77be4c196c29f	f60cf8cc-7778-4698-bd46-92c32c843ef3	db.read_document	2026-11-24 19:21:45.931861+00	0	OK	\N
285	66cbf57b02a8a8f3eae77be4c196c29f	f60cf8cc-7778-4698-bd46-92c32c843ef3	ai.inference	2026-11-24 19:21:45.932026+00	0	OK	\N
286	66cbf57b02a8a8f3eae77be4c196c29f	f60cf8cc-7778-4698-bd46-92c32c843ef3	output.validation	2026-11-24 19:21:45.932302+00	0	OK	\N
287	66cbf57b02a8a8f3eae77be4c196c29f	f60cf8cc-7778-4698-bd46-92c32c843ef3	db.save_extraction	2026-11-24 19:21:45.932599+00	0	OK	\N
288	66cbf57b02a8a8f3eae77be4c196c29f	\N	graph.build	2026-11-24 19:21:45.937548+00	16	OK	\N
289	66cbf57b02a8a8f3eae77be4c196c29f	\N	rules.evaluate	2026-11-24 19:21:45.954074+00	6	OK	\N
290	66cbf57b02a8a8f3eae77be4c196c29f	\N	db.save_findings	2026-11-24 19:21:45.961137+00	0	OK	\N
291	9b00ae006d83b7487e141ffa06734c24	23b9bbb6-427a-49a5-92b0-32def522e296	db.read_document	2026-11-24 19:21:45.968007+00	0	OK	\N
292	9b00ae006d83b7487e141ffa06734c24	23b9bbb6-427a-49a5-92b0-32def522e296	ai.inference	2026-11-24 19:21:45.968178+00	0	OK	\N
293	9b00ae006d83b7487e141ffa06734c24	23b9bbb6-427a-49a5-92b0-32def522e296	output.validation	2026-11-24 19:21:45.968398+00	0	OK	\N
294	9b00ae006d83b7487e141ffa06734c24	23b9bbb6-427a-49a5-92b0-32def522e296	db.save_extraction	2026-11-24 19:21:45.968627+00	0	OK	\N
295	9b00ae006d83b7487e141ffa06734c24	209ecde7-759e-43fb-b099-60596ea03f74	db.read_document	2026-11-24 19:21:45.974347+00	0	OK	\N
296	9b00ae006d83b7487e141ffa06734c24	209ecde7-759e-43fb-b099-60596ea03f74	ai.inference	2026-11-24 19:21:45.974513+00	0	OK	\N
297	9b00ae006d83b7487e141ffa06734c24	209ecde7-759e-43fb-b099-60596ea03f74	output.validation	2026-11-24 19:21:45.974715+00	0	OK	\N
298	9b00ae006d83b7487e141ffa06734c24	209ecde7-759e-43fb-b099-60596ea03f74	db.save_extraction	2026-11-24 19:21:45.974959+00	0	OK	\N
299	9b00ae006d83b7487e141ffa06734c24	\N	graph.build	2026-11-24 19:21:45.979547+00	12	OK	\N
300	9b00ae006d83b7487e141ffa06734c24	\N	rules.evaluate	2026-11-24 19:21:45.992018+00	37	OK	\N
301	9b00ae006d83b7487e141ffa06734c24	\N	db.save_findings	2026-11-24 19:21:46.029698+00	0	OK	\N
302	8771f93895ef97cb2527530123983bb3	14766ece-0aa3-42af-8d1f-06ed88de8aee	db.read_document	2026-11-24 19:21:46.036972+00	0	OK	\N
303	8771f93895ef97cb2527530123983bb3	14766ece-0aa3-42af-8d1f-06ed88de8aee	ai.inference	2026-11-24 19:21:46.037141+00	0	OK	\N
304	8771f93895ef97cb2527530123983bb3	14766ece-0aa3-42af-8d1f-06ed88de8aee	output.validation	2026-11-24 19:21:46.037399+00	0	OK	\N
305	8771f93895ef97cb2527530123983bb3	14766ece-0aa3-42af-8d1f-06ed88de8aee	db.save_extraction	2026-11-24 19:21:46.03767+00	0	OK	\N
306	8771f93895ef97cb2527530123983bb3	0965b627-ffc6-44bc-85f6-4846789d7c5e	db.read_document	2026-11-24 19:21:46.04437+00	0	OK	\N
307	8771f93895ef97cb2527530123983bb3	0965b627-ffc6-44bc-85f6-4846789d7c5e	ai.inference	2026-11-24 19:21:46.044538+00	0	OK	\N
308	8771f93895ef97cb2527530123983bb3	0965b627-ffc6-44bc-85f6-4846789d7c5e	output.validation	2026-11-24 19:21:46.044765+00	0	OK	\N
309	8771f93895ef97cb2527530123983bb3	0965b627-ffc6-44bc-85f6-4846789d7c5e	db.save_extraction	2026-11-24 19:21:46.044983+00	0	OK	\N
310	8771f93895ef97cb2527530123983bb3	5f9d6754-9c15-48fb-8c66-825cd5c18049	db.read_document	2026-11-24 19:21:46.05031+00	0	OK	\N
311	8771f93895ef97cb2527530123983bb3	5f9d6754-9c15-48fb-8c66-825cd5c18049	ai.inference	2026-11-24 19:21:46.050477+00	0	OK	\N
312	8771f93895ef97cb2527530123983bb3	5f9d6754-9c15-48fb-8c66-825cd5c18049	output.validation	2026-11-24 19:21:46.050681+00	0	OK	\N
313	8771f93895ef97cb2527530123983bb3	5f9d6754-9c15-48fb-8c66-825cd5c18049	db.save_extraction	2026-11-24 19:21:46.050891+00	0	OK	\N
314	8771f93895ef97cb2527530123983bb3	\N	graph.build	2026-11-24 19:21:46.055645+00	16	OK	\N
315	8771f93895ef97cb2527530123983bb3	\N	rules.evaluate	2026-11-24 19:21:46.072209+00	6	OK	\N
316	8771f93895ef97cb2527530123983bb3	\N	db.save_findings	2026-11-24 19:21:46.078669+00	0	OK	\N
317	0c78779271ccfa521882269b084af608	552d6de5-1d84-4b3d-861a-612e154a19b4	db.read_document	2026-11-24 19:21:46.085327+00	0	OK	\N
318	0c78779271ccfa521882269b084af608	552d6de5-1d84-4b3d-861a-612e154a19b4	ai.inference	2026-11-24 19:21:46.085497+00	0	OK	\N
319	0c78779271ccfa521882269b084af608	552d6de5-1d84-4b3d-861a-612e154a19b4	output.validation	2026-11-24 19:21:46.085709+00	0	OK	\N
320	0c78779271ccfa521882269b084af608	552d6de5-1d84-4b3d-861a-612e154a19b4	db.save_extraction	2026-11-24 19:21:46.085957+00	0	OK	\N
321	0c78779271ccfa521882269b084af608	412aa581-71c2-471a-87c6-6d5fa6ad205a	db.read_document	2026-11-24 19:21:46.09158+00	0	OK	\N
322	0c78779271ccfa521882269b084af608	412aa581-71c2-471a-87c6-6d5fa6ad205a	ai.inference	2026-11-24 19:21:46.091769+00	0	OK	\N
323	0c78779271ccfa521882269b084af608	412aa581-71c2-471a-87c6-6d5fa6ad205a	output.validation	2026-11-24 19:21:46.092002+00	0	OK	\N
324	0c78779271ccfa521882269b084af608	412aa581-71c2-471a-87c6-6d5fa6ad205a	db.save_extraction	2026-11-24 19:21:46.092232+00	0	OK	\N
325	0c78779271ccfa521882269b084af608	\N	graph.build	2026-11-24 19:21:46.097803+00	12	OK	\N
326	0c78779271ccfa521882269b084af608	\N	rules.evaluate	2026-11-24 19:21:46.11016+00	5	OK	\N
327	0c78779271ccfa521882269b084af608	\N	db.save_findings	2026-11-24 19:21:46.116057+00	0	OK	\N
328	501e7d3d3d5fa34f2521d5fc17871281	c1f0be06-b7ee-42de-a6ef-8885f560a9e0	db.read_document	2026-11-24 19:21:46.12269+00	0	OK	\N
329	501e7d3d3d5fa34f2521d5fc17871281	c1f0be06-b7ee-42de-a6ef-8885f560a9e0	ai.inference	2026-11-24 19:21:46.122891+00	0	OK	\N
330	501e7d3d3d5fa34f2521d5fc17871281	c1f0be06-b7ee-42de-a6ef-8885f560a9e0	output.validation	2026-11-24 19:21:46.123106+00	0	OK	\N
331	501e7d3d3d5fa34f2521d5fc17871281	c1f0be06-b7ee-42de-a6ef-8885f560a9e0	db.save_extraction	2026-11-24 19:21:46.123321+00	0	OK	\N
332	501e7d3d3d5fa34f2521d5fc17871281	4f52c290-ed41-4987-ae2b-9f716f15f55b	db.read_document	2026-11-24 19:21:46.128576+00	0	OK	\N
333	501e7d3d3d5fa34f2521d5fc17871281	4f52c290-ed41-4987-ae2b-9f716f15f55b	ai.inference	2026-11-24 19:21:46.128765+00	0	OK	\N
334	501e7d3d3d5fa34f2521d5fc17871281	4f52c290-ed41-4987-ae2b-9f716f15f55b	output.validation	2026-11-24 19:21:46.128975+00	0	OK	\N
335	501e7d3d3d5fa34f2521d5fc17871281	4f52c290-ed41-4987-ae2b-9f716f15f55b	db.save_extraction	2026-11-24 19:21:46.129179+00	0	OK	\N
336	501e7d3d3d5fa34f2521d5fc17871281	\N	graph.build	2026-11-24 19:21:46.133647+00	11	OK	\N
337	501e7d3d3d5fa34f2521d5fc17871281	\N	rules.evaluate	2026-11-24 19:21:46.145564+00	6	OK	\N
338	501e7d3d3d5fa34f2521d5fc17871281	\N	db.save_findings	2026-11-24 19:21:46.152126+00	0	OK	\N
339	42a29ca6574aca84c5bf49aec5529c03	6b05a449-3b4f-4015-9af8-772a1204a659	db.read_document	2026-11-24 19:21:46.158632+00	0	OK	\N
340	42a29ca6574aca84c5bf49aec5529c03	6b05a449-3b4f-4015-9af8-772a1204a659	ai.inference	2026-11-24 19:21:46.158827+00	0	OK	\N
341	42a29ca6574aca84c5bf49aec5529c03	6b05a449-3b4f-4015-9af8-772a1204a659	output.validation	2026-11-24 19:21:46.159131+00	0	OK	\N
342	42a29ca6574aca84c5bf49aec5529c03	6b05a449-3b4f-4015-9af8-772a1204a659	db.save_extraction	2026-11-24 19:21:46.159417+00	0	OK	\N
343	42a29ca6574aca84c5bf49aec5529c03	04810322-4445-43c5-b3e5-110ce2bf05bd	db.read_document	2026-11-24 19:21:46.164879+00	0	OK	\N
344	42a29ca6574aca84c5bf49aec5529c03	04810322-4445-43c5-b3e5-110ce2bf05bd	ai.inference	2026-11-24 19:21:46.165046+00	0	OK	\N
345	42a29ca6574aca84c5bf49aec5529c03	04810322-4445-43c5-b3e5-110ce2bf05bd	output.validation	2026-11-24 19:21:46.165251+00	0	OK	\N
346	42a29ca6574aca84c5bf49aec5529c03	04810322-4445-43c5-b3e5-110ce2bf05bd	db.save_extraction	2026-11-24 19:21:46.165462+00	0	OK	\N
347	42a29ca6574aca84c5bf49aec5529c03	21228e9f-8e00-4c78-aff3-7b1d45869ad6	db.read_document	2026-11-24 19:21:46.170703+00	0	OK	\N
348	42a29ca6574aca84c5bf49aec5529c03	21228e9f-8e00-4c78-aff3-7b1d45869ad6	ai.inference	2026-11-24 19:21:46.170893+00	0	OK	\N
349	42a29ca6574aca84c5bf49aec5529c03	21228e9f-8e00-4c78-aff3-7b1d45869ad6	output.validation	2026-11-24 19:21:46.17109+00	0	OK	\N
350	42a29ca6574aca84c5bf49aec5529c03	21228e9f-8e00-4c78-aff3-7b1d45869ad6	db.save_extraction	2026-11-24 19:21:46.171347+00	0	OK	\N
351	42a29ca6574aca84c5bf49aec5529c03	\N	graph.build	2026-11-24 19:21:46.176256+00	16	OK	\N
352	42a29ca6574aca84c5bf49aec5529c03	\N	rules.evaluate	2026-11-24 19:21:46.192771+00	6	OK	\N
353	42a29ca6574aca84c5bf49aec5529c03	\N	db.save_findings	2026-11-24 19:21:46.199476+00	0	OK	\N
354	8814da216d92e814ccf7ed8357dcc177	f2d68f7a-87fd-458e-9b49-10d8e8e02e32	db.read_document	2026-11-24 19:21:46.206132+00	0	OK	\N
355	8814da216d92e814ccf7ed8357dcc177	f2d68f7a-87fd-458e-9b49-10d8e8e02e32	ai.inference	2026-11-24 19:21:46.206303+00	0	OK	\N
356	8814da216d92e814ccf7ed8357dcc177	f2d68f7a-87fd-458e-9b49-10d8e8e02e32	output.validation	2026-11-24 19:21:46.206529+00	0	OK	\N
357	8814da216d92e814ccf7ed8357dcc177	f2d68f7a-87fd-458e-9b49-10d8e8e02e32	db.save_extraction	2026-11-24 19:21:46.206788+00	0	OK	\N
358	8814da216d92e814ccf7ed8357dcc177	9c2ddf44-6475-4951-8141-c9d338dd0564	db.read_document	2026-11-24 19:21:46.212592+00	0	OK	\N
359	8814da216d92e814ccf7ed8357dcc177	9c2ddf44-6475-4951-8141-c9d338dd0564	ai.inference	2026-11-24 19:21:46.212784+00	0	OK	\N
360	8814da216d92e814ccf7ed8357dcc177	9c2ddf44-6475-4951-8141-c9d338dd0564	output.validation	2026-11-24 19:21:46.213+00	0	OK	\N
361	8814da216d92e814ccf7ed8357dcc177	9c2ddf44-6475-4951-8141-c9d338dd0564	db.save_extraction	2026-11-24 19:21:46.21323+00	0	OK	\N
362	8814da216d92e814ccf7ed8357dcc177	db4f4046-8950-44e5-9fc3-239a73f9d893	db.read_document	2026-11-24 19:21:46.218665+00	0	OK	\N
363	8814da216d92e814ccf7ed8357dcc177	db4f4046-8950-44e5-9fc3-239a73f9d893	ai.inference	2026-11-24 19:21:46.218853+00	0	OK	\N
364	8814da216d92e814ccf7ed8357dcc177	db4f4046-8950-44e5-9fc3-239a73f9d893	output.validation	2026-11-24 19:21:46.21906+00	0	OK	\N
365	8814da216d92e814ccf7ed8357dcc177	db4f4046-8950-44e5-9fc3-239a73f9d893	db.save_extraction	2026-11-24 19:21:46.219278+00	0	OK	\N
366	8814da216d92e814ccf7ed8357dcc177	\N	graph.build	2026-11-24 19:21:46.225839+00	15	OK	\N
367	8814da216d92e814ccf7ed8357dcc177	\N	rules.evaluate	2026-11-24 19:21:46.241825+00	7	OK	\N
368	8814da216d92e814ccf7ed8357dcc177	\N	db.save_findings	2026-11-24 19:21:46.249139+00	0	OK	\N
369	1a903fdfd7ada0a6ce85d196acca0d43	9a20c653-a43b-4498-9a9e-8344e0d5d6b1	db.read_document	2026-11-24 19:21:46.256205+00	0	OK	\N
370	1a903fdfd7ada0a6ce85d196acca0d43	9a20c653-a43b-4498-9a9e-8344e0d5d6b1	ai.inference	2026-11-24 19:21:46.256376+00	0	OK	\N
371	1a903fdfd7ada0a6ce85d196acca0d43	9a20c653-a43b-4498-9a9e-8344e0d5d6b1	output.validation	2026-11-24 19:21:46.256637+00	0	OK	\N
372	1a903fdfd7ada0a6ce85d196acca0d43	9a20c653-a43b-4498-9a9e-8344e0d5d6b1	db.save_extraction	2026-11-24 19:21:46.256879+00	0	OK	\N
373	1a903fdfd7ada0a6ce85d196acca0d43	5e763a16-60d4-4ee0-9035-fc17e0f9f514	db.read_document	2026-11-24 19:21:46.262328+00	0	OK	\N
374	1a903fdfd7ada0a6ce85d196acca0d43	5e763a16-60d4-4ee0-9035-fc17e0f9f514	ai.inference	2026-11-24 19:21:46.262497+00	0	OK	\N
375	1a903fdfd7ada0a6ce85d196acca0d43	5e763a16-60d4-4ee0-9035-fc17e0f9f514	output.validation	2026-11-24 19:21:46.262855+00	0	OK	\N
376	1a903fdfd7ada0a6ce85d196acca0d43	5e763a16-60d4-4ee0-9035-fc17e0f9f514	db.save_extraction	2026-11-24 19:21:46.263094+00	0	OK	\N
377	1a903fdfd7ada0a6ce85d196acca0d43	\N	graph.build	2026-11-24 19:21:46.268411+00	11	OK	\N
378	1a903fdfd7ada0a6ce85d196acca0d43	\N	rules.evaluate	2026-11-24 19:21:46.280412+00	7	OK	\N
379	1a903fdfd7ada0a6ce85d196acca0d43	\N	db.save_findings	2026-11-24 19:21:46.288055+00	0	OK	\N
380	9001bd32808007c55079317a954fc6dd	838fb761-ec8c-4d9b-b308-5dccde65bdc9	db.read_document	2026-11-24 19:21:46.294444+00	0	OK	\N
381	9001bd32808007c55079317a954fc6dd	838fb761-ec8c-4d9b-b308-5dccde65bdc9	ai.inference	2026-11-24 19:21:46.294612+00	0	OK	\N
382	9001bd32808007c55079317a954fc6dd	838fb761-ec8c-4d9b-b308-5dccde65bdc9	output.validation	2026-11-24 19:21:46.294846+00	0	OK	\N
383	9001bd32808007c55079317a954fc6dd	838fb761-ec8c-4d9b-b308-5dccde65bdc9	db.save_extraction	2026-11-24 19:21:46.295073+00	0	OK	\N
384	9001bd32808007c55079317a954fc6dd	0fca2352-47a2-4b45-8369-02c9c5853a5e	db.read_document	2026-11-24 19:21:46.300307+00	0	OK	\N
385	9001bd32808007c55079317a954fc6dd	0fca2352-47a2-4b45-8369-02c9c5853a5e	ai.inference	2026-11-24 19:21:46.300472+00	0	OK	\N
386	9001bd32808007c55079317a954fc6dd	0fca2352-47a2-4b45-8369-02c9c5853a5e	output.validation	2026-11-24 19:21:46.300677+00	0	OK	\N
387	9001bd32808007c55079317a954fc6dd	0fca2352-47a2-4b45-8369-02c9c5853a5e	db.save_extraction	2026-11-24 19:21:46.300925+00	0	OK	\N
388	9001bd32808007c55079317a954fc6dd	9b438d98-5eec-467b-a5d9-2e2fb044c34d	db.read_document	2026-11-24 19:21:46.306403+00	0	OK	\N
389	9001bd32808007c55079317a954fc6dd	9b438d98-5eec-467b-a5d9-2e2fb044c34d	ai.inference	2026-11-24 19:21:46.306568+00	0	OK	\N
390	9001bd32808007c55079317a954fc6dd	9b438d98-5eec-467b-a5d9-2e2fb044c34d	output.validation	2026-11-24 19:21:46.306793+00	0	OK	\N
391	9001bd32808007c55079317a954fc6dd	9b438d98-5eec-467b-a5d9-2e2fb044c34d	db.save_extraction	2026-11-24 19:21:46.307008+00	0	OK	\N
392	9001bd32808007c55079317a954fc6dd	\N	graph.build	2026-11-24 19:21:46.311627+00	16	OK	\N
393	9001bd32808007c55079317a954fc6dd	\N	rules.evaluate	2026-11-24 19:21:46.327967+00	6	OK	\N
394	9001bd32808007c55079317a954fc6dd	\N	db.save_findings	2026-11-24 19:21:46.334611+00	0	OK	\N
395	c1c0702cbb6d17651b4eb6f4fc9e7553	500e7d3d-a45c-4a3b-92d3-369bb210975a	db.read_document	2026-11-24 19:21:46.341921+00	0	OK	\N
396	c1c0702cbb6d17651b4eb6f4fc9e7553	500e7d3d-a45c-4a3b-92d3-369bb210975a	ai.inference	2026-11-24 19:21:46.34211+00	0	OK	\N
397	c1c0702cbb6d17651b4eb6f4fc9e7553	500e7d3d-a45c-4a3b-92d3-369bb210975a	output.validation	2026-11-24 19:21:46.342315+00	0	OK	\N
398	c1c0702cbb6d17651b4eb6f4fc9e7553	500e7d3d-a45c-4a3b-92d3-369bb210975a	db.save_extraction	2026-11-24 19:21:46.342536+00	0	OK	\N
399	c1c0702cbb6d17651b4eb6f4fc9e7553	d12eaf90-299a-474a-a58f-a208074aef7c	db.read_document	2026-11-24 19:21:46.34789+00	0	OK	\N
400	c1c0702cbb6d17651b4eb6f4fc9e7553	d12eaf90-299a-474a-a58f-a208074aef7c	ai.inference	2026-11-24 19:21:46.348056+00	0	OK	\N
401	c1c0702cbb6d17651b4eb6f4fc9e7553	d12eaf90-299a-474a-a58f-a208074aef7c	output.validation	2026-11-24 19:21:46.348273+00	0	OK	\N
402	c1c0702cbb6d17651b4eb6f4fc9e7553	d12eaf90-299a-474a-a58f-a208074aef7c	db.save_extraction	2026-11-24 19:21:46.348496+00	0	OK	\N
403	c1c0702cbb6d17651b4eb6f4fc9e7553	fce6d1c0-dbdf-467d-a5f8-82d8172a46e3	db.read_document	2026-11-24 19:21:46.354015+00	0	OK	\N
404	c1c0702cbb6d17651b4eb6f4fc9e7553	fce6d1c0-dbdf-467d-a5f8-82d8172a46e3	ai.inference	2026-11-24 19:21:46.354181+00	0	OK	\N
405	c1c0702cbb6d17651b4eb6f4fc9e7553	fce6d1c0-dbdf-467d-a5f8-82d8172a46e3	output.validation	2026-11-24 19:21:46.354374+00	0	OK	\N
406	c1c0702cbb6d17651b4eb6f4fc9e7553	fce6d1c0-dbdf-467d-a5f8-82d8172a46e3	db.save_extraction	2026-11-24 19:21:46.354585+00	0	OK	\N
407	c1c0702cbb6d17651b4eb6f4fc9e7553	\N	graph.build	2026-11-24 19:21:46.359667+00	16	OK	\N
408	c1c0702cbb6d17651b4eb6f4fc9e7553	\N	rules.evaluate	2026-11-24 19:21:46.376235+00	6	OK	\N
409	c1c0702cbb6d17651b4eb6f4fc9e7553	\N	db.save_findings	2026-11-24 19:21:46.382851+00	0	OK	\N
410	0c762b1a543740d23b96d9e755611d06	78e847b1-99e5-41d2-be2d-3fb5879356d7	db.read_document	2026-11-24 19:21:46.389691+00	0	OK	\N
411	0c762b1a543740d23b96d9e755611d06	78e847b1-99e5-41d2-be2d-3fb5879356d7	ai.inference	2026-11-24 19:21:46.389894+00	0	OK	\N
412	0c762b1a543740d23b96d9e755611d06	78e847b1-99e5-41d2-be2d-3fb5879356d7	output.validation	2026-11-24 19:21:46.390112+00	0	OK	\N
413	0c762b1a543740d23b96d9e755611d06	78e847b1-99e5-41d2-be2d-3fb5879356d7	db.save_extraction	2026-11-24 19:21:46.390345+00	0	OK	\N
414	0c762b1a543740d23b96d9e755611d06	179437e0-fd0a-4c0f-8db8-98484e2bb5b4	db.read_document	2026-11-24 19:21:46.395579+00	0	OK	\N
415	0c762b1a543740d23b96d9e755611d06	179437e0-fd0a-4c0f-8db8-98484e2bb5b4	ai.inference	2026-11-24 19:21:46.395761+00	0	OK	\N
416	0c762b1a543740d23b96d9e755611d06	179437e0-fd0a-4c0f-8db8-98484e2bb5b4	output.validation	2026-11-24 19:21:46.395968+00	0	OK	\N
417	0c762b1a543740d23b96d9e755611d06	179437e0-fd0a-4c0f-8db8-98484e2bb5b4	db.save_extraction	2026-11-24 19:21:46.39619+00	0	OK	\N
418	0c762b1a543740d23b96d9e755611d06	5c819302-0eb8-4b0d-8d91-cfa13eabe4fa	db.read_document	2026-11-24 19:21:46.401394+00	0	OK	\N
419	0c762b1a543740d23b96d9e755611d06	5c819302-0eb8-4b0d-8d91-cfa13eabe4fa	ai.inference	2026-11-24 19:21:46.401559+00	0	OK	\N
420	0c762b1a543740d23b96d9e755611d06	5c819302-0eb8-4b0d-8d91-cfa13eabe4fa	output.validation	2026-11-24 19:21:46.401791+00	0	OK	\N
421	0c762b1a543740d23b96d9e755611d06	5c819302-0eb8-4b0d-8d91-cfa13eabe4fa	db.save_extraction	2026-11-24 19:21:46.40202+00	0	OK	\N
422	0c762b1a543740d23b96d9e755611d06	\N	graph.build	2026-11-24 19:21:46.407155+00	16	OK	\N
423	0c762b1a543740d23b96d9e755611d06	\N	rules.evaluate	2026-11-24 19:21:46.423298+00	7	OK	\N
424	0c762b1a543740d23b96d9e755611d06	\N	db.save_findings	2026-11-24 19:21:46.430618+00	0	OK	\N
425	b28e425b9579e35dd65a2c08b15fcff2	50e83636-14e7-4782-b327-ac767f0d222b	db.read_document	2026-11-24 19:21:46.437219+00	0	OK	\N
426	b28e425b9579e35dd65a2c08b15fcff2	50e83636-14e7-4782-b327-ac767f0d222b	ai.inference	2026-11-24 19:21:46.437387+00	0	OK	\N
427	b28e425b9579e35dd65a2c08b15fcff2	50e83636-14e7-4782-b327-ac767f0d222b	output.validation	2026-11-24 19:21:46.437599+00	0	OK	\N
428	b28e425b9579e35dd65a2c08b15fcff2	50e83636-14e7-4782-b327-ac767f0d222b	db.save_extraction	2026-11-24 19:21:46.437842+00	0	OK	\N
429	b28e425b9579e35dd65a2c08b15fcff2	8c724379-97f0-480f-bd92-ddf99861893f	db.read_document	2026-11-24 19:21:46.443276+00	0	OK	\N
430	b28e425b9579e35dd65a2c08b15fcff2	8c724379-97f0-480f-bd92-ddf99861893f	ai.inference	2026-11-24 19:21:46.443446+00	0	OK	\N
431	b28e425b9579e35dd65a2c08b15fcff2	8c724379-97f0-480f-bd92-ddf99861893f	output.validation	2026-11-24 19:21:46.443647+00	0	OK	\N
432	b28e425b9579e35dd65a2c08b15fcff2	8c724379-97f0-480f-bd92-ddf99861893f	db.save_extraction	2026-11-24 19:21:46.443903+00	0	OK	\N
433	b28e425b9579e35dd65a2c08b15fcff2	\N	graph.build	2026-11-24 19:21:46.45385+00	12	OK	\N
434	b28e425b9579e35dd65a2c08b15fcff2	\N	rules.evaluate	2026-11-24 19:21:46.465981+00	6	OK	\N
435	b28e425b9579e35dd65a2c08b15fcff2	\N	db.save_findings	2026-11-24 19:21:46.473066+00	0	OK	\N
436	71fcea22b699e73a695cc1e0889ceef6	2369a624-04e2-4438-ad26-a120113a5b8e	db.read_document	2026-11-24 19:21:46.479762+00	0	OK	\N
437	71fcea22b699e73a695cc1e0889ceef6	2369a624-04e2-4438-ad26-a120113a5b8e	ai.inference	2026-11-24 19:21:46.479936+00	0	OK	\N
438	71fcea22b699e73a695cc1e0889ceef6	2369a624-04e2-4438-ad26-a120113a5b8e	output.validation	2026-11-24 19:21:46.480148+00	0	OK	\N
439	71fcea22b699e73a695cc1e0889ceef6	2369a624-04e2-4438-ad26-a120113a5b8e	db.save_extraction	2026-11-24 19:21:46.480366+00	0	OK	\N
440	71fcea22b699e73a695cc1e0889ceef6	29b9d2e1-14fe-47b1-a803-a7d2f15573d5	db.read_document	2026-11-24 19:21:46.485575+00	0	OK	\N
692	5361e2e419b1fe2894c5655c65177d55	\N	db.save_findings	2026-11-24 19:21:49.986766+00	1	OK	\N
441	71fcea22b699e73a695cc1e0889ceef6	29b9d2e1-14fe-47b1-a803-a7d2f15573d5	ai.inference	2026-11-24 19:21:46.485757+00	0	OK	\N
442	71fcea22b699e73a695cc1e0889ceef6	29b9d2e1-14fe-47b1-a803-a7d2f15573d5	output.validation	2026-11-24 19:21:46.485959+00	0	OK	\N
443	71fcea22b699e73a695cc1e0889ceef6	29b9d2e1-14fe-47b1-a803-a7d2f15573d5	db.save_extraction	2026-11-24 19:21:46.486173+00	0	OK	\N
444	71fcea22b699e73a695cc1e0889ceef6	\N	graph.build	2026-11-24 19:21:46.490879+00	12	OK	\N
445	71fcea22b699e73a695cc1e0889ceef6	\N	rules.evaluate	2026-11-24 19:21:46.503316+00	6	OK	\N
446	71fcea22b699e73a695cc1e0889ceef6	\N	rag.retrieve	2026-11-24 19:21:46.509638+00	503	ERROR	search_error
447	71fcea22b699e73a695cc1e0889ceef6	\N	db.save_findings	2026-11-24 19:21:47.014849+00	1	OK	\N
448	f49615f29d9affe90585ab9e7350f365	7e5b507d-8e72-4313-a9dc-28501c02ac5b	db.read_document	2026-11-24 19:21:47.023652+00	0	OK	\N
449	f49615f29d9affe90585ab9e7350f365	7e5b507d-8e72-4313-a9dc-28501c02ac5b	ai.inference	2026-11-24 19:21:47.023847+00	0	OK	\N
450	f49615f29d9affe90585ab9e7350f365	7e5b507d-8e72-4313-a9dc-28501c02ac5b	output.validation	2026-11-24 19:21:47.024057+00	0	OK	\N
451	f49615f29d9affe90585ab9e7350f365	7e5b507d-8e72-4313-a9dc-28501c02ac5b	db.save_extraction	2026-11-24 19:21:47.024309+00	0	OK	\N
452	f49615f29d9affe90585ab9e7350f365	0f4ddae6-fa76-4745-8691-022f6f35cae6	db.read_document	2026-11-24 19:21:47.029849+00	0	OK	\N
453	f49615f29d9affe90585ab9e7350f365	0f4ddae6-fa76-4745-8691-022f6f35cae6	ai.inference	2026-11-24 19:21:47.030015+00	0	OK	\N
454	f49615f29d9affe90585ab9e7350f365	0f4ddae6-fa76-4745-8691-022f6f35cae6	output.validation	2026-11-24 19:21:47.03022+00	0	OK	\N
455	f49615f29d9affe90585ab9e7350f365	0f4ddae6-fa76-4745-8691-022f6f35cae6	db.save_extraction	2026-11-24 19:21:47.030441+00	0	OK	\N
456	f49615f29d9affe90585ab9e7350f365	\N	graph.build	2026-11-24 19:21:47.035276+00	12	OK	\N
457	f49615f29d9affe90585ab9e7350f365	\N	rules.evaluate	2026-11-24 19:21:47.047434+00	8	OK	\N
458	f49615f29d9affe90585ab9e7350f365	\N	db.save_findings	2026-11-24 19:21:47.056407+00	0	OK	\N
459	de21c75789740c80a796f4ae066b0857	ab614150-0422-40c3-b7ac-32ad23236646	db.read_document	2026-11-24 19:21:47.063274+00	0	OK	\N
460	de21c75789740c80a796f4ae066b0857	ab614150-0422-40c3-b7ac-32ad23236646	ai.inference	2026-11-24 19:21:47.06344+00	0	OK	\N
461	de21c75789740c80a796f4ae066b0857	ab614150-0422-40c3-b7ac-32ad23236646	output.validation	2026-11-24 19:21:47.063745+00	0	OK	\N
462	de21c75789740c80a796f4ae066b0857	ab614150-0422-40c3-b7ac-32ad23236646	db.save_extraction	2026-11-24 19:21:47.064051+00	0	OK	\N
463	de21c75789740c80a796f4ae066b0857	42ceb668-3b66-4840-8b91-c04c221aafc3	db.read_document	2026-11-24 19:21:47.069523+00	0	OK	\N
464	de21c75789740c80a796f4ae066b0857	42ceb668-3b66-4840-8b91-c04c221aafc3	ai.inference	2026-11-24 19:21:47.069691+00	0	OK	\N
465	de21c75789740c80a796f4ae066b0857	42ceb668-3b66-4840-8b91-c04c221aafc3	output.validation	2026-11-24 19:21:47.070022+00	0	OK	\N
466	de21c75789740c80a796f4ae066b0857	42ceb668-3b66-4840-8b91-c04c221aafc3	db.save_extraction	2026-11-24 19:21:47.070283+00	0	OK	\N
467	de21c75789740c80a796f4ae066b0857	\N	graph.build	2026-11-24 19:21:47.075077+00	12	OK	\N
468	de21c75789740c80a796f4ae066b0857	\N	rules.evaluate	2026-11-24 19:21:47.087222+00	6	OK	\N
469	de21c75789740c80a796f4ae066b0857	\N	db.save_findings	2026-11-24 19:21:47.094326+00	0	OK	\N
470	a7eac1f619bb841c16042f1c80847d4f	b085745c-5ce2-40be-aeea-b342c315e711	db.read_document	2026-11-24 19:21:47.100959+00	0	OK	\N
471	a7eac1f619bb841c16042f1c80847d4f	b085745c-5ce2-40be-aeea-b342c315e711	ai.inference	2026-11-24 19:21:47.101133+00	0	OK	\N
472	a7eac1f619bb841c16042f1c80847d4f	b085745c-5ce2-40be-aeea-b342c315e711	output.validation	2026-11-24 19:21:47.101342+00	0	OK	\N
473	a7eac1f619bb841c16042f1c80847d4f	b085745c-5ce2-40be-aeea-b342c315e711	db.save_extraction	2026-11-24 19:21:47.101563+00	0	OK	\N
474	a7eac1f619bb841c16042f1c80847d4f	24e4608a-fcad-421f-ab5b-5947b3cdd03e	db.read_document	2026-11-24 19:21:47.107092+00	0	OK	\N
475	a7eac1f619bb841c16042f1c80847d4f	24e4608a-fcad-421f-ab5b-5947b3cdd03e	ai.inference	2026-11-24 19:21:47.107256+00	0	OK	\N
476	a7eac1f619bb841c16042f1c80847d4f	24e4608a-fcad-421f-ab5b-5947b3cdd03e	output.validation	2026-11-24 19:21:47.107513+00	0	OK	\N
477	a7eac1f619bb841c16042f1c80847d4f	24e4608a-fcad-421f-ab5b-5947b3cdd03e	db.save_extraction	2026-11-24 19:21:47.107817+00	0	OK	\N
478	a7eac1f619bb841c16042f1c80847d4f	8d70e566-36d9-4599-a71f-a7c7b447a38c	db.read_document	2026-11-24 19:21:47.114106+00	0	OK	\N
479	a7eac1f619bb841c16042f1c80847d4f	8d70e566-36d9-4599-a71f-a7c7b447a38c	ai.inference	2026-11-24 19:21:47.114269+00	0	OK	\N
480	a7eac1f619bb841c16042f1c80847d4f	8d70e566-36d9-4599-a71f-a7c7b447a38c	output.validation	2026-11-24 19:21:47.114467+00	0	OK	\N
481	a7eac1f619bb841c16042f1c80847d4f	8d70e566-36d9-4599-a71f-a7c7b447a38c	db.save_extraction	2026-11-24 19:21:47.114683+00	0	OK	\N
482	a7eac1f619bb841c16042f1c80847d4f	\N	graph.build	2026-11-24 19:21:47.120091+00	25	OK	\N
483	a7eac1f619bb841c16042f1c80847d4f	\N	rules.evaluate	2026-11-24 19:21:47.145757+00	10	OK	\N
484	a7eac1f619bb841c16042f1c80847d4f	\N	db.save_findings	2026-11-24 19:21:47.156131+00	0	OK	\N
485	eaedb6388216445f592d26e388169cd9	8cb6d996-04ab-458e-8a3c-1d9d4133e86a	db.read_document	2026-11-24 19:21:47.164526+00	0	OK	\N
486	eaedb6388216445f592d26e388169cd9	8cb6d996-04ab-458e-8a3c-1d9d4133e86a	ai.inference	2026-11-24 19:21:47.164977+00	0	OK	\N
487	eaedb6388216445f592d26e388169cd9	8cb6d996-04ab-458e-8a3c-1d9d4133e86a	output.validation	2026-11-24 19:21:47.165205+00	0	OK	\N
488	eaedb6388216445f592d26e388169cd9	8cb6d996-04ab-458e-8a3c-1d9d4133e86a	db.save_extraction	2026-11-24 19:21:47.165618+00	0	OK	\N
489	eaedb6388216445f592d26e388169cd9	ddd04c47-aca6-42f8-a1f1-b4eb41a1baef	db.read_document	2026-11-24 19:21:47.171989+00	0	OK	\N
490	eaedb6388216445f592d26e388169cd9	ddd04c47-aca6-42f8-a1f1-b4eb41a1baef	ai.inference	2026-11-24 19:21:47.172466+00	0	OK	\N
491	eaedb6388216445f592d26e388169cd9	ddd04c47-aca6-42f8-a1f1-b4eb41a1baef	output.validation	2026-11-24 19:21:47.172915+00	0	OK	\N
492	eaedb6388216445f592d26e388169cd9	ddd04c47-aca6-42f8-a1f1-b4eb41a1baef	db.save_extraction	2026-11-24 19:21:47.173254+00	0	OK	\N
493	eaedb6388216445f592d26e388169cd9	bb458d77-65cc-47e2-aae3-34fed9f1f53c	db.read_document	2026-11-24 19:21:47.180409+00	0	OK	\N
494	eaedb6388216445f592d26e388169cd9	bb458d77-65cc-47e2-aae3-34fed9f1f53c	ai.inference	2026-11-24 19:21:47.180828+00	0	OK	\N
495	eaedb6388216445f592d26e388169cd9	bb458d77-65cc-47e2-aae3-34fed9f1f53c	output.validation	2026-11-24 19:21:47.181036+00	0	OK	\N
496	eaedb6388216445f592d26e388169cd9	bb458d77-65cc-47e2-aae3-34fed9f1f53c	db.save_extraction	2026-11-24 19:21:47.181449+00	0	OK	\N
497	eaedb6388216445f592d26e388169cd9	\N	graph.build	2026-11-24 19:21:47.188085+00	22	OK	\N
498	eaedb6388216445f592d26e388169cd9	\N	rules.evaluate	2026-11-24 19:21:47.210759+00	10	OK	\N
499	eaedb6388216445f592d26e388169cd9	\N	db.save_findings	2026-11-24 19:21:47.221483+00	0	OK	\N
500	a7b581db49bb8845475f82c4034404f5	7546c1ef-2acb-40ed-b312-a9ecfa9e9711	db.read_document	2026-11-24 19:21:47.229672+00	0	OK	\N
501	a7b581db49bb8845475f82c4034404f5	7546c1ef-2acb-40ed-b312-a9ecfa9e9711	ai.inference	2026-11-24 19:21:47.229892+00	0	OK	\N
502	a7b581db49bb8845475f82c4034404f5	7546c1ef-2acb-40ed-b312-a9ecfa9e9711	output.validation	2026-11-24 19:21:47.23011+00	0	OK	\N
503	a7b581db49bb8845475f82c4034404f5	7546c1ef-2acb-40ed-b312-a9ecfa9e9711	db.save_extraction	2026-11-24 19:21:47.230465+00	0	OK	\N
504	a7b581db49bb8845475f82c4034404f5	be0fc401-f6f4-4b24-822a-bd23062c6aaf	db.read_document	2026-11-24 19:21:47.238089+00	0	OK	\N
505	a7b581db49bb8845475f82c4034404f5	be0fc401-f6f4-4b24-822a-bd23062c6aaf	ai.inference	2026-11-24 19:21:47.238261+00	0	OK	\N
506	a7b581db49bb8845475f82c4034404f5	be0fc401-f6f4-4b24-822a-bd23062c6aaf	output.validation	2026-11-24 19:21:47.238851+00	0	OK	\N
507	a7b581db49bb8845475f82c4034404f5	be0fc401-f6f4-4b24-822a-bd23062c6aaf	db.save_extraction	2026-11-24 19:21:47.23933+00	0	OK	\N
508	a7b581db49bb8845475f82c4034404f5	\N	graph.build	2026-11-24 19:21:47.247242+00	12	OK	\N
509	a7b581db49bb8845475f82c4034404f5	\N	rules.evaluate	2026-11-24 19:21:47.259848+00	6	OK	\N
510	a7b581db49bb8845475f82c4034404f5	\N	db.save_findings	2026-11-24 19:21:47.266479+00	0	OK	\N
511	f56cc3ff8ca69ca6581e10497251fc67	a1b1b39e-ba4c-4b06-88c0-f8dbc0fc3342	db.read_document	2026-11-24 19:21:47.273062+00	0	OK	\N
512	f56cc3ff8ca69ca6581e10497251fc67	a1b1b39e-ba4c-4b06-88c0-f8dbc0fc3342	ai.inference	2026-11-24 19:21:47.273249+00	0	OK	\N
513	f56cc3ff8ca69ca6581e10497251fc67	a1b1b39e-ba4c-4b06-88c0-f8dbc0fc3342	output.validation	2026-11-24 19:21:47.273464+00	0	OK	\N
514	f56cc3ff8ca69ca6581e10497251fc67	a1b1b39e-ba4c-4b06-88c0-f8dbc0fc3342	db.save_extraction	2026-11-24 19:21:47.273722+00	0	OK	\N
515	f56cc3ff8ca69ca6581e10497251fc67	10e0c8a9-df56-40d1-98b6-7abd1ecc2787	db.read_document	2026-11-24 19:21:47.279126+00	0	OK	\N
516	f56cc3ff8ca69ca6581e10497251fc67	10e0c8a9-df56-40d1-98b6-7abd1ecc2787	ai.inference	2026-11-24 19:21:47.279292+00	0	OK	\N
517	f56cc3ff8ca69ca6581e10497251fc67	10e0c8a9-df56-40d1-98b6-7abd1ecc2787	output.validation	2026-11-24 19:21:47.279495+00	0	OK	\N
518	f56cc3ff8ca69ca6581e10497251fc67	10e0c8a9-df56-40d1-98b6-7abd1ecc2787	db.save_extraction	2026-11-24 19:21:47.279724+00	0	OK	\N
519	f56cc3ff8ca69ca6581e10497251fc67	\N	graph.build	2026-11-24 19:21:47.284511+00	11	OK	\N
520	f56cc3ff8ca69ca6581e10497251fc67	\N	rules.evaluate	2026-11-24 19:21:47.29605+00	7	OK	\N
521	f56cc3ff8ca69ca6581e10497251fc67	\N	rag.retrieve	2026-11-24 19:21:47.303915+00	315	ERROR	search_error
522	f56cc3ff8ca69ca6581e10497251fc67	\N	db.save_findings	2026-11-24 19:21:47.621689+00	1	OK	\N
523	02c27d0d130312bc1c15a9cf32a49920	be8bf510-e3c2-4340-8d6c-e3de8ce5e08a	db.read_document	2026-11-24 19:21:47.633125+00	0	OK	\N
524	02c27d0d130312bc1c15a9cf32a49920	be8bf510-e3c2-4340-8d6c-e3de8ce5e08a	ai.inference	2026-11-24 19:21:47.6333+00	0	OK	\N
525	02c27d0d130312bc1c15a9cf32a49920	be8bf510-e3c2-4340-8d6c-e3de8ce5e08a	output.validation	2026-11-24 19:21:47.633522+00	0	OK	\N
526	02c27d0d130312bc1c15a9cf32a49920	be8bf510-e3c2-4340-8d6c-e3de8ce5e08a	db.save_extraction	2026-11-24 19:21:47.633799+00	0	OK	\N
527	02c27d0d130312bc1c15a9cf32a49920	0690f927-39c4-48b4-b25a-f1a3d29f5620	db.read_document	2026-11-24 19:21:47.639842+00	0	OK	\N
528	02c27d0d130312bc1c15a9cf32a49920	0690f927-39c4-48b4-b25a-f1a3d29f5620	ai.inference	2026-11-24 19:21:47.640023+00	0	OK	\N
529	02c27d0d130312bc1c15a9cf32a49920	0690f927-39c4-48b4-b25a-f1a3d29f5620	output.validation	2026-11-24 19:21:47.640238+00	0	OK	\N
530	02c27d0d130312bc1c15a9cf32a49920	0690f927-39c4-48b4-b25a-f1a3d29f5620	db.save_extraction	2026-11-24 19:21:47.640473+00	0	OK	\N
531	02c27d0d130312bc1c15a9cf32a49920	\N	graph.build	2026-11-24 19:21:47.645582+00	12	OK	\N
532	02c27d0d130312bc1c15a9cf32a49920	\N	rules.evaluate	2026-11-24 19:21:47.658435+00	8	OK	\N
533	02c27d0d130312bc1c15a9cf32a49920	\N	db.save_findings	2026-11-24 19:21:47.667367+00	0	OK	\N
534	5cbbcfac8ad6b64cd6ff964c3ea94828	d3a883c0-bf46-464c-829f-a3c4905aab45	db.read_document	2026-11-24 19:21:47.674717+00	0	OK	\N
535	5cbbcfac8ad6b64cd6ff964c3ea94828	d3a883c0-bf46-464c-829f-a3c4905aab45	ai.inference	2026-11-24 19:21:47.674921+00	0	OK	\N
536	5cbbcfac8ad6b64cd6ff964c3ea94828	d3a883c0-bf46-464c-829f-a3c4905aab45	output.validation	2026-11-24 19:21:47.675198+00	0	OK	\N
537	5cbbcfac8ad6b64cd6ff964c3ea94828	d3a883c0-bf46-464c-829f-a3c4905aab45	db.save_extraction	2026-11-24 19:21:47.675507+00	0	OK	\N
538	5cbbcfac8ad6b64cd6ff964c3ea94828	88d6670a-5707-4972-af61-d237899ea9d8	db.read_document	2026-11-24 19:21:47.681578+00	0	OK	\N
539	5cbbcfac8ad6b64cd6ff964c3ea94828	88d6670a-5707-4972-af61-d237899ea9d8	ai.inference	2026-11-24 19:21:47.681762+00	0	OK	\N
540	5cbbcfac8ad6b64cd6ff964c3ea94828	88d6670a-5707-4972-af61-d237899ea9d8	output.validation	2026-11-24 19:21:47.681979+00	0	OK	\N
541	5cbbcfac8ad6b64cd6ff964c3ea94828	88d6670a-5707-4972-af61-d237899ea9d8	db.save_extraction	2026-11-24 19:21:47.682205+00	0	OK	\N
542	5cbbcfac8ad6b64cd6ff964c3ea94828	53132422-ee48-4482-b5e6-8a204cbd6a3e	db.read_document	2026-11-24 19:21:47.68921+00	0	OK	\N
543	5cbbcfac8ad6b64cd6ff964c3ea94828	53132422-ee48-4482-b5e6-8a204cbd6a3e	ai.inference	2026-11-24 19:21:47.689376+00	0	OK	\N
544	5cbbcfac8ad6b64cd6ff964c3ea94828	53132422-ee48-4482-b5e6-8a204cbd6a3e	output.validation	2026-11-24 19:21:47.689628+00	0	OK	\N
545	5cbbcfac8ad6b64cd6ff964c3ea94828	53132422-ee48-4482-b5e6-8a204cbd6a3e	db.save_extraction	2026-11-24 19:21:47.689902+00	0	OK	\N
546	5cbbcfac8ad6b64cd6ff964c3ea94828	\N	graph.build	2026-11-24 19:21:47.695175+00	16	OK	\N
547	5cbbcfac8ad6b64cd6ff964c3ea94828	\N	rules.evaluate	2026-11-24 19:21:47.711766+00	8	OK	\N
548	5cbbcfac8ad6b64cd6ff964c3ea94828	\N	db.save_findings	2026-11-24 19:21:47.720181+00	0	OK	\N
549	3341c653d392c0cfed83238d25e1e4a4	94efd2c8-107e-441a-9d6c-951ee06df0ad	db.read_document	2026-11-24 19:21:47.727245+00	0	OK	\N
550	3341c653d392c0cfed83238d25e1e4a4	94efd2c8-107e-441a-9d6c-951ee06df0ad	ai.inference	2026-11-24 19:21:47.727447+00	0	OK	\N
551	3341c653d392c0cfed83238d25e1e4a4	94efd2c8-107e-441a-9d6c-951ee06df0ad	output.validation	2026-11-24 19:21:47.727679+00	0	OK	\N
552	3341c653d392c0cfed83238d25e1e4a4	94efd2c8-107e-441a-9d6c-951ee06df0ad	db.save_extraction	2026-11-24 19:21:47.727965+00	0	OK	\N
553	3341c653d392c0cfed83238d25e1e4a4	3d3229b0-ec9a-41fc-bd04-f5d40afb92af	db.read_document	2026-11-24 19:21:47.733632+00	0	OK	\N
554	3341c653d392c0cfed83238d25e1e4a4	3d3229b0-ec9a-41fc-bd04-f5d40afb92af	ai.inference	2026-11-24 19:21:47.733824+00	0	OK	\N
555	3341c653d392c0cfed83238d25e1e4a4	3d3229b0-ec9a-41fc-bd04-f5d40afb92af	output.validation	2026-11-24 19:21:47.734036+00	0	OK	\N
556	3341c653d392c0cfed83238d25e1e4a4	3d3229b0-ec9a-41fc-bd04-f5d40afb92af	db.save_extraction	2026-11-24 19:21:47.734259+00	0	OK	\N
557	3341c653d392c0cfed83238d25e1e4a4	fe4e5991-7159-4ffa-b6ae-76bc849a602b	db.read_document	2026-11-24 19:21:47.739523+00	0	OK	\N
558	3341c653d392c0cfed83238d25e1e4a4	fe4e5991-7159-4ffa-b6ae-76bc849a602b	ai.inference	2026-11-24 19:21:47.739692+00	0	OK	\N
559	3341c653d392c0cfed83238d25e1e4a4	fe4e5991-7159-4ffa-b6ae-76bc849a602b	output.validation	2026-11-24 19:21:47.739915+00	0	OK	\N
560	3341c653d392c0cfed83238d25e1e4a4	fe4e5991-7159-4ffa-b6ae-76bc849a602b	db.save_extraction	2026-11-24 19:21:47.740128+00	0	OK	\N
561	3341c653d392c0cfed83238d25e1e4a4	\N	graph.build	2026-11-24 19:21:47.744863+00	16	OK	\N
562	3341c653d392c0cfed83238d25e1e4a4	\N	rules.evaluate	2026-11-24 19:21:47.761455+00	7	OK	\N
563	3341c653d392c0cfed83238d25e1e4a4	\N	db.save_findings	2026-11-24 19:21:47.769006+00	0	OK	\N
564	f34e84dc271b9aa29ccd6a544ecaf050	aa48d5d6-08d6-4948-a5d1-a25589f558d9	db.read_document	2026-11-24 19:21:47.777785+00	0	OK	\N
565	f34e84dc271b9aa29ccd6a544ecaf050	aa48d5d6-08d6-4948-a5d1-a25589f558d9	ai.inference	2026-11-24 19:21:47.777961+00	0	OK	\N
566	f34e84dc271b9aa29ccd6a544ecaf050	aa48d5d6-08d6-4948-a5d1-a25589f558d9	output.validation	2026-11-24 19:21:47.778193+00	0	OK	\N
567	f34e84dc271b9aa29ccd6a544ecaf050	aa48d5d6-08d6-4948-a5d1-a25589f558d9	db.save_extraction	2026-11-24 19:21:47.778467+00	0	OK	\N
568	f34e84dc271b9aa29ccd6a544ecaf050	560f70e6-039d-43bc-a477-3e6d5f3e5f7d	db.read_document	2026-11-24 19:21:47.784091+00	0	OK	\N
569	f34e84dc271b9aa29ccd6a544ecaf050	560f70e6-039d-43bc-a477-3e6d5f3e5f7d	ai.inference	2026-11-24 19:21:47.784259+00	0	OK	\N
570	f34e84dc271b9aa29ccd6a544ecaf050	560f70e6-039d-43bc-a477-3e6d5f3e5f7d	output.validation	2026-11-24 19:21:47.784474+00	0	OK	\N
571	f34e84dc271b9aa29ccd6a544ecaf050	560f70e6-039d-43bc-a477-3e6d5f3e5f7d	db.save_extraction	2026-11-24 19:21:47.784705+00	0	OK	\N
572	f34e84dc271b9aa29ccd6a544ecaf050	\N	graph.build	2026-11-24 19:21:47.789417+00	12	OK	\N
573	f34e84dc271b9aa29ccd6a544ecaf050	\N	rules.evaluate	2026-11-24 19:21:47.801572+00	7	OK	\N
574	f34e84dc271b9aa29ccd6a544ecaf050	\N	rag.retrieve	2026-11-24 19:21:47.80945+00	368	ERROR	search_error
575	f34e84dc271b9aa29ccd6a544ecaf050	\N	db.save_findings	2026-11-24 19:21:48.179815+00	1	OK	\N
576	5990ea0385bf1cf95d39c5cf9767192a	f98bab30-2373-4836-8763-acd476d92007	db.read_document	2026-11-24 19:21:48.188329+00	0	OK	\N
577	5990ea0385bf1cf95d39c5cf9767192a	f98bab30-2373-4836-8763-acd476d92007	ai.inference	2026-11-24 19:21:48.18852+00	0	OK	\N
578	5990ea0385bf1cf95d39c5cf9767192a	f98bab30-2373-4836-8763-acd476d92007	output.validation	2026-11-24 19:21:48.188758+00	0	OK	\N
579	5990ea0385bf1cf95d39c5cf9767192a	f98bab30-2373-4836-8763-acd476d92007	db.save_extraction	2026-11-24 19:21:48.189015+00	0	OK	\N
580	5990ea0385bf1cf95d39c5cf9767192a	9efb4a45-436a-4220-b24f-73437978186c	db.read_document	2026-11-24 19:21:48.196255+00	0	OK	\N
581	5990ea0385bf1cf95d39c5cf9767192a	9efb4a45-436a-4220-b24f-73437978186c	ai.inference	2026-11-24 19:21:48.196455+00	0	OK	\N
582	5990ea0385bf1cf95d39c5cf9767192a	9efb4a45-436a-4220-b24f-73437978186c	output.validation	2026-11-24 19:21:48.196678+00	0	OK	\N
583	5990ea0385bf1cf95d39c5cf9767192a	9efb4a45-436a-4220-b24f-73437978186c	db.save_extraction	2026-11-24 19:21:48.196949+00	0	OK	\N
584	5990ea0385bf1cf95d39c5cf9767192a	\N	graph.build	2026-11-24 19:21:48.202068+00	11	OK	\N
585	5990ea0385bf1cf95d39c5cf9767192a	\N	rules.evaluate	2026-11-24 19:21:48.213931+00	10	OK	\N
586	5990ea0385bf1cf95d39c5cf9767192a	\N	rag.retrieve	2026-11-24 19:21:48.224304+00	338	ERROR	search_error
587	5990ea0385bf1cf95d39c5cf9767192a	\N	db.save_findings	2026-11-24 19:21:48.565464+00	1	OK	\N
588	e72b8f6cdc48a7469346419be1956fd2	caed3379-9d17-4506-b69b-b7692104b40c	db.read_document	2026-11-24 19:21:48.575304+00	0	OK	\N
589	e72b8f6cdc48a7469346419be1956fd2	caed3379-9d17-4506-b69b-b7692104b40c	ai.inference	2026-11-24 19:21:48.575483+00	0	OK	\N
590	e72b8f6cdc48a7469346419be1956fd2	caed3379-9d17-4506-b69b-b7692104b40c	output.validation	2026-11-24 19:21:48.575806+00	0	OK	\N
591	e72b8f6cdc48a7469346419be1956fd2	caed3379-9d17-4506-b69b-b7692104b40c	db.save_extraction	2026-11-24 19:21:48.576117+00	0	OK	\N
592	e72b8f6cdc48a7469346419be1956fd2	458f300b-128f-4fb4-8a95-d54e5d0659e7	db.read_document	2026-11-24 19:21:48.581568+00	0	OK	\N
593	e72b8f6cdc48a7469346419be1956fd2	458f300b-128f-4fb4-8a95-d54e5d0659e7	ai.inference	2026-11-24 19:21:48.58175+00	0	OK	\N
594	e72b8f6cdc48a7469346419be1956fd2	458f300b-128f-4fb4-8a95-d54e5d0659e7	output.validation	2026-11-24 19:21:48.581959+00	0	OK	\N
595	e72b8f6cdc48a7469346419be1956fd2	458f300b-128f-4fb4-8a95-d54e5d0659e7	db.save_extraction	2026-11-24 19:21:48.582177+00	0	OK	\N
596	e72b8f6cdc48a7469346419be1956fd2	\N	graph.build	2026-11-24 19:21:48.587287+00	12	OK	\N
597	e72b8f6cdc48a7469346419be1956fd2	\N	rules.evaluate	2026-11-24 19:21:48.599909+00	8	OK	\N
598	e72b8f6cdc48a7469346419be1956fd2	\N	db.save_findings	2026-11-24 19:21:48.608901+00	0	OK	\N
599	e7609cba1b4153f7eb57c5a0cc75e3ab	a3b93659-a7a9-45b7-883a-ba509c7c740d	db.read_document	2026-11-24 19:21:48.61548+00	0	OK	\N
600	e7609cba1b4153f7eb57c5a0cc75e3ab	a3b93659-a7a9-45b7-883a-ba509c7c740d	ai.inference	2026-11-24 19:21:48.615646+00	0	OK	\N
601	e7609cba1b4153f7eb57c5a0cc75e3ab	a3b93659-a7a9-45b7-883a-ba509c7c740d	output.validation	2026-11-24 19:21:48.615982+00	0	OK	\N
602	e7609cba1b4153f7eb57c5a0cc75e3ab	a3b93659-a7a9-45b7-883a-ba509c7c740d	db.save_extraction	2026-11-24 19:21:48.616287+00	0	OK	\N
603	e7609cba1b4153f7eb57c5a0cc75e3ab	464e46a4-3a48-4b5c-a2f1-fa568175a53f	db.read_document	2026-11-24 19:21:48.62225+00	0	OK	\N
604	e7609cba1b4153f7eb57c5a0cc75e3ab	464e46a4-3a48-4b5c-a2f1-fa568175a53f	ai.inference	2026-11-24 19:21:48.622414+00	0	OK	\N
605	e7609cba1b4153f7eb57c5a0cc75e3ab	464e46a4-3a48-4b5c-a2f1-fa568175a53f	output.validation	2026-11-24 19:21:48.622623+00	0	OK	\N
606	e7609cba1b4153f7eb57c5a0cc75e3ab	464e46a4-3a48-4b5c-a2f1-fa568175a53f	db.save_extraction	2026-11-24 19:21:48.622884+00	0	OK	\N
607	e7609cba1b4153f7eb57c5a0cc75e3ab	32fb376c-cedc-420e-81e3-edfe8ae83570	db.read_document	2026-11-24 19:21:48.628254+00	0	OK	\N
608	e7609cba1b4153f7eb57c5a0cc75e3ab	32fb376c-cedc-420e-81e3-edfe8ae83570	ai.inference	2026-11-24 19:21:48.628418+00	0	OK	\N
609	e7609cba1b4153f7eb57c5a0cc75e3ab	32fb376c-cedc-420e-81e3-edfe8ae83570	output.validation	2026-11-24 19:21:48.628619+00	0	OK	\N
610	e7609cba1b4153f7eb57c5a0cc75e3ab	32fb376c-cedc-420e-81e3-edfe8ae83570	db.save_extraction	2026-11-24 19:21:48.628864+00	0	OK	\N
611	e7609cba1b4153f7eb57c5a0cc75e3ab	\N	graph.build	2026-11-24 19:21:48.633527+00	14	OK	\N
612	e7609cba1b4153f7eb57c5a0cc75e3ab	\N	rules.evaluate	2026-11-24 19:21:48.647896+00	9	OK	\N
613	e7609cba1b4153f7eb57c5a0cc75e3ab	\N	db.save_findings	2026-11-24 19:21:48.65793+00	0	OK	\N
614	eb9c85a6d511d15d97f4df830955b57d	ff42a759-fcd4-42ed-90f6-060083e936d2	db.read_document	2026-11-24 19:21:48.667873+00	0	OK	\N
615	eb9c85a6d511d15d97f4df830955b57d	ff42a759-fcd4-42ed-90f6-060083e936d2	ai.inference	2026-11-24 19:21:48.66805+00	0	OK	\N
616	eb9c85a6d511d15d97f4df830955b57d	ff42a759-fcd4-42ed-90f6-060083e936d2	output.validation	2026-11-24 19:21:48.668278+00	0	OK	\N
617	eb9c85a6d511d15d97f4df830955b57d	ff42a759-fcd4-42ed-90f6-060083e936d2	db.save_extraction	2026-11-24 19:21:48.668523+00	0	OK	\N
618	eb9c85a6d511d15d97f4df830955b57d	6892bf57-3a65-4c82-9063-b767761a8213	db.read_document	2026-11-24 19:21:48.673935+00	0	OK	\N
619	eb9c85a6d511d15d97f4df830955b57d	6892bf57-3a65-4c82-9063-b767761a8213	ai.inference	2026-11-24 19:21:48.674101+00	0	OK	\N
620	eb9c85a6d511d15d97f4df830955b57d	6892bf57-3a65-4c82-9063-b767761a8213	output.validation	2026-11-24 19:21:48.674318+00	0	OK	\N
621	eb9c85a6d511d15d97f4df830955b57d	6892bf57-3a65-4c82-9063-b767761a8213	db.save_extraction	2026-11-24 19:21:48.674553+00	0	OK	\N
622	eb9c85a6d511d15d97f4df830955b57d	96b8e4d7-6685-4c2d-ad4b-919c2474308b	db.read_document	2026-11-24 19:21:48.679884+00	0	OK	\N
623	eb9c85a6d511d15d97f4df830955b57d	96b8e4d7-6685-4c2d-ad4b-919c2474308b	ai.inference	2026-11-24 19:21:48.680051+00	0	OK	\N
624	eb9c85a6d511d15d97f4df830955b57d	96b8e4d7-6685-4c2d-ad4b-919c2474308b	output.validation	2026-11-24 19:21:48.680263+00	0	OK	\N
625	eb9c85a6d511d15d97f4df830955b57d	96b8e4d7-6685-4c2d-ad4b-919c2474308b	db.save_extraction	2026-11-24 19:21:48.680476+00	0	OK	\N
626	eb9c85a6d511d15d97f4df830955b57d	\N	graph.build	2026-11-24 19:21:48.685585+00	16	OK	\N
627	eb9c85a6d511d15d97f4df830955b57d	\N	rules.evaluate	2026-11-24 19:21:48.701744+00	8	OK	\N
628	eb9c85a6d511d15d97f4df830955b57d	\N	rag.retrieve	2026-11-24 19:21:48.710191+00	179	ERROR	search_error
629	eb9c85a6d511d15d97f4df830955b57d	\N	db.save_findings	2026-11-24 19:21:48.891389+00	1	OK	\N
1005	7eac03138655779dde757e87dda0f03f	\N	db.save_findings	2026-11-24 19:21:53.759694+00	1	OK	\N
630	0c65bdbe367f35f808fe4a2678590067	cabc22a8-37e5-4e23-b0c3-48cc16fceee4	db.read_document	2026-11-24 19:21:48.900702+00	0	OK	\N
631	0c65bdbe367f35f808fe4a2678590067	cabc22a8-37e5-4e23-b0c3-48cc16fceee4	ai.inference	2026-11-24 19:21:48.900928+00	0	OK	\N
632	0c65bdbe367f35f808fe4a2678590067	cabc22a8-37e5-4e23-b0c3-48cc16fceee4	output.validation	2026-11-24 19:21:48.901144+00	0	OK	\N
633	0c65bdbe367f35f808fe4a2678590067	cabc22a8-37e5-4e23-b0c3-48cc16fceee4	db.save_extraction	2026-11-24 19:21:48.90139+00	0	OK	\N
634	0c65bdbe367f35f808fe4a2678590067	10f835cc-beed-4bd3-aa7e-2b7cf82dd06e	db.read_document	2026-11-24 19:21:48.907478+00	0	OK	\N
635	0c65bdbe367f35f808fe4a2678590067	10f835cc-beed-4bd3-aa7e-2b7cf82dd06e	ai.inference	2026-11-24 19:21:48.907662+00	0	OK	\N
636	0c65bdbe367f35f808fe4a2678590067	10f835cc-beed-4bd3-aa7e-2b7cf82dd06e	output.validation	2026-11-24 19:21:48.907909+00	0	OK	\N
637	0c65bdbe367f35f808fe4a2678590067	10f835cc-beed-4bd3-aa7e-2b7cf82dd06e	db.save_extraction	2026-11-24 19:21:48.908163+00	0	OK	\N
638	0c65bdbe367f35f808fe4a2678590067	ac90c2bd-3276-4057-a008-86d4c69d1419	db.read_document	2026-11-24 19:21:48.914006+00	0	OK	\N
639	0c65bdbe367f35f808fe4a2678590067	ac90c2bd-3276-4057-a008-86d4c69d1419	ai.inference	2026-11-24 19:21:48.914173+00	0	OK	\N
640	0c65bdbe367f35f808fe4a2678590067	ac90c2bd-3276-4057-a008-86d4c69d1419	output.validation	2026-11-24 19:21:48.914375+00	0	OK	\N
641	0c65bdbe367f35f808fe4a2678590067	ac90c2bd-3276-4057-a008-86d4c69d1419	db.save_extraction	2026-11-24 19:21:48.914613+00	0	OK	\N
642	0c65bdbe367f35f808fe4a2678590067	\N	graph.build	2026-11-24 19:21:48.919407+00	16	OK	\N
643	0c65bdbe367f35f808fe4a2678590067	\N	rules.evaluate	2026-11-24 19:21:48.93562+00	10	OK	\N
644	0c65bdbe367f35f808fe4a2678590067	\N	rag.retrieve	2026-11-24 19:21:48.945831+00	191	ERROR	search_error
645	0c65bdbe367f35f808fe4a2678590067	\N	db.save_findings	2026-11-24 19:21:49.138985+00	1	OK	\N
646	a35b10f8ee5ee7576e1fbc5f74008337	8066996d-1955-4492-921d-24836ea50281	db.read_document	2026-11-24 19:21:49.147693+00	0	OK	\N
647	a35b10f8ee5ee7576e1fbc5f74008337	8066996d-1955-4492-921d-24836ea50281	ai.inference	2026-11-24 19:21:49.147918+00	0	OK	\N
648	a35b10f8ee5ee7576e1fbc5f74008337	8066996d-1955-4492-921d-24836ea50281	output.validation	2026-11-24 19:21:49.148128+00	0	OK	\N
649	a35b10f8ee5ee7576e1fbc5f74008337	8066996d-1955-4492-921d-24836ea50281	db.save_extraction	2026-11-24 19:21:49.148387+00	0	OK	\N
650	a35b10f8ee5ee7576e1fbc5f74008337	11d8a3ca-4bc2-46c4-8801-d877de071e58	db.read_document	2026-11-24 19:21:49.153872+00	0	OK	\N
651	a35b10f8ee5ee7576e1fbc5f74008337	11d8a3ca-4bc2-46c4-8801-d877de071e58	ai.inference	2026-11-24 19:21:49.15404+00	0	OK	\N
652	a35b10f8ee5ee7576e1fbc5f74008337	11d8a3ca-4bc2-46c4-8801-d877de071e58	output.validation	2026-11-24 19:21:49.154247+00	0	OK	\N
653	a35b10f8ee5ee7576e1fbc5f74008337	11d8a3ca-4bc2-46c4-8801-d877de071e58	db.save_extraction	2026-11-24 19:21:49.154473+00	0	OK	\N
654	a35b10f8ee5ee7576e1fbc5f74008337	a45f92ae-4f5b-477b-8fd2-b5d58240e507	db.read_document	2026-11-24 19:21:49.15988+00	0	OK	\N
655	a35b10f8ee5ee7576e1fbc5f74008337	a45f92ae-4f5b-477b-8fd2-b5d58240e507	ai.inference	2026-11-24 19:21:49.160048+00	0	OK	\N
656	a35b10f8ee5ee7576e1fbc5f74008337	a45f92ae-4f5b-477b-8fd2-b5d58240e507	output.validation	2026-11-24 19:21:49.160271+00	0	OK	\N
657	a35b10f8ee5ee7576e1fbc5f74008337	a45f92ae-4f5b-477b-8fd2-b5d58240e507	db.save_extraction	2026-11-24 19:21:49.160493+00	0	OK	\N
658	a35b10f8ee5ee7576e1fbc5f74008337	\N	graph.build	2026-11-24 19:21:49.165696+00	17	OK	\N
659	a35b10f8ee5ee7576e1fbc5f74008337	\N	rules.evaluate	2026-11-24 19:21:49.183412+00	10	OK	\N
660	a35b10f8ee5ee7576e1fbc5f74008337	\N	rag.retrieve	2026-11-24 19:21:49.193848+00	337	ERROR	search_error
661	a35b10f8ee5ee7576e1fbc5f74008337	\N	db.save_findings	2026-11-24 19:21:49.533212+00	1	OK	\N
662	3e39c5d9bce3158f78b2c4a52771a7a1	a6487663-281c-441d-9302-5e6a91861cc2	db.read_document	2026-11-24 19:21:49.542259+00	0	OK	\N
663	3e39c5d9bce3158f78b2c4a52771a7a1	a6487663-281c-441d-9302-5e6a91861cc2	ai.inference	2026-11-24 19:21:49.542428+00	0	OK	\N
664	3e39c5d9bce3158f78b2c4a52771a7a1	a6487663-281c-441d-9302-5e6a91861cc2	output.validation	2026-11-24 19:21:49.542645+00	0	OK	\N
665	3e39c5d9bce3158f78b2c4a52771a7a1	a6487663-281c-441d-9302-5e6a91861cc2	db.save_extraction	2026-11-24 19:21:49.542914+00	0	OK	\N
666	3e39c5d9bce3158f78b2c4a52771a7a1	678c7ec4-cbfc-41e1-8eca-6961c3326e74	db.read_document	2026-11-24 19:21:49.548348+00	0	OK	\N
667	3e39c5d9bce3158f78b2c4a52771a7a1	678c7ec4-cbfc-41e1-8eca-6961c3326e74	ai.inference	2026-11-24 19:21:49.548512+00	0	OK	\N
668	3e39c5d9bce3158f78b2c4a52771a7a1	678c7ec4-cbfc-41e1-8eca-6961c3326e74	output.validation	2026-11-24 19:21:49.548722+00	0	OK	\N
669	3e39c5d9bce3158f78b2c4a52771a7a1	678c7ec4-cbfc-41e1-8eca-6961c3326e74	db.save_extraction	2026-11-24 19:21:49.549002+00	0	OK	\N
670	3e39c5d9bce3158f78b2c4a52771a7a1	2bea21ec-d225-4698-a542-b3b4222f09a7	db.read_document	2026-11-24 19:21:49.554222+00	0	OK	\N
671	3e39c5d9bce3158f78b2c4a52771a7a1	2bea21ec-d225-4698-a542-b3b4222f09a7	ai.inference	2026-11-24 19:21:49.554388+00	0	OK	\N
672	3e39c5d9bce3158f78b2c4a52771a7a1	2bea21ec-d225-4698-a542-b3b4222f09a7	output.validation	2026-11-24 19:21:49.554593+00	0	OK	\N
673	3e39c5d9bce3158f78b2c4a52771a7a1	2bea21ec-d225-4698-a542-b3b4222f09a7	db.save_extraction	2026-11-24 19:21:49.554819+00	0	OK	\N
674	3e39c5d9bce3158f78b2c4a52771a7a1	\N	graph.build	2026-11-24 19:21:49.559377+00	16	OK	\N
675	3e39c5d9bce3158f78b2c4a52771a7a1	\N	rules.evaluate	2026-11-24 19:21:49.576173+00	9	OK	\N
676	3e39c5d9bce3158f78b2c4a52771a7a1	\N	db.save_findings	2026-11-24 19:21:49.586065+00	0	OK	\N
677	5361e2e419b1fe2894c5655c65177d55	e25724b0-e18b-42cb-9066-3067461598ab	db.read_document	2026-11-24 19:21:49.59337+00	0	OK	\N
678	5361e2e419b1fe2894c5655c65177d55	e25724b0-e18b-42cb-9066-3067461598ab	ai.inference	2026-11-24 19:21:49.593566+00	0	OK	\N
679	5361e2e419b1fe2894c5655c65177d55	e25724b0-e18b-42cb-9066-3067461598ab	output.validation	2026-11-24 19:21:49.593812+00	0	OK	\N
680	5361e2e419b1fe2894c5655c65177d55	e25724b0-e18b-42cb-9066-3067461598ab	db.save_extraction	2026-11-24 19:21:49.594078+00	0	OK	\N
681	5361e2e419b1fe2894c5655c65177d55	3cdb5363-7595-48ca-84c1-2805f45a437c	db.read_document	2026-11-24 19:21:49.59963+00	0	OK	\N
682	5361e2e419b1fe2894c5655c65177d55	3cdb5363-7595-48ca-84c1-2805f45a437c	ai.inference	2026-11-24 19:21:49.599824+00	0	OK	\N
683	5361e2e419b1fe2894c5655c65177d55	3cdb5363-7595-48ca-84c1-2805f45a437c	output.validation	2026-11-24 19:21:49.600044+00	0	OK	\N
684	5361e2e419b1fe2894c5655c65177d55	3cdb5363-7595-48ca-84c1-2805f45a437c	db.save_extraction	2026-11-24 19:21:49.600281+00	0	OK	\N
685	5361e2e419b1fe2894c5655c65177d55	d8f6129b-3ae5-47e7-85c8-819d192a067e	db.read_document	2026-11-24 19:21:49.605879+00	0	OK	\N
686	5361e2e419b1fe2894c5655c65177d55	d8f6129b-3ae5-47e7-85c8-819d192a067e	ai.inference	2026-11-24 19:21:49.60605+00	0	OK	\N
687	5361e2e419b1fe2894c5655c65177d55	d8f6129b-3ae5-47e7-85c8-819d192a067e	output.validation	2026-11-24 19:21:49.606268+00	0	OK	\N
688	5361e2e419b1fe2894c5655c65177d55	d8f6129b-3ae5-47e7-85c8-819d192a067e	db.save_extraction	2026-11-24 19:21:49.606509+00	0	OK	\N
689	5361e2e419b1fe2894c5655c65177d55	\N	graph.build	2026-11-24 19:21:49.611665+00	16	OK	\N
690	5361e2e419b1fe2894c5655c65177d55	\N	rules.evaluate	2026-11-24 19:21:49.628073+00	8	OK	\N
691	5361e2e419b1fe2894c5655c65177d55	\N	rag.retrieve	2026-11-24 19:21:49.636653+00	348	ERROR	search_error
693	a49e47a442c939b12dae580de50dcaa2	db7e8ee1-c976-4aac-a37c-f6f271f808f3	db.read_document	2026-11-24 19:21:49.995313+00	0	OK	\N
694	a49e47a442c939b12dae580de50dcaa2	db7e8ee1-c976-4aac-a37c-f6f271f808f3	ai.inference	2026-11-24 19:21:49.995485+00	0	OK	\N
695	a49e47a442c939b12dae580de50dcaa2	db7e8ee1-c976-4aac-a37c-f6f271f808f3	output.validation	2026-11-24 19:21:49.99571+00	0	OK	\N
696	a49e47a442c939b12dae580de50dcaa2	db7e8ee1-c976-4aac-a37c-f6f271f808f3	db.save_extraction	2026-11-24 19:21:49.995994+00	0	OK	\N
697	a49e47a442c939b12dae580de50dcaa2	2e80220b-84cf-468e-a8a7-cc1865077f3a	db.read_document	2026-11-24 19:21:50.001659+00	0	OK	\N
698	a49e47a442c939b12dae580de50dcaa2	2e80220b-84cf-468e-a8a7-cc1865077f3a	ai.inference	2026-11-24 19:21:50.00185+00	0	OK	\N
699	a49e47a442c939b12dae580de50dcaa2	2e80220b-84cf-468e-a8a7-cc1865077f3a	output.validation	2026-11-24 19:21:50.002058+00	0	OK	\N
700	a49e47a442c939b12dae580de50dcaa2	2e80220b-84cf-468e-a8a7-cc1865077f3a	db.save_extraction	2026-11-24 19:21:50.002288+00	0	OK	\N
701	a49e47a442c939b12dae580de50dcaa2	530c8462-c4f1-4f3d-903e-b33e55ec66d4	db.read_document	2026-11-24 19:21:50.007651+00	0	OK	\N
702	a49e47a442c939b12dae580de50dcaa2	530c8462-c4f1-4f3d-903e-b33e55ec66d4	ai.inference	2026-11-24 19:21:50.007839+00	0	OK	\N
703	a49e47a442c939b12dae580de50dcaa2	530c8462-c4f1-4f3d-903e-b33e55ec66d4	output.validation	2026-11-24 19:21:50.008039+00	0	OK	\N
704	a49e47a442c939b12dae580de50dcaa2	530c8462-c4f1-4f3d-903e-b33e55ec66d4	db.save_extraction	2026-11-24 19:21:50.008244+00	0	OK	\N
705	a49e47a442c939b12dae580de50dcaa2	\N	graph.build	2026-11-24 19:21:50.013071+00	15	OK	\N
706	a49e47a442c939b12dae580de50dcaa2	\N	rules.evaluate	2026-11-24 19:21:50.029115+00	11	OK	\N
707	a49e47a442c939b12dae580de50dcaa2	\N	rag.retrieve	2026-11-24 19:21:50.040681+00	280	ERROR	search_error
708	a49e47a442c939b12dae580de50dcaa2	\N	db.save_findings	2026-11-24 19:21:50.324522+00	1	OK	\N
709	00967e6a47a9589524f68fd8081c36a8	f9245f53-6ac9-42b9-b257-e480449d9260	db.read_document	2026-11-24 19:21:50.337917+00	0	OK	\N
710	00967e6a47a9589524f68fd8081c36a8	f9245f53-6ac9-42b9-b257-e480449d9260	ai.inference	2026-11-24 19:21:50.339795+00	0	OK	\N
711	00967e6a47a9589524f68fd8081c36a8	f9245f53-6ac9-42b9-b257-e480449d9260	output.validation	2026-11-24 19:21:50.340035+00	0	OK	\N
712	00967e6a47a9589524f68fd8081c36a8	f9245f53-6ac9-42b9-b257-e480449d9260	db.save_extraction	2026-11-24 19:21:50.34029+00	0	OK	\N
713	00967e6a47a9589524f68fd8081c36a8	6698b970-fbdc-4abe-a4a9-53fa061562d4	db.read_document	2026-11-24 19:21:50.347196+00	0	OK	\N
714	00967e6a47a9589524f68fd8081c36a8	6698b970-fbdc-4abe-a4a9-53fa061562d4	ai.inference	2026-11-24 19:21:50.347365+00	0	OK	\N
715	00967e6a47a9589524f68fd8081c36a8	6698b970-fbdc-4abe-a4a9-53fa061562d4	output.validation	2026-11-24 19:21:50.347574+00	0	OK	\N
716	00967e6a47a9589524f68fd8081c36a8	6698b970-fbdc-4abe-a4a9-53fa061562d4	db.save_extraction	2026-11-24 19:21:50.347845+00	0	OK	\N
717	00967e6a47a9589524f68fd8081c36a8	489bbc5c-f42a-4331-9ba1-c9cbd00a186e	db.read_document	2026-11-24 19:21:50.353414+00	0	OK	\N
718	00967e6a47a9589524f68fd8081c36a8	489bbc5c-f42a-4331-9ba1-c9cbd00a186e	ai.inference	2026-11-24 19:21:50.353579+00	0	OK	\N
719	00967e6a47a9589524f68fd8081c36a8	489bbc5c-f42a-4331-9ba1-c9cbd00a186e	output.validation	2026-11-24 19:21:50.353799+00	0	OK	\N
720	00967e6a47a9589524f68fd8081c36a8	489bbc5c-f42a-4331-9ba1-c9cbd00a186e	db.save_extraction	2026-11-24 19:21:50.354004+00	0	OK	\N
721	00967e6a47a9589524f68fd8081c36a8	\N	graph.build	2026-11-24 19:21:50.359167+00	16	OK	\N
722	00967e6a47a9589524f68fd8081c36a8	\N	rules.evaluate	2026-11-24 19:21:50.375457+00	10	OK	\N
723	00967e6a47a9589524f68fd8081c36a8	\N	db.save_findings	2026-11-24 19:21:50.385776+00	0	OK	\N
724	1d8c793b75a7ab77e1c813d4099a07f9	2b7b1d05-114e-4686-b124-19798c2e94a3	db.read_document	2026-11-24 19:21:50.392721+00	0	OK	\N
725	1d8c793b75a7ab77e1c813d4099a07f9	2b7b1d05-114e-4686-b124-19798c2e94a3	ai.inference	2026-11-24 19:21:50.39292+00	0	OK	\N
726	1d8c793b75a7ab77e1c813d4099a07f9	2b7b1d05-114e-4686-b124-19798c2e94a3	output.validation	2026-11-24 19:21:50.393124+00	0	OK	\N
727	1d8c793b75a7ab77e1c813d4099a07f9	2b7b1d05-114e-4686-b124-19798c2e94a3	db.save_extraction	2026-11-24 19:21:50.393373+00	0	OK	\N
728	1d8c793b75a7ab77e1c813d4099a07f9	63b138fa-40e7-4543-bf44-5d3a8631e2cd	db.read_document	2026-11-24 19:21:50.398563+00	0	OK	\N
729	1d8c793b75a7ab77e1c813d4099a07f9	63b138fa-40e7-4543-bf44-5d3a8631e2cd	ai.inference	2026-11-24 19:21:50.398746+00	0	OK	\N
730	1d8c793b75a7ab77e1c813d4099a07f9	63b138fa-40e7-4543-bf44-5d3a8631e2cd	output.validation	2026-11-24 19:21:50.398966+00	0	OK	\N
731	1d8c793b75a7ab77e1c813d4099a07f9	63b138fa-40e7-4543-bf44-5d3a8631e2cd	db.save_extraction	2026-11-24 19:21:50.399196+00	0	OK	\N
732	1d8c793b75a7ab77e1c813d4099a07f9	40749ee7-b861-4cc2-ad22-aec82eabd881	db.read_document	2026-11-24 19:21:50.404319+00	0	OK	\N
733	1d8c793b75a7ab77e1c813d4099a07f9	40749ee7-b861-4cc2-ad22-aec82eabd881	ai.inference	2026-11-24 19:21:50.404488+00	0	OK	\N
734	1d8c793b75a7ab77e1c813d4099a07f9	40749ee7-b861-4cc2-ad22-aec82eabd881	output.validation	2026-11-24 19:21:50.404686+00	0	OK	\N
735	1d8c793b75a7ab77e1c813d4099a07f9	40749ee7-b861-4cc2-ad22-aec82eabd881	db.save_extraction	2026-11-24 19:21:50.404955+00	0	OK	\N
736	1d8c793b75a7ab77e1c813d4099a07f9	\N	graph.build	2026-11-24 19:21:50.409624+00	16	OK	\N
737	1d8c793b75a7ab77e1c813d4099a07f9	\N	rules.evaluate	2026-11-24 19:21:50.426049+00	8	OK	\N
738	1d8c793b75a7ab77e1c813d4099a07f9	\N	db.save_findings	2026-11-24 19:21:50.434946+00	0	OK	\N
739	02b1841309a20f95a5bf07d7bb929fc3	e0c0402d-9c8d-4d38-b470-5cc88d3ee317	db.read_document	2026-11-24 19:21:50.442071+00	0	OK	\N
740	02b1841309a20f95a5bf07d7bb929fc3	e0c0402d-9c8d-4d38-b470-5cc88d3ee317	ai.inference	2026-11-24 19:21:50.442249+00	0	OK	\N
741	02b1841309a20f95a5bf07d7bb929fc3	e0c0402d-9c8d-4d38-b470-5cc88d3ee317	output.validation	2026-11-24 19:21:50.442465+00	0	OK	\N
742	02b1841309a20f95a5bf07d7bb929fc3	e0c0402d-9c8d-4d38-b470-5cc88d3ee317	db.save_extraction	2026-11-24 19:21:50.442764+00	0	OK	\N
743	02b1841309a20f95a5bf07d7bb929fc3	69e8c24a-ae7c-4c64-a430-e53e9b366850	db.read_document	2026-11-24 19:21:50.448386+00	0	OK	\N
744	02b1841309a20f95a5bf07d7bb929fc3	69e8c24a-ae7c-4c64-a430-e53e9b366850	ai.inference	2026-11-24 19:21:50.448555+00	0	OK	\N
745	02b1841309a20f95a5bf07d7bb929fc3	69e8c24a-ae7c-4c64-a430-e53e9b366850	output.validation	2026-11-24 19:21:50.4488+00	0	OK	\N
746	02b1841309a20f95a5bf07d7bb929fc3	69e8c24a-ae7c-4c64-a430-e53e9b366850	db.save_extraction	2026-11-24 19:21:50.449046+00	0	OK	\N
747	02b1841309a20f95a5bf07d7bb929fc3	\N	graph.build	2026-11-24 19:21:50.453974+00	12	OK	\N
748	02b1841309a20f95a5bf07d7bb929fc3	\N	rules.evaluate	2026-11-24 19:21:50.466105+00	8	OK	\N
749	02b1841309a20f95a5bf07d7bb929fc3	\N	rag.retrieve	2026-11-24 19:21:50.474256+00	494	ERROR	search_error
750	02b1841309a20f95a5bf07d7bb929fc3	\N	db.save_findings	2026-11-24 19:21:50.970342+00	1	OK	\N
751	5c5de0663e53d52372829a2ce3faf85e	47515fa6-6de3-43b9-955c-fe511f18acb7	db.read_document	2026-11-24 19:21:50.978439+00	0	OK	\N
752	5c5de0663e53d52372829a2ce3faf85e	47515fa6-6de3-43b9-955c-fe511f18acb7	ai.inference	2026-11-24 19:21:50.978607+00	0	OK	\N
753	5c5de0663e53d52372829a2ce3faf85e	47515fa6-6de3-43b9-955c-fe511f18acb7	output.validation	2026-11-24 19:21:50.978842+00	0	OK	\N
754	5c5de0663e53d52372829a2ce3faf85e	47515fa6-6de3-43b9-955c-fe511f18acb7	db.save_extraction	2026-11-24 19:21:50.979106+00	0	OK	\N
1203	1e036b25ebaef3070309f48d8aa3edac	\N	graph.build	2026-11-24 19:21:58.083987+00	5	OK	\N
755	5c5de0663e53d52372829a2ce3faf85e	06d42afe-643b-470c-be95-176eb2c0829d	db.read_document	2026-11-24 19:21:50.984989+00	0	OK	\N
756	5c5de0663e53d52372829a2ce3faf85e	06d42afe-643b-470c-be95-176eb2c0829d	ai.inference	2026-11-24 19:21:50.985157+00	0	OK	\N
757	5c5de0663e53d52372829a2ce3faf85e	06d42afe-643b-470c-be95-176eb2c0829d	output.validation	2026-11-24 19:21:50.985353+00	0	OK	\N
758	5c5de0663e53d52372829a2ce3faf85e	06d42afe-643b-470c-be95-176eb2c0829d	db.save_extraction	2026-11-24 19:21:50.985564+00	0	OK	\N
759	5c5de0663e53d52372829a2ce3faf85e	c6f2ab12-9732-4bb0-a4db-57b28c74027f	db.read_document	2026-11-24 19:21:50.990976+00	0	OK	\N
760	5c5de0663e53d52372829a2ce3faf85e	c6f2ab12-9732-4bb0-a4db-57b28c74027f	ai.inference	2026-11-24 19:21:50.991149+00	0	OK	\N
761	5c5de0663e53d52372829a2ce3faf85e	c6f2ab12-9732-4bb0-a4db-57b28c74027f	output.validation	2026-11-24 19:21:50.991344+00	0	OK	\N
762	5c5de0663e53d52372829a2ce3faf85e	c6f2ab12-9732-4bb0-a4db-57b28c74027f	db.save_extraction	2026-11-24 19:21:50.991556+00	0	OK	\N
763	5c5de0663e53d52372829a2ce3faf85e	\N	graph.build	2026-11-24 19:21:50.996156+00	16	OK	\N
764	5c5de0663e53d52372829a2ce3faf85e	\N	rules.evaluate	2026-11-24 19:21:51.012712+00	10	OK	\N
765	5c5de0663e53d52372829a2ce3faf85e	\N	db.save_findings	2026-11-24 19:21:51.022912+00	0	OK	\N
766	8cf064fca254e930680776a4e34a5a56	8857e42a-778f-4904-b98c-a2fe8de64bad	db.read_document	2026-11-24 19:21:51.03036+00	0	OK	\N
767	8cf064fca254e930680776a4e34a5a56	8857e42a-778f-4904-b98c-a2fe8de64bad	ai.inference	2026-11-24 19:21:51.030564+00	0	OK	\N
768	8cf064fca254e930680776a4e34a5a56	8857e42a-778f-4904-b98c-a2fe8de64bad	output.validation	2026-11-24 19:21:51.030875+00	0	OK	\N
769	8cf064fca254e930680776a4e34a5a56	8857e42a-778f-4904-b98c-a2fe8de64bad	db.save_extraction	2026-11-24 19:21:51.031192+00	0	OK	\N
770	8cf064fca254e930680776a4e34a5a56	37c2ed49-f52d-4fbc-9f56-f50783496185	db.read_document	2026-11-24 19:21:51.036953+00	0	OK	\N
771	8cf064fca254e930680776a4e34a5a56	37c2ed49-f52d-4fbc-9f56-f50783496185	ai.inference	2026-11-24 19:21:51.037126+00	0	OK	\N
772	8cf064fca254e930680776a4e34a5a56	37c2ed49-f52d-4fbc-9f56-f50783496185	output.validation	2026-11-24 19:21:51.037351+00	0	OK	\N
773	8cf064fca254e930680776a4e34a5a56	37c2ed49-f52d-4fbc-9f56-f50783496185	db.save_extraction	2026-11-24 19:21:51.037583+00	0	OK	\N
774	8cf064fca254e930680776a4e34a5a56	\N	graph.build	2026-11-24 19:21:51.042521+00	12	OK	\N
775	8cf064fca254e930680776a4e34a5a56	\N	rules.evaluate	2026-11-24 19:21:51.055759+00	8	OK	\N
776	8cf064fca254e930680776a4e34a5a56	\N	db.save_findings	2026-11-24 19:21:51.064109+00	0	OK	\N
777	9c5eb688003709fc0728842c363e92d8	060b231b-e279-42b4-b537-a7f016ace80d	db.read_document	2026-11-24 19:21:51.072026+00	0	OK	\N
778	9c5eb688003709fc0728842c363e92d8	060b231b-e279-42b4-b537-a7f016ace80d	ai.inference	2026-11-24 19:21:51.072248+00	0	OK	\N
779	9c5eb688003709fc0728842c363e92d8	060b231b-e279-42b4-b537-a7f016ace80d	output.validation	2026-11-24 19:21:51.072497+00	0	OK	\N
780	9c5eb688003709fc0728842c363e92d8	060b231b-e279-42b4-b537-a7f016ace80d	db.save_extraction	2026-11-24 19:21:51.072773+00	0	OK	\N
781	9c5eb688003709fc0728842c363e92d8	fbc561c9-b52c-423c-86d9-9db0d0771389	db.read_document	2026-11-24 19:21:51.078583+00	0	OK	\N
782	9c5eb688003709fc0728842c363e92d8	fbc561c9-b52c-423c-86d9-9db0d0771389	ai.inference	2026-11-24 19:21:51.078778+00	0	OK	\N
783	9c5eb688003709fc0728842c363e92d8	fbc561c9-b52c-423c-86d9-9db0d0771389	output.validation	2026-11-24 19:21:51.079+00	0	OK	\N
784	9c5eb688003709fc0728842c363e92d8	fbc561c9-b52c-423c-86d9-9db0d0771389	db.save_extraction	2026-11-24 19:21:51.07924+00	0	OK	\N
785	9c5eb688003709fc0728842c363e92d8	\N	graph.build	2026-11-24 19:21:51.084309+00	12	OK	\N
786	9c5eb688003709fc0728842c363e92d8	\N	rules.evaluate	2026-11-24 19:21:51.097131+00	9	OK	\N
787	9c5eb688003709fc0728842c363e92d8	\N	db.save_findings	2026-11-24 19:21:51.106598+00	0	OK	\N
788	287db4c5764bf191e683a75924a6ffaf	31e67df1-1c29-4c69-9d79-e6f0aa52860c	db.read_document	2026-11-24 19:21:51.114417+00	0	OK	\N
789	287db4c5764bf191e683a75924a6ffaf	31e67df1-1c29-4c69-9d79-e6f0aa52860c	ai.inference	2026-11-24 19:21:51.11466+00	0	OK	\N
790	287db4c5764bf191e683a75924a6ffaf	31e67df1-1c29-4c69-9d79-e6f0aa52860c	output.validation	2026-11-24 19:21:51.114942+00	0	OK	\N
791	287db4c5764bf191e683a75924a6ffaf	31e67df1-1c29-4c69-9d79-e6f0aa52860c	db.save_extraction	2026-11-24 19:21:51.115213+00	0	OK	\N
792	287db4c5764bf191e683a75924a6ffaf	55641ae1-e7e1-445e-8f47-72c5a6aadf5a	db.read_document	2026-11-24 19:21:51.121016+00	0	OK	\N
793	287db4c5764bf191e683a75924a6ffaf	55641ae1-e7e1-445e-8f47-72c5a6aadf5a	ai.inference	2026-11-24 19:21:51.121197+00	0	OK	\N
794	287db4c5764bf191e683a75924a6ffaf	55641ae1-e7e1-445e-8f47-72c5a6aadf5a	output.validation	2026-11-24 19:21:51.12142+00	0	OK	\N
795	287db4c5764bf191e683a75924a6ffaf	55641ae1-e7e1-445e-8f47-72c5a6aadf5a	db.save_extraction	2026-11-24 19:21:51.121662+00	0	OK	\N
796	287db4c5764bf191e683a75924a6ffaf	e5d0849d-44e4-4404-9c3b-87bc120c4dac	db.read_document	2026-11-24 19:21:51.13054+00	0	OK	\N
797	287db4c5764bf191e683a75924a6ffaf	e5d0849d-44e4-4404-9c3b-87bc120c4dac	ai.inference	2026-11-24 19:21:51.130775+00	0	OK	\N
798	287db4c5764bf191e683a75924a6ffaf	e5d0849d-44e4-4404-9c3b-87bc120c4dac	output.validation	2026-11-24 19:21:51.131005+00	0	OK	\N
799	287db4c5764bf191e683a75924a6ffaf	e5d0849d-44e4-4404-9c3b-87bc120c4dac	db.save_extraction	2026-11-24 19:21:51.131233+00	0	OK	\N
800	287db4c5764bf191e683a75924a6ffaf	\N	graph.build	2026-11-24 19:21:51.136527+00	17	OK	\N
801	287db4c5764bf191e683a75924a6ffaf	\N	rules.evaluate	2026-11-24 19:21:51.153771+00	8	OK	\N
802	287db4c5764bf191e683a75924a6ffaf	\N	db.save_findings	2026-11-24 19:21:51.162582+00	0	OK	\N
803	9fe1c6013e7b21122f2901221d2e4329	ac9d0e21-9c00-4868-9f98-af2f8c9c2b42	db.read_document	2026-11-24 19:21:51.169904+00	0	OK	\N
804	9fe1c6013e7b21122f2901221d2e4329	ac9d0e21-9c00-4868-9f98-af2f8c9c2b42	ai.inference	2026-11-24 19:21:51.17011+00	0	OK	\N
805	9fe1c6013e7b21122f2901221d2e4329	ac9d0e21-9c00-4868-9f98-af2f8c9c2b42	output.validation	2026-11-24 19:21:51.170366+00	0	OK	\N
806	9fe1c6013e7b21122f2901221d2e4329	ac9d0e21-9c00-4868-9f98-af2f8c9c2b42	db.save_extraction	2026-11-24 19:21:51.170619+00	0	OK	\N
807	9fe1c6013e7b21122f2901221d2e4329	66f72489-5f72-4211-8785-175fcfeaee20	db.read_document	2026-11-24 19:21:51.176177+00	0	OK	\N
808	9fe1c6013e7b21122f2901221d2e4329	66f72489-5f72-4211-8785-175fcfeaee20	ai.inference	2026-11-24 19:21:51.176347+00	0	OK	\N
809	9fe1c6013e7b21122f2901221d2e4329	66f72489-5f72-4211-8785-175fcfeaee20	output.validation	2026-11-24 19:21:51.17657+00	0	OK	\N
810	9fe1c6013e7b21122f2901221d2e4329	66f72489-5f72-4211-8785-175fcfeaee20	db.save_extraction	2026-11-24 19:21:51.176827+00	0	OK	\N
811	9fe1c6013e7b21122f2901221d2e4329	e82ccdb4-713d-43b9-8207-24f9fe5e199e	db.read_document	2026-11-24 19:21:51.182261+00	0	OK	\N
812	9fe1c6013e7b21122f2901221d2e4329	e82ccdb4-713d-43b9-8207-24f9fe5e199e	ai.inference	2026-11-24 19:21:51.182433+00	0	OK	\N
813	9fe1c6013e7b21122f2901221d2e4329	e82ccdb4-713d-43b9-8207-24f9fe5e199e	output.validation	2026-11-24 19:21:51.182659+00	0	OK	\N
814	9fe1c6013e7b21122f2901221d2e4329	e82ccdb4-713d-43b9-8207-24f9fe5e199e	db.save_extraction	2026-11-24 19:21:51.1829+00	0	OK	\N
815	9fe1c6013e7b21122f2901221d2e4329	\N	graph.build	2026-11-24 19:21:51.188029+00	16	OK	\N
816	9fe1c6013e7b21122f2901221d2e4329	\N	rules.evaluate	2026-11-24 19:21:51.205152+00	8	OK	\N
817	9fe1c6013e7b21122f2901221d2e4329	\N	db.save_findings	2026-11-24 19:21:51.214006+00	0	OK	\N
818	ef90beb648b5c6393777127d523646bf	bdf578fc-2827-4747-9971-1e90f95ccac3	db.read_document	2026-11-24 19:21:51.221103+00	0	OK	\N
819	ef90beb648b5c6393777127d523646bf	bdf578fc-2827-4747-9971-1e90f95ccac3	ai.inference	2026-11-24 19:21:51.221318+00	0	OK	\N
820	ef90beb648b5c6393777127d523646bf	bdf578fc-2827-4747-9971-1e90f95ccac3	output.validation	2026-11-24 19:21:51.221569+00	0	OK	\N
821	ef90beb648b5c6393777127d523646bf	bdf578fc-2827-4747-9971-1e90f95ccac3	db.save_extraction	2026-11-24 19:21:51.22184+00	0	OK	\N
822	ef90beb648b5c6393777127d523646bf	3578ac8b-4eaa-4b3a-afc9-d84c234f204c	db.read_document	2026-11-24 19:21:51.22808+00	0	OK	\N
823	ef90beb648b5c6393777127d523646bf	3578ac8b-4eaa-4b3a-afc9-d84c234f204c	ai.inference	2026-11-24 19:21:51.228258+00	0	OK	\N
824	ef90beb648b5c6393777127d523646bf	3578ac8b-4eaa-4b3a-afc9-d84c234f204c	output.validation	2026-11-24 19:21:51.228477+00	0	OK	\N
825	ef90beb648b5c6393777127d523646bf	3578ac8b-4eaa-4b3a-afc9-d84c234f204c	db.save_extraction	2026-11-24 19:21:51.228717+00	0	OK	\N
826	ef90beb648b5c6393777127d523646bf	1dfb7b7b-5827-4a6e-8184-c8013258afa1	db.read_document	2026-11-24 19:21:51.234411+00	0	OK	\N
827	ef90beb648b5c6393777127d523646bf	1dfb7b7b-5827-4a6e-8184-c8013258afa1	ai.inference	2026-11-24 19:21:51.23459+00	0	OK	\N
828	ef90beb648b5c6393777127d523646bf	1dfb7b7b-5827-4a6e-8184-c8013258afa1	output.validation	2026-11-24 19:21:51.234831+00	0	OK	\N
829	ef90beb648b5c6393777127d523646bf	1dfb7b7b-5827-4a6e-8184-c8013258afa1	db.save_extraction	2026-11-24 19:21:51.235068+00	0	OK	\N
830	ef90beb648b5c6393777127d523646bf	\N	graph.build	2026-11-24 19:21:51.24019+00	17	OK	\N
831	ef90beb648b5c6393777127d523646bf	\N	rules.evaluate	2026-11-24 19:21:51.257624+00	8	OK	\N
832	ef90beb648b5c6393777127d523646bf	\N	db.save_findings	2026-11-24 19:21:51.266459+00	0	OK	\N
833	478367bbdf15c06aea915fa27fe19e3c	8a2522ca-08e0-490e-a1cd-694b617aad55	db.read_document	2026-11-24 19:21:51.273866+00	0	OK	\N
834	478367bbdf15c06aea915fa27fe19e3c	8a2522ca-08e0-490e-a1cd-694b617aad55	ai.inference	2026-11-24 19:21:51.274079+00	0	OK	\N
835	478367bbdf15c06aea915fa27fe19e3c	8a2522ca-08e0-490e-a1cd-694b617aad55	output.validation	2026-11-24 19:21:51.27431+00	0	OK	\N
836	478367bbdf15c06aea915fa27fe19e3c	8a2522ca-08e0-490e-a1cd-694b617aad55	db.save_extraction	2026-11-24 19:21:51.274552+00	0	OK	\N
837	478367bbdf15c06aea915fa27fe19e3c	3ecc0222-883c-410a-8f52-d832ca3de26e	db.read_document	2026-11-24 19:21:51.280311+00	0	OK	\N
838	478367bbdf15c06aea915fa27fe19e3c	3ecc0222-883c-410a-8f52-d832ca3de26e	ai.inference	2026-11-24 19:21:51.28048+00	0	OK	\N
839	478367bbdf15c06aea915fa27fe19e3c	3ecc0222-883c-410a-8f52-d832ca3de26e	output.validation	2026-11-24 19:21:51.280695+00	0	OK	\N
840	478367bbdf15c06aea915fa27fe19e3c	3ecc0222-883c-410a-8f52-d832ca3de26e	db.save_extraction	2026-11-24 19:21:51.280945+00	0	OK	\N
841	478367bbdf15c06aea915fa27fe19e3c	\N	graph.build	2026-11-24 19:21:51.285902+00	12	OK	\N
842	478367bbdf15c06aea915fa27fe19e3c	\N	rules.evaluate	2026-11-24 19:21:51.298128+00	8	OK	\N
843	478367bbdf15c06aea915fa27fe19e3c	\N	db.save_findings	2026-11-24 19:21:51.306532+00	0	OK	\N
844	04302f74035e7b33c8c8753486682c04	934eeff1-30a6-4804-91f2-79830a4523cf	db.read_document	2026-11-24 19:21:51.313367+00	0	OK	\N
845	04302f74035e7b33c8c8753486682c04	934eeff1-30a6-4804-91f2-79830a4523cf	ai.inference	2026-11-24 19:21:51.313539+00	0	OK	\N
846	04302f74035e7b33c8c8753486682c04	934eeff1-30a6-4804-91f2-79830a4523cf	output.validation	2026-11-24 19:21:51.313789+00	0	OK	\N
847	04302f74035e7b33c8c8753486682c04	934eeff1-30a6-4804-91f2-79830a4523cf	db.save_extraction	2026-11-24 19:21:51.314028+00	0	OK	\N
848	04302f74035e7b33c8c8753486682c04	667a2cc7-9fbd-49a1-9b6a-cfe12b6926f8	db.read_document	2026-11-24 19:21:51.319503+00	0	OK	\N
849	04302f74035e7b33c8c8753486682c04	667a2cc7-9fbd-49a1-9b6a-cfe12b6926f8	ai.inference	2026-11-24 19:21:51.319705+00	0	OK	\N
850	04302f74035e7b33c8c8753486682c04	667a2cc7-9fbd-49a1-9b6a-cfe12b6926f8	output.validation	2026-11-24 19:21:51.32003+00	0	OK	\N
851	04302f74035e7b33c8c8753486682c04	667a2cc7-9fbd-49a1-9b6a-cfe12b6926f8	db.save_extraction	2026-11-24 19:21:51.320326+00	0	OK	\N
852	04302f74035e7b33c8c8753486682c04	0546c04a-4660-43ca-85eb-70a486c46f77	db.read_document	2026-11-24 19:21:51.325804+00	0	OK	\N
853	04302f74035e7b33c8c8753486682c04	0546c04a-4660-43ca-85eb-70a486c46f77	ai.inference	2026-11-24 19:21:51.32597+00	0	OK	\N
854	04302f74035e7b33c8c8753486682c04	0546c04a-4660-43ca-85eb-70a486c46f77	output.validation	2026-11-24 19:21:51.326178+00	0	OK	\N
855	04302f74035e7b33c8c8753486682c04	0546c04a-4660-43ca-85eb-70a486c46f77	db.save_extraction	2026-11-24 19:21:51.3264+00	0	OK	\N
856	04302f74035e7b33c8c8753486682c04	\N	graph.build	2026-11-24 19:21:51.331842+00	16	OK	\N
857	04302f74035e7b33c8c8753486682c04	\N	rules.evaluate	2026-11-24 19:21:51.348031+00	9	OK	\N
858	04302f74035e7b33c8c8753486682c04	\N	db.save_findings	2026-11-24 19:21:51.357281+00	0	OK	\N
859	33e8e2f017c4b48c64fc5a0ff356b7b3	fd2f6243-fc97-49e4-94cb-86355c497b6b	db.read_document	2026-11-24 19:21:51.365016+00	0	OK	\N
860	33e8e2f017c4b48c64fc5a0ff356b7b3	fd2f6243-fc97-49e4-94cb-86355c497b6b	ai.inference	2026-11-24 19:21:51.365203+00	0	OK	\N
861	33e8e2f017c4b48c64fc5a0ff356b7b3	fd2f6243-fc97-49e4-94cb-86355c497b6b	output.validation	2026-11-24 19:21:51.365436+00	0	OK	\N
862	33e8e2f017c4b48c64fc5a0ff356b7b3	fd2f6243-fc97-49e4-94cb-86355c497b6b	db.save_extraction	2026-11-24 19:21:51.3657+00	0	OK	\N
863	33e8e2f017c4b48c64fc5a0ff356b7b3	5add9af1-ae17-4c9f-a6e6-0b267bd2b849	db.read_document	2026-11-24 19:21:51.371384+00	0	OK	\N
864	33e8e2f017c4b48c64fc5a0ff356b7b3	5add9af1-ae17-4c9f-a6e6-0b267bd2b849	ai.inference	2026-11-24 19:21:51.371561+00	0	OK	\N
865	33e8e2f017c4b48c64fc5a0ff356b7b3	5add9af1-ae17-4c9f-a6e6-0b267bd2b849	output.validation	2026-11-24 19:21:51.371795+00	0	OK	\N
866	33e8e2f017c4b48c64fc5a0ff356b7b3	5add9af1-ae17-4c9f-a6e6-0b267bd2b849	db.save_extraction	2026-11-24 19:21:51.372032+00	0	OK	\N
867	33e8e2f017c4b48c64fc5a0ff356b7b3	\N	graph.build	2026-11-24 19:21:51.376939+00	12	OK	\N
868	33e8e2f017c4b48c64fc5a0ff356b7b3	\N	rules.evaluate	2026-11-24 19:21:51.38958+00	8	OK	\N
869	33e8e2f017c4b48c64fc5a0ff356b7b3	\N	db.save_findings	2026-11-24 19:21:51.397751+00	0	OK	\N
870	c7678617890ff794cce935bdb11f1645	6bb0d518-366b-4760-8c1f-236aba8d0e87	db.read_document	2026-11-24 19:21:51.404563+00	0	OK	\N
871	c7678617890ff794cce935bdb11f1645	6bb0d518-366b-4760-8c1f-236aba8d0e87	ai.inference	2026-11-24 19:21:51.404752+00	0	OK	\N
872	c7678617890ff794cce935bdb11f1645	6bb0d518-366b-4760-8c1f-236aba8d0e87	output.validation	2026-11-24 19:21:51.404988+00	0	OK	\N
873	c7678617890ff794cce935bdb11f1645	6bb0d518-366b-4760-8c1f-236aba8d0e87	db.save_extraction	2026-11-24 19:21:51.405219+00	0	OK	\N
874	c7678617890ff794cce935bdb11f1645	930b43ad-d3e6-42c1-9261-f59addea1af8	db.read_document	2026-11-24 19:21:51.411545+00	0	OK	\N
875	c7678617890ff794cce935bdb11f1645	930b43ad-d3e6-42c1-9261-f59addea1af8	ai.inference	2026-11-24 19:21:51.411712+00	0	OK	\N
876	c7678617890ff794cce935bdb11f1645	930b43ad-d3e6-42c1-9261-f59addea1af8	output.validation	2026-11-24 19:21:51.411952+00	0	OK	\N
877	c7678617890ff794cce935bdb11f1645	930b43ad-d3e6-42c1-9261-f59addea1af8	db.save_extraction	2026-11-24 19:21:51.412181+00	0	OK	\N
878	c7678617890ff794cce935bdb11f1645	676a7c7b-656b-48d7-b551-0d278e266870	db.read_document	2026-11-24 19:21:51.4188+00	0	OK	\N
879	c7678617890ff794cce935bdb11f1645	676a7c7b-656b-48d7-b551-0d278e266870	ai.inference	2026-11-24 19:21:51.418976+00	0	OK	\N
880	c7678617890ff794cce935bdb11f1645	676a7c7b-656b-48d7-b551-0d278e266870	output.validation	2026-11-24 19:21:51.4192+00	0	OK	\N
881	c7678617890ff794cce935bdb11f1645	676a7c7b-656b-48d7-b551-0d278e266870	db.save_extraction	2026-11-24 19:21:51.419407+00	0	OK	\N
882	c7678617890ff794cce935bdb11f1645	\N	graph.build	2026-11-24 19:21:51.424263+00	15	OK	\N
883	c7678617890ff794cce935bdb11f1645	\N	rules.evaluate	2026-11-24 19:21:51.440254+00	8	OK	\N
884	c7678617890ff794cce935bdb11f1645	\N	db.save_findings	2026-11-24 19:21:51.449226+00	0	OK	\N
885	18b4ebae8022d90f89c8505f600620a8	b57aadcb-fd23-448b-9e24-937cb9afe7a6	db.read_document	2026-11-24 19:21:51.457153+00	0	OK	\N
886	18b4ebae8022d90f89c8505f600620a8	b57aadcb-fd23-448b-9e24-937cb9afe7a6	ai.inference	2026-11-24 19:21:51.457322+00	0	OK	\N
887	18b4ebae8022d90f89c8505f600620a8	b57aadcb-fd23-448b-9e24-937cb9afe7a6	output.validation	2026-11-24 19:21:51.457535+00	0	OK	\N
888	18b4ebae8022d90f89c8505f600620a8	b57aadcb-fd23-448b-9e24-937cb9afe7a6	db.save_extraction	2026-11-24 19:21:51.457769+00	0	OK	\N
889	18b4ebae8022d90f89c8505f600620a8	2dbc95e6-8f2c-401e-8d01-5337c3b0bd92	db.read_document	2026-11-24 19:21:51.463269+00	0	OK	\N
890	18b4ebae8022d90f89c8505f600620a8	2dbc95e6-8f2c-401e-8d01-5337c3b0bd92	ai.inference	2026-11-24 19:21:51.463435+00	0	OK	\N
891	18b4ebae8022d90f89c8505f600620a8	2dbc95e6-8f2c-401e-8d01-5337c3b0bd92	output.validation	2026-11-24 19:21:51.463649+00	0	OK	\N
892	18b4ebae8022d90f89c8505f600620a8	2dbc95e6-8f2c-401e-8d01-5337c3b0bd92	db.save_extraction	2026-11-24 19:21:51.463887+00	0	OK	\N
893	18b4ebae8022d90f89c8505f600620a8	efb897a1-e986-464d-8f7e-89fecd7d6008	db.read_document	2026-11-24 19:21:51.469219+00	0	OK	\N
894	18b4ebae8022d90f89c8505f600620a8	efb897a1-e986-464d-8f7e-89fecd7d6008	ai.inference	2026-11-24 19:21:51.469384+00	0	OK	\N
895	18b4ebae8022d90f89c8505f600620a8	efb897a1-e986-464d-8f7e-89fecd7d6008	output.validation	2026-11-24 19:21:51.469582+00	0	OK	\N
896	18b4ebae8022d90f89c8505f600620a8	efb897a1-e986-464d-8f7e-89fecd7d6008	db.save_extraction	2026-11-24 19:21:51.469823+00	0	OK	\N
897	18b4ebae8022d90f89c8505f600620a8	\N	graph.build	2026-11-24 19:21:51.474762+00	16	OK	\N
898	18b4ebae8022d90f89c8505f600620a8	\N	rules.evaluate	2026-11-24 19:21:51.491182+00	9	OK	\N
899	18b4ebae8022d90f89c8505f600620a8	\N	db.save_findings	2026-11-24 19:21:51.50033+00	0	OK	\N
900	18af1bcea25da1be252adc164cf7c91f	d37449ed-24f4-4316-a664-729c1734e39d	db.read_document	2026-11-24 19:21:51.506473+00	0	OK	\N
901	18af1bcea25da1be252adc164cf7c91f	d37449ed-24f4-4316-a664-729c1734e39d	ai.inference	2026-11-24 19:21:51.506666+00	0	OK	\N
902	18af1bcea25da1be252adc164cf7c91f	d37449ed-24f4-4316-a664-729c1734e39d	output.validation	2026-11-24 19:21:51.506895+00	0	OK	\N
903	18af1bcea25da1be252adc164cf7c91f	d37449ed-24f4-4316-a664-729c1734e39d	db.save_extraction	2026-11-24 19:21:51.507139+00	0	OK	\N
904	18af1bcea25da1be252adc164cf7c91f	41168e97-2764-4065-89e9-7a93331efe47	db.read_document	2026-11-24 19:21:51.512807+00	0	OK	\N
905	18af1bcea25da1be252adc164cf7c91f	41168e97-2764-4065-89e9-7a93331efe47	ai.inference	2026-11-24 19:21:51.512976+00	0	OK	\N
906	18af1bcea25da1be252adc164cf7c91f	41168e97-2764-4065-89e9-7a93331efe47	output.validation	2026-11-24 19:21:51.513182+00	0	OK	\N
907	18af1bcea25da1be252adc164cf7c91f	41168e97-2764-4065-89e9-7a93331efe47	db.save_extraction	2026-11-24 19:21:51.513418+00	0	OK	\N
908	18af1bcea25da1be252adc164cf7c91f	\N	graph.build	2026-11-24 19:21:51.518259+00	12	OK	\N
909	18af1bcea25da1be252adc164cf7c91f	\N	rules.evaluate	2026-11-24 19:21:51.530965+00	8	OK	\N
910	18af1bcea25da1be252adc164cf7c91f	\N	db.save_findings	2026-11-24 19:21:51.539233+00	0	OK	\N
911	c942fa0ed9aef9ccc1a33faa1a0b5d89	88aa20c2-a971-474f-826f-534f6b96adcf	db.read_document	2026-11-24 19:21:51.546275+00	0	OK	\N
912	c942fa0ed9aef9ccc1a33faa1a0b5d89	88aa20c2-a971-474f-826f-534f6b96adcf	ai.inference	2026-11-24 19:21:51.546449+00	0	OK	\N
913	c942fa0ed9aef9ccc1a33faa1a0b5d89	88aa20c2-a971-474f-826f-534f6b96adcf	output.validation	2026-11-24 19:21:51.546692+00	0	OK	\N
914	c942fa0ed9aef9ccc1a33faa1a0b5d89	88aa20c2-a971-474f-826f-534f6b96adcf	db.save_extraction	2026-11-24 19:21:51.546945+00	0	OK	\N
915	c942fa0ed9aef9ccc1a33faa1a0b5d89	81a93298-4399-4919-a24b-1efaf6444762	db.read_document	2026-11-24 19:21:51.552425+00	0	OK	\N
916	c942fa0ed9aef9ccc1a33faa1a0b5d89	81a93298-4399-4919-a24b-1efaf6444762	ai.inference	2026-11-24 19:21:51.552591+00	0	OK	\N
917	c942fa0ed9aef9ccc1a33faa1a0b5d89	81a93298-4399-4919-a24b-1efaf6444762	output.validation	2026-11-24 19:21:51.552823+00	0	OK	\N
918	c942fa0ed9aef9ccc1a33faa1a0b5d89	81a93298-4399-4919-a24b-1efaf6444762	db.save_extraction	2026-11-24 19:21:51.553064+00	0	OK	\N
919	c942fa0ed9aef9ccc1a33faa1a0b5d89	9469f1b4-1ad1-4577-8651-c62f75be1f99	db.read_document	2026-11-24 19:21:51.558404+00	0	OK	\N
920	c942fa0ed9aef9ccc1a33faa1a0b5d89	9469f1b4-1ad1-4577-8651-c62f75be1f99	ai.inference	2026-11-24 19:21:51.558569+00	0	OK	\N
921	c942fa0ed9aef9ccc1a33faa1a0b5d89	9469f1b4-1ad1-4577-8651-c62f75be1f99	output.validation	2026-11-24 19:21:51.558797+00	0	OK	\N
922	c942fa0ed9aef9ccc1a33faa1a0b5d89	9469f1b4-1ad1-4577-8651-c62f75be1f99	db.save_extraction	2026-11-24 19:21:51.559019+00	0	OK	\N
923	c942fa0ed9aef9ccc1a33faa1a0b5d89	\N	graph.build	2026-11-24 19:21:51.563808+00	15	OK	\N
924	c942fa0ed9aef9ccc1a33faa1a0b5d89	\N	rules.evaluate	2026-11-24 19:21:51.579567+00	9	OK	\N
925	c942fa0ed9aef9ccc1a33faa1a0b5d89	\N	rag.retrieve	2026-11-24 19:21:51.589539+00	313	ERROR	search_error
926	c942fa0ed9aef9ccc1a33faa1a0b5d89	\N	db.save_findings	2026-11-24 19:21:51.905041+00	1	OK	\N
927	0620521d867bb7b9e9b36216de34a605	a933be60-186f-4dba-8819-673da0988fee	db.read_document	2026-11-24 19:21:51.91393+00	0	OK	\N
928	0620521d867bb7b9e9b36216de34a605	a933be60-186f-4dba-8819-673da0988fee	ai.inference	2026-11-24 19:21:51.914111+00	0	OK	\N
929	0620521d867bb7b9e9b36216de34a605	a933be60-186f-4dba-8819-673da0988fee	output.validation	2026-11-24 19:21:51.914331+00	0	OK	\N
930	0620521d867bb7b9e9b36216de34a605	a933be60-186f-4dba-8819-673da0988fee	db.save_extraction	2026-11-24 19:21:51.914595+00	0	OK	\N
931	0620521d867bb7b9e9b36216de34a605	887dca11-b2b1-4ef0-98b4-c3e7ed0c1e42	db.read_document	2026-11-24 19:21:51.920431+00	0	OK	\N
932	0620521d867bb7b9e9b36216de34a605	887dca11-b2b1-4ef0-98b4-c3e7ed0c1e42	ai.inference	2026-11-24 19:21:51.920599+00	0	OK	\N
933	0620521d867bb7b9e9b36216de34a605	887dca11-b2b1-4ef0-98b4-c3e7ed0c1e42	output.validation	2026-11-24 19:21:51.920834+00	0	OK	\N
934	0620521d867bb7b9e9b36216de34a605	887dca11-b2b1-4ef0-98b4-c3e7ed0c1e42	db.save_extraction	2026-11-24 19:21:51.921059+00	0	OK	\N
935	0620521d867bb7b9e9b36216de34a605	dd42ca2e-a227-45e9-afd9-cf9af928fa52	db.read_document	2026-11-24 19:21:51.926452+00	0	OK	\N
936	0620521d867bb7b9e9b36216de34a605	dd42ca2e-a227-45e9-afd9-cf9af928fa52	ai.inference	2026-11-24 19:21:51.926624+00	0	OK	\N
937	0620521d867bb7b9e9b36216de34a605	dd42ca2e-a227-45e9-afd9-cf9af928fa52	output.validation	2026-11-24 19:21:51.926848+00	0	OK	\N
938	0620521d867bb7b9e9b36216de34a605	dd42ca2e-a227-45e9-afd9-cf9af928fa52	db.save_extraction	2026-11-24 19:21:51.927061+00	0	OK	\N
939	0620521d867bb7b9e9b36216de34a605	\N	graph.build	2026-11-24 19:21:51.931745+00	15	OK	\N
940	0620521d867bb7b9e9b36216de34a605	\N	rules.evaluate	2026-11-24 19:21:51.947372+00	11	OK	\N
941	0620521d867bb7b9e9b36216de34a605	\N	rag.retrieve	2026-11-24 19:21:51.958944+00	427	ERROR	search_error
942	0620521d867bb7b9e9b36216de34a605	\N	db.save_findings	2026-11-24 19:21:52.388047+00	1	OK	\N
943	f28d254548ba442703a902a3657229ce	399d48db-13c9-4165-8ee7-178d3af77f39	db.read_document	2026-11-24 19:21:52.396801+00	0	OK	\N
944	f28d254548ba442703a902a3657229ce	399d48db-13c9-4165-8ee7-178d3af77f39	ai.inference	2026-11-24 19:21:52.397018+00	0	OK	\N
945	f28d254548ba442703a902a3657229ce	399d48db-13c9-4165-8ee7-178d3af77f39	output.validation	2026-11-24 19:21:52.397245+00	0	OK	\N
946	f28d254548ba442703a902a3657229ce	399d48db-13c9-4165-8ee7-178d3af77f39	db.save_extraction	2026-11-24 19:21:52.397509+00	0	OK	\N
947	f28d254548ba442703a902a3657229ce	b88864f0-48f7-4b73-8285-d2b25b090a09	db.read_document	2026-11-24 19:21:52.403569+00	0	OK	\N
948	f28d254548ba442703a902a3657229ce	b88864f0-48f7-4b73-8285-d2b25b090a09	ai.inference	2026-11-24 19:21:52.403772+00	0	OK	\N
949	f28d254548ba442703a902a3657229ce	b88864f0-48f7-4b73-8285-d2b25b090a09	output.validation	2026-11-24 19:21:52.404016+00	0	OK	\N
950	f28d254548ba442703a902a3657229ce	b88864f0-48f7-4b73-8285-d2b25b090a09	db.save_extraction	2026-11-24 19:21:52.404256+00	0	OK	\N
951	f28d254548ba442703a902a3657229ce	de29ce63-611e-4414-adf9-7949ddb26b6b	db.read_document	2026-11-24 19:21:52.409968+00	0	OK	\N
952	f28d254548ba442703a902a3657229ce	de29ce63-611e-4414-adf9-7949ddb26b6b	ai.inference	2026-11-24 19:21:52.410158+00	0	OK	\N
953	f28d254548ba442703a902a3657229ce	de29ce63-611e-4414-adf9-7949ddb26b6b	output.validation	2026-11-24 19:21:52.410392+00	0	OK	\N
954	f28d254548ba442703a902a3657229ce	de29ce63-611e-4414-adf9-7949ddb26b6b	db.save_extraction	2026-11-24 19:21:52.410614+00	0	OK	\N
955	f28d254548ba442703a902a3657229ce	\N	graph.build	2026-11-24 19:21:52.415586+00	16	OK	\N
956	f28d254548ba442703a902a3657229ce	\N	rules.evaluate	2026-11-24 19:21:52.432421+00	12	OK	\N
957	f28d254548ba442703a902a3657229ce	\N	db.save_findings	2026-11-24 19:21:52.444923+00	0	OK	\N
958	53c9b294edb9d83dbae3071b16ceba79	fb308ea8-31d6-4339-8e28-98bb64fa1c6b	db.read_document	2026-11-24 19:21:52.452583+00	0	OK	\N
959	53c9b294edb9d83dbae3071b16ceba79	fb308ea8-31d6-4339-8e28-98bb64fa1c6b	ai.inference	2026-11-24 19:21:52.452808+00	0	OK	\N
960	53c9b294edb9d83dbae3071b16ceba79	fb308ea8-31d6-4339-8e28-98bb64fa1c6b	output.validation	2026-11-24 19:21:52.453059+00	0	OK	\N
961	53c9b294edb9d83dbae3071b16ceba79	fb308ea8-31d6-4339-8e28-98bb64fa1c6b	db.save_extraction	2026-11-24 19:21:52.45332+00	0	OK	\N
962	53c9b294edb9d83dbae3071b16ceba79	605c2ff1-2301-4991-868b-f776e985602f	db.read_document	2026-11-24 19:21:52.460567+00	0	OK	\N
963	53c9b294edb9d83dbae3071b16ceba79	605c2ff1-2301-4991-868b-f776e985602f	ai.inference	2026-11-24 19:21:52.460782+00	0	OK	\N
964	53c9b294edb9d83dbae3071b16ceba79	605c2ff1-2301-4991-868b-f776e985602f	output.validation	2026-11-24 19:21:52.46101+00	0	OK	\N
965	53c9b294edb9d83dbae3071b16ceba79	605c2ff1-2301-4991-868b-f776e985602f	db.save_extraction	2026-11-24 19:21:52.461266+00	0	OK	\N
966	53c9b294edb9d83dbae3071b16ceba79	dd110fab-540e-4da3-9068-29872b1b5551	db.read_document	2026-11-24 19:21:52.46706+00	0	OK	\N
967	53c9b294edb9d83dbae3071b16ceba79	dd110fab-540e-4da3-9068-29872b1b5551	ai.inference	2026-11-24 19:21:52.467235+00	0	OK	\N
968	53c9b294edb9d83dbae3071b16ceba79	dd110fab-540e-4da3-9068-29872b1b5551	output.validation	2026-11-24 19:21:52.467473+00	0	OK	\N
969	53c9b294edb9d83dbae3071b16ceba79	dd110fab-540e-4da3-9068-29872b1b5551	db.save_extraction	2026-11-24 19:21:52.467701+00	0	OK	\N
970	53c9b294edb9d83dbae3071b16ceba79	\N	graph.build	2026-11-24 19:21:52.472692+00	16	OK	\N
971	53c9b294edb9d83dbae3071b16ceba79	\N	rules.evaluate	2026-11-24 19:21:52.489785+00	10	OK	\N
972	53c9b294edb9d83dbae3071b16ceba79	\N	rag.retrieve	2026-11-24 19:21:52.500872+00	296	ERROR	search_error
973	53c9b294edb9d83dbae3071b16ceba79	\N	db.save_findings	2026-11-24 19:21:52.799485+00	1	OK	\N
974	17c486680f7faf82037a341c69ca6195	c80a996c-44df-46e2-8f7c-0d1c1d3d4c17	db.read_document	2026-11-24 19:21:52.808033+00	0	OK	\N
975	17c486680f7faf82037a341c69ca6195	c80a996c-44df-46e2-8f7c-0d1c1d3d4c17	ai.inference	2026-11-24 19:21:52.80821+00	0	OK	\N
976	17c486680f7faf82037a341c69ca6195	c80a996c-44df-46e2-8f7c-0d1c1d3d4c17	output.validation	2026-11-24 19:21:52.808429+00	0	OK	\N
977	17c486680f7faf82037a341c69ca6195	c80a996c-44df-46e2-8f7c-0d1c1d3d4c17	db.save_extraction	2026-11-24 19:21:52.808672+00	0	OK	\N
978	17c486680f7faf82037a341c69ca6195	62a4ac18-c3cd-425e-96ae-1f596f1980fb	db.read_document	2026-11-24 19:21:52.814152+00	0	OK	\N
979	17c486680f7faf82037a341c69ca6195	62a4ac18-c3cd-425e-96ae-1f596f1980fb	ai.inference	2026-11-24 19:21:52.81432+00	0	OK	\N
980	17c486680f7faf82037a341c69ca6195	62a4ac18-c3cd-425e-96ae-1f596f1980fb	output.validation	2026-11-24 19:21:52.814524+00	0	OK	\N
981	17c486680f7faf82037a341c69ca6195	62a4ac18-c3cd-425e-96ae-1f596f1980fb	db.save_extraction	2026-11-24 19:21:52.814759+00	0	OK	\N
982	17c486680f7faf82037a341c69ca6195	892a0fb6-c230-4897-9c8c-b61ef4e8115b	db.read_document	2026-11-24 19:21:52.820057+00	0	OK	\N
983	17c486680f7faf82037a341c69ca6195	892a0fb6-c230-4897-9c8c-b61ef4e8115b	ai.inference	2026-11-24 19:21:52.820255+00	0	OK	\N
984	17c486680f7faf82037a341c69ca6195	892a0fb6-c230-4897-9c8c-b61ef4e8115b	output.validation	2026-11-24 19:21:52.820454+00	0	OK	\N
985	17c486680f7faf82037a341c69ca6195	892a0fb6-c230-4897-9c8c-b61ef4e8115b	db.save_extraction	2026-11-24 19:21:52.820651+00	0	OK	\N
986	17c486680f7faf82037a341c69ca6195	\N	graph.build	2026-11-24 19:21:52.825337+00	15	OK	\N
987	17c486680f7faf82037a341c69ca6195	\N	rules.evaluate	2026-11-24 19:21:52.841368+00	11	OK	\N
988	17c486680f7faf82037a341c69ca6195	\N	rag.retrieve	2026-11-24 19:21:52.853014+00	455	ERROR	search_error
989	17c486680f7faf82037a341c69ca6195	\N	db.save_findings	2026-11-24 19:21:53.310412+00	1	OK	\N
990	7eac03138655779dde757e87dda0f03f	8e32239a-4f0a-4434-ad5e-47d0ec664d55	db.read_document	2026-11-24 19:21:53.319005+00	0	OK	\N
991	7eac03138655779dde757e87dda0f03f	8e32239a-4f0a-4434-ad5e-47d0ec664d55	ai.inference	2026-11-24 19:21:53.319178+00	0	OK	\N
992	7eac03138655779dde757e87dda0f03f	8e32239a-4f0a-4434-ad5e-47d0ec664d55	output.validation	2026-11-24 19:21:53.319413+00	0	OK	\N
993	7eac03138655779dde757e87dda0f03f	8e32239a-4f0a-4434-ad5e-47d0ec664d55	db.save_extraction	2026-11-24 19:21:53.319662+00	0	OK	\N
994	7eac03138655779dde757e87dda0f03f	9ed1ee86-0dad-4cd1-8120-361054ce476d	db.read_document	2026-11-24 19:21:53.325559+00	0	OK	\N
995	7eac03138655779dde757e87dda0f03f	9ed1ee86-0dad-4cd1-8120-361054ce476d	ai.inference	2026-11-24 19:21:53.325753+00	0	OK	\N
996	7eac03138655779dde757e87dda0f03f	9ed1ee86-0dad-4cd1-8120-361054ce476d	output.validation	2026-11-24 19:21:53.325989+00	0	OK	\N
997	7eac03138655779dde757e87dda0f03f	9ed1ee86-0dad-4cd1-8120-361054ce476d	db.save_extraction	2026-11-24 19:21:53.326217+00	0	OK	\N
998	7eac03138655779dde757e87dda0f03f	65923e2e-eb6d-4d9f-8237-63686be29dc8	db.read_document	2026-11-24 19:21:53.331768+00	0	OK	\N
999	7eac03138655779dde757e87dda0f03f	65923e2e-eb6d-4d9f-8237-63686be29dc8	ai.inference	2026-11-24 19:21:53.33194+00	0	OK	\N
1000	7eac03138655779dde757e87dda0f03f	65923e2e-eb6d-4d9f-8237-63686be29dc8	output.validation	2026-11-24 19:21:53.332152+00	0	OK	\N
1001	7eac03138655779dde757e87dda0f03f	65923e2e-eb6d-4d9f-8237-63686be29dc8	db.save_extraction	2026-11-24 19:21:53.332379+00	0	OK	\N
1002	7eac03138655779dde757e87dda0f03f	\N	graph.build	2026-11-24 19:21:53.337224+00	24	OK	\N
1003	7eac03138655779dde757e87dda0f03f	\N	rules.evaluate	2026-11-24 19:21:53.3626+00	19	OK	\N
1004	7eac03138655779dde757e87dda0f03f	\N	rag.retrieve	2026-11-24 19:21:53.381978+00	375	ERROR	search_error
1006	2334ccfed813f62a1d7f3a9d5aba78b4	d66f97f9-f534-4ecc-a0e3-1b25b133f728	db.read_document	2026-11-24 19:21:53.768014+00	0	OK	\N
1007	2334ccfed813f62a1d7f3a9d5aba78b4	d66f97f9-f534-4ecc-a0e3-1b25b133f728	ai.inference	2026-11-24 19:21:53.768183+00	0	OK	\N
1008	2334ccfed813f62a1d7f3a9d5aba78b4	d66f97f9-f534-4ecc-a0e3-1b25b133f728	output.validation	2026-11-24 19:21:53.76841+00	0	OK	\N
1009	2334ccfed813f62a1d7f3a9d5aba78b4	d66f97f9-f534-4ecc-a0e3-1b25b133f728	db.save_extraction	2026-11-24 19:21:53.768656+00	0	OK	\N
1010	2334ccfed813f62a1d7f3a9d5aba78b4	517d9be3-6c8a-46c1-9991-5680eb405803	db.read_document	2026-11-24 19:21:53.774244+00	0	OK	\N
1011	2334ccfed813f62a1d7f3a9d5aba78b4	517d9be3-6c8a-46c1-9991-5680eb405803	ai.inference	2026-11-24 19:21:53.774408+00	0	OK	\N
1012	2334ccfed813f62a1d7f3a9d5aba78b4	517d9be3-6c8a-46c1-9991-5680eb405803	output.validation	2026-11-24 19:21:53.774624+00	0	OK	\N
1013	2334ccfed813f62a1d7f3a9d5aba78b4	517d9be3-6c8a-46c1-9991-5680eb405803	db.save_extraction	2026-11-24 19:21:53.77487+00	0	OK	\N
1014	2334ccfed813f62a1d7f3a9d5aba78b4	27640a5a-4bba-4299-ade1-5539177d5acc	db.read_document	2026-11-24 19:21:53.780073+00	0	OK	\N
1015	2334ccfed813f62a1d7f3a9d5aba78b4	27640a5a-4bba-4299-ade1-5539177d5acc	ai.inference	2026-11-24 19:21:53.78024+00	0	OK	\N
1016	2334ccfed813f62a1d7f3a9d5aba78b4	27640a5a-4bba-4299-ade1-5539177d5acc	output.validation	2026-11-24 19:21:53.780441+00	0	OK	\N
1017	2334ccfed813f62a1d7f3a9d5aba78b4	27640a5a-4bba-4299-ade1-5539177d5acc	db.save_extraction	2026-11-24 19:21:53.780642+00	0	OK	\N
1018	2334ccfed813f62a1d7f3a9d5aba78b4	\N	graph.build	2026-11-24 19:21:53.796755+00	16	OK	\N
1019	2334ccfed813f62a1d7f3a9d5aba78b4	\N	rules.evaluate	2026-11-24 19:21:53.813107+00	12	OK	\N
1020	2334ccfed813f62a1d7f3a9d5aba78b4	\N	db.save_findings	2026-11-24 19:21:53.825382+00	0	OK	\N
1021	6fe095c138065d437c8ddd1bebd73419	bede2732-e235-4236-a92f-aeaebad9aa44	db.read_document	2026-11-24 19:21:53.832691+00	0	OK	\N
1022	6fe095c138065d437c8ddd1bebd73419	bede2732-e235-4236-a92f-aeaebad9aa44	ai.inference	2026-11-24 19:21:53.832901+00	0	OK	\N
1023	6fe095c138065d437c8ddd1bebd73419	bede2732-e235-4236-a92f-aeaebad9aa44	output.validation	2026-11-24 19:21:53.833133+00	0	OK	\N
1024	6fe095c138065d437c8ddd1bebd73419	bede2732-e235-4236-a92f-aeaebad9aa44	db.save_extraction	2026-11-24 19:21:53.833373+00	0	OK	\N
1025	6fe095c138065d437c8ddd1bebd73419	f961dc1b-f4bd-44dc-9292-62f0616469e1	db.read_document	2026-11-24 19:21:53.838988+00	0	OK	\N
1026	6fe095c138065d437c8ddd1bebd73419	f961dc1b-f4bd-44dc-9292-62f0616469e1	ai.inference	2026-11-24 19:21:53.839159+00	0	OK	\N
1027	6fe095c138065d437c8ddd1bebd73419	f961dc1b-f4bd-44dc-9292-62f0616469e1	output.validation	2026-11-24 19:21:53.839375+00	0	OK	\N
1028	6fe095c138065d437c8ddd1bebd73419	f961dc1b-f4bd-44dc-9292-62f0616469e1	db.save_extraction	2026-11-24 19:21:53.839618+00	0	OK	\N
1029	6fe095c138065d437c8ddd1bebd73419	3543cdcf-d129-4f00-8b0c-546635af73a5	db.read_document	2026-11-24 19:21:53.845308+00	0	OK	\N
1030	6fe095c138065d437c8ddd1bebd73419	3543cdcf-d129-4f00-8b0c-546635af73a5	ai.inference	2026-11-24 19:21:53.84548+00	0	OK	\N
1031	6fe095c138065d437c8ddd1bebd73419	3543cdcf-d129-4f00-8b0c-546635af73a5	output.validation	2026-11-24 19:21:53.845689+00	0	OK	\N
1032	6fe095c138065d437c8ddd1bebd73419	3543cdcf-d129-4f00-8b0c-546635af73a5	db.save_extraction	2026-11-24 19:21:53.845921+00	0	OK	\N
1033	6fe095c138065d437c8ddd1bebd73419	\N	graph.build	2026-11-24 19:21:53.850716+00	16	OK	\N
1034	6fe095c138065d437c8ddd1bebd73419	\N	rules.evaluate	2026-11-24 19:21:53.867545+00	9	OK	\N
1035	6fe095c138065d437c8ddd1bebd73419	\N	rag.retrieve	2026-11-24 19:21:53.877036+00	585	ERROR	search_error
1036	6fe095c138065d437c8ddd1bebd73419	\N	db.save_findings	2026-11-24 19:21:54.464379+00	1	OK	\N
1037	43d7a8684984b326c57c9a4c2ba558ea	9952971b-3d58-44f8-9abd-a33da485609b	db.read_document	2026-11-24 19:21:54.472961+00	0	OK	\N
1038	43d7a8684984b326c57c9a4c2ba558ea	9952971b-3d58-44f8-9abd-a33da485609b	ai.inference	2026-11-24 19:21:54.473133+00	0	OK	\N
1039	43d7a8684984b326c57c9a4c2ba558ea	9952971b-3d58-44f8-9abd-a33da485609b	output.validation	2026-11-24 19:21:54.473469+00	0	OK	\N
1040	43d7a8684984b326c57c9a4c2ba558ea	9952971b-3d58-44f8-9abd-a33da485609b	db.save_extraction	2026-11-24 19:21:54.473771+00	0	OK	\N
1041	43d7a8684984b326c57c9a4c2ba558ea	\N	graph.build	2026-11-24 19:21:54.479129+00	10	OK	\N
1042	43d7a8684984b326c57c9a4c2ba558ea	\N	rules.evaluate	2026-11-24 19:21:54.489478+00	4	OK	\N
1043	43d7a8684984b326c57c9a4c2ba558ea	\N	rag.retrieve	2026-11-24 19:21:54.493793+00	305	ERROR	search_error
1044	43d7a8684984b326c57c9a4c2ba558ea	\N	db.save_findings	2026-11-24 19:21:54.800667+00	1	OK	\N
1045	22434c3f06c4f9a94ac36acca02c173d	43267b80-46fe-464e-9258-103c42b40b50	db.read_document	2026-11-24 19:21:54.809161+00	0	OK	\N
1046	22434c3f06c4f9a94ac36acca02c173d	43267b80-46fe-464e-9258-103c42b40b50	ai.inference	2026-11-24 19:21:54.809359+00	0	OK	\N
1047	22434c3f06c4f9a94ac36acca02c173d	43267b80-46fe-464e-9258-103c42b40b50	output.validation	2026-11-24 19:21:54.809585+00	0	OK	\N
1048	22434c3f06c4f9a94ac36acca02c173d	43267b80-46fe-464e-9258-103c42b40b50	db.save_extraction	2026-11-24 19:21:54.809863+00	0	OK	\N
1049	22434c3f06c4f9a94ac36acca02c173d	1940b247-4007-4aa4-bc4d-c0deda5af1d3	db.read_document	2026-11-24 19:21:54.815639+00	0	OK	\N
1050	22434c3f06c4f9a94ac36acca02c173d	1940b247-4007-4aa4-bc4d-c0deda5af1d3	ai.inference	2026-11-24 19:21:54.815838+00	0	OK	\N
1051	22434c3f06c4f9a94ac36acca02c173d	1940b247-4007-4aa4-bc4d-c0deda5af1d3	output.validation	2026-11-24 19:21:54.816061+00	0	OK	\N
1052	22434c3f06c4f9a94ac36acca02c173d	1940b247-4007-4aa4-bc4d-c0deda5af1d3	db.save_extraction	2026-11-24 19:21:54.816304+00	0	OK	\N
1053	22434c3f06c4f9a94ac36acca02c173d	\N	graph.build	2026-11-24 19:21:54.821394+00	17	OK	\N
1054	22434c3f06c4f9a94ac36acca02c173d	\N	rules.evaluate	2026-11-24 19:21:54.838757+00	9	OK	\N
1055	22434c3f06c4f9a94ac36acca02c173d	\N	db.save_findings	2026-11-24 19:21:54.848143+00	0	OK	\N
1056	ac76bba0649351d9a5f1afe09a5aadea	c596b0c4-af1e-44a8-b0c7-1c648ac83578	db.read_document	2026-11-24 19:21:54.855805+00	0	OK	\N
1057	ac76bba0649351d9a5f1afe09a5aadea	c596b0c4-af1e-44a8-b0c7-1c648ac83578	ai.inference	2026-11-24 19:21:54.856021+00	0	OK	\N
1058	ac76bba0649351d9a5f1afe09a5aadea	c596b0c4-af1e-44a8-b0c7-1c648ac83578	output.validation	2026-11-24 19:21:54.856296+00	0	OK	\N
1059	ac76bba0649351d9a5f1afe09a5aadea	c596b0c4-af1e-44a8-b0c7-1c648ac83578	db.save_extraction	2026-11-24 19:21:54.856583+00	0	OK	\N
1060	ac76bba0649351d9a5f1afe09a5aadea	e9dc4eef-84fa-4433-903c-0a23baa90211	db.read_document	2026-11-24 19:21:54.86257+00	0	OK	\N
1061	ac76bba0649351d9a5f1afe09a5aadea	e9dc4eef-84fa-4433-903c-0a23baa90211	ai.inference	2026-11-24 19:21:54.862764+00	0	OK	\N
1062	ac76bba0649351d9a5f1afe09a5aadea	e9dc4eef-84fa-4433-903c-0a23baa90211	output.validation	2026-11-24 19:21:54.862986+00	0	OK	\N
1063	ac76bba0649351d9a5f1afe09a5aadea	e9dc4eef-84fa-4433-903c-0a23baa90211	db.save_extraction	2026-11-24 19:21:54.863218+00	0	OK	\N
1064	ac76bba0649351d9a5f1afe09a5aadea	\N	graph.build	2026-11-24 19:21:54.868401+00	12	OK	\N
1065	ac76bba0649351d9a5f1afe09a5aadea	\N	rules.evaluate	2026-11-24 19:21:54.881373+00	10	OK	\N
1066	ac76bba0649351d9a5f1afe09a5aadea	\N	db.save_findings	2026-11-24 19:21:54.891721+00	0	OK	\N
1067	f7842fc68b22404f7ffa6c63c9beee5d	699ea29c-af1d-448a-9552-7ba41dbc8098	db.read_document	2026-11-24 19:21:54.900388+00	0	OK	\N
1068	f7842fc68b22404f7ffa6c63c9beee5d	699ea29c-af1d-448a-9552-7ba41dbc8098	ai.inference	2026-11-24 19:21:54.900601+00	0	OK	\N
1069	f7842fc68b22404f7ffa6c63c9beee5d	699ea29c-af1d-448a-9552-7ba41dbc8098	output.validation	2026-11-24 19:21:54.900949+00	0	OK	\N
1070	f7842fc68b22404f7ffa6c63c9beee5d	699ea29c-af1d-448a-9552-7ba41dbc8098	db.save_extraction	2026-11-24 19:21:54.901271+00	0	OK	\N
1071	f7842fc68b22404f7ffa6c63c9beee5d	52d6927c-3cd5-4a00-a94c-93f00b0a41d8	db.read_document	2026-11-24 19:21:54.907446+00	0	OK	\N
1072	f7842fc68b22404f7ffa6c63c9beee5d	52d6927c-3cd5-4a00-a94c-93f00b0a41d8	ai.inference	2026-11-24 19:21:54.907636+00	0	OK	\N
1073	f7842fc68b22404f7ffa6c63c9beee5d	52d6927c-3cd5-4a00-a94c-93f00b0a41d8	output.validation	2026-11-24 19:21:54.907907+00	0	OK	\N
1074	f7842fc68b22404f7ffa6c63c9beee5d	52d6927c-3cd5-4a00-a94c-93f00b0a41d8	db.save_extraction	2026-11-24 19:21:54.908147+00	0	OK	\N
1075	f7842fc68b22404f7ffa6c63c9beee5d	\N	graph.build	2026-11-24 19:21:54.91384+00	16	OK	\N
1076	f7842fc68b22404f7ffa6c63c9beee5d	\N	rules.evaluate	2026-11-24 19:21:54.930161+00	9	OK	\N
1077	f7842fc68b22404f7ffa6c63c9beee5d	\N	rag.retrieve	2026-11-24 19:21:54.940324+00	338	ERROR	search_error
1078	f7842fc68b22404f7ffa6c63c9beee5d	\N	db.save_findings	2026-11-24 19:21:55.281136+00	1	OK	\N
1079	64ef79e88ca974b410dad0915bb767eb	c315cd08-6d6f-4fd6-b238-31fb211a564f	db.read_document	2026-11-24 19:21:55.290663+00	0	OK	\N
1080	64ef79e88ca974b410dad0915bb767eb	c315cd08-6d6f-4fd6-b238-31fb211a564f	ai.inference	2026-11-24 19:21:55.29088+00	0	OK	\N
1081	64ef79e88ca974b410dad0915bb767eb	c315cd08-6d6f-4fd6-b238-31fb211a564f	output.validation	2026-11-24 19:21:55.291106+00	0	OK	\N
1082	64ef79e88ca974b410dad0915bb767eb	c315cd08-6d6f-4fd6-b238-31fb211a564f	db.save_extraction	2026-11-24 19:21:55.291355+00	0	OK	\N
1083	64ef79e88ca974b410dad0915bb767eb	96b50d2c-8eb0-4906-936e-7dbb30574555	db.read_document	2026-11-24 19:21:55.297171+00	0	OK	\N
1084	64ef79e88ca974b410dad0915bb767eb	96b50d2c-8eb0-4906-936e-7dbb30574555	ai.inference	2026-11-24 19:21:55.297362+00	0	OK	\N
1085	64ef79e88ca974b410dad0915bb767eb	96b50d2c-8eb0-4906-936e-7dbb30574555	output.validation	2026-11-24 19:21:55.297704+00	0	OK	\N
1086	64ef79e88ca974b410dad0915bb767eb	96b50d2c-8eb0-4906-936e-7dbb30574555	db.save_extraction	2026-11-24 19:21:55.298027+00	0	OK	\N
1087	64ef79e88ca974b410dad0915bb767eb	d4ef5418-dda4-4d88-b907-85a6d4f35549	db.read_document	2026-11-24 19:21:55.304034+00	0	OK	\N
1088	64ef79e88ca974b410dad0915bb767eb	d4ef5418-dda4-4d88-b907-85a6d4f35549	ai.inference	2026-11-24 19:21:55.304201+00	0	OK	\N
1089	64ef79e88ca974b410dad0915bb767eb	d4ef5418-dda4-4d88-b907-85a6d4f35549	output.validation	2026-11-24 19:21:55.304403+00	0	OK	\N
1090	64ef79e88ca974b410dad0915bb767eb	d4ef5418-dda4-4d88-b907-85a6d4f35549	db.save_extraction	2026-11-24 19:21:55.304616+00	0	OK	\N
1091	64ef79e88ca974b410dad0915bb767eb	\N	graph.build	2026-11-24 19:21:55.309528+00	16	OK	\N
1092	64ef79e88ca974b410dad0915bb767eb	\N	rules.evaluate	2026-11-24 19:21:55.326014+00	11	OK	\N
1093	64ef79e88ca974b410dad0915bb767eb	\N	rag.retrieve	2026-11-24 19:21:55.338143+00	396	ERROR	search_error
1094	64ef79e88ca974b410dad0915bb767eb	\N	db.save_findings	2026-11-24 19:21:55.736245+00	1	OK	\N
1095	4fcce81f42cba40dfa5eef7e6caefc1f	dbfdf38f-5496-44c4-a966-57165b98c39e	db.read_document	2026-11-24 19:21:55.744948+00	0	OK	\N
1096	4fcce81f42cba40dfa5eef7e6caefc1f	dbfdf38f-5496-44c4-a966-57165b98c39e	ai.inference	2026-11-24 19:21:55.74511+00	0	OK	\N
1097	4fcce81f42cba40dfa5eef7e6caefc1f	dbfdf38f-5496-44c4-a966-57165b98c39e	output.validation	2026-11-24 19:21:55.745282+00	0	OK	\N
1098	4fcce81f42cba40dfa5eef7e6caefc1f	dbfdf38f-5496-44c4-a966-57165b98c39e	db.save_extraction	2026-11-24 19:21:55.74562+00	0	OK	\N
1099	4fcce81f42cba40dfa5eef7e6caefc1f	b276cfc8-33fc-4872-bca2-b3339601fa28	db.read_document	2026-11-24 19:21:55.751521+00	0	OK	\N
1100	4fcce81f42cba40dfa5eef7e6caefc1f	b276cfc8-33fc-4872-bca2-b3339601fa28	ai.inference	2026-11-24 19:21:55.751683+00	0	OK	\N
1101	4fcce81f42cba40dfa5eef7e6caefc1f	b276cfc8-33fc-4872-bca2-b3339601fa28	output.validation	2026-11-24 19:21:55.751912+00	0	OK	\N
1102	4fcce81f42cba40dfa5eef7e6caefc1f	b276cfc8-33fc-4872-bca2-b3339601fa28	db.save_extraction	2026-11-24 19:21:55.752124+00	0	OK	\N
1103	4fcce81f42cba40dfa5eef7e6caefc1f	52212d37-6290-4d37-8f72-82cc7011cc44	db.read_document	2026-11-24 19:21:55.757559+00	0	OK	\N
1104	4fcce81f42cba40dfa5eef7e6caefc1f	52212d37-6290-4d37-8f72-82cc7011cc44	ai.inference	2026-11-24 19:21:55.75772+00	0	OK	\N
1105	4fcce81f42cba40dfa5eef7e6caefc1f	52212d37-6290-4d37-8f72-82cc7011cc44	output.validation	2026-11-24 19:21:55.758015+00	0	OK	\N
1106	4fcce81f42cba40dfa5eef7e6caefc1f	52212d37-6290-4d37-8f72-82cc7011cc44	db.save_extraction	2026-11-24 19:21:55.758196+00	0	OK	\N
1107	4fcce81f42cba40dfa5eef7e6caefc1f	\N	graph.build	2026-11-24 19:21:55.769839+00	16	OK	\N
1108	4fcce81f42cba40dfa5eef7e6caefc1f	\N	rules.evaluate	2026-11-24 19:21:55.786084+00	12	OK	\N
1109	4fcce81f42cba40dfa5eef7e6caefc1f	\N	rag.retrieve	2026-11-24 19:21:55.798898+00	378	ERROR	search_error
1110	4fcce81f42cba40dfa5eef7e6caefc1f	\N	db.save_findings	2026-11-24 19:21:56.179309+00	1	OK	\N
1111	2402a87d74a621143c496cfb8148b3e5	e3250475-0840-4def-b526-28a68014df7a	db.read_document	2026-11-24 19:21:56.189357+00	0	OK	\N
1112	2402a87d74a621143c496cfb8148b3e5	e3250475-0840-4def-b526-28a68014df7a	ai.inference	2026-11-24 19:21:56.189537+00	0	OK	\N
1113	2402a87d74a621143c496cfb8148b3e5	e3250475-0840-4def-b526-28a68014df7a	output.validation	2026-11-24 19:21:56.189784+00	0	OK	\N
1114	2402a87d74a621143c496cfb8148b3e5	e3250475-0840-4def-b526-28a68014df7a	db.save_extraction	2026-11-24 19:21:56.190041+00	0	OK	\N
1115	2402a87d74a621143c496cfb8148b3e5	d80e8303-3763-427e-af8c-176c8bb2aa2c	db.read_document	2026-11-24 19:21:56.196475+00	0	OK	\N
1116	2402a87d74a621143c496cfb8148b3e5	d80e8303-3763-427e-af8c-176c8bb2aa2c	ai.inference	2026-11-24 19:21:56.196641+00	0	OK	\N
1117	2402a87d74a621143c496cfb8148b3e5	d80e8303-3763-427e-af8c-176c8bb2aa2c	output.validation	2026-11-24 19:21:56.196924+00	0	OK	\N
1118	2402a87d74a621143c496cfb8148b3e5	d80e8303-3763-427e-af8c-176c8bb2aa2c	db.save_extraction	2026-11-24 19:21:56.197199+00	0	OK	\N
1119	2402a87d74a621143c496cfb8148b3e5	e756c3f8-5233-4b77-9a83-c376fd7ae8a8	db.read_document	2026-11-24 19:21:56.205301+00	0	OK	\N
1120	2402a87d74a621143c496cfb8148b3e5	e756c3f8-5233-4b77-9a83-c376fd7ae8a8	ai.inference	2026-11-24 19:21:56.205469+00	0	OK	\N
1121	2402a87d74a621143c496cfb8148b3e5	e756c3f8-5233-4b77-9a83-c376fd7ae8a8	output.validation	2026-11-24 19:21:56.205677+00	0	OK	\N
1122	2402a87d74a621143c496cfb8148b3e5	e756c3f8-5233-4b77-9a83-c376fd7ae8a8	db.save_extraction	2026-11-24 19:21:56.205909+00	0	OK	\N
1123	2402a87d74a621143c496cfb8148b3e5	\N	graph.build	2026-11-24 19:21:56.211158+00	16	OK	\N
1124	2402a87d74a621143c496cfb8148b3e5	\N	rules.evaluate	2026-11-24 19:21:56.22754+00	11	OK	\N
1125	2402a87d74a621143c496cfb8148b3e5	\N	db.save_findings	2026-11-24 19:21:56.239631+00	0	OK	\N
1126	12d43edc8a8bbb8ee98496f38aa08aa2	9a46ebf5-0156-4ebf-9971-807c234fbe41	db.read_document	2026-11-24 19:21:56.246951+00	0	OK	\N
1127	12d43edc8a8bbb8ee98496f38aa08aa2	9a46ebf5-0156-4ebf-9971-807c234fbe41	ai.inference	2026-11-24 19:21:56.247137+00	0	OK	\N
1128	12d43edc8a8bbb8ee98496f38aa08aa2	9a46ebf5-0156-4ebf-9971-807c234fbe41	output.validation	2026-11-24 19:21:56.247358+00	0	OK	\N
1129	12d43edc8a8bbb8ee98496f38aa08aa2	9a46ebf5-0156-4ebf-9971-807c234fbe41	db.save_extraction	2026-11-24 19:21:56.247609+00	0	OK	\N
1130	12d43edc8a8bbb8ee98496f38aa08aa2	2f16008d-e4d8-454d-bb2b-8acf53ec5191	db.read_document	2026-11-24 19:21:56.253682+00	0	OK	\N
1204	1e036b25ebaef3070309f48d8aa3edac	\N	rules.evaluate	2026-11-24 19:21:58.090108+00	4	OK	\N
1131	12d43edc8a8bbb8ee98496f38aa08aa2	2f16008d-e4d8-454d-bb2b-8acf53ec5191	ai.inference	2026-11-24 19:21:56.253879+00	0	OK	\N
1132	12d43edc8a8bbb8ee98496f38aa08aa2	2f16008d-e4d8-454d-bb2b-8acf53ec5191	output.validation	2026-11-24 19:21:56.254087+00	0	OK	\N
1133	12d43edc8a8bbb8ee98496f38aa08aa2	2f16008d-e4d8-454d-bb2b-8acf53ec5191	db.save_extraction	2026-11-24 19:21:56.254324+00	0	OK	\N
1134	12d43edc8a8bbb8ee98496f38aa08aa2	\N	graph.build	2026-11-24 19:21:56.259292+00	12	OK	\N
1135	12d43edc8a8bbb8ee98496f38aa08aa2	\N	rules.evaluate	2026-11-24 19:21:56.271477+00	9	OK	\N
1136	12d43edc8a8bbb8ee98496f38aa08aa2	\N	db.save_findings	2026-11-24 19:21:56.281271+00	0	OK	\N
1137	b94db3918fd53de932c15b9c1da64453	\N	graph.build	2026-11-24 19:21:56.28831+00	7	OK	\N
1138	b94db3918fd53de932c15b9c1da64453	\N	rules.evaluate	2026-11-24 19:21:56.295933+00	9	OK	\N
1139	b94db3918fd53de932c15b9c1da64453	\N	db.save_findings	2026-11-24 19:21:56.305957+00	0	OK	\N
1140	e23ad6d133c772f44b38d725833971b7	\N	graph.build	2026-11-24 19:21:56.313015+00	7	OK	\N
1141	e23ad6d133c772f44b38d725833971b7	\N	rules.evaluate	2026-11-24 19:21:56.320935+00	9	OK	\N
1142	e23ad6d133c772f44b38d725833971b7	\N	db.save_findings	2026-11-24 19:21:56.330501+00	0	OK	\N
1143	e3dae87bfadc82b24518f755b828b21d	\N	graph.build	2026-11-24 19:21:56.338511+00	10	OK	\N
1144	e3dae87bfadc82b24518f755b828b21d	\N	rules.evaluate	2026-11-24 19:21:56.349464+00	10	OK	\N
1145	e3dae87bfadc82b24518f755b828b21d	\N	rag.retrieve	2026-11-24 19:21:56.359822+00	311	ERROR	search_error
1146	e3dae87bfadc82b24518f755b828b21d	\N	db.save_findings	2026-11-24 19:21:56.673347+00	1	OK	\N
1147	e3dae87bfadc82b24518f755b828b21d	6b33bea5-1b85-4473-94cf-d8cd09d593ff	prompt.build	2026-11-24 19:21:56.684992+00	0	OK	\N
1148	e3dae87bfadc82b24518f755b828b21d	6b33bea5-1b85-4473-94cf-d8cd09d593ff	ai.inference	2026-11-24 19:21:56.685195+00	0	OK	\N
1149	e3dae87bfadc82b24518f755b828b21d	6b33bea5-1b85-4473-94cf-d8cd09d593ff	output.validation	2026-11-24 19:21:56.685384+00	0	OK	\N
1150	e3dae87bfadc82b24518f755b828b21d	6b33bea5-1b85-4473-94cf-d8cd09d593ff	citation.check	2026-11-24 19:21:56.685605+00	0	OK	\N
1151	e3dae87bfadc82b24518f755b828b21d	6b33bea5-1b85-4473-94cf-d8cd09d593ff	db.save_summary	2026-11-24 19:21:56.685803+00	0	OK	\N
1152	a8257765226800b7ab085554f626d074	\N	graph.build	2026-11-24 19:21:56.695017+00	7	OK	\N
1153	a8257765226800b7ab085554f626d074	\N	rules.evaluate	2026-11-24 19:21:56.702564+00	8	OK	\N
1154	a8257765226800b7ab085554f626d074	\N	db.save_findings	2026-11-24 19:21:56.711646+00	0	OK	\N
1155	73f53f456328418266d5bfef08c0dbae	\N	graph.build	2026-11-24 19:21:56.719942+00	10	OK	\N
1156	73f53f456328418266d5bfef08c0dbae	\N	rules.evaluate	2026-11-24 19:21:56.73067+00	10	OK	\N
1157	73f53f456328418266d5bfef08c0dbae	\N	rag.retrieve	2026-11-24 19:21:56.741287+00	369	ERROR	search_error
1158	73f53f456328418266d5bfef08c0dbae	\N	db.save_findings	2026-11-24 19:21:57.11321+00	1	OK	\N
1159	73f53f456328418266d5bfef08c0dbae	b9f160fc-ae4c-4e28-af67-9a3a390a3bf4	prompt.build	2026-11-24 19:21:57.123453+00	0	OK	\N
1160	73f53f456328418266d5bfef08c0dbae	b9f160fc-ae4c-4e28-af67-9a3a390a3bf4	ai.inference	2026-11-24 19:21:57.123692+00	0	OK	\N
1161	73f53f456328418266d5bfef08c0dbae	b9f160fc-ae4c-4e28-af67-9a3a390a3bf4	output.validation	2026-11-24 19:21:57.123908+00	0	OK	\N
1162	73f53f456328418266d5bfef08c0dbae	b9f160fc-ae4c-4e28-af67-9a3a390a3bf4	citation.check	2026-11-24 19:21:57.12412+00	0	OK	\N
1163	73f53f456328418266d5bfef08c0dbae	b9f160fc-ae4c-4e28-af67-9a3a390a3bf4	db.save_summary	2026-11-24 19:21:57.124296+00	0	OK	\N
1164	a4802f29a1cbeaaffe280f2eeaa4dbdd	\N	graph.build	2026-11-24 19:21:57.131712+00	8	OK	\N
1165	a4802f29a1cbeaaffe280f2eeaa4dbdd	\N	rules.evaluate	2026-11-24 19:21:57.139937+00	14	OK	\N
1166	a4802f29a1cbeaaffe280f2eeaa4dbdd	\N	rag.retrieve	2026-11-24 19:21:57.15484+00	338	ERROR	search_error
1167	a4802f29a1cbeaaffe280f2eeaa4dbdd	\N	db.save_findings	2026-11-24 19:21:57.495267+00	1	OK	\N
1168	a4802f29a1cbeaaffe280f2eeaa4dbdd	2b3db181-359c-4b2e-b6cc-5e55ec0c2ae6	prompt.build	2026-11-24 19:21:57.503178+00	0	OK	\N
1169	a4802f29a1cbeaaffe280f2eeaa4dbdd	2b3db181-359c-4b2e-b6cc-5e55ec0c2ae6	ai.inference	2026-11-24 19:21:57.503387+00	0	OK	\N
1170	a4802f29a1cbeaaffe280f2eeaa4dbdd	2b3db181-359c-4b2e-b6cc-5e55ec0c2ae6	output.validation	2026-11-24 19:21:57.503587+00	0	OK	\N
1171	a4802f29a1cbeaaffe280f2eeaa4dbdd	2b3db181-359c-4b2e-b6cc-5e55ec0c2ae6	citation.check	2026-11-24 19:21:57.503852+00	0	OK	\N
1172	a4802f29a1cbeaaffe280f2eeaa4dbdd	2b3db181-359c-4b2e-b6cc-5e55ec0c2ae6	db.save_summary	2026-11-24 19:21:57.504039+00	0	OK	\N
1173	13435a663986e2f30bba1852f12b55c0	\N	graph.build	2026-11-24 19:21:57.510545+00	7	OK	\N
1174	13435a663986e2f30bba1852f12b55c0	\N	rules.evaluate	2026-11-24 19:21:57.518182+00	11	OK	\N
1175	13435a663986e2f30bba1852f12b55c0	\N	db.save_findings	2026-11-24 19:21:57.529783+00	0	OK	\N
1176	b0a03eb815d1bb249baae4ecc9150811	\N	graph.build	2026-11-24 19:21:57.536874+00	10	OK	\N
1177	b0a03eb815d1bb249baae4ecc9150811	\N	rules.evaluate	2026-11-24 19:21:57.54748+00	9	OK	\N
1178	b0a03eb815d1bb249baae4ecc9150811	\N	rag.retrieve	2026-11-24 19:21:57.557296+00	356	ERROR	search_error
1179	b0a03eb815d1bb249baae4ecc9150811	\N	db.save_findings	2026-11-24 19:21:57.91569+00	1	OK	\N
1180	b0a03eb815d1bb249baae4ecc9150811	937d94a8-2e55-41ac-a904-3d149f0250d6	prompt.build	2026-11-24 19:21:57.923526+00	0	OK	\N
1181	b0a03eb815d1bb249baae4ecc9150811	937d94a8-2e55-41ac-a904-3d149f0250d6	ai.inference	2026-11-24 19:21:57.923763+00	0	OK	\N
1182	b0a03eb815d1bb249baae4ecc9150811	937d94a8-2e55-41ac-a904-3d149f0250d6	output.validation	2026-11-24 19:21:57.923961+00	0	OK	\N
1183	b0a03eb815d1bb249baae4ecc9150811	937d94a8-2e55-41ac-a904-3d149f0250d6	citation.check	2026-11-24 19:21:57.9242+00	0	OK	\N
1184	b0a03eb815d1bb249baae4ecc9150811	937d94a8-2e55-41ac-a904-3d149f0250d6	db.save_summary	2026-11-24 19:21:57.924373+00	0	OK	\N
1185	91abd57ae54398872f58513c9775afab	\N	graph.build	2026-11-24 19:21:57.931152+00	7	OK	\N
1186	91abd57ae54398872f58513c9775afab	\N	rules.evaluate	2026-11-24 19:21:57.938834+00	11	OK	\N
1187	91abd57ae54398872f58513c9775afab	\N	db.save_findings	2026-11-24 19:21:57.950071+00	0	OK	\N
1188	6b099d6b43a8841b829d573fe2dce2a4	\N	graph.build	2026-11-24 19:21:57.957171+00	10	OK	\N
1189	6b099d6b43a8841b829d573fe2dce2a4	\N	rules.evaluate	2026-11-24 19:21:57.967874+00	9	OK	\N
1190	6b099d6b43a8841b829d573fe2dce2a4	\N	db.save_findings	2026-11-24 19:21:57.977776+00	0	OK	\N
1191	67821b7af20f3f08d08362359687fbc9	\N	graph.build	2026-11-24 19:21:57.984628+00	10	OK	\N
1192	67821b7af20f3f08d08362359687fbc9	\N	rules.evaluate	2026-11-24 19:21:57.995215+00	10	OK	\N
1193	67821b7af20f3f08d08362359687fbc9	\N	db.save_findings	2026-11-24 19:21:58.005502+00	0	OK	\N
1194	989e25fb99430e80891dc7a907f1c8b5	\N	graph.build	2026-11-24 19:21:58.011896+00	7	OK	\N
1195	989e25fb99430e80891dc7a907f1c8b5	\N	rules.evaluate	2026-11-24 19:21:58.019384+00	10	OK	\N
1196	989e25fb99430e80891dc7a907f1c8b5	\N	db.save_findings	2026-11-24 19:21:58.029669+00	0	OK	\N
1197	1966867f455afbca0a609504ebe9b6a2	\N	graph.build	2026-11-24 19:21:58.036304+00	7	OK	\N
1198	1966867f455afbca0a609504ebe9b6a2	\N	rules.evaluate	2026-11-24 19:21:58.043958+00	10	OK	\N
1199	1966867f455afbca0a609504ebe9b6a2	\N	db.save_findings	2026-11-24 19:21:58.054167+00	0	OK	\N
1200	8d4843bb1f83c49c7b36f0233a854dd7	\N	graph.build	2026-11-24 19:21:58.060812+00	7	OK	\N
1201	8d4843bb1f83c49c7b36f0233a854dd7	\N	rules.evaluate	2026-11-24 19:21:58.068409+00	9	OK	\N
1202	8d4843bb1f83c49c7b36f0233a854dd7	\N	db.save_findings	2026-11-24 19:21:58.07815+00	0	OK	\N
1205	1e036b25ebaef3070309f48d8aa3edac	\N	rag.retrieve	2026-11-24 19:21:58.094405+00	494	ERROR	search_error
1206	1e036b25ebaef3070309f48d8aa3edac	\N	db.save_findings	2026-11-24 19:21:58.590925+00	1	OK	\N
1207	1e036b25ebaef3070309f48d8aa3edac	362db7ae-0b09-45ed-b984-1be0a5a46176	prompt.build	2026-11-24 19:21:58.598776+00	0	OK	\N
1208	1e036b25ebaef3070309f48d8aa3edac	362db7ae-0b09-45ed-b984-1be0a5a46176	ai.inference	2026-11-24 19:21:58.598981+00	0	OK	\N
1209	1e036b25ebaef3070309f48d8aa3edac	362db7ae-0b09-45ed-b984-1be0a5a46176	output.validation	2026-11-24 19:21:58.599165+00	0	OK	\N
1210	1e036b25ebaef3070309f48d8aa3edac	362db7ae-0b09-45ed-b984-1be0a5a46176	citation.check	2026-11-24 19:21:58.599374+00	0	OK	\N
1211	1e036b25ebaef3070309f48d8aa3edac	362db7ae-0b09-45ed-b984-1be0a5a46176	db.save_summary	2026-11-24 19:21:58.59955+00	0	OK	\N
1212	d933fa99a593ee2e6e294383c7807e46	\N	graph.build	2026-11-24 19:21:58.606977+00	10	OK	\N
1213	d933fa99a593ee2e6e294383c7807e46	\N	rules.evaluate	2026-11-24 19:21:58.617535+00	11	OK	\N
1214	d933fa99a593ee2e6e294383c7807e46	\N	db.save_findings	2026-11-24 19:21:58.629606+00	0	OK	\N
1215	4c128affafccc1ca40c1303e200488c5	\N	graph.build	2026-11-24 19:21:58.636773+00	10	OK	\N
1216	4c128affafccc1ca40c1303e200488c5	\N	rules.evaluate	2026-11-24 19:21:58.647005+00	11	OK	\N
1217	4c128affafccc1ca40c1303e200488c5	\N	db.save_findings	2026-11-24 19:21:58.658629+00	0	OK	\N
1218	e807ec1e356cf51ce3ecbd5abfad5887	\N	graph.build	2026-11-24 19:21:58.665345+00	8	OK	\N
1219	e807ec1e356cf51ce3ecbd5abfad5887	\N	rules.evaluate	2026-11-24 19:21:58.673592+00	10	OK	\N
1220	e807ec1e356cf51ce3ecbd5abfad5887	\N	db.save_findings	2026-11-24 19:21:58.684684+00	0	OK	\N
1221	3aec93700795d9f7b890ac5c2ca8fbac	\N	graph.build	2026-11-24 19:21:58.693708+00	10	OK	\N
1222	3aec93700795d9f7b890ac5c2ca8fbac	\N	rules.evaluate	2026-11-24 19:21:58.7046+00	9	OK	\N
1223	3aec93700795d9f7b890ac5c2ca8fbac	\N	db.save_findings	2026-11-24 19:21:58.71436+00	0	OK	\N
1224	e90317b9f8c43348faa24b13ac2e8982	\N	graph.build	2026-11-24 19:21:58.721934+00	7	OK	\N
1225	e90317b9f8c43348faa24b13ac2e8982	\N	rules.evaluate	2026-11-24 19:21:58.729488+00	9	OK	\N
1226	e90317b9f8c43348faa24b13ac2e8982	\N	rag.retrieve	2026-11-24 19:21:58.739496+00	381	ERROR	search_error
1227	e90317b9f8c43348faa24b13ac2e8982	\N	db.save_findings	2026-11-24 19:21:59.123132+00	1	OK	\N
1228	e90317b9f8c43348faa24b13ac2e8982	3370b6f0-f33a-4974-bd7b-e449095f3a85	prompt.build	2026-11-24 19:21:59.131084+00	0	OK	\N
1229	e90317b9f8c43348faa24b13ac2e8982	3370b6f0-f33a-4974-bd7b-e449095f3a85	ai.inference	2026-11-24 19:21:59.131292+00	0	OK	\N
1230	e90317b9f8c43348faa24b13ac2e8982	3370b6f0-f33a-4974-bd7b-e449095f3a85	output.validation	2026-11-24 19:21:59.131505+00	0	OK	\N
1231	e90317b9f8c43348faa24b13ac2e8982	3370b6f0-f33a-4974-bd7b-e449095f3a85	citation.check	2026-11-24 19:21:59.131743+00	0	OK	\N
1232	e90317b9f8c43348faa24b13ac2e8982	3370b6f0-f33a-4974-bd7b-e449095f3a85	db.save_summary	2026-11-24 19:21:59.131933+00	0	OK	\N
1233	0ee1d55d27f2acc0a3e928357ec0a8be	\N	graph.build	2026-11-24 19:21:59.139507+00	10	OK	\N
1234	0ee1d55d27f2acc0a3e928357ec0a8be	\N	rules.evaluate	2026-11-24 19:21:59.150251+00	12	OK	\N
1235	0ee1d55d27f2acc0a3e928357ec0a8be	\N	db.save_findings	2026-11-24 19:21:59.162478+00	0	OK	\N
1236	f0c5574d1967f254be6c1b5fa68f87da	\N	graph.build	2026-11-24 19:21:59.169653+00	10	OK	\N
1237	f0c5574d1967f254be6c1b5fa68f87da	\N	rules.evaluate	2026-11-24 19:21:59.180337+00	9	OK	\N
1238	f0c5574d1967f254be6c1b5fa68f87da	\N	db.save_findings	2026-11-24 19:21:59.190459+00	0	OK	\N
1239	7ec860c87b31ad66f941b9fdde36f289	\N	graph.build	2026-11-24 19:21:59.197062+00	7	OK	\N
1240	7ec860c87b31ad66f941b9fdde36f289	\N	rules.evaluate	2026-11-24 19:21:59.204573+00	8	OK	\N
1241	7ec860c87b31ad66f941b9fdde36f289	\N	db.save_findings	2026-11-24 19:21:59.213407+00	0	OK	\N
1242	10d1c260b0fdc92de55eeaa2850a7287	\N	graph.build	2026-11-24 19:21:59.22055+00	10	OK	\N
1243	10d1c260b0fdc92de55eeaa2850a7287	\N	rules.evaluate	2026-11-24 19:21:59.231475+00	10	OK	\N
1244	10d1c260b0fdc92de55eeaa2850a7287	\N	db.save_findings	2026-11-24 19:21:59.241674+00	0	OK	\N
1245	6e7b93d108dd8088d5fcc8a724fe8a1b	\N	graph.build	2026-11-24 19:21:59.248438+00	7	OK	\N
1246	6e7b93d108dd8088d5fcc8a724fe8a1b	\N	rules.evaluate	2026-11-24 19:21:59.256379+00	9	OK	\N
1247	6e7b93d108dd8088d5fcc8a724fe8a1b	\N	db.save_findings	2026-11-24 19:21:59.266033+00	0	OK	\N
1248	180e947d6b431f2d47329001423a9254	\N	graph.build	2026-11-24 19:21:59.272804+00	7	OK	\N
1249	180e947d6b431f2d47329001423a9254	\N	rules.evaluate	2026-11-24 19:21:59.280402+00	9	OK	\N
1250	180e947d6b431f2d47329001423a9254	\N	db.save_findings	2026-11-24 19:21:59.290518+00	0	OK	\N
1251	cbe84d599c8184ce4c64089d646e6420	\N	graph.build	2026-11-24 19:21:59.298222+00	10	OK	\N
1252	cbe84d599c8184ce4c64089d646e6420	\N	rules.evaluate	2026-11-24 19:21:59.309156+00	10	OK	\N
1253	cbe84d599c8184ce4c64089d646e6420	\N	db.save_findings	2026-11-24 19:21:59.320005+00	0	OK	\N
1254	e817efb9c47c92bb34c989eb0f0718c9	\N	graph.build	2026-11-24 19:21:59.327571+00	10	OK	\N
1255	e817efb9c47c92bb34c989eb0f0718c9	\N	rules.evaluate	2026-11-24 19:21:59.338426+00	10	OK	\N
1256	e817efb9c47c92bb34c989eb0f0718c9	\N	db.save_findings	2026-11-24 19:21:59.349008+00	0	OK	\N
1257	9719550e0c9eea548b339b010f3aaf77	\N	graph.build	2026-11-24 19:21:59.360548+00	7	OK	\N
1258	9719550e0c9eea548b339b010f3aaf77	\N	rules.evaluate	2026-11-24 19:21:59.3682+00	9	OK	\N
1259	9719550e0c9eea548b339b010f3aaf77	\N	db.save_findings	2026-11-24 19:21:59.378086+00	0	OK	\N
1260	17aaaf4f0dd383b8cd291e6f60b06c09	\N	graph.build	2026-11-24 19:21:59.392685+00	10	OK	\N
1261	17aaaf4f0dd383b8cd291e6f60b06c09	\N	rules.evaluate	2026-11-24 19:21:59.403555+00	10	OK	\N
1262	17aaaf4f0dd383b8cd291e6f60b06c09	\N	db.save_findings	2026-11-24 19:21:59.414066+00	0	OK	\N
1263	6d0e7f80fb576f111ab1de1b942b17d3	\N	graph.build	2026-11-24 19:21:59.421372+00	10	OK	\N
1264	6d0e7f80fb576f111ab1de1b942b17d3	\N	rules.evaluate	2026-11-24 19:21:59.432421+00	10	OK	\N
1265	6d0e7f80fb576f111ab1de1b942b17d3	\N	db.save_findings	2026-11-24 19:21:59.442593+00	0	OK	\N
1266	da09a9e294fdf9712c2cb46babf95611	\N	graph.build	2026-11-24 19:21:59.452855+00	10	OK	\N
1267	da09a9e294fdf9712c2cb46babf95611	\N	rules.evaluate	2026-11-24 19:21:59.463782+00	10	OK	\N
1268	da09a9e294fdf9712c2cb46babf95611	\N	db.save_findings	2026-11-24 19:21:59.474547+00	0	OK	\N
1269	a9d96f2d03fe16ac4d7ff9267de87ae1	\N	graph.build	2026-11-24 19:21:59.480784+00	7	OK	\N
1270	a9d96f2d03fe16ac4d7ff9267de87ae1	\N	rules.evaluate	2026-11-24 19:21:59.488274+00	9	OK	\N
1271	a9d96f2d03fe16ac4d7ff9267de87ae1	\N	db.save_findings	2026-11-24 19:21:59.49786+00	0	OK	\N
1272	62a30986f1406c60a4eb98e9f39ab01c	\N	graph.build	2026-11-24 19:21:59.504453+00	7	OK	\N
1273	62a30986f1406c60a4eb98e9f39ab01c	\N	rules.evaluate	2026-11-24 19:21:59.512015+00	9	OK	\N
1274	62a30986f1406c60a4eb98e9f39ab01c	\N	rag.retrieve	2026-11-24 19:21:59.521427+00	518	ERROR	search_error
1275	62a30986f1406c60a4eb98e9f39ab01c	\N	db.save_findings	2026-11-24 19:22:00.041698+00	1	OK	\N
1276	62a30986f1406c60a4eb98e9f39ab01c	cdf8b7a5-1716-4bfe-86f0-406dd2ec5969	prompt.build	2026-11-24 19:22:00.049577+00	0	OK	\N
1277	62a30986f1406c60a4eb98e9f39ab01c	cdf8b7a5-1716-4bfe-86f0-406dd2ec5969	ai.inference	2026-11-24 19:22:00.049797+00	0	OK	\N
1278	62a30986f1406c60a4eb98e9f39ab01c	cdf8b7a5-1716-4bfe-86f0-406dd2ec5969	output.validation	2026-11-24 19:22:00.049985+00	0	OK	\N
1279	62a30986f1406c60a4eb98e9f39ab01c	cdf8b7a5-1716-4bfe-86f0-406dd2ec5969	citation.check	2026-11-24 19:22:00.050205+00	0	OK	\N
1351	6d74e88b8c513ffd0faf8f190deaee26	\N	rules.evaluate	2026-11-24 19:22:01.861803+00	10	OK	\N
1280	62a30986f1406c60a4eb98e9f39ab01c	cdf8b7a5-1716-4bfe-86f0-406dd2ec5969	db.save_summary	2026-11-24 19:22:00.050381+00	0	OK	\N
1281	1a801fa098272c0a716f37baf640876b	\N	graph.build	2026-11-24 19:22:00.058024+00	7	OK	\N
1282	1a801fa098272c0a716f37baf640876b	\N	rules.evaluate	2026-11-24 19:22:00.06562+00	11	OK	\N
1283	1a801fa098272c0a716f37baf640876b	\N	db.save_findings	2026-11-24 19:22:00.076987+00	0	OK	\N
1284	c25a72b970246d1b0b3496bc646e0e1c	\N	graph.build	2026-11-24 19:22:00.083931+00	7	OK	\N
1285	c25a72b970246d1b0b3496bc646e0e1c	\N	rules.evaluate	2026-11-24 19:22:00.091452+00	9	OK	\N
1286	c25a72b970246d1b0b3496bc646e0e1c	\N	db.save_findings	2026-11-24 19:22:00.101229+00	0	OK	\N
1287	c6fc8fbc4b6928d84b19c5cd4e817b8f	\N	graph.build	2026-11-24 19:22:00.108672+00	10	OK	\N
1288	c6fc8fbc4b6928d84b19c5cd4e817b8f	\N	rules.evaluate	2026-11-24 19:22:00.1194+00	10	OK	\N
1289	c6fc8fbc4b6928d84b19c5cd4e817b8f	\N	db.save_findings	2026-11-24 19:22:00.129952+00	0	OK	\N
1290	efbe008300619e846b66ee5b50094939	\N	graph.build	2026-11-24 19:22:00.137666+00	10	OK	\N
1291	efbe008300619e846b66ee5b50094939	\N	rules.evaluate	2026-11-24 19:22:00.148691+00	11	OK	\N
1292	efbe008300619e846b66ee5b50094939	\N	rag.retrieve	2026-11-24 19:22:00.160521+00	303	ERROR	search_error
1293	efbe008300619e846b66ee5b50094939	\N	db.save_findings	2026-11-24 19:22:00.465638+00	1	OK	\N
1294	efbe008300619e846b66ee5b50094939	278a6a15-5ec9-4633-9268-e78a2ff943c8	prompt.build	2026-11-24 19:22:00.473139+00	0	OK	\N
1295	efbe008300619e846b66ee5b50094939	278a6a15-5ec9-4633-9268-e78a2ff943c8	ai.inference	2026-11-24 19:22:00.473349+00	0	OK	\N
1296	efbe008300619e846b66ee5b50094939	278a6a15-5ec9-4633-9268-e78a2ff943c8	output.validation	2026-11-24 19:22:00.473545+00	0	OK	\N
1297	efbe008300619e846b66ee5b50094939	278a6a15-5ec9-4633-9268-e78a2ff943c8	citation.check	2026-11-24 19:22:00.473777+00	0	OK	\N
1298	efbe008300619e846b66ee5b50094939	278a6a15-5ec9-4633-9268-e78a2ff943c8	db.save_summary	2026-11-24 19:22:00.473955+00	0	OK	\N
1299	dc7c1c863e6ab42a16452450fed96388	\N	graph.build	2026-11-24 19:22:00.48083+00	7	OK	\N
1300	dc7c1c863e6ab42a16452450fed96388	\N	rules.evaluate	2026-11-24 19:22:00.488366+00	11	OK	\N
1301	dc7c1c863e6ab42a16452450fed96388	\N	rag.retrieve	2026-11-24 19:22:00.500157+00	188	ERROR	search_error
1302	dc7c1c863e6ab42a16452450fed96388	\N	db.save_findings	2026-11-24 19:22:00.690705+00	1	OK	\N
1303	dc7c1c863e6ab42a16452450fed96388	a2aa2fb3-6f04-4364-893e-931b37c1db9b	prompt.build	2026-11-24 19:22:00.699465+00	0	OK	\N
1304	dc7c1c863e6ab42a16452450fed96388	a2aa2fb3-6f04-4364-893e-931b37c1db9b	ai.inference	2026-11-24 19:22:00.699698+00	0	OK	\N
1305	dc7c1c863e6ab42a16452450fed96388	a2aa2fb3-6f04-4364-893e-931b37c1db9b	output.validation	2026-11-24 19:22:00.699893+00	0	OK	\N
1306	dc7c1c863e6ab42a16452450fed96388	a2aa2fb3-6f04-4364-893e-931b37c1db9b	citation.check	2026-11-24 19:22:00.700054+00	0	OK	\N
1307	dc7c1c863e6ab42a16452450fed96388	a2aa2fb3-6f04-4364-893e-931b37c1db9b	db.save_summary	2026-11-24 19:22:00.700182+00	0	OK	\N
1308	a6f986e893fcae714af4cdf57cc9793f	\N	graph.build	2026-11-24 19:22:00.707235+00	8	OK	\N
1309	a6f986e893fcae714af4cdf57cc9793f	\N	rules.evaluate	2026-11-24 19:22:00.715417+00	12	OK	\N
1310	a6f986e893fcae714af4cdf57cc9793f	\N	rag.retrieve	2026-11-24 19:22:00.728329+00	186	ERROR	search_error
1311	a6f986e893fcae714af4cdf57cc9793f	\N	db.save_findings	2026-11-24 19:22:00.917087+00	1	OK	\N
1312	a6f986e893fcae714af4cdf57cc9793f	2864a928-bba4-4b5f-bd2c-ccace34c4375	prompt.build	2026-11-24 19:22:00.926969+00	0	OK	\N
1313	a6f986e893fcae714af4cdf57cc9793f	2864a928-bba4-4b5f-bd2c-ccace34c4375	ai.inference	2026-11-24 19:22:00.927237+00	0	OK	\N
1314	a6f986e893fcae714af4cdf57cc9793f	2864a928-bba4-4b5f-bd2c-ccace34c4375	output.validation	2026-11-24 19:22:00.927399+00	0	OK	\N
1315	a6f986e893fcae714af4cdf57cc9793f	2864a928-bba4-4b5f-bd2c-ccace34c4375	citation.check	2026-11-24 19:22:00.927563+00	0	OK	\N
1316	a6f986e893fcae714af4cdf57cc9793f	2864a928-bba4-4b5f-bd2c-ccace34c4375	db.save_summary	2026-11-24 19:22:00.927691+00	0	OK	\N
1317	8546e2ea19b105317a765637d48b76e9	\N	graph.build	2026-11-24 19:22:00.934425+00	7	OK	\N
1318	8546e2ea19b105317a765637d48b76e9	\N	rules.evaluate	2026-11-24 19:22:00.942375+00	11	OK	\N
1319	8546e2ea19b105317a765637d48b76e9	\N	db.save_findings	2026-11-24 19:22:00.954153+00	0	OK	\N
1320	1605b7f22825864d407d4c997f324c62	\N	graph.build	2026-11-24 19:22:00.961608+00	10	OK	\N
1321	1605b7f22825864d407d4c997f324c62	\N	rules.evaluate	2026-11-24 19:22:00.972313+00	10	OK	\N
1322	1605b7f22825864d407d4c997f324c62	\N	db.save_findings	2026-11-24 19:22:00.982836+00	0	OK	\N
1323	6998c28fa274960952913d0e762fae8d	\N	graph.build	2026-11-24 19:22:00.990172+00	10	OK	\N
1324	6998c28fa274960952913d0e762fae8d	\N	rules.evaluate	2026-11-24 19:22:01.000836+00	9	OK	\N
1325	6998c28fa274960952913d0e762fae8d	\N	db.save_findings	2026-11-24 19:22:01.010539+00	0	OK	\N
1326	94e149a4f2e30e9fe1619a20c3ffb307	\N	graph.build	2026-11-24 19:22:01.017348+00	7	OK	\N
1327	94e149a4f2e30e9fe1619a20c3ffb307	\N	rules.evaluate	2026-11-24 19:22:01.024902+00	9	OK	\N
1328	94e149a4f2e30e9fe1619a20c3ffb307	\N	rag.retrieve	2026-11-24 19:22:01.034934+00	308	ERROR	search_error
1329	94e149a4f2e30e9fe1619a20c3ffb307	\N	db.save_findings	2026-11-24 19:22:01.34487+00	1	OK	\N
1330	94e149a4f2e30e9fe1619a20c3ffb307	ed512b36-4b4f-4ab3-a86c-d6c74424e854	prompt.build	2026-11-24 19:22:01.357466+00	0	OK	\N
1331	94e149a4f2e30e9fe1619a20c3ffb307	ed512b36-4b4f-4ab3-a86c-d6c74424e854	ai.inference	2026-11-24 19:22:01.357689+00	0	OK	\N
1332	94e149a4f2e30e9fe1619a20c3ffb307	ed512b36-4b4f-4ab3-a86c-d6c74424e854	output.validation	2026-11-24 19:22:01.357909+00	0	OK	\N
1333	94e149a4f2e30e9fe1619a20c3ffb307	ed512b36-4b4f-4ab3-a86c-d6c74424e854	citation.check	2026-11-24 19:22:01.358116+00	0	OK	\N
1334	94e149a4f2e30e9fe1619a20c3ffb307	ed512b36-4b4f-4ab3-a86c-d6c74424e854	db.save_summary	2026-11-24 19:22:01.358304+00	0	OK	\N
1335	b1f9992b95e208769fef27801f616c9f	\N	graph.build	2026-11-24 19:22:01.366404+00	7	OK	\N
1336	b1f9992b95e208769fef27801f616c9f	\N	rules.evaluate	2026-11-24 19:22:01.37401+00	46	OK	\N
1337	b1f9992b95e208769fef27801f616c9f	\N	rag.retrieve	2026-11-24 19:22:01.421093+00	357	ERROR	search_error
1338	b1f9992b95e208769fef27801f616c9f	\N	db.save_findings	2026-11-24 19:22:01.780689+00	1	OK	\N
1339	b1f9992b95e208769fef27801f616c9f	276159e2-75db-4879-b505-11a56369d40c	prompt.build	2026-11-24 19:22:01.78933+00	0	OK	\N
1340	b1f9992b95e208769fef27801f616c9f	276159e2-75db-4879-b505-11a56369d40c	ai.inference	2026-11-24 19:22:01.789546+00	0	OK	\N
1341	b1f9992b95e208769fef27801f616c9f	276159e2-75db-4879-b505-11a56369d40c	output.validation	2026-11-24 19:22:01.789747+00	0	OK	\N
1342	b1f9992b95e208769fef27801f616c9f	276159e2-75db-4879-b505-11a56369d40c	citation.check	2026-11-24 19:22:01.789966+00	0	OK	\N
1343	b1f9992b95e208769fef27801f616c9f	276159e2-75db-4879-b505-11a56369d40c	db.save_summary	2026-11-24 19:22:01.790161+00	0	OK	\N
1344	90ee700a3c1fb78070e7a38796e6dd24	\N	graph.build	2026-11-24 19:22:01.796578+00	7	OK	\N
1345	90ee700a3c1fb78070e7a38796e6dd24	\N	rules.evaluate	2026-11-24 19:22:01.804565+00	11	OK	\N
1346	90ee700a3c1fb78070e7a38796e6dd24	\N	db.save_findings	2026-11-24 19:22:01.815805+00	0	OK	\N
1347	f918241088fd0d661c289a7da8506d2a	\N	graph.build	2026-11-24 19:22:01.822859+00	10	OK	\N
1348	f918241088fd0d661c289a7da8506d2a	\N	rules.evaluate	2026-11-24 19:22:01.833038+00	11	OK	\N
1349	f918241088fd0d661c289a7da8506d2a	\N	db.save_findings	2026-11-24 19:22:01.84454+00	0	OK	\N
1350	6d74e88b8c513ffd0faf8f190deaee26	\N	graph.build	2026-11-24 19:22:01.851326+00	10	OK	\N
1352	6d74e88b8c513ffd0faf8f190deaee26	\N	rag.retrieve	2026-11-24 19:22:01.87219+00	537	ERROR	search_error
1353	6d74e88b8c513ffd0faf8f190deaee26	\N	db.save_findings	2026-11-24 19:22:02.41193+00	1	OK	\N
1354	6d74e88b8c513ffd0faf8f190deaee26	76a60317-7d9d-4290-b876-661a21c31da2	prompt.build	2026-11-24 19:22:02.419249+00	0	OK	\N
1355	6d74e88b8c513ffd0faf8f190deaee26	76a60317-7d9d-4290-b876-661a21c31da2	ai.inference	2026-11-24 19:22:02.419441+00	0	OK	\N
1356	6d74e88b8c513ffd0faf8f190deaee26	76a60317-7d9d-4290-b876-661a21c31da2	output.validation	2026-11-24 19:22:02.419692+00	0	OK	\N
1357	6d74e88b8c513ffd0faf8f190deaee26	76a60317-7d9d-4290-b876-661a21c31da2	citation.check	2026-11-24 19:22:02.419977+00	0	OK	\N
1358	6d74e88b8c513ffd0faf8f190deaee26	76a60317-7d9d-4290-b876-661a21c31da2	db.save_summary	2026-11-24 19:22:02.420184+00	0	OK	\N
1359	db23522f66830c1d66293a519a5e92b8	\N	graph.build	2026-11-24 19:22:02.429596+00	12	OK	\N
1360	db23522f66830c1d66293a519a5e92b8	\N	rules.evaluate	2026-11-24 19:22:02.442322+00	11	OK	\N
1361	db23522f66830c1d66293a519a5e92b8	\N	rag.retrieve	2026-11-24 19:22:02.454409+00	549	ERROR	search_error
1362	db23522f66830c1d66293a519a5e92b8	\N	db.save_findings	2026-11-24 19:22:03.005513+00	1	OK	\N
1363	db23522f66830c1d66293a519a5e92b8	7448a62f-b18d-4896-bd66-9c02bb603369	prompt.build	2026-11-24 19:22:03.012571+00	0	OK	\N
1364	db23522f66830c1d66293a519a5e92b8	7448a62f-b18d-4896-bd66-9c02bb603369	ai.inference	2026-11-24 19:22:03.012801+00	0	OK	\N
1365	db23522f66830c1d66293a519a5e92b8	7448a62f-b18d-4896-bd66-9c02bb603369	output.validation	2026-11-24 19:22:03.012988+00	0	OK	\N
1366	db23522f66830c1d66293a519a5e92b8	7448a62f-b18d-4896-bd66-9c02bb603369	citation.check	2026-11-24 19:22:03.013197+00	0	OK	\N
1367	db23522f66830c1d66293a519a5e92b8	7448a62f-b18d-4896-bd66-9c02bb603369	db.save_summary	2026-11-24 19:22:03.013367+00	0	OK	\N
1368	e133f9530914148ab45fa1bfac55712e	\N	graph.build	2026-11-24 19:22:03.020659+00	10	OK	\N
1369	e133f9530914148ab45fa1bfac55712e	\N	rules.evaluate	2026-11-24 19:22:03.031452+00	13	OK	\N
1370	e133f9530914148ab45fa1bfac55712e	\N	rag.retrieve	2026-11-24 19:22:03.045305+00	298	ERROR	search_error
1371	e133f9530914148ab45fa1bfac55712e	\N	db.save_findings	2026-11-24 19:22:03.345326+00	1	OK	\N
1372	e133f9530914148ab45fa1bfac55712e	0a85c02f-c4ae-4adf-89bc-a6b1116d8f45	prompt.build	2026-11-24 19:22:03.354261+00	0	OK	\N
1373	e133f9530914148ab45fa1bfac55712e	0a85c02f-c4ae-4adf-89bc-a6b1116d8f45	ai.inference	2026-11-24 19:22:03.354475+00	0	OK	\N
1374	e133f9530914148ab45fa1bfac55712e	0a85c02f-c4ae-4adf-89bc-a6b1116d8f45	output.validation	2026-11-24 19:22:03.354682+00	0	OK	\N
1375	e133f9530914148ab45fa1bfac55712e	0a85c02f-c4ae-4adf-89bc-a6b1116d8f45	citation.check	2026-11-24 19:22:03.354908+00	0	OK	\N
1376	e133f9530914148ab45fa1bfac55712e	0a85c02f-c4ae-4adf-89bc-a6b1116d8f45	db.save_summary	2026-11-24 19:22:03.355079+00	0	OK	\N
1377	4db68603dcf8973343bafd6687b80aaa	\N	graph.build	2026-11-24 19:22:03.362127+00	10	OK	\N
1378	4db68603dcf8973343bafd6687b80aaa	\N	rules.evaluate	2026-11-24 19:22:03.372922+00	11	OK	\N
1379	4db68603dcf8973343bafd6687b80aaa	\N	db.save_findings	2026-11-24 19:22:03.384459+00	0	OK	\N
1380	3b0ba2a0efb4c6d072b2e178fe82f91d	\N	graph.build	2026-11-24 19:22:03.391809+00	10	OK	\N
1381	3b0ba2a0efb4c6d072b2e178fe82f91d	\N	rules.evaluate	2026-11-24 19:22:03.4024+00	10	OK	\N
1382	3b0ba2a0efb4c6d072b2e178fe82f91d	\N	rag.retrieve	2026-11-24 19:22:03.412622+00	307	ERROR	search_error
1383	3b0ba2a0efb4c6d072b2e178fe82f91d	\N	db.save_findings	2026-11-24 19:22:03.722588+00	1	OK	\N
1384	3b0ba2a0efb4c6d072b2e178fe82f91d	51cc9dc9-718b-4d28-8c01-b033088845c2	prompt.build	2026-11-24 19:22:03.730094+00	0	OK	\N
1385	3b0ba2a0efb4c6d072b2e178fe82f91d	51cc9dc9-718b-4d28-8c01-b033088845c2	ai.inference	2026-11-24 19:22:03.730297+00	0	OK	\N
1386	3b0ba2a0efb4c6d072b2e178fe82f91d	51cc9dc9-718b-4d28-8c01-b033088845c2	output.validation	2026-11-24 19:22:03.730483+00	0	OK	\N
1387	3b0ba2a0efb4c6d072b2e178fe82f91d	51cc9dc9-718b-4d28-8c01-b033088845c2	citation.check	2026-11-24 19:22:03.730686+00	0	OK	\N
1388	3b0ba2a0efb4c6d072b2e178fe82f91d	51cc9dc9-718b-4d28-8c01-b033088845c2	db.save_summary	2026-11-24 19:22:03.730888+00	0	OK	\N
1389	7d6a940351a6db2655a9bfb4d3ead9e8	\N	graph.build	2026-11-24 19:22:03.738005+00	10	OK	\N
1390	7d6a940351a6db2655a9bfb4d3ead9e8	\N	rules.evaluate	2026-11-24 19:22:03.748821+00	13	OK	\N
1391	7d6a940351a6db2655a9bfb4d3ead9e8	\N	rag.retrieve	2026-11-24 19:22:03.762489+00	276	ERROR	search_error
1392	7d6a940351a6db2655a9bfb4d3ead9e8	\N	db.save_findings	2026-11-24 19:22:04.041595+00	1	OK	\N
1393	7d6a940351a6db2655a9bfb4d3ead9e8	b6950805-61a2-4b83-b632-05d0f76eab9a	prompt.build	2026-11-24 19:22:04.04921+00	0	OK	\N
1394	7d6a940351a6db2655a9bfb4d3ead9e8	b6950805-61a2-4b83-b632-05d0f76eab9a	ai.inference	2026-11-24 19:22:04.049418+00	0	OK	\N
1395	7d6a940351a6db2655a9bfb4d3ead9e8	b6950805-61a2-4b83-b632-05d0f76eab9a	output.validation	2026-11-24 19:22:04.049609+00	0	OK	\N
1396	7d6a940351a6db2655a9bfb4d3ead9e8	b6950805-61a2-4b83-b632-05d0f76eab9a	citation.check	2026-11-24 19:22:04.049845+00	0	OK	\N
1397	7d6a940351a6db2655a9bfb4d3ead9e8	b6950805-61a2-4b83-b632-05d0f76eab9a	db.save_summary	2026-11-24 19:22:04.050017+00	0	OK	\N
1398	6810a35dac20f320f479acac2e0749a9	\N	graph.build	2026-11-24 19:22:04.057154+00	10	OK	\N
1399	6810a35dac20f320f479acac2e0749a9	\N	rules.evaluate	2026-11-24 19:22:04.06802+00	12	OK	\N
1400	6810a35dac20f320f479acac2e0749a9	\N	db.save_findings	2026-11-24 19:22:04.08093+00	0	OK	\N
1401	d43975e6b1e24cb0706b05ac7d535ebe	\N	graph.build	2026-11-24 19:22:04.088852+00	10	OK	\N
1402	d43975e6b1e24cb0706b05ac7d535ebe	\N	rules.evaluate	2026-11-24 19:22:04.099705+00	10	OK	\N
1403	d43975e6b1e24cb0706b05ac7d535ebe	\N	db.save_findings	2026-11-24 19:22:04.110588+00	0	OK	\N
1404	88f30c09cd7879a1d9dab774027f2ea3	\N	graph.build	2026-11-24 19:22:04.118526+00	7	OK	\N
1405	88f30c09cd7879a1d9dab774027f2ea3	\N	rules.evaluate	2026-11-24 19:22:04.126318+00	10	OK	\N
1406	88f30c09cd7879a1d9dab774027f2ea3	\N	rag.retrieve	2026-11-24 19:22:04.136686+00	357	ERROR	search_error
1407	88f30c09cd7879a1d9dab774027f2ea3	\N	db.save_findings	2026-11-24 19:22:04.49666+00	1	OK	\N
1408	88f30c09cd7879a1d9dab774027f2ea3	b8b4d79f-d379-4a51-8b33-77d3593e99f8	prompt.build	2026-11-24 19:22:04.504099+00	0	OK	\N
1409	88f30c09cd7879a1d9dab774027f2ea3	b8b4d79f-d379-4a51-8b33-77d3593e99f8	ai.inference	2026-11-24 19:22:04.504304+00	0	OK	\N
1410	88f30c09cd7879a1d9dab774027f2ea3	b8b4d79f-d379-4a51-8b33-77d3593e99f8	output.validation	2026-11-24 19:22:04.504504+00	0	OK	\N
1411	88f30c09cd7879a1d9dab774027f2ea3	b8b4d79f-d379-4a51-8b33-77d3593e99f8	citation.check	2026-11-24 19:22:04.504722+00	0	OK	\N
1412	88f30c09cd7879a1d9dab774027f2ea3	b8b4d79f-d379-4a51-8b33-77d3593e99f8	db.save_summary	2026-11-24 19:22:04.504919+00	0	OK	\N
1413	386268cfaf808533f1a889ce3186d3c3	\N	graph.build	2026-11-24 19:22:04.511887+00	10	OK	\N
1414	386268cfaf808533f1a889ce3186d3c3	\N	rules.evaluate	2026-11-24 19:22:04.522523+00	11	OK	\N
1415	386268cfaf808533f1a889ce3186d3c3	\N	db.save_findings	2026-11-24 19:22:04.534468+00	0	OK	\N
1416	3c5b9681a7d330a620b488723e2176e5	\N	graph.build	2026-11-24 19:22:04.54117+00	7	OK	\N
1417	3c5b9681a7d330a620b488723e2176e5	\N	rules.evaluate	2026-11-24 19:22:04.5487+00	9	OK	\N
1418	3c5b9681a7d330a620b488723e2176e5	\N	db.save_findings	2026-11-24 19:22:04.55787+00	0	OK	\N
1419	057a1e626a5e515347f406cfa642e033	\N	graph.build	2026-11-24 19:22:04.564581+00	7	OK	\N
1420	057a1e626a5e515347f406cfa642e033	\N	rules.evaluate	2026-11-24 19:22:04.572045+00	9	OK	\N
1421	057a1e626a5e515347f406cfa642e033	\N	db.save_findings	2026-11-24 19:22:04.581819+00	0	OK	\N
1422	05fc98804571bc459644612baf5ceccc	\N	graph.build	2026-11-24 19:22:04.58868+00	10	OK	\N
1423	05fc98804571bc459644612baf5ceccc	\N	rules.evaluate	2026-11-24 19:22:04.599199+00	9	OK	\N
1424	05fc98804571bc459644612baf5ceccc	\N	db.save_findings	2026-11-24 19:22:04.608966+00	0	OK	\N
1425	8d0ab9310882d68d589ac018abade2f7	\N	graph.build	2026-11-24 19:22:04.615794+00	10	OK	\N
1426	8d0ab9310882d68d589ac018abade2f7	\N	rules.evaluate	2026-11-24 19:22:04.626399+00	10	OK	\N
1427	8d0ab9310882d68d589ac018abade2f7	\N	db.save_findings	2026-11-24 19:22:04.636923+00	0	OK	\N
1428	3b46e7314f558e00cbcfac9474c3fd44	\N	graph.build	2026-11-24 19:22:04.643673+00	10	OK	\N
1429	3b46e7314f558e00cbcfac9474c3fd44	\N	rules.evaluate	2026-11-24 19:22:04.654291+00	9	OK	\N
1430	3b46e7314f558e00cbcfac9474c3fd44	\N	db.save_findings	2026-11-24 19:22:04.664323+00	0	OK	\N
1431	8c0bc0f3801927dc18d47794831f5cc3	\N	graph.build	2026-11-24 19:22:04.671202+00	7	OK	\N
1432	8c0bc0f3801927dc18d47794831f5cc3	\N	rules.evaluate	2026-11-24 19:22:04.678786+00	11	OK	\N
1433	8c0bc0f3801927dc18d47794831f5cc3	\N	db.save_findings	2026-11-24 19:22:04.690286+00	0	OK	\N
1434	d88bd7d5a5291bf73f9a2aa461020899	\N	graph.build	2026-11-24 19:22:04.698102+00	10	OK	\N
1435	d88bd7d5a5291bf73f9a2aa461020899	\N	rules.evaluate	2026-11-24 19:22:04.709172+00	10	OK	\N
1436	d88bd7d5a5291bf73f9a2aa461020899	\N	db.save_findings	2026-11-24 19:22:04.719456+00	0	OK	\N
1437	b8494e78b26acd2b31a00371973076c1	\N	graph.build	2026-11-24 19:22:04.726136+00	7	OK	\N
1438	b8494e78b26acd2b31a00371973076c1	\N	rules.evaluate	2026-11-24 19:22:04.734091+00	9	OK	\N
1439	b8494e78b26acd2b31a00371973076c1	\N	db.save_findings	2026-11-24 19:22:04.743421+00	0	OK	\N
1440	107d863720126e39bad00ab60fe4336f	\N	graph.build	2026-11-24 19:22:04.750422+00	10	OK	\N
1441	107d863720126e39bad00ab60fe4336f	\N	rules.evaluate	2026-11-24 19:22:04.761445+00	9	OK	\N
1442	107d863720126e39bad00ab60fe4336f	\N	db.save_findings	2026-11-24 19:22:04.771459+00	0	OK	\N
1443	fd8c87165330f6b3db76ebee7d244b4a	\N	graph.build	2026-11-24 19:22:04.778523+00	10	OK	\N
1444	fd8c87165330f6b3db76ebee7d244b4a	\N	rules.evaluate	2026-11-24 19:22:04.789129+00	10	OK	\N
1445	fd8c87165330f6b3db76ebee7d244b4a	\N	rag.retrieve	2026-11-24 19:22:04.800087+00	524	ERROR	search_error
1446	fd8c87165330f6b3db76ebee7d244b4a	\N	db.save_findings	2026-11-24 19:22:05.326284+00	1	OK	\N
1447	fd8c87165330f6b3db76ebee7d244b4a	0c1045c1-0b9f-47ab-9ced-703c1705439f	prompt.build	2026-11-24 19:22:05.334591+00	0	OK	\N
1448	fd8c87165330f6b3db76ebee7d244b4a	0c1045c1-0b9f-47ab-9ced-703c1705439f	ai.inference	2026-11-24 19:22:05.334832+00	0	OK	\N
1449	fd8c87165330f6b3db76ebee7d244b4a	0c1045c1-0b9f-47ab-9ced-703c1705439f	output.validation	2026-11-24 19:22:05.335106+00	0	OK	\N
1450	fd8c87165330f6b3db76ebee7d244b4a	0c1045c1-0b9f-47ab-9ced-703c1705439f	citation.check	2026-11-24 19:22:05.335371+00	0	OK	\N
1451	fd8c87165330f6b3db76ebee7d244b4a	0c1045c1-0b9f-47ab-9ced-703c1705439f	db.save_summary	2026-11-24 19:22:05.335594+00	0	OK	\N
1452	e8b3f569e59625689c352185aff98cbe	\N	graph.build	2026-11-24 19:22:05.350386+00	7	OK	\N
1453	e8b3f569e59625689c352185aff98cbe	\N	rules.evaluate	2026-11-24 19:22:05.358026+00	11	OK	\N
1454	e8b3f569e59625689c352185aff98cbe	\N	db.save_findings	2026-11-24 19:22:05.369217+00	0	OK	\N
1455	4815dc4115a3076a1ede399e5a2e4387	\N	graph.build	2026-11-24 19:22:05.376489+00	10	OK	\N
1456	4815dc4115a3076a1ede399e5a2e4387	\N	rules.evaluate	2026-11-24 19:22:05.387108+00	11	OK	\N
1457	4815dc4115a3076a1ede399e5a2e4387	\N	rag.retrieve	2026-11-24 19:22:05.398462+00	414	ERROR	search_error
1458	4815dc4115a3076a1ede399e5a2e4387	\N	db.save_findings	2026-11-24 19:22:05.815513+00	1	OK	\N
1459	4815dc4115a3076a1ede399e5a2e4387	bf5c4399-aa35-45a0-8a72-67cf2e35aedd	prompt.build	2026-11-24 19:22:05.824291+00	0	OK	\N
1460	4815dc4115a3076a1ede399e5a2e4387	bf5c4399-aa35-45a0-8a72-67cf2e35aedd	ai.inference	2026-11-24 19:22:05.824508+00	0	OK	\N
1461	4815dc4115a3076a1ede399e5a2e4387	bf5c4399-aa35-45a0-8a72-67cf2e35aedd	output.validation	2026-11-24 19:22:05.824663+00	0	OK	\N
1462	4815dc4115a3076a1ede399e5a2e4387	bf5c4399-aa35-45a0-8a72-67cf2e35aedd	citation.check	2026-11-24 19:22:05.824916+00	0	OK	\N
1463	4815dc4115a3076a1ede399e5a2e4387	bf5c4399-aa35-45a0-8a72-67cf2e35aedd	db.save_summary	2026-11-24 19:22:05.825098+00	0	OK	\N
1464	6862b6e094a1de88af2d0c44beda6cfd	\N	graph.build	2026-11-24 19:22:05.832054+00	10	OK	\N
1465	6862b6e094a1de88af2d0c44beda6cfd	\N	rules.evaluate	2026-11-24 19:22:05.842649+00	12	OK	\N
1466	6862b6e094a1de88af2d0c44beda6cfd	\N	rag.retrieve	2026-11-24 19:22:05.855252+00	398	ERROR	search_error
1467	6862b6e094a1de88af2d0c44beda6cfd	\N	db.save_findings	2026-11-24 19:22:06.255515+00	1	OK	\N
1468	6862b6e094a1de88af2d0c44beda6cfd	a5afd131-a564-48c9-a929-cf3092238c47	prompt.build	2026-11-24 19:22:06.26335+00	0	OK	\N
1469	6862b6e094a1de88af2d0c44beda6cfd	a5afd131-a564-48c9-a929-cf3092238c47	ai.inference	2026-11-24 19:22:06.26356+00	0	OK	\N
1470	6862b6e094a1de88af2d0c44beda6cfd	a5afd131-a564-48c9-a929-cf3092238c47	output.validation	2026-11-24 19:22:06.263781+00	0	OK	\N
1471	6862b6e094a1de88af2d0c44beda6cfd	a5afd131-a564-48c9-a929-cf3092238c47	citation.check	2026-11-24 19:22:06.263983+00	0	OK	\N
1472	6862b6e094a1de88af2d0c44beda6cfd	a5afd131-a564-48c9-a929-cf3092238c47	db.save_summary	2026-11-24 19:22:06.264168+00	0	OK	\N
1473	f86c5d6d586bf9384953a9fa97f4fd9f	\N	graph.build	2026-11-24 19:22:06.271392+00	10	OK	\N
1474	f86c5d6d586bf9384953a9fa97f4fd9f	\N	rules.evaluate	2026-11-24 19:22:06.282244+00	12	OK	\N
1475	f86c5d6d586bf9384953a9fa97f4fd9f	\N	db.save_findings	2026-11-24 19:22:06.295231+00	0	OK	\N
1476	9953c1dfa90f4f9789f1850b81f21aa9	\N	graph.build	2026-11-24 19:22:06.302855+00	10	OK	\N
1477	9953c1dfa90f4f9789f1850b81f21aa9	\N	rules.evaluate	2026-11-24 19:22:06.313744+00	10	OK	\N
1478	9953c1dfa90f4f9789f1850b81f21aa9	\N	rag.retrieve	2026-11-24 19:22:06.32479+00	513	ERROR	search_error
1479	9953c1dfa90f4f9789f1850b81f21aa9	\N	db.save_findings	2026-11-24 19:22:06.840503+00	1	OK	\N
1480	9953c1dfa90f4f9789f1850b81f21aa9	64da9e30-5d86-4ebc-85d8-11d6a8c85790	prompt.build	2026-11-24 19:22:06.847842+00	0	OK	\N
1481	9953c1dfa90f4f9789f1850b81f21aa9	64da9e30-5d86-4ebc-85d8-11d6a8c85790	ai.inference	2026-11-24 19:22:06.848044+00	0	OK	\N
1482	9953c1dfa90f4f9789f1850b81f21aa9	64da9e30-5d86-4ebc-85d8-11d6a8c85790	output.validation	2026-11-24 19:22:06.848247+00	0	OK	\N
1483	9953c1dfa90f4f9789f1850b81f21aa9	64da9e30-5d86-4ebc-85d8-11d6a8c85790	citation.check	2026-11-24 19:22:06.848461+00	0	OK	\N
1484	9953c1dfa90f4f9789f1850b81f21aa9	64da9e30-5d86-4ebc-85d8-11d6a8c85790	db.save_summary	2026-11-24 19:22:06.848638+00	0	OK	\N
1485	fed9fd7d98b7b76de2955dfe948d064d	\N	graph.build	2026-11-24 19:22:06.855956+00	10	OK	\N
1486	fed9fd7d98b7b76de2955dfe948d064d	\N	rules.evaluate	2026-11-24 19:22:06.866533+00	11	OK	\N
1487	fed9fd7d98b7b76de2955dfe948d064d	\N	rag.retrieve	2026-11-24 19:22:06.87864+00	560	ERROR	search_error
1488	fed9fd7d98b7b76de2955dfe948d064d	\N	db.save_findings	2026-11-24 19:22:07.441269+00	1	OK	\N
1489	fed9fd7d98b7b76de2955dfe948d064d	b0cbe289-5a37-45dc-a163-6cb65d79759b	prompt.build	2026-11-24 19:22:07.448471+00	0	OK	\N
1490	fed9fd7d98b7b76de2955dfe948d064d	b0cbe289-5a37-45dc-a163-6cb65d79759b	ai.inference	2026-11-24 19:22:07.448686+00	0	OK	\N
1491	fed9fd7d98b7b76de2955dfe948d064d	b0cbe289-5a37-45dc-a163-6cb65d79759b	output.validation	2026-11-24 19:22:07.448906+00	0	OK	\N
1492	fed9fd7d98b7b76de2955dfe948d064d	b0cbe289-5a37-45dc-a163-6cb65d79759b	citation.check	2026-11-24 19:22:07.449114+00	0	OK	\N
1493	fed9fd7d98b7b76de2955dfe948d064d	b0cbe289-5a37-45dc-a163-6cb65d79759b	db.save_summary	2026-11-24 19:22:07.4493+00	0	OK	\N
1494	a7106c222b3f02cfffc9adec7c370176	\N	graph.build	2026-11-24 19:22:07.456609+00	10	OK	\N
1495	a7106c222b3f02cfffc9adec7c370176	\N	rules.evaluate	2026-11-24 19:22:07.46731+00	12	OK	\N
1496	a7106c222b3f02cfffc9adec7c370176	\N	rag.retrieve	2026-11-24 19:22:07.479718+00	473	ERROR	search_error
1497	a7106c222b3f02cfffc9adec7c370176	\N	db.save_findings	2026-11-24 19:22:07.95471+00	1	OK	\N
1498	a7106c222b3f02cfffc9adec7c370176	220f352c-afd6-4757-a6f0-c7580f639ffc	prompt.build	2026-11-24 19:22:07.962428+00	0	OK	\N
1499	a7106c222b3f02cfffc9adec7c370176	220f352c-afd6-4757-a6f0-c7580f639ffc	ai.inference	2026-11-24 19:22:07.962625+00	0	OK	\N
1500	a7106c222b3f02cfffc9adec7c370176	220f352c-afd6-4757-a6f0-c7580f639ffc	output.validation	2026-11-24 19:22:07.962838+00	0	OK	\N
1501	a7106c222b3f02cfffc9adec7c370176	220f352c-afd6-4757-a6f0-c7580f639ffc	citation.check	2026-11-24 19:22:07.963054+00	0	OK	\N
1502	a7106c222b3f02cfffc9adec7c370176	220f352c-afd6-4757-a6f0-c7580f639ffc	db.save_summary	2026-11-24 19:22:07.963236+00	0	OK	\N
1503	946efb0b3c56b779c761489c9f52ac5a	\N	graph.build	2026-11-24 19:22:07.970546+00	10	OK	\N
1504	946efb0b3c56b779c761489c9f52ac5a	\N	rules.evaluate	2026-11-24 19:22:07.981468+00	12	OK	\N
1505	946efb0b3c56b779c761489c9f52ac5a	\N	db.save_findings	2026-11-24 19:22:07.993615+00	0	OK	\N
1506	0cf074e45fb56bc9389183d6b87029ab	\N	graph.build	2026-11-24 19:22:08.000775+00	10	OK	\N
1507	0cf074e45fb56bc9389183d6b87029ab	\N	rules.evaluate	2026-11-24 19:22:08.01125+00	9	OK	\N
1508	0cf074e45fb56bc9389183d6b87029ab	\N	rag.retrieve	2026-11-24 19:22:08.021054+00	283	ERROR	search_error
1509	0cf074e45fb56bc9389183d6b87029ab	\N	db.save_findings	2026-11-24 19:22:08.306405+00	1	OK	\N
1510	0cf074e45fb56bc9389183d6b87029ab	275a9efe-78c5-44a2-af2b-c6d7ea0a0002	prompt.build	2026-11-24 19:22:08.314024+00	0	OK	\N
1511	0cf074e45fb56bc9389183d6b87029ab	275a9efe-78c5-44a2-af2b-c6d7ea0a0002	ai.inference	2026-11-24 19:22:08.314228+00	0	OK	\N
1512	0cf074e45fb56bc9389183d6b87029ab	275a9efe-78c5-44a2-af2b-c6d7ea0a0002	output.validation	2026-11-24 19:22:08.314433+00	0	OK	\N
1513	0cf074e45fb56bc9389183d6b87029ab	275a9efe-78c5-44a2-af2b-c6d7ea0a0002	citation.check	2026-11-24 19:22:08.314779+00	0	OK	\N
1514	0cf074e45fb56bc9389183d6b87029ab	275a9efe-78c5-44a2-af2b-c6d7ea0a0002	db.save_summary	2026-11-24 19:22:08.315037+00	0	OK	\N
1515	c2a1088d6c5e42beb55d5a03d6ceae44	\N	graph.build	2026-11-24 19:22:08.321258+00	6	OK	\N
1516	c2a1088d6c5e42beb55d5a03d6ceae44	\N	rules.evaluate	2026-11-24 19:22:08.327509+00	4	OK	\N
1517	c2a1088d6c5e42beb55d5a03d6ceae44	\N	rag.retrieve	2026-11-24 19:22:08.331827+00	348	ERROR	search_error
1518	c2a1088d6c5e42beb55d5a03d6ceae44	\N	db.save_findings	2026-11-24 19:22:08.681994+00	1	OK	\N
1519	c2a1088d6c5e42beb55d5a03d6ceae44	edf0ad16-6552-4e7f-9a3c-985c904fd3b2	prompt.build	2026-11-24 19:22:08.689893+00	0	OK	\N
1520	c2a1088d6c5e42beb55d5a03d6ceae44	edf0ad16-6552-4e7f-9a3c-985c904fd3b2	ai.inference	2026-11-24 19:22:08.690113+00	0	OK	\N
1521	c2a1088d6c5e42beb55d5a03d6ceae44	edf0ad16-6552-4e7f-9a3c-985c904fd3b2	output.validation	2026-11-24 19:22:08.690307+00	0	OK	\N
1522	c2a1088d6c5e42beb55d5a03d6ceae44	edf0ad16-6552-4e7f-9a3c-985c904fd3b2	citation.check	2026-11-24 19:22:08.690535+00	0	OK	\N
1523	c2a1088d6c5e42beb55d5a03d6ceae44	edf0ad16-6552-4e7f-9a3c-985c904fd3b2	db.save_summary	2026-11-24 19:22:08.690705+00	0	OK	\N
1524	6fe6fb0acf65bb1cf196dc7155bc92d6	\N	graph.build	2026-11-24 19:22:08.697445+00	7	OK	\N
1525	6fe6fb0acf65bb1cf196dc7155bc92d6	\N	rules.evaluate	2026-11-24 19:22:08.705012+00	12	OK	\N
1526	6fe6fb0acf65bb1cf196dc7155bc92d6	\N	db.save_findings	2026-11-24 19:22:08.717918+00	0	OK	\N
1527	370af5ba244fc2b074a84cdcf3a90550	\N	graph.build	2026-11-24 19:22:08.724825+00	7	OK	\N
1528	370af5ba244fc2b074a84cdcf3a90550	\N	rules.evaluate	2026-11-24 19:22:08.732456+00	9	OK	\N
1529	370af5ba244fc2b074a84cdcf3a90550	\N	db.save_findings	2026-11-24 19:22:08.742335+00	0	OK	\N
1530	ec9c8714067b88dc0436add343360e30	\N	graph.build	2026-11-24 19:22:08.749263+00	9	OK	\N
1531	ec9c8714067b88dc0436add343360e30	\N	rules.evaluate	2026-11-24 19:22:08.758461+00	9	OK	\N
1532	ec9c8714067b88dc0436add343360e30	\N	rag.retrieve	2026-11-24 19:22:08.768264+00	541	ERROR	search_error
1533	ec9c8714067b88dc0436add343360e30	\N	db.save_findings	2026-11-24 19:22:09.311971+00	1	OK	\N
1534	ec9c8714067b88dc0436add343360e30	6742fcb6-1ed3-4cc2-a0b0-3f378d3a706e	prompt.build	2026-11-24 19:22:09.320498+00	0	OK	\N
1535	ec9c8714067b88dc0436add343360e30	6742fcb6-1ed3-4cc2-a0b0-3f378d3a706e	ai.inference	2026-11-24 19:22:09.32075+00	0	OK	\N
1536	ec9c8714067b88dc0436add343360e30	6742fcb6-1ed3-4cc2-a0b0-3f378d3a706e	output.validation	2026-11-24 19:22:09.320944+00	0	OK	\N
1537	ec9c8714067b88dc0436add343360e30	6742fcb6-1ed3-4cc2-a0b0-3f378d3a706e	citation.check	2026-11-24 19:22:09.321148+00	0	OK	\N
1538	ec9c8714067b88dc0436add343360e30	6742fcb6-1ed3-4cc2-a0b0-3f378d3a706e	db.save_summary	2026-11-24 19:22:09.321329+00	0	OK	\N
1539	c3c1f63d83cb66226911e77ebf647400	\N	graph.build	2026-11-24 19:22:09.328455+00	10	OK	\N
1540	c3c1f63d83cb66226911e77ebf647400	\N	rules.evaluate	2026-11-24 19:22:09.339318+00	12	OK	\N
1541	c3c1f63d83cb66226911e77ebf647400	\N	rag.retrieve	2026-11-24 19:22:09.351642+00	494	ERROR	search_error
1542	c3c1f63d83cb66226911e77ebf647400	\N	db.save_findings	2026-11-24 19:22:09.848342+00	1	OK	\N
1543	c3c1f63d83cb66226911e77ebf647400	c2187281-2fa2-40fa-9d13-6569e25aae7a	prompt.build	2026-11-24 19:22:09.856089+00	0	OK	\N
1544	c3c1f63d83cb66226911e77ebf647400	c2187281-2fa2-40fa-9d13-6569e25aae7a	ai.inference	2026-11-24 19:22:09.856322+00	0	OK	\N
1545	c3c1f63d83cb66226911e77ebf647400	c2187281-2fa2-40fa-9d13-6569e25aae7a	output.validation	2026-11-24 19:22:09.856509+00	0	OK	\N
1546	c3c1f63d83cb66226911e77ebf647400	c2187281-2fa2-40fa-9d13-6569e25aae7a	citation.check	2026-11-24 19:22:09.856717+00	0	OK	\N
1547	c3c1f63d83cb66226911e77ebf647400	c2187281-2fa2-40fa-9d13-6569e25aae7a	db.save_summary	2026-11-24 19:22:09.856908+00	0	OK	\N
1548	029f8f257b23a63ed5caab3d42f2288b	\N	graph.build	2026-11-24 19:22:09.864243+00	10	OK	\N
1549	029f8f257b23a63ed5caab3d42f2288b	\N	rules.evaluate	2026-11-24 19:22:09.87496+00	12	OK	\N
1550	029f8f257b23a63ed5caab3d42f2288b	\N	rag.retrieve	2026-11-24 19:22:09.8875+00	344	ERROR	search_error
1551	029f8f257b23a63ed5caab3d42f2288b	\N	db.save_findings	2026-11-24 19:22:10.233561+00	1	OK	\N
1552	029f8f257b23a63ed5caab3d42f2288b	5353a912-9053-4c8b-a0c8-dfd5c1e6cc7b	prompt.build	2026-11-24 19:22:10.243481+00	0	OK	\N
1553	029f8f257b23a63ed5caab3d42f2288b	5353a912-9053-4c8b-a0c8-dfd5c1e6cc7b	ai.inference	2026-11-24 19:22:10.24371+00	0	OK	\N
1554	029f8f257b23a63ed5caab3d42f2288b	5353a912-9053-4c8b-a0c8-dfd5c1e6cc7b	output.validation	2026-11-24 19:22:10.243925+00	0	OK	\N
1555	029f8f257b23a63ed5caab3d42f2288b	5353a912-9053-4c8b-a0c8-dfd5c1e6cc7b	citation.check	2026-11-24 19:22:10.24413+00	0	OK	\N
1556	029f8f257b23a63ed5caab3d42f2288b	5353a912-9053-4c8b-a0c8-dfd5c1e6cc7b	db.save_summary	2026-11-24 19:22:10.244298+00	0	OK	\N
1557	5548c93f1aaced4b270dfa2310f059b2	\N	graph.build	2026-11-24 19:22:10.251846+00	10	OK	\N
1558	5548c93f1aaced4b270dfa2310f059b2	\N	rules.evaluate	2026-11-24 19:22:10.262829+00	11	OK	\N
1559	5548c93f1aaced4b270dfa2310f059b2	\N	db.save_findings	2026-11-24 19:22:10.274968+00	0	OK	\N
1560	af56d89758201674cd55069b3650268d	\N	graph.build	2026-11-24 19:22:10.282114+00	7	OK	\N
1561	af56d89758201674cd55069b3650268d	\N	rules.evaluate	2026-11-24 19:22:10.289899+00	9	OK	\N
1562	af56d89758201674cd55069b3650268d	\N	db.save_findings	2026-11-24 19:22:10.2999+00	0	OK	\N
1563	24c440db3cc43c029ecc6905b00e9950	c03c895d-4110-4e1e-9d5a-1bbc60b321f0	db.read_document	2026-11-25 02:37:12.735701+00	0	OK	\N
1564	24c440db3cc43c029ecc6905b00e9950	c03c895d-4110-4e1e-9d5a-1bbc60b321f0	ai.inference	2026-11-25 02:37:12.735953+00	2515	OK	\N
1565	24c440db3cc43c029ecc6905b00e9950	c03c895d-4110-4e1e-9d5a-1bbc60b321f0	output.validation	2026-11-25 02:37:15.251812+00	0	OK	\N
1566	24c440db3cc43c029ecc6905b00e9950	c03c895d-4110-4e1e-9d5a-1bbc60b321f0	db.save_extraction	2026-11-25 02:37:15.252135+00	0	OK	\N
1567	24c440db3cc43c029ecc6905b00e9950	\N	graph.build	2026-11-25 02:37:15.262573+00	17	OK	\N
1568	24c440db3cc43c029ecc6905b00e9950	\N	rules.evaluate	2026-11-25 02:37:15.280628+00	18	OK	\N
1569	24c440db3cc43c029ecc6905b00e9950	\N	rag.retrieve	2026-11-25 02:37:15.29916+00	382	ERROR	search_error
1570	24c440db3cc43c029ecc6905b00e9950	\N	db.save_findings	2026-11-25 02:37:15.684576+00	1	OK	\N
1571	24c440db3cc43c029ecc6905b00e9950	b30e417f-eeb3-4afe-b3f4-26117c8371a9	prompt.build	2026-11-25 02:37:15.697507+00	0	OK	\N
1572	24c440db3cc43c029ecc6905b00e9950	b30e417f-eeb3-4afe-b3f4-26117c8371a9	ai.inference	2026-11-25 02:37:15.697722+00	2677	OK	\N
1573	24c440db3cc43c029ecc6905b00e9950	b30e417f-eeb3-4afe-b3f4-26117c8371a9	output.validation	2026-11-25 02:37:18.37563+00	0	OK	\N
1574	24c440db3cc43c029ecc6905b00e9950	b30e417f-eeb3-4afe-b3f4-26117c8371a9	citation.check	2026-11-25 02:37:18.375942+00	0	OK	\N
1575	24c440db3cc43c029ecc6905b00e9950	b30e417f-eeb3-4afe-b3f4-26117c8371a9	db.save_summary	2026-11-25 02:37:18.376139+00	0	OK	\N
1576	77c382051b597766b236226c3c8de7ac	9bfcd67a-6da0-4d7b-af77-bfce15fdc93d	db.read_document	2026-11-25 06:08:08.711423+00	0	OK	\N
1577	77c382051b597766b236226c3c8de7ac	9bfcd67a-6da0-4d7b-af77-bfce15fdc93d	ai.inference	2026-11-25 06:08:08.71165+00	1889	OK	\N
1578	77c382051b597766b236226c3c8de7ac	9bfcd67a-6da0-4d7b-af77-bfce15fdc93d	output.validation	2026-11-25 06:08:10.600995+00	0	ERROR	malformed_response
1579	77c382051b597766b236226c3c8de7ac	\N	graph.build	2026-11-25 06:08:10.608221+00	11	OK	\N
1580	77c382051b597766b236226c3c8de7ac	\N	rules.evaluate	2026-11-25 06:08:10.620196+00	5	OK	\N
1581	77c382051b597766b236226c3c8de7ac	\N	rag.retrieve	2026-11-25 06:08:10.62628+00	298	ERROR	search_error
1582	77c382051b597766b236226c3c8de7ac	\N	db.save_findings	2026-11-25 06:08:10.926207+00	1	OK	\N
1583	77c382051b597766b236226c3c8de7ac	fa5a49af-b2e2-46ee-a49c-9dd56cf47630	prompt.build	2026-11-25 06:08:10.935047+00	0	OK	\N
1584	77c382051b597766b236226c3c8de7ac	fa5a49af-b2e2-46ee-a49c-9dd56cf47630	ai.inference	2026-11-25 06:08:10.935274+00	2552	OK	\N
1585	77c382051b597766b236226c3c8de7ac	fa5a49af-b2e2-46ee-a49c-9dd56cf47630	output.validation	2026-11-25 06:08:13.488491+00	0	OK	\N
1586	77c382051b597766b236226c3c8de7ac	fa5a49af-b2e2-46ee-a49c-9dd56cf47630	citation.check	2026-11-25 06:08:13.488766+00	0	OK	\N
1587	77c382051b597766b236226c3c8de7ac	fa5a49af-b2e2-46ee-a49c-9dd56cf47630	db.save_summary	2026-11-25 06:08:13.489015+00	0	OK	\N
1588	339fb5f525559880e8c0b1a93a95c0a1	e5efb5b0-8951-4d4e-97c2-9cbf3cc4f008	ocr.read	2026-11-27 02:48:13.297847+00	2357	OK	\N
1589	10a39050424c0d9791b35e145f750ef6	c7addd4c-e2df-42fe-9da5-475471313dce	db.read_document	2026-11-27 02:48:17.92187+00	0	OK	\N
1590	10a39050424c0d9791b35e145f750ef6	c7addd4c-e2df-42fe-9da5-475471313dce	ai.inference	2026-11-27 02:48:17.922099+00	1813	OK	\N
1591	10a39050424c0d9791b35e145f750ef6	c7addd4c-e2df-42fe-9da5-475471313dce	output.validation	2026-11-27 02:48:19.736258+00	0	OK	\N
1592	10a39050424c0d9791b35e145f750ef6	c7addd4c-e2df-42fe-9da5-475471313dce	db.save_extraction	2026-11-27 02:48:19.736528+00	0	OK	\N
1593	10a39050424c0d9791b35e145f750ef6	\N	graph.build	2026-11-27 02:48:19.74552+00	19	OK	\N
1594	10a39050424c0d9791b35e145f750ef6	\N	rules.evaluate	2026-11-27 02:48:19.765603+00	9	OK	\N
1595	10a39050424c0d9791b35e145f750ef6	\N	rag.retrieve	2026-11-27 02:48:19.775548+00	519	ERROR	search_error
1596	10a39050424c0d9791b35e145f750ef6	\N	db.save_findings	2026-11-27 02:48:20.296311+00	1	OK	\N
1597	10a39050424c0d9791b35e145f750ef6	0840bb9c-3209-4fcf-a640-9a5d8668f639	prompt.build	2026-11-27 02:48:20.305189+00	0	OK	\N
1598	10a39050424c0d9791b35e145f750ef6	0840bb9c-3209-4fcf-a640-9a5d8668f639	ai.inference	2026-11-27 02:48:20.30539+00	1717	OK	\N
1599	10a39050424c0d9791b35e145f750ef6	0840bb9c-3209-4fcf-a640-9a5d8668f639	output.validation	2026-11-27 02:48:22.023108+00	0	OK	\N
1600	10a39050424c0d9791b35e145f750ef6	0840bb9c-3209-4fcf-a640-9a5d8668f639	citation.check	2026-11-27 02:48:22.023406+00	0	OK	\N
1601	10a39050424c0d9791b35e145f750ef6	0840bb9c-3209-4fcf-a640-9a5d8668f639	db.save_summary	2026-11-27 02:48:22.02362+00	0	OK	\N
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.users (user_id, username, full_name, role, password_hash, is_active, created_at) FROM stdin;
1	intake01	Priya Nair (intake)	INTAKE	pbkdf2_sha256$200000$GDRFT/gRTe1a3a/4R7HNZA==$nPHc0TCEUzzCXIGshCcuYvUHJpHaKDyLNWyEaLTYA04=	t	2026-11-24 19:21:43.159833+00
2	reviewer01	Rahul Verma (claims reviewer)	REVIEWER	pbkdf2_sha256$200000$l/9LsuWbPXsX73ojriYtsA==$zVaR97zlURuaBKOno2ue3KLFHqVvL5LGlwZtHPkxe+g=	t	2026-11-24 19:21:43.159837+00
3	admin01	Anita Rao (admin)	ADMIN	pbkdf2_sha256$200000$Fdf2gAIpX/S4IgoskCGcNA==$8hyoNWKIxOEWY28BhMvDCKw5zMrIW/daGA328SdFyGM=	t	2026-11-24 19:21:43.159839+00
\.


--
-- Data for Name: validation_findings; Type: TABLE DATA; Schema: public; Owner: claimsense
--

COPY public.validation_findings (finding_id, claim_id, rule_code, severity, message, evidence, created_at) FROM stdin;
33	3	OVER_SUM_INSURED	HIGH	Claimed amount exceeds sum insured.	{"claimed": 131475.6, "sum_insured": 105000.0}	2026-11-24 19:21:56.676815+00
34	5	POLICY_PERIOD	HIGH	Incident date is outside the policy period.	{"incident": "2025-05-20", "start": "2025-05-21", "end": "2026-05-20"}	2026-11-24 19:21:57.116608+00
35	6	NAME_MISMATCH	MEDIUM	The hospital bill shows a different person's name.	{"document": "Yash Patel", "claim": "Mohit Sethi"}	2026-11-24 19:21:57.498341+00
36	8	DUPLICATE_INVOICE	HIGH	Same invoice number and provider used on another claim.	{"other_claims": ["CLM-2026-00081"]}	2026-11-24 19:21:57.919221+00
37	15	MISSING_DOCUMENT	LOW	Required documents missing.	{"missing": ["INVOICE"]}	2026-11-24 19:21:58.594372+00
38	20	AMOUNT_MISMATCH	MEDIUM	Invoice/bill total differs from claimed amount by more than 10%.	{"bill_total": 69670.0, "claimed": 94050.0}	2026-11-24 19:21:59.126298+00
39	34	OVER_SUM_INSURED	HIGH	Claimed amount exceeds sum insured.	{"claimed": 309042.0, "sum_insured": 232000.0}	2026-11-24 19:22:00.044942+00
40	38	SHARED_VEHICLE	HIGH	Same vehicle appears on a claim by a different claimant.	{"identifier": "VEHICLE:MH 03 ZY 5567", "other_claims": ["CLM-2026-00053"]}	2026-11-24 19:22:00.46893+00
41	39	SHARED_PHONE	MEDIUM	Contact phone also used by a different claimant.	{"identifier": "PHONE:phone \\u2022\\u20228850", "other_claims": ["CLM-2026-00040", "CLM-2026-00045"]}	2026-11-24 19:22:00.694775+00
42	39	PROVIDER_CLUSTER	MEDIUM	Provider handled 2 other claims within 30 days.	{"identifier": "PROVIDER:Clearbrook Nursing Home", "other_claims": ["CLM-2026-00040", "CLM-2026-00045"]}	2026-11-24 19:22:00.694778+00
43	40	SHARED_PHONE	MEDIUM	Contact phone also used by a different claimant.	{"identifier": "PHONE:phone \\u2022\\u20228850", "other_claims": ["CLM-2026-00039", "CLM-2026-00045"]}	2026-11-24 19:22:00.922008+00
44	40	PROVIDER_CLUSTER	MEDIUM	Provider handled 2 other claims within 30 days.	{"identifier": "PROVIDER:Clearbrook Nursing Home", "other_claims": ["CLM-2026-00039", "CLM-2026-00045"]}	2026-11-24 19:22:00.922011+00
45	44	AMOUNT_MISMATCH	MEDIUM	Invoice/bill total differs from claimed amount by more than 10%.	{"bill_total": 134284.0, "claimed": 201430.0}	2026-11-24 19:22:01.347914+00
46	45	SHARED_PHONE	MEDIUM	Contact phone also used by a different claimant.	{"identifier": "PHONE:phone \\u2022\\u20228850", "other_claims": ["CLM-2026-00039", "CLM-2026-00040"]}	2026-11-24 19:22:01.784114+00
47	45	PROVIDER_CLUSTER	MEDIUM	Provider handled 2 other claims within 30 days.	{"identifier": "PROVIDER:Clearbrook Nursing Home", "other_claims": ["CLM-2026-00039", "CLM-2026-00040"]}	2026-11-24 19:22:01.784117+00
48	48	POLICY_NUMBER_MISMATCH	HIGH	The claim form shows a different policy number.	{"document": "NW/MTR/2025/000074", "claim": "NW/MTR/2025/000077"}	2026-11-24 19:22:02.415036+00
49	49	LATE_REPORTING	LOW	Claim reported more than 30 days after incident.	{"days": 45}	2026-11-24 19:22:03.008505+00
50	50	NAME_MISMATCH	MEDIUM	The invoice shows a different person's name.	{"document": "R. Khan", "claim": "Aarav Gupta"}	2026-11-24 19:22:03.349361+00
51	50	DUPLICATE_DOCUMENT	HIGH	Identical document file already submitted on another claim.	{"other_claims": ["CLM-2026-00069"]}	2026-11-24 19:22:03.349364+00
52	50	DUPLICATE_INVOICE	HIGH	Same invoice number and provider used on another claim.	{"other_claims": ["CLM-2026-00069"]}	2026-11-24 19:22:03.349365+00
53	50	SHARED_VEHICLE	HIGH	Same vehicle appears on a claim by a different claimant.	{"identifier": "VEHICLE:HR 26 ZV 4392", "other_claims": ["CLM-2026-00069"]}	2026-11-24 19:22:03.349365+00
54	52	DATE_MISMATCH	MEDIUM	The police report shows a different incident date.	{"document": "2026-04-20", "claim": "2026-04-14"}	2026-11-24 19:22:03.725904+00
55	53	SHARED_VEHICLE	HIGH	Same vehicle appears on a claim by a different claimant.	{"identifier": "VEHICLE:MH 03 ZY 5567", "other_claims": ["CLM-2026-00038"]}	2026-11-24 19:22:04.044926+00
56	56	POLICY_PERIOD	HIGH	Incident date is outside the policy period.	{"incident": "2026-05-04", "start": "2025-04-26", "end": "2026-04-25"}	2026-11-24 19:22:04.499981+00
57	67	SHARED_PHONE	MEDIUM	Contact phone also used by a different claimant.	{"identifier": "PHONE:phone \\u2022\\u20224856", "other_claims": ["CLM-2026-00070"]}	2026-11-24 19:22:05.330015+00
58	67	PROVIDER_CLUSTER	MEDIUM	Provider handled 3 other claims within 30 days.	{"identifier": "PROVIDER:Redfern Auto Hub", "other_claims": ["CLM-2026-00070", "CLM-2026-00072", "CLM-2026-00074"]}	2026-11-24 19:22:05.330018+00
59	69	DUPLICATE_DOCUMENT	HIGH	Identical document file already submitted on another claim.	{"other_claims": ["CLM-2026-00050"]}	2026-11-24 19:22:05.819221+00
60	69	DUPLICATE_INVOICE	HIGH	Same invoice number and provider used on another claim.	{"other_claims": ["CLM-2026-00050"]}	2026-11-24 19:22:05.819224+00
61	69	SHARED_VEHICLE	HIGH	Same vehicle appears on a claim by a different claimant.	{"identifier": "VEHICLE:HR 26 ZV 4392", "other_claims": ["CLM-2026-00050"]}	2026-11-24 19:22:05.819225+00
62	70	SHARED_PHONE	MEDIUM	Contact phone also used by a different claimant.	{"identifier": "PHONE:phone \\u2022\\u20224856", "other_claims": ["CLM-2026-00067"]}	2026-11-24 19:22:06.259094+00
63	70	PROVIDER_CLUSTER	MEDIUM	Provider handled 3 other claims within 30 days.	{"identifier": "PROVIDER:Redfern Auto Hub", "other_claims": ["CLM-2026-00067", "CLM-2026-00072", "CLM-2026-00074"]}	2026-11-24 19:22:06.259097+00
64	72	PROVIDER_CLUSTER	MEDIUM	Provider handled 3 other claims within 30 days.	{"identifier": "PROVIDER:Redfern Auto Hub", "other_claims": ["CLM-2026-00067", "CLM-2026-00070", "CLM-2026-00074"]}	2026-11-24 19:22:06.84346+00
65	73	AMOUNT_MISMATCH	MEDIUM	Invoice/bill total differs from claimed amount by more than 10%.	{"bill_total": 36119.8, "claimed": 52370.0}	2026-11-24 19:22:07.444262+00
66	74	PROVIDER_CLUSTER	MEDIUM	Provider handled 3 other claims within 30 days.	{"identifier": "PROVIDER:Redfern Auto Hub", "other_claims": ["CLM-2026-00067", "CLM-2026-00070", "CLM-2026-00072"]}	2026-11-24 19:22:07.95803+00
67	76	EARLY_CLAIM	MEDIUM	Incident within 30 days of policy start.	{"days_after_start": 20}	2026-11-24 19:22:08.309695+00
68	77	MISSING_DOCUMENT	LOW	Required documents missing.	{"missing": ["MEDICAL_BILL"]}	2026-11-24 19:22:08.685341+00
69	80	LATE_REPORTING	LOW	Claim reported more than 30 days after incident.	{"days": 50}	2026-11-24 19:22:09.315518+00
70	80	MISSING_DOCUMENT	LOW	Required documents missing.	{"missing": ["POLICE_REPORT"]}	2026-11-24 19:22:09.315521+00
71	80	AMOUNT_MISMATCH	MEDIUM	Invoice/bill total differs from claimed amount by more than 10%.	{"bill_total": 41288.2, "claimed": 53670.0}	2026-11-24 19:22:09.315522+00
72	81	DUPLICATE_INVOICE	HIGH	Same invoice number and provider used on another claim.	{"other_claims": ["CLM-2025-00008"]}	2026-11-24 19:22:09.851642+00
73	82	EARLY_CLAIM	MEDIUM	Incident within 30 days of policy start.	{"days_after_start": 9}	2026-11-24 19:22:10.236789+00
74	82	AMOUNT_MISMATCH	MEDIUM	Invoice/bill total differs from claimed amount by more than 10%.	{"bill_total": 42598.0, "claimed": 59640.0}	2026-11-24 19:22:10.236792+00
75	85	LATE_REPORTING	LOW	Claim reported more than 30 days after incident.	{"days": 31}	2026-11-25 02:37:15.691667+00
76	85	OVER_SUM_INSURED	HIGH	Claimed amount exceeds sum insured.	{"claimed": 131475.6, "sum_insured": 105000.0}	2026-11-25 02:37:15.69167+00
77	85	MISSING_DOCUMENT	LOW	Required documents missing.	{"missing": ["CLAIM_FORM", "POLICE_REPORT"]}	2026-11-25 02:37:15.691672+00
78	85	DUPLICATE_DOCUMENT	HIGH	Identical document file already submitted on another claim.	{"other_claims": ["CLM-2025-00003"]}	2026-11-25 02:37:15.691673+00
79	85	DUPLICATE_INVOICE	HIGH	Same invoice number and provider used on another claim.	{"other_claims": ["CLM-2025-00003"]}	2026-11-25 02:37:15.691675+00
80	86	POLICY_PERIOD	HIGH	Incident date is outside the policy period.	{"incident": "2026-11-04", "start": "2025-08-21", "end": "2026-08-20"}	2026-11-25 06:08:10.930133+00
81	86	MISSING_DOCUMENT	LOW	Required documents missing.	{"missing": ["INVOICE", "POLICE_REPORT"]}	2026-11-25 06:08:10.930136+00
82	87	MISSING_DOCUMENT	LOW	Required documents missing.	{"missing": ["CLAIM_FORM", "INVOICE"]}	2026-11-27 02:48:20.300412+00
83	87	NAME_MISMATCH	MEDIUM	The police report shows a different person's name.	{"document": "ANANYA DESAI", "claim": "Aarav Gupta"}	2026-11-27 02:48:20.300414+00
84	87	DATE_MISMATCH	MEDIUM	The police report shows a different incident date.	{"document": "2025-04-09", "claim": "2025-10-04"}	2026-11-27 02:48:20.300415+00
\.


--
-- Name: audit_events_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.audit_events_audit_id_seq', 11, true);


--
-- Name: claimants_claimant_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.claimants_claimant_id_seq', 83, true);


--
-- Name: claims_claim_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.claims_claim_id_seq', 87, true);


--
-- Name: documents_document_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.documents_document_id_seq', 216, true);


--
-- Name: extractions_extraction_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.extractions_extraction_id_seq', 215, true);


--
-- Name: graph_edges_edge_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.graph_edges_edge_id_seq', 482, true);


--
-- Name: graph_nodes_node_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.graph_nodes_node_id_seq', 507, true);


--
-- Name: policies_policy_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.policies_policy_id_seq', 84, true);


--
-- Name: reviewer_summaries_summary_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.reviewer_summaries_summary_id_seq', 32, true);


--
-- Name: reviews_review_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.reviews_review_id_seq', 2, true);


--
-- Name: trace_events_event_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.trace_events_event_id_seq', 1601, true);


--
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.users_user_id_seq', 3, true);


--
-- Name: validation_findings_finding_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claimsense
--

SELECT pg_catalog.setval('public.validation_findings_finding_id_seq', 84, true);


--
-- Name: ai_runs ai_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.ai_runs
    ADD CONSTRAINT ai_runs_pkey PRIMARY KEY (run_id);


--
-- Name: audit_events audit_events_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.audit_events
    ADD CONSTRAINT audit_events_pkey PRIMARY KEY (audit_id);


--
-- Name: claimants claimants_claimant_code_key; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.claimants
    ADD CONSTRAINT claimants_claimant_code_key UNIQUE (claimant_code);


--
-- Name: claimants claimants_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.claimants
    ADD CONSTRAINT claimants_pkey PRIMARY KEY (claimant_id);


--
-- Name: claims claims_claim_number_key; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.claims
    ADD CONSTRAINT claims_claim_number_key UNIQUE (claim_number);


--
-- Name: claims claims_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.claims
    ADD CONSTRAINT claims_pkey PRIMARY KEY (claim_id);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (document_id);


--
-- Name: extractions extractions_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.extractions
    ADD CONSTRAINT extractions_pkey PRIMARY KEY (extraction_id);


--
-- Name: graph_edges graph_edges_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.graph_edges
    ADD CONSTRAINT graph_edges_pkey PRIMARY KEY (edge_id);


--
-- Name: graph_nodes graph_nodes_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.graph_nodes
    ADD CONSTRAINT graph_nodes_pkey PRIMARY KEY (node_id);


--
-- Name: policies policies_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.policies
    ADD CONSTRAINT policies_pkey PRIMARY KEY (policy_id);


--
-- Name: policies policies_policy_number_key; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.policies
    ADD CONSTRAINT policies_policy_number_key UNIQUE (policy_number);


--
-- Name: reviewer_summaries reviewer_summaries_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.reviewer_summaries
    ADD CONSTRAINT reviewer_summaries_pkey PRIMARY KEY (summary_id);


--
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (review_id);


--
-- Name: trace_events trace_events_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.trace_events
    ADD CONSTRAINT trace_events_pkey PRIMARY KEY (event_id);


--
-- Name: graph_edges uq_edge; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.graph_edges
    ADD CONSTRAINT uq_edge UNIQUE (src_node_id, dst_node_id, relation);


--
-- Name: graph_nodes uq_node; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.graph_nodes
    ADD CONSTRAINT uq_node UNIQUE (node_type, node_key);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: validation_findings validation_findings_pkey; Type: CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.validation_findings
    ADD CONSTRAINT validation_findings_pkey PRIMARY KEY (finding_id);


--
-- Name: ix_ai_runs_trace_id; Type: INDEX; Schema: public; Owner: claimsense
--

CREATE INDEX ix_ai_runs_trace_id ON public.ai_runs USING btree (trace_id);


--
-- Name: ix_documents_sha256; Type: INDEX; Schema: public; Owner: claimsense
--

CREATE INDEX ix_documents_sha256 ON public.documents USING btree (sha256);


--
-- Name: ix_reviewer_summaries_claim_id; Type: INDEX; Schema: public; Owner: claimsense
--

CREATE INDEX ix_reviewer_summaries_claim_id ON public.reviewer_summaries USING btree (claim_id);


--
-- Name: ix_trace_events_trace_id; Type: INDEX; Schema: public; Owner: claimsense
--

CREATE INDEX ix_trace_events_trace_id ON public.trace_events USING btree (trace_id);


--
-- Name: ix_users_username; Type: INDEX; Schema: public; Owner: claimsense
--

CREATE UNIQUE INDEX ix_users_username ON public.users USING btree (username);


--
-- Name: ai_runs ai_runs_claim_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.ai_runs
    ADD CONSTRAINT ai_runs_claim_id_fkey FOREIGN KEY (claim_id) REFERENCES public.claims(claim_id);


--
-- Name: ai_runs ai_runs_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.ai_runs
    ADD CONSTRAINT ai_runs_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.documents(document_id);


--
-- Name: claims claims_claimant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.claims
    ADD CONSTRAINT claims_claimant_id_fkey FOREIGN KEY (claimant_id) REFERENCES public.claimants(claimant_id);


--
-- Name: claims claims_policy_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.claims
    ADD CONSTRAINT claims_policy_id_fkey FOREIGN KEY (policy_id) REFERENCES public.policies(policy_id);


--
-- Name: documents documents_claim_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_claim_id_fkey FOREIGN KEY (claim_id) REFERENCES public.claims(claim_id);


--
-- Name: extractions extractions_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.extractions
    ADD CONSTRAINT extractions_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.documents(document_id);


--
-- Name: extractions extractions_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.extractions
    ADD CONSTRAINT extractions_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.ai_runs(run_id);


--
-- Name: graph_edges graph_edges_dst_node_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.graph_edges
    ADD CONSTRAINT graph_edges_dst_node_id_fkey FOREIGN KEY (dst_node_id) REFERENCES public.graph_nodes(node_id);


--
-- Name: graph_edges graph_edges_src_node_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.graph_edges
    ADD CONSTRAINT graph_edges_src_node_id_fkey FOREIGN KEY (src_node_id) REFERENCES public.graph_nodes(node_id);


--
-- Name: reviewer_summaries reviewer_summaries_claim_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.reviewer_summaries
    ADD CONSTRAINT reviewer_summaries_claim_id_fkey FOREIGN KEY (claim_id) REFERENCES public.claims(claim_id);


--
-- Name: reviewer_summaries reviewer_summaries_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.reviewer_summaries
    ADD CONSTRAINT reviewer_summaries_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.ai_runs(run_id);


--
-- Name: reviews reviews_claim_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_claim_id_fkey FOREIGN KEY (claim_id) REFERENCES public.claims(claim_id);


--
-- Name: reviews reviews_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.ai_runs(run_id);


--
-- Name: trace_events trace_events_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.trace_events
    ADD CONSTRAINT trace_events_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.ai_runs(run_id);


--
-- Name: validation_findings validation_findings_claim_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: claimsense
--

ALTER TABLE ONLY public.validation_findings
    ADD CONSTRAINT validation_findings_claim_id_fkey FOREIGN KEY (claim_id) REFERENCES public.claims(claim_id);


--
-- PostgreSQL database dump complete
--

\unrestrict R8O9fZvUcEWTImQIVVBeIfdlgyqGY7VJUOVbEUeQPiXRt9kfMOOCJfzn80H9pvP

