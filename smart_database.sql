--
-- PostgreSQL database dump
--

\restrict V9niXYYfgzKsYBJJWYLfTQg1bot8t8Tpmy69TTdEBHY8iNZHGgheOsqNFd2YaNR

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-11-28 16:51:27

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
-- TOC entry 250 (class 1255 OID 16667)
-- Name: change_user_role(integer, integer, character varying); Type: PROCEDURE; Schema: public; Owner: postgres
--

CREATE PROCEDURE public.change_user_role(IN admin_id integer, IN target_user_id integer, IN new_role character varying)
    LANGUAGE plpgsql
    AS $$
declare caller_role varchar;
begin

select Роль into caller_role from Users where id = admin_id;

if caller_role is null or caller_role != 'Администратор' then
raise exception 'Доступ запрещен! Назначать роли может только администратор.';
end if;

if caller_role not in ('Администратор', 'Жилец', 'Гость') then
raise exception 'Недопустимая роль. Разрешены: Администратор, Жилец, Гость.';
end if;

update Users
set Роль = new_role where id = target_user_id;

Raise notice 'Роль пользователя с ID % изменена на %', target_user_id, new_role;
end;
$$;


ALTER PROCEDURE public.change_user_role(IN admin_id integer, IN target_user_id integer, IN new_role character varying) OWNER TO postgres;

--
-- TOC entry 263 (class 1255 OID 16685)
-- Name: check_user_login(character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_user_login(p_login character varying, p_password character varying) RETURNS TABLE(user_id integer, full_name character varying, user_role character varying, auth_status character varying)
    LANGUAGE plpgsql
    AS $$
declare
    v_user record;
    v_detail_id int;
begin
    select * into v_user from Users where Логин = p_login;

    if not found then
        return query select null::int, null::varchar, null::varchar, 'NOT_FOUND'::varchar;
        return;
    end if;

    if v_user.Статус = 'Заблокирован' then
        return query select v_user.ID, v_user.ФИО, v_user.Роль, 'BLOCKED'::varchar;
        return;
    end if;

    if v_user.Пароль = p_password then
        update Users set failed_attempts = 0 where ID = v_user.ID;
        return query select v_user.ID, v_user.ФИО, v_user.Роль, 'SUCCESS'::varchar;
    else
        update Users 
        set failed_attempts = failed_attempts + 1 
        where ID = v_user.ID;

        if (v_user.failed_attempts + 1) >= 3 then
            update Users set Статус = 'Заблокирован' where ID = v_user.ID;

            insert into Details_of_Events (Название)
            values ('АВТОБЛОКИРОВКА: 3 неудачные попытки входа для логина "' || p_login || '"')
            returning ID into v_detail_id;

            insert into List_of_Events (Тип, Дата, Время, Детали_события_ID, Пользователь_ID)
            values ('Безопасность', current_date, current_time, v_detail_id, v_user.ID);

            return query select v_user.ID, v_user.ФИО, v_user.Роль, 'BLOCKED'::varchar;
        else
            return query select v_user.ID, v_user.ФИО, v_user.Роль, 'WRONG_PASSWORD'::varchar;
        end if;
    end if;
end;
$$;


ALTER FUNCTION public.check_user_login(p_login character varying, p_password character varying) OWNER TO postgres;

--
-- TOC entry 251 (class 1255 OID 16673)
-- Name: log_device_status_change(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.log_device_status_change() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
declare
new_detail_id int;
event_description text;
begin
if OLD.Статус is distinct from NEW.Статус then
event_description := ' Устройство "' || NEW.Название || '" изменило статус c "' ||OLD.Статус || '" на "' ||NEW.Статус || '"';

insert into Details_of_Events (Название)
values (event_description)
returning ID into new_detail_id;

INSERT INTO List_of_Events (Тип, Дата, Время, Детали_события_ID, Пользователь_ID)
values (
'Изменение статуса', CURRENT_DATE, CURRENT_TIME, new_detail_id, 1
);
end if;

return new;
end;
$$;


ALTER FUNCTION public.log_device_status_change() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 241 (class 1259 OID 16537)
-- Name: actions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.actions (
    id integer NOT NULL,
    "Название" character varying(100) NOT NULL,
    "Устройство_id" integer
);


ALTER TABLE public.actions OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 16536)
-- Name: actions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.actions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.actions_id_seq OWNER TO postgres;

--
-- TOC entry 5189 (class 0 OID 0)
-- Dependencies: 240
-- Name: actions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.actions_id_seq OWNED BY public.actions.id;


--
-- TOC entry 244 (class 1259 OID 16564)
-- Name: details_of_events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.details_of_events (
    id integer NOT NULL,
    "Название" character varying(200) NOT NULL
);


ALTER TABLE public.details_of_events OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 16563)
-- Name: details_of_events_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.details_of_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.details_of_events_id_seq OWNER TO postgres;

--
-- TOC entry 5191 (class 0 OID 0)
-- Dependencies: 243
-- Name: details_of_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.details_of_events_id_seq OWNED BY public.details_of_events.id;


--
-- TOC entry 232 (class 1259 OID 16471)
-- Name: dev_skills; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dev_skills (
    id integer NOT NULL,
    "Название" character varying(100) NOT NULL
);


ALTER TABLE public.dev_skills OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16470)
-- Name: dev_skills_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dev_skills_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dev_skills_id_seq OWNER TO postgres;

--
-- TOC entry 5193 (class 0 OID 0)
-- Dependencies: 231
-- Name: dev_skills_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dev_skills_id_seq OWNED BY public.dev_skills.id;


--
-- TOC entry 230 (class 1259 OID 16451)
-- Name: devices; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.devices (
    id integer NOT NULL,
    "Название" character varying(100) NOT NULL,
    "Модель" character varying(100),
    "Статус" character varying(20) NOT NULL,
    "Версия" character varying(40),
    "Тип_устройства_id" integer,
    "Комната_id" integer,
    "ip_адрес" character varying(15)
);


ALTER TABLE public.devices OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16450)
-- Name: devices_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.devices_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.devices_id_seq OWNER TO postgres;

--
-- TOC entry 5195 (class 0 OID 0)
-- Dependencies: 229
-- Name: devices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.devices_id_seq OWNED BY public.devices.id;


--
-- TOC entry 225 (class 1259 OID 16420)
-- Name: graphs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.graphs (
    id integer NOT NULL,
    "Название" character varying(100) NOT NULL
);


ALTER TABLE public.graphs OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16419)
-- Name: graphs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.graphs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.graphs_id_seq OWNER TO postgres;

--
-- TOC entry 5197 (class 0 OID 0)
-- Dependencies: 224
-- Name: graphs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.graphs_id_seq OWNED BY public.graphs.id;


--
-- TOC entry 246 (class 1259 OID 16573)
-- Name: list_of_events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.list_of_events (
    id integer NOT NULL,
    "Тип" character varying(30) NOT NULL,
    "Дата" date NOT NULL,
    "Время" time without time zone,
    "Детали_события_id" integer,
    "Пользователь_id" integer
);


ALTER TABLE public.list_of_events OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 16572)
-- Name: list_of_events_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.list_of_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.list_of_events_id_seq OWNER TO postgres;

--
-- TOC entry 5199 (class 0 OID 0)
-- Dependencies: 245
-- Name: list_of_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.list_of_events_id_seq OWNED BY public.list_of_events.id;


--
-- TOC entry 248 (class 1259 OID 16593)
-- Name: patterns; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patterns (
    id integer NOT NULL,
    "Название" character varying(50) NOT NULL
);


ALTER TABLE public.patterns OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 16592)
-- Name: patterns_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.patterns_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.patterns_id_seq OWNER TO postgres;

--
-- TOC entry 5201 (class 0 OID 0)
-- Dependencies: 247
-- Name: patterns_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.patterns_id_seq OWNED BY public.patterns.id;


--
-- TOC entry 222 (class 1259 OID 16398)
-- Name: rooms; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rooms (
    id integer NOT NULL,
    "Название" character varying(100) NOT NULL
);


ALTER TABLE public.rooms OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16397)
-- Name: rooms_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.rooms_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.rooms_id_seq OWNER TO postgres;

--
-- TOC entry 5203 (class 0 OID 0)
-- Dependencies: 221
-- Name: rooms_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.rooms_id_seq OWNED BY public.rooms.id;


--
-- TOC entry 237 (class 1259 OID 16502)
-- Name: scenarios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.scenarios (
    id integer NOT NULL,
    "Название" character varying(50) NOT NULL,
    "Статус" character varying(20) NOT NULL,
    "Триггер_id" integer
);


ALTER TABLE public.scenarios OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 16550)
-- Name: scenarios_actions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.scenarios_actions (
    "Сценарий_id" integer,
    "Действие_id" integer
);


ALTER TABLE public.scenarios_actions OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 16501)
-- Name: scenarios_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.scenarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.scenarios_id_seq OWNER TO postgres;

--
-- TOC entry 5206 (class 0 OID 0)
-- Dependencies: 236
-- Name: scenarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.scenarios_id_seq OWNED BY public.scenarios.id;


--
-- TOC entry 239 (class 1259 OID 16517)
-- Name: schedule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.schedule (
    id integer NOT NULL,
    "День_недели" character varying(20) NOT NULL,
    "Время_пробуждения" time without time zone,
    "Время_отбоя" time without time zone,
    "Время_выхода" time without time zone,
    "Время_возвращения" time without time zone,
    "График_id" integer,
    "Сценарий_id" integer,
    CONSTRAINT check_day_of_week CHECK ((("День_недели")::text = ANY ((ARRAY['понедельник'::character varying, 'вторник'::character varying, 'среда'::character varying, 'четверг'::character varying, 'пятница'::character varying, 'суббота'::character varying, 'воскресенье'::character varying])::text[])))
);


ALTER TABLE public.schedule OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 16516)
-- Name: schedule_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.schedule_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.schedule_id_seq OWNER TO postgres;

--
-- TOC entry 5208 (class 0 OID 0)
-- Dependencies: 238
-- Name: schedule_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.schedule_id_seq OWNED BY public.schedule.id;


--
-- TOC entry 249 (class 1259 OID 16601)
-- Name: structure_of_patterns; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.structure_of_patterns (
    "Паттерн_id" integer,
    "Устройство_id" integer,
    "Температура" numeric(5,2),
    "Уровень_освещения" integer,
    CONSTRAINT check_level_of_light CHECK ((("Уровень_освещения" >= 0) AND ("Уровень_освещения" <= 100)))
);


ALTER TABLE public.structure_of_patterns OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16493)
-- Name: triggers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.triggers (
    id integer NOT NULL,
    "Тип" character varying(30) NOT NULL
);


ALTER TABLE public.triggers OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 16492)
-- Name: triggers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.triggers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.triggers_id_seq OWNER TO postgres;

--
-- TOC entry 5211 (class 0 OID 0)
-- Dependencies: 234
-- Name: triggers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.triggers_id_seq OWNED BY public.triggers.id;


--
-- TOC entry 233 (class 1259 OID 16479)
-- Name: type_dev_skills; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.type_dev_skills (
    "Тип_устройства_id" integer,
    "Способность_id" integer
);


ALTER TABLE public.type_dev_skills OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16442)
-- Name: types_of_devices; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.types_of_devices (
    id integer NOT NULL,
    "Название" character varying(100) NOT NULL
);


ALTER TABLE public.types_of_devices OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16441)
-- Name: types_of_devices_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.types_of_devices_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.types_of_devices_id_seq OWNER TO postgres;

--
-- TOC entry 5214 (class 0 OID 0)
-- Dependencies: 227
-- Name: types_of_devices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.types_of_devices_id_seq OWNED BY public.types_of_devices.id;


--
-- TOC entry 220 (class 1259 OID 16387)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    "ФИО" character varying(100) NOT NULL,
    "Роль" character varying(30) DEFAULT 'Пользователь'::character varying NOT NULL,
    "Статус" character varying(20) DEFAULT 'Активен'::character varying NOT NULL,
    "Логин" character varying(100) NOT NULL,
    "Пароль" character varying(255) NOT NULL,
    failed_attempts integer DEFAULT 0
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16428)
-- Name: users_graphs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users_graphs (
    "Пользователь_id" integer,
    "График_id" integer
);


ALTER TABLE public.users_graphs OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16386)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- TOC entry 5217 (class 0 OID 0)
-- Dependencies: 219
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 223 (class 1259 OID 16406)
-- Name: users_rooms; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users_rooms (
    "Пользователь_id" integer,
    "Комната_id" integer
);


ALTER TABLE public.users_rooms OWNER TO postgres;

--
-- TOC entry 4951 (class 2604 OID 16540)
-- Name: actions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.actions ALTER COLUMN id SET DEFAULT nextval('public.actions_id_seq'::regclass);


--
-- TOC entry 4952 (class 2604 OID 16567)
-- Name: details_of_events id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.details_of_events ALTER COLUMN id SET DEFAULT nextval('public.details_of_events_id_seq'::regclass);


--
-- TOC entry 4947 (class 2604 OID 16474)
-- Name: dev_skills id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dev_skills ALTER COLUMN id SET DEFAULT nextval('public.dev_skills_id_seq'::regclass);


--
-- TOC entry 4946 (class 2604 OID 16454)
-- Name: devices id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.devices ALTER COLUMN id SET DEFAULT nextval('public.devices_id_seq'::regclass);


--
-- TOC entry 4944 (class 2604 OID 16423)
-- Name: graphs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.graphs ALTER COLUMN id SET DEFAULT nextval('public.graphs_id_seq'::regclass);


--
-- TOC entry 4953 (class 2604 OID 16576)
-- Name: list_of_events id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.list_of_events ALTER COLUMN id SET DEFAULT nextval('public.list_of_events_id_seq'::regclass);


--
-- TOC entry 4954 (class 2604 OID 16596)
-- Name: patterns id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patterns ALTER COLUMN id SET DEFAULT nextval('public.patterns_id_seq'::regclass);


--
-- TOC entry 4943 (class 2604 OID 16401)
-- Name: rooms id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rooms ALTER COLUMN id SET DEFAULT nextval('public.rooms_id_seq'::regclass);


--
-- TOC entry 4949 (class 2604 OID 16505)
-- Name: scenarios id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.scenarios ALTER COLUMN id SET DEFAULT nextval('public.scenarios_id_seq'::regclass);


--
-- TOC entry 4950 (class 2604 OID 16520)
-- Name: schedule id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.schedule ALTER COLUMN id SET DEFAULT nextval('public.schedule_id_seq'::regclass);


--
-- TOC entry 4948 (class 2604 OID 16496)
-- Name: triggers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.triggers ALTER COLUMN id SET DEFAULT nextval('public.triggers_id_seq'::regclass);


--
-- TOC entry 4945 (class 2604 OID 16445)
-- Name: types_of_devices id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.types_of_devices ALTER COLUMN id SET DEFAULT nextval('public.types_of_devices_id_seq'::regclass);


--
-- TOC entry 4939 (class 2604 OID 16390)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 5173 (class 0 OID 16537)
-- Dependencies: 241
-- Data for Name: actions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.actions (id, "Название", "Устройство_id") FROM stdin;
1	Выключить свет в гостиной	2
2	Выключить умную розетку	3
3	Включить ночник на минимум	1
\.


--
-- TOC entry 5176 (class 0 OID 16564)
-- Dependencies: 244
-- Data for Name: details_of_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.details_of_events (id, "Название") FROM stdin;
1	 Устройство "Ночник Yeelight" изменило статус c "ВЫКЛ" на "ВКЛ"
2	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
3	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
4	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
5	 Устройство "Люстра Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
6	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
7	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
8	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
9	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
10	 Устройство "Люстра Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
11	 Устройство "Люстра Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
12	 Устройство "Люстра Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
13	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
14	 Устройство "Люстра Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
15	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
16	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
17	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
18	 Устройство "Люстра Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
19	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
20	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
21	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
22	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
23	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
24	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
25	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
26	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
27	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
28	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
29	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
30	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
31	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
32	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
33	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
34	 Устройство "Гео-датчик" изменило статус c "ВКЛ" на "Дом НЕ пуст"
35	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
36	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
37	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
38	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
39	 Устройство "Ночник Yeelight" изменило статус c "ВКЛ" на "ВЫКЛ"
40	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
41	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
42	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
43	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
44	 Устройство "Ночник Yeelight" изменило статус c "ВЫКЛ" на "ВКЛ"
45	 Устройство "Гео-датчик" изменило статус c "Дом НЕ пуст" на "Дом пуст"
46	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
47	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
48	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
49	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
50	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
51	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
52	 Устройство "Люстра Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
53	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
54	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
55	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
56	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
57	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
58	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
59	 Устройство "Датчик утечки газа" изменило статус c "ОК" на "АВАРИЯ"
60	 Устройство "Ночник Yeelight" изменило статус c "ВКЛ" на "ВЫКЛ"
61	 Устройство "Датчик утечки газа" изменило статус c "АВАРИЯ" на "ОК"
62	 Устройство "Люстра Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
63	 Устройство "Датчик утечки газа" изменило статус c "ОК" на "НОРМА"
64	 Устройство "Гео-датчик" изменило статус c "Дом пуст" на "ЕСТЬ ЛЮДИ"
65	 Устройство "Гео-датчик" изменило статус c "ЕСТЬ ЛЮДИ" на "ДОМ ПУСТ"
66	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
67	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
68	 Устройство "Гео-датчик" изменило статус c "ДОМ ПУСТ" на "ЕСТЬ ЛЮДИ"
69	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
70	 Устройство "Гео-датчик" изменило статус c "ЕСТЬ ЛЮДИ" на "ДОМ ПУСТ"
71	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
72	 Устройство "Гео-датчик" изменило статус c "ДОМ ПУСТ" на "ЕСТЬ ЛЮДИ"
73	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
74	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
75	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
76	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
77	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
78	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
79	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
80	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
81	 Устройство "Гео-датчик" изменило статус c "ЕСТЬ ЛЮДИ" на "ДОМ ПУСТ"
82	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
83	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
84	 Устройство "Гео-датчик" изменило статус c "ДОМ ПУСТ" на "ЕСТЬ ЛЮДИ"
85	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
86	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
87	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
88	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
89	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
90	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
91	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
92	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
93	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
94	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
95	 Устройство "Ночник Yeelight" изменило статус c "ВЫКЛ" на "ВКЛ"
96	 Устройство "Ночник Yeelight" изменило статус c "ВКЛ" на "ВЫКЛ"
97	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
98	 Устройство "Люстра Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
99	 Устройство "Люстра Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
100	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
101	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
102	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
103	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
104	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
105	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
106	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
107	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
108	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
109	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
110	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
111	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
112	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
113	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
114	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
115	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
116	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
117	 Устройство "Ночник Yeelight" изменило статус c "ВЫКЛ" на "ВКЛ"
118	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
119	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
120	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
121	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
122	 Устройство "Ночник Yeelight" изменило статус c "ВКЛ" на "ВЫКЛ"
123	 Устройство "Ночник Yeelight" изменило статус c "ВЫКЛ" на "ВКЛ"
124	 Устройство "Ночник Yeelight" изменило статус c "ВКЛ" на "ВЫКЛ"
125	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
126	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
127	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
128	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
129	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
130	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
131	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
132	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
133	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
134	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
135	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
136	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
137	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
138	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
139	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
140	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
141	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
142	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
143	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
144	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
145	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
146	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
147	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
148	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
149	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
150	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
151	 Устройство "Ночник Yeelight" изменило статус c "ВЫКЛ" на "ВКЛ"
152	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
153	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
154	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
155	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
156	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
157	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
158	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
159	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
160	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
161	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
162	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
163	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
164	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
165	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
166	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
167	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
168	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
169	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
170	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
171	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
172	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
173	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
174	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
175	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
176	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
177	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
178	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
179	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
180	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
181	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
182	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
183	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
184	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
185	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
186	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
187	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
188	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
189	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
190	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
191	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
192	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
193	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
194	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
195	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
196	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
197	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
198	 Устройство "Люстра Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
199	 Устройство "Люстра Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
200	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
201	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
202	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
203	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
204	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
205	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
206	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
207	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
208	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
209	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
210	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
211	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
212	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
213	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
214	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
215	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
216	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
217	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
218	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
219	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
220	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
221	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
222	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
223	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
224	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
225	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
226	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
227	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
228	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
229	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
230	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
231	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
232	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
233	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
234	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
235	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
236	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
237	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
238	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
239	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
240	 Устройство "Ночник Yeelight" изменило статус c "ВКЛ" на "ВЫКЛ"
241	 Устройство "Люстра Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
242	 Устройство "Люстра Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
243	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
244	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
245	 Устройство "Ночник Yeelight" изменило статус c "ВЫКЛ" на "ВКЛ"
246	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
247	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
248	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
249	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
250	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
251	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
252	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
253	 Устройство "Ночник Yeelight" изменило статус c "ВКЛ" на "ВЫКЛ"
254	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
255	 Устройство "Ночник Yeelight" изменило статус c "ВЫКЛ" на "ВКЛ"
256	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
257	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
258	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
259	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
260	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
261	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
262	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
263	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
264	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
265	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
266	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
267	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
268	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
269	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
270	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
271	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
272	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
273	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
274	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
275	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
276	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
277	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
278	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
279	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
280	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
281	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
282	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
283	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
284	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
285	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
286	 Устройство "Ночник Спальня 2" изменило статус c "ВЫКЛ" на "ВКЛ"
287	 Устройство "Ночник Спальня 2" изменило статус c "ВКЛ" на "ВЫКЛ"
288	 Устройство "Телевизор в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
289	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
290	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
291	 Устройство "Умная розетка" изменило статус c "ВЫКЛ" на "ВКЛ"
292	АВТОБЛОКИРОВКА: 3 неудачные попытки входа для логина "Hehehaha08"
293	 Устройство "Свет в гостиной" изменило статус c "ВЫКЛ" на "ВКЛ"
294	 Устройство "Свет в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
295	 Устройство "Телевизор в гостиной" изменило статус c "ВКЛ" на "ВЫКЛ"
296	 Устройство "Умная розетка" изменило статус c "ВКЛ" на "ВЫКЛ"
\.


--
-- TOC entry 5164 (class 0 OID 16471)
-- Dependencies: 232
-- Data for Name: dev_skills; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dev_skills (id, "Название") FROM stdin;
1	Включение / Выключение
2	Регулировка яркости
3	Контроль температуры
4	Контроль утечки газа
\.


--
-- TOC entry 5162 (class 0 OID 16451)
-- Dependencies: 230
-- Data for Name: devices; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.devices (id, "Название", "Модель", "Статус", "Версия", "Тип_устройства_id", "Комната_id", "ip_адрес") FROM stdin;
9	Датчик утечки газа	GUARD 7.1	НОРМА	\N	2	3	\N
1	Ночник Yeelight	Yeelight LED Bulb 1s	ВКЛ	\N	1	1	192.168.1.45
5	Люстра Спальня 2	Yeelight Ceiling	ВЫКЛ	\N	1	4	\N
4	Ночник Спальня 2	Yeelight Smart Bulb W4 light	ВЫКЛ	\N	1	4	192.168.9.246
6	Кондиционер в гостиной	Haier HSU-09HRM303	ВКЛ	\N	3	2	\N
2	Свет в гостиной	Smart Lamp	ВЫКЛ	\N	1	2	\N
7	Телевизор в гостиной	Xiaomi TV A Pro55 2026	ВЫКЛ	\N	4	2	\N
3	Умная розетка	Xiaomi Smart Plug	ВЫКЛ	\N	2	3	\N
8	Гео-датчик	OCO 2077.xs	ЕСТЬ ЛЮДИ	\N	5	2	\N
\.


--
-- TOC entry 5157 (class 0 OID 16420)
-- Dependencies: 225
-- Data for Name: graphs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.graphs (id, "Название") FROM stdin;
1	Рабочий график (Будни)
2	График выходного дня
\.


--
-- TOC entry 5178 (class 0 OID 16573)
-- Dependencies: 246
-- Data for Name: list_of_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.list_of_events (id, "Тип", "Дата", "Время", "Детали_события_id", "Пользователь_id") FROM stdin;
1	Изменение статуса	2026-11-19	18:56:21.222646	1	1
2	Изменение статуса	2026-11-21	20:07:16.729875	2	1
3	Изменение статуса	2026-11-21	20:07:44.636001	3	1
4	Изменение статуса	2026-11-21	20:07:54.71995	4	1
5	Изменение статуса	2026-11-21	20:08:11.770511	5	1
6	Изменение статуса	2026-11-21	20:08:17.603537	6	1
7	Изменение статуса	2026-11-21	20:08:55.719018	7	1
8	Изменение статуса	2026-11-21	20:10:16.851163	8	1
9	Изменение статуса	2026-11-21	20:10:22.401537	9	1
10	Изменение статуса	2026-11-21	20:21:43.188357	10	1
11	Изменение статуса	2026-11-21	20:24:16.948052	11	1
12	Изменение статуса	2026-11-21	20:24:25.127168	12	1
13	Изменение статуса	2026-11-21	20:24:25.164091	13	1
14	Изменение статуса	2026-11-21	20:26:58.373754	14	1
15	Изменение статуса	2026-11-21	20:27:07.84959	15	1
16	Изменение статуса	2026-11-21	20:27:13.441422	16	1
17	Изменение статуса	2026-11-21	20:27:13.477406	17	1
18	Изменение статуса	2026-11-21	20:27:13.549183	18	1
19	Изменение статуса	2026-11-22	11:06:37.125918	19	1
20	Изменение статуса	2026-11-22	11:07:15.438546	20	1
21	Изменение статуса	2026-11-22	11:17:17.410254	21	1
22	Изменение статуса	2026-11-22	22:29:30.715925	22	1
23	Изменение статуса	2026-11-23	15:31:06.747383	23	1
24	Изменение статуса	2026-11-23	15:31:09.091359	24	1
25	Изменение статуса	2026-11-23	15:42:44.802873	25	1
26	Изменение статуса	2026-11-23	15:48:49.595097	26	1
27	Изменение статуса	2026-11-23	15:48:51.119416	27	1
28	Изменение статуса	2026-11-23	15:48:53.83071	28	1
29	Изменение статуса	2026-11-23	15:49:11.496267	29	1
30	Изменение статуса	2026-11-23	15:49:11.527615	30	1
31	Изменение статуса	2026-11-23	15:50:46.185865	31	1
32	Изменение статуса	2026-11-23	15:50:50.073123	32	1
33	Изменение статуса	2026-11-23	15:50:50.618391	33	1
34	Изменение статуса	2026-11-23	14:58:50.607295	34	1
35	Изменение статуса	2026-11-23	16:19:39.527706	35	1
36	Изменение статуса	2026-11-23	16:23:20.908937	36	1
37	Изменение статуса	2026-11-23	16:23:22.231294	37	1
38	Изменение статуса	2026-11-23	19:04:36.109166	38	1
39	Изменение статуса	2026-11-23	19:04:58.273241	39	1
40	Изменение статуса	2026-11-23	19:05:46.475575	40	1
41	Изменение статуса	2026-11-23	19:05:46.52024	41	1
42	Изменение статуса	2026-11-23	19:06:15.648714	42	1
43	Изменение статуса	2026-11-23	19:06:15.696387	43	1
44	Изменение статуса	2026-11-23	19:06:15.739286	44	1
45	Изменение статуса	2026-11-23	18:08:51.950805	45	1
46	Изменение статуса	2026-11-23	19:13:01.993446	46	1
47	Изменение статуса	2026-11-23	19:13:03.042701	47	1
48	Изменение статуса	2026-11-23	19:13:05.073962	48	1
49	Изменение статуса	2026-11-23	19:13:07.323686	49	1
50	Изменение статуса	2026-11-23	19:14:27.174695	50	1
51	Изменение статуса	2026-11-23	19:14:36.014046	51	1
52	Изменение статуса	2026-11-23	19:14:37.309022	52	1
53	Изменение статуса	2026-11-23	19:17:08.740257	53	1
54	Изменение статуса	2026-11-23	19:17:11.867176	54	1
55	Изменение статуса	2026-11-23	19:17:13.0256	55	1
56	Изменение статуса	2026-11-23	19:17:17.989901	56	1
57	Изменение статуса	2026-11-23	19:17:30.032818	57	1
58	Изменение статуса	2026-11-23	19:17:31.292459	58	1
59	Изменение статуса	2026-11-25	17:58:43.541463	59	1
60	Изменение статуса	2026-11-25	18:58:46.912092	60	1
61	Изменение статуса	2026-11-25	17:59:50.862707	61	1
62	Изменение статуса	2026-11-25	19:00:12.955332	62	1
63	Изменение статуса	2026-11-25	18:01:11.585932	63	1
64	Изменение статуса	2026-11-25	18:06:56.279937	64	1
65	Изменение статуса	2026-11-25	19:35:48.591965	65	1
66	Изменение статуса	2026-11-25	20:35:58.821288	66	1
67	Изменение статуса	2026-11-25	20:36:00.183999	67	1
68	Изменение статуса	2026-11-25	19:36:21.189215	68	1
69	Изменение статуса	2026-11-25	20:36:36.395375	69	1
70	Изменение статуса	2026-11-25	19:36:44.729722	70	1
71	Изменение статуса	2026-11-25	20:36:45.352212	71	1
72	Изменение статуса	2026-11-25	19:37:19.62935	72	1
73	Изменение статуса	2026-11-25	20:37:26.252007	73	1
74	Изменение статуса	2026-11-25	20:37:26.770156	74	1
75	Изменение статуса	2026-11-25	20:37:27.700448	75	1
76	Изменение статуса	2026-11-25	20:37:28.315103	76	1
77	Изменение статуса	2026-11-25	20:37:29.053813	77	1
78	Изменение статуса	2026-11-25	20:38:08.701499	78	1
79	Изменение статуса	2026-11-25	20:45:31.571304	79	1
80	Изменение статуса	2026-11-25	20:45:32.015262	80	1
81	Изменение статуса	2026-11-25	19:45:53.600349	81	1
82	Изменение статуса	2026-11-25	20:45:55.551878	82	1
83	Изменение статуса	2026-11-25	20:45:55.626961	83	1
84	Изменение статуса	2026-11-25	19:47:14.933262	84	1
85	Изменение статуса	2026-11-25	20:47:21.781891	85	1
86	Изменение статуса	2026-11-25	20:47:21.848241	86	1
87	Изменение статуса	2026-11-25	20:48:51.286355	87	1
88	Изменение статуса	2026-11-25	20:48:53.951448	88	1
89	Изменение статуса	2026-11-25	20:52:32.059414	89	1
90	Изменение статуса	2026-11-26	16:20:09.792075	90	1
91	Изменение статуса	2026-11-26	16:20:10.610185	91	1
92	Изменение статуса	2026-11-26	16:20:13.965074	92	1
93	Изменение статуса	2026-11-26	16:20:17.374514	93	1
94	Изменение статуса	2026-11-26	16:20:18.188023	94	1
95	Изменение статуса	2026-11-26	16:20:28.139006	95	1
96	Изменение статуса	2026-11-26	16:20:28.743192	96	1
97	Изменение статуса	2026-11-26	16:20:32.153942	97	1
98	Изменение статуса	2026-11-26	16:20:32.754506	98	1
99	Изменение статуса	2026-11-26	16:20:33.271013	99	1
100	Изменение статуса	2026-11-26	16:21:15.809549	100	1
101	Изменение статуса	2026-11-26	16:21:17.406996	101	1
102	Изменение статуса	2026-11-26	16:22:20.238102	102	1
103	Изменение статуса	2026-11-26	16:22:21.355554	103	1
104	Изменение статуса	2026-11-26	16:22:21.993525	104	1
105	Изменение статуса	2026-11-26	16:22:23.434054	105	1
106	Изменение статуса	2026-11-26	16:22:27.360809	106	1
107	Изменение статуса	2026-11-26	16:22:30.074297	107	1
108	Изменение статуса	2026-11-26	16:25:42.220695	108	1
109	Изменение статуса	2026-11-26	16:25:43.620073	109	1
110	Изменение статуса	2026-11-26	16:25:44.368618	110	1
111	Изменение статуса	2026-11-26	16:25:45.357692	111	1
112	Изменение статуса	2026-11-26	16:25:46.849673	112	1
113	Изменение статуса	2026-11-26	16:25:47.305118	113	1
114	Изменение статуса	2026-11-26	16:46:23.198618	114	1
115	Изменение статуса	2026-11-26	16:46:24.730719	115	1
116	Изменение статуса	2026-11-26	16:46:26.08424	116	1
117	Изменение статуса	2026-11-26	16:47:30.726481	117	1
118	Изменение статуса	2026-11-26	16:47:30.85162	118	1
119	Изменение статуса	2026-11-26	16:47:41.520607	119	1
120	Изменение статуса	2026-11-26	16:47:42.061226	120	1
121	Изменение статуса	2026-11-26	16:47:42.99507	121	1
122	Изменение статуса	2026-11-26	16:47:45.892788	122	1
123	Изменение статуса	2026-11-26	16:47:46.371075	123	1
124	Изменение статуса	2026-11-26	16:47:47.555728	124	1
125	Изменение статуса	2026-11-26	16:47:52.005574	125	1
126	Изменение статуса	2026-11-26	16:47:52.075439	126	1
127	Изменение статуса	2026-11-26	16:48:19.12525	127	1
128	Изменение статуса	2026-11-26	16:48:19.750679	128	1
129	Изменение статуса	2026-11-26	16:48:20.906761	129	1
130	Изменение статуса	2026-11-26	17:06:43.091066	130	1
131	Изменение статуса	2026-11-26	17:06:43.691412	131	1
132	Изменение статуса	2026-11-26	17:06:44.174106	132	1
133	Изменение статуса	2026-11-26	17:06:44.674049	133	1
134	Изменение статуса	2026-11-26	17:07:02.42289	134	1
135	Изменение статуса	2026-11-26	17:07:03.270106	135	1
136	Изменение статуса	2026-11-26	17:07:12.38355	136	1
137	Изменение статуса	2026-11-26	17:07:14.908573	137	1
138	Изменение статуса	2026-11-26	17:07:16.780598	138	1
139	Изменение статуса	2026-11-26	17:07:22.772471	139	1
140	Изменение статуса	2026-11-26	22:50:52.68453	140	1
141	Изменение статуса	2026-11-26	22:50:54.482808	141	1
142	Изменение статуса	2026-11-26	22:50:59.210895	142	1
143	Изменение статуса	2026-11-26	22:51:26.298854	143	1
144	Изменение статуса	2026-11-26	22:51:33.530435	144	1
145	Изменение статуса	2026-11-26	22:51:37.072533	145	1
146	Изменение статуса	2026-11-26	22:52:00.958274	146	1
147	Изменение статуса	2026-11-26	22:52:23.775178	147	1
148	Изменение статуса	2026-11-26	22:52:24.817856	148	1
149	Изменение статуса	2026-11-26	22:52:31.685842	149	1
150	Изменение статуса	2026-11-26	22:52:37.897984	150	1
151	Изменение статуса	2026-11-26	22:52:46.740838	151	1
152	Изменение статуса	2026-11-26	22:52:57.461468	152	1
153	Изменение статуса	2026-11-26	22:52:59.305623	153	1
154	Изменение статуса	2026-11-26	22:53:39.893184	154	1
155	Изменение статуса	2026-11-26	23:00:52.804656	155	1
156	Изменение статуса	2026-11-26	23:01:38.011567	156	1
157	Изменение статуса	2026-11-26	23:01:39.107857	157	1
158	Изменение статуса	2026-11-26	23:01:49.158761	158	1
159	Изменение статуса	2026-11-26	23:05:07.212364	159	1
160	Изменение статуса	2026-11-26	23:05:22.150023	160	1
161	Изменение статуса	2026-11-26	23:05:45.38857	161	1
162	Изменение статуса	2026-11-26	23:06:06.966091	162	1
163	Изменение статуса	2026-11-26	23:06:07.532617	163	1
164	Изменение статуса	2026-11-26	23:06:08.623193	164	1
165	Изменение статуса	2026-11-26	23:06:10.682749	165	1
166	Изменение статуса	2026-11-26	23:06:14.96795	166	1
167	Изменение статуса	2026-11-26	23:06:47.283648	167	1
168	Изменение статуса	2026-11-26	23:07:17.783863	168	1
169	Изменение статуса	2026-11-26	23:07:21.765752	169	1
170	Изменение статуса	2026-11-26	23:07:26.055778	170	1
171	Изменение статуса	2026-11-26	23:07:30.506032	171	1
172	Изменение статуса	2026-11-26	23:07:32.491509	172	1
173	Изменение статуса	2026-11-26	23:07:36.887075	173	1
174	Изменение статуса	2026-11-26	23:07:45.89178	174	1
175	Изменение статуса	2026-11-26	23:07:47.703158	175	1
176	Изменение статуса	2026-11-26	23:08:44.522049	176	1
177	Изменение статуса	2026-11-26	23:09:23.367041	177	1
178	Изменение статуса	2026-11-26	23:09:36.000523	178	1
179	Изменение статуса	2026-11-26	23:09:36.125382	179	1
180	Изменение статуса	2026-11-26	23:10:33.628198	180	1
181	Изменение статуса	2026-11-26	23:10:39.650252	181	1
182	Изменение статуса	2026-11-26	23:10:50.64584	182	1
183	Изменение статуса	2026-11-26	23:11:05.607608	183	1
184	Изменение статуса	2026-11-26	23:11:17.089307	184	1
185	Изменение статуса	2026-11-26	23:11:21.746641	185	1
186	Изменение статуса	2026-11-26	23:11:48.981979	186	1
187	Изменение статуса	2026-11-27	11:40:59.854152	187	1
188	Изменение статуса	2026-11-27	11:41:15.996312	188	1
189	Изменение статуса	2026-11-27	11:41:26.34033	189	1
190	Изменение статуса	2026-11-27	11:41:28.276694	190	1
191	Изменение статуса	2026-11-27	11:41:31.667717	191	1
192	Изменение статуса	2026-11-27	11:41:33.558803	192	1
193	Изменение статуса	2026-11-27	11:41:37.400123	193	1
194	Изменение статуса	2026-11-27	11:41:39.895335	194	1
195	Изменение статуса	2026-11-27	11:42:02.371768	195	1
196	Изменение статуса	2026-11-27	11:42:18.690364	196	1
197	Изменение статуса	2026-11-27	11:42:34.84319	197	1
198	Изменение статуса	2026-11-27	11:42:45.737039	198	1
199	Изменение статуса	2026-11-27	11:42:46.90753	199	1
200	Изменение статуса	2026-11-27	11:42:53.081818	200	1
201	Изменение статуса	2026-11-27	11:42:54.337253	201	1
202	Изменение статуса	2026-11-27	11:43:12.606002	202	1
203	Изменение статуса	2026-11-27	11:43:38.431461	203	1
204	Изменение статуса	2026-11-27	11:43:43.486561	204	1
205	Изменение статуса	2026-11-27	11:44:08.231947	205	1
206	Изменение статуса	2026-11-27	11:45:18.126671	206	1
207	Изменение статуса	2026-11-27	11:45:25.818471	207	1
208	Изменение статуса	2026-11-27	11:45:45.521969	208	1
209	Изменение статуса	2026-11-27	11:45:45.742075	209	1
210	Изменение статуса	2026-11-27	11:46:16.992508	210	1
211	Изменение статуса	2026-11-27	11:46:26.528859	211	1
212	Изменение статуса	2026-11-27	11:46:27.244503	212	1
213	Изменение статуса	2026-11-27	11:46:29.045686	213	1
214	Изменение статуса	2026-11-27	11:46:31.853311	214	1
215	Изменение статуса	2026-11-27	11:46:39.73059	215	1
216	Изменение статуса	2026-11-27	11:46:42.505257	216	1
217	Изменение статуса	2026-11-27	11:46:48.351385	217	1
218	Изменение статуса	2026-11-27	11:47:19.352309	218	1
219	Изменение статуса	2026-11-27	11:47:26.878339	219	1
220	Изменение статуса	2026-11-27	11:47:34.312649	220	1
221	Изменение статуса	2026-11-27	11:47:35.689408	221	1
222	Изменение статуса	2026-11-27	11:47:37.303008	222	1
223	Изменение статуса	2026-11-27	11:47:40.651948	223	1
224	Изменение статуса	2026-11-27	11:47:43.566426	224	1
225	Изменение статуса	2026-11-27	11:47:46.743813	225	1
226	Изменение статуса	2026-11-27	11:47:49.788155	226	1
227	Изменение статуса	2026-11-27	11:47:53.507976	227	1
228	Изменение статуса	2026-11-27	11:48:05.111266	228	1
229	Изменение статуса	2026-11-27	11:48:21.991014	229	1
230	Изменение статуса	2026-11-27	11:48:28.862243	230	1
231	Изменение статуса	2026-11-27	11:48:28.979024	231	1
232	Изменение статуса	2026-11-27	11:48:59.828275	232	1
233	Изменение статуса	2026-11-27	11:49:42.671061	233	1
234	Изменение статуса	2026-11-27	11:49:52.671731	234	1
235	Изменение статуса	2026-11-27	15:25:20.281794	235	1
236	Изменение статуса	2026-11-27	15:25:23.529965	236	1
237	Изменение статуса	2026-11-27	15:25:24.928303	237	1
238	Изменение статуса	2026-11-27	15:25:31.666248	238	1
239	Изменение статуса	2026-11-27	15:25:32.415742	239	1
240	Изменение статуса	2026-11-27	15:25:38.886282	240	1
241	Изменение статуса	2026-11-27	15:25:45.838595	241	1
242	Изменение статуса	2026-11-27	15:25:47.197336	242	1
243	Изменение статуса	2026-11-27	15:25:47.89358	243	1
244	Изменение статуса	2026-11-27	15:25:49.472358	244	1
245	Изменение статуса	2026-11-27	15:26:05.671125	245	1
246	Изменение статуса	2026-11-27	15:26:05.737926	246	1
247	Изменение статуса	2026-11-27	15:26:07.525864	247	1
248	Изменение статуса	2026-11-27	15:26:07.558925	248	1
249	Изменение статуса	2026-11-27	15:26:42.397235	249	1
250	Изменение статуса	2026-11-27	15:26:43.403057	250	1
251	Изменение статуса	2026-11-27	15:26:44.12068	251	1
252	Изменение статуса	2026-11-27	15:26:46.70884	252	1
253	Изменение статуса	2026-11-27	15:26:48.57098	253	1
254	Изменение статуса	2026-11-27	15:26:51.118424	254	1
255	Изменение статуса	2026-11-27	15:45:55.643199	255	1
256	Изменение статуса	2026-11-27	15:45:55.705466	256	1
257	Изменение статуса	2026-11-27	18:45:46.013385	257	1
258	Изменение статуса	2026-11-27	18:45:51.293617	258	1
259	Изменение статуса	2026-11-27	18:46:29.747661	259	1
260	Изменение статуса	2026-11-27	18:46:42.718988	260	1
261	Изменение статуса	2026-11-27	18:47:49.897874	261	1
262	Изменение статуса	2026-11-27	18:49:47.704648	262	1
263	Изменение статуса	2026-11-27	18:49:47.746372	263	1
264	Изменение статуса	2026-11-27	18:51:44.946361	264	1
265	Изменение статуса	2026-11-27	18:52:56.000501	265	1
266	Изменение статуса	2026-11-27	18:53:38.851992	266	1
267	Изменение статуса	2026-11-27	18:55:42.779307	267	1
268	Изменение статуса	2026-11-27	18:55:45.638994	268	1
269	Изменение статуса	2026-11-27	18:56:24.28443	269	1
270	Изменение статуса	2026-11-27	18:56:30.809642	270	1
271	Изменение статуса	2026-11-27	18:56:32.105147	271	1
272	Изменение статуса	2026-11-27	18:56:42.534556	272	1
273	Изменение статуса	2026-11-27	18:56:42.991688	273	1
274	Изменение статуса	2026-11-27	18:56:47.643765	274	1
275	Изменение статуса	2026-11-27	18:58:18.614261	275	1
276	Изменение статуса	2026-11-27	18:58:20.006193	276	1
277	Изменение статуса	2026-11-27	18:58:22.907444	277	1
278	Изменение статуса	2026-11-27	19:11:30.278748	278	1
279	Изменение статуса	2026-11-27	19:11:35.935288	279	1
280	Изменение статуса	2026-11-27	19:11:39.569055	280	1
281	Изменение статуса	2026-11-27	19:11:44.982413	281	1
282	Изменение статуса	2026-11-27	19:12:57.139528	282	1
283	Изменение статуса	2026-11-27	19:13:03.556071	283	1
284	Изменение статуса	2026-11-27	19:13:12.280215	284	1
285	Изменение статуса	2026-11-27	19:13:17.358427	285	1
286	Изменение статуса	2026-11-27	19:13:21.6136	286	1
287	Изменение статуса	2026-11-27	19:13:43.107438	287	1
288	Изменение статуса	2026-11-27	19:14:02.599073	288	1
289	Изменение статуса	2026-11-27	19:14:02.639047	289	1
290	Изменение статуса	2026-11-27	19:14:06.829823	290	1
291	Изменение статуса	2026-11-27	19:14:07.362243	291	1
292	Безопасность	2026-11-28	13:47:33.328557	292	4
293	Изменение статуса	2026-11-28	16:41:09.319993	293	1
294	Изменение статуса	2026-11-28	16:41:10.674365	294	1
295	Изменение статуса	2026-11-28	16:41:11.620763	295	1
296	Изменение статуса	2026-11-28	16:41:16.838253	296	1
\.


--
-- TOC entry 5180 (class 0 OID 16593)
-- Dependencies: 248
-- Data for Name: patterns; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.patterns (id, "Название") FROM stdin;
1	Ночной комфорт
2	Дневная экономия энергии
\.


--
-- TOC entry 5154 (class 0 OID 16398)
-- Dependencies: 222
-- Data for Name: rooms; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.rooms (id, "Название") FROM stdin;
1	Спальня 1
2	Гостиная
3	Кухня
4	Спальня 2
\.


--
-- TOC entry 5169 (class 0 OID 16502)
-- Dependencies: 237
-- Data for Name: scenarios; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.scenarios (id, "Название", "Статус", "Триггер_id") FROM stdin;
1	Режим сна	Активен	1
2	ЭКО-режим	Активен	3
3	Аварийное отключение	Активен	2
4	Вечерний уют	Активен	4
\.


--
-- TOC entry 5174 (class 0 OID 16550)
-- Dependencies: 242
-- Data for Name: scenarios_actions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.scenarios_actions ("Сценарий_id", "Действие_id") FROM stdin;
1	1
1	2
1	3
2	2
\.


--
-- TOC entry 5171 (class 0 OID 16517)
-- Dependencies: 239
-- Data for Name: schedule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.schedule (id, "День_недели", "Время_пробуждения", "Время_отбоя", "Время_выхода", "Время_возвращения", "График_id", "Сценарий_id") FROM stdin;
1	понедельник	07:30:00	23:30:00	08:30:00	18:30:00	1	1
2	вторник	07:30:00	23:30:00	08:30:00	18:30:00	1	1
3	суббота	09:30:00	01:00:00	\N	\N	2	4
\.


--
-- TOC entry 5181 (class 0 OID 16601)
-- Dependencies: 249
-- Data for Name: structure_of_patterns; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.structure_of_patterns ("Паттерн_id", "Устройство_id", "Температура", "Уровень_освещения") FROM stdin;
1	1	20.50	15
2	2	18.00	0
\.


--
-- TOC entry 5167 (class 0 OID 16493)
-- Dependencies: 235
-- Data for Name: triggers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.triggers (id, "Тип") FROM stdin;
1	Наступление ночи (23:00)
2	Утечка газа на кухне
3	Отсутствие движения (30 мин)
4	Возвращение жильца домой
\.


--
-- TOC entry 5165 (class 0 OID 16479)
-- Dependencies: 233
-- Data for Name: type_dev_skills; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.type_dev_skills ("Тип_устройства_id", "Способность_id") FROM stdin;
1	1
1	2
3	1
3	3
2	1
4	1
\.


--
-- TOC entry 5160 (class 0 OID 16442)
-- Dependencies: 228
-- Data for Name: types_of_devices; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.types_of_devices (id, "Название") FROM stdin;
1	Освещение
2	Бытовая техника
3	Климат
4	Медиа
5	Местоположение
\.


--
-- TOC entry 5152 (class 0 OID 16387)
-- Dependencies: 220
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, "ФИО", "Роль", "Статус", "Логин", "Пароль", failed_attempts) FROM stdin;
1	VikaUnkai	Администратор	Активен	Jimloid89	1306	0
2	AnnaD	Жилец	Активен	Insorog@mail.ru	1980	0
3	SergeyD	Жилец	Активен	Aquamarine76	1976	0
5	AnastasiaV	Гость	Активен	Flower56	6565	0
4	SonyaL	Гость	Активен	Hehehaha08	2008	0
\.


--
-- TOC entry 5158 (class 0 OID 16428)
-- Dependencies: 226
-- Data for Name: users_graphs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users_graphs ("Пользователь_id", "График_id") FROM stdin;
1	1
1	2
2	1
3	1
2	2
3	2
\.


--
-- TOC entry 5155 (class 0 OID 16406)
-- Dependencies: 223
-- Data for Name: users_rooms; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users_rooms ("Пользователь_id", "Комната_id") FROM stdin;
1	1
1	2
1	3
1	4
2	1
2	2
2	3
2	4
3	1
3	2
3	3
3	4
4	2
4	3
\.


--
-- TOC entry 5219 (class 0 OID 0)
-- Dependencies: 240
-- Name: actions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.actions_id_seq', 3, true);


--
-- TOC entry 5220 (class 0 OID 0)
-- Dependencies: 243
-- Name: details_of_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.details_of_events_id_seq', 296, true);


--
-- TOC entry 5221 (class 0 OID 0)
-- Dependencies: 231
-- Name: dev_skills_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.dev_skills_id_seq', 4, true);


--
-- TOC entry 5222 (class 0 OID 0)
-- Dependencies: 229
-- Name: devices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.devices_id_seq', 10, true);


--
-- TOC entry 5223 (class 0 OID 0)
-- Dependencies: 224
-- Name: graphs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.graphs_id_seq', 2, true);


--
-- TOC entry 5224 (class 0 OID 0)
-- Dependencies: 245
-- Name: list_of_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.list_of_events_id_seq', 296, true);


--
-- TOC entry 5225 (class 0 OID 0)
-- Dependencies: 247
-- Name: patterns_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.patterns_id_seq', 2, true);


--
-- TOC entry 5226 (class 0 OID 0)
-- Dependencies: 221
-- Name: rooms_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.rooms_id_seq', 4, true);


--
-- TOC entry 5227 (class 0 OID 0)
-- Dependencies: 236
-- Name: scenarios_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.scenarios_id_seq', 7, true);


--
-- TOC entry 5228 (class 0 OID 0)
-- Dependencies: 238
-- Name: schedule_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.schedule_id_seq', 3, true);


--
-- TOC entry 5229 (class 0 OID 0)
-- Dependencies: 234
-- Name: triggers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.triggers_id_seq', 4, true);


--
-- TOC entry 5230 (class 0 OID 0)
-- Dependencies: 227
-- Name: types_of_devices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.types_of_devices_id_seq', 5, true);


--
-- TOC entry 5231 (class 0 OID 0)
-- Dependencies: 219
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 5, true);


--
-- TOC entry 4978 (class 2606 OID 16544)
-- Name: actions actions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.actions
    ADD CONSTRAINT actions_pkey PRIMARY KEY (id);


--
-- TOC entry 4980 (class 2606 OID 16571)
-- Name: details_of_events details_of_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.details_of_events
    ADD CONSTRAINT details_of_events_pkey PRIMARY KEY (id);


--
-- TOC entry 4970 (class 2606 OID 16478)
-- Name: dev_skills dev_skills_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dev_skills
    ADD CONSTRAINT dev_skills_pkey PRIMARY KEY (id);


--
-- TOC entry 4968 (class 2606 OID 16459)
-- Name: devices devices_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_pkey PRIMARY KEY (id);


--
-- TOC entry 4964 (class 2606 OID 16427)
-- Name: graphs graphs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.graphs
    ADD CONSTRAINT graphs_pkey PRIMARY KEY (id);


--
-- TOC entry 4982 (class 2606 OID 16581)
-- Name: list_of_events list_of_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.list_of_events
    ADD CONSTRAINT list_of_events_pkey PRIMARY KEY (id);


--
-- TOC entry 4984 (class 2606 OID 16600)
-- Name: patterns patterns_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patterns
    ADD CONSTRAINT patterns_pkey PRIMARY KEY (id);


--
-- TOC entry 4962 (class 2606 OID 16405)
-- Name: rooms rooms_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_pkey PRIMARY KEY (id);


--
-- TOC entry 4974 (class 2606 OID 16510)
-- Name: scenarios scenarios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.scenarios
    ADD CONSTRAINT scenarios_pkey PRIMARY KEY (id);


--
-- TOC entry 4976 (class 2606 OID 16525)
-- Name: schedule schedule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.schedule
    ADD CONSTRAINT schedule_pkey PRIMARY KEY (id);


--
-- TOC entry 4972 (class 2606 OID 16500)
-- Name: triggers triggers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.triggers
    ADD CONSTRAINT triggers_pkey PRIMARY KEY (id);


--
-- TOC entry 4966 (class 2606 OID 16449)
-- Name: types_of_devices types_of_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.types_of_devices
    ADD CONSTRAINT types_of_devices_pkey PRIMARY KEY (id);


--
-- TOC entry 4958 (class 2606 OID 16396)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4960 (class 2606 OID 16662)
-- Name: users users_Логин_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "users_Логин_key" UNIQUE ("Логин");


--
-- TOC entry 5003 (class 2620 OID 16674)
-- Name: devices trigger_device_status_audit; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trigger_device_status_audit AFTER UPDATE ON public.devices FOR EACH ROW EXECUTE FUNCTION public.log_device_status_change();


--
-- TOC entry 4996 (class 2606 OID 16654)
-- Name: actions actions_device_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.actions
    ADD CONSTRAINT actions_device_fkey FOREIGN KEY ("Устройство_id") REFERENCES public.devices(id);


--
-- TOC entry 4989 (class 2606 OID 16465)
-- Name: devices devices_Комната_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT "devices_Комната_id_fkey" FOREIGN KEY ("Комната_id") REFERENCES public.rooms(id);


--
-- TOC entry 4990 (class 2606 OID 16460)
-- Name: devices devices_Тип_устройства_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT "devices_Тип_устройства_id_fkey" FOREIGN KEY ("Тип_устройства_id") REFERENCES public.types_of_devices(id);


--
-- TOC entry 4999 (class 2606 OID 16582)
-- Name: list_of_events list_of_events_Детали_события_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.list_of_events
    ADD CONSTRAINT "list_of_events_Детали_события_id_fkey" FOREIGN KEY ("Детали_события_id") REFERENCES public.details_of_events(id);


--
-- TOC entry 5000 (class 2606 OID 16587)
-- Name: list_of_events list_of_events_Пользователь_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.list_of_events
    ADD CONSTRAINT "list_of_events_Пользователь_id_fkey" FOREIGN KEY ("Пользователь_id") REFERENCES public.users(id);


--
-- TOC entry 4997 (class 2606 OID 16558)
-- Name: scenarios_actions scenarios_actions_Действие_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.scenarios_actions
    ADD CONSTRAINT "scenarios_actions_Действие_id_fkey" FOREIGN KEY ("Действие_id") REFERENCES public.actions(id);


--
-- TOC entry 4998 (class 2606 OID 16553)
-- Name: scenarios_actions scenarios_actions_Сценарий_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.scenarios_actions
    ADD CONSTRAINT "scenarios_actions_Сценарий_id_fkey" FOREIGN KEY ("Сценарий_id") REFERENCES public.scenarios(id);


--
-- TOC entry 4993 (class 2606 OID 16511)
-- Name: scenarios scenarios_Триггер_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.scenarios
    ADD CONSTRAINT "scenarios_Триггер_id_fkey" FOREIGN KEY ("Триггер_id") REFERENCES public.triggers(id);


--
-- TOC entry 4994 (class 2606 OID 16526)
-- Name: schedule schedule_График_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.schedule
    ADD CONSTRAINT "schedule_График_id_fkey" FOREIGN KEY ("График_id") REFERENCES public.graphs(id);


--
-- TOC entry 4995 (class 2606 OID 16531)
-- Name: schedule schedule_Сценарий_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.schedule
    ADD CONSTRAINT "schedule_Сценарий_id_fkey" FOREIGN KEY ("Сценарий_id") REFERENCES public.scenarios(id);


--
-- TOC entry 5001 (class 2606 OID 16605)
-- Name: structure_of_patterns structure_of_patterns_Паттерн_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.structure_of_patterns
    ADD CONSTRAINT "structure_of_patterns_Паттерн_id_fkey" FOREIGN KEY ("Паттерн_id") REFERENCES public.patterns(id);


--
-- TOC entry 5002 (class 2606 OID 16610)
-- Name: structure_of_patterns structure_of_patterns_Устройство_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.structure_of_patterns
    ADD CONSTRAINT "structure_of_patterns_Устройство_id_fkey" FOREIGN KEY ("Устройство_id") REFERENCES public.devices(id);


--
-- TOC entry 4991 (class 2606 OID 16487)
-- Name: type_dev_skills type_dev_skills_Способность_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.type_dev_skills
    ADD CONSTRAINT "type_dev_skills_Способность_id_fkey" FOREIGN KEY ("Способность_id") REFERENCES public.dev_skills(id);


--
-- TOC entry 4992 (class 2606 OID 16482)
-- Name: type_dev_skills type_dev_skills_Тип_устройства_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.type_dev_skills
    ADD CONSTRAINT "type_dev_skills_Тип_устройства_id_fkey" FOREIGN KEY ("Тип_устройства_id") REFERENCES public.types_of_devices(id);


--
-- TOC entry 4987 (class 2606 OID 16436)
-- Name: users_graphs users_graphs_График_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_graphs
    ADD CONSTRAINT "users_graphs_График_id_fkey" FOREIGN KEY ("График_id") REFERENCES public.graphs(id);


--
-- TOC entry 4988 (class 2606 OID 16431)
-- Name: users_graphs users_graphs_Пользователь_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_graphs
    ADD CONSTRAINT "users_graphs_Пользователь_id_fkey" FOREIGN KEY ("Пользователь_id") REFERENCES public.users(id);


--
-- TOC entry 4985 (class 2606 OID 16414)
-- Name: users_rooms users_rooms_Комната_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_rooms
    ADD CONSTRAINT "users_rooms_Комната_id_fkey" FOREIGN KEY ("Комната_id") REFERENCES public.rooms(id);


--
-- TOC entry 4986 (class 2606 OID 16409)
-- Name: users_rooms users_rooms_Пользователь_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_rooms
    ADD CONSTRAINT "users_rooms_Пользователь_id_fkey" FOREIGN KEY ("Пользователь_id") REFERENCES public.users(id);


--
-- TOC entry 5187 (class 0 OID 0)
-- Dependencies: 5
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT CREATE ON SCHEMA public TO smart_admin;


--
-- TOC entry 5188 (class 0 OID 0)
-- Dependencies: 241
-- Name: TABLE actions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.actions TO smart_admin;
GRANT SELECT ON TABLE public.actions TO smart_resident;


--
-- TOC entry 5190 (class 0 OID 0)
-- Dependencies: 244
-- Name: TABLE details_of_events; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.details_of_events TO smart_admin;
GRANT SELECT ON TABLE public.details_of_events TO smart_resident;


--
-- TOC entry 5192 (class 0 OID 0)
-- Dependencies: 232
-- Name: TABLE dev_skills; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.dev_skills TO smart_admin;
GRANT SELECT ON TABLE public.dev_skills TO smart_resident;


--
-- TOC entry 5194 (class 0 OID 0)
-- Dependencies: 230
-- Name: TABLE devices; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.devices TO smart_admin;
GRANT SELECT,UPDATE ON TABLE public.devices TO smart_resident;
GRANT SELECT ON TABLE public.devices TO smart_guest;


--
-- TOC entry 5196 (class 0 OID 0)
-- Dependencies: 225
-- Name: TABLE graphs; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.graphs TO smart_admin;
GRANT SELECT ON TABLE public.graphs TO smart_resident;


--
-- TOC entry 5198 (class 0 OID 0)
-- Dependencies: 246
-- Name: TABLE list_of_events; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.list_of_events TO smart_admin;
GRANT SELECT,INSERT ON TABLE public.list_of_events TO smart_resident;


--
-- TOC entry 5200 (class 0 OID 0)
-- Dependencies: 248
-- Name: TABLE patterns; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.patterns TO smart_admin;
GRANT SELECT ON TABLE public.patterns TO smart_resident;


--
-- TOC entry 5202 (class 0 OID 0)
-- Dependencies: 222
-- Name: TABLE rooms; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.rooms TO smart_admin;
GRANT SELECT ON TABLE public.rooms TO smart_resident;
GRANT SELECT ON TABLE public.rooms TO smart_guest;


--
-- TOC entry 5204 (class 0 OID 0)
-- Dependencies: 237
-- Name: TABLE scenarios; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.scenarios TO smart_admin;
GRANT SELECT,UPDATE ON TABLE public.scenarios TO smart_resident;


--
-- TOC entry 5205 (class 0 OID 0)
-- Dependencies: 242
-- Name: TABLE scenarios_actions; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.scenarios_actions TO smart_admin;
GRANT SELECT ON TABLE public.scenarios_actions TO smart_resident;


--
-- TOC entry 5207 (class 0 OID 0)
-- Dependencies: 239
-- Name: TABLE schedule; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.schedule TO smart_admin;
GRANT SELECT ON TABLE public.schedule TO smart_resident;


--
-- TOC entry 5209 (class 0 OID 0)
-- Dependencies: 249
-- Name: TABLE structure_of_patterns; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.structure_of_patterns TO smart_admin;
GRANT SELECT ON TABLE public.structure_of_patterns TO smart_resident;


--
-- TOC entry 5210 (class 0 OID 0)
-- Dependencies: 235
-- Name: TABLE triggers; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.triggers TO smart_admin;
GRANT SELECT ON TABLE public.triggers TO smart_resident;


--
-- TOC entry 5212 (class 0 OID 0)
-- Dependencies: 233
-- Name: TABLE type_dev_skills; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.type_dev_skills TO smart_admin;
GRANT SELECT ON TABLE public.type_dev_skills TO smart_resident;


--
-- TOC entry 5213 (class 0 OID 0)
-- Dependencies: 228
-- Name: TABLE types_of_devices; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.types_of_devices TO smart_admin;
GRANT SELECT ON TABLE public.types_of_devices TO smart_resident;


--
-- TOC entry 5215 (class 0 OID 0)
-- Dependencies: 220
-- Name: TABLE users; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.users TO smart_admin;
GRANT SELECT ON TABLE public.users TO smart_resident;


--
-- TOC entry 5216 (class 0 OID 0)
-- Dependencies: 226
-- Name: TABLE users_graphs; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.users_graphs TO smart_admin;
GRANT SELECT ON TABLE public.users_graphs TO smart_resident;


--
-- TOC entry 5218 (class 0 OID 0)
-- Dependencies: 223
-- Name: TABLE users_rooms; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.users_rooms TO smart_admin;
GRANT SELECT ON TABLE public.users_rooms TO smart_resident;


-- Completed on 2026-11-28 16:51:27

--
-- PostgreSQL database dump complete
--

\unrestrict V9niXYYfgzKsYBJJWYLfTQg1bot8t8Tpmy69TTdEBHY8iNZHGgheOsqNFd2YaNR

