\connect kafe
\restrict 7sD79XUgl7admURckDrlbBkwIMQcgDILmh3ehhsSVmLWscx3S0LY9UK7G1dlMiV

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
-- TOC entry 886 (class 1247 OID 16390)
-- Name: bookingstatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.bookingstatus AS ENUM (
    'PENDING',
    'CONFIRMED',
    'CANCELLED',
    'COMPLETED'
);


ALTER TYPE public.bookingstatus OWNER TO postgres;

--
-- TOC entry 889 (class 1247 OID 16400)
-- Name: chatsender; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.chatsender AS ENUM (
    'USER',
    'AI'
);


ALTER TYPE public.chatsender OWNER TO postgres;

--
-- TOC entry 892 (class 1247 OID 16406)
-- Name: orderstatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.orderstatus AS ENUM (
    'CREATED',
    'COOKING',
    'READY',
    'COMPLETED',
    'CANCELLED'
);


ALTER TYPE public.orderstatus OWNER TO postgres;

--
-- TOC entry 895 (class 1247 OID 16418)
-- Name: tableshape; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.tableshape AS ENUM (
    'RECTANGLE',
    'ROUND'
);


ALTER TYPE public.tableshape OWNER TO postgres;

--
-- TOC entry 898 (class 1247 OID 16424)
-- Name: tabletype; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.tabletype AS ENUM (
    'STANDARD',
    'SOFA',
    'VIP'
);


ALTER TYPE public.tabletype OWNER TO postgres;

--
-- TOC entry 901 (class 1247 OID 16432)
-- Name: zonetype; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.zonetype AS ENUM (
    'VIP',
    'MAIN',
    'TERRACE'
);


ALTER TYPE public.zonetype OWNER TO postgres;

--
-- TOC entry 253 (class 1255 OID 18163)
-- Name: record_price_change(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.record_price_change() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Р—Р°РїРёСЃС‹РІР°РµРј СЃС‚Р°СЂСѓСЋ Рё РЅРѕРІСѓСЋ С†РµРЅСѓ РІ С‚Р°Р±Р»РёС†Сѓ price_history
    INSERT INTO price_history (dish_portion_id, old_price, new_price, changed_at)
    VALUES (NEW.id, OLD.price, NEW.price, CURRENT_TIMESTAMP);
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.record_price_change() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 219 (class 1259 OID 16439)
-- Name: ai_action_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ai_action_logs (
    id integer NOT NULL,
    session_id integer NOT NULL,
    action_type character varying NOT NULL,
    details text,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.ai_action_logs OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16448)
-- Name: ai_action_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ai_action_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ai_action_logs_id_seq OWNER TO postgres;

--
-- TOC entry 5138 (class 0 OID 0)
-- Dependencies: 220
-- Name: ai_action_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ai_action_logs_id_seq OWNED BY public.ai_action_logs.id;


--
-- TOC entry 221 (class 1259 OID 16449)
-- Name: bookings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.bookings (
    id integer NOT NULL,
    user_id integer NOT NULL,
    table_id integer,
    booking_time timestamp with time zone NOT NULL,
    duration_minutes integer NOT NULL,
    guest_count integer NOT NULL,
    status public.bookingstatus NOT NULL,
    notes text,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.bookings OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16461)
-- Name: bookings_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.bookings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.bookings_id_seq OWNER TO postgres;

--
-- TOC entry 5139 (class 0 OID 0)
-- Dependencies: 222
-- Name: bookings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.bookings_id_seq OWNED BY public.bookings.id;


--
-- TOC entry 246 (class 1259 OID 18101)
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name character varying(150) NOT NULL,
    description text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    sort_order integer
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 18100)
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categories_id_seq OWNER TO postgres;

--
-- TOC entry 5140 (class 0 OID 0)
-- Dependencies: 245
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- TOC entry 223 (class 1259 OID 16471)
-- Name: chat_messages; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.chat_messages (
    id integer NOT NULL,
    session_id integer NOT NULL,
    sender public.chatsender NOT NULL,
    content text NOT NULL,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.chat_messages OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16481)
-- Name: chat_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.chat_messages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.chat_messages_id_seq OWNER TO postgres;

--
-- TOC entry 5141 (class 0 OID 0)
-- Dependencies: 224
-- Name: chat_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.chat_messages_id_seq OWNED BY public.chat_messages.id;


--
-- TOC entry 225 (class 1259 OID 16482)
-- Name: chat_sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.chat_sessions (
    id integer NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.chat_sessions OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16488)
-- Name: chat_sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.chat_sessions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.chat_sessions_id_seq OWNER TO postgres;

--
-- TOC entry 5142 (class 0 OID 0)
-- Dependencies: 226
-- Name: chat_sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.chat_sessions_id_seq OWNED BY public.chat_sessions.id;


--
-- TOC entry 250 (class 1259 OID 18134)
-- Name: dish_portions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dish_portions (
    id integer NOT NULL,
    dish_id integer,
    portion_label character varying(100),
    price numeric(10,2) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.dish_portions OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 18133)
-- Name: dish_portions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dish_portions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dish_portions_id_seq OWNER TO postgres;

--
-- TOC entry 5143 (class 0 OID 0)
-- Dependencies: 249
-- Name: dish_portions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dish_portions_id_seq OWNED BY public.dish_portions.id;


--
-- TOC entry 248 (class 1259 OID 18115)
-- Name: dishes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dishes (
    id integer NOT NULL,
    category_id integer,
    name character varying(200) NOT NULL,
    description text,
    image_url text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.dishes OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 18114)
-- Name: dishes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dishes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dishes_id_seq OWNER TO postgres;

--
-- TOC entry 5144 (class 0 OID 0)
-- Dependencies: 247
-- Name: dishes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dishes_id_seq OWNED BY public.dishes.id;


--
-- TOC entry 244 (class 1259 OID 16727)
-- Name: menu; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.menu (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    price numeric(10,2) NOT NULL,
    image_url text
);


ALTER TABLE public.menu OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 16726)
-- Name: menu_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.menu_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.menu_id_seq OWNER TO postgres;

--
-- TOC entry 5145 (class 0 OID 0)
-- Dependencies: 243
-- Name: menu_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.menu_id_seq OWNED BY public.menu.id;


--
-- TOC entry 227 (class 1259 OID 16499)
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id integer NOT NULL,
    user_id integer NOT NULL,
    message text NOT NULL,
    is_read boolean NOT NULL,
    created_at timestamp with time zone NOT NULL
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16509)
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notifications_id_seq OWNER TO postgres;

--
-- TOC entry 5146 (class 0 OID 0)
-- Dependencies: 228
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notifications_id_seq OWNED BY public.notifications.id;


--
-- TOC entry 229 (class 1259 OID 16510)
-- Name: order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_items (
    id integer NOT NULL,
    order_id integer NOT NULL,
    dish_id integer NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL
);


ALTER TABLE public.order_items OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 16518)
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_items_id_seq OWNER TO postgres;

--
-- TOC entry 5147 (class 0 OID 0)
-- Dependencies: 230
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- TOC entry 231 (class 1259 OID 16519)
-- Name: orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.orders (
    id integer NOT NULL,
    user_id integer NOT NULL,
    table_id integer,
    booking_id integer,
    total_amount numeric(10,2) NOT NULL,
    status public.orderstatus NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


ALTER TABLE public.orders OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 16528)
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.orders_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.orders_id_seq OWNER TO postgres;

--
-- TOC entry 5148 (class 0 OID 0)
-- Dependencies: 232
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- TOC entry 252 (class 1259 OID 18149)
-- Name: price_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_history (
    id integer NOT NULL,
    dish_portion_id integer,
    old_price numeric(10,2),
    new_price numeric(10,2),
    changed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.price_history OWNER TO postgres;

--
-- TOC entry 251 (class 1259 OID 18148)
-- Name: price_history_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.price_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.price_history_id_seq OWNER TO postgres;

--
-- TOC entry 5149 (class 0 OID 0)
-- Dependencies: 251
-- Name: price_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.price_history_id_seq OWNED BY public.price_history.id;


--
-- TOC entry 233 (class 1259 OID 16529)
-- Name: reservations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reservations (
    reservation_id integer NOT NULL,
    customer_name character varying(100) NOT NULL,
    phone character varying(30),
    reservation_date date NOT NULL,
    reservation_time time without time zone NOT NULL,
    guests_count integer NOT NULL,
    table_id integer,
    status character varying(30) DEFAULT 'booked'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT reservations_guests_count_check CHECK ((guests_count > 0))
);


ALTER TABLE public.reservations OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 16540)
-- Name: reservations_reservation_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.reservations_reservation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.reservations_reservation_id_seq OWNER TO postgres;

--
-- TOC entry 5150 (class 0 OID 0)
-- Dependencies: 234
-- Name: reservations_reservation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.reservations_reservation_id_seq OWNED BY public.reservations.reservation_id;


--
-- TOC entry 235 (class 1259 OID 16541)
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying NOT NULL,
    description character varying
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 16548)
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- TOC entry 5151 (class 0 OID 0)
-- Dependencies: 236
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- TOC entry 237 (class 1259 OID 16549)
-- Name: tables; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tables (
    id integer NOT NULL,
    number character varying NOT NULL,
    capacity integer NOT NULL,
    zone_id integer NOT NULL,
    is_active boolean NOT NULL,
    x integer NOT NULL,
    y integer NOT NULL,
    width integer NOT NULL,
    height integer NOT NULL,
    type public.tabletype NOT NULL,
    shape public.tableshape NOT NULL
);


ALTER TABLE public.tables OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 16565)
-- Name: tables_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tables_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tables_id_seq OWNER TO postgres;

--
-- TOC entry 5152 (class 0 OID 0)
-- Dependencies: 238
-- Name: tables_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tables_id_seq OWNED BY public.tables.id;


--
-- TOC entry 239 (class 1259 OID 16566)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    email character varying NOT NULL,
    hashed_password character varying NOT NULL,
    full_name character varying,
    phone_number character varying,
    role_id integer,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 16578)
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
-- TOC entry 5153 (class 0 OID 0)
-- Dependencies: 240
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 241 (class 1259 OID 16579)
-- Name: zones; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.zones (
    id integer NOT NULL,
    name character varying NOT NULL,
    description text,
    type public.zonetype NOT NULL
);


ALTER TABLE public.zones OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 16587)
-- Name: zones_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.zones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.zones_id_seq OWNER TO postgres;

--
-- TOC entry 5154 (class 0 OID 0)
-- Dependencies: 242
-- Name: zones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.zones_id_seq OWNED BY public.zones.id;


--
-- TOC entry 4854 (class 2604 OID 16588)
-- Name: ai_action_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_action_logs ALTER COLUMN id SET DEFAULT nextval('public.ai_action_logs_id_seq'::regclass);


--
-- TOC entry 4855 (class 2604 OID 16589)
-- Name: bookings id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bookings ALTER COLUMN id SET DEFAULT nextval('public.bookings_id_seq'::regclass);


--
-- TOC entry 4871 (class 2604 OID 18104)
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- TOC entry 4856 (class 2604 OID 16591)
-- Name: chat_messages id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_messages ALTER COLUMN id SET DEFAULT nextval('public.chat_messages_id_seq'::regclass);


--
-- TOC entry 4857 (class 2604 OID 16592)
-- Name: chat_sessions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_sessions ALTER COLUMN id SET DEFAULT nextval('public.chat_sessions_id_seq'::regclass);


--
-- TOC entry 4877 (class 2604 OID 18137)
-- Name: dish_portions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dish_portions ALTER COLUMN id SET DEFAULT nextval('public.dish_portions_id_seq'::regclass);


--
-- TOC entry 4873 (class 2604 OID 18118)
-- Name: dishes id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dishes ALTER COLUMN id SET DEFAULT nextval('public.dishes_id_seq'::regclass);


--
-- TOC entry 4870 (class 2604 OID 16730)
-- Name: menu id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.menu ALTER COLUMN id SET DEFAULT nextval('public.menu_id_seq'::regclass);


--
-- TOC entry 4858 (class 2604 OID 16594)
-- Name: notifications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications ALTER COLUMN id SET DEFAULT nextval('public.notifications_id_seq'::regclass);


--
-- TOC entry 4859 (class 2604 OID 16595)
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- TOC entry 4860 (class 2604 OID 16596)
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- TOC entry 4879 (class 2604 OID 18152)
-- Name: price_history id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_history ALTER COLUMN id SET DEFAULT nextval('public.price_history_id_seq'::regclass);


--
-- TOC entry 4861 (class 2604 OID 16597)
-- Name: reservations reservation_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservations ALTER COLUMN reservation_id SET DEFAULT nextval('public.reservations_reservation_id_seq'::regclass);


--
-- TOC entry 4864 (class 2604 OID 16598)
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- TOC entry 4865 (class 2604 OID 16599)
-- Name: tables id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tables ALTER COLUMN id SET DEFAULT nextval('public.tables_id_seq'::regclass);


--
-- TOC entry 4866 (class 2604 OID 16600)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 4869 (class 2604 OID 16601)
-- Name: zones id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zones ALTER COLUMN id SET DEFAULT nextval('public.zones_id_seq'::regclass);


--
-- TOC entry 5098 (class 0 OID 16439)
-- Dependencies: 219
-- Data for Name: ai_action_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ai_action_logs (id, session_id, action_type, details, created_at) FROM stdin;
\.


--
-- TOC entry 5100 (class 0 OID 16449)
-- Dependencies: 221
-- Data for Name: bookings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.bookings (id, user_id, table_id, booking_time, duration_minutes, guest_count, status, notes, created_at) FROM stdin;
1	6	93	2026-02-22 16:00:00+03	120	4	PENDING	\N	2026-02-21 03:32:48.686911+03
\.


--
-- TOC entry 5125 (class 0 OID 18101)
-- Dependencies: 246
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categories (id, name, description, created_at, sort_order) FROM stdin;
12	РљРѕС„Рµ	РђСЂРѕРјР°С‚РЅС‹Р№ РєРѕС„Рµ СЂР°Р·РЅС‹С… РІРёРґРѕРІ.	2026-03-01 14:00:30.924106	\N
13	Р§Р°Р№	РљР»Р°СЃСЃРёС‡РµСЃРєРёРµ Рё С„СЂСѓРєС‚РѕРІС‹Рµ С‡Р°Рё.	2026-03-01 14:00:30.924106	\N
14	Р¤СЂРµС€Рё Рё РЅР°РїРёС‚РєРё	РЎРІРµР¶РµРІС‹Р¶Р°С‚С‹Рµ СЃРѕРєРё Рё РїСЂРѕС…Р»Р°РґРёС‚РµР»СЊРЅС‹Рµ РЅР°РїРёС‚РєРё.	2026-03-01 14:00:30.924106	\N
16	Р”РµСЃРµСЂС‚С‹	РўСЂР°РґРёС†РёРѕРЅРЅС‹Рµ РІРѕСЃС‚РѕС‡РЅС‹Рµ СЃР»Р°РґРѕСЃС‚Рё Рё С‡РёР·РєРµР№РєРё.	2026-03-01 14:00:30.924106	\N
5	РќР° РјР°РЅРіР°Р»Рµ	Р‘Р»СЋРґР°, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅС‹Рµ РЅР° Р¶РёРІРѕРј РѕРіРЅРµ.	2026-03-01 14:00:30.924106	6
22	РќР° РјР°РЅРіР°Р»Рµ (РїСЂРµРґР·Р°РєР°Р· Р·Р° 3 С‡Р°СЃР°)	Р‘Р»СЋРґР° РЅР° РјР°РЅРіР°Р»Рµ РїРѕ РїСЂРµРґРІР°СЂРёС‚РµР»СЊРЅРѕРјСѓ Р·Р°РєР°Р·Сѓ Р·Р° 3 С‡Р°СЃР°	2026-03-04 09:22:04.576292	7
1	Р—Р°РІС‚СЂР°РєРё	РўСЂР°РґРёС†РёРѕРЅРЅС‹Рµ С‚СѓСЂРµС†РєРёРµ Р·Р°РІС‚СЂР°РєРё, СЃС‹С‚РЅС‹Рµ Рё Р°СЂРѕРјР°С‚РЅС‹Рµ.	2026-03-01 14:00:30.924106	1
2	РЎСѓРїС‹	Р”РѕРјР°С€РЅРёРµ РіРѕСЂСЏС‡РёРµ СЃСѓРїС‹ РїРѕ РєР»Р°СЃСЃРёС‡РµСЃРєРёРј СЂРµС†РµРїС‚Р°Рј.	2026-03-01 14:00:30.924106	2
3	РЎР°Р»Р°С‚С‹	РЎРІРµР¶РёРµ РѕРІРѕС‰РЅС‹Рµ Рё РјСЏСЃРЅС‹Рµ СЃР°Р»Р°С‚С‹ СЃ Р°РІС‚РѕСЂСЃРєРёРјРё СЃРѕСѓСЃР°РјРё.	2026-03-01 14:00:30.924106	3
4	Р“РѕСЂСЏС‡РёРµ Р±Р»СЋРґР°	РћСЃРЅРѕРІРЅС‹Рµ Р±Р»СЋРґР° С‚СѓСЂРµС†РєРѕР№ Рё РµРІСЂРѕРїРµР№СЃРєРѕР№ РєСѓС…РЅРё.	2026-03-01 14:00:30.924106	4
6	Р”РѕРЅРµСЂ	РЎРѕС‡РЅС‹Рµ РґРѕРЅРµСЂС‹ РІ СЂР°Р·Р»РёС‡РЅС‹С… РІР°СЂРёР°РЅС‚Р°С… РїРѕРґР°С‡Рё.	2026-03-01 14:00:30.924106	5
7	Р‘СѓСЂРіРµСЂС‹	Р¤РёСЂРјРµРЅРЅС‹Рµ СЃРѕС‡РЅС‹Рµ Р±СѓСЂРіРµСЂС‹.	2026-03-01 14:00:30.924106	7
8	РџРёС†С†Р°	РС‚Р°Р»СЊСЏРЅСЃРєР°СЏ РїРёС†С†Р° РЅР° С‚РѕРЅРєРѕРј С‚РµСЃС‚Рµ.	2026-03-01 14:00:30.924106	8
9	РџРёРґРµ	РўСѓСЂРµС†РєР°СЏ Р»РѕРґРѕС‡РєР° СЃ СЂР°Р·РЅРѕРѕР±СЂР°Р·РЅС‹РјРё РЅР°С‡РёРЅРєР°РјРё.	2026-03-01 14:00:30.924106	9
\.


--
-- TOC entry 5102 (class 0 OID 16471)
-- Dependencies: 223
-- Data for Name: chat_messages; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.chat_messages (id, session_id, sender, content, created_at) FROM stdin;
\.


--
-- TOC entry 5104 (class 0 OID 16482)
-- Dependencies: 225
-- Data for Name: chat_sessions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.chat_sessions (id, user_id, created_at) FROM stdin;
\.


--
-- TOC entry 5129 (class 0 OID 18134)
-- Dependencies: 250
-- Data for Name: dish_portions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dish_portions (id, dish_id, portion_label, price, created_at) FROM stdin;
1	1	4 РїРµСЂСЃРѕРЅС‹	140.00	2026-03-01 14:00:30.924106
2	2	2 РїРµСЂСЃРѕРЅС‹	70.00	2026-03-01 14:00:30.924106
3	3	1 РїРµСЂСЃРѕРЅР°	40.00	2026-03-01 14:00:30.924106
244	206	РџРѕСЂС†РёСЏ	18.00	2026-03-03 14:01:09.319434
245	207	РџРѕСЂС†РёСЏ	14.00	2026-03-03 14:01:09.319434
7	7	РџРѕСЂС†РёСЏ	18.00	2026-03-01 14:00:30.924106
8	8	РџРѕСЂС†РёСЏ	14.00	2026-03-01 14:00:30.924106
9	9	РџРѕСЂС†РёСЏ	22.00	2026-03-01 14:00:30.924106
10	10	РџРѕСЂС†РёСЏ	30.00	2026-03-01 14:00:30.924106
11	11	РџРѕСЂС†РёСЏ	30.00	2026-03-01 14:00:30.924106
13	13	РџРѕСЂС†РёСЏ	30.00	2026-03-01 14:00:30.924106
14	14	РџРѕСЂС†РёСЏ	19.00	2026-03-01 14:00:30.924106
15	15	РџРѕСЂС†РёСЏ	13.00	2026-03-01 14:00:30.924106
16	16	РџРѕСЂС†РёСЏ	15.00	2026-03-01 14:00:30.924106
17	17	РџРѕСЂС†РёСЏ	13.00	2026-03-01 14:00:30.924106
410	34	1 РїРµСЂСЃРѕРЅР°	70.00	2026-03-04 09:33:23.50862
411	34	2 РїРµСЂСЃРѕРЅС‹	140.00	2026-03-04 09:33:23.50862
412	34	4 РїРµСЂСЃРѕРЅС‹	270.00	2026-03-04 09:33:23.50862
413	395	4 РїРµСЂСЃРѕРЅС‹	370.00	2026-03-04 09:33:23.50862
414	396	2-4 РїРµСЂСЃРѕРЅС‹	250.00	2026-03-04 09:33:23.50862
415	397	6 РїРµСЂСЃРѕРЅ	550.00	2026-03-04 09:33:23.50862
416	398	8 РїРµСЂСЃРѕРЅ	1000.00	2026-03-04 09:33:23.50862
417	399	8 РїРµСЂСЃРѕРЅ	550.00	2026-03-04 09:33:23.50862
50	47	РџРѕСЂС†РёСЏ	40.00	2026-03-01 14:00:30.924106
49	46	РџРѕСЂС†РёСЏ	40.00	2026-03-01 14:00:30.924106
48	45	РџРѕСЂС†РёСЏ	42.00	2026-03-01 14:00:30.924106
51	48	РџРѕСЂС†РёСЏ	40.00	2026-03-01 14:00:30.924106
421	401	РџРѕСЂС†РёСЏ	55.00	2026-03-04 10:40:02.774262
422	402	РџРѕСЂС†РёСЏ	60.00	2026-03-04 10:40:02.774262
423	403	РџРѕСЂС†РёСЏ	55.00	2026-03-04 10:40:02.774262
424	404	РџРѕСЂС†РёСЏ	60.00	2026-03-04 10:40:02.774262
76	68	РЎС‚Р°РєР°РЅ	25.00	2026-03-01 14:00:30.924106
77	69	РЎС‚Р°РєР°РЅ	20.00	2026-03-01 14:00:30.924106
78	70	Р‘СѓС‚С‹Р»РєР°	10.00	2026-03-01 14:00:30.924106
79	71	Р‘СѓС‚С‹Р»РєР°	12.00	2026-03-01 14:00:30.924106
425	405	РџРѕСЂС†РёСЏ	55.00	2026-03-04 10:40:02.774262
426	406	РџРѕСЂС†РёСЏ	55.00	2026-03-04 10:47:48.137282
427	407	РџРѕСЂС†РёСЏ	55.00	2026-03-04 10:47:48.137282
262	221	РџРѕСЂС†РёСЏ	13.00	2026-03-03 14:19:52.608818
263	220	РџРѕСЂС†РёСЏ	14.00	2026-03-03 14:19:52.608818
47	44	РџРѕСЂС†РёСЏ	30.00	2026-03-01 14:00:30.924106
44	41	РџРѕСЂС†РёСЏ	30.00	2026-03-01 14:00:30.924106
428	408	РџРѕСЂС†РёСЏ	55.00	2026-03-04 10:47:48.137282
43	40	РџРѕСЂС†РёСЏ	34.00	2026-03-01 14:00:30.924106
45	42	РџРѕСЂС†РёСЏ	30.00	2026-03-01 14:00:30.924106
300	285	РџРѕСЂС†РёСЏ	46.00	2026-03-03 19:28:16.640614
301	264	РџРѕСЂС†РёСЏ	75.00	2026-03-03 19:28:16.640614
302	276	РџРѕСЂС†РёСЏ	48.00	2026-03-03 19:28:16.640614
303	270	РџРѕСЂС†РёСЏ	60.00	2026-03-03 19:28:16.640614
304	268	РџРѕСЂС†РёСЏ	55.00	2026-03-03 19:28:16.640614
305	265	РџРѕСЂС†РёСЏ	48.00	2026-03-03 19:28:16.640614
306	284	РџРѕСЂС†РёСЏ	48.00	2026-03-03 19:28:16.640614
40	37	РџРѕСЂС†РёСЏ	48.00	2026-03-01 14:00:30.924106
307	288	РџРѕСЂС†РёСЏ	70.00	2026-03-03 19:28:16.640614
308	282	РџРѕСЂС†РёСЏ	48.00	2026-03-03 19:28:16.640614
309	280	РџРѕСЂС†РёСЏ	75.00	2026-03-03 19:28:16.640614
429	409	РџРѕСЂС†РёСЏ	40.00	2026-03-04 11:14:08.689116
41	38	РџРѕСЂС†РёСЏ	52.00	2026-03-01 14:00:30.924106
42	39	РџРѕСЂС†РёСЏ	52.00	2026-03-01 14:00:30.924106
46	43	РџРѕСЂС†РёСЏ	38.00	2026-03-01 14:00:30.924106
310	274	РџРѕСЂС†РёСЏ	125.00	2026-03-03 19:28:16.640614
311	277	РџРѕСЂС†РёСЏ	46.00	2026-03-03 19:28:16.640614
312	261	РџРѕСЂС†РёСЏ	75.00	2026-03-03 19:28:16.640614
313	287	РџРѕСЂС†РёСЏ	68.00	2026-03-03 19:28:16.640614
314	281	РџРѕСЂС†РёСЏ	125.00	2026-03-03 19:28:16.640614
315	278	РџРѕСЂС†РёСЏ	35.00	2026-03-03 19:28:16.640614
316	289	РџРѕСЂС†РёСЏ	75.00	2026-03-03 19:28:16.640614
317	279	РџРѕСЂС†РёСЏ	52.00	2026-03-03 19:28:16.640614
318	266	РџРѕСЂС†РёСЏ	48.00	2026-03-03 19:28:16.640614
319	262	РџРѕСЂС†РёСЏ	50.00	2026-03-03 19:28:16.640614
320	286	РџРѕСЂС†РёСЏ	48.00	2026-03-03 19:28:16.640614
321	269	РџРѕСЂС†РёСЏ	58.00	2026-03-03 19:28:16.640614
322	273	РџРѕСЂС†РёСЏ	55.00	2026-03-03 19:28:16.640614
323	271	РџРѕСЂС†РёСЏ	125.00	2026-03-03 19:28:16.640614
324	267	РџРѕСЂС†РёСЏ	75.00	2026-03-03 19:28:16.640614
325	275	РџРѕСЂС†РёСЏ	48.00	2026-03-03 19:28:16.640614
326	290	РџРѕСЂС†РёСЏ	45.00	2026-03-03 19:28:16.640614
327	259	РџРѕСЂС†РёСЏ	68.00	2026-03-03 19:28:16.640614
328	291	РџРѕСЂС†РёСЏ	48.00	2026-03-03 19:28:16.640614
329	260	РџРѕСЂС†РёСЏ	68.00	2026-03-03 19:28:16.640614
330	272	РџРѕСЂС†РёСЏ	68.00	2026-03-03 19:28:16.640614
331	283	РџРѕСЂС†РёСЏ	58.00	2026-03-03 19:28:16.640614
332	263	РџРѕСЂС†РёСЏ	55.00	2026-03-03 19:28:16.640614
434	414	РџРѕСЂС†РёСЏ	40.00	2026-03-04 11:16:39.204071
435	415	РџРѕСЂС†РёСЏ	40.00	2026-03-04 11:16:39.204071
436	416	РџРѕСЂС†РёСЏ	45.00	2026-03-04 11:16:39.204071
437	417	РџРѕСЂС†РёСЏ	42.00	2026-03-04 11:16:39.204071
438	418	РџРѕСЂС†РёСЏ	32.00	2026-03-04 11:16:39.204071
439	419	РџРѕСЂС†РёСЏ	34.00	2026-03-04 11:16:39.204071
440	420	РџРѕСЂС†РёСЏ	38.00	2026-03-04 11:16:39.204071
441	421	РџРѕСЂС†РёСЏ	45.00	2026-03-04 11:16:39.204071
488	27	РџРѕСЂС†РёСЏ	50.00	2026-03-12 21:05:42.257953
489	33	РџРѕСЂС†РёСЏ	48.00	2026-03-12 21:05:42.257953
490	31	РџРѕСЂС†РёСЏ	60.00	2026-03-12 21:05:42.257953
491	32	РџРѕСЂС†РёСЏ	55.00	2026-03-12 21:05:42.257953
492	28	РџРѕСЂС†РёСЏ	50.00	2026-03-12 21:05:42.257953
493	30	РџРѕСЂС†РёСЏ	46.00	2026-03-12 21:05:42.257953
494	29	РџРѕСЂС†РёСЏ	65.00	2026-03-12 21:05:42.257953
495	36	РџРѕСЂС†РёСЏ	550.00	2026-03-12 21:05:42.257953
496	35	РџРѕСЂС†РёСЏ	370.00	2026-03-12 21:05:42.257953
250	209	РџРѕСЂС†РёСЏ	17.00	2026-03-03 14:18:58.305836
251	214	РџРѕСЂС†РёСЏ	10.00	2026-03-03 14:18:58.305836
253	218	РџРѕСЂС†РёСЏ	13.00	2026-03-03 14:18:58.305836
254	211	РџРѕСЂС†РёСЏ	17.00	2026-03-03 14:18:58.305836
255	215	РџРѕСЂС†РёСЏ	13.00	2026-03-03 14:18:58.305836
256	216	РџРѕСЂС†РёСЏ	30.00	2026-03-03 14:18:58.305836
257	219	РџРѕСЂС†РёСЏ	9.00	2026-03-03 14:18:58.305836
258	208	РџРѕСЂС†РёСЏ	6.00	2026-03-03 14:18:58.305836
259	210	РџРѕСЂС†РёСЏ	30.00	2026-03-03 14:18:58.305836
260	217	РџРѕСЂС†РёСЏ	17.00	2026-03-03 14:18:58.305836
261	212	РџРѕСЂС†РёСЏ	30.00	2026-03-03 14:18:58.305836
442	422	РџРѕСЂС†РёСЏ	30.00	2026-03-04 11:26:20.877182
443	423	РџРѕСЂС†РёСЏ	35.00	2026-03-04 11:26:20.877182
213	187	РџРѕСЂС†РёСЏ	8.00	2026-03-03 13:19:44.476929
214	188	РџРѕСЂС†РёСЏ	8.00	2026-03-03 13:19:44.476929
215	189	РџРѕСЂС†РёСЏ	8.00	2026-03-03 13:19:44.476929
216	190	РџРѕСЂС†РёСЏ	10.00	2026-03-03 13:19:44.476929
217	191	РџРѕСЂС†РёСЏ	12.00	2026-03-03 13:19:44.476929
218	192	РџРѕСЂС†РёСЏ	10.00	2026-03-03 13:19:44.476929
219	193	РџРѕСЂС†РёСЏ	8.00	2026-03-03 13:19:44.476929
220	194	РџРѕСЂС†РёСЏ	12.00	2026-03-03 13:19:44.476929
221	195	РџРѕСЂС†РёСЏ	10.00	2026-03-03 13:19:44.476929
222	196	РџРѕСЂС†РёСЏ	8.00	2026-03-03 13:19:44.476929
223	197	РџРѕСЂС†РёСЏ	8.00	2026-03-03 13:19:44.476929
224	198	РџРѕСЂС†РёСЏ	10.00	2026-03-03 13:19:44.476929
455	460	Р§Р°С€РєР°	8.00	2026-03-04 11:42:48.545099
456	461	Р§Р°С€РєР°	10.00	2026-03-04 11:42:48.545099
457	462	Р§Р°С€РєР°	18.00	2026-03-04 11:42:48.545099
237	199	РџРѕСЂС†РёСЏ	25.00	2026-03-03 13:34:55.285612
238	200	РџРѕСЂС†РёСЏ	20.00	2026-03-03 13:34:55.285612
239	201	РџРѕСЂС†РёСЏ	25.00	2026-03-03 13:34:55.285612
240	202	РџРѕСЂС†РёСЏ	5.00	2026-03-03 13:34:55.285612
241	203	РџРѕСЂС†РёСЏ	5.00	2026-03-03 13:34:55.285612
242	204	РџРѕСЂС†РёСЏ	16.00	2026-03-03 13:34:55.285612
243	205	РџРѕСЂС†РёСЏ	20.00	2026-03-03 13:34:55.285612
280	239	РџРѕСЂС†РёСЏ	50.00	2026-03-03 14:51:34.023766
281	240	РџРѕСЂС†РёСЏ	46.00	2026-03-03 14:51:34.023766
282	241	РџРѕСЂС†РёСЏ	50.00	2026-03-03 14:51:34.023766
283	242	РџРѕСЂС†РёСЏ	46.00	2026-03-03 14:51:34.023766
284	243	РџРѕСЂС†РёСЏ	50.00	2026-03-03 14:51:34.023766
285	244	РџРѕСЂС†РёСЏ	44.00	2026-03-03 14:51:34.023766
286	245	РџРѕСЂС†РёСЏ	44.00	2026-03-03 14:51:34.023766
287	246	РџРѕСЂС†РёСЏ	72.00	2026-03-03 14:51:34.023766
288	247	РџРѕСЂС†РёСЏ	70.00	2026-03-03 14:51:34.023766
289	248	РџРѕСЂС†РёСЏ	33.00	2026-03-03 14:51:34.023766
290	249	РџРѕСЂС†РёСЏ	38.00	2026-03-03 14:51:34.023766
291	250	РџРѕСЂС†РёСЏ	50.00	2026-03-03 14:51:34.023766
292	251	РџРѕСЂС†РёСЏ	60.00	2026-03-03 14:51:34.023766
293	252	РџРѕСЂС†РёСЏ	48.00	2026-03-03 14:51:34.023766
294	253	РџРѕСЂС†РёСЏ	60.00	2026-03-03 14:51:34.023766
295	254	РџРѕСЂС†РёСЏ	52.00	2026-03-03 14:51:34.023766
296	255	РџРѕСЂС†РёСЏ	60.00	2026-03-03 14:51:34.023766
297	256	РџРѕСЂС†РёСЏ	52.00	2026-03-03 14:51:34.023766
298	257	РџРѕСЂС†РёСЏ	48.00	2026-03-03 14:51:34.023766
299	258	РџРѕСЂС†РёСЏ	60.00	2026-03-03 14:51:34.023766
458	463	Р§Р°С€РєР°	18.00	2026-03-04 11:42:48.545099
459	464	Р§Р°С€РєР°	10.00	2026-03-04 11:42:48.545099
460	465	Р§Р°Р№РЅРёРє	2.00	2026-03-04 11:42:48.545099
461	466	Р§Р°Р№РЅРёРє	8.00	2026-03-04 11:42:48.545099
462	467	Р§Р°Р№РЅРёРє	4.00	2026-03-04 11:42:48.545099
463	468	Р§Р°Р№РЅРёРє	4.00	2026-03-04 11:42:48.545099
464	469	Р§Р°Р№РЅРёРє	14.00	2026-03-04 11:42:48.545099
465	470	Р§Р°Р№РЅРёРє	6.00	2026-03-04 11:42:48.545099
466	480	РџРѕСЂС†РёСЏ	40.00	2026-03-04 11:42:48.545099
467	481	РџРѕСЂС†РёСЏ	28.00	2026-03-04 11:42:48.545099
468	482	РџРѕСЂС†РёСЏ	28.00	2026-03-04 11:42:48.545099
469	483	РџРѕСЂС†РёСЏ	23.00	2026-03-04 11:42:48.545099
470	484	РџРѕСЂС†РёСЏ	23.00	2026-03-04 11:42:48.545099
471	485	РџРѕСЂС†РёСЏ	14.00	2026-03-04 11:42:48.545099
472	486	РџРѕСЂС†РёСЏ	40.00	2026-03-04 11:42:48.545099
473	487	РџРѕСЂС†РёСЏ	9.00	2026-03-04 11:42:48.545099
474	509	РЎС‚Р°РєР°РЅ	10.00	2026-03-04 11:59:47.260689
475	510	РЎС‚Р°РєР°РЅ	20.00	2026-03-04 11:59:47.260689
476	511	РЎС‚Р°РєР°РЅ	10.00	2026-03-04 11:59:47.260689
477	512	РЎС‚Р°РєР°РЅ	10.00	2026-03-04 11:59:47.260689
478	513	РЎС‚Р°РєР°РЅ	10.00	2026-03-04 11:59:47.260689
479	509	РЎС‚Р°РєР°РЅ	10.00	2026-03-04 12:00:21.973847
480	510	РЎС‚Р°РєР°РЅ	20.00	2026-03-04 12:00:21.973847
481	511	РЎС‚Р°РєР°РЅ	10.00	2026-03-04 12:00:21.973847
482	512	РЎС‚Р°РєР°РЅ	10.00	2026-03-04 12:00:21.973847
483	513	РЎС‚Р°РєР°РЅ	10.00	2026-03-04 12:00:21.973847
484	514	РЎС‚Р°РєР°РЅ	20.00	2026-03-04 12:03:43.262275
485	515	РЎС‚Р°РєР°РЅ	20.00	2026-03-04 12:03:43.262275
486	516	РЎС‚Р°РєР°РЅ	20.00	2026-03-04 12:03:43.262275
487	517	РЎС‚Р°РєР°РЅ	10.00	2026-03-04 12:03:43.262275
252	213	4 РїРµСЂСЃРѕРЅС‹	100.00	2026-03-03 14:18:58.305836
\.


--
-- TOC entry 5127 (class 0 OID 18115)
-- Dependencies: 248
-- Data for Name: dishes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dishes (id, category_id, name, description, image_url, is_active, created_at, updated_at) FROM stdin;
239	4	РЎРѕС‚Рµ Р”Р°РЅР° & РљСѓР·Сѓ	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
240	4	РЎРѕС‚Рµ РўР°РІСѓРє & Р”Р¶РёРіРµСЂ	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
241	4	РЎР°С‡ С‚Р°РІР° Р”Р°РЅР° & РљСѓР·Сѓ	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
242	4	РЎР°С‡ С‚Р°РІР° РўР°РІСѓРє & Р”Р¶РёРіРµСЂ	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
187	1	РљР»СѓР±РЅРёРєР°	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
243	4	РђР»Рё РЅР°Р·РёРє	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
8	2	РњРµСЂРґР¶РёРјРµРє	РўСЂР°РґРёС†РёРѕРЅРЅС‹Р№ С‚СѓСЂРµС†РєРёР№ СЃСѓРї РёР· С‡РµС‡РµРІРёС†С‹ СЃ РЅРµР¶РЅРѕР№ С‚РµРєСЃС‚СѓСЂРѕР№ Рё РїСЂСЏРЅС‹Рј Р°СЂРѕРјР°С‚РѕРј.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
244	4	РћСЂРјР°РЅ РєРµР±Р°Р±	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
11	3	Р¦РµР·Р°СЂСЊ СЃ РєСѓСЂРёС†РµР№	РҐСЂСѓСЃС‚СЏС‰РёР№ СЃР°Р»Р°С‚ СЂРѕРјР°РЅРѕ, СЃРѕС‡РЅР°СЏ РєСѓСЂРёС†Р° РіСЂРёР»СЊ, СЃРѕСѓСЃ Р¦РµР·Р°СЂСЊ Рё С‚С‘СЂС‚С‹Р№ РїР°СЂРјРµР·Р°РЅ. РљР»Р°СЃСЃРёРєР°, РєРѕС‚РѕСЂР°СЏ РІСЃРµРіРґР° РІ РјРѕРґРµ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
245	4	Р­С‚ РіСѓРІРµС‡	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
14	3	Р§РѕР±Р°РЅ СЃР°Р»Р°С‚	РўСЂР°РґРёС†РёРѕРЅРЅС‹Р№ С‚СѓСЂРµС†РєРёР№ СЃР°Р»Р°С‚ РёР· РјРµР»РєРѕ РЅР°СЂРµР·Р°РЅРЅС‹С… С‚РѕРјР°С‚РѕРІ, РѕРіСѓСЂС†РѕРІ Рё Р·РµР»РµРЅРё. РЎРІРµР¶РёР№, СЃРѕС‡РЅС‹Р№ Рё Р°СЂРѕРјР°С‚РЅС‹Р№.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
15	3	РћРіРѕСЂРѕРґ	РђСЃСЃРѕСЂС‚Рё СЃРІРµР¶РёС… СЃРµР·РѕРЅРЅС‹С… РѕРІРѕС‰РµР№ СЃ Р»С‘РіРєРѕР№ Р·Р°РїСЂР°РІРєРѕР№. РќР°С‚СѓСЂР°Р»СЊРЅС‹Р№ РІРєСѓСЃ Рё РјР°РєСЃРёРјСѓРј СЃРІРµР¶РµСЃС‚Рё.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
17	3	РЎР°СЂРјР°	Р’РёРЅРѕРіСЂР°РґРЅС‹Рµ Р»РёСЃС‚СЊСЏ СЃ Р°СЂРѕРјР°С‚РЅРѕР№ РЅР°С‡РёРЅРєРѕР№ РёР· СЂРёСЃР° Рё СЃРїРµС†РёР№. Р›С‘РіРєР°СЏ РєРёСЃР»РёРЅРєР° Рё РЅР°СЃС‹С‰РµРЅРЅС‹Р№ РІРєСѓСЃ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
246	4	РҐР°С‚Р°Р№ С‚Р°РІР°	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
247	4	РЎР°СЂР°Р№ С‚Р°РЅРґС‹СЂ (160 РіСЂ)	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
248	4	РљСѓСЂСѓ С„Р°СЃСѓР»СЊРµ	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
249	4	РР·РјРёСЂ РєСЋС„С‚Рµ	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
250	4	РљСѓР»Р±Р°СЃС‚Рё	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
251	4	Р¤Р°С…РёС‚Р° (РіРѕРІ)	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
252	4	Р¤Р°С…РёС‚Р° (РєСѓСЂ)	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
253	4	Р”РѕРјР°С‚РµСЃ СЃРѕСѓСЃР»Сѓ РєР°С€Р°СЂР»Рё РєСЋС„С‚Рµ	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
254	4	РљРёСЂРµРјРёС‚С‚Рµ СЌС‚	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
27	5	РђРґР°РЅР° РєРµР±Р°Р±	РћСЃС‚СЂС‹Р№ СЂСѓР±Р»РµРЅС‹Р№ РєРµР±Р°Р± РёР· РіРѕРІСЏРґРёРЅС‹, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅС‹Р№ РЅР° СѓРіР»СЏС…. РќР°СЃС‹С‰РµРЅРЅС‹Р№ РІРєСѓСЃ Рё Р°СЂРѕРјР°С‚ РґС‹РјРєР° РґРµР»Р°СЋС‚ Р±Р»СЋРґРѕ РѕСЃРѕР±РµРЅРЅРѕ Р°РїРїРµС‚РёС‚РЅС‹Рј.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
28	5	РЈСЂС„Р° РєРµР±Р°Р±	РќРµР¶РЅС‹Р№ РєРµР±Р°Р± Р±РµР· РѕСЃС‚СЂРѕС‚С‹, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅС‹Р№ РЅР° РјР°РЅРіР°Р»Рµ. РЎРѕС‡РЅС‹Р№ Рё Р°СЂРѕРјР°С‚РЅС‹Р№.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
29	5	РЁР°С€Р»С‹Рє РёР· Р±Р°СЂР°РЅРёРЅС‹	РћС‚Р±РѕСЂРЅР°СЏ Р±Р°СЂР°РЅРёРЅР°, РјР°СЂРёРЅРѕРІР°РЅРЅР°СЏ РІ СЃРїРµС†РёСЏС… Рё РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅР°СЏ РЅР° СѓРіР»СЏС…. РЎРѕС‡РЅР°СЏ Рё Р°СЂРѕРјР°С‚РЅР°СЏ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
30	5	РЁР°С€Р»С‹Рє РёР· РєСѓСЂРёС†С‹	РќРµР¶РЅРѕРµ РєСѓСЂРёРЅРѕРµ С„РёР»Рµ, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅРѕРµ РЅР° Р¶РёРІРѕРј РѕРіРЅРµ. Р›С‘РіРєРёР№ Рё СЃРѕС‡РЅС‹Р№ РІРєСѓСЃ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
31	5	РљСѓР·Сѓ С€РёС€	РљСѓСЃРѕС‡РєРё Р±Р°СЂР°РЅРёРЅС‹ РЅР° С€Р°РјРїСѓСЂРµ, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅС‹Рµ РЅР° СѓРіР»СЏС…. Р‘РѕРіР°С‚С‹Р№ РІРєСѓСЃ Рё Р°СЂРѕРјР°С‚.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
32	5	Р”Р°РЅР° С€РёС€	РЎРѕС‡РЅС‹Рµ РєСѓСЃРѕС‡РєРё РіРѕРІСЏРґРёРЅС‹ РЅР° С€Р°РјРїСѓСЂРµ. РќР°СЃС‹С‰РµРЅРЅС‹Р№ РјСЏСЃРЅРѕР№ РІРєСѓСЃ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
33	5	РРЅРµРіРѕР» РєС‘С„С‚Рµ	РўСѓСЂРµС†РєРёРµ РєРѕС‚Р»РµС‚С‹ РёР· РіРѕРІСЏРґРёРЅС‹, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅС‹Рµ РЅР° РіСЂРёР»Рµ. РќРµР¶РЅС‹Рµ Рё СЃРѕС‡РЅС‹Рµ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
13	3	Р СѓРєРєРѕР»Р° СЃ РіСЂСѓС€РµР№	РЎРІРµР¶Р°СЏ РіСЂСѓС€Р°, Р»РёСЃС‚РѕРІРѕР№ СЃР°Р»Р°С‚ Рё РјСЏРіРєРёР№ СЃС‹СЂ. Р›С‘РіРєРёР№, СѓС‚РѕРЅС‡С‘РЅРЅС‹Р№ Рё СЃР»РµРіРєР° СЃР»Р°РґРєРѕРІР°С‚С‹Р№ РІРєСѓСЃ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
10	3	Р“СЂРµС‡РµСЃРєРёР№	РЎРІРµР¶РёРµ С‚РѕРјР°С‚С‹, РѕРіСѓСЂС†С‹, Р±РѕР»РіР°СЂСЃРєРёР№ РїРµСЂРµС†, РјР°СЃР»РёРЅС‹ Рё РЅРµР¶РЅР°СЏ С„РµС‚Р°. Р›С‘РіРєРёР№, РѕСЃРІРµР¶Р°СЋС‰РёР№ Рё РёРґРµР°Р»СЊРЅРѕ СЃР±Р°Р»Р°РЅСЃРёСЂРѕРІР°РЅРЅС‹Р№ РІРєСѓСЃ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
16	3	РњСЏСЃРЅРѕР№	РЎС‹С‚РЅС‹Р№ СЃР°Р»Р°С‚ СЃ РєСѓСЃРѕС‡РєР°РјРё РјСЏСЃР°, РѕРІРѕС‰Р°РјРё Рё РїРёРєР°РЅС‚РЅРѕР№ Р·Р°РїСЂР°РІРєРѕР№. Р‘РѕРіР°С‚С‹Р№ РІРєСѓСЃ Рё РЅР°СЃС‹С‰РµРЅРЅС‹Р№ Р°СЂРѕРјР°С‚.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
255	4	Р‘РёС„СЃС‚СЂРѕРіР°РЅРѕРІ	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
256	4	РљР°СЂРё СЃРѕСѓСЃР»Сѓ С‚Р°РІСѓРє	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
257	4	BBQ СЃРѕСѓСЃР»Сѓ С‚Р°РІСѓРє	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
258	4	Р§РѕРєР°СЂС‚РјРµ РєРµР±Р°Р±Рё	Р¤РёСЂРјРµРЅРЅРѕРµ РіРѕСЂСЏС‡РµРµ Р±Р»СЋРґРѕ СЂРµСЃС‚РѕСЂР°РЅР° Saray.	\N	t	2026-03-03 14:51:08.735319	2026-03-03 14:51:08.735319
501	\N	Coca-Cola	\N	\N	t	2026-03-04 11:54:46.573383	2026-03-04 11:54:46.573383
502	\N	Sprite	\N	\N	t	2026-03-04 11:54:46.573383	2026-03-04 11:54:46.573383
503	\N	Fanta	\N	\N	t	2026-03-04 11:54:46.573383	2026-03-04 11:54:46.573383
504	\N	РЎРѕРє Р”РѕР±СЂС‹Р№ СЏР±Р»РѕРєРѕ	\N	\N	t	2026-03-04 11:54:46.573383	2026-03-04 11:54:46.573383
505	\N	РЎРѕРє Р”РѕР±СЂС‹Р№ С‚РѕРјР°С‚	\N	\N	t	2026-03-04 11:54:46.573383	2026-03-04 11:54:46.573383
506	\N	РЎРѕРє Р”РѕР±СЂС‹Р№ С†РёС‚СЂСѓСЃ	\N	\N	t	2026-03-04 11:54:46.573383	2026-03-04 11:54:46.573383
507	\N	Р’РѕРґР°	\N	\N	t	2026-03-04 11:54:46.573383	2026-03-04 11:54:46.573383
508	\N	РђР№СЂР°РЅ	\N	\N	t	2026-03-04 11:54:46.573383	2026-03-04 11:54:46.573383
509	\N	РЇР±Р»РѕС‡РЅС‹Р№ С„СЂРµС€	\N	\N	t	2026-03-04 11:55:21.961303	2026-03-04 11:55:21.961303
510	\N	РђРїРµР»СЊСЃРёРЅРѕРІС‹Р№ С„СЂРµС€	\N	\N	t	2026-03-04 11:55:21.961303	2026-03-04 11:55:21.961303
511	\N	РњРёРєСЃ С„СЂРµС€	\N	\N	t	2026-03-04 11:55:21.961303	2026-03-04 11:55:21.961303
512	\N	РђСЂР±СѓР·РЅС‹Р№ С„СЂРµС€	\N	\N	t	2026-03-04 11:55:21.961303	2026-03-04 11:55:21.961303
513	\N	РЎРІРµРєРѕР»СЊРЅС‹Р№ С„СЂРµС€	\N	\N	t	2026-03-04 11:55:21.961303	2026-03-04 11:55:21.961303
34	5	РљР°СЂС‹С€С‹Рє РєРµР±Р°Р±	РђСЃСЃРѕСЂС‚Рё РёР· РЅРµСЃРєРѕР»СЊРєРёС… РІРёРґРѕРІ РјСЏСЃР°, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅС‹С… РЅР° РјР°РЅРіР°Р»Рµ. РРґРµР°Р»СЊРЅРѕ РїРѕРґС…РѕРґРёС‚ РґР»СЏ РєРѕРјРїР°РЅРёРё.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
35	5	РЎР°СЂР°Р№ РЎРѕС„СЂР°СЃС‹	Р‘РѕР»СЊС€РѕР№ РјСЏСЃРЅРѕР№ СЃРµС‚ РґР»СЏ РєРѕРјРїР°РЅРёРё. РќРµСЃРєРѕР»СЊРєРѕ РІРёРґРѕРІ РєРµР±Р°Р±Р°, РіР°СЂРЅРёСЂС‹ Рё СЃРѕСѓСЃС‹.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
36	5	РњР°РєР»СѓР±Рµ (РїСЂРµРґР·Р°РєР°Р·)	Р¤РёСЂРјРµРЅРЅРѕРµ Р±Р»СЋРґРѕ РёР· СЂРёСЃР°, РјСЏСЃР° Рё РѕРІРѕС‰РµР№, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅРѕРµ РїРѕ С‚СЂР°РґРёС†РёРѕРЅРЅРѕРјСѓ СЂРµС†РµРїС‚Сѓ. РџРѕРґР°С‘С‚СЃСЏ РґР»СЏ Р±РѕР»СЊС€РѕР№ РєРѕРјРїР°РЅРёРё.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
37	6	Р­С‚ Р”РѕРЅРµСЂ	РЎРѕС‡РЅС‹Р№ РґРѕРЅРµСЂ РёР· РіРѕРІСЏРґРёРЅС‹, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅС‹Р№ РїРѕ С‚СЂР°РґРёС†РёРѕРЅРЅРѕРјСѓ СЂРµС†РµРїС‚Сѓ СЃ СЃРѕСѓСЃРѕРј Рё СЃРІРµР¶РёРјРё РѕРІРѕС‰Р°РјРё. РРґРµР°Р»СЊРЅРѕ РїРѕРґС…РѕРґРёС‚ РґР»СЏ Р±С‹СЃС‚СЂРѕРіРѕ РѕР±РµРґР°.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
38	6	РСЃРєРµРЅРґРµСЂ	РљР»Р°СЃСЃРёС‡РµСЃРєРёР№ С‚СѓСЂРµС†РєРёР№ РСЃРєРµРЅРґРµСЂ РґРѕРЅРµСЂ СЃ Р№РѕРіСѓСЂС‚РѕРІС‹Рј СЃРѕСѓСЃРѕРј, С‚РѕРјР°С‚РЅРѕР№ РїРѕРґР»РёРІРѕР№ Рё РїРѕРґР°РЅРЅС‹Рј СЃ РєСѓСЃРѕС‡РєР°РјРё Р»Р°РІР°С€Р°.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
39	6	Р”РѕРЅРµСЂ Р±РµР№С‚Рё	Р”РѕРЅРµСЂ, Р·Р°РІРµСЂРЅСѓС‚С‹Р№ РІ Р»Р°РІР°С€ СЃ РґРѕР±Р°РІР»РµРЅРёРµРј СЃС‹СЂР° Рё СЃРѕСѓСЃР°. РњСЏРіРєРёР№, СЃРѕС‡РЅС‹Р№ Рё РІРєСѓСЃРЅС‹Р№.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
40	6	РўРѕРјР±РёРє Р”РѕРЅРµСЂ	РњРµР»РєРѕ РЅР°СЂРµР·Р°РЅРЅРѕРµ РјСЏСЃРѕ РґРѕРЅРµСЂР°, РїРѕРґР°РЅРЅРѕРµ СЃ С‚РѕРјР°С‚Р°РјРё Рё СЃРїРµС†РёСЏРјРё. РџРѕРґР°С‘С‚СЃСЏ СЃ СЃРѕСѓСЃР°РјРё Рё Р·РµР»РµРЅСЊСЋ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
514	\N	РђРїРµР»СЊСЃРёРЅРѕРІС‹Р№ РјРѕС…РёС‚Рѕ	\N	\N	t	2026-03-04 12:00:43.383497	2026-03-04 12:00:43.383497
515	\N	РљР»СѓР±РЅРёС‡РЅС‹Р№ РјРѕС…РёС‚Рѕ	\N	\N	t	2026-03-04 12:00:43.383497	2026-03-04 12:00:43.383497
516	\N	РљР»Р°СЃСЃРёС‡РµСЃРєРёР№ РјРѕС…РёС‚Рѕ	\N	\N	t	2026-03-04 12:00:43.383497	2026-03-04 12:00:43.383497
517	\N	Р›РёРјРѕРЅР°Рґ	\N	\N	t	2026-03-04 12:00:43.383497	2026-03-04 12:00:43.383497
45	7	Р”РѕРЅРµСЂ Р±СѓСЂРіРµСЂ	РЎРѕС‡РЅС‹Р№ Р±СѓСЂРіРµСЂ СЃ РјСЏСЃРѕРј РґРѕРЅРµСЂР°, СЃРІРµР¶РёРјРё РѕРІРѕС‰Р°РјРё Рё С„РёСЂРјРµРЅРЅС‹Рј СЃРѕСѓСЃРѕРј. РћСЃС‚СЂРѕС‚Р° Рё РЅР°СЃС‹С‰РµРЅРЅРѕСЃС‚СЊ РІРєСѓСЃР° РґРµР»Р°СЋС‚ РµРіРѕ РёРґРµР°Р»СЊРЅС‹Рј.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
46	7	Р§РёР· Р±СѓСЂРіРµСЂ	РљР»Р°СЃСЃРёС‡РµСЃРєРёР№ С‡РёР·Р±СѓСЂРіРµСЂ СЃ С‚СЏРіСѓС‡РёРј СЃС‹СЂРѕРј Рё СЃРІРµР¶РёРјРё РѕРІРѕС‰Р°РјРё РІ РјСЏРіРєРѕР№ Р±СѓР»РѕС‡РєРµ. РћРґРёРЅ РёР· СЃР°РјС‹С… Р»СЋР±РёРјС‹С… Р±СѓСЂРіРµСЂРѕРІ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
47	7	Р‘РёРі Р±СѓСЂРіРµСЂ	Р‘РѕР»СЊС€РѕР№ Р±СѓСЂРіРµСЂ СЃ РґРІСѓРјСЏ РєРѕС‚Р»РµС‚Р°РјРё, СЃС‹СЂРѕРј, РѕРІРѕС‰Р°РјРё Рё СЃРѕСѓСЃРѕРј. РЎС‹С‚РЅРѕРµ Рё РІРєСѓСЃРЅРѕРµ Р±Р»СЋРґРѕ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
48	7	Р§РёРєРµРЅ Р±СѓСЂРіРµСЂ	Р›С‘РіРєРёР№ Рё СЃРѕС‡РЅС‹Р№ Р±СѓСЂРіРµСЂ СЃ РєСѓСЂРёРЅС‹Рј С„РёР»Рµ, СЃРІРµР¶РёРјРё РѕРІРѕС‰Р°РјРё Рё СЃРѕСѓСЃРѕРј. РџСЂРµРєСЂР°СЃРЅС‹Р№ РІС‹Р±РѕСЂ РґР»СЏ Р»СЋР±РёС‚РµР»РµР№ РєСѓСЂРёС†С‹.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
188	1	РњР°Р»РёРЅР°	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
395	22	РЎР°СЂР°Р№ СЃРѕС„СЂР°СЃС‹	\N	\N	t	2026-03-04 09:33:23.50862	2026-03-04 09:33:23.50862
396	22	РЎСѓР»С‚Р°РЅ СЃРѕС„СЂР°СЃС‹	\N	\N	t	2026-03-04 09:33:23.50862	2026-03-04 09:33:23.50862
397	22	РЎР°СЂР°Р№ СЃРїРµС†РёР°Р»	\N	\N	t	2026-03-04 09:33:23.50862	2026-03-04 09:33:23.50862
398	22	РђС‚РµС€ РєСѓР»РµСЃРё	\N	\N	t	2026-03-04 09:33:23.50862	2026-03-04 09:33:23.50862
399	22	РњР°РєР»СѓР±Рµ	\N	\N	t	2026-03-04 09:33:23.50862	2026-03-04 09:33:23.50862
401	8	РџРёС†С†Р° 4 СЃС‹СЂР°	\N	\N	t	2026-03-04 10:40:02.774262	2026-03-04 10:40:02.774262
402	8	РџРёС†С†Р° Р”РѕРЅРµСЂ	\N	\N	t	2026-03-04 10:40:02.774262	2026-03-04 10:40:02.774262
403	8	РџРёС†С†Р° РњР°СЂРіР°СЂРёС‚Р°	\N	\N	t	2026-03-04 10:40:02.774262	2026-03-04 10:40:02.774262
404	8	РџРёС†С†Р° РџРµРїРїРµСЂРѕРЅРё	\N	\N	t	2026-03-04 10:40:02.774262	2026-03-04 10:40:02.774262
405	8	РџРёС†С†Р° РЎРёР±РёСЂСЃРєР°СЏ	\N	\N	t	2026-03-04 10:40:02.774262	2026-03-04 10:40:02.774262
406	8	РџРёС†С†Р° РљСѓСЂРёРЅР°СЏ	\N	\N	t	2026-03-04 10:47:48.137282	2026-03-04 10:47:48.137282
407	8	РџРёС†С†Р° СЃ РіСЂРёР±Р°РјРё	\N	\N	t	2026-03-04 10:47:48.137282	2026-03-04 10:47:48.137282
408	8	РџРёС†С†Р° РћС…РѕС‚РЅРёС‡СЊСЏ	\N	\N	t	2026-03-04 10:47:48.137282	2026-03-04 10:47:48.137282
409	9	Р›Р°С…РјР°РґР¶СѓРЅ	\N	\N	t	2026-03-04 11:14:08.689116	2026-03-04 11:14:08.689116
414	9	РљСѓС€Р±Р°С€Рё	\N	\N	t	2026-03-04 11:16:39.204071	2026-03-04 11:16:39.204071
415	9	РљС‹Р№РјР°Р»С‹	\N	\N	t	2026-03-04 11:16:39.204071	2026-03-04 11:16:39.204071
416	9	РњРёРєСЃ	\N	\N	t	2026-03-04 11:16:39.204071	2026-03-04 11:16:39.204071
417	9	РљС‹Р№РјР°Р»С‹ РєР°С€Р°СЂР»С‹	\N	\N	t	2026-03-04 11:16:39.204071	2026-03-04 11:16:39.204071
418	9	РСЃРїР°РЅР°РєР»С‹	\N	\N	t	2026-03-04 11:16:39.204071	2026-03-04 11:16:39.204071
419	9	РСЃРїР°РЅР°РєР»С‹ РєР°С€Р°СЂР»С‹	\N	\N	t	2026-03-04 11:16:39.204071	2026-03-04 11:16:39.204071
420	9	РљР°С€Р°СЂР»С‹	\N	\N	t	2026-03-04 11:16:39.204071	2026-03-04 11:16:39.204071
421	9	Р”Р°РіРµСЂР»Рё	\N	\N	t	2026-03-04 11:16:39.204071	2026-03-04 11:16:39.204071
7	2	РЎРµР±Р·РµР»Рё	Р”РѕРјР°С€РЅРёР№ СЃСѓРї СЃ РєСѓСЂРёС†РµР№, РѕРІРѕС‰Р°РјРё Рё Р°СЂРѕРјР°С‚РЅРѕР№ Р·РµР»РµРЅСЊСЋ. Р›С‘РіРєРёР№ Рё СЃРѕРіСЂРµРІР°СЋС‰РёР№.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
68	14	РђРїРµР»СЊСЃРёРЅРѕРІС‹Р№ С„СЂРµС€	РЎРІРµР¶РµРІС‹Р¶Р°С‚С‹Р№ Р°РїРµР»СЊСЃРёРЅРѕРІС‹Р№ СЃРѕРє. РќР°С‚СѓСЂР°Р»СЊРЅС‹Р№ РёСЃС‚РѕС‡РЅРёРє РІРёС‚Р°РјРёРЅРѕРІ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
69	14	РЇР±Р»РѕС‡РЅС‹Р№ С„СЂРµС€	РЎРІРµР¶РёР№ СЃРѕРє РёР· РѕС‚Р±РѕСЂРЅС‹С… СЏР±Р»РѕРє. РћСЃРІРµР¶Р°СЋС‰РёР№ Рё РЅР°С‚СѓСЂР°Р»СЊРЅС‹Р№ РІРєСѓСЃ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
70	14	РњРёРЅРµСЂР°Р»СЊРЅР°СЏ РІРѕРґР°	РћСЃРІРµР¶Р°СЋС‰Р°СЏ РјРёРЅРµСЂР°Р»СЊРЅР°СЏ РІРѕРґР°. РћС‚Р»РёС‡РЅРѕ СѓС‚РѕР»СЏРµС‚ Р¶Р°Р¶РґСѓ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
71	14	Coca-Cola	Р“Р°Р·РёСЂРѕРІР°РЅРЅС‹Р№ РЅР°РїРёС‚РѕРє СЃ РѕСЃРІРµР¶Р°СЋС‰РёРј РІРєСѓСЃРѕРј.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
43	6	РђРґР°РЅР° Р”СѓСЂСѓРј	РЁР°С€Р»С‹Рє РёР· РѕСЃС‚СЂРѕРіРѕ СЂСѓР±Р»РµРЅРѕРіРѕ РјСЏСЃР°, Р·Р°РІРµСЂРЅСѓС‚С‹Р№ РІ Р»Р°РІР°С€. РџРѕРґР°С‘С‚СЃСЏ СЃ РѕРІРѕС‰Р°РјРё Рё СЃРїРµС†РёСЏРјРё.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
44	6	РљРѕС„С‚Рµ Р”СѓСЂСѓРј	РўСѓСЂРµС†РєРёРµ РєРѕС‚Р»РµС‚С‹ СЃ Р·РµР»РµРЅСЊСЋ Рё СЃРїРµС†РёСЏРјРё, Р·Р°РІРµСЂРЅСѓС‚С‹Рµ РІ Р»Р°РІР°С€ СЃ СЃРѕСѓСЃРѕРј.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
41	6	РўР°РІСѓРє Р”СѓСЂСѓРј	РљСѓСЂРёРЅС‹Р№ РґРѕРЅРµСЂ, Р·Р°РІРµСЂРЅСѓС‚С‹Р№ РІ Р»Р°РІР°С€ СЃ СЃРѕСѓСЃРѕРј Рё РѕРІРѕС‰Р°РјРё. Р›С‘РіРєРёР№ Рё РѕС‡РµРЅСЊ РІРєСѓСЃРЅС‹Р№.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
42	6	Р­С‚ Р”СѓСЂСѓРј	Р”РѕРЅРµСЂ СЃ РіРѕРІСЏРґРёРЅРѕР№, Р·Р°РІРµСЂРЅСѓС‚С‹Р№ РІ Р»Р°РІР°С€ СЃ РѕРІРѕС‰Р°РјРё Рё СЃРѕСѓСЃРѕРј. РћС‡РµРЅСЊ СЃС‹С‚РЅРѕРµ Рё РІРєСѓСЃРЅРѕРµ Р±Р»СЋРґРѕ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
259	5	Р›РµР·Р·РµС‚ РєРµР±Р°Р±	Р¤РёСЂРјРµРЅРЅС‹Р№ СЃРѕС‡РЅС‹Р№ РєРµР±Р°Р±.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
260	5	РЎР°СЂР°Р№ РёР·РіР°СЂР°	РђСЃСЃРѕСЂС‚Рё РёР· РјСЏСЃР° РЅР° РіСЂРёР»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
261	5	РџРёСЂР·РѕР»Р°	Р‘Р°СЂР°РЅРёРЅР° РЅР° РєРѕСЃС‚Рё, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅР°СЏ РЅР° РјР°РЅРіР°Р»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
262	5	РђРґР°РЅР° & РЈСЂС„Р°	РЎРѕС‡РµС‚Р°РЅРёРµ РґРІСѓС… РІРёРґРѕРІ РєРµР±Р°Р±Р°.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
263	5	Р‘РµР№С‚Рё	РљРµР±Р°Р±, Р·Р°РІРµСЂРЅСѓС‚С‹Р№ РІ Р»Р°РІР°С€ СЃ СЃРѕСѓСЃРѕРј.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
264	5	Р‘РѕРЅС„РёР»Рµ	Р“РѕРІСЏР¶СЊСЏ РІС‹СЂРµР·РєР° РЅР° РіСЂРёР»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
265	5	РРЅРµРіРѕР» РєРѕС„С‚Рµ	РўСѓСЂРµС†РєРёРµ РєРѕС‚Р»РµС‚С‹ РРЅРµРіРѕР».	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
266	5	РљР°РЅР°С‚	РљСѓСЂРёРЅС‹Рµ РєСЂС‹Р»С‹С€РєРё РЅР° РјР°РЅРіР°Р»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
267	5	Р¤РёР»Рµ РјРёРЅСЊРѕРЅ СЃС‚РµР№Рє	РќРµР¶РЅС‹Р№ СЃС‚РµР№Рє РёР· РіРѕРІСЏР¶СЊРµР№ РІС‹СЂРµР·РєРё.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
268	5	Р­Р·РјРµР»Рё РєРµР±Р°Р±	РљРµР±Р°Р± СЃ РѕРІРѕС‰Р°РјРё Рё С„РёСЂРјРµРЅРЅС‹РјРё СЃРїРµС†РёСЏРјРё.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
269	5	РџР°С‚Р»С‹Р¶Р°РЅР»С‹ Р±РµР№С‚Рё	Р‘РµР№С‚Рё СЃ Р±Р°РєР»Р°Р¶Р°РЅРѕРј.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
270	5	РњР°РґР¶СѓРєР° (РєСѓСЂ)	РљСѓСЂРёРЅС‹Р№ РєРµР±Р°Р± СЃ СЂРёСЃРѕРј.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
271	5	Рў-Р±РѕРЅ СЃС‚РµР№Рє	РЎС‚РµР№Рє РЅР° РєРѕСЃС‚Рё РїСЂРµРјРёР°Р»СЊРЅРѕРіРѕ РєР°С‡РµСЃС‚РІР°.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
272	5	РЁРёС€Р»Рё СЃРѕС„СЂР°	Р‘РѕР»СЊС€РѕРµ Р°СЃСЃРѕСЂС‚Рё РЅР° РєРѕРјРїР°РЅРёСЋ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
273	5	РЎР°СЂР°Р№ СЃСѓР»С‚Р°РЅ	Р¤РёСЂРјРµРЅРЅС‹Р№ РєРµР±Р°Р± РѕС‚ Saray.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
274	5	РўРѕРјРѕРіР°РІРє	РџСЂРµРјРёР°Р»СЊРЅС‹Р№ СЃС‚РµР№Рє С‚РѕРјР°РіР°РІРє.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
275	5	РР·РіР°СЂР° РєРѕС„С‚Рµ	РљРѕС‚Р»РµС‚С‹ РЅР° РіСЂРёР»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
276	5	РўР°РІСѓРє РёР·РіР°СЂР°	РљСѓСЂРёРЅРѕРµ С„РёР»Рµ РЅР° РіСЂРёР»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
277	5	РЎР°СЂР°Р№ РјРёРЅРёРєР»РµСЂ	РњРёРЅРё РєРµР±Р°Р±С‹ Р°СЃСЃРѕСЂС‚Рё.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
278	5	Р§РѕРї С€РёС€	РЁР°С€Р»С‹Рє РёР· Р±Р°СЂР°РЅРёРЅС‹.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
279	5	РЎР°СЂР°Р№ РєР°РЅР°С‚	Р¤РёСЂРјРµРЅРЅС‹Рµ РєСѓСЂРёРЅС‹Рµ РєСЂС‹Р»С‹С€РєРё.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
280	5	РњР°РґР¶СѓРєР° (РіРѕРІ)	Р“РѕРІСЏР¶РёР№ РєРµР±Р°Р± СЃ СЂРёСЃРѕРј.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
281	5	Р”Р°Р»Р»Р°СЃ СЃС‚РµР№Рє	РЎРѕС‡РЅС‹Р№ СЃС‚РµР№Рє РЅР° РіСЂРёР»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
282	5	Р”РѕРјРѕС‚РµСЃ РєРѕС„С‚Рµ	РљРѕС‚Р»РµС‚С‹ СЃ С‚РѕРјР°С‚РЅС‹Рј СЃРѕСѓСЃРѕРј.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
283	5	РљСѓР·Сѓ С€РёС€ & Р”Р°РЅР° С€РёС€	Р‘Р°СЂР°РЅРёРЅР° Рё РіРѕРІСЏРґРёРЅР° РЅР° С€Р°РјРїСѓСЂРµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
284	5	РњР°РЅРіР°Р» РєРѕС„С‚Рµ	РљРѕС‚Р»РµС‚С‹ РЅР° СѓРіР»СЏС….	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
285	5	РљСѓСЂРёРЅС‹Р№ РєРµР±Р°Р± (РЎС‚Р°РјР±СѓР»)	РљСѓСЂРёРЅС‹Р№ РєРµР±Р°Р± РїРѕ СЃС‚Р°РјР±СѓР»СЊСЃРєРѕРјСѓ СЂРµС†РµРїС‚Сѓ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
286	5	Р”Р¶РёРіРµСЂ С€РёС€	РџРµС‡РµРЅСЊ РЅР° РјР°РЅРіР°Р»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
287	5	Р‘РёС„С€С‚РµРєСЃ СЃС‚РµР№Рє	РљР»Р°СЃСЃРёС‡РµСЃРєРёР№ РіРѕРІСЏР¶РёР№ СЃС‚РµР№Рє.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
288	5	Р”Р°РЅР° РєР°Р±СѓСЂРіР° (900 РіСЂ)	Р“РѕРІСЏР¶СЊРё СЂРµР±СЂР°, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅС‹Рµ РЅР° РјР°РЅРіР°Р»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
422	9	РџР°С‚Р»С‹РґР¶Р°РЅ	\N	\N	t	2026-03-04 11:26:20.877182	2026-03-04 11:26:20.877182
1	1	РњРµРЅРµРјРµРЅ,Р±СѓСЂРµРє,СЃРёРјРёС‚ (4РїРµСЂСЃРѕРЅС‹)	Р‘РѕР»СЊС€РѕР№ С‚СѓСЂРµС†РєРёР№ Р·Р°РІС‚СЂР°Рє РЅР° 4 РїРµСЂСЃРѕРЅС‹. РђСЃСЃРѕСЂС‚Рё СЃС‹СЂРѕРІ, РјР°СЃР»РёРЅС‹, СЃРІРµР¶РёРµ РѕРІРѕС‰Рё, РјРµРґ, РІР°СЂРµРЅСЊРµ, СЏР№С†Р°, СЃРёРјРёС‚ Рё Р±СѓСЂРµРє. РРґРµР°Р»СЊРЅС‹Р№ РІС‹Р±РѕСЂ РґР»СЏ СЃРµРјРµР№РЅРѕРіРѕ СѓС‚СЂР°.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
2	1	РњРµРЅРµРјРµРЅ, Р±СѓСЂРµРє, СЃРёРјРёС‚ (2РїРµСЂСЃРѕРЅС‹)	РЎР±Р°Р»Р°РЅСЃРёСЂРѕРІР°РЅРЅС‹Р№ С‚СѓСЂРµС†РєРёР№ Р·Р°РІС‚СЂР°Рє РґР»СЏ РґРІРѕРёС…. РЎРІРµР¶РёРµ СЃС‹СЂС‹, РѕР»РёРІРєРё, РѕРІРѕС‰Рё, СЏР№С†Р°, РјРµРґ Рё РіРѕСЂСЏС‡РёР№ С‡Р°Р№. Р›РµРіРєРѕ Рё СЃС‹С‚РЅРѕ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
3	1	РњРµРЅРµРјРµРЅ , Р±СѓСЂРµРє,СЃРёРјРёС‚ (1 РїРµСЂСЃРѕРЅР°)	РљРѕРјРїР°РєС‚РЅС‹Р№ С‚СѓСЂРµС†РєРёР№ Р·Р°РІС‚СЂР°Рє РґР»СЏ РѕРґРЅРѕРіРѕ РіРѕСЃС‚СЏ. РЎС‹СЂС‹, РѕРІРѕС‰Рё, СЏР№С†Рѕ, С…Р»РµР± Рё Р°СЂРѕРјР°С‚РЅС‹Р№ С‡Р°Р№.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
289	5	Р§РѕРїС€РёС€ РєРµР±Р°Р±	РђСЃСЃРѕСЂС‚Рё РёР· РјСЏСЃР° РЅР° С€Р°РјРїСѓСЂР°С….	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
290	5	РўР°РІСѓРє С€РёС€	РљСѓСЂРёРЅС‹Р№ С€Р°С€Р»С‹Рє РЅР° С€Р°РјРїСѓСЂРµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
291	5	РўР°РІСѓРє РїРёСЂР·РѕР»Р°	РљСѓСЂРёРЅС‹Рµ РѕС‚Р±РёРІРЅС‹Рµ РЅР° РіСЂРёР»Рµ.	\N	t	2026-03-03 19:27:46.826441	2026-03-03 19:27:46.826441
423	9	Р”РѕРЅРµСЂР»Рё Р»Р°С…РјР°РґР¶СѓРЅ	\N	\N	t	2026-03-04 11:26:20.877182	2026-03-04 11:26:20.877182
460	12	Р­СЃРїСЂРµСЃСЃРѕ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
461	12	РђРјРµСЂРёРєР°РЅРѕ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
462	12	РљР°РїСѓС‡РёРЅРѕ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
463	12	Р›Р°С‚С‚Рµ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
464	12	РўСѓСЂРµС†РєРёР№ РєРѕС„Рµ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
465	13	Р‘Р°СЂРґР°Рє С‡Р°Р№	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
466	13	Р§Р°Р№ СЃ Р»РёРјРѕРЅРѕРј	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
467	13	Р§Р°Р№ С‡РµСЂРЅС‹Р№	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
468	13	Р§Р°Р№ Р·РµР»РµРЅС‹Р№	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
469	13	Р¤СЂСѓРєС‚РѕРІС‹Р№ С‡Р°Р№	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
470	13	РўСѓСЂРµС†РєРёР№ С‡Р°Р№	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
473	\N	РњРёРєСЃ С„СЂРµС€	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
474	\N	РђСЂР±СѓР·РЅС‹Р№ С„СЂРµС€	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
475	\N	РЎРІРµРєРѕР»СЊРЅС‹Р№ С„СЂРµС€	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
476	\N	РњРѕС…РёС‚Рѕ РєР»Р°СЃСЃРёС‡РµСЃРєРёР№	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
477	\N	РњРѕС…РёС‚Рѕ РєР»СѓР±РЅРёС‡РЅС‹Р№	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
478	\N	РђРїРµР»СЊСЃРёРЅРѕРІС‹Р№ РјРѕС…РёС‚Рѕ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
479	\N	Р›РёРјРѕРЅР°Рґ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
480	16	РљР°С‚РјРµСЂ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
481	16	РљР°СЂР°РІРµР»Р»	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
482	16	РЎР°РЅ РЎРµР±Р°СЃС‚СЊСЏРЅ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
483	16	Р¤РёСЃС‚Р°С€РєРѕРІР°СЏ Р±Р°РєР»Р°РІР°	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
484	16	РЎР°СЂРјР° Р±Р°РєР»Р°РІР°	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
485	16	РўСЂРёР»РёС‡Рµ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
486	16	РљСѓРЅРµС„Рµ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
487	16	РЎСѓС‚Р»Р°С‡	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
489	\N	Sprite	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
490	\N	Fanta	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
491	\N	РЎРѕРє Р”РѕР±СЂС‹Р№ СЏР±Р»РѕРєРѕ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
492	\N	РЎРѕРє Р”РѕР±СЂС‹Р№ С‚РѕРјР°С‚	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
493	\N	РЎРѕРє Р”РѕР±СЂС‹Р№ С†РёС‚СЂСѓСЃ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
494	\N	Р’РѕРґР°	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
495	\N	РђР№СЂР°РЅ	\N	\N	t	2026-03-04 11:38:09.509945	2026-03-04 11:38:09.509945
189	1	РЎС‹СЂ РєРѕС€Р°СЂ	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
190	1	Р‘СЂС‹РЅР·Р°	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
191	1	РљР°СЂС‹С€РµРє	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
192	1	Р™РµС€РµР»	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
193	1	Р‘Р°Р»	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
194	1	РўРµСЂРµСЏ	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
195	1	РљР°Р№РјР°Рє	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
196	1	РЎР°Р»Р°Рј	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
197	1	Р§РёРєРѕР»Р°С‚Р°	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
198	1	РљСѓСЂСѓР№РµРјРёС€	РЎРІРµР¶РёР№ РєР°С‡РµСЃС‚РІРµРЅРЅС‹Р№ РїСЂРѕРґСѓРєС‚, РёРґРµР°Р»СЊРЅРѕ РґРѕРїРѕР»РЅСЏСЋС‰РёР№ Р·Р°РІС‚СЂР°Рє.	\N	t	2026-03-03 13:18:34.714447	2026-03-03 13:18:34.714447
199	1	РљР°РІСѓСЂРјР°Р»Рё РѕРјР»РµС‚	РўСЂР°РґРёС†РёРѕРЅРЅРѕРµ С‚СѓСЂРµС†РєРѕРµ Р±Р»СЋРґРѕ, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅРѕРµ РёР· СЃРІРµР¶РёС… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ. РРґРµР°Р»СЊРЅРѕ РїРѕРґС…РѕРґРёС‚ РґР»СЏ РЅР°СЃС‹С‰РµРЅРЅРѕРіРѕ Рё РІРєСѓСЃРЅРѕРіРѕ Р·Р°РІС‚СЂР°РєР°.	\N	t	2026-03-03 13:34:41.000321	2026-03-03 13:34:41.000321
200	1	РњРµРЅРµРјРµРЅ	РўСЂР°РґРёС†РёРѕРЅРЅРѕРµ С‚СѓСЂРµС†РєРѕРµ Р±Р»СЋРґРѕ, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅРѕРµ РёР· СЃРІРµР¶РёС… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ. РРґРµР°Р»СЊРЅРѕ РїРѕРґС…РѕРґРёС‚ РґР»СЏ РЅР°СЃС‹С‰РµРЅРЅРѕРіРѕ Рё РІРєСѓСЃРЅРѕРіРѕ Р·Р°РІС‚СЂР°РєР°.	\N	t	2026-03-03 13:34:41.000321	2026-03-03 13:34:41.000321
201	1	РЎСѓРґР¶СѓРєР»Сѓ РѕРјР»РµС‚	РўСЂР°РґРёС†РёРѕРЅРЅРѕРµ С‚СѓСЂРµС†РєРѕРµ Р±Р»СЋРґРѕ, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅРѕРµ РёР· СЃРІРµР¶РёС… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ. РРґРµР°Р»СЊРЅРѕ РїРѕРґС…РѕРґРёС‚ РґР»СЏ РЅР°СЃС‹С‰РµРЅРЅРѕРіРѕ Рё РІРєСѓСЃРЅРѕРіРѕ Р·Р°РІС‚СЂР°РєР°.	\N	t	2026-03-03 13:34:41.000321	2026-03-03 13:34:41.000321
202	1	РџРµР№РЅРµСЂР»Рё РїР°Р°С‡Р°	РўСЂР°РґРёС†РёРѕРЅРЅРѕРµ С‚СѓСЂРµС†РєРѕРµ Р±Р»СЋРґРѕ, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅРѕРµ РёР· СЃРІРµР¶РёС… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ. РРґРµР°Р»СЊРЅРѕ РїРѕРґС…РѕРґРёС‚ РґР»СЏ РЅР°СЃС‹С‰РµРЅРЅРѕРіРѕ Рё РІРєСѓСЃРЅРѕРіРѕ Р·Р°РІС‚СЂР°РєР°.	\N	t	2026-03-03 13:34:41.000321	2026-03-03 13:34:41.000321
203	1	РЎРёРјРёС‚	РўСЂР°РґРёС†РёРѕРЅРЅРѕРµ С‚СѓСЂРµС†РєРѕРµ Р±Р»СЋРґРѕ, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅРѕРµ РёР· СЃРІРµР¶РёС… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ. РРґРµР°Р»СЊРЅРѕ РїРѕРґС…РѕРґРёС‚ РґР»СЏ РЅР°СЃС‹С‰РµРЅРЅРѕРіРѕ Рё РІРєСѓСЃРЅРѕРіРѕ Р·Р°РІС‚СЂР°РєР°.	\N	t	2026-03-03 13:34:41.000321	2026-03-03 13:34:41.000321
204	1	РЎСѓ Р±СѓСЂРµРє	РўСЂР°РґРёС†РёРѕРЅРЅРѕРµ С‚СѓСЂРµС†РєРѕРµ Р±Р»СЋРґРѕ, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅРѕРµ РёР· СЃРІРµР¶РёС… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ. РРґРµР°Р»СЊРЅРѕ РїРѕРґС…РѕРґРёС‚ РґР»СЏ РЅР°СЃС‹С‰РµРЅРЅРѕРіРѕ Рё РІРєСѓСЃРЅРѕРіРѕ Р·Р°РІС‚СЂР°РєР°.	\N	t	2026-03-03 13:34:41.000321	2026-03-03 13:34:41.000321
205	1	Р­С‚Р»Рё Р±СѓСЂРµРє	РўСЂР°РґРёС†РёРѕРЅРЅРѕРµ С‚СѓСЂРµС†РєРѕРµ Р±Р»СЋРґРѕ, РїСЂРёРіРѕС‚РѕРІР»РµРЅРЅРѕРµ РёР· СЃРІРµР¶РёС… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ. РРґРµР°Р»СЊРЅРѕ РїРѕРґС…РѕРґРёС‚ РґР»СЏ РЅР°СЃС‹С‰РµРЅРЅРѕРіРѕ Рё РІРєСѓСЃРЅРѕРіРѕ Р·Р°РІС‚СЂР°РєР°.	\N	t	2026-03-03 13:34:41.000321	2026-03-03 13:34:41.000321
9	2	РЎР°СЂР°Р№ РїРѕС‡Р°	РђСЂРѕРјР°С‚РЅС‹Р№ СЃСѓРї СЃ РЅР°СЃС‹С‰РµРЅРЅС‹Рј РјСЏСЃРЅС‹Рј Р±СѓР»СЊРѕРЅРѕРј Рё СЃРїРµС†РёСЏРјРё. Р‘РѕРіР°С‚С‹Р№ Рё СЃРѕРіСЂРµРІР°СЋС‰РёР№ РІРєСѓСЃ.	\N	t	2026-03-01 14:00:30.924106	2026-03-01 14:00:30.924106
206	2	РљСЋС„С‚РµР»Рё Р№РѕРіСѓСЂС‚	РўСЂР°РґРёС†РёРѕРЅРЅС‹Р№ С‚СѓСЂРµС†РєРёР№ СЃСѓРї СЃ РЅР°СЃС‹С‰РµРЅРЅС‹Рј РІРєСѓСЃРѕРј Рё Р°СЂРѕРјР°С‚РѕРј. РџРѕРґР°С‘С‚СЃСЏ РіРѕСЂСЏС‡РёРј.	\N	t	2026-03-03 14:00:34.339893	2026-03-03 14:00:34.339893
207	2	Р­Р·РѕРіРµР»РёРЅ	РўСЂР°РґРёС†РёРѕРЅРЅС‹Р№ С‚СѓСЂРµС†РєРёР№ СЃСѓРї СЃ РЅР°СЃС‹С‰РµРЅРЅС‹Рј РІРєСѓСЃРѕРј Рё Р°СЂРѕРјР°С‚РѕРј. РџРѕРґР°С‘С‚СЃСЏ РіРѕСЂСЏС‡РёРј.	\N	t	2026-03-03 14:00:34.339893	2026-03-03 14:00:34.339893
208	3	РЎСѓСЃ Р±РёР±РµСЂ	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
209	3	Р§РµСЂРєРµР·	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
210	3	Р“СЂРёРЅ СЃР°Р»Р°С‚ Р°РІРѕРєР°РґРѕ	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
211	3	Р™РµС€РёР» СЃР°Р»Р°С‚Р°	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
212	3	РљСѓСЂРёС†Р° Рё Р°РІРѕРєР°РґРѕ СЃ Р°РїРµР»СЊСЃ СЃРѕСѓСЃРѕРј	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
214	3	РџР°РЅР¶Р°СЂ	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
215	3	РњР°РЅС‚Р°СЂ	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
216	3	РҐСЂСѓСЃС‚СЏС‰РёР№ Р±Р°РєР»Р°Р¶Р°РЅ	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
217	3	Рњ. РљР°РїСЂРёР·	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
218	3	РЎР°СЂР°Р№	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
219	3	РђРґР¶Рё СЌР·РјРµ	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
220	3	РџР°Р»РёРґР¶Р°РЅ	Р¤РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· СЃРІРµР¶РёС… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:19:31.674209	2026-03-03 14:19:31.674209
221	3	РџР°С‚Р»РёРґР¶Р°РЅ СЃРѕСѓСЃ	Р¤РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· СЃРІРµР¶РёС… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:19:31.674209	2026-03-03 14:19:31.674209
213	3	Р§РёРі РєС‘С„С‚Рµ	РЎРІРµР¶РёР№ С„РёСЂРјРµРЅРЅС‹Р№ СЃР°Р»Р°С‚ РёР· РєР°С‡РµСЃС‚РІРµРЅРЅС‹С… РёРЅРіСЂРµРґРёРµРЅС‚РѕРІ.	\N	t	2026-03-03 14:18:58.305836	2026-03-03 14:18:58.305836
\.


--
-- TOC entry 5123 (class 0 OID 16727)
-- Dependencies: 244
-- Data for Name: menu; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.menu (id, name, description, price, image_url) FROM stdin;
\.


--
-- TOC entry 5106 (class 0 OID 16499)
-- Dependencies: 227
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notifications (id, user_id, message, is_read, created_at) FROM stdin;
\.


--
-- TOC entry 5108 (class 0 OID 16510)
-- Dependencies: 229
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_items (id, order_id, dish_id, quantity, unit_price) FROM stdin;
1	7	3	1	14.00
2	7	8	1	13.00
3	8	3	1	14.00
4	8	4	1	22.00
5	9	3	1	14.00
6	9	4	1	22.00
7	10	4	4	22.00
8	10	3	2	14.00
9	11	1	1	140.00
\.


--
-- TOC entry 5110 (class 0 OID 16519)
-- Dependencies: 231
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.orders (id, user_id, table_id, booking_id, total_amount, status, created_at, updated_at) FROM stdin;
1	5	\N	\N	0.00	CREATED	2026-02-19 13:52:59.569623+03	2026-02-19 13:52:59.569648+03
2	5	\N	\N	0.00	CREATED	2026-02-20 05:40:06.665764+03	2026-02-20 05:40:06.665773+03
3	5	\N	\N	0.00	CREATED	2026-02-20 05:40:10.338486+03	2026-02-20 05:40:10.338491+03
4	5	\N	\N	0.00	CREATED	2026-02-20 05:40:15.904398+03	2026-02-20 05:40:15.904404+03
5	5	\N	\N	0.00	CREATED	2026-02-20 05:40:39.089156+03	2026-02-20 05:40:39.089169+03
7	5	\N	\N	27.00	CREATED	2026-02-20 06:32:29.420059+03	2026-02-20 06:32:29.452341+03
8	5	\N	\N	36.00	CREATED	2026-02-20 06:32:41.758872+03	2026-02-20 06:32:41.786413+03
9	5	\N	\N	36.00	CREATED	2026-02-20 14:53:51.828372+03	2026-02-20 14:53:51.869149+03
10	6	\N	\N	116.00	CREATED	2026-02-21 03:26:21.082885+03	2026-02-21 03:26:21.212979+03
11	6	\N	\N	140.00	CREATED	2026-02-24 04:11:40.433727+03	2026-02-24 04:11:40.478764+03
\.


--
-- TOC entry 5131 (class 0 OID 18149)
-- Dependencies: 252
-- Data for Name: price_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_history (id, dish_portion_id, old_price, new_price, changed_at) FROM stdin;
1	41	55.00	52.00	2026-03-03 15:08:19.357943
2	42	50.00	52.00	2026-03-03 15:08:19.357943
3	43	52.00	34.00	2026-03-03 15:08:19.357943
4	46	55.00	38.00	2026-03-03 18:51:05.794506
5	47	45.00	30.00	2026-03-03 18:51:05.794506
6	44	40.00	30.00	2026-03-03 18:51:05.794506
7	43	34.00	30.00	2026-03-03 18:58:55.807205
8	43	30.00	34.00	2026-03-03 19:05:21.668452
9	45	48.00	30.00	2026-03-03 19:05:21.668452
14	50	60.00	40.00	2026-03-04 10:33:14.113275
15	49	45.00	40.00	2026-03-04 10:33:14.113275
16	48	50.00	42.00	2026-03-04 10:33:14.113275
17	51	55.00	40.00	2026-03-04 10:33:14.113275
\.


--
-- TOC entry 5112 (class 0 OID 16529)
-- Dependencies: 233
-- Data for Name: reservations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.reservations (reservation_id, customer_name, phone, reservation_date, reservation_time, guests_count, table_id, status, created_at) FROM stdin;
\.


--
-- TOC entry 5114 (class 0 OID 16541)
-- Dependencies: 235
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, name, description) FROM stdin;
1	admin	РђРґРјРёРЅРёСЃС‚СЂР°С‚РѕСЂ СЃРёСЃС‚РµРјС‹
2	user	РћР±С‹С‡РЅС‹Р№ РїРѕР»СЊР·РѕРІР°С‚РµР»СЊ
\.


--
-- TOC entry 5116 (class 0 OID 16549)
-- Dependencies: 237
-- Data for Name: tables; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tables (id, number, capacity, zone_id, is_active, x, y, width, height, type, shape) FROM stdin;
61	30	4	5	t	0	0	1	1	STANDARD	RECTANGLE
62	35	4	5	t	150	0	1	1	STANDARD	RECTANGLE
63	31	4	5	t	0	100	1	1	STANDARD	RECTANGLE
64	36	4	5	t	150	100	1	1	STANDARD	RECTANGLE
65	32	4	5	t	0	200	1	1	STANDARD	RECTANGLE
66	37	4	5	t	150	200	1	1	STANDARD	RECTANGLE
67	33	4	5	t	0	300	1	1	STANDARD	RECTANGLE
68	38	4	5	t	150	300	1	1	STANDARD	RECTANGLE
69	34	4	5	t	0	400	1	1	STANDARD	RECTANGLE
70	39	4	5	t	150	400	1	1	STANDARD	RECTANGLE
71	40	6	5	t	350	0	1	1	SOFA	RECTANGLE
72	45	6	5	t	500	0	1	1	SOFA	RECTANGLE
73	41	6	5	t	350	100	1	1	SOFA	RECTANGLE
74	46	6	5	t	500	100	1	1	SOFA	RECTANGLE
75	42	6	5	t	350	200	1	1	SOFA	RECTANGLE
76	47	6	5	t	500	200	1	1	SOFA	RECTANGLE
77	43	6	5	t	350	300	1	1	SOFA	RECTANGLE
78	48	6	5	t	500	300	1	1	SOFA	RECTANGLE
79	44	6	5	t	350	400	1	1	SOFA	RECTANGLE
80	49	6	5	t	500	400	1	1	SOFA	RECTANGLE
81	50	4	5	t	700	200	1	1	STANDARD	RECTANGLE
82	1	6	4	t	0	0	1	1	SOFA	RECTANGLE
83	2	6	4	t	0	100	1	1	SOFA	RECTANGLE
84	3	6	4	t	0	200	1	1	SOFA	RECTANGLE
85	4	6	4	t	0	300	1	1	SOFA	RECTANGLE
86	5	6	4	t	0	400	1	1	SOFA	RECTANGLE
87	6	4	4	t	150	0	1	1	STANDARD	RECTANGLE
88	9	4	4	t	250	0	1	1	STANDARD	RECTANGLE
89	7	4	4	t	150	100	1	1	STANDARD	RECTANGLE
90	10	4	4	t	250	100	1	1	STANDARD	RECTANGLE
91	8	4	4	t	150	200	1	1	STANDARD	RECTANGLE
92	11	4	4	t	250	200	1	1	STANDARD	RECTANGLE
93	12	4	4	t	400	0	1	1	STANDARD	RECTANGLE
94	13	4	4	t	400	100	1	1	STANDARD	RECTANGLE
95	14	4	4	t	400	200	1	1	STANDARD	RECTANGLE
96	15	4	4	t	400	300	1	1	STANDARD	RECTANGLE
97	16	6	4	t	550	0	1	1	SOFA	RECTANGLE
98	17	6	4	t	550	100	1	1	SOFA	RECTANGLE
99	18	6	4	t	550	200	1	1	SOFA	RECTANGLE
100	19	6	4	t	550	300	1	1	SOFA	RECTANGLE
101	20	6	4	t	700	0	1	1	SOFA	RECTANGLE
102	23	4	4	t	800	0	1	1	STANDARD	RECTANGLE
103	21	6	4	t	700	100	1	1	SOFA	RECTANGLE
104	24	4	4	t	800	100	1	1	STANDARD	RECTANGLE
105	22	6	4	t	700	200	1	1	SOFA	RECTANGLE
106	25	4	4	t	800	200	1	1	STANDARD	RECTANGLE
107	26	4	4	t	950	100	1	1	STANDARD	RECTANGLE
108	27	4	4	t	950	200	1	1	STANDARD	RECTANGLE
109	28	4	4	t	950	300	1	1	STANDARD	RECTANGLE
110	29	6	4	t	950	0	1	1	SOFA	RECTANGLE
111	Р”РѕРї 1	2	4	t	1150	0	1	1	STANDARD	RECTANGLE
112	Р”РѕРї 2	2	4	t	1150	100	1	1	STANDARD	RECTANGLE
113	Р”РѕРї 3	2	4	t	1150	200	1	1	STANDARD	RECTANGLE
114	Р”РѕРї 4	2	4	t	1150	300	1	1	STANDARD	RECTANGLE
115	Р”РѕРї 5	2	4	t	1150	400	1	1	STANDARD	RECTANGLE
\.


--
-- TOC entry 5118 (class 0 OID 16566)
-- Dependencies: 239
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, email, hashed_password, full_name, phone_number, role_id, created_at, updated_at) FROM stdin;
1	umeda@example.com	$pbkdf2-sha256$29000$3Ls3ZkypFcKYMwZg7J3Tmg$ZMwl5xmDNnQeGrR7DMFZLv6dQaHXYZzj5EGxexd0EVw	Umeda	65	1	2026-02-07 20:10:09.695089+03	2026-02-07 20:10:09.695089+03
2	admin@example.com	$pbkdf2-sha256$29000$.r/X.p9zDmHsHYNQyrm3tg$7XLNcQ.LUQbIN5BKnSGJtrtqGgvswv73g.HT8wd/40s	Admin	1111	1	2026-02-08 10:38:46.082345+03	2026-02-08 10:38:46.082345+03
3	umedafarhodova0@gmail.com	$pbkdf2-sha256$29000$B.A8p5RSSolx7v0/h3BOyQ$cgDxDZm3nOvDMQKT5VG1OfNTzlekD16X4QqEgg95kkE	РЈРјРµРґР°	\N	\N	2026-02-08 19:46:03.565486+03	2026-02-08 19:46:03.565486+03
4	mahfuza1802@gmail.com	$pbkdf2-sha256$29000$zPm/1zrnHGOMUSoFwNj7vw$eCvCvsuHYqK9A6/N/I9WHnMQdsXJADouxEBEdJ1KeXc	РњР°С…С„СѓР·Р°	\N	\N	2026-02-11 18:57:48.520467+03	2026-02-11 18:57:48.520467+03
5	umedafarhodova@gmail.com	$pbkdf2-sha256$29000$gdCas3aOEWJMKUVo7X0vJQ$49P16CXpiHOAJk6vsnzWEpzhCWIj3kButd4n4FLzdIg	РЈРјРєР°	\N	\N	2026-02-19 18:52:16.03293+03	2026-02-19 18:52:16.03293+03
6	umedjon1@gmail.com	$pbkdf2-sha256$29000$opQSQqjV.r83ZqzV.h9DKA$12n1SHNHyMR8MoML985YfC8zp2zvEi/GnwvwH1MIQDc	РЈРјРµРґС‡РѕРЅ	\N	\N	2026-02-21 08:24:47.673115+03	2026-02-21 08:24:47.673115+03
\.


--
-- TOC entry 5120 (class 0 OID 16579)
-- Dependencies: 241
-- Data for Name: zones; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.zones (id, name, description, type) FROM stdin;
4	Зал	\N	MAIN
5	Терраса	\N	TERRACE
\.


--
-- TOC entry 5155 (class 0 OID 0)
-- Dependencies: 220
-- Name: ai_action_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.ai_action_logs_id_seq', 1, false);


--
-- TOC entry 5156 (class 0 OID 0)
-- Dependencies: 222
-- Name: bookings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.bookings_id_seq', 1, true);


--
-- TOC entry 5157 (class 0 OID 0)
-- Dependencies: 245
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.categories_id_seq', 22, true);


--
-- TOC entry 5158 (class 0 OID 0)
-- Dependencies: 224
-- Name: chat_messages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.chat_messages_id_seq', 1, false);


--
-- TOC entry 5159 (class 0 OID 0)
-- Dependencies: 226
-- Name: chat_sessions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.chat_sessions_id_seq', 1, false);


--
-- TOC entry 5160 (class 0 OID 0)
-- Dependencies: 249
-- Name: dish_portions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.dish_portions_id_seq', 496, true);


--
-- TOC entry 5161 (class 0 OID 0)
-- Dependencies: 247
-- Name: dishes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.dishes_id_seq', 517, true);


--
-- TOC entry 5162 (class 0 OID 0)
-- Dependencies: 243
-- Name: menu_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.menu_id_seq', 1, false);


--
-- TOC entry 5163 (class 0 OID 0)
-- Dependencies: 228
-- Name: notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notifications_id_seq', 1, false);


--
-- TOC entry 5164 (class 0 OID 0)
-- Dependencies: 230
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_items_id_seq', 9, true);


--
-- TOC entry 5165 (class 0 OID 0)
-- Dependencies: 232
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.orders_id_seq', 11, true);


--
-- TOC entry 5166 (class 0 OID 0)
-- Dependencies: 251
-- Name: price_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.price_history_id_seq', 17, true);


--
-- TOC entry 5167 (class 0 OID 0)
-- Dependencies: 234
-- Name: reservations_reservation_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.reservations_reservation_id_seq', 1, false);


--
-- TOC entry 5168 (class 0 OID 0)
-- Dependencies: 236
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 2, true);


--
-- TOC entry 5169 (class 0 OID 0)
-- Dependencies: 238
-- Name: tables_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tables_id_seq', 115, true);


--
-- TOC entry 5170 (class 0 OID 0)
-- Dependencies: 240
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 6, true);


--
-- TOC entry 5171 (class 0 OID 0)
-- Dependencies: 242
-- Name: zones_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.zones_id_seq', 5, true);


--
-- TOC entry 4883 (class 2606 OID 16603)
-- Name: ai_action_logs ai_action_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_action_logs
    ADD CONSTRAINT ai_action_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 4886 (class 2606 OID 16605)
-- Name: bookings bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_pkey PRIMARY KEY (id);


--
-- TOC entry 4925 (class 2606 OID 18113)
-- Name: categories categories_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_name_key UNIQUE (name);


--
-- TOC entry 4927 (class 2606 OID 18111)
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- TOC entry 4889 (class 2606 OID 16609)
-- Name: chat_messages chat_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_pkey PRIMARY KEY (id);


--
-- TOC entry 4892 (class 2606 OID 16611)
-- Name: chat_sessions chat_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_sessions
    ADD CONSTRAINT chat_sessions_pkey PRIMARY KEY (id);


--
-- TOC entry 4931 (class 2606 OID 18142)
-- Name: dish_portions dish_portions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dish_portions
    ADD CONSTRAINT dish_portions_pkey PRIMARY KEY (id);


--
-- TOC entry 4929 (class 2606 OID 18127)
-- Name: dishes dishes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dishes
    ADD CONSTRAINT dishes_pkey PRIMARY KEY (id);


--
-- TOC entry 4923 (class 2606 OID 16737)
-- Name: menu menu_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.menu
    ADD CONSTRAINT menu_pkey PRIMARY KEY (id);


--
-- TOC entry 4896 (class 2606 OID 16615)
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- TOC entry 4899 (class 2606 OID 16617)
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- TOC entry 4902 (class 2606 OID 16619)
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- TOC entry 4933 (class 2606 OID 18156)
-- Name: price_history price_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_history
    ADD CONSTRAINT price_history_pkey PRIMARY KEY (id);


--
-- TOC entry 4904 (class 2606 OID 16621)
-- Name: reservations reservations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservations
    ADD CONSTRAINT reservations_pkey PRIMARY KEY (reservation_id);


--
-- TOC entry 4908 (class 2606 OID 16623)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 4912 (class 2606 OID 16625)
-- Name: tables tables_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tables
    ADD CONSTRAINT tables_pkey PRIMARY KEY (id);


--
-- TOC entry 4916 (class 2606 OID 16627)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4919 (class 2606 OID 16629)
-- Name: zones zones_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zones
    ADD CONSTRAINT zones_name_key UNIQUE (name);


--
-- TOC entry 4921 (class 2606 OID 16631)
-- Name: zones zones_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zones
    ADD CONSTRAINT zones_pkey PRIMARY KEY (id);


--
-- TOC entry 4884 (class 1259 OID 16632)
-- Name: ix_ai_action_logs_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_ai_action_logs_id ON public.ai_action_logs USING btree (id);


--
-- TOC entry 4887 (class 1259 OID 16633)
-- Name: ix_bookings_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_bookings_id ON public.bookings USING btree (id);


--
-- TOC entry 4890 (class 1259 OID 16636)
-- Name: ix_chat_messages_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_chat_messages_id ON public.chat_messages USING btree (id);


--
-- TOC entry 4893 (class 1259 OID 16637)
-- Name: ix_chat_sessions_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_chat_sessions_id ON public.chat_sessions USING btree (id);


--
-- TOC entry 4894 (class 1259 OID 16640)
-- Name: ix_notifications_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_notifications_id ON public.notifications USING btree (id);


--
-- TOC entry 4897 (class 1259 OID 16641)
-- Name: ix_order_items_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_order_items_id ON public.order_items USING btree (id);


--
-- TOC entry 4900 (class 1259 OID 16642)
-- Name: ix_orders_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_orders_id ON public.orders USING btree (id);


--
-- TOC entry 4905 (class 1259 OID 16643)
-- Name: ix_roles_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_roles_id ON public.roles USING btree (id);


--
-- TOC entry 4906 (class 1259 OID 16644)
-- Name: ix_roles_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_roles_name ON public.roles USING btree (name);


--
-- TOC entry 4909 (class 1259 OID 16645)
-- Name: ix_tables_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tables_id ON public.tables USING btree (id);


--
-- TOC entry 4910 (class 1259 OID 16646)
-- Name: ix_tables_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tables_number ON public.tables USING btree (number);


--
-- TOC entry 4913 (class 1259 OID 16647)
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);


--
-- TOC entry 4914 (class 1259 OID 16648)
-- Name: ix_users_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_users_id ON public.users USING btree (id);


--
-- TOC entry 4917 (class 1259 OID 16649)
-- Name: ix_zones_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_zones_id ON public.zones USING btree (id);


--
-- TOC entry 4950 (class 2620 OID 18164)
-- Name: dish_portions price_change_trigger; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER price_change_trigger AFTER UPDATE ON public.dish_portions FOR EACH ROW WHEN ((old.price IS DISTINCT FROM new.price)) EXECUTE FUNCTION public.record_price_change();


--
-- TOC entry 4934 (class 2606 OID 16650)
-- Name: ai_action_logs ai_action_logs_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_action_logs
    ADD CONSTRAINT ai_action_logs_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.chat_sessions(id);


--
-- TOC entry 4935 (class 2606 OID 16655)
-- Name: bookings bookings_table_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_table_id_fkey FOREIGN KEY (table_id) REFERENCES public.tables(id);


--
-- TOC entry 4936 (class 2606 OID 16660)
-- Name: bookings bookings_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 4937 (class 2606 OID 16665)
-- Name: chat_messages chat_messages_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.chat_sessions(id);


--
-- TOC entry 4938 (class 2606 OID 16670)
-- Name: chat_sessions chat_sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_sessions
    ADD CONSTRAINT chat_sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 4948 (class 2606 OID 18143)
-- Name: dish_portions dish_portions_dish_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dish_portions
    ADD CONSTRAINT dish_portions_dish_id_fkey FOREIGN KEY (dish_id) REFERENCES public.dishes(id) ON DELETE CASCADE;


--
-- TOC entry 4947 (class 2606 OID 18128)
-- Name: dishes dishes_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dishes
    ADD CONSTRAINT dishes_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE CASCADE;


--
-- TOC entry 4939 (class 2606 OID 16680)
-- Name: notifications notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 4940 (class 2606 OID 16690)
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- TOC entry 4941 (class 2606 OID 16695)
-- Name: orders orders_booking_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES public.bookings(id);


--
-- TOC entry 4942 (class 2606 OID 16700)
-- Name: orders orders_table_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_table_id_fkey FOREIGN KEY (table_id) REFERENCES public.tables(id);


--
-- TOC entry 4943 (class 2606 OID 16705)
-- Name: orders orders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 4949 (class 2606 OID 18157)
-- Name: price_history price_history_dish_portion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_history
    ADD CONSTRAINT price_history_dish_portion_id_fkey FOREIGN KEY (dish_portion_id) REFERENCES public.dish_portions(id) ON DELETE CASCADE;


--
-- TOC entry 4944 (class 2606 OID 16710)
-- Name: reservations reservations_table_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservations
    ADD CONSTRAINT reservations_table_id_fkey FOREIGN KEY (table_id) REFERENCES public.tables(id);


--
-- TOC entry 4945 (class 2606 OID 16715)
-- Name: tables tables_zone_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tables
    ADD CONSTRAINT tables_zone_id_fkey FOREIGN KEY (zone_id) REFERENCES public.zones(id);


--
-- TOC entry 4946 (class 2606 OID 16720)
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


-- Completed on 2026-04-04 09:45:53

--
-- PostgreSQL database dump complete
--

\unrestrict 7sD79XUgl7admURckDrlbBkwIMQcgDILmh3ehhsSVmLWscx3S0LY9UK7G1dlMiV

--
-- Database "postgres" dump
--

\connect postgres

--
-- PostgreSQL database dump
--

\restrict 0rdpO3zYra8H7vTcJio5QCb4mnYOo4UDlH3WacoTJWJLrrTI0lIFeGNlNdJ5eLD

-- Dumped from database version 18.2
-- Dumped by pg_dump version 18.2

-- Started on 2026-04-04 09:45:53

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

-- Completed on 2026-04-04 09:45:53

--
-- PostgreSQL database dump complete
--

\unrestrict 0rdpO3zYra8H7vTcJio5QCb4mnYOo4UDlH3WacoTJWJLrrTI0lIFeGNlNdJ5eLD

-- Completed on 2026-04-04 09:45:53

--
-- PostgreSQL database cluster dump complete
--

