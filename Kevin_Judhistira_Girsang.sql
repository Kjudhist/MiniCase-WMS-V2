--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.5

-- Started on 2025-10-28 01:19:47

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
-- TOC entry 2 (class 3079 OID 41180)
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- TOC entry 4955 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 218 (class 1259 OID 41217)
-- Name: audit_trail; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.audit_trail (
    audit_id uuid DEFAULT gen_random_uuid() NOT NULL,
    event_time timestamp with time zone DEFAULT now() NOT NULL,
    service_name character varying(50) NOT NULL,
    action character varying(100) NOT NULL,
    customer_id uuid,
    email character varying(150),
    status character varying(20) NOT NULL,
    description character varying(1000)
);


ALTER TABLE public.audit_trail OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 41224)
-- Name: customer_answers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_answers (
    customer_answer_id uuid DEFAULT gen_random_uuid() NOT NULL,
    id_customer uuid NOT NULL,
    id_question uuid NOT NULL,
    id_answer uuid NOT NULL
);


ALTER TABLE public.customer_answers OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 41228)
-- Name: mst_answers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_answers (
    answer_id uuid DEFAULT gen_random_uuid() NOT NULL,
    id_question uuid NOT NULL,
    answer_text character varying(300) NOT NULL,
    score_value integer NOT NULL,
    seq integer NOT NULL
);


ALTER TABLE public.mst_answers OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 41232)
-- Name: mst_customer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_customer (
    customer_id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(150) NOT NULL,
    email character varying(150) NOT NULL,
    password_hash character varying(255) NOT NULL,
    nik character varying(32) DEFAULT '-'::character varying NOT NULL,
    address character varying(500) NOT NULL,
    id_risk_profile uuid,
    dob date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    pob character varying(150) DEFAULT '-'::character varying NOT NULL
);


ALTER TABLE public.mst_customer OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 49503)
-- Name: mst_goals; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_goals (
    goal_id uuid DEFAULT gen_random_uuid() NOT NULL,
    id_customer uuid NOT NULL,
    goal_type character varying(50) NOT NULL,
    target_amount numeric(18,2) NOT NULL,
    target_date date,
    id_risk_profile uuid,
    goal_name character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.mst_goals OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 49464)
-- Name: mst_product_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_product_type (
    product_type_id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_type_name character varying(100) NOT NULL,
    id_risk_profile uuid NOT NULL
);


ALTER TABLE public.mst_product_type OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 49475)
-- Name: mst_products; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_products (
    product_id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_name character varying(100) NOT NULL,
    product_type character varying(100) NOT NULL,
    nav_price numeric(18,2) NOT NULL,
    cutoff_time time without time zone DEFAULT '16:00:00'::time without time zone NOT NULL,
    product_type_id uuid,
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.mst_products OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 41241)
-- Name: mst_questionnaires; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_questionnaires (
    question_id uuid DEFAULT gen_random_uuid() NOT NULL,
    question_text character varying(500) NOT NULL,
    seq integer NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE public.mst_questionnaires OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 41248)
-- Name: mst_riskprofiles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_riskprofiles (
    risk_profile_id uuid DEFAULT gen_random_uuid() NOT NULL,
    profile_type character varying(50) NOT NULL,
    score_min integer NOT NULL,
    score_max integer NOT NULL
);


ALTER TABLE public.mst_riskprofiles OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 49488)
-- Name: nav_balance; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nav_balance (
    nav_id uuid DEFAULT gen_random_uuid() NOT NULL,
    id_product uuid NOT NULL,
    nav_price numeric(18,2) NOT NULL,
    nav_date date DEFAULT CURRENT_DATE NOT NULL,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.nav_balance OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 49544)
-- Name: portfolios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.portfolios (
    portfolio_id uuid DEFAULT gen_random_uuid() NOT NULL,
    id_customer uuid NOT NULL,
    id_goal uuid NOT NULL,
    id_product uuid NOT NULL,
    current_unit numeric(18,6) DEFAULT 0 NOT NULL
);


ALTER TABLE public.portfolios OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 49515)
-- Name: transaction; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.transaction (
    transaction_id uuid DEFAULT gen_random_uuid() NOT NULL,
    id_customer uuid NOT NULL,
    id_product uuid NOT NULL,
    id_goal uuid,
    type character varying(20) NOT NULL,
    amount numeric(18,2) NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying,
    nav_date date DEFAULT CURRENT_DATE,
    created_at timestamp with time zone DEFAULT now(),
    settled_units numeric(18,6)
);


ALTER TABLE public.transaction OWNER TO postgres;

--
-- TOC entry 4938 (class 0 OID 41217)
-- Dependencies: 218
-- Data for Name: audit_trail; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.audit_trail (audit_id, event_time, service_name, action, customer_id, email, status, description) FROM stdin;
2a408511-f6bb-4941-bc26-fad5771261db	2025-10-14 06:43:21.770832+07	customer-service	LOGIN_FAILURE	\N	kafka@example.com	FAILURE	Invalid credentials
42e79ebf-b1fb-4f08-9fda-50a4aceaad22	2025-10-14 06:44:48.194331+07	customer-service	REGISTER_SUCCESS	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	Registered
5b709cc3-9c41-4540-922d-daf507fef7f4	2025-10-14 06:48:24.403935+07	customer-service	LOGIN_SUCCESS	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	Login
b235c3c0-4214-4571-8f04-b08e034f3a0e	2025-10-14 06:50:37.951176+07	customer-service	KYC_UPDATED	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	KYC updated
803b6e1a-ba94-4e2d-b576-c996e0ebdc67	2025-10-14 13:36:04.68332+07	customer-service	LOGIN_SUCCESS	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	Login
5b0de8c6-d43d-4be6-b550-77a4cd71b4d6	2025-10-14 14:43:59.241411+07	customer-service	LOGIN_SUCCESS	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	Login
c0f10aa3-7f1d-4d62-b608-52e920b26d7a	2025-10-14 14:44:01.379642+07	customer-service	LOGIN_SUCCESS	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	Login
2684297f-de37-419d-8a52-37deaa2504c7	2025-10-14 14:54:39.013083+07	crp-service	CRP_RESULT_SAVED	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	\N	SUCCESS	CRP results saved
333ca58f-37ef-4984-8cf8-80cefb07e548	2025-10-15 17:43:48.056615+07	customer-service	LOGIN_SUCCESS	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	Login
e16a14c8-95c9-4d56-8a76-7ed7d0994a46	2025-10-15 18:07:27.270991+07	crp-service	CRP_RESULT_SAVED	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	\N	SUCCESS	CRP results saved
6501a519-d518-4549-8ebe-40e5cb27d29b	2025-10-15 18:57:30.957217+07	crp-service	CRP_RESULT_SAVED	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	\N	SUCCESS	CRP results saved
39b7c619-6b47-416f-8ed7-aaf4fdee9479	2025-10-15 21:16:31.813606+07	customer-service	LOGIN_FAILURE	\N	kaka@example.com	FAILURE	Invalid credentials
fe015a48-814d-44fd-ba78-139aa9ff5a30	2025-10-15 21:16:39.832804+07	customer-service	LOGIN_SUCCESS	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	Login
6e5939a9-1d77-4cac-a03e-f74d5e5bf6b9	2025-10-15 21:25:27.342121+07	customer-service	LOGIN_SUCCESS	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	Login
66fda963-a59e-46da-a58a-bdcb55e53bce	2025-10-15 21:52:45.484239+07	customer-service	REGISTER_SUCCESS	cf4aadd3-12f6-47d9-85b2-84b4367f389c	noerhaday17@gmail.com	SUCCESS	Registered
b415dda4-c86e-483b-8505-f2a47788132a	2025-10-15 21:53:43.518827+07	customer-service	LOGIN_SUCCESS	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka@example.com	SUCCESS	Login
7d739279-0112-4a61-add3-5fd873ab4234	2025-10-16 13:49:28.840538+07	customer-service	REGISTER_FAILURE	\N	noerhaday17@gmail.com	FAILURE	Email exists
f2eb44ee-b01e-47f2-a752-c5cf3feb991f	2025-10-16 13:51:29.925161+07	customer-service	REGISTER_FAILURE	\N	noerhaday17@gmail.com	FAILURE	Email exists
8e29a180-6ffb-4896-99bd-43226ae073eb	2025-10-16 13:52:47.662526+07	customer-service	REGISTER_FAILURE	\N	noerhaday17@gmail.com	FAILURE	Email exists
5edcad9e-1b64-4060-b625-a95b3698cc47	2025-10-16 13:54:13.642264+07	customer-service	REGISTER_FAILURE	\N	noerhaday17@gmail.com	FAILURE	Email exists
955180e5-507d-40be-b157-eb519eb4ee30	2025-10-16 13:54:30.075591+07	customer-service	REGISTER_FAILURE	\N	noerhaday17@gmail.com	FAILURE	Email exists
0b425a72-9a73-4286-83a8-6858b4fd0c6e	2025-10-16 13:55:09.513619+07	customer-service	REGISTER_FAILURE	\N	noerhaday17@gmail.com	FAILURE	Email exists
bfa5038c-79d5-4399-940a-be1cdb82d5bb	2025-10-16 14:21:42.38148+07	customer-service	REGISTER_SUCCESS	220dc7bb-9da1-4b22-80e7-789d88958bdf	noerhaday11@gmail.com	SUCCESS	Registered
e8af588d-a9fa-4b21-a4c5-fbe8059d5875	2025-10-16 14:24:50.105792+07	customer-service	LOGIN_SUCCESS	220dc7bb-9da1-4b22-80e7-789d88958bdf	noerhaday11@gmail.com	SUCCESS	Login
ddd98e9f-35d6-4744-817e-f40ffc670230	2025-10-17 03:24:00.579089+07	customer-service	REGISTER_SUCCESS	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	tempurtumia17@gmail.com	SUCCESS	Registered
c1ffc5a1-a4d8-45f9-ae6f-7c273f9b1fab	2025-10-17 03:26:02.859212+07	customer-service	REGISTER_SUCCESS	e164d0af-5e73-4e4c-8415-9aafbb593ae0	tempurtumia11@gmail.com	SUCCESS	Registered
4867b41c-b4d6-4bbe-9308-cc21453ae84e	2025-10-17 03:26:29.060794+07	customer-service	REGISTER_SUCCESS	dd483632-6a1e-4171-8418-cd60bddab7a4	tempurtumia1@gmail.com	SUCCESS	Registered
448d6b48-6f76-4993-ab7f-e8a840f1e497	2025-10-17 03:27:13.793319+07	customer-service	LOGIN_FAILURE	\N	tempurtumila17@gmail.com	FAILURE	Invalid credentials
e6380504-7c37-4ad4-b9d3-c48a689139ba	2025-10-17 03:28:26.673866+07	customer-service	LOGIN_FAILURE	\N	tempurtumila17@gmail.com	FAILURE	Invalid credentials
fbd97257-7545-4c26-a639-2953bad9bad1	2025-10-17 03:28:57.276054+07	customer-service	LOGIN_SUCCESS	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	tempurtumia17@gmail.com	SUCCESS	Login
d6730670-2e86-45dc-991c-561564f470d5	2025-10-17 03:37:08.680726+07	crp-service	CRP_RESULT_SAVED	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	\N	SUCCESS	CRP results saved
a4363fc4-18fd-4a3e-bcd6-29cd6c4589e3	2025-10-17 10:36:57.326937+07	customer-service	REGISTER_SUCCESS	f6151a3a-acef-48d7-91e9-3b2727c0f1ef	tempurtumi1@gmail.com	SUCCESS	Registered
64b39511-3bef-491c-af62-f9b032197595	2025-10-17 10:37:56.43579+07	customer-service	REGISTER_FAILURE	\N	tempurtumi1@gmail.com	FAILURE	Email exists
5f4bd1fb-0264-40c6-b6a2-fa7e9fc3fbf2	2025-10-17 10:47:14.937635+07	customer-service	REGISTER_FAILURE	\N	tempurtumi1@gmail.com	FAILURE	Email already exists
27a70f8b-dff1-4020-8fd7-973332933817	2025-10-17 10:52:01.149123+07	customer-service	REGISTER_SUCCESS	cddaf611-6dfd-493e-9ae8-b9094741e042	tempurtumi1aaaa@gmail.com	SUCCESS	Registered
13f4ec82-4e63-4a94-973f-b976009c22b2	2025-10-17 10:52:08.47671+07	customer-service	REGISTER_FAILURE	\N	tempurtumi1aaaa@gmail.com	FAILURE	Email already exists
0bd7fc4f-44df-4351-8d59-ba6c488ed5e2	2025-10-17 11:14:29.451718+07	customer-service	REGISTER_SUCCESS	9cb75f81-93ee-4f58-8af3-80028aba9909	tempurtumila@gmail.com	SUCCESS	Registered
02c0f9ca-c6f6-4e59-886e-c0548f2f9fd7	2025-10-17 11:15:09.435991+07	customer-service	REGISTER_FAILURE	\N	tempurtumila@gmail.com	FAILURE	Email already exists
3e3a426d-0cc1-4015-b331-ee8421d39948	2025-10-17 11:16:17.689923+07	customer-service	REGISTER_FAILURE	\N	tempurtumila@gmail.com	FAILURE	Email already exists
6282736e-6caa-48d6-913d-cb6abb0ff5e1	2025-10-17 11:16:28.278966+07	customer-service	REGISTER_SUCCESS	cc480e69-0078-42f0-a6ff-985cb906acf9	tempurtumilaa@gmail.com	SUCCESS	Registered
e5a1ce8c-3e16-4078-99c7-cf7cbc2ba0cd	2025-10-17 11:17:58.709345+07	customer-service	REGISTER_SUCCESS	f09e64a3-ca0b-4b41-8257-45c00e4d59e7	tempurtumilaa@gmail.com	SUCCESS	Registered
44c6fb99-97e5-495b-9996-48e511b3c441	2025-10-17 11:24:33.269404+07	customer-service	REGISTER_SUCCESS	471b9a62-1a9f-4411-a2da-af5ed1045b26	tempurtumila@gmail.com	SUCCESS	Registered
d5619495-b49a-4a39-8d1c-50613a4fb3d1	2025-10-17 11:24:40.521182+07	customer-service	REGISTER_FAILURE	\N	tempurtumila@gmail.com	FAILURE	Email already exists
4505f0c0-44bf-4d54-95b6-f454a931db5c	2025-10-17 11:24:58.146664+07	customer-service	REGISTER_SUCCESS	978ac684-31ba-4d28-a4fd-1eb696694afa	tempurtumilaxx@gmail.com	SUCCESS	Registered
91993a66-f01f-4693-955f-83e35f8fe7f6	2025-10-17 11:26:52.835541+07	customer-service	REGISTER_FAILURE	\N	tempurtumilaxx@gmail.com	FAILURE	Email already exists
c2ebc466-4cad-4b11-91a3-569383928b9a	2025-10-17 11:31:06.019712+07	customer-service	LOGIN_SUCCESS	978ac684-31ba-4d28-a4fd-1eb696694afa	tempurtumilaxx@gmail.com	SUCCESS	Login
1b869e8b-a7c1-419c-b31c-74d513c06a2e	2025-10-17 11:31:50.92016+07	customer-service	LOGIN_FAILURE	\N	tempurtumilaxx@gmail.com	FAILURE	Invalid credentials
1aa80eba-b80e-4bf7-b4fe-25f9ed3afb92	2025-10-17 11:32:29.923579+07	customer-service	LOGIN_FAILURE	\N	tempurtumilaxxxx@gmail.com	FAILURE	Invalid credentials
38e4aa23-aba8-4878-9d7f-320045eb4652	2025-10-17 11:32:38.935212+07	customer-service	LOGIN_SUCCESS	978ac684-31ba-4d28-a4fd-1eb696694afa	tempurtumilaxx@gmail.com	SUCCESS	Login
f5389283-fdc9-4572-b73a-fafaf5c6de74	2025-10-17 11:50:29.537265+07	customer-service	KYC_UPDATED	978ac684-31ba-4d28-a4fd-1eb696694afa	tempurtumilaxx@gmail.com	SUCCESS	KYC updated
11d74cf1-090f-437b-a47d-607bf5ffb3d3	2025-10-17 11:52:45.331539+07	customer-service	KYC_UPDATED	978ac684-31ba-4d28-a4fd-1eb696694afa	tempurtumilaxx@gmail.com	SUCCESS	KYC updated
26ee9a18-c6e3-495a-a6e9-1685010d4f93	2025-10-17 11:54:34.826768+07	customer-service	KYC_UPDATED	978ac684-31ba-4d28-a4fd-1eb696694afa	tempurtumilaxx@gmail.com	SUCCESS	KYC updated
918f82d7-af74-48c5-af70-274ebf900ce7	2025-10-17 11:54:45.059739+07	customer-service	KYC_UPDATED	978ac684-31ba-4d28-a4fd-1eb696694afa	tempurtumilaxx@gmail.com	SUCCESS	KYC updated
b0ba0bd7-c58c-4453-9a97-d377644107f3	2025-10-17 12:02:40.916996+07	crp-service	CRP_RESULT_SAVED	978ac684-31ba-4d28-a4fd-1eb696694afa	\N	SUCCESS	CRP results saved
cc227d36-fefd-496d-aed4-c177a33a492b	2025-10-17 12:26:29.846297+07	crp-service	CRP_RESULT_SAVED	978ac684-31ba-4d28-a4fd-1eb696694afa	\N	SUCCESS	CRP results saved
1ee48d3d-44e1-4d24-9e6b-f4a36275ff52	2025-10-17 12:30:36.360645+07	crp-service	CRP_RESULT_SAVED	978ac684-31ba-4d28-a4fd-1eb696694afa	\N	SUCCESS	CRP results saved
a45fc45a-568b-4434-9169-e044ac62cfea	2025-10-17 12:33:23.865897+07	crp-service	CRP_RESULT_SAVED	978ac684-31ba-4d28-a4fd-1eb696694afa	\N	SUCCESS	CRP results saved
55e6802b-948b-49d4-8f45-b98ef683bbfa	2025-10-21 12:12:17.778563+07	customer-service	REGISTER_SUCCESS	389956b3-7fd2-4e04-91ed-ec8a65691e52	testbang12345@gmail.com	SUCCESS	Registered
c185d12f-9f8c-4e35-b007-d3fc6f008306	2025-10-21 12:18:57.656601+07	customer-service	REGISTER_FAILURE	\N	testbang12345@gmail.com	FAILURE	Email already exists
0873e0a7-d7c4-46da-bfee-d4c160303b81	2025-10-21 12:28:28.357319+07	customer-service	REGISTER_SUCCESS	1cd15821-f7bb-4668-b5e3-b8d1168f8d32	testbang12345@gmail.com	SUCCESS	Registered
a318dfa5-47ce-479e-9428-3d0df09afe8e	2025-10-21 12:30:44.294681+07	customer-service	REGISTER_SUCCESS	5b77788f-11f8-4e5a-88e1-56d68f9927d1	testbang12345@gmail.com	SUCCESS	Registered
fc9b78a6-3527-41dd-b4b5-12771b762579	2025-10-21 12:44:16.360929+07	customer-service	REGISTER_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Registered
04a91e48-972d-46f0-b5f9-d9708c97c640	2025-10-21 12:44:24.36068+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
fd3401dc-64fc-4207-9444-4ab395fbee94	2025-10-21 12:44:26.699969+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
e387dced-7edd-46d4-bad8-e9f4a55277f5	2025-10-21 12:44:28.019903+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
53d54e12-2bbf-4326-a6ac-1e87a97a4003	2025-10-21 12:57:35.621853+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
eabbc726-a16d-4c3c-b057-1860ecd98379	2025-10-21 12:58:39.394019+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
3933289e-8423-4c6a-8c78-553f5c839c97	2025-10-21 13:01:13.034156+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
831e5398-f1e2-4faa-84a6-ff1afecf8346	2025-10-21 13:13:38.768348+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
f57f6e05-37ad-49dc-a931-dcb78c0389c3	2025-10-21 13:17:20.580877+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
8d03ec3a-d962-4aeb-bb00-f2ef2f19a4e9	2025-10-21 13:24:52.26962+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
7eb50a82-24de-4383-8bae-30de92407134	2025-10-21 13:26:28.02654+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
3c0d18ee-7627-496d-91ce-b4f3515fc9fa	2025-10-21 13:26:29.812643+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
b875cb8f-3d4a-4a46-a7b2-276224b76f83	2025-10-21 13:26:30.387493+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
5a8a1f13-542a-43cb-9b84-09b158ce915f	2025-10-21 13:26:30.922442+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
7d489fb8-b12e-4889-9bcb-58d634cdfde5	2025-10-21 13:26:31.397466+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
a5ee15ff-2011-4daf-a279-7e652dead5c5	2025-10-21 13:26:31.858353+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
a047eb7c-bd02-4ccf-89d2-8b374bc0c4ff	2025-10-21 13:26:32.344292+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
105bb3c1-2dea-4f2a-96ce-36dacf5cf407	2025-10-21 13:26:33.233503+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
6487df06-2d06-4f2c-871d-ac5a31129b34	2025-10-21 13:26:33.478271+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
dc8e85df-eada-4a70-b61b-e09cca7b6942	2025-10-21 13:26:33.917609+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
e98daa23-a8e1-4f12-9242-5fa52e23537b	2025-10-21 13:33:30.274112+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
a19c63ad-d71b-437e-9f64-80278a5ef0a3	2025-10-21 13:33:31.286302+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
ec9b8f01-e6e7-44fa-aec0-23f198c5d85e	2025-10-21 13:33:31.888698+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
0bfdc135-9355-4e79-8963-f6427c0b0188	2025-10-21 13:33:32.410856+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
2710b58c-663a-4179-8195-67f30833d6e5	2025-10-21 13:33:32.984049+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
65393045-ffa8-40de-9d38-6bab2b3c27d7	2025-10-21 13:33:44.034924+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
d43ab318-7d4a-4904-86bb-0956de423f09	2025-10-21 13:37:41.881842+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
54ecdd5c-1a77-4bfe-9fb6-2de3506be972	2025-10-21 13:38:40.247593+07	customer-service	KYC_UPDATED	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	KYC updated
399b5075-0c17-451a-a159-6149ad4579d6	2025-10-21 13:42:39.051529+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
85b6977f-31f5-4905-bd3e-32670ac25f10	2025-10-21 14:20:40.577494+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
7ed47d49-e1a3-434c-abb3-b5fcbfd1616a	2025-10-21 14:23:16.694547+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
b6098af9-323d-43b4-ad55-044d7d5af8ce	2025-10-21 14:32:26.697051+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
9ece1d16-38a2-4643-97dc-38b1b7b832b6	2025-10-21 14:42:31.561063+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
91c161b3-03c6-4d1f-9b71-b7ee1748965a	2025-10-21 14:49:33.310598+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
9d6ea284-2a34-4250-8815-6fa8ee4642f0	2025-10-21 14:49:45.257601+07	customer-service	LOGIN_SUCCESS	2f3b8be0-2303-4227-8d7d-c404fd134c38	kevin@gmail.com	SUCCESS	Login
a1a5116a-a4a8-4fa9-8b4e-97f671dbe611	2025-10-21 14:57:24.285685+07	customer-service	REGISTER_SUCCESS	368f6d2f-5144-4268-adc7-4dd49897782b	kevin@gmail.com	SUCCESS	Registered
bb8844ff-698f-4c53-a546-db63ce1757c5	2025-10-21 14:58:41.239506+07	customer-service	LOGIN_SUCCESS	368f6d2f-5144-4268-adc7-4dd49897782b	kevin@gmail.com	SUCCESS	Login
b2d7ab37-b2a7-46a8-887e-e0bff4f19cf5	2025-10-21 14:59:01.12679+07	customer-service	KYC_UPDATED	368f6d2f-5144-4268-adc7-4dd49897782b	kevin@gmail.com	SUCCESS	KYC updated
542f56b6-3a6d-4403-a14a-3fc4ba11ad9a	2025-10-21 15:03:05.110758+07	customer-service	REGISTER_FAILURE	\N	kevin@gmail.com	FAILURE	Email already exists
009c08a1-376e-4a1f-9806-5c27dd136957	2025-10-21 15:03:39.676921+07	customer-service	REGISTER_SUCCESS	6f43b130-18b0-46db-acea-4db86f5c102c	kevin@gmail.com	SUCCESS	Registered
f32f8447-ca1c-4d68-8684-c760116326a7	2025-10-21 15:06:44.663344+07	customer-service	REGISTER_SUCCESS	de4cf934-e62a-4d33-b76a-ea7f2af39b9f	kevin@gmail.com	SUCCESS	Registered
139a5b58-b183-40bb-8115-c6f18882170c	2025-10-21 15:06:47.572929+07	customer-service	LOGIN_SUCCESS	de4cf934-e62a-4d33-b76a-ea7f2af39b9f	kevin@gmail.com	SUCCESS	Login
aa2d795e-746f-438c-8f48-dd7ad16fa99f	2025-10-21 15:07:38.423232+07	customer-service	KYC_UPDATED	de4cf934-e62a-4d33-b76a-ea7f2af39b9f	kevin@gmail.com	SUCCESS	KYC updated
1f0fcf6c-4986-4223-b7ce-53bb109a7f0a	2025-10-21 15:21:20.79172+07	customer-service	REGISTER_SUCCESS	d8b1fc72-8506-45ea-abfa-815a3aa146c0	kevin@gmail.com	SUCCESS	Registered
2ca89988-d817-40f6-9c08-f95d5e95085f	2025-10-21 15:21:28.357342+07	customer-service	LOGIN_SUCCESS	d8b1fc72-8506-45ea-abfa-815a3aa146c0	kevin@gmail.com	SUCCESS	Login
95c2439c-297b-4c94-8c34-45edd82e28f3	2025-10-21 15:23:16.361473+07	customer-service	KYC_UPDATED	d8b1fc72-8506-45ea-abfa-815a3aa146c0	kevin@gmail.com	SUCCESS	KYC updated
bb13db1f-2eb8-4369-be38-336f18f9e1da	2025-10-21 15:23:16.822178+07	crp-service	CRP_RESULT_SAVED	d8b1fc72-8506-45ea-abfa-815a3aa146c0	\N	SUCCESS	CRP results saved
939524d3-9abc-42ad-8a6a-121c7d0675be	2025-10-21 15:30:31.151824+07	customer-service	REGISTER_SUCCESS	44e72d99-2df1-4437-8d27-bb9bed5f1593	kevin@gmail.com	SUCCESS	Registered
3f416573-953c-4fb0-bf3a-b67568988ee1	2025-10-21 15:30:37.364671+07	customer-service	LOGIN_SUCCESS	44e72d99-2df1-4437-8d27-bb9bed5f1593	kevin@gmail.com	SUCCESS	Login
5f14ed65-fea4-4ae9-9bb8-c284e36f1aca	2025-10-21 15:31:47.209657+07	customer-service	LOGIN_SUCCESS	44e72d99-2df1-4437-8d27-bb9bed5f1593	kevin@gmail.com	SUCCESS	Login
77d3e05e-1b1d-4675-8e71-15047287ed8e	2025-10-21 15:33:44.323016+07	customer-service	KYC_UPDATED	44e72d99-2df1-4437-8d27-bb9bed5f1593	kevin@gmail.com	SUCCESS	KYC updated
42653628-98ca-4ff6-ab7a-83c43a887fb7	2025-10-21 15:33:44.491203+07	crp-service	CRP_RESULT_SAVED	44e72d99-2df1-4437-8d27-bb9bed5f1593	\N	SUCCESS	CRP results saved
9d31fa5d-eeab-4b99-a572-d38d87ce719b	2025-10-21 15:38:15.975112+07	customer-service	LOGIN_SUCCESS	44e72d99-2df1-4437-8d27-bb9bed5f1593	kevin@gmail.com	SUCCESS	Login
d7da3bf7-5b2c-49a6-9e85-4d43d03e1d81	2025-10-21 15:39:08.014136+07	customer-service	LOGIN_SUCCESS	44e72d99-2df1-4437-8d27-bb9bed5f1593	kevin@gmail.com	SUCCESS	Login
a7381951-f58a-4afd-9204-95c016a0acaf	2025-10-21 20:04:55.484201+07	customer-service	LOGIN_FAILURE	\N	kevin@gmail.com	FAILURE	Invalid credentials
f938c07a-b7ef-4dfe-a9af-05b55bd70929	2025-10-21 21:09:52.61374+07	customer-service	REGISTER_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Registered
91e0369d-276d-479f-af98-bd15341f54e7	2025-10-21 21:10:14.671915+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
5c65d6ec-353a-4675-bcd4-7b7aaaa0bcac	2025-10-21 21:11:19.790809+07	customer-service	KYC_UPDATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	KYC updated
f014c04b-3e02-4981-93b6-d144b3618b4f	2025-10-21 21:11:20.205016+07	crp-service	CRP_RESULT_SAVED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	\N	SUCCESS	CRP results saved
84c25248-1521-4a87-995a-075e51851682	2025-10-21 21:22:47.549097+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
f3a0e881-21ce-49e4-9f60-6cf866fb9116	2025-10-21 21:29:50.923551+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
0d61140c-d9c4-47e6-af82-85afd28b92b8	2025-10-22 04:41:35.708034+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
fd5601b4-4cce-4ecc-b464-6fdb607dac7e	2025-10-22 19:40:19.533481+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeSafe Pasar Uang' on 2025-10-22: oldPrice=10000.00 → newPrice=10222.15
7092c43a-1522-48f0-99b0-cbc48fc7a50a	2025-10-22 19:40:21.788825+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeBalance Campuran' on 2025-10-22: oldPrice=10000.00 → newPrice=10250.95
d47b2d06-ff86-43ef-bd45-6c4eac0a493f	2025-10-22 19:40:21.799611+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeMax Saham' on 2025-10-22: oldPrice=10000.00 → newPrice=10454.91
d9885384-10a8-46a2-8f03-32c3a2b0efd5	2025-10-22 19:49:32.086083+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeSafe Pasar Uang' on 2025-10-22: oldPrice=10222.15 → newPrice=10352.46
11c226d4-8857-436b-9f35-60bffb79d692	2025-10-22 19:49:32.109085+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeBalance Campuran' on 2025-10-22: oldPrice=10250.95 → newPrice=10202.35
380265d1-c484-4436-8063-a73584ada930	2025-10-22 19:49:32.116685+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeMax Saham' on 2025-10-22: oldPrice=10454.91 → newPrice=10084.39
417fc8c7-b3f3-44ad-a736-f9359413270d	2025-10-23 12:58:40.127822+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
01d4b367-a13c-4636-b88b-7ed728a95ca3	2025-10-23 17:00:17.962328+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeSafe Pasar Uang' on 2025-10-23: oldPrice=10082.88 → newPrice=10185.45
1ba28a29-a805-4c3d-8579-362a7ff11982	2025-10-23 17:00:24.593685+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeBalance Campuran' on 2025-10-23: oldPrice=10154.09 → newPrice=10586.26
44a9c555-a347-4e8a-8771-d0bccadd5148	2025-10-23 17:00:24.601388+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeMax Saham' on 2025-10-23: oldPrice=9173.87 → newPrice=9169.98
1d39c90b-cba9-42b0-9a3e-b500b4f63368	2025-10-23 18:35:44.10431+07	transaction-service	TRANSACTION_SETTLED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	\N	SUCCESS	Settled tx=f260adc3-36a0-4051-8c85-df078ece9575 units=49.089633 nav=10185.45 date=2025-10-23
bba0650c-6434-4ead-9fd8-d27b05b65c81	2025-10-23 18:35:45.963+07	transaction-service	TRANSACTION_SETTLED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	\N	SUCCESS	Settled tx=08257727-b70b-4fe9-8e53-77822c27c3b0 units=94.462067 nav=10586.26 date=2025-10-23
257ca5f4-35ab-4f61-b61b-2ae953d34fd4	2025-10-23 19:35:02.812401+07	customer-service	LOGIN_FAILURE	\N	kevin@gmail.com	FAILURE	Invalid credentials
a989ce46-5ecf-4e45-a032-f2b1d2d4be64	2025-10-23 19:35:17.509007+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
b0d559e2-88ab-4f31-860b-4d627e9cc763	2025-10-23 19:55:38.587241+07	customer-service	REGISTER_FAILURE	\N	kevin@gmail.com	FAILURE	Email already exists
02d5a3c7-8d13-4813-942b-03f5d870a590	2025-10-23 19:56:07.629898+07	customer-service	REGISTER_SUCCESS	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Registered
d42cfdbe-922f-4229-8a68-89f3c7782132	2025-10-23 19:56:23.696989+07	customer-service	LOGIN_SUCCESS	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Login
8a45cf41-5b50-41fc-87ca-e5f1a3389ba6	2025-10-23 19:58:50.876336+07	customer-service	KYC_UPDATED	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	KYC updated
1026dc88-6efc-4124-95cc-afdba40f4599	2025-10-23 19:59:01.584841+07	crp-service	CRP_RESULT_SAVED	aa7d3bff-f746-4347-8380-d90232d66a7c	\N	SUCCESS	CRP results saved
d3dcef68-72e4-4535-85fd-c9bff3d9d3b1	2025-10-23 20:52:18.650686+07	customer-service	LOGIN_SUCCESS	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Login
ad61567f-59c3-4832-b924-88568a7048a6	2025-10-23 20:52:45.902992+07	goals-service	GOAL_CREATED	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Retirement goal created
6e3c5f5c-0f50-4bc6-abf3-fe0cce977c38	2025-10-23 20:52:44.080801+07	goals-service	GOAL_CREATED	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Retirement goal created
af53afa7-b7c3-489f-99a0-3ea63a4f568c	2025-10-23 20:52:46.529988+07	goals-service	GOAL_CREATED	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Retirement goal created
b2be570f-7dc3-4786-a0ce-9ffec57ca8e1	2025-10-23 20:52:46.705712+07	goals-service	GOAL_CREATED	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Retirement goal created
77f09f10-c10e-410e-908b-a3d57de30988	2025-10-23 20:52:46.829677+07	goals-service	GOAL_CREATED	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Retirement goal created
e5dcf46f-b2f9-4113-bd5f-d0d16ae7d3e7	2025-10-23 20:52:46.935518+07	goals-service	GOAL_CREATED	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Retirement goal created
fd0d52b3-6470-488c-9b39-5933ab8e13b3	2025-10-23 20:54:20.580729+07	customer-service	LOGIN_SUCCESS	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Login
969a9743-588c-4979-b7b4-0904833862fb	2025-10-23 20:56:00.930702+07	goals-service	GOAL_CREATED	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Retirement goal created
6c110bdb-462b-4876-9c72-d63a6f0f0d80	2025-10-23 21:24:03.02283+07	goals-service	GOAL_CREATED	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Retirement goal created
fd839cd5-7d52-4869-9f92-82538fc0cd24	2025-10-23 21:35:46.656658+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
8c84e742-be30-4b6c-9ef9-ad50f4014add	2025-10-23 23:59:06.553497+07	customer-service	LOGIN_SUCCESS	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Login
4441496c-fa1a-46c6-b048-9d4410b4a9de	2025-10-27 13:29:43.603321+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
5175d045-dfbb-486b-99ab-ed93cb7c3618	2025-10-27 13:32:05.028204+07	goals-service	GOAL_CREATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Goal created
71d7d24c-7e98-4422-b9c6-d5fd2ed606ad	2025-10-27 13:32:06.256595+07	goals-service	GOAL_CREATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Goal created
2d3e62b1-b203-45c1-9704-8f73a1491342	2025-10-27 13:40:58.784014+07	customer-service	LOGIN_SUCCESS	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Login
8fbd16be-8256-4aee-8ca6-ae76cd286c9f	2025-10-27 15:40:13.191146+07	transaction-service	TRANSACTION_CREATE	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	\N	SUCCESS	BUY 714b5fd7-f471-400b-b2b8-80e1f330d86f Amount=1000000.00 NAV=8864.5100
40f40373-8380-488a-81e0-875e5e8a27a0	2025-10-27 15:52:46.11971+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
9a4028ba-ceeb-499f-a6ba-08261bbc6b6f	2025-10-27 16:00:03.20737+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
e934c9a5-1186-4cd6-a503-fe25c99efb6b	2025-10-27 16:55:38.105963+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
6998643f-0ee5-4c7a-935c-c0742c180d83	2025-10-27 17:00:54.274851+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
47c4d347-5ba4-435d-aca9-236305bc48b5	2025-10-27 17:01:51.45465+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeSafe Pasar Uang' on 2025-10-27: oldPrice=9914.57 → newPrice=10222.82
4da65c2a-fc6f-4ddc-a90d-44fcde4b9231	2025-10-27 17:01:52.742484+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeBalance Campuran' on 2025-10-27: oldPrice=10302.65 → newPrice=10726.35
621b8b7f-2f7c-45cb-bcd2-7ca3842a585b	2025-10-27 17:01:52.747565+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeMax Saham' on 2025-10-27: oldPrice=8864.51 → newPrice=8855.87
4bc7a282-2e42-4c29-8f62-a2adfc166fa6	2025-10-27 17:42:21.226042+07	goals-service	GOAL_CREATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Goal created
06927cbc-4635-40ff-9627-f8a6d8ff8fe3	2025-10-27 17:43:32.161741+07	goals-service	GOAL_CREATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Goal created
7d96e9a0-fff6-48d6-9d72-0a59c9faf531	2025-10-27 22:16:31.329125+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
f06ef2f9-60c8-48fa-bf49-bc4e88dc7859	2025-10-27 22:28:49.152396+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
5d7ae9b4-3bb2-4990-8dd6-76205e49bd9c	2025-10-27 22:30:29.832429+07	customer-service	REGISTER_SUCCESS	7711d479-59b8-4262-99a3-4f7dd828d83e	Lula@gmail.com	SUCCESS	Registered
55e34f11-c15d-467e-88c2-048abe3651a0	2025-10-27 22:32:34.234418+07	customer-service	REGISTER_SUCCESS	f06791b1-96c4-4935-a84d-5dbc674c3925	Kola@gmail.com	SUCCESS	Registered
0f79afd3-6a0f-42db-8dd2-52e6d8d9fa9b	2025-10-27 22:33:08.917015+07	customer-service	LOGIN_SUCCESS	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Login
603cc742-63d2-4d04-8abd-ce16e4e06e6a	2025-10-27 22:33:39.747049+07	customer-service	LOGIN_SUCCESS	aa7d3bff-f746-4347-8380-d90232d66a7c	Hana@gmail.com	SUCCESS	Login
fc35fc1b-94dc-46ef-9af5-59c03ebb135c	2025-10-27 22:34:00.971572+07	customer-service	LOGIN_SUCCESS	7711d479-59b8-4262-99a3-4f7dd828d83e	Lula@gmail.com	SUCCESS	Login
d6604847-8924-4f32-86f5-4e11526e3f9b	2025-10-27 22:35:32.365079+07	customer-service	LOGIN_SUCCESS	7711d479-59b8-4262-99a3-4f7dd828d83e	Lula@gmail.com	SUCCESS	Login
2323fdc9-abe2-44e4-b65b-4f800c7730c4	2025-10-27 22:40:48.066626+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
0cc7a950-fac1-4441-b666-b63a149e1729	2025-10-27 22:44:57.28143+07	goals-service	GOAL_CREATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Goal created
4b4da961-5503-499c-a97f-2da74f3341f2	2025-10-27 22:46:59.932819+07	transaction-service	TRANSACTION_CREATE	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	\N	SUCCESS	BUY 54ee307d-3ed2-42c5-a6ce-78d043c63cfd Amount=500000.00 NAV=8855.8700
42b4ecbf-f4c3-4307-807a-0e10f125ebc7	2025-10-27 22:52:15.03241+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeCash Likuid' on 2025-10-27: oldPrice=10189.44 → newPrice=10676.22
85fc6be2-3061-4fc3-870c-498a6ab2c17c	2025-10-27 22:52:15.271605+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeePrime Dana Lancar' on 2025-10-27: oldPrice=10275.91 → newPrice=9781.23
5aaebe2f-22b8-4b88-bf76-3ddcc96df74e	2025-10-27 22:52:15.277306+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeFlex Campuran Seimbang' on 2025-10-27: oldPrice=10842.77 → newPrice=11378.14
ae92f28f-5abc-420f-9904-0d66f059ef8a	2025-10-27 22:52:15.287391+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeSmart Campuran Dinamis' on 2025-10-27: oldPrice=10675.42 → newPrice=10327.43
5487d3c4-3def-4969-a8cc-cf3f2df7aabf	2025-10-27 22:52:15.299069+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeGrow Saham Unggulan' on 2025-10-27: oldPrice=8898.64 → newPrice=9288.22
898cc34f-de5d-4522-9390-6cbf4d006bdf	2025-10-27 22:52:15.308544+07	transaction-service	NAV_UPDATE	\N	\N	SUCCESS	NAV updated for product 'WeeFocus Saham Progresif' on 2025-10-27: oldPrice=8795.33 → newPrice=9095.07
d8ee9d3d-5b14-4920-be4e-230f8711999e	2025-10-27 22:54:39.745902+07	transaction-service	TRANSACTION_SETTLED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	\N	SUCCESS	Settled tx=54ee307d-3ed2-42c5-a6ce-78d043c63cfd units=56.459727 nav=8855.87 date=2025-10-27
fc9e2967-0512-4f9d-ac9a-24d1b750c97d	2025-10-27 22:55:19.015379+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
c6a60f2b-c362-4d0a-afe1-fa11458b49ff	2025-10-27 23:11:04.747399+07	transaction-service	TRANSACTION_SETTLED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	\N	SUCCESS	Settled tx=54ee307d-3ed2-42c5-a6ce-78d043c63cfd units=56.459727 nav=8855.87 date=2025-10-27
1629afdb-4fe1-4e36-9461-f885c6376f35	2025-10-27 23:13:17.719328+07	transaction-service	TRANSACTION_SETTLED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	\N	SUCCESS	Settled tx=54ee307d-3ed2-42c5-a6ce-78d043c63cfd units=56.459727 nav=8855.87 date=2025-10-27
6e34a979-e891-48ad-b4fc-d6715f900dbd	2025-10-27 23:20:17.67868+07	customer-service	LOGIN_SUCCESS	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Login
3f2dd05b-34f6-4417-86d0-b7e141819adf	2025-10-27 23:59:22.391213+07	goals-service	GOAL_UPDATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Goal RETIREMENT updated
abf08d6e-2d87-45bf-91e6-74b4bcbfc40e	2025-10-28 00:00:40.767254+07	goals-service	GOAL_UPDATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Goal OTHER updated
df5c5c94-7f6e-4492-b5c7-d7a41cd63613	2025-10-28 00:03:31.916442+07	goals-service	GOAL_UPDATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Goal OTHER updated
4b5da9d9-e5d0-4416-9c6b-8b00bf187621	2025-10-28 00:06:26.7902+07	goals-service	GOAL_UPDATED	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	kevin@gmail.com	SUCCESS	Goal OTHER updated
51123c1d-39e3-4c9f-b0dd-477d9b2d497e	2025-10-28 00:35:50.945184+07	customer-service	LOGIN_SUCCESS	7711d479-59b8-4262-99a3-4f7dd828d83e	Lula@gmail.com	SUCCESS	Login
d4b5f849-2c56-4ca9-912e-1e29954ff6e2	2025-10-28 00:37:05.795279+07	customer-service	LOGIN_SUCCESS	7711d479-59b8-4262-99a3-4f7dd828d83e	Lula@gmail.com	SUCCESS	Login
94a902c2-d6c1-444f-afa5-0e5a13d140ad	2025-10-28 00:40:18.60748+07	customer-service	LOGIN_SUCCESS	7711d479-59b8-4262-99a3-4f7dd828d83e	Lula@gmail.com	SUCCESS	Login
709ed764-5c78-4f0c-b953-d284027f2c98	2025-10-28 00:41:27.114016+07	customer-service	KYC_UPDATED	7711d479-59b8-4262-99a3-4f7dd828d83e	Lula@gmail.com	SUCCESS	KYC updated
ee44b92a-9fcb-49e0-8595-18d39c2158e2	2025-10-28 00:41:28.428032+07	crp-service	CRP_RESULT_SAVED	7711d479-59b8-4262-99a3-4f7dd828d83e	\N	SUCCESS	CRP results saved
15d1089b-3eea-4d53-af0e-41f49825115e	2025-10-28 00:44:11.439642+07	customer-service	LOGIN_SUCCESS	7711d479-59b8-4262-99a3-4f7dd828d83e	Lula@gmail.com	SUCCESS	Login
75df04ea-9cfb-4ac2-8e4e-7891765ab50c	2025-10-28 00:45:11.197013+07	goals-service	GOAL_CREATED	7711d479-59b8-4262-99a3-4f7dd828d83e	Lula@gmail.com	SUCCESS	Retirement goal created
\.


--
-- TOC entry 4939 (class 0 OID 41224)
-- Dependencies: 219
-- Data for Name: customer_answers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_answers (customer_answer_id, id_customer, id_question, id_answer) FROM stdin;
9c1403de-675c-4c40-8e95-ec94b138911b	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	10b92388-cf27-4439-8e1a-5aeaf6f10898	a032dd8d-b303-447a-882f-a887e15ed040
f9e769d5-8fa1-46c4-8df6-e899a72d09f1	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	4bf250af-2e55-49ff-aad5-06459a68c255	e4db74cf-94f8-4c0d-8b01-b7721cc4929a
9e4c6e6e-6db6-4d61-a794-4efdd0b45505	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	ae1a49a7-47c4-4a59-9529-195c44db47d0	8d225b5c-b6cb-4ccb-b136-8892375678f6
15b71439-fa2d-484e-973e-343dc28c640c	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
dbcfd5c6-3415-4b7a-8661-56d88d1c7095	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	7b8357e2-0010-4f37-b9b0-eb35e61672bb
9474fbef-a39f-48b5-b443-73c9d0bdcd20	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	dcd4576b-4014-494b-b86c-9189a47c36ce	fdfb1c88-3da7-4e46-b417-37adf821cd69
1f3f5865-999a-4ca6-9b33-f88f4a5a8d3f	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	ebba767f-625b-4397-b994-2283ff1644c2
c4babb6f-5451-4d2d-b324-20f5867235b2	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
b6b1b205-1dc6-42bc-8df6-63a3fcf03194	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	99615ff3-49dc-4740-a20f-d09b242f2369	ca4abea5-e715-4963-a4e5-8e367f4392c8
7ddb04de-b41e-4351-8a09-a43795edd23c	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
53eaff66-eea8-471f-87ab-0b694db92060	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	10b92388-cf27-4439-8e1a-5aeaf6f10898	a032dd8d-b303-447a-882f-a887e15ed040
ea300dcf-0edf-4744-a526-5c5f61f5c1bf	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	4bf250af-2e55-49ff-aad5-06459a68c255	e4db74cf-94f8-4c0d-8b01-b7721cc4929a
76e975cd-4ca5-4079-a648-28368b21d850	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	ae1a49a7-47c4-4a59-9529-195c44db47d0	8d225b5c-b6cb-4ccb-b136-8892375678f6
93fec0a5-5b12-4b17-bf33-c5619f1035e1	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
7c6f17f3-c363-40f1-ad34-1de1be7d9b5c	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	7b8357e2-0010-4f37-b9b0-eb35e61672bb
8384e72a-48ee-4507-85b6-53f46d9dc799	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	dcd4576b-4014-494b-b86c-9189a47c36ce	fdfb1c88-3da7-4e46-b417-37adf821cd69
7d51ff0e-c62e-47f3-a8f4-a221da688d95	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	ebba767f-625b-4397-b994-2283ff1644c2
a6fbe094-e150-46fd-9c4a-dca286c526af	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
6f07554a-c0a5-4059-8f59-c4d822c8c778	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	99615ff3-49dc-4740-a20f-d09b242f2369	ca4abea5-e715-4963-a4e5-8e367f4392c8
67bd63a7-67ea-4162-8bf5-116907979936	d8930f7a-b5f0-4bf3-b5b2-147881104ff2	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
11008ea5-af6c-42d7-bdd4-fc1cb1d6db6f	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	10b92388-cf27-4439-8e1a-5aeaf6f10898	a032dd8d-b303-447a-882f-a887e15ed040
9318f7b4-adc8-40bd-b8f7-ac05892331d2	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	4bf250af-2e55-49ff-aad5-06459a68c255	e4db74cf-94f8-4c0d-8b01-b7721cc4929a
0c67d97a-f5de-41c3-a46d-030435885cfd	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	ae1a49a7-47c4-4a59-9529-195c44db47d0	8d225b5c-b6cb-4ccb-b136-8892375678f6
b4cc1c0d-e493-4815-babd-4e86e5a3a0f1	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
0616cc09-cca0-4400-95e8-9409d3c98b52	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	7b8357e2-0010-4f37-b9b0-eb35e61672bb
818225fc-12fa-45b9-9990-965ffbe4b72d	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	dcd4576b-4014-494b-b86c-9189a47c36ce	fdfb1c88-3da7-4e46-b417-37adf821cd69
8d01003b-cc80-46f6-9d40-d917435d3458	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	ebba767f-625b-4397-b994-2283ff1644c2
374633c2-c77c-45c5-b005-db2c597df94a	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
46cee657-33fd-4008-8942-487cd9183378	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	99615ff3-49dc-4740-a20f-d09b242f2369	ca4abea5-e715-4963-a4e5-8e367f4392c8
53b51660-25fa-4f5f-86cc-805d614c6898	4bb599fc-dcdc-47d8-8fc4-fe9f7f43d67b	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
b1350009-b6c4-483c-94bb-3cbe3a4d3619	978ac684-31ba-4d28-a4fd-1eb696694afa	10b92388-cf27-4439-8e1a-5aeaf6f10898	a032dd8d-b303-447a-882f-a887e15ed040
fcbb568d-f46f-4507-92c6-d9ab99775f71	978ac684-31ba-4d28-a4fd-1eb696694afa	4bf250af-2e55-49ff-aad5-06459a68c255	e4db74cf-94f8-4c0d-8b01-b7721cc4929a
4511c0ee-668f-459e-89e7-8593b784090a	978ac684-31ba-4d28-a4fd-1eb696694afa	ae1a49a7-47c4-4a59-9529-195c44db47d0	8d225b5c-b6cb-4ccb-b136-8892375678f6
e0e74972-5afc-4eb9-9a16-e4d884b20890	978ac684-31ba-4d28-a4fd-1eb696694afa	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
8dae7858-66c5-454d-8714-53983d1d8cb7	978ac684-31ba-4d28-a4fd-1eb696694afa	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	7b8357e2-0010-4f37-b9b0-eb35e61672bb
e612f877-f79d-458a-ba4f-2b16fc45ffaa	978ac684-31ba-4d28-a4fd-1eb696694afa	dcd4576b-4014-494b-b86c-9189a47c36ce	fdfb1c88-3da7-4e46-b417-37adf821cd69
e52549ad-14da-487b-a8c4-a4a8fa69b2e1	978ac684-31ba-4d28-a4fd-1eb696694afa	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	ebba767f-625b-4397-b994-2283ff1644c2
16ea2584-2fde-422b-bbee-d27ebb5c3a79	978ac684-31ba-4d28-a4fd-1eb696694afa	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
ceaf707f-43ea-417e-bbc3-e90a72dde707	978ac684-31ba-4d28-a4fd-1eb696694afa	99615ff3-49dc-4740-a20f-d09b242f2369	ca4abea5-e715-4963-a4e5-8e367f4392c8
20a13def-b34b-4cc1-ae95-d754c40e438d	978ac684-31ba-4d28-a4fd-1eb696694afa	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
8236583a-b0e0-4ba5-a532-27030761dcc6	978ac684-31ba-4d28-a4fd-1eb696694afa	10b92388-cf27-4439-8e1a-5aeaf6f10898	a032dd8d-b303-447a-882f-a887e15ed040
64091753-4151-4b0f-b8e1-77322c0aead5	978ac684-31ba-4d28-a4fd-1eb696694afa	4bf250af-2e55-49ff-aad5-06459a68c255	e4db74cf-94f8-4c0d-8b01-b7721cc4929a
9cee9bf6-5442-4587-a06c-28c770aef38d	978ac684-31ba-4d28-a4fd-1eb696694afa	ae1a49a7-47c4-4a59-9529-195c44db47d0	8d225b5c-b6cb-4ccb-b136-8892375678f6
cf340cc4-512a-462e-864f-24f0f1af9e14	978ac684-31ba-4d28-a4fd-1eb696694afa	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
1047eb1b-3962-407d-839e-79c10b41ae61	978ac684-31ba-4d28-a4fd-1eb696694afa	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	7b8357e2-0010-4f37-b9b0-eb35e61672bb
ebeef3cd-1aa5-4852-a1cb-63071b360b3e	978ac684-31ba-4d28-a4fd-1eb696694afa	dcd4576b-4014-494b-b86c-9189a47c36ce	fdfb1c88-3da7-4e46-b417-37adf821cd69
8f099089-c8c8-43e4-9efd-509b755d0cad	978ac684-31ba-4d28-a4fd-1eb696694afa	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	ebba767f-625b-4397-b994-2283ff1644c2
bf380dcb-a797-42c3-aa65-da3cc1ad4083	978ac684-31ba-4d28-a4fd-1eb696694afa	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
0251261e-a921-4cd9-acae-54e8275f71ab	978ac684-31ba-4d28-a4fd-1eb696694afa	99615ff3-49dc-4740-a20f-d09b242f2369	ca4abea5-e715-4963-a4e5-8e367f4392c8
e8147b88-cbd8-4784-b0f6-6c279d6df9e2	978ac684-31ba-4d28-a4fd-1eb696694afa	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
15acecc2-1f27-4d28-aed5-370f870d11bd	978ac684-31ba-4d28-a4fd-1eb696694afa	10b92388-cf27-4439-8e1a-5aeaf6f10898	a032dd8d-b303-447a-882f-a887e15ed040
2af43347-1b2d-450e-a971-b1aeeab245a8	978ac684-31ba-4d28-a4fd-1eb696694afa	4bf250af-2e55-49ff-aad5-06459a68c255	e4db74cf-94f8-4c0d-8b01-b7721cc4929a
6eff590b-36a6-449a-91da-c490ec353d2f	978ac684-31ba-4d28-a4fd-1eb696694afa	ae1a49a7-47c4-4a59-9529-195c44db47d0	8d225b5c-b6cb-4ccb-b136-8892375678f6
37fbd938-1865-47b0-8062-02ff7ca02297	978ac684-31ba-4d28-a4fd-1eb696694afa	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
13eb23e5-9fe0-4e4e-a741-520e79624223	978ac684-31ba-4d28-a4fd-1eb696694afa	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	7b8357e2-0010-4f37-b9b0-eb35e61672bb
9e4eeefa-49fa-4902-89cb-e49c6243735d	978ac684-31ba-4d28-a4fd-1eb696694afa	dcd4576b-4014-494b-b86c-9189a47c36ce	fdfb1c88-3da7-4e46-b417-37adf821cd69
8533a7e4-953a-4f22-8ed1-85bc1889ee8e	978ac684-31ba-4d28-a4fd-1eb696694afa	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	ebba767f-625b-4397-b994-2283ff1644c2
72677408-872c-4aa5-9aa1-edaa50c3b5ab	978ac684-31ba-4d28-a4fd-1eb696694afa	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
34c9451e-c127-4c47-9fc7-bf98c1c66da4	978ac684-31ba-4d28-a4fd-1eb696694afa	99615ff3-49dc-4740-a20f-d09b242f2369	ca4abea5-e715-4963-a4e5-8e367f4392c8
562c7ebd-8c6d-4d67-a273-454e96f3b8a9	978ac684-31ba-4d28-a4fd-1eb696694afa	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
af6cbc72-1739-429f-afcc-c84eed7de021	978ac684-31ba-4d28-a4fd-1eb696694afa	10b92388-cf27-4439-8e1a-5aeaf6f10898	a032dd8d-b303-447a-882f-a887e15ed040
a0460470-4174-4727-9ed6-789df4a8fc34	978ac684-31ba-4d28-a4fd-1eb696694afa	4bf250af-2e55-49ff-aad5-06459a68c255	e4db74cf-94f8-4c0d-8b01-b7721cc4929a
34fbebaa-e7a7-412b-917e-ab3f973f891e	978ac684-31ba-4d28-a4fd-1eb696694afa	ae1a49a7-47c4-4a59-9529-195c44db47d0	8d225b5c-b6cb-4ccb-b136-8892375678f6
51fbb1bd-9740-47d5-bb87-dd7bb866fdd2	978ac684-31ba-4d28-a4fd-1eb696694afa	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
d95e5661-05ad-4a6d-92f0-ec018d103b11	978ac684-31ba-4d28-a4fd-1eb696694afa	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	7b8357e2-0010-4f37-b9b0-eb35e61672bb
0efba78c-ed55-4eac-9f13-c5e546626d65	978ac684-31ba-4d28-a4fd-1eb696694afa	dcd4576b-4014-494b-b86c-9189a47c36ce	fdfb1c88-3da7-4e46-b417-37adf821cd69
900e5560-f5ba-4303-9fc0-fa23b446b4c1	978ac684-31ba-4d28-a4fd-1eb696694afa	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	ebba767f-625b-4397-b994-2283ff1644c2
11002b90-3ef4-4f63-9e26-00441a2c89b1	978ac684-31ba-4d28-a4fd-1eb696694afa	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
dcc4efa3-40de-4422-8b2c-8323471c66a3	978ac684-31ba-4d28-a4fd-1eb696694afa	99615ff3-49dc-4740-a20f-d09b242f2369	ca4abea5-e715-4963-a4e5-8e367f4392c8
1b6de96f-8cc3-4db1-935d-853936ff7455	978ac684-31ba-4d28-a4fd-1eb696694afa	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
ea5bd8f7-e010-47a4-a4e3-7a052cb10cc5	d8b1fc72-8506-45ea-abfa-815a3aa146c0	10b92388-cf27-4439-8e1a-5aeaf6f10898	502ce1ce-1a1b-4080-b510-c58fef0df993
fb505192-3f7e-429e-99a7-e06530983e74	d8b1fc72-8506-45ea-abfa-815a3aa146c0	4bf250af-2e55-49ff-aad5-06459a68c255	38f7b8a3-993d-49cd-8096-a899fb82b87f
ae5a9b54-3db4-4a3a-b3c0-0761868a635d	d8b1fc72-8506-45ea-abfa-815a3aa146c0	ae1a49a7-47c4-4a59-9529-195c44db47d0	467dd14b-44ee-4678-b666-f5318d928a3c
50ecdf0d-6f36-4633-95c5-a83ae182e892	d8b1fc72-8506-45ea-abfa-815a3aa146c0	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
e042d799-76e7-4ac7-8305-39aa31451ed6	d8b1fc72-8506-45ea-abfa-815a3aa146c0	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	eeb3a068-4003-4696-bb55-dd8b0a2dfb3e
d7d63921-383c-442d-ad89-168d5077a50f	d8b1fc72-8506-45ea-abfa-815a3aa146c0	dcd4576b-4014-494b-b86c-9189a47c36ce	2c28f0fd-0240-47d6-83d9-4b7d8af309b8
6be241df-6277-420c-84cb-9e4a84f59ba0	d8b1fc72-8506-45ea-abfa-815a3aa146c0	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	852d1f5f-de85-4ddc-8398-4b1c2aa55624
15f6cc1b-fa4b-4e56-ac7c-1ef9b835b504	d8b1fc72-8506-45ea-abfa-815a3aa146c0	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
90d77d20-2f22-45c7-ab57-c0b9ee846f65	d8b1fc72-8506-45ea-abfa-815a3aa146c0	99615ff3-49dc-4740-a20f-d09b242f2369	28984713-e73e-478e-89ad-4335d446b8b8
94589c78-d1fc-4abb-a9fe-33adcbe8961a	d8b1fc72-8506-45ea-abfa-815a3aa146c0	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
556297b9-455a-4968-9e28-f233ee277bb4	44e72d99-2df1-4437-8d27-bb9bed5f1593	10b92388-cf27-4439-8e1a-5aeaf6f10898	502ce1ce-1a1b-4080-b510-c58fef0df993
45f38737-c529-411e-a16f-2669e9303b4d	44e72d99-2df1-4437-8d27-bb9bed5f1593	4bf250af-2e55-49ff-aad5-06459a68c255	cc52026d-3f9e-401e-ba9a-b8584c88cfd1
73ddc734-1b9c-43a9-9b1c-d1ba2daf48cd	44e72d99-2df1-4437-8d27-bb9bed5f1593	ae1a49a7-47c4-4a59-9529-195c44db47d0	3fa2734a-2d63-48b9-bbc0-07abb79f19f3
dd37dd44-35f0-4538-9910-e5093720e9dc	44e72d99-2df1-4437-8d27-bb9bed5f1593	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
c64e6520-fcd2-488e-8676-63a91ff46ea3	44e72d99-2df1-4437-8d27-bb9bed5f1593	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	10025fe8-2305-4d59-9d29-35b4fbea84b2
b029816a-49a5-48b7-9f25-4a37e21dafa6	44e72d99-2df1-4437-8d27-bb9bed5f1593	dcd4576b-4014-494b-b86c-9189a47c36ce	7b1c4d03-cc95-42ba-bf5b-91777faa74cc
b979077d-d4e3-4305-9c7f-c940ffa56832	44e72d99-2df1-4437-8d27-bb9bed5f1593	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	852d1f5f-de85-4ddc-8398-4b1c2aa55624
1edb9961-42b4-4800-9b4b-0b0e28b30ced	44e72d99-2df1-4437-8d27-bb9bed5f1593	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
99aa4858-e581-48d3-9142-015503e8744a	44e72d99-2df1-4437-8d27-bb9bed5f1593	99615ff3-49dc-4740-a20f-d09b242f2369	28984713-e73e-478e-89ad-4335d446b8b8
083348a9-9f54-4cc5-947b-dfcc69345d1d	44e72d99-2df1-4437-8d27-bb9bed5f1593	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
a7f37a89-ba58-42cd-b1eb-472130bccac9	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	10b92388-cf27-4439-8e1a-5aeaf6f10898	502ce1ce-1a1b-4080-b510-c58fef0df993
6f6a8fcd-a5b5-48d2-bc63-3901df1c7f46	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	4bf250af-2e55-49ff-aad5-06459a68c255	38f7b8a3-993d-49cd-8096-a899fb82b87f
e31993eb-47c1-4884-b1c7-c9b4dac0a435	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	ae1a49a7-47c4-4a59-9529-195c44db47d0	3fa2734a-2d63-48b9-bbc0-07abb79f19f3
fb3cd363-016b-4a71-95ba-7ce7a4d96524	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	269fea09-755f-4c87-8b0c-e504826cb85d	ce05b9b6-c095-46df-a156-6fca9589f38d
2747de69-00a4-49cd-bdb0-edda89ddd2ed	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	10025fe8-2305-4d59-9d29-35b4fbea84b2
9cf9b8e7-a219-41a8-851a-9c72aac94cad	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	dcd4576b-4014-494b-b86c-9189a47c36ce	fdfb1c88-3da7-4e46-b417-37adf821cd69
69055d0f-c85b-42b1-9fe7-7f01378962e3	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	45e32393-ef38-4d0c-a253-32e6fad60f42
9da716e5-a30e-45e0-a073-f77ee4ecab69	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	679b4fbd-69b9-4d41-8289-4ed936071c4d	2ab971fb-ba99-45b6-ad80-870f31df277c
c7fe2a84-4666-485b-8e62-9f668ab78ae7	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	99615ff3-49dc-4740-a20f-d09b242f2369	3ccdf172-1d98-4624-ab0f-6d79a0c6036d
1932a274-ee59-4bc3-af8e-0c830863d005	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	0625e2e6-6247-48ca-9457-6468ad51097e	425dea4c-8a53-4222-ac5a-5f85be2d548b
d0a9482c-616d-4306-a849-74aeae2fd301	aa7d3bff-f746-4347-8380-d90232d66a7c	10b92388-cf27-4439-8e1a-5aeaf6f10898	72b8618f-54ff-4e51-935a-2a2946b11132
eccaff6e-94ef-4cf4-9689-192fe8b89145	aa7d3bff-f746-4347-8380-d90232d66a7c	4bf250af-2e55-49ff-aad5-06459a68c255	e4db74cf-94f8-4c0d-8b01-b7721cc4929a
91469dba-00a5-489c-bc5e-5cc16b715a0d	aa7d3bff-f746-4347-8380-d90232d66a7c	ae1a49a7-47c4-4a59-9529-195c44db47d0	8b9496fb-0c49-47ea-9bc9-f7ebb9be4392
be315f49-a1d4-4ddd-86c2-7e5ca3b51056	aa7d3bff-f746-4347-8380-d90232d66a7c	269fea09-755f-4c87-8b0c-e504826cb85d	ce05b9b6-c095-46df-a156-6fca9589f38d
521aae6b-284f-4daf-b268-2fc8a6530c0c	aa7d3bff-f746-4347-8380-d90232d66a7c	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	68bbc7fe-3e96-4f0f-b374-04f833391f85
70f7ff52-01f3-491a-a12a-81ee8222d3cc	aa7d3bff-f746-4347-8380-d90232d66a7c	dcd4576b-4014-494b-b86c-9189a47c36ce	9d4dc8fe-1183-42d3-a9e7-b208f724b01f
b9d14275-f129-4a24-91fe-4f459e0a09dc	aa7d3bff-f746-4347-8380-d90232d66a7c	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	852d1f5f-de85-4ddc-8398-4b1c2aa55624
cfe374a7-7e4f-488c-b53e-acf67249997a	aa7d3bff-f746-4347-8380-d90232d66a7c	679b4fbd-69b9-4d41-8289-4ed936071c4d	16056529-2342-4ee0-b4f1-16c1ea575b3e
e3451743-5a10-4aa8-941e-a3295a637b64	aa7d3bff-f746-4347-8380-d90232d66a7c	99615ff3-49dc-4740-a20f-d09b242f2369	1e3e16a6-d903-4bf2-8680-10578381dfbc
22b6e207-1a8c-4da1-9f05-903b26ada8c5	aa7d3bff-f746-4347-8380-d90232d66a7c	0625e2e6-6247-48ca-9457-6468ad51097e	f757822a-e81c-48cc-852e-8acbbdb4decf
da762ca6-d49f-4b7a-b06f-e064813f73f2	7711d479-59b8-4262-99a3-4f7dd828d83e	10b92388-cf27-4439-8e1a-5aeaf6f10898	72b8618f-54ff-4e51-935a-2a2946b11132
f9c24ca2-f86e-4c85-b8c8-95e1671f88ff	7711d479-59b8-4262-99a3-4f7dd828d83e	4bf250af-2e55-49ff-aad5-06459a68c255	cc52026d-3f9e-401e-ba9a-b8584c88cfd1
a005c83e-4127-4309-8fb3-0ef24666bbfb	7711d479-59b8-4262-99a3-4f7dd828d83e	ae1a49a7-47c4-4a59-9529-195c44db47d0	3fa2734a-2d63-48b9-bbc0-07abb79f19f3
055da621-0d4b-45ee-85f5-4529ae910927	7711d479-59b8-4262-99a3-4f7dd828d83e	269fea09-755f-4c87-8b0c-e504826cb85d	7385ba61-e0a9-4b54-a047-c01ed44d46e1
b0962596-f833-49fd-aef5-3eff41c087e7	7711d479-59b8-4262-99a3-4f7dd828d83e	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	10025fe8-2305-4d59-9d29-35b4fbea84b2
2f15feb1-754f-4d2f-86e3-2625b0d96872	7711d479-59b8-4262-99a3-4f7dd828d83e	dcd4576b-4014-494b-b86c-9189a47c36ce	7b1c4d03-cc95-42ba-bf5b-91777faa74cc
6ee69ecf-b0e5-4fcf-887c-539015397b49	7711d479-59b8-4262-99a3-4f7dd828d83e	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	852d1f5f-de85-4ddc-8398-4b1c2aa55624
d17e0d49-c8ec-4b3c-b194-1511ed990f54	7711d479-59b8-4262-99a3-4f7dd828d83e	679b4fbd-69b9-4d41-8289-4ed936071c4d	d8ed75c3-e139-493f-a39b-87a7baad39af
61221757-39b2-4f4b-88c0-abecc2fdccf3	7711d479-59b8-4262-99a3-4f7dd828d83e	99615ff3-49dc-4740-a20f-d09b242f2369	28984713-e73e-478e-89ad-4335d446b8b8
5b1b5367-7610-404e-bbb7-a70e195e7c4b	7711d479-59b8-4262-99a3-4f7dd828d83e	0625e2e6-6247-48ca-9457-6468ad51097e	f37e37a7-00dd-4ef1-b6b2-3e4de183a92a
\.


--
-- TOC entry 4940 (class 0 OID 41228)
-- Dependencies: 220
-- Data for Name: mst_answers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_answers (answer_id, id_question, answer_text, score_value, seq) FROM stdin;
72b8618f-54ff-4e51-935a-2a2946b11132	10b92388-cf27-4439-8e1a-5aeaf6f10898	Dana darurat	1	1
57e07c58-7f44-48dc-8991-b0dd669936c9	10b92388-cf27-4439-8e1a-5aeaf6f10898	Pendidikan	2	2
a032dd8d-b303-447a-882f-a887e15ed040	10b92388-cf27-4439-8e1a-5aeaf6f10898	Rumah / pensiun	3	3
502ce1ce-1a1b-4080-b510-c58fef0df993	10b92388-cf27-4439-8e1a-5aeaf6f10898	Pertumbuhan jangka panjang	4	4
39336d9e-4337-42b3-8596-3607b89c5347	10b92388-cf27-4439-8e1a-5aeaf6f10898	Meningkatkan kekayaan	5	5
cc52026d-3f9e-401e-ba9a-b8584c88cfd1	4bf250af-2e55-49ff-aad5-06459a68c255	< 1 tahun	1	1
db312898-dc11-4f89-909d-ebe927b83414	4bf250af-2e55-49ff-aad5-06459a68c255	1–3 tahun	2	2
c717cfaa-37f7-4023-8163-206bc4227ed6	4bf250af-2e55-49ff-aad5-06459a68c255	3–5 tahun	3	3
e4db74cf-94f8-4c0d-8b01-b7721cc4929a	4bf250af-2e55-49ff-aad5-06459a68c255	5–10 tahun	4	4
38f7b8a3-993d-49cd-8096-a899fb82b87f	4bf250af-2e55-49ff-aad5-06459a68c255	> 10 tahun	5	5
3fa2734a-2d63-48b9-bbc0-07abb79f19f3	ae1a49a7-47c4-4a59-9529-195c44db47d0	Jual semua	1	1
8b9496fb-0c49-47ea-9bc9-f7ebb9be4392	ae1a49a7-47c4-4a59-9529-195c44db47d0	Kurangi sebagian	2	2
467dd14b-44ee-4678-b666-f5318d928a3c	ae1a49a7-47c4-4a59-9529-195c44db47d0	Diamkan	3	3
8d225b5c-b6cb-4ccb-b136-8892375678f6	ae1a49a7-47c4-4a59-9529-195c44db47d0	Tambah modal	4	4
e9a8d925-b6ac-47f7-920d-c5d197d14fbd	ae1a49a7-47c4-4a59-9529-195c44db47d0	Beli lagi	5	5
7385ba61-e0a9-4b54-a047-c01ed44d46e1	269fea09-755f-4c87-8b0c-e504826cb85d	Sesuatu yang harus dihindari	1	1
0994523c-86e1-44f7-bfd9-7f79cdc9548a	269fea09-755f-4c87-8b0c-e504826cb85d	Kadang perlu diambil	3	2
ce05b9b6-c095-46df-a156-6fca9589f38d	269fea09-755f-4c87-8b0c-e504826cb85d	Bagian alami dari pertumbuhan	5	3
10025fe8-2305-4d59-9d29-35b4fbea84b2	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	Tidak sama sekali	1	1
68bbc7fe-3e96-4f0f-b374-04f833391f85	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	Agak terganggu	2	2
7b8357e2-0010-4f37-b9b0-eb35e61672bb	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	Cukup stabil	3	3
eeb3a068-4003-4696-bb55-dd8b0a2dfb3e	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	Masih aman	4	4
bb11ccab-a8d2-42af-bd9f-40d03955e434	4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	Tidak berpengaruh	5	5
7b1c4d03-cc95-42ba-bf5b-91777faa74cc	dcd4576b-4014-494b-b86c-9189a47c36ce	Panik dan jual	1	1
2c28f0fd-0240-47d6-83d9-4b7d8af309b8	dcd4576b-4014-494b-b86c-9189a47c36ce	Tunggu arahan	2	2
fdfb1c88-3da7-4e46-b417-37adf821cd69	dcd4576b-4014-494b-b86c-9189a47c36ce	Tidak bereaksi	3	3
9d4dc8fe-1183-42d3-a9e7-b208f724b01f	dcd4576b-4014-494b-b86c-9189a47c36ce	Tambah investasi	4	4
8133dfc7-8d7c-410d-9a54-79f1d35edecf	dcd4576b-4014-494b-b86c-9189a47c36ce	Sudah punya rencana sebelumnya	5	5
852d1f5f-de85-4ddc-8398-4b1c2aa55624	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	Sangat penting stabil	1	1
2bee9d97-5723-45b2-8be2-08743a93a474	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	Lebih penting stabil	2	2
ebba767f-625b-4397-b994-2283ff1644c2	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	Sama penting	3	3
f2481cda-aafb-4a3d-b98f-e254a56ce33c	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	Lebih penting return	4	4
45e32393-ef38-4d0c-a253-32e6fad60f42	9b776d03-5c9b-47d7-ba4f-7e029c6328bc	Fokus hasil tinggi	5	5
d8ed75c3-e139-493f-a39b-87a7baad39af	679b4fbd-69b9-4d41-8289-4ed936071c4d	Ya, tetap konservatif	1	1
2ab971fb-ba99-45b6-ad80-870f31df277c	679b4fbd-69b9-4d41-8289-4ed936071c4d	Campuran	3	2
16056529-2342-4ee0-b4f1-16c1ea575b3e	679b4fbd-69b9-4d41-8289-4ed936071c4d	Sesuai profil saya	5	3
28984713-e73e-478e-89ad-4335d446b8b8	99615ff3-49dc-4740-a20f-d09b242f2369	< 1 bulan pengeluaran	1	1
74229dff-cf3f-4fdf-a3a7-6e98983253b8	99615ff3-49dc-4740-a20f-d09b242f2369	1–3 bulan	2	2
1e3e16a6-d903-4bf2-8680-10578381dfbc	99615ff3-49dc-4740-a20f-d09b242f2369	3–6 bulan	3	3
ca4abea5-e715-4963-a4e5-8e367f4392c8	99615ff3-49dc-4740-a20f-d09b242f2369	6–12 bulan	4	4
3ccdf172-1d98-4624-ab0f-6d79a0c6036d	99615ff3-49dc-4740-a20f-d09b242f2369	> 12 bulan	5	5
f37e37a7-00dd-4ef1-b6b2-3e4de183a92a	0625e2e6-6247-48ca-9457-6468ad51097e	< 20%	1	1
f757822a-e81c-48cc-852e-8acbbdb4decf	0625e2e6-6247-48ca-9457-6468ad51097e	20–40%	2	2
31a1887c-7d6e-4d8a-b061-5c537bcc7f0d	0625e2e6-6247-48ca-9457-6468ad51097e	40–60%	3	3
01736e5b-d096-4693-b7ba-0623a905bd3d	0625e2e6-6247-48ca-9457-6468ad51097e	60–80%	4	4
425dea4c-8a53-4222-ac5a-5f85be2d548b	0625e2e6-6247-48ca-9457-6468ad51097e	> 80%	5	5
\.


--
-- TOC entry 4941 (class 0 OID 41232)
-- Dependencies: 221
-- Data for Name: mst_customer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_customer (customer_id, name, email, password_hash, nik, address, id_risk_profile, dob, pob) FROM stdin;
d8930f7a-b5f0-4bf3-b5b2-147881104ff2	kafka	kafka@example.com	$2a$10$OgLkFRAOFQEBN8nWHDJSFOo5WMlBZbEk36i9OK8pvu026DNBneH.G	1234567890123456	Jakarta	5a7823c3-15c0-4276-9db1-a26a7f2f38c4	1990-05-10	-
f09e64a3-ca0b-4b41-8257-45c00e4d59e7	tumila	tempurtumilaa@gmail.com	$2a$10$Hxm2VQRqUZnabwxvXvIy2OnlEK.1GSQn0wWVktFV/zIqSnRM2Nw6y	-	Jakarta	\N	2025-10-17	-
471b9a62-1a9f-4411-a2da-af5ed1045b26	tumila	tempurtumila@gmail.com	$2a$10$Wz21RXDTPGoOdziwQJg0UuPozKcJpRuCyEeCC4q/m6yxC4K9.e3ya	-	Jakarta	\N	2025-10-17	-
978ac684-31ba-4d28-a4fd-1eb696694afa	tumila	tempurtumilaxx@gmail.com	$2a$10$SEufXHTJwZ4D8BKCLsgo7eRZPDV8KpuyALkfAuAKkJple5.EjGMhS	1234567890123456	Jakarta	5a7823c3-15c0-4276-9db1-a26a7f2f38c4	1990-10-01	Jakarta
67103ddd-99b3-41e2-a130-ae161fbf8e21	John Doe	a@a.com	$2a$10$bC4d6DkzcRz0SI2u31C7ce1jdaPHD9SRpO.DKIIC6.PLu/VVOEl42	-	081234567890	\N	2025-10-17	-
5b77788f-11f8-4e5a-88e1-56d68f9927d1	Test Bang3	testbang12345@gmail.com	$2a$10$dUJNiusYDiHvK.Ir10JaVeyCSekZ702BBrY9f.ztUM/QUuNsXoWRm	-	Jakarta	\N	2025-10-21	-
e1604577-ca9d-4f73-a69b-8a7e20a9c95d	Kevin Judhistira Girsang	kevin@gmail.com	$2a$10$5Ze14.WXs4ZslUHFRDf4aebHh6lh2/q3x2VR0l0mRU8r7d/E70/Zq	1234567890123456	bekasi	a8de6586-fc3b-4ab9-8e0f-84650a36017d	1998-03-07	Bekasi
aa7d3bff-f746-4347-8380-d90232d66a7c	hana	Hana@gmail.com	$2a$10$nU94H5NXy9aAxfWfDi6KPu1MOvYXGc.dIfVttkAjSqjiRDGse/bR6	1234567890123456	Pekanlama	5a7823c3-15c0-4276-9db1-a26a7f2f38c4	1997-03-07	Pekanlama
f06791b1-96c4-4935-a84d-5dbc674c3925	Kola	Kola@gmail.com	$2a$10$eJvh0dbie2UyayUhPWxflO0bOp1QVlK/bBN0Ftn3GRhu27JPAYsLq	-	Coca	\N	2025-10-27	-
7711d479-59b8-4262-99a3-4f7dd828d83e	Lula	Lula@gmail.com	$2a$10$4P.2nwIk8QYXMok81id80eokX/jXJSaBYtfIRyELssGxKshVZYtC2	1234567890123456	Bekasi	fa7b12bc-8c95-410d-a763-a61011140278	1998-03-07	Pekanlama
\.


--
-- TOC entry 4947 (class 0 OID 49503)
-- Dependencies: 227
-- Data for Name: mst_goals; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_goals (goal_id, id_customer, goal_type, target_amount, target_date, id_risk_profile, goal_name, created_at) FROM stdin;
77d42bd3-ee48-4723-ba20-2f347556a067	aa7d3bff-f746-4347-8380-d90232d66a7c	RETIREMENT	4727082637.98	2057-12-31	5a7823c3-15c0-4276-9db1-a26a7f2f38c4	Retirement Fund	2025-10-23 21:24:02.804609+07
e406176c-dd62-4928-9fa1-3b8a555cfd15	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	Emergency Fund	5000000.00	2026-01-01	a8de6586-fc3b-4ab9-8e0f-84650a36017d	Dana Darurat	2025-10-22 14:05:42.343011+07
5aaec89a-bfb9-4c95-833d-7bfa05201c27	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	OTHER	750000000.00	2033-12-31	a8de6586-fc3b-4ab9-8e0f-84650a36017d	Beli BYD Seal	2025-10-27 22:44:57.163417+07
ec7efbc1-97bb-4e14-8ef7-827c52cbee7e	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	RETIREMENT	7442894695.00	2063-12-31	a8de6586-fc3b-4ab9-8e0f-84650a36017d	Pensiun Nyaman	2025-10-22 14:05:42.343011+07
927c3bb7-ced6-4a11-806f-037b306966cd	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	OTHER	3000000000.00	2051-12-31	a8de6586-fc3b-4ab9-8e0f-84650a36017d	Dream Home	2025-10-27 13:32:04.696127+07
d15f7754-ca14-4cc9-80f3-fbe79980c854	7711d479-59b8-4262-99a3-4f7dd828d83e	RETIREMENT	640735810.05	2058-12-31	fa7b12bc-8c95-410d-a763-a61011140278	Retirement Fund	2025-10-28 00:45:11.140027+07
\.


--
-- TOC entry 4944 (class 0 OID 49464)
-- Dependencies: 224
-- Data for Name: mst_product_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_product_type (product_type_id, product_type_name, id_risk_profile) FROM stdin;
11111111-1111-1111-1111-111111111111	Reksa Dana Pasar Uang	fa7b12bc-8c95-410d-a763-a61011140278
22222222-2222-2222-2222-222222222222	Reksa Dana Campuran	5a7823c3-15c0-4276-9db1-a26a7f2f38c4
33333333-3333-3333-3333-333333333333	Reksa Dana Saham	a8de6586-fc3b-4ab9-8e0f-84650a36017d
\.


--
-- TOC entry 4945 (class 0 OID 49475)
-- Dependencies: 225
-- Data for Name: mst_products; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_products (product_id, product_name, product_type, nav_price, cutoff_time, product_type_id, updated_at) FROM stdin;
a9e49a00-fec5-445a-b3dd-66258ec19538	WeeSafe Pasar Uang	Reksa Dana Pasar Uang	10222.82	16:00:00	11111111-1111-1111-1111-111111111111	2025-10-27 17:01:34.542137+07
484f5150-8399-408e-b4f1-8120d887a6f8	WeeBalance Campuran	Reksa Dana Campuran	10726.35	16:00:00	22222222-2222-2222-2222-222222222222	2025-10-27 17:01:52.740516+07
5b412d9b-7c7d-4124-a95a-11c36b9d4294	WeeMax Saham	Reksa Dana Saham	8855.87	16:00:00	33333333-3333-3333-3333-333333333333	2025-10-27 17:01:52.746566+07
b1f23f2a-0d5b-45f9-82b1-99129bdfc001	WeeCash Likuid	Reksa Dana Pasar Uang	10676.22	16:00:00	11111111-1111-1111-1111-111111111111	2025-10-27 22:52:15.09114+07
e4b14db3-2a5a-42fd-84e3-66287bdac002	WeePrime Dana Lancar	Reksa Dana Pasar Uang	9781.23	16:00:00	11111111-1111-1111-1111-111111111111	2025-10-27 22:52:15.274565+07
d8c62eb0-61a5-4e1d-8b12-25c1a1cd2001	WeeFlex Campuran Seimbang	Reksa Dana Campuran	11378.14	16:00:00	22222222-2222-2222-2222-222222222222	2025-10-27 22:52:15.283389+07
ab8d32ff-7c91-4a37-991b-32cfb12f2002	WeeSmart Campuran Dinamis	Reksa Dana Campuran	10327.43	16:00:00	22222222-2222-2222-2222-222222222222	2025-10-27 22:52:15.294036+07
f1b33e88-2fd3-4a93-89d7-73bbf93f3001	WeeGrow Saham Unggulan	Reksa Dana Saham	9288.22	16:00:00	33333333-3333-3333-3333-333333333333	2025-10-27 22:52:15.304803+07
c7e42dd9-8f2d-47b8-8d88-63ad82df3002	WeeFocus Saham Progresif	Reksa Dana Saham	9095.07	16:00:00	33333333-3333-3333-3333-333333333333	2025-10-27 22:52:15.365875+07
\.


--
-- TOC entry 4942 (class 0 OID 41241)
-- Dependencies: 222
-- Data for Name: mst_questionnaires; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_questionnaires (question_id, question_text, seq, is_active) FROM stdin;
10b92388-cf27-4439-8e1a-5aeaf6f10898	Apa tujuan utama investasi Anda?	1	t
4bf250af-2e55-49ff-aad5-06459a68c255	Kapan Anda berencana menggunakan dana investasi ini?	2	t
ae1a49a7-47c4-4a59-9529-195c44db47d0	Bagaimana perasaan Anda jika investasi turun 15% dalam sebulan?	3	t
269fea09-755f-4c87-8b0c-e504826cb85d	Dalam pandangan Anda, risiko dalam investasi itu...	4	t
4ac671ca-0cb6-45a7-b5f8-c648c5422ec5	Jika terjadi kerugian 20%, apakah keuangan Anda masih stabil?	5	t
dcd4576b-4014-494b-b86c-9189a47c36ce	Saat harga aset naik/turun tajam, apa yang biasa Anda lakukan?	6	t
9b776d03-5c9b-47d7-ba4f-7e029c6328bc	Seberapa penting stabilitas nilai investasi bagi Anda dibandingkan potensi keuntungan besar?	7	t
679b4fbd-69b9-4d41-8289-4ed936071c4d	Jika profil Anda tergolong agresif, apakah Anda tetap ingin rekomendasi konservatif?	8	t
99615ff3-49dc-4740-a20f-d09b242f2369	Berapa besar dana darurat Anda saat ini?	9	t
0625e2e6-6247-48ca-9457-6468ad51097e	Berapa proporsi penghasilan tetap Anda terhadap total penghasilan?	10	t
\.


--
-- TOC entry 4943 (class 0 OID 41248)
-- Dependencies: 223
-- Data for Name: mst_riskprofiles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_riskprofiles (risk_profile_id, profile_type, score_min, score_max) FROM stdin;
fa7b12bc-8c95-410d-a763-a61011140278	Conservative	10	20
5a7823c3-15c0-4276-9db1-a26a7f2f38c4	Moderate	21	35
a8de6586-fc3b-4ab9-8e0f-84650a36017d	Aggressive	36	50
\.


--
-- TOC entry 4946 (class 0 OID 49488)
-- Dependencies: 226
-- Data for Name: nav_balance; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.nav_balance (nav_id, id_product, nav_price, nav_date, created_at) FROM stdin;
8845d825-3f12-438b-80ad-dc446518f01c	a9e49a00-fec5-445a-b3dd-66258ec19538	9577.15	2025-09-13	2025-09-13 00:00:00+07
0fe2dfe1-44bd-48b8-8456-e7b142fcf1c4	484f5150-8399-408e-b4f1-8120d887a6f8	9657.63	2025-09-13	2025-09-13 00:00:00+07
4f228ed9-bfad-46b1-8beb-2ed658beec8d	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9675.98	2025-09-13	2025-09-13 00:00:00+07
48fa9029-0957-49d7-bbf6-35954d5f24ea	a9e49a00-fec5-445a-b3dd-66258ec19538	9567.13	2025-09-14	2025-09-14 00:00:00+07
32ad84e2-c3f5-4e3a-838f-6b3986e07fa0	484f5150-8399-408e-b4f1-8120d887a6f8	9583.49	2025-09-14	2025-09-14 00:00:00+07
7a738f45-36a5-45e5-abb0-1416d7ffa56d	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9592.61	2025-09-14	2025-09-14 00:00:00+07
f308b0ff-9f60-4c36-b7ca-52d99305183a	a9e49a00-fec5-445a-b3dd-66258ec19538	10117.34	2025-09-15	2025-09-15 00:00:00+07
d2e2f566-f538-426a-9aed-18c86f0af58f	484f5150-8399-408e-b4f1-8120d887a6f8	10084.86	2025-09-15	2025-09-15 00:00:00+07
095b98ff-39f5-4c63-8245-a99bbbf283ad	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10329.47	2025-09-15	2025-09-15 00:00:00+07
a948bbe7-bb06-49b0-92d9-f2ae3fb01bee	a9e49a00-fec5-445a-b3dd-66258ec19538	10097.75	2025-09-16	2025-09-16 00:00:00+07
0ce3179b-3d64-47de-99c6-37694972b646	484f5150-8399-408e-b4f1-8120d887a6f8	10165.83	2025-09-16	2025-09-16 00:00:00+07
c9d8e154-be80-4b5a-ab5d-aa33444bb3a9	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10461.49	2025-09-16	2025-09-16 00:00:00+07
ad67157a-9c9d-4c15-812a-a6804f78ef27	a9e49a00-fec5-445a-b3dd-66258ec19538	10057.70	2025-09-17	2025-09-17 00:00:00+07
1f5031bd-ecdf-4c37-95fc-f6dc64f59c50	484f5150-8399-408e-b4f1-8120d887a6f8	10440.22	2025-09-17	2025-09-17 00:00:00+07
5a6ce736-a51c-4ef4-99bd-59946dbbb250	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10449.82	2025-09-17	2025-09-17 00:00:00+07
40fb17d1-b984-4111-8766-c48064b29b7b	a9e49a00-fec5-445a-b3dd-66258ec19538	9933.21	2025-09-18	2025-09-18 00:00:00+07
f8f65826-772b-4cfc-82dc-ebe70fe9c37d	484f5150-8399-408e-b4f1-8120d887a6f8	10339.76	2025-09-18	2025-09-18 00:00:00+07
d600a373-7153-4c8a-a02d-56e40732827e	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10404.47	2025-09-18	2025-09-18 00:00:00+07
7b9fffca-e9ee-42ea-ae18-071f60e29c17	a9e49a00-fec5-445a-b3dd-66258ec19538	10225.76	2025-09-19	2025-09-19 00:00:00+07
1bf56640-561d-46f7-ae11-4d028d816650	484f5150-8399-408e-b4f1-8120d887a6f8	9753.20	2025-09-19	2025-09-19 00:00:00+07
556f1e1e-fc17-4e3b-be82-31b35485858d	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10324.38	2025-09-19	2025-09-19 00:00:00+07
764c4369-2c70-4683-a9b6-0932e724533c	a9e49a00-fec5-445a-b3dd-66258ec19538	9928.57	2025-09-20	2025-09-20 00:00:00+07
2de7c128-70e4-4865-80e9-64d087ea339a	484f5150-8399-408e-b4f1-8120d887a6f8	10474.46	2025-09-20	2025-09-20 00:00:00+07
173d1cca-d69f-457c-8c81-e17de42764e9	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9959.41	2025-09-20	2025-09-20 00:00:00+07
e0d323e2-2181-4c7e-80e2-f31d4fd18174	a9e49a00-fec5-445a-b3dd-66258ec19538	10381.03	2025-09-21	2025-09-21 00:00:00+07
cdd50953-a72d-40c2-8c12-57380672491c	484f5150-8399-408e-b4f1-8120d887a6f8	9769.94	2025-09-21	2025-09-21 00:00:00+07
08402fc3-fe47-4b40-8176-e418a7528c2a	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9787.10	2025-09-21	2025-09-21 00:00:00+07
4fab5874-167e-4c24-835e-94539dce60c8	a9e49a00-fec5-445a-b3dd-66258ec19538	9757.51	2025-09-22	2025-09-22 00:00:00+07
dcda9751-5881-4d05-9a4e-26d50cc4690c	484f5150-8399-408e-b4f1-8120d887a6f8	10408.77	2025-09-22	2025-09-22 00:00:00+07
288ae893-e01e-4727-8f6b-659ec64111ae	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9909.57	2025-09-22	2025-09-22 00:00:00+07
392ea5b3-63c8-4a56-b2dd-77e862884bdd	a9e49a00-fec5-445a-b3dd-66258ec19538	10109.92	2025-09-23	2025-09-23 00:00:00+07
70f3154a-a1b0-486f-9508-41730b0ebd9b	484f5150-8399-408e-b4f1-8120d887a6f8	10044.67	2025-09-23	2025-09-23 00:00:00+07
5cd5e46d-bc1c-4009-90b9-41ef537cc09b	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10231.93	2025-09-23	2025-09-23 00:00:00+07
839ad1ff-1112-4279-966c-f14a1a53f30a	a9e49a00-fec5-445a-b3dd-66258ec19538	9573.06	2025-09-24	2025-09-24 00:00:00+07
7da6b4a9-59c4-4ac2-a1d8-afedd42384e5	484f5150-8399-408e-b4f1-8120d887a6f8	10065.76	2025-09-24	2025-09-24 00:00:00+07
4be295b1-48ad-4e2c-9ac5-77161df94184	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10213.70	2025-09-24	2025-09-24 00:00:00+07
2f06d3af-9e7f-4d51-8088-cf02b1ddb1ba	a9e49a00-fec5-445a-b3dd-66258ec19538	10443.82	2025-09-25	2025-09-25 00:00:00+07
277ce293-d974-45cd-8615-88c6ffe07c08	484f5150-8399-408e-b4f1-8120d887a6f8	10051.72	2025-09-25	2025-09-25 00:00:00+07
553e94af-83df-4203-b42e-c550b7ac0bae	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10087.79	2025-09-25	2025-09-25 00:00:00+07
8ecfebd1-b789-4cc9-bae2-b3fbbedbc311	a9e49a00-fec5-445a-b3dd-66258ec19538	10404.61	2025-09-26	2025-09-26 00:00:00+07
6508aa78-eb21-4716-8c50-f582b5ea046c	484f5150-8399-408e-b4f1-8120d887a6f8	10021.17	2025-09-26	2025-09-26 00:00:00+07
118bb005-e320-43bd-83e9-70acc7ec7fd4	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9897.99	2025-09-26	2025-09-26 00:00:00+07
11302018-be60-4a4e-a75d-d60c73f9515c	a9e49a00-fec5-445a-b3dd-66258ec19538	9896.99	2025-09-27	2025-09-27 00:00:00+07
8ef4ec47-18a4-4ab4-9968-27f352a4c974	484f5150-8399-408e-b4f1-8120d887a6f8	10281.38	2025-09-27	2025-09-27 00:00:00+07
35d755b8-17dd-4828-b72f-3091746b322a	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9835.15	2025-09-27	2025-09-27 00:00:00+07
dee49a5e-dd45-49ac-b06b-52dd75d9d639	a9e49a00-fec5-445a-b3dd-66258ec19538	10246.81	2025-09-28	2025-09-28 00:00:00+07
96b85666-197a-486d-a115-d85562e20e66	484f5150-8399-408e-b4f1-8120d887a6f8	9986.44	2025-09-28	2025-09-28 00:00:00+07
a1649b61-1bcd-4496-9b3f-664bd8d48a12	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10278.81	2025-09-28	2025-09-28 00:00:00+07
eb9a3d13-f067-4c32-a255-51e81b966978	a9e49a00-fec5-445a-b3dd-66258ec19538	9690.77	2025-09-29	2025-09-29 00:00:00+07
5b569f9a-d590-4297-8e93-65a34ca0cb31	484f5150-8399-408e-b4f1-8120d887a6f8	9930.63	2025-09-29	2025-09-29 00:00:00+07
d78b8ba6-f184-4792-9e8c-fc8e266706da	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10231.40	2025-09-29	2025-09-29 00:00:00+07
5dd6ab05-bdc7-4b99-9294-eea2e6c10eaf	a9e49a00-fec5-445a-b3dd-66258ec19538	10190.04	2025-09-30	2025-09-30 00:00:00+07
303e17d2-c094-416b-982b-3152f2aba4f1	484f5150-8399-408e-b4f1-8120d887a6f8	9554.20	2025-09-30	2025-09-30 00:00:00+07
988e7832-de94-4b58-8b62-05b83f497bba	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10390.66	2025-09-30	2025-09-30 00:00:00+07
d8f69f54-84b0-40e0-9507-a15b6e6e8117	a9e49a00-fec5-445a-b3dd-66258ec19538	10470.37	2025-10-01	2025-10-01 00:00:00+07
70a025f9-1491-4eff-8f12-dca704e2f6aa	484f5150-8399-408e-b4f1-8120d887a6f8	10455.04	2025-10-01	2025-10-01 00:00:00+07
f575ce77-85da-4b49-9f19-94741d06c92a	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10442.18	2025-10-01	2025-10-01 00:00:00+07
aa4cf4e9-463b-4a56-975a-f9a71b373d10	a9e49a00-fec5-445a-b3dd-66258ec19538	10194.49	2025-10-02	2025-10-02 00:00:00+07
6ec4d370-a931-4c8e-9828-680561df06f6	484f5150-8399-408e-b4f1-8120d887a6f8	10496.80	2025-10-02	2025-10-02 00:00:00+07
6f2231e2-d89f-4a26-9b7a-3cac771198bf	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10166.10	2025-10-02	2025-10-02 00:00:00+07
4c3bf172-6650-4bf2-bc1e-173ffde2201d	a9e49a00-fec5-445a-b3dd-66258ec19538	10260.35	2025-10-03	2025-10-03 00:00:00+07
db401254-9f88-410e-b0dd-0d62d15e83cc	484f5150-8399-408e-b4f1-8120d887a6f8	9607.63	2025-10-03	2025-10-03 00:00:00+07
2b3ee5df-ad94-4a63-bce3-93356874e01c	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9917.98	2025-10-03	2025-10-03 00:00:00+07
e8d979bb-7c56-4431-a68b-9b97ee3b6000	a9e49a00-fec5-445a-b3dd-66258ec19538	10403.32	2025-10-04	2025-10-04 00:00:00+07
bd106ec0-8706-4d31-869d-f207a6fc8f71	484f5150-8399-408e-b4f1-8120d887a6f8	10141.34	2025-10-04	2025-10-04 00:00:00+07
89c6e6e7-1e44-43f0-b3e5-e7156984979e	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9577.05	2025-10-04	2025-10-04 00:00:00+07
4e112750-6016-407d-91ee-dd5c030e2077	a9e49a00-fec5-445a-b3dd-66258ec19538	9826.46	2025-10-05	2025-10-05 00:00:00+07
23cf82b9-f19e-46a0-85fa-6914769e91a8	484f5150-8399-408e-b4f1-8120d887a6f8	9902.76	2025-10-05	2025-10-05 00:00:00+07
cf8998df-4afb-4ee4-8343-bc0e7457cfe5	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10301.53	2025-10-05	2025-10-05 00:00:00+07
7321b928-ac83-4c40-93bb-ea1252deee99	a9e49a00-fec5-445a-b3dd-66258ec19538	10156.97	2025-10-06	2025-10-06 00:00:00+07
c37f8bf0-0f1c-4b4b-86ca-ac5b2a68d921	484f5150-8399-408e-b4f1-8120d887a6f8	10111.27	2025-10-06	2025-10-06 00:00:00+07
a92ee6f6-053b-4ebe-849d-d29c856b726d	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9612.38	2025-10-06	2025-10-06 00:00:00+07
8db04d4d-f004-462a-961f-edb22eb5d8df	a9e49a00-fec5-445a-b3dd-66258ec19538	9500.90	2025-10-07	2025-10-07 00:00:00+07
32f13053-63b3-43ff-8305-066161690cce	484f5150-8399-408e-b4f1-8120d887a6f8	10410.03	2025-10-07	2025-10-07 00:00:00+07
d1175c4f-7de9-4e0f-a577-41ec6f64c99d	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9894.71	2025-10-07	2025-10-07 00:00:00+07
c0e68098-e89e-4f2c-a5f1-f70218958bd0	a9e49a00-fec5-445a-b3dd-66258ec19538	9898.28	2025-10-08	2025-10-08 00:00:00+07
d023bcce-17cb-497b-9f84-58d6d9211f6a	484f5150-8399-408e-b4f1-8120d887a6f8	9581.76	2025-10-08	2025-10-08 00:00:00+07
acc09fa8-bcbf-4994-afdb-d0d21a55ae33	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9551.29	2025-10-08	2025-10-08 00:00:00+07
1e3f4fb8-a858-465e-86db-ce6c1495de11	a9e49a00-fec5-445a-b3dd-66258ec19538	10367.06	2025-10-09	2025-10-09 00:00:00+07
c117c700-8e64-4f36-941b-3ba0a62f986d	484f5150-8399-408e-b4f1-8120d887a6f8	9705.12	2025-10-09	2025-10-09 00:00:00+07
0607e430-3c1b-4642-8487-0cc1cb0edf49	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9719.39	2025-10-09	2025-10-09 00:00:00+07
cc1a759c-f4b8-43dd-917d-63dd1124094d	a9e49a00-fec5-445a-b3dd-66258ec19538	9503.62	2025-10-10	2025-10-10 00:00:00+07
b1b285b4-232c-4b2d-acff-260dbef328a7	484f5150-8399-408e-b4f1-8120d887a6f8	10342.80	2025-10-10	2025-10-10 00:00:00+07
00b53271-98e5-4f16-8543-6793d94d2d2a	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9855.48	2025-10-10	2025-10-10 00:00:00+07
2bd636cb-b110-4340-a13c-39daa0eb9fb2	a9e49a00-fec5-445a-b3dd-66258ec19538	9856.74	2025-10-11	2025-10-11 00:00:00+07
79b70264-1729-4412-87cb-44283cf19e77	484f5150-8399-408e-b4f1-8120d887a6f8	9533.41	2025-10-11	2025-10-11 00:00:00+07
f8214d10-60de-4ff8-8d35-159e070824fa	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10273.01	2025-10-11	2025-10-11 00:00:00+07
8b5423b2-0219-4488-908b-2c826af7209a	a9e49a00-fec5-445a-b3dd-66258ec19538	10006.10	2025-10-12	2025-10-12 00:00:00+07
11e01120-b946-4b4a-8a51-58a48f41df68	484f5150-8399-408e-b4f1-8120d887a6f8	9593.67	2025-10-12	2025-10-12 00:00:00+07
915dfb9e-97ff-4d9f-a785-7f511f5c0169	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10431.76	2025-10-12	2025-10-12 00:00:00+07
58ae7300-0d4b-4f33-9f45-0a585d2b924c	a9e49a00-fec5-445a-b3dd-66258ec19538	10059.34	2025-10-13	2025-10-13 00:00:00+07
a031d5c6-0f75-4bfb-8afc-8c78c6d92a2a	484f5150-8399-408e-b4f1-8120d887a6f8	10380.91	2025-10-13	2025-10-13 00:00:00+07
25ae4702-5f6c-48c7-b518-bc8306ed0ca6	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9919.85	2025-10-13	2025-10-13 00:00:00+07
f8395b03-7bea-45ba-8865-a5013033af32	a9e49a00-fec5-445a-b3dd-66258ec19538	10226.58	2025-10-14	2025-10-14 00:00:00+07
ce118b20-9357-4575-9982-525b4a595801	484f5150-8399-408e-b4f1-8120d887a6f8	9780.13	2025-10-14	2025-10-14 00:00:00+07
f0271f79-4b80-4c77-a841-fad592b89c69	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9617.09	2025-10-14	2025-10-14 00:00:00+07
965496d4-1fd0-4d8a-bf33-f18c67f84618	a9e49a00-fec5-445a-b3dd-66258ec19538	9763.53	2025-10-15	2025-10-15 00:00:00+07
2fc60951-6500-477a-982e-5babacce20bc	484f5150-8399-408e-b4f1-8120d887a6f8	10301.20	2025-10-15	2025-10-15 00:00:00+07
267033d5-be72-4cf8-b36b-c890e814d65f	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10204.36	2025-10-15	2025-10-15 00:00:00+07
00352e37-d358-4164-a3ed-e927a3054ef6	a9e49a00-fec5-445a-b3dd-66258ec19538	9673.49	2025-10-16	2025-10-16 00:00:00+07
050c3549-995a-4699-bb92-adac18bde3e2	484f5150-8399-408e-b4f1-8120d887a6f8	9990.85	2025-10-16	2025-10-16 00:00:00+07
d18fc255-670e-4b0e-a8f8-40aa979667f5	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10218.20	2025-10-16	2025-10-16 00:00:00+07
99f52c5f-a4f1-4b89-ba8f-a36f0f1baad5	a9e49a00-fec5-445a-b3dd-66258ec19538	10427.94	2025-10-17	2025-10-17 00:00:00+07
b6665a06-7b1e-44ef-a777-c14f4a23dc83	484f5150-8399-408e-b4f1-8120d887a6f8	9913.70	2025-10-17	2025-10-17 00:00:00+07
879d7b73-1702-4104-9167-de7153f66dde	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10434.63	2025-10-17	2025-10-17 00:00:00+07
a40a69fb-8661-4c5a-967b-8ad96f054c36	a9e49a00-fec5-445a-b3dd-66258ec19538	10362.70	2025-10-18	2025-10-18 00:00:00+07
5de23267-7bb6-4b70-8943-cf416f1a1b14	484f5150-8399-408e-b4f1-8120d887a6f8	9629.90	2025-10-18	2025-10-18 00:00:00+07
806cbd8b-2e92-4e1f-a97e-cfcc7c3d4785	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10468.26	2025-10-18	2025-10-18 00:00:00+07
046f60a7-13fc-4414-ab05-6a747e5590ad	a9e49a00-fec5-445a-b3dd-66258ec19538	9571.29	2025-10-19	2025-10-19 00:00:00+07
90f5f136-4b96-4284-afd8-7e25706769f6	484f5150-8399-408e-b4f1-8120d887a6f8	9896.90	2025-10-19	2025-10-19 00:00:00+07
5d2359a9-f075-430e-9fe6-bea9bdd9c224	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9536.53	2025-10-19	2025-10-19 00:00:00+07
7e6d8ca6-507a-47bb-8bc4-ca244af7154f	a9e49a00-fec5-445a-b3dd-66258ec19538	9654.03	2025-10-20	2025-10-20 00:00:00+07
b857f5a6-ccfd-41ea-85f3-8845e3049ce8	484f5150-8399-408e-b4f1-8120d887a6f8	9809.07	2025-10-20	2025-10-20 00:00:00+07
bba96d14-487e-4a53-b767-6c33d8e4dd9d	5b412d9b-7c7d-4124-a95a-11c36b9d4294	10087.95	2025-10-20	2025-10-20 00:00:00+07
fdc72865-ddb3-445e-8ebb-4064556494c5	a9e49a00-fec5-445a-b3dd-66258ec19538	9694.91	2025-10-21	2025-10-21 00:00:00+07
9befe214-8166-41c4-881a-8dbddfc548d5	484f5150-8399-408e-b4f1-8120d887a6f8	9953.78	2025-10-21	2025-10-21 00:00:00+07
45647b88-f205-43eb-8504-b4949d106e6c	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9589.77	2025-10-21	2025-10-21 00:00:00+07
66909c08-e075-49bd-9acd-15fb9b1fc177	a9e49a00-fec5-445a-b3dd-66258ec19538	10082.88	2025-10-22	2025-10-23 07:13:14.113331+07
816aa4ef-ff91-4c01-bbcd-b27789c07858	484f5150-8399-408e-b4f1-8120d887a6f8	10154.09	2025-10-22	2025-10-23 07:13:15.082169+07
7134ae19-348e-4b9f-a701-1a1800501b76	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9173.87	2025-10-22	2025-10-23 07:13:15.089013+07
2d7a5890-ce88-4630-ab5e-09eac1b703e5	a9e49a00-fec5-445a-b3dd-66258ec19538	10185.45	2025-10-23	2025-10-23 17:00:16.554414+07
72a88506-3f35-48bc-bc92-b1c2916be9ba	484f5150-8399-408e-b4f1-8120d887a6f8	10586.26	2025-10-23	2025-10-23 17:00:24.587531+07
24cb0546-61ca-41f0-8b21-cd35d317ace2	5b412d9b-7c7d-4124-a95a-11c36b9d4294	9169.98	2025-10-23	2025-10-23 17:00:24.596874+07
ba9a2e9f-24f5-4cf0-ad24-e91e12e803f0	a9e49a00-fec5-445a-b3dd-66258ec19538	9914.57	2025-10-26	2025-10-27 13:14:23.989372+07
7b9276a9-abe3-4dba-abdf-f7424ce5807c	484f5150-8399-408e-b4f1-8120d887a6f8	10302.65	2025-10-26	2025-10-27 13:14:39.697694+07
e0ccd49a-04ce-4e50-815f-5e3eaf9a25f3	5b412d9b-7c7d-4124-a95a-11c36b9d4294	8864.51	2025-10-26	2025-10-27 13:14:39.711226+07
f551f966-cf30-4eab-8cb4-215748a442f7	a9e49a00-fec5-445a-b3dd-66258ec19538	10222.82	2025-10-27	2025-10-27 17:00:40.893082+07
eea6fbda-2cad-494f-be98-bc69d500405c	484f5150-8399-408e-b4f1-8120d887a6f8	10726.35	2025-10-27	2025-10-27 17:01:52.688226+07
3e93e47a-2d6d-48e9-b608-07fd6762fd48	5b412d9b-7c7d-4124-a95a-11c36b9d4294	8855.87	2025-10-27	2025-10-27 17:01:52.744581+07
9870331e-dc30-4815-b8a9-db0f01af569c	b1f23f2a-0d5b-45f9-82b1-99129bdfc001	10676.22	2025-10-27	2025-10-27 22:52:15.046033+07
dd51f98a-cceb-45ff-a1d6-d46082cdaccb	e4b14db3-2a5a-42fd-84e3-66287bdac002	9781.23	2025-10-27	2025-10-27 22:52:15.274565+07
a8b8a992-76fc-477b-8ae7-17be54b08a3d	d8c62eb0-61a5-4e1d-8b12-25c1a1cd2001	11378.14	2025-10-27	2025-10-27 22:52:15.281388+07
4eb9fd23-d836-4aa7-86df-aac5a5aea938	ab8d32ff-7c91-4a37-991b-32cfb12f2002	10327.43	2025-10-27	2025-10-27 22:52:15.292162+07
5f809a6a-177d-46eb-89af-a975ca0a91ab	f1b33e88-2fd3-4a93-89d7-73bbf93f3001	9288.22	2025-10-27	2025-10-27 22:52:15.302602+07
d786292b-730c-4d9d-852d-b475cd15997c	c7e42dd9-8f2d-47b8-8d88-63ad82df3002	9095.07	2025-10-27	2025-10-27 22:52:15.363871+07
\.


--
-- TOC entry 4949 (class 0 OID 49544)
-- Dependencies: 229
-- Data for Name: portfolios; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.portfolios (portfolio_id, id_customer, id_goal, id_product, current_unit) FROM stdin;
a54dcea6-ccac-4015-bae0-ee37e9ac3f7c	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	e406176c-dd62-4928-9fa1-3b8a555cfd15	a9e49a00-fec5-445a-b3dd-66258ec19538	49.089633
bae25348-2ac3-4569-a466-6f776ba3bb54	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	ec7efbc1-97bb-4e14-8ef7-827c52cbee7e	484f5150-8399-408e-b4f1-8120d887a6f8	94.462067
3b171b6c-403c-4d72-a8b0-b5c2f6e67f7a	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	5aaec89a-bfb9-4c95-833d-7bfa05201c27	5b412d9b-7c7d-4124-a95a-11c36b9d4294	56.459727
\.


--
-- TOC entry 4948 (class 0 OID 49515)
-- Dependencies: 228
-- Data for Name: transaction; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.transaction (transaction_id, id_customer, id_product, id_goal, type, amount, status, nav_date, created_at, settled_units) FROM stdin;
f260adc3-36a0-4051-8c85-df078ece9575	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	a9e49a00-fec5-445a-b3dd-66258ec19538	e406176c-dd62-4928-9fa1-3b8a555cfd15	BUY	500000.00	SETTLED	2025-10-23	2025-10-22 14:05:42.343011+07	49.089633
08257727-b70b-4fe9-8e53-77822c27c3b0	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	484f5150-8399-408e-b4f1-8120d887a6f8	ec7efbc1-97bb-4e14-8ef7-827c52cbee7e	BUY	1000000.00	SETTLED	2025-10-23	2025-10-22 14:05:42.343011+07	94.462067
54ee307d-3ed2-42c5-a6ce-78d043c63cfd	e1604577-ca9d-4f73-a69b-8a7e20a9c95d	5b412d9b-7c7d-4124-a95a-11c36b9d4294	5aaec89a-bfb9-4c95-833d-7bfa05201c27	BUY	500000.00	SETTLED	2025-10-27	2025-10-27 22:47:01.066248+07	56.459727
\.


--
-- TOC entry 4748 (class 2606 OID 41253)
-- Name: audit_trail audit_trail_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_trail
    ADD CONSTRAINT audit_trail_pkey PRIMARY KEY (audit_id);


--
-- TOC entry 4753 (class 2606 OID 41255)
-- Name: customer_answers customer_answers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_answers
    ADD CONSTRAINT customer_answers_pkey PRIMARY KEY (customer_answer_id);


--
-- TOC entry 4757 (class 2606 OID 41257)
-- Name: mst_answers mst_answers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_answers
    ADD CONSTRAINT mst_answers_pkey PRIMARY KEY (answer_id);


--
-- TOC entry 4759 (class 2606 OID 41259)
-- Name: mst_customer mst_customer_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_customer
    ADD CONSTRAINT mst_customer_email_key UNIQUE (email);


--
-- TOC entry 4761 (class 2606 OID 41261)
-- Name: mst_customer mst_customer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_customer
    ADD CONSTRAINT mst_customer_pkey PRIMARY KEY (customer_id);


--
-- TOC entry 4775 (class 2606 OID 49509)
-- Name: mst_goals mst_goals_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_goals
    ADD CONSTRAINT mst_goals_pkey PRIMARY KEY (goal_id);


--
-- TOC entry 4767 (class 2606 OID 49469)
-- Name: mst_product_type mst_product_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_product_type
    ADD CONSTRAINT mst_product_type_pkey PRIMARY KEY (product_type_id);


--
-- TOC entry 4769 (class 2606 OID 49482)
-- Name: mst_products mst_products_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_products
    ADD CONSTRAINT mst_products_pkey PRIMARY KEY (product_id);


--
-- TOC entry 4763 (class 2606 OID 41263)
-- Name: mst_questionnaires mst_questionnaires_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_questionnaires
    ADD CONSTRAINT mst_questionnaires_pkey PRIMARY KEY (question_id);


--
-- TOC entry 4765 (class 2606 OID 41265)
-- Name: mst_riskprofiles mst_riskprofiles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_riskprofiles
    ADD CONSTRAINT mst_riskprofiles_pkey PRIMARY KEY (risk_profile_id);


--
-- TOC entry 4771 (class 2606 OID 49497)
-- Name: nav_balance nav_balance_id_product_nav_date_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nav_balance
    ADD CONSTRAINT nav_balance_id_product_nav_date_key UNIQUE (id_product, nav_date);


--
-- TOC entry 4773 (class 2606 OID 49495)
-- Name: nav_balance nav_balance_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nav_balance
    ADD CONSTRAINT nav_balance_pkey PRIMARY KEY (nav_id);


--
-- TOC entry 4783 (class 2606 OID 49550)
-- Name: portfolios portfolios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.portfolios
    ADD CONSTRAINT portfolios_pkey PRIMARY KEY (portfolio_id);


--
-- TOC entry 4781 (class 2606 OID 49523)
-- Name: transaction transaction_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transaction
    ADD CONSTRAINT transaction_pkey PRIMARY KEY (transaction_id);


--
-- TOC entry 4749 (class 1259 OID 41266)
-- Name: idx_audit_action_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_action_time ON public.audit_trail USING btree (action, event_time);


--
-- TOC entry 4750 (class 1259 OID 41267)
-- Name: idx_audit_customer; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_customer ON public.audit_trail USING btree (customer_id);


--
-- TOC entry 4751 (class 1259 OID 41268)
-- Name: idx_audit_event_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_event_time ON public.audit_trail USING btree (event_time);


--
-- TOC entry 4754 (class 1259 OID 41269)
-- Name: idx_customer_answers_customer; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_customer_answers_customer ON public.customer_answers USING btree (id_customer);


--
-- TOC entry 4755 (class 1259 OID 41270)
-- Name: idx_mst_answers_question; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_mst_answers_question ON public.mst_answers USING btree (id_question);


--
-- TOC entry 4776 (class 1259 OID 49535)
-- Name: idx_transaction_customer; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_transaction_customer ON public.transaction USING btree (id_customer);


--
-- TOC entry 4777 (class 1259 OID 49537)
-- Name: idx_transaction_goal; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_transaction_goal ON public.transaction USING btree (id_goal);


--
-- TOC entry 4778 (class 1259 OID 49536)
-- Name: idx_transaction_product; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_transaction_product ON public.transaction USING btree (id_product);


--
-- TOC entry 4779 (class 1259 OID 49534)
-- Name: idx_transaction_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_transaction_status ON public.transaction USING btree (status);


--
-- TOC entry 4784 (class 2606 OID 41271)
-- Name: customer_answers customer_answers_id_answer_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_answers
    ADD CONSTRAINT customer_answers_id_answer_fkey FOREIGN KEY (id_answer) REFERENCES public.mst_answers(answer_id) ON DELETE RESTRICT;


--
-- TOC entry 4785 (class 2606 OID 41276)
-- Name: customer_answers customer_answers_id_question_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_answers
    ADD CONSTRAINT customer_answers_id_question_fkey FOREIGN KEY (id_question) REFERENCES public.mst_questionnaires(question_id) ON DELETE CASCADE;


--
-- TOC entry 4786 (class 2606 OID 41281)
-- Name: mst_answers mst_answers_id_question_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_answers
    ADD CONSTRAINT mst_answers_id_question_fkey FOREIGN KEY (id_question) REFERENCES public.mst_questionnaires(question_id) ON DELETE CASCADE;


--
-- TOC entry 4790 (class 2606 OID 49510)
-- Name: mst_goals mst_goals_id_risk_profile_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_goals
    ADD CONSTRAINT mst_goals_id_risk_profile_fkey FOREIGN KEY (id_risk_profile) REFERENCES public.mst_riskprofiles(risk_profile_id);


--
-- TOC entry 4787 (class 2606 OID 49470)
-- Name: mst_product_type mst_product_type_id_risk_profile_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_product_type
    ADD CONSTRAINT mst_product_type_id_risk_profile_fkey FOREIGN KEY (id_risk_profile) REFERENCES public.mst_riskprofiles(risk_profile_id);


--
-- TOC entry 4788 (class 2606 OID 49483)
-- Name: mst_products mst_products_product_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_products
    ADD CONSTRAINT mst_products_product_type_id_fkey FOREIGN KEY (product_type_id) REFERENCES public.mst_product_type(product_type_id);


--
-- TOC entry 4789 (class 2606 OID 49498)
-- Name: nav_balance nav_balance_id_product_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nav_balance
    ADD CONSTRAINT nav_balance_id_product_fkey FOREIGN KEY (id_product) REFERENCES public.mst_products(product_id);


--
-- TOC entry 4791 (class 2606 OID 49529)
-- Name: transaction transaction_id_goal_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transaction
    ADD CONSTRAINT transaction_id_goal_fkey FOREIGN KEY (id_goal) REFERENCES public.mst_goals(goal_id);


--
-- TOC entry 4792 (class 2606 OID 49524)
-- Name: transaction transaction_id_product_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transaction
    ADD CONSTRAINT transaction_id_product_fkey FOREIGN KEY (id_product) REFERENCES public.mst_products(product_id);


-- Completed on 2025-10-28 01:19:52

--
-- PostgreSQL database dump complete
--

