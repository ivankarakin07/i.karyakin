--
-- PostgreSQL database dump
--

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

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

DROP DATABASE IF EXISTS "i.karyakin";
--
-- Name: i.karyakin; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "i.karyakin" WITH TEMPLATE = template0 ENCODING = 'UTF8';

\connect "i.karyakin"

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
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: driving_lesson; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.driving_lesson (
    driving_lesson_id bigint NOT NULL,
    student_id bigint NOT NULL,
    instructor_id bigint NOT NULL,
    training_car_id bigint NOT NULL,
    lesson_period tstzrange NOT NULL,
    status text NOT NULL,
    score integer,
    CONSTRAINT ck_driving_lesson_period CHECK (((NOT isempty(lesson_period)) AND lower_inc(lesson_period) AND (NOT upper_inc(lesson_period)))),
    CONSTRAINT ck_driving_lesson_score CHECK (((score IS NULL) OR ((score >= 1) AND (score <= 5)))),
    CONSTRAINT ck_driving_lesson_score_status CHECK (((status = 'completed'::text) OR (score IS NULL))),
    CONSTRAINT ck_driving_lesson_status CHECK ((status = ANY (ARRAY['scheduled'::text, 'completed'::text, 'cancelled'::text])))
);


--
-- Name: driving_lesson_driving_lesson_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.driving_lesson ALTER COLUMN driving_lesson_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.driving_lesson_driving_lesson_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: extra_service; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.extra_service (
    extra_service_id bigint NOT NULL,
    title text NOT NULL,
    price numeric(12,2) NOT NULL,
    CONSTRAINT ck_extra_service_price CHECK ((price >= (0)::numeric))
);


--
-- Name: extra_service_extra_service_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.extra_service ALTER COLUMN extra_service_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.extra_service_extra_service_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: instructor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.instructor (
    instructor_id bigint NOT NULL,
    license_category_id bigint NOT NULL,
    full_name text NOT NULL,
    phone text NOT NULL,
    hourly_rate numeric(12,2) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_instructor_phone CHECK ((phone ~ '^\+7[0-9]{10}$'::text)),
    CONSTRAINT ck_instructor_rate CHECK ((hourly_rate > (0)::numeric))
);


--
-- Name: instructor_instructor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.instructor ALTER COLUMN instructor_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.instructor_instructor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: lesson_service; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lesson_service (
    lesson_service_id bigint NOT NULL,
    driving_lesson_id bigint NOT NULL,
    extra_service_id bigint NOT NULL
);


--
-- Name: lesson_service_lesson_service_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.lesson_service ALTER COLUMN lesson_service_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.lesson_service_lesson_service_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: license_category; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.license_category (
    license_category_id bigint NOT NULL,
    code text NOT NULL,
    title text NOT NULL,
    min_hours integer NOT NULL,
    CONSTRAINT ck_license_category_hours CHECK ((min_hours > 0))
);


--
-- Name: license_category_license_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.license_category ALTER COLUMN license_category_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.license_category_license_category_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: student; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.student (
    student_id bigint NOT NULL,
    license_category_id bigint NOT NULL,
    full_name text NOT NULL,
    phone text NOT NULL,
    birth_date date NOT NULL,
    enrolled_date date DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT ck_student_phone CHECK ((phone ~ '^\+7[0-9]{10}$'::text))
);


--
-- Name: student_student_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.student ALTER COLUMN student_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.student_student_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: training_car; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.training_car (
    training_car_id bigint NOT NULL,
    license_category_id bigint NOT NULL,
    plate_number text NOT NULL,
    brand_model text NOT NULL,
    transmission text NOT NULL,
    CONSTRAINT ck_training_car_transmission CHECK ((transmission = ANY (ARRAY['manual'::text, 'automatic'::text])))
);


--
-- Name: training_car_training_car_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.training_car ALTER COLUMN training_car_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.training_car_training_car_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: driving_lesson; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.driving_lesson (driving_lesson_id, student_id, instructor_id, training_car_id, lesson_period, status, score) FROM stdin;
1	1	1	1	["2026-10-05 09:00:00+03","2026-10-05 11:00:00+03")	completed	5
2	2	1	1	["2026-10-07 09:00:00+03","2026-10-07 11:00:00+03")	completed	4
3	3	1	2	["2026-10-09 11:00:00+03","2026-10-09 13:00:00+03")	completed	5
4	1	2	3	["2026-10-12 09:00:00+03","2026-10-12 11:00:00+03")	completed	5
5	4	2	3	["2026-10-14 09:00:00+03","2026-10-14 11:00:00+03")	completed	4
6	5	3	4	["2026-10-16 14:00:00+03","2026-10-16 16:00:00+03")	completed	4
7	6	3	4	["2026-10-19 14:00:00+03","2026-10-19 16:00:00+03")	completed	5
8	2	4	5	["2026-10-21 10:00:00+03","2026-10-21 12:00:00+03")	completed	1
9	7	4	5	["2026-10-23 10:00:00+03","2026-10-23 12:00:00+03")	completed	5
10	8	5	6	["2026-11-02 09:00:00+03","2026-11-02 11:00:00+03")	completed	5
11	8	5	6	["2026-11-04 09:00:00+03","2026-11-04 11:00:00+03")	completed	5
12	9	6	7	["2026-11-06 12:00:00+03","2026-11-06 14:00:00+03")	completed	4
13	10	6	7	["2026-11-09 12:00:00+03","2026-11-09 14:00:00+03")	completed	4
14	11	7	8	["2026-11-11 15:00:00+03","2026-11-11 17:00:00+03")	completed	5
15	12	8	9	["2026-11-13 10:00:00+03","2026-11-13 12:00:00+03")	completed	3
16	13	9	10	["2026-11-16 11:00:00+03","2026-11-16 13:00:00+03")	completed	5
17	1	1	1	["2026-12-14 09:00:00+03","2026-12-14 11:00:00+03")	scheduled	\N
18	3	2	3	["2026-12-15 11:00:00+03","2026-12-15 13:00:00+03")	scheduled	\N
19	14	10	11	["2026-12-16 14:00:00+03","2026-12-16 16:00:00+03")	scheduled	\N
20	16	11	2	["2026-12-17 09:00:00+03","2026-12-17 11:00:00+03")	scheduled	\N
21	4	1	1	["2026-12-14 09:00:00+03","2026-12-14 11:00:00+03")	cancelled	\N
22	5	3	4	["2026-11-20 14:00:00+03","2026-11-20 16:00:00+03")	cancelled	\N
23	7	4	5	["2026-11-22 10:00:00+03","2026-11-22 12:00:00+03")	cancelled	\N
24	12	12	9	["2026-11-25 16:00:00+03","2026-11-25 18:00:00+03")	cancelled	\N
\.


--
-- Data for Name: extra_service; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.extra_service (extra_service_id, title, price) FROM stdin;
1	Introductory Safety Briefing	0.00
2	GIBDD Exam Route Practice	1500.00
3	Night City Driving	1200.00
4	Parallel Parking Intensive	1000.00
5	Highway Practice	1400.00
6	Driving Simulator Session	800.00
7	Internal Mock Exam	2000.00
8	City Rush-Hour Practice	1300.00
9	Winter Road Control	1800.00
\.


--
-- Data for Name: instructor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.instructor (instructor_id, license_category_id, full_name, phone, hourly_rate, is_active) FROM stdin;
1	3	Aleksey Sokolov	+79010000001	1800.00	t
2	3	Dmitry Morozov	+79010000002	1700.00	t
3	3	Andrey Butusov	+79010000003	1600.00	t
4	3	Elena Kuznetsova	+79010000004	1500.00	t
5	1	Maksim Lebedev	+79010000005	2000.00	t
6	6	Andrey Orekhov	+79010000006	2200.00	t
7	3	Olga Pavlova	+79010000007	1500.00	t
8	5	Andrey Kozlov	+79010000008	1900.00	t
9	7	Nikolay Orlov	+79010000009	2400.00	t
10	8	Anton Chesnokov	+79010000010	5000.00	t
11	3	Natalya Smirnova	+79010000011	1400.00	t
12	2	Pavel Egorov	+79010000012	1300.00	t
13	4	Roman Stepanov	+79010000013	1300.00	t
14	3	Artem Nikolaev	+79010000014	1200.00	t
15	3	Kirill Makarov	+79010000015	1200.00	f
16	6	Oleg Zaytsev	+79010000016	2100.00	f
\.


--
-- Data for Name: lesson_service; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lesson_service (lesson_service_id, driving_lesson_id, extra_service_id) FROM stdin;
1	1	1
2	1	4
3	2	4
4	2	1
5	3	2
6	4	2
7	4	7
8	5	6
9	6	1
10	7	3
11	8	4
12	9	5
13	10	1
14	11	7
15	13	6
16	14	2
17	17	2
18	18	5
19	21	3
20	20	8
21	12	9
\.


--
-- Data for Name: license_category; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.license_category (license_category_id, code, title, min_hours) FROM stdin;
1	A	Motorcycles	18
2	A1	Light Motorcycles	18
3	B	Passenger Cars	56
4	B1	Tricycles and Quadricycles	24
5	BE	Cars with Trailer	16
6	C	Heavy Trucks	72
7	CE	Trucks with Trailer	24
8	D	Buses	94
9	M	Mopeds	14
\.


--
-- Data for Name: student; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.student (student_id, license_category_id, full_name, phone, birth_date, enrolled_date) FROM stdin;
1	3	Darya Victorova	+79020000001	2004-03-12	2026-09-01
2	3	Denis Karpov	+79020000002	2003-07-25	2026-09-03
3	3	Maria Belova	+79020000003	2005-01-19	2026-09-05
4	3	Egor Titov	+79020000004	2002-11-04	2026-09-12
5	3	Darya Guseva	+79020000005	2006-02-28	2026-09-12
6	3	Ilya Voronov	+79020000006	2001-06-14	2026-09-15
7	3	Gimazov Arsen	+79020000007	2007-04-09	2026-10-10
8	1	Timur Safin	+79020000008	2000-09-30	2026-10-01
9	6	Anton Belyaev	+79020000009	1995-12-17	2026-10-02
10	6	Vladislav Zhukov	+79020000010	1992-05-06	2026-11-06
11	3	Maria Skopina	+79020000666	1955-08-21	2026-10-10
12	5	Ruslan Antonov	+79020000012	1998-01-11	2026-10-14
13	7	Gleb Melnikov	+79020000013	1990-07-03	2026-10-18
14	8	Stanislav Vlasov	+79020000014	1988-10-29	2026-11-01
15	2	Yulia Frolova	+79020000015	2006-06-18	2026-11-05
16	3	Nikita Tarasov	+79020000016	2008-05-10	2026-10-18
\.


--
-- Data for Name: training_car; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.training_car (training_car_id, license_category_id, plate_number, brand_model, transmission) FROM stdin;
1	3	A101BC77	Kia Rio	manual
2	3	A102BC77	Hyundai Solaris	automatic
3	3	A103BC77	Volkswagen Polo	manual
4	3	A104BC77	Lada Vesta	manual
5	3	A105BC77	Skoda Rapid	automatic
6	1	M201AA78	Yamaha MT-03	manual
7	6	C301KP77	KAMAZ 4308	manual
8	3	A106BC77	Lamborghini Urus	automatic
9	5	E401TT77	Renault Duster	manual
10	7	C302KP77	MAN TGS	manual
11	8	D501AB77	PAZ Vector Next	manual
12	3	A107BC77	Lada Iskra	manual
\.


--
-- Name: driving_lesson_driving_lesson_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.driving_lesson_driving_lesson_id_seq', 24, true);


--
-- Name: extra_service_extra_service_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.extra_service_extra_service_id_seq', 9, true);


--
-- Name: instructor_instructor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.instructor_instructor_id_seq', 16, true);


--
-- Name: lesson_service_lesson_service_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lesson_service_lesson_service_id_seq', 21, true);


--
-- Name: license_category_license_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.license_category_license_category_id_seq', 9, true);


--
-- Name: student_student_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.student_student_id_seq', 16, true);


--
-- Name: training_car_training_car_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.training_car_training_car_id_seq', 12, true);


--
-- Name: driving_lesson driving_lesson_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driving_lesson
    ADD CONSTRAINT driving_lesson_pkey PRIMARY KEY (driving_lesson_id);


--
-- Name: driving_lesson ex_driving_lesson_car_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driving_lesson
    ADD CONSTRAINT ex_driving_lesson_car_overlap EXCLUDE USING gist (training_car_id WITH =, lesson_period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- Name: driving_lesson ex_driving_lesson_instructor_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driving_lesson
    ADD CONSTRAINT ex_driving_lesson_instructor_overlap EXCLUDE USING gist (instructor_id WITH =, lesson_period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- Name: extra_service extra_service_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.extra_service
    ADD CONSTRAINT extra_service_pkey PRIMARY KEY (extra_service_id);


--
-- Name: instructor instructor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instructor
    ADD CONSTRAINT instructor_pkey PRIMARY KEY (instructor_id);


--
-- Name: lesson_service lesson_service_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lesson_service
    ADD CONSTRAINT lesson_service_pkey PRIMARY KEY (lesson_service_id);


--
-- Name: license_category license_category_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.license_category
    ADD CONSTRAINT license_category_pkey PRIMARY KEY (license_category_id);


--
-- Name: student student_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student
    ADD CONSTRAINT student_pkey PRIMARY KEY (student_id);


--
-- Name: training_car training_car_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.training_car
    ADD CONSTRAINT training_car_pkey PRIMARY KEY (training_car_id);


--
-- Name: extra_service uq_extra_service_title; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.extra_service
    ADD CONSTRAINT uq_extra_service_title UNIQUE (title);


--
-- Name: instructor uq_instructor_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instructor
    ADD CONSTRAINT uq_instructor_phone UNIQUE (phone);


--
-- Name: lesson_service uq_lesson_service_pair; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lesson_service
    ADD CONSTRAINT uq_lesson_service_pair UNIQUE (driving_lesson_id, extra_service_id);


--
-- Name: license_category uq_license_category_code; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.license_category
    ADD CONSTRAINT uq_license_category_code UNIQUE (code);


--
-- Name: student uq_student_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student
    ADD CONSTRAINT uq_student_phone UNIQUE (phone);


--
-- Name: training_car uq_training_car_plate; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.training_car
    ADD CONSTRAINT uq_training_car_plate UNIQUE (plate_number);


--
-- Name: ix_driving_lesson_instructor_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_driving_lesson_instructor_id ON public.driving_lesson USING btree (instructor_id);


--
-- Name: ix_driving_lesson_student_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_driving_lesson_student_id ON public.driving_lesson USING btree (student_id);


--
-- Name: ix_driving_lesson_training_car_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_driving_lesson_training_car_id ON public.driving_lesson USING btree (training_car_id);


--
-- Name: ix_instructor_active_rate; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_instructor_active_rate ON public.instructor USING btree (hourly_rate DESC, full_name) WHERE (is_active = true);


--
-- Name: ix_instructor_license_category_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_instructor_license_category_id ON public.instructor USING btree (license_category_id);


--
-- Name: ix_lesson_service_extra_service_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_lesson_service_extra_service_id ON public.lesson_service USING btree (extra_service_id);


--
-- Name: ix_student_license_category_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_student_license_category_id ON public.student USING btree (license_category_id);


--
-- Name: ix_training_car_license_category_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_training_car_license_category_id ON public.training_car USING btree (license_category_id);


--
-- Name: driving_lesson fk_driving_lesson_instructor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driving_lesson
    ADD CONSTRAINT fk_driving_lesson_instructor FOREIGN KEY (instructor_id) REFERENCES public.instructor(instructor_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: driving_lesson fk_driving_lesson_student; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driving_lesson
    ADD CONSTRAINT fk_driving_lesson_student FOREIGN KEY (student_id) REFERENCES public.student(student_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: driving_lesson fk_driving_lesson_training_car; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driving_lesson
    ADD CONSTRAINT fk_driving_lesson_training_car FOREIGN KEY (training_car_id) REFERENCES public.training_car(training_car_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: instructor fk_instructor_license_category; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instructor
    ADD CONSTRAINT fk_instructor_license_category FOREIGN KEY (license_category_id) REFERENCES public.license_category(license_category_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: lesson_service fk_lesson_service_driving_lesson; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lesson_service
    ADD CONSTRAINT fk_lesson_service_driving_lesson FOREIGN KEY (driving_lesson_id) REFERENCES public.driving_lesson(driving_lesson_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: lesson_service fk_lesson_service_extra_service; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lesson_service
    ADD CONSTRAINT fk_lesson_service_extra_service FOREIGN KEY (extra_service_id) REFERENCES public.extra_service(extra_service_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: student fk_student_license_category; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.student
    ADD CONSTRAINT fk_student_license_category FOREIGN KEY (license_category_id) REFERENCES public.license_category(license_category_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: training_car fk_training_car_license_category; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.training_car
    ADD CONSTRAINT fk_training_car_license_category FOREIGN KEY (license_category_id) REFERENCES public.license_category(license_category_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--


