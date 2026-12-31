--
-- PostgreSQL database dump
--

\restrict 3YLpWp7EFBcLpj71tKA0fxa4UaCujoNitc6bbbtWN029UHq3ghjbqd9fxg2u3s3

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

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
-- Name: usr; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA usr;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: md_bed; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_bed (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    ward_id integer NOT NULL,
    bed_no character varying(20) NOT NULL,
    bed_category_id integer NOT NULL,
    bed_status_id integer NOT NULL,
    remarks text,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    status_since timestamp with time zone,
    status_note text
);


--
-- Name: md_bed_category; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_bed_category (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    description text,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    code character varying(20)
);


--
-- Name: md_bed_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_bed_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_bed_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_bed_category_id_seq OWNED BY public.md_bed_category.id;


--
-- Name: md_bed_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_bed_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_bed_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_bed_id_seq OWNED BY public.md_bed.id;


--
-- Name: md_bed_status; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_bed_status (
    id integer NOT NULL,
    name character varying(30) NOT NULL,
    description text,
    is_default boolean DEFAULT false NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    is_system boolean DEFAULT false NOT NULL,
    color character varying(10) DEFAULT 'slate'::character varying NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    code character varying(20)
);


--
-- Name: md_bed_status_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_bed_status_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_bed_status_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_bed_status_id_seq OWNED BY public.md_bed_status.id;


--
-- Name: md_category; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_category (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(100) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_category_id_seq OWNED BY public.md_category.id;


--
-- Name: md_department; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_department (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(150) NOT NULL,
    description text,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_department_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_department_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_department_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_department_id_seq OWNED BY public.md_department.id;


--
-- Name: md_designation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_designation (
    id integer NOT NULL,
    code character varying(20),
    staff_category_id integer NOT NULL,
    name character varying(100) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_designation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_designation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_designation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_designation_id_seq OWNED BY public.md_designation.id;


--
-- Name: md_employee; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_employee (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    staff_code character varying(20) NOT NULL,
    staff_category_id integer NOT NULL,
    title character varying(10) NOT NULL,
    full_name character varying(150) NOT NULL,
    designation_id integer NOT NULL,
    mobile character varying(10),
    registration_no character varying(50),
    status character varying(10) DEFAULT 'Active'::character varying NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    modified_by character varying(50),
    modified_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT md_employee_status_check CHECK (((status)::text = ANY ((ARRAY['Active'::character varying, 'Inactive'::character varying])::text[])))
);


--
-- Name: md_employee_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_employee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_employee_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_employee_id_seq OWNED BY public.md_employee.id;


--
-- Name: md_manufacturer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_manufacturer (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(100) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_manufacturer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_manufacturer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_manufacturer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_manufacturer_id_seq OWNED BY public.md_manufacturer.id;


--
-- Name: md_number_series; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_number_series (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    doc_type character varying(20) NOT NULL,
    prefix character varying(8) NOT NULL,
    digits integer DEFAULT 5 NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT md_number_series_digits_check CHECK (((digits >= 3) AND (digits <= 8)))
);


--
-- Name: md_number_series_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_number_series_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_number_series_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_number_series_id_seq OWNED BY public.md_number_series.id;


--
-- Name: md_package; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_package (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    payer_type character varying(20) NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(200) NOT NULL,
    amount numeric(14,2) NOT NULL,
    upper_limit numeric(14,2) NOT NULL,
    effective_from date NOT NULL,
    effective_to date,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT md_package_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT md_package_check CHECK ((effective_to >= effective_from)),
    CONSTRAINT md_package_payer_type_check CHECK (((payer_type)::text = ANY ((ARRAY['Ayushman Bharat'::character varying, 'Medical insurance'::character varying, 'Direct cash'::character varying])::text[]))),
    CONSTRAINT md_package_upper_limit_check CHECK ((upper_limit > (0)::numeric))
);


--
-- Name: md_package_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_package_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_package_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_package_id_seq OWNED BY public.md_package.id;


--
-- Name: md_payment_category; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_payment_category (
    id integer NOT NULL,
    code character varying(20),
    name character varying(60) NOT NULL,
    description text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_payment_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_payment_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_payment_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_payment_category_id_seq OWNED BY public.md_payment_category.id;


--
-- Name: md_product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_product (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    product_type character varying(20) NOT NULL,
    name character varying(255) NOT NULL,
    short_name character varying(100),
    manufacturer_id integer,
    vendor_id integer,
    category_id integer,
    subcategory_id integer,
    group_id integer,
    unit_id integer,
    pack_size character varying(50),
    hsn_code character varying(20),
    gst_rate numeric(5,2) DEFAULT 0 NOT NULL,
    purchase_price numeric(14,2),
    mrp numeric(14,2),
    reorder_level integer,
    barcode character varying(50),
    description text,
    attributes jsonb DEFAULT '{}'::jsonb NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    packs jsonb DEFAULT '[]'::jsonb NOT NULL
);


--
-- Name: md_product_group; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_product_group (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    subcategory_id integer NOT NULL,
    name character varying(100) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_product_group_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_product_group_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_product_group_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_product_group_id_seq OWNED BY public.md_product_group.id;


--
-- Name: md_product_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_product_id_seq OWNED BY public.md_product.id;


--
-- Name: md_rate; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_rate (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    charge_type character varying(10) NOT NULL,
    ward_type character varying(10),
    name character varying(200),
    unit character varying(15) NOT NULL,
    amount numeric(14,2) NOT NULL,
    effective_from date NOT NULL,
    effective_to date,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT md_rate_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT md_rate_charge_type_check CHECK (((charge_type)::text = ANY ((ARRAY['Day rate'::character varying, 'Test'::character varying, 'Procedure'::character varying, 'Equipment'::character varying])::text[]))),
    CONSTRAINT md_rate_check CHECK ((effective_to >= effective_from)),
    CONSTRAINT md_rate_check1 CHECK (((((charge_type)::text = 'Day rate'::text) = (ward_type IS NOT NULL)) AND (((charge_type)::text = 'Day rate'::text) = (name IS NULL)))),
    CONSTRAINT md_rate_unit_check CHECK (((unit)::text = ANY ((ARRAY['Per day'::character varying, 'Per hour'::character varying, 'Per test'::character varying, 'Per procedure'::character varying])::text[]))),
    CONSTRAINT md_rate_ward_type_check CHECK (((ward_type)::text = ANY ((ARRAY['ITU'::character varying, 'General'::character varying, 'Executive'::character varying])::text[])))
);


--
-- Name: md_rate_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_rate_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_rate_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_rate_id_seq OWNED BY public.md_rate.id;


--
-- Name: md_scheme; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_scheme (
    id integer NOT NULL,
    code character varying(20),
    payment_category_id integer NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_scheme_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_scheme_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_scheme_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_scheme_id_seq OWNED BY public.md_scheme.id;


--
-- Name: md_staff_category; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_staff_category (
    id integer NOT NULL,
    code character varying(20),
    name character varying(60) NOT NULL,
    description text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    code_prefix character varying(4)
);


--
-- Name: md_staff_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_staff_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_staff_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_staff_category_id_seq OWNED BY public.md_staff_category.id;


--
-- Name: md_staff_code_counter; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_staff_code_counter (
    prefix character varying(4) NOT NULL,
    last_no integer DEFAULT 0 NOT NULL
);


--
-- Name: md_store; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_store (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    name character varying(100) NOT NULL,
    store_type character varying(12) NOT NULL,
    ward_id integer,
    is_default boolean DEFAULT false NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT md_store_store_type_check CHECK (((store_type)::text = ANY ((ARRAY['Main store'::character varying, 'Pharmacy'::character varying, 'OT'::character varying, 'Ward'::character varying])::text[])))
);


--
-- Name: md_store_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_store_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_store_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_store_id_seq OWNED BY public.md_store.id;


--
-- Name: md_store_reorder; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_store_reorder (
    store_id integer NOT NULL,
    product_id integer NOT NULL,
    reorder_level numeric(14,3) NOT NULL,
    CONSTRAINT md_store_reorder_reorder_level_check CHECK ((reorder_level >= (0)::numeric))
);


--
-- Name: md_subcategory; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_subcategory (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    category_id integer NOT NULL,
    name character varying(100) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_subcategory_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_subcategory_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_subcategory_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_subcategory_id_seq OWNED BY public.md_subcategory.id;


--
-- Name: md_tenant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_tenant (
    id integer NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(150) NOT NULL,
    tenant_type character varying(20) DEFAULT 'HOSPITAL'::character varying NOT NULL,
    address text,
    phone character varying(20),
    email character varying(120),
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    issues_ip_number boolean DEFAULT false NOT NULL
);


--
-- Name: md_tenant_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_tenant_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_tenant_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_tenant_id_seq OWNED BY public.md_tenant.id;


--
-- Name: md_unit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_unit (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(100) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_unit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_unit_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_unit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_unit_id_seq OWNED BY public.md_unit.id;


--
-- Name: md_vendor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_vendor (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(150) NOT NULL,
    vendor_type_id integer NOT NULL,
    reg_address_line1 character varying(255) NOT NULL,
    reg_address_line2 character varying(255),
    reg_city character varying(100) NOT NULL,
    reg_state character varying(100) NOT NULL,
    reg_pincode character varying(10) NOT NULL,
    reg_country character varying(100) DEFAULT 'India'::character varying NOT NULL,
    billing_address_line1 character varying(255),
    billing_city character varying(100),
    billing_state character varying(100),
    billing_pincode character varying(10),
    shipping_address_line1 character varying(255),
    shipping_city character varying(100),
    shipping_state character varying(100),
    shipping_pincode character varying(10),
    gstin character varying(15),
    pan character varying(10) NOT NULL,
    tan character varying(10),
    status character varying(20) DEFAULT 'Active'::character varying NOT NULL,
    onboarding_date date DEFAULT CURRENT_DATE NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_vendor_banking; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_vendor_banking (
    id integer NOT NULL,
    vendor_id integer NOT NULL,
    bank_name character varying(100) NOT NULL,
    account_no character varying(30) NOT NULL,
    ifsc_code character varying(11) NOT NULL,
    branch_name character varying(100),
    payment_mode_pref character varying(20) DEFAULT 'NEFT'::character varying NOT NULL,
    is_primary boolean DEFAULT false NOT NULL
);


--
-- Name: md_vendor_banking_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_vendor_banking_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_vendor_banking_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_vendor_banking_id_seq OWNED BY public.md_vendor_banking.id;


--
-- Name: md_vendor_contact; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_vendor_contact (
    id integer NOT NULL,
    vendor_id integer NOT NULL,
    contact_person character varying(100) NOT NULL,
    designation character varying(100),
    phone_no character varying(20) NOT NULL,
    email character varying(100) NOT NULL,
    website character varying(150),
    is_primary boolean DEFAULT false NOT NULL
);


--
-- Name: md_vendor_contact_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_vendor_contact_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_vendor_contact_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_vendor_contact_id_seq OWNED BY public.md_vendor_contact.id;


--
-- Name: md_vendor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_vendor_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_vendor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_vendor_id_seq OWNED BY public.md_vendor.id;


--
-- Name: md_vendor_type; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_vendor_type (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: md_vendor_type_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_vendor_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_vendor_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_vendor_type_id_seq OWNED BY public.md_vendor_type.id;


--
-- Name: md_ward; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.md_ward (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    department_id integer NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(150) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(50),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    ward_type character varying(10) DEFAULT 'General'::character varying NOT NULL,
    CONSTRAINT md_ward_ward_type_check CHECK (((ward_type)::text = ANY ((ARRAY['ITU'::character varying, 'General'::character varying, 'Executive'::character varying])::text[])))
);


--
-- Name: md_ward_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.md_ward_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_ward_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.md_ward_id_seq OWNED BY public.md_ward.id;


--
-- Name: patient_lsm_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.patient_lsm_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_bed_category_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_bed_category_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_bed_status_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_bed_status_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_category_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_category_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_damage_no; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_damage_no
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_department_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_department_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_designation_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_designation_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_group_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_group_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_issue_no; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_issue_no
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_manufacturer_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_manufacturer_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_payment_category_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_payment_category_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_product_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_product_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_return_no; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_return_no
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_scheme_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_scheme_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_staff_category_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_staff_category_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_stock_in_no; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_stock_in_no
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_subcategory_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_subcategory_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_tenant_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_tenant_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_unit_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_unit_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_vendor_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_vendor_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_ward_code; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_ward_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_admission; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_admission (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    patient_id integer NOT NULL,
    ip_number character varying(30) NOT NULL,
    admitted_at timestamp with time zone NOT NULL,
    admission_type character varying(20) NOT NULL,
    source character varying(30) NOT NULL,
    diagnosis text NOT NULL,
    doctor_id integer NOT NULL,
    nurse_id integer NOT NULL,
    payer_type character varying(20) NOT NULL,
    package_id integer,
    package_amount numeric(14,2),
    approved_limit numeric(14,2),
    charge_basis character varying(20),
    status character varying(12) DEFAULT 'Admitted'::character varying NOT NULL,
    cancel_reason text,
    cancelled_by character varying(100),
    cancelled_at timestamp with time zone,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    discharged_at timestamp with time zone,
    discharge_type character varying(40),
    discharge_note text,
    discharged_by character varying(100),
    items_returned boolean,
    issues_closed boolean,
    equipment_released boolean,
    clearance_override_reason text,
    CONSTRAINT td_admission_approved_limit_check CHECK ((approved_limit > (0)::numeric)),
    CONSTRAINT td_admission_check CHECK ((((package_id IS NOT NULL) AND (package_amount IS NOT NULL) AND (approved_limit IS NOT NULL) AND (charge_basis IS NULL)) OR ((package_id IS NULL) AND (package_amount IS NULL) AND (approved_limit IS NULL) AND (charge_basis IS NOT NULL)))),
    CONSTRAINT td_admission_discharge_type_check CHECK (((discharge_type)::text = ANY ((ARRAY['Normal'::character varying, 'Against advice'::character varying, 'Referred'::character varying, 'Transferred to another department'::character varying, 'Death'::character varying])::text[]))),
    CONSTRAINT td_admission_payer_type_check CHECK (((payer_type)::text = ANY ((ARRAY['Ayushman Bharat'::character varying, 'Medical insurance'::character varying, 'Direct cash'::character varying])::text[]))),
    CONSTRAINT td_admission_status_check CHECK (((status)::text = ANY ((ARRAY['Admitted'::character varying, 'Discharged'::character varying, 'Cancelled'::character varying])::text[])))
);


--
-- Name: td_admission_audit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_admission_audit (
    id integer NOT NULL,
    admission_id integer NOT NULL,
    field character varying(30) NOT NULL,
    old_value text,
    new_value text,
    reason text,
    changed_by character varying(100),
    changed_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: td_admission_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_admission_audit_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_admission_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_admission_audit_id_seq OWNED BY public.td_admission_audit.id;


--
-- Name: td_admission_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_admission_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_admission_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_admission_id_seq OWNED BY public.td_admission.id;


--
-- Name: td_batch; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_batch (
    id integer NOT NULL,
    product_id integer NOT NULL,
    batch_no character varying(50) NOT NULL,
    expiry_date date,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    mrp numeric(14,4),
    purchase_rate numeric(14,4),
    mfg_date date,
    is_blocked boolean DEFAULT false NOT NULL,
    block_reason text
);


--
-- Name: td_batch_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_batch_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_batch_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_batch_id_seq OWNED BY public.td_batch.id;


--
-- Name: td_bed_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_bed_history (
    id integer NOT NULL,
    admission_id integer NOT NULL,
    bed_id integer NOT NULL,
    from_at timestamp with time zone NOT NULL,
    to_at timestamp with time zone,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT td_bed_history_check CHECK ((to_at >= from_at))
);


--
-- Name: td_bed_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_bed_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_bed_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_bed_history_id_seq OWNED BY public.td_bed_history.id;


--
-- Name: td_count; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_count (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    count_no character varying(20) NOT NULL,
    store_id integer NOT NULL,
    count_type character varying(20) NOT NULL,
    status character varying(10) DEFAULT 'Draft'::character varying NOT NULL,
    remarks text,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    approved_by character varying(100),
    approved_at timestamp with time zone,
    CONSTRAINT td_count_count_type_check CHECK (((count_type)::text = ANY ((ARRAY['Opening stock'::character varying, 'Physical count'::character varying, 'Adjustment'::character varying])::text[]))),
    CONSTRAINT td_count_status_check CHECK (((status)::text = ANY ((ARRAY['Draft'::character varying, 'Approved'::character varying, 'Cancelled'::character varying])::text[])))
);


--
-- Name: td_count_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_count_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_count_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_count_id_seq OWNED BY public.td_count.id;


--
-- Name: td_count_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_count_item (
    id integer NOT NULL,
    count_id integer NOT NULL,
    product_id integer NOT NULL,
    batch_no character varying(50),
    expiry_date date,
    system_qty numeric(14,3) NOT NULL,
    counted_qty numeric(14,3) NOT NULL,
    CONSTRAINT td_count_item_counted_qty_check CHECK ((counted_qty >= (0)::numeric))
);


--
-- Name: td_count_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_count_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_count_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_count_item_id_seq OWNED BY public.td_count_item.id;


--
-- Name: td_damage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_damage (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    damage_no character varying(20) NOT NULL,
    damage_date date DEFAULT CURRENT_DATE NOT NULL,
    reason character varying(50) NOT NULL,
    remarks text,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    store_id integer,
    status character varying(10) DEFAULT 'Approved'::character varying NOT NULL,
    approved_by character varying(100),
    approved_at timestamp with time zone,
    note text,
    photo text,
    CONSTRAINT td_damage_status_check CHECK (((status)::text = ANY ((ARRAY['Pending'::character varying, 'Approved'::character varying, 'Rejected'::character varying])::text[])))
);


--
-- Name: td_damage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_damage_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_damage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_damage_id_seq OWNED BY public.td_damage.id;


--
-- Name: td_damage_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_damage_item (
    id integer NOT NULL,
    damage_id integer NOT NULL,
    product_id integer NOT NULL,
    batch_id integer,
    quantity numeric(14,3) NOT NULL,
    unit_cost numeric(14,4),
    CONSTRAINT td_damage_item_quantity_check CHECK ((quantity > (0)::numeric))
);


--
-- Name: td_damage_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_damage_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_damage_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_damage_item_id_seq OWNED BY public.td_damage_item.id;


--
-- Name: td_discharge_summary; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_discharge_summary (
    admission_id integer NOT NULL,
    diagnosis text,
    procedure_done text,
    course text,
    medicines text,
    advice text,
    follow_up text,
    is_final boolean DEFAULT false NOT NULL,
    finalised_by character varying(100),
    finalised_at timestamp with time zone,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: td_discharge_summary_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_discharge_summary_history (
    id integer NOT NULL,
    admission_id integer NOT NULL,
    content jsonb NOT NULL,
    finalised_by character varying(100),
    finalised_at timestamp with time zone,
    reason text NOT NULL,
    reopened_by character varying(100),
    reopened_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: td_discharge_summary_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_discharge_summary_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_discharge_summary_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_discharge_summary_history_id_seq OWNED BY public.td_discharge_summary_history.id;


--
-- Name: td_equipment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_equipment (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    name character varying(150) NOT NULL,
    serial_no character varying(80) NOT NULL,
    ward_id integer,
    status character varying(12) DEFAULT 'Available'::character varying NOT NULL,
    notes text,
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT td_equipment_status_check CHECK (((status)::text = ANY ((ARRAY['Available'::character varying, 'In use'::character varying, 'Under repair'::character varying])::text[])))
);


--
-- Name: td_equipment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_equipment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_equipment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_equipment_id_seq OWNED BY public.td_equipment.id;


--
-- Name: td_equipment_use; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_equipment_use (
    id integer NOT NULL,
    equipment_id integer NOT NULL,
    admission_id integer NOT NULL,
    started_at timestamp with time zone NOT NULL,
    stopped_at timestamp with time zone,
    rate_amount numeric(14,2),
    rate_unit character varying(15),
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    stopped_by character varying(100),
    CONSTRAINT td_equipment_use_check CHECK ((stopped_at >= started_at))
);


--
-- Name: td_equipment_use_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_equipment_use_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_equipment_use_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_equipment_use_id_seq OWNED BY public.td_equipment_use.id;


--
-- Name: td_issue; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_issue (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    issue_no character varying(20) NOT NULL,
    issue_date date DEFAULT CURRENT_DATE NOT NULL,
    patient_id integer NOT NULL,
    remarks text,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    admission_id integer,
    awaiting_admission boolean DEFAULT false NOT NULL,
    store_id integer,
    prescriber_id integer,
    surgeon_id integer
);


--
-- Name: td_issue_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_issue_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_issue_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_issue_id_seq OWNED BY public.td_issue.id;


--
-- Name: td_issue_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_issue_item (
    id integer NOT NULL,
    issue_id integer NOT NULL,
    product_id integer NOT NULL,
    batch_id integer,
    quantity numeric(14,3) NOT NULL,
    sale_rate numeric(14,2),
    discount_percent numeric(9,6),
    gst_rate numeric(5,2),
    gst_inclusive boolean,
    taxable_amount numeric(14,2),
    gst_amount numeric(14,2),
    net_amount numeric(14,2),
    serial_no character varying(80),
    batch_reason character varying(300),
    is_implant boolean DEFAULT false NOT NULL,
    CONSTRAINT td_issue_item_quantity_check CHECK ((quantity > (0)::numeric))
);


--
-- Name: td_issue_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_issue_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_issue_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_issue_item_id_seq OWNED BY public.td_issue_item.id;


--
-- Name: td_number_counter; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_number_counter (
    series_id integer NOT NULL,
    fin_year character(4) NOT NULL,
    last_no integer NOT NULL
);


--
-- Name: td_patient; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_patient (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    lsm_patient_id character varying(20) NOT NULL,
    hospital_uhid character varying(50),
    registration_date date DEFAULT CURRENT_DATE NOT NULL,
    abha_no character varying(14),
    title character varying(10),
    first_name character varying(80) NOT NULL,
    middle_name character varying(80),
    last_name character varying(80),
    gender character varying(15) NOT NULL,
    date_of_birth date,
    age_estimated boolean DEFAULT false NOT NULL,
    marital_status character varying(20),
    guardian_name character varying(150),
    blood_group character varying(10),
    occupation character varying(100),
    photo text,
    mobile character varying(10),
    alt_mobile character varying(10),
    email character varying(120),
    address_line1 character varying(200),
    address_line2 character varying(200),
    city character varying(100),
    district character varying(100),
    state character varying(100),
    pin_code character varying(6),
    country character varying(60) DEFAULT 'India'::character varying NOT NULL,
    id_type character varying(30),
    id_number character varying(30),
    id_upload text,
    known_allergies character varying(10) NOT NULL,
    allergy_details jsonb DEFAULT '[]'::jsonb NOT NULL,
    current_medications text,
    smoking_alcohol character varying(10),
    referred_by_doctor character varying(150),
    referring_hospital character varying(200),
    patient_status character varying(15) DEFAULT 'Active'::character varying NOT NULL,
    incomplete_registration boolean DEFAULT false NOT NULL,
    merged_into integer,
    created_by character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    modified_by character varying(50),
    modified_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_patient_complete CHECK ((incomplete_registration OR ((hospital_uhid IS NOT NULL) AND (title IS NOT NULL) AND (mobile IS NOT NULL) AND (address_line1 IS NOT NULL) AND (city IS NOT NULL) AND (district IS NOT NULL) AND (state IS NOT NULL) AND (pin_code IS NOT NULL))))
);


--
-- Name: td_patient_audit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_patient_audit (
    id bigint NOT NULL,
    patient_id integer NOT NULL,
    field character varying(80) NOT NULL,
    old_value text,
    new_value text,
    changed_by character varying(50),
    changed_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: td_patient_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_patient_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_patient_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_patient_audit_id_seq OWNED BY public.td_patient_audit.id;


--
-- Name: td_patient_emergency_contact; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_patient_emergency_contact (
    id integer NOT NULL,
    patient_id integer NOT NULL,
    name character varying(150) NOT NULL,
    relationship character varying(30) NOT NULL,
    mobile character varying(10) NOT NULL,
    address text,
    is_primary boolean DEFAULT false NOT NULL
);


--
-- Name: td_patient_emergency_contact_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_patient_emergency_contact_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_patient_emergency_contact_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_patient_emergency_contact_id_seq OWNED BY public.td_patient_emergency_contact.id;


--
-- Name: td_patient_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_patient_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_patient_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_patient_id_seq OWNED BY public.td_patient.id;


--
-- Name: td_patient_insurance; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_patient_insurance (
    id integer NOT NULL,
    patient_id integer NOT NULL,
    coverage_type character varying(20) NOT NULL,
    scheme_name character varying(150) NOT NULL,
    tpa character varying(150),
    card_no character varying(60) NOT NULL,
    member_id character varying(60),
    policy_holder character varying(150),
    holder_relationship character varying(30),
    sum_insured numeric(14,2),
    valid_from date,
    valid_till date,
    card_upload text,
    scheme_id integer
);


--
-- Name: td_patient_insurance_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_patient_insurance_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_patient_insurance_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_patient_insurance_id_seq OWNED BY public.td_patient_insurance.id;


--
-- Name: td_patient_medical_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_patient_medical_history (
    id integer NOT NULL,
    patient_id integer NOT NULL,
    condition character varying(150) NOT NULL,
    since_year integer,
    remarks text
);


--
-- Name: td_patient_medical_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_patient_medical_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_patient_medical_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_patient_medical_history_id_seq OWNED BY public.td_patient_medical_history.id;


--
-- Name: td_requisition; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_requisition (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    req_no character varying(20) NOT NULL,
    from_store_id integer NOT NULL,
    to_store_id integer NOT NULL,
    status character varying(10) DEFAULT 'Raised'::character varying NOT NULL,
    remarks text,
    closed_reason text,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT td_requisition_check CHECK ((from_store_id <> to_store_id)),
    CONSTRAINT td_requisition_status_check CHECK (((status)::text = ANY ((ARRAY['Raised'::character varying, 'Part sent'::character varying, 'Sent'::character varying, 'Received'::character varying, 'Rejected'::character varying, 'Cancelled'::character varying])::text[])))
);


--
-- Name: td_requisition_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_requisition_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_requisition_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_requisition_id_seq OWNED BY public.td_requisition.id;


--
-- Name: td_requisition_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_requisition_item (
    id integer NOT NULL,
    requisition_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity numeric(14,3) NOT NULL,
    CONSTRAINT td_requisition_item_quantity_check CHECK ((quantity > (0)::numeric))
);


--
-- Name: td_requisition_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_requisition_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_requisition_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_requisition_item_id_seq OWNED BY public.td_requisition_item.id;


--
-- Name: td_return; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_return (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    return_no character varying(20) NOT NULL,
    return_date date DEFAULT CURRENT_DATE NOT NULL,
    issue_id integer NOT NULL,
    remarks text,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: td_return_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_return_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_return_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_return_id_seq OWNED BY public.td_return.id;


--
-- Name: td_return_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_return_item (
    id integer NOT NULL,
    return_id integer NOT NULL,
    issue_item_id integer NOT NULL,
    quantity numeric(14,3) NOT NULL,
    condition character varying(20) DEFAULT 'Resaleable'::character varying NOT NULL,
    reason character varying(300),
    CONSTRAINT td_return_item_condition_check CHECK (((condition)::text = ANY ((ARRAY['Resaleable'::character varying, 'Damaged'::character varying, 'Opened or unsealed'::character varying])::text[]))),
    CONSTRAINT td_return_item_quantity_check CHECK ((quantity > (0)::numeric))
);


--
-- Name: td_return_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_return_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_return_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_return_item_id_seq OWNED BY public.td_return_item.id;


--
-- Name: td_sale_rate; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_sale_rate (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    product_id integer NOT NULL,
    sale_rate numeric(14,2) NOT NULL,
    effective_from date NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    batch_id integer,
    discount_percent numeric(9,6) DEFAULT 0 NOT NULL,
    gst_inclusive boolean DEFAULT true NOT NULL,
    CONSTRAINT td_sale_rate_discount_percent_check CHECK (((discount_percent >= (0)::numeric) AND (discount_percent <= (100)::numeric))),
    CONSTRAINT td_sale_rate_sale_rate_check CHECK ((sale_rate > (0)::numeric))
);


--
-- Name: td_sale_rate_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_sale_rate_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_sale_rate_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_sale_rate_id_seq OWNED BY public.td_sale_rate.id;


--
-- Name: td_stock; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_stock (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    product_id integer NOT NULL,
    batch_id integer,
    quantity numeric(14,3) DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    store_id integer NOT NULL,
    CONSTRAINT td_stock_quantity_check CHECK ((quantity >= (0)::numeric))
);


--
-- Name: td_stock_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_stock_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_stock_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_stock_id_seq OWNED BY public.td_stock.id;


--
-- Name: td_stock_in; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_stock_in (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    entry_no character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE NOT NULL,
    invoice_no character varying(50),
    vendor_id integer,
    remarks text,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    status character varying(10) DEFAULT 'DRAFT'::character varying NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone,
    finalized_by character varying(100),
    finalized_at timestamp with time zone,
    store_id integer,
    reversed_by character varying(100),
    reversed_at timestamp with time zone,
    reverse_reason text,
    CONSTRAINT td_stock_in_status_check CHECK (((status)::text = ANY ((ARRAY['DRAFT'::character varying, 'FINAL'::character varying, 'REVERSED'::character varying])::text[])))
);


--
-- Name: td_stock_in_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_stock_in_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_stock_in_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_stock_in_id_seq OWNED BY public.td_stock_in.id;


--
-- Name: td_stock_in_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_stock_in_item (
    id integer NOT NULL,
    stock_in_id integer NOT NULL,
    product_id integer NOT NULL,
    batch_no character varying(50),
    expiry_date date,
    quantity numeric(14,3) NOT NULL,
    unit_id integer,
    pack_name character varying(50),
    pack_qty numeric(14,3) DEFAULT 1 NOT NULL,
    free_quantity numeric(14,3) DEFAULT 0 NOT NULL,
    purchase_rate numeric(14,4),
    mrp numeric(14,2),
    mfg_date date,
    CONSTRAINT td_stock_in_item_free_quantity_check CHECK ((free_quantity >= (0)::numeric)),
    CONSTRAINT td_stock_in_item_pack_qty_check CHECK ((pack_qty > (0)::numeric)),
    CONSTRAINT td_stock_in_item_quantity_check CHECK ((quantity > (0)::numeric))
);


--
-- Name: td_stock_in_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_stock_in_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_stock_in_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_stock_in_item_id_seq OWNED BY public.td_stock_in_item.id;


--
-- Name: td_stock_txn; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_stock_txn (
    id bigint NOT NULL,
    tenant_id integer NOT NULL,
    txn_type character varying(10) NOT NULL,
    stock_in_id integer,
    product_id integer NOT NULL,
    batch_id integer,
    quantity numeric(14,3) NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    issue_id integer,
    damage_id integer,
    return_id integer,
    store_id integer,
    delta numeric(14,3),
    requisition_id integer,
    count_id integer
);


--
-- Name: td_stock_txn_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_stock_txn_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_stock_txn_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_stock_txn_id_seq OWNED BY public.td_stock_txn.id;


--
-- Name: td_transfer_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.td_transfer_item (
    id integer NOT NULL,
    requisition_item_id integer NOT NULL,
    batch_id integer,
    sent numeric(14,3) NOT NULL,
    received numeric(14,3),
    sent_by character varying(100),
    sent_at timestamp with time zone DEFAULT now() NOT NULL,
    received_by character varying(100),
    received_at timestamp with time zone,
    CONSTRAINT td_transfer_item_check CHECK (((received >= (0)::numeric) AND (received <= sent))),
    CONSTRAINT td_transfer_item_sent_check CHECK ((sent > (0)::numeric))
);


--
-- Name: td_transfer_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.td_transfer_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_transfer_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.td_transfer_item_id_seq OWNED BY public.td_transfer_item.id;


--
-- Name: md_hrms_department; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.md_hrms_department (
    dept_id integer NOT NULL,
    department_name character varying(100) NOT NULL
);


--
-- Name: md_hrms_department_dept_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

ALTER TABLE usr.md_hrms_department ALTER COLUMN dept_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME usr.md_hrms_department_dept_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: md_hrms_designation; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.md_hrms_designation (
    desig_id integer NOT NULL,
    designation_name character varying(100) NOT NULL
);


--
-- Name: md_hrms_designation_desig_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

ALTER TABLE usr.md_hrms_designation ALTER COLUMN desig_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME usr.md_hrms_designation_desig_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: md_hrms_employee; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.md_hrms_employee (
    emp_id bigint NOT NULL,
    emp_code character varying(20) NOT NULL,
    first_name character varying(100) NOT NULL,
    middle_name character varying(100),
    last_name character varying(100),
    gender character(1) NOT NULL,
    date_of_joining date NOT NULL,
    date_of_birth date NOT NULL,
    marital_status character(1),
    blood_group character varying(5),
    dept_id bigint,
    desig_id bigint,
    cat_id bigint,
    job_applicant character varying(100),
    confirmation_date date,
    notice_period integer,
    offer_date date,
    contract_end_date date,
    date_of_retirement date,
    personal_email character varying(150),
    mobile_number character varying(15),
    mobile_number2 character varying(15),
    address_line1 character varying(255),
    address_line2 character varying(255),
    landmark_location character varying(150),
    city character varying(100),
    pin character varying(10),
    state_province character varying(100),
    bank_name character varying(150),
    bank_account_no character varying(50),
    ifsc_code character varying(20),
    ctc numeric(12,2) DEFAULT '0'::numeric NOT NULL,
    status character(1) DEFAULT 'A'::bpchar NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    created_by character varying,
    updated_by character varying,
    branch_id integer DEFAULT 1 NOT NULL,
    profile_pic character varying(255)
);


--
-- Name: md_hrms_employee_emp_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

ALTER TABLE usr.md_hrms_employee ALTER COLUMN emp_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME usr.md_hrms_employee_emp_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: md_menus; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.md_menus (
    id integer NOT NULL,
    menu character varying(100) NOT NULL,
    submenu character varying(100) DEFAULT ''::character varying NOT NULL,
    menu_label character varying(150) NOT NULL,
    submenu_label character varying(150) DEFAULT ''::character varying NOT NULL,
    route_path character varying(255),
    icon character varying(100),
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_menus_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

CREATE SEQUENCE usr.md_menus_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_menus_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: -
--

ALTER SEQUENCE usr.md_menus_id_seq OWNED BY usr.md_menus.id;


--
-- Name: md_role_permissions; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.md_role_permissions (
    id integer NOT NULL,
    role_id integer NOT NULL,
    menu character varying(100) NOT NULL,
    submenu character varying(100) DEFAULT ''::character varying NOT NULL,
    can_view boolean DEFAULT false NOT NULL,
    can_add boolean DEFAULT false NOT NULL,
    can_edit boolean DEFAULT false NOT NULL,
    can_delete boolean DEFAULT false NOT NULL,
    can_approve boolean DEFAULT false NOT NULL,
    can_export boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_role_permissions_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

CREATE SEQUENCE usr.md_role_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_role_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: -
--

ALTER SEQUENCE usr.md_role_permissions_id_seq OWNED BY usr.md_role_permissions.id;


--
-- Name: md_roles; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.md_roles (
    id integer NOT NULL,
    tenant_id character varying(50) DEFAULT 'DEFAULT'::character varying NOT NULL,
    code character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: md_roles_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

CREATE SEQUENCE usr.md_roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: md_roles_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: -
--

ALTER SEQUENCE usr.md_roles_id_seq OWNED BY usr.md_roles.id;


--
-- Name: td_user; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.td_user (
    id integer NOT NULL,
    user_id character varying(50) NOT NULL,
    password character varying(255) NOT NULL,
    usertype character(1) NOT NULL,
    user_status character(1) DEFAULT 'A'::bpchar NOT NULL,
    device_id character varying(55) DEFAULT 'NULL'::character varying,
    usermode character(1) DEFAULT 'W'::bpchar NOT NULL,
    date_of_birth date,
    is_approved boolean DEFAULT false NOT NULL,
    approved_by character varying(50),
    approved_at timestamp with time zone,
    rejection_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    work_mode character(1) DEFAULT 'O'::bpchar NOT NULL,
    shift_id integer DEFAULT 0,
    permission_version integer DEFAULT 1 NOT NULL,
    tenant_id character varying(50) DEFAULT 'DEFAULT'::character varying,
    department_scope jsonb DEFAULT '[]'::jsonb NOT NULL
);


--
-- Name: td_user_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

ALTER TABLE usr.td_user ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME usr.td_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: td_user_login_history; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.td_user_login_history (
    event_id bigint NOT NULL,
    tenant_id character varying(50) DEFAULT 'DEFAULT'::character varying NOT NULL,
    user_id character varying(50) NOT NULL,
    session_hash character(64),
    event_type character varying(32) NOT NULL,
    ip character varying(45),
    user_agent text,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    occurred_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: td_user_login_history_event_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

CREATE SEQUENCE usr.td_user_login_history_event_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_user_login_history_event_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: -
--

ALTER SEQUENCE usr.td_user_login_history_event_id_seq OWNED BY usr.td_user_login_history.event_id;


--
-- Name: td_user_roles; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.td_user_roles (
    id integer NOT NULL,
    tenant_id character varying(50) DEFAULT 'DEFAULT'::character varying NOT NULL,
    user_id integer NOT NULL,
    role_id integer NOT NULL,
    assigned_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: td_user_roles_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

CREATE SEQUENCE usr.td_user_roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_user_roles_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: -
--

ALTER SEQUENCE usr.td_user_roles_id_seq OWNED BY usr.td_user_roles.id;


--
-- Name: td_user_session; Type: TABLE; Schema: usr; Owner: -
--

CREATE TABLE usr.td_user_session (
    id integer NOT NULL,
    session_hash character(64) NOT NULL,
    tenant_id character varying(50) DEFAULT 'DEFAULT'::character varying NOT NULL,
    user_id character varying(50) NOT NULL,
    permission_version integer DEFAULT 1 NOT NULL,
    department_scope jsonb DEFAULT '[]'::jsonb NOT NULL,
    csrf_token character varying(128) NOT NULL,
    ip character varying(45),
    user_agent text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    last_seen_at timestamp with time zone DEFAULT now() NOT NULL,
    idle_expires_at timestamp with time zone NOT NULL,
    absolute_expires_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone
);


--
-- Name: td_user_session_id_seq; Type: SEQUENCE; Schema: usr; Owner: -
--

CREATE SEQUENCE usr.td_user_session_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: td_user_session_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: -
--

ALTER SEQUENCE usr.td_user_session_id_seq OWNED BY usr.td_user_session.id;


--
-- Name: md_bed id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed ALTER COLUMN id SET DEFAULT nextval('public.md_bed_id_seq'::regclass);


--
-- Name: md_bed_category id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed_category ALTER COLUMN id SET DEFAULT nextval('public.md_bed_category_id_seq'::regclass);


--
-- Name: md_bed_status id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed_status ALTER COLUMN id SET DEFAULT nextval('public.md_bed_status_id_seq'::regclass);


--
-- Name: md_category id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_category ALTER COLUMN id SET DEFAULT nextval('public.md_category_id_seq'::regclass);


--
-- Name: md_department id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_department ALTER COLUMN id SET DEFAULT nextval('public.md_department_id_seq'::regclass);


--
-- Name: md_designation id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_designation ALTER COLUMN id SET DEFAULT nextval('public.md_designation_id_seq'::regclass);


--
-- Name: md_employee id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_employee ALTER COLUMN id SET DEFAULT nextval('public.md_employee_id_seq'::regclass);


--
-- Name: md_manufacturer id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_manufacturer ALTER COLUMN id SET DEFAULT nextval('public.md_manufacturer_id_seq'::regclass);


--
-- Name: md_number_series id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_number_series ALTER COLUMN id SET DEFAULT nextval('public.md_number_series_id_seq'::regclass);


--
-- Name: md_package id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_package ALTER COLUMN id SET DEFAULT nextval('public.md_package_id_seq'::regclass);


--
-- Name: md_payment_category id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_payment_category ALTER COLUMN id SET DEFAULT nextval('public.md_payment_category_id_seq'::regclass);


--
-- Name: md_product id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product ALTER COLUMN id SET DEFAULT nextval('public.md_product_id_seq'::regclass);


--
-- Name: md_product_group id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product_group ALTER COLUMN id SET DEFAULT nextval('public.md_product_group_id_seq'::regclass);


--
-- Name: md_rate id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_rate ALTER COLUMN id SET DEFAULT nextval('public.md_rate_id_seq'::regclass);


--
-- Name: md_scheme id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_scheme ALTER COLUMN id SET DEFAULT nextval('public.md_scheme_id_seq'::regclass);


--
-- Name: md_staff_category id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_staff_category ALTER COLUMN id SET DEFAULT nextval('public.md_staff_category_id_seq'::regclass);


--
-- Name: md_store id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_store ALTER COLUMN id SET DEFAULT nextval('public.md_store_id_seq'::regclass);


--
-- Name: md_subcategory id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_subcategory ALTER COLUMN id SET DEFAULT nextval('public.md_subcategory_id_seq'::regclass);


--
-- Name: md_tenant id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_tenant ALTER COLUMN id SET DEFAULT nextval('public.md_tenant_id_seq'::regclass);


--
-- Name: md_unit id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_unit ALTER COLUMN id SET DEFAULT nextval('public.md_unit_id_seq'::regclass);


--
-- Name: md_vendor id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor ALTER COLUMN id SET DEFAULT nextval('public.md_vendor_id_seq'::regclass);


--
-- Name: md_vendor_banking id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor_banking ALTER COLUMN id SET DEFAULT nextval('public.md_vendor_banking_id_seq'::regclass);


--
-- Name: md_vendor_contact id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor_contact ALTER COLUMN id SET DEFAULT nextval('public.md_vendor_contact_id_seq'::regclass);


--
-- Name: md_vendor_type id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor_type ALTER COLUMN id SET DEFAULT nextval('public.md_vendor_type_id_seq'::regclass);


--
-- Name: md_ward id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_ward ALTER COLUMN id SET DEFAULT nextval('public.md_ward_id_seq'::regclass);


--
-- Name: td_admission id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission ALTER COLUMN id SET DEFAULT nextval('public.td_admission_id_seq'::regclass);


--
-- Name: td_admission_audit id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission_audit ALTER COLUMN id SET DEFAULT nextval('public.td_admission_audit_id_seq'::regclass);


--
-- Name: td_batch id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_batch ALTER COLUMN id SET DEFAULT nextval('public.td_batch_id_seq'::regclass);


--
-- Name: td_bed_history id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_bed_history ALTER COLUMN id SET DEFAULT nextval('public.td_bed_history_id_seq'::regclass);


--
-- Name: td_count id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_count ALTER COLUMN id SET DEFAULT nextval('public.td_count_id_seq'::regclass);


--
-- Name: td_count_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_count_item ALTER COLUMN id SET DEFAULT nextval('public.td_count_item_id_seq'::regclass);


--
-- Name: td_damage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage ALTER COLUMN id SET DEFAULT nextval('public.td_damage_id_seq'::regclass);


--
-- Name: td_damage_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage_item ALTER COLUMN id SET DEFAULT nextval('public.td_damage_item_id_seq'::regclass);


--
-- Name: td_discharge_summary_history id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_discharge_summary_history ALTER COLUMN id SET DEFAULT nextval('public.td_discharge_summary_history_id_seq'::regclass);


--
-- Name: td_equipment id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_equipment ALTER COLUMN id SET DEFAULT nextval('public.td_equipment_id_seq'::regclass);


--
-- Name: td_equipment_use id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_equipment_use ALTER COLUMN id SET DEFAULT nextval('public.td_equipment_use_id_seq'::regclass);


--
-- Name: td_issue id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue ALTER COLUMN id SET DEFAULT nextval('public.td_issue_id_seq'::regclass);


--
-- Name: td_issue_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue_item ALTER COLUMN id SET DEFAULT nextval('public.td_issue_item_id_seq'::regclass);


--
-- Name: td_patient id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient ALTER COLUMN id SET DEFAULT nextval('public.td_patient_id_seq'::regclass);


--
-- Name: td_patient_audit id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_audit ALTER COLUMN id SET DEFAULT nextval('public.td_patient_audit_id_seq'::regclass);


--
-- Name: td_patient_emergency_contact id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_emergency_contact ALTER COLUMN id SET DEFAULT nextval('public.td_patient_emergency_contact_id_seq'::regclass);


--
-- Name: td_patient_insurance id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_insurance ALTER COLUMN id SET DEFAULT nextval('public.td_patient_insurance_id_seq'::regclass);


--
-- Name: td_patient_medical_history id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_medical_history ALTER COLUMN id SET DEFAULT nextval('public.td_patient_medical_history_id_seq'::regclass);


--
-- Name: td_requisition id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition ALTER COLUMN id SET DEFAULT nextval('public.td_requisition_id_seq'::regclass);


--
-- Name: td_requisition_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition_item ALTER COLUMN id SET DEFAULT nextval('public.td_requisition_item_id_seq'::regclass);


--
-- Name: td_return id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_return ALTER COLUMN id SET DEFAULT nextval('public.td_return_id_seq'::regclass);


--
-- Name: td_return_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_return_item ALTER COLUMN id SET DEFAULT nextval('public.td_return_item_id_seq'::regclass);


--
-- Name: td_sale_rate id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_sale_rate ALTER COLUMN id SET DEFAULT nextval('public.td_sale_rate_id_seq'::regclass);


--
-- Name: td_stock id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock ALTER COLUMN id SET DEFAULT nextval('public.td_stock_id_seq'::regclass);


--
-- Name: td_stock_in id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in ALTER COLUMN id SET DEFAULT nextval('public.td_stock_in_id_seq'::regclass);


--
-- Name: td_stock_in_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in_item ALTER COLUMN id SET DEFAULT nextval('public.td_stock_in_item_id_seq'::regclass);


--
-- Name: td_stock_txn id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn ALTER COLUMN id SET DEFAULT nextval('public.td_stock_txn_id_seq'::regclass);


--
-- Name: td_transfer_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_transfer_item ALTER COLUMN id SET DEFAULT nextval('public.td_transfer_item_id_seq'::regclass);


--
-- Name: md_menus id; Type: DEFAULT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_menus ALTER COLUMN id SET DEFAULT nextval('usr.md_menus_id_seq'::regclass);


--
-- Name: md_role_permissions id; Type: DEFAULT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_role_permissions ALTER COLUMN id SET DEFAULT nextval('usr.md_role_permissions_id_seq'::regclass);


--
-- Name: md_roles id; Type: DEFAULT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_roles ALTER COLUMN id SET DEFAULT nextval('usr.md_roles_id_seq'::regclass);


--
-- Name: td_user_login_history event_id; Type: DEFAULT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user_login_history ALTER COLUMN event_id SET DEFAULT nextval('usr.td_user_login_history_event_id_seq'::regclass);


--
-- Name: td_user_roles id; Type: DEFAULT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user_roles ALTER COLUMN id SET DEFAULT nextval('usr.td_user_roles_id_seq'::regclass);


--
-- Name: td_user_session id; Type: DEFAULT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user_session ALTER COLUMN id SET DEFAULT nextval('usr.td_user_session_id_seq'::regclass);


--
-- Name: md_bed_category md_bed_category_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed_category
    ADD CONSTRAINT md_bed_category_name_key UNIQUE (name);


--
-- Name: md_bed_category md_bed_category_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed_category
    ADD CONSTRAINT md_bed_category_pkey PRIMARY KEY (id);


--
-- Name: md_bed md_bed_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_pkey PRIMARY KEY (id);


--
-- Name: md_bed_status md_bed_status_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed_status
    ADD CONSTRAINT md_bed_status_name_key UNIQUE (name);


--
-- Name: md_bed_status md_bed_status_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed_status
    ADD CONSTRAINT md_bed_status_pkey PRIMARY KEY (id);


--
-- Name: md_bed md_bed_ward_id_bed_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_ward_id_bed_no_key UNIQUE (ward_id, bed_no);


--
-- Name: md_category md_category_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_category
    ADD CONSTRAINT md_category_code_key UNIQUE (code);


--
-- Name: md_category md_category_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_category
    ADD CONSTRAINT md_category_pkey PRIMARY KEY (id);


--
-- Name: md_department md_department_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_department
    ADD CONSTRAINT md_department_pkey PRIMARY KEY (id);


--
-- Name: md_department md_department_tenant_id_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_department
    ADD CONSTRAINT md_department_tenant_id_code_key UNIQUE (tenant_id, code);


--
-- Name: md_designation md_designation_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_designation
    ADD CONSTRAINT md_designation_code_key UNIQUE (code);


--
-- Name: md_designation md_designation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_designation
    ADD CONSTRAINT md_designation_pkey PRIMARY KEY (id);


--
-- Name: md_employee md_employee_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_pkey PRIMARY KEY (id);


--
-- Name: md_employee md_employee_staff_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_staff_code_key UNIQUE (staff_code);


--
-- Name: md_manufacturer md_manufacturer_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_manufacturer
    ADD CONSTRAINT md_manufacturer_code_key UNIQUE (code);


--
-- Name: md_manufacturer md_manufacturer_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_manufacturer
    ADD CONSTRAINT md_manufacturer_pkey PRIMARY KEY (id);


--
-- Name: md_number_series md_number_series_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_number_series
    ADD CONSTRAINT md_number_series_pkey PRIMARY KEY (id);


--
-- Name: md_number_series md_number_series_tenant_id_doc_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_number_series
    ADD CONSTRAINT md_number_series_tenant_id_doc_type_key UNIQUE (tenant_id, doc_type);


--
-- Name: md_package md_package_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_package
    ADD CONSTRAINT md_package_pkey PRIMARY KEY (id);


--
-- Name: md_payment_category md_payment_category_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_payment_category
    ADD CONSTRAINT md_payment_category_code_key UNIQUE (code);


--
-- Name: md_payment_category md_payment_category_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_payment_category
    ADD CONSTRAINT md_payment_category_pkey PRIMARY KEY (id);


--
-- Name: md_product md_product_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_code_key UNIQUE (code);


--
-- Name: md_product_group md_product_group_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product_group
    ADD CONSTRAINT md_product_group_code_key UNIQUE (code);


--
-- Name: md_product_group md_product_group_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product_group
    ADD CONSTRAINT md_product_group_pkey PRIMARY KEY (id);


--
-- Name: md_product md_product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_pkey PRIMARY KEY (id);


--
-- Name: md_rate md_rate_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_rate
    ADD CONSTRAINT md_rate_pkey PRIMARY KEY (id);


--
-- Name: md_scheme md_scheme_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_scheme
    ADD CONSTRAINT md_scheme_code_key UNIQUE (code);


--
-- Name: md_scheme md_scheme_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_scheme
    ADD CONSTRAINT md_scheme_pkey PRIMARY KEY (id);


--
-- Name: md_staff_category md_staff_category_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_staff_category
    ADD CONSTRAINT md_staff_category_code_key UNIQUE (code);


--
-- Name: md_staff_category md_staff_category_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_staff_category
    ADD CONSTRAINT md_staff_category_pkey PRIMARY KEY (id);


--
-- Name: md_staff_code_counter md_staff_code_counter_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_staff_code_counter
    ADD CONSTRAINT md_staff_code_counter_pkey PRIMARY KEY (prefix);


--
-- Name: md_store md_store_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_store
    ADD CONSTRAINT md_store_pkey PRIMARY KEY (id);


--
-- Name: md_store_reorder md_store_reorder_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_store_reorder
    ADD CONSTRAINT md_store_reorder_pkey PRIMARY KEY (store_id, product_id);


--
-- Name: md_subcategory md_subcategory_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_subcategory
    ADD CONSTRAINT md_subcategory_code_key UNIQUE (code);


--
-- Name: md_subcategory md_subcategory_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_subcategory
    ADD CONSTRAINT md_subcategory_pkey PRIMARY KEY (id);


--
-- Name: md_tenant md_tenant_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_tenant
    ADD CONSTRAINT md_tenant_code_key UNIQUE (code);


--
-- Name: md_tenant md_tenant_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_tenant
    ADD CONSTRAINT md_tenant_pkey PRIMARY KEY (id);


--
-- Name: md_unit md_unit_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_unit
    ADD CONSTRAINT md_unit_code_key UNIQUE (code);


--
-- Name: md_unit md_unit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_unit
    ADD CONSTRAINT md_unit_pkey PRIMARY KEY (id);


--
-- Name: md_vendor_banking md_vendor_banking_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor_banking
    ADD CONSTRAINT md_vendor_banking_pkey PRIMARY KEY (id);


--
-- Name: md_vendor md_vendor_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor
    ADD CONSTRAINT md_vendor_code_key UNIQUE (code);


--
-- Name: md_vendor_contact md_vendor_contact_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor_contact
    ADD CONSTRAINT md_vendor_contact_pkey PRIMARY KEY (id);


--
-- Name: md_vendor md_vendor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor
    ADD CONSTRAINT md_vendor_pkey PRIMARY KEY (id);


--
-- Name: md_vendor_type md_vendor_type_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor_type
    ADD CONSTRAINT md_vendor_type_name_key UNIQUE (name);


--
-- Name: md_vendor_type md_vendor_type_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor_type
    ADD CONSTRAINT md_vendor_type_pkey PRIMARY KEY (id);


--
-- Name: md_ward md_ward_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_ward
    ADD CONSTRAINT md_ward_pkey PRIMARY KEY (id);


--
-- Name: md_ward md_ward_tenant_id_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_ward
    ADD CONSTRAINT md_ward_tenant_id_code_key UNIQUE (tenant_id, code);


--
-- Name: td_admission_audit td_admission_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission_audit
    ADD CONSTRAINT td_admission_audit_pkey PRIMARY KEY (id);


--
-- Name: td_admission td_admission_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_pkey PRIMARY KEY (id);


--
-- Name: td_batch td_batch_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_batch
    ADD CONSTRAINT td_batch_pkey PRIMARY KEY (id);


--
-- Name: td_batch td_batch_product_id_batch_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_batch
    ADD CONSTRAINT td_batch_product_id_batch_no_key UNIQUE (product_id, batch_no);


--
-- Name: td_bed_history td_bed_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_bed_history
    ADD CONSTRAINT td_bed_history_pkey PRIMARY KEY (id);


--
-- Name: td_count td_count_count_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_count
    ADD CONSTRAINT td_count_count_no_key UNIQUE (count_no);


--
-- Name: td_count_item td_count_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_count_item
    ADD CONSTRAINT td_count_item_pkey PRIMARY KEY (id);


--
-- Name: td_count td_count_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_count
    ADD CONSTRAINT td_count_pkey PRIMARY KEY (id);


--
-- Name: td_damage td_damage_damage_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage
    ADD CONSTRAINT td_damage_damage_no_key UNIQUE (damage_no);


--
-- Name: td_damage_item td_damage_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage_item
    ADD CONSTRAINT td_damage_item_pkey PRIMARY KEY (id);


--
-- Name: td_damage td_damage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage
    ADD CONSTRAINT td_damage_pkey PRIMARY KEY (id);


--
-- Name: td_discharge_summary_history td_discharge_summary_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_discharge_summary_history
    ADD CONSTRAINT td_discharge_summary_history_pkey PRIMARY KEY (id);


--
-- Name: td_discharge_summary td_discharge_summary_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_discharge_summary
    ADD CONSTRAINT td_discharge_summary_pkey PRIMARY KEY (admission_id);


--
-- Name: td_equipment td_equipment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_equipment
    ADD CONSTRAINT td_equipment_pkey PRIMARY KEY (id);


--
-- Name: td_equipment_use td_equipment_use_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_equipment_use
    ADD CONSTRAINT td_equipment_use_pkey PRIMARY KEY (id);


--
-- Name: td_issue td_issue_issue_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_issue_no_key UNIQUE (issue_no);


--
-- Name: td_issue_item td_issue_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue_item
    ADD CONSTRAINT td_issue_item_pkey PRIMARY KEY (id);


--
-- Name: td_issue td_issue_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_pkey PRIMARY KEY (id);


--
-- Name: td_number_counter td_number_counter_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_number_counter
    ADD CONSTRAINT td_number_counter_pkey PRIMARY KEY (series_id, fin_year);


--
-- Name: td_patient_audit td_patient_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_audit
    ADD CONSTRAINT td_patient_audit_pkey PRIMARY KEY (id);


--
-- Name: td_patient_emergency_contact td_patient_emergency_contact_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_emergency_contact
    ADD CONSTRAINT td_patient_emergency_contact_pkey PRIMARY KEY (id);


--
-- Name: td_patient_insurance td_patient_insurance_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_insurance
    ADD CONSTRAINT td_patient_insurance_pkey PRIMARY KEY (id);


--
-- Name: td_patient td_patient_lsm_patient_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_lsm_patient_id_key UNIQUE (lsm_patient_id);


--
-- Name: td_patient_medical_history td_patient_medical_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_medical_history
    ADD CONSTRAINT td_patient_medical_history_pkey PRIMARY KEY (id);


--
-- Name: td_patient td_patient_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_pkey PRIMARY KEY (id);


--
-- Name: td_patient td_patient_tenant_id_hospital_uhid_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_tenant_id_hospital_uhid_key UNIQUE (tenant_id, hospital_uhid);


--
-- Name: td_requisition_item td_requisition_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition_item
    ADD CONSTRAINT td_requisition_item_pkey PRIMARY KEY (id);


--
-- Name: td_requisition td_requisition_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition
    ADD CONSTRAINT td_requisition_pkey PRIMARY KEY (id);


--
-- Name: td_requisition td_requisition_req_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition
    ADD CONSTRAINT td_requisition_req_no_key UNIQUE (req_no);


--
-- Name: td_return_item td_return_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_return_item
    ADD CONSTRAINT td_return_item_pkey PRIMARY KEY (id);


--
-- Name: td_return td_return_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_return
    ADD CONSTRAINT td_return_pkey PRIMARY KEY (id);


--
-- Name: td_return td_return_return_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_return
    ADD CONSTRAINT td_return_return_no_key UNIQUE (return_no);


--
-- Name: td_sale_rate td_sale_rate_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_sale_rate
    ADD CONSTRAINT td_sale_rate_pkey PRIMARY KEY (id);


--
-- Name: td_stock_in td_stock_in_entry_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in
    ADD CONSTRAINT td_stock_in_entry_no_key UNIQUE (entry_no);


--
-- Name: td_stock_in_item td_stock_in_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in_item
    ADD CONSTRAINT td_stock_in_item_pkey PRIMARY KEY (id);


--
-- Name: td_stock_in td_stock_in_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in
    ADD CONSTRAINT td_stock_in_pkey PRIMARY KEY (id);


--
-- Name: td_stock td_stock_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_pkey PRIMARY KEY (id);


--
-- Name: td_stock_txn td_stock_txn_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_pkey PRIMARY KEY (id);


--
-- Name: td_transfer_item td_transfer_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_transfer_item
    ADD CONSTRAINT td_transfer_item_pkey PRIMARY KEY (id);


--
-- Name: md_menus PK_2069221287ac86e31548e1017f9; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_menus
    ADD CONSTRAINT "PK_2069221287ac86e31548e1017f9" PRIMARY KEY (id);


--
-- Name: td_user_session PK_36a952a929247bd22ffd50f48fd; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user_session
    ADD CONSTRAINT "PK_36a952a929247bd22ffd50f48fd" PRIMARY KEY (id);


--
-- Name: md_roles PK_372d626f9df591320cdca78c1c2; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_roles
    ADD CONSTRAINT "PK_372d626f9df591320cdca78c1c2" PRIMARY KEY (id);


--
-- Name: md_role_permissions PK_647089446dac723a45550eb50ca; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_role_permissions
    ADD CONSTRAINT "PK_647089446dac723a45550eb50ca" PRIMARY KEY (id);


--
-- Name: td_user_login_history PK_e23130844de483120eb9f4c0e52; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user_login_history
    ADD CONSTRAINT "PK_e23130844de483120eb9f4c0e52" PRIMARY KEY (event_id);


--
-- Name: td_user_roles PK_f7e0f83deebb63f608791d03555; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user_roles
    ADD CONSTRAINT "PK_f7e0f83deebb63f608791d03555" PRIMARY KEY (id);


--
-- Name: md_menus UQ_05fec473a1e871bb85f156fbc17; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_menus
    ADD CONSTRAINT "UQ_05fec473a1e871bb85f156fbc17" UNIQUE (menu, submenu);


--
-- Name: td_user_session UQ_311ba669149f985339d795e3da2; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user_session
    ADD CONSTRAINT "UQ_311ba669149f985339d795e3da2" UNIQUE (session_hash);


--
-- Name: td_user_roles UQ_6369d3980ec23617d72d15c73e8; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user_roles
    ADD CONSTRAINT "UQ_6369d3980ec23617d72d15c73e8" UNIQUE (tenant_id, user_id, role_id);


--
-- Name: md_role_permissions UQ_d48642e1cd85f009fe979d3afee; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_role_permissions
    ADD CONSTRAINT "UQ_d48642e1cd85f009fe979d3afee" UNIQUE (role_id, menu, submenu);


--
-- Name: td_user UQ_df49c8c5ad50e92e27e2a540a73; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user
    ADD CONSTRAINT "UQ_df49c8c5ad50e92e27e2a540a73" UNIQUE (user_id);


--
-- Name: md_hrms_department md_hrms_department_pkey; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_hrms_department
    ADD CONSTRAINT md_hrms_department_pkey PRIMARY KEY (dept_id);


--
-- Name: md_hrms_designation md_hrms_designation_pkey; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_hrms_designation
    ADD CONSTRAINT md_hrms_designation_pkey PRIMARY KEY (desig_id);


--
-- Name: md_hrms_employee md_hrms_employee_emp_code_key; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_hrms_employee
    ADD CONSTRAINT md_hrms_employee_emp_code_key UNIQUE (emp_code);


--
-- Name: md_hrms_employee md_hrms_employee_pkey; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_hrms_employee
    ADD CONSTRAINT md_hrms_employee_pkey PRIMARY KEY (emp_id);


--
-- Name: td_user td_user_pkey; Type: CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.td_user
    ADD CONSTRAINT td_user_pkey PRIMARY KEY (id);


--
-- Name: uq_admission_ip_open; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_admission_ip_open ON public.td_admission USING btree (tenant_id, upper((ip_number)::text)) WHERE (((status)::text <> 'Cancelled'::text) AND ((discharge_type)::text IS DISTINCT FROM 'Transferred to another department'::text));


--
-- Name: uq_admission_one_bed; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_admission_one_bed ON public.td_bed_history USING btree (admission_id) WHERE (to_at IS NULL);


--
-- Name: uq_admission_open; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_admission_open ON public.td_admission USING btree (tenant_id, patient_id) WHERE ((status)::text = 'Admitted'::text);


--
-- Name: uq_bed_category_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_bed_category_code ON public.md_bed_category USING btree (code);


--
-- Name: uq_bed_category_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_bed_category_name ON public.md_bed_category USING btree (lower((name)::text));


--
-- Name: uq_bed_one_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_bed_one_patient ON public.td_bed_history USING btree (bed_id) WHERE (to_at IS NULL);


--
-- Name: uq_bed_status_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_bed_status_code ON public.md_bed_status USING btree (code);


--
-- Name: uq_bed_status_default; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_bed_status_default ON public.md_bed_status USING btree (is_default) WHERE is_default;


--
-- Name: uq_bed_status_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_bed_status_name ON public.md_bed_status USING btree (lower((name)::text));


--
-- Name: uq_designation_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_designation_name ON public.md_designation USING btree (staff_category_id, lower((name)::text));


--
-- Name: uq_equipment_one_use; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_equipment_one_use ON public.td_equipment_use USING btree (equipment_id) WHERE (stopped_at IS NULL);


--
-- Name: uq_equipment_serial; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_equipment_serial ON public.td_equipment USING btree (tenant_id, lower((name)::text), lower((serial_no)::text));


--
-- Name: uq_number_series_prefix; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_number_series_prefix ON public.md_number_series USING btree (upper((prefix)::text));


--
-- Name: uq_payment_category_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_payment_category_name ON public.md_payment_category USING btree (lower((name)::text));


--
-- Name: uq_product_barcode; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_product_barcode ON public.md_product USING btree (barcode);


--
-- Name: uq_product_code_ci; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_product_code_ci ON public.md_product USING btree (lower((code)::text));


--
-- Name: uq_sale_rate_batch; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_sale_rate_batch ON public.td_sale_rate USING btree (tenant_id, product_id, batch_id, effective_from) NULLS NOT DISTINCT;


--
-- Name: uq_scheme_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_scheme_name ON public.md_scheme USING btree (payment_category_id, lower((name)::text));


--
-- Name: uq_staff_category_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_staff_category_name ON public.md_staff_category USING btree (lower((name)::text));


--
-- Name: uq_staff_category_prefix; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_staff_category_prefix ON public.md_staff_category USING btree (code_prefix);


--
-- Name: uq_stock_store; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_stock_store ON public.td_stock USING btree (store_id, product_id, batch_id) NULLS NOT DISTINCT;


--
-- Name: uq_store_default; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_store_default ON public.md_store USING btree (tenant_id) WHERE is_default;


--
-- Name: uq_store_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_store_name ON public.md_store USING btree (tenant_id, lower((name)::text));


--
-- Name: IDX_1ff766f322e8c4cfe20adf9934; Type: INDEX; Schema: usr; Owner: -
--

CREATE INDEX "IDX_1ff766f322e8c4cfe20adf9934" ON usr.td_user_roles USING btree (user_id);


--
-- Name: IDX_78b0f08659dc0a4d292a13edae; Type: INDEX; Schema: usr; Owner: -
--

CREATE INDEX "IDX_78b0f08659dc0a4d292a13edae" ON usr.td_user_roles USING btree (role_id);


--
-- Name: IDX_844bf255a05e69efe5349c327b; Type: INDEX; Schema: usr; Owner: -
--

CREATE INDEX "IDX_844bf255a05e69efe5349c327b" ON usr.md_menus USING btree (sort_order);


--
-- Name: idx_td_user_login_history_user_time; Type: INDEX; Schema: usr; Owner: -
--

CREATE INDEX idx_td_user_login_history_user_time ON usr.td_user_login_history USING btree (tenant_id, user_id, occurred_at);


--
-- Name: idx_td_user_session_active; Type: INDEX; Schema: usr; Owner: -
--

CREATE INDEX idx_td_user_session_active ON usr.td_user_session USING btree (tenant_id, user_id) WHERE (revoked_at IS NULL);


--
-- Name: idx_td_user_session_cleanup; Type: INDEX; Schema: usr; Owner: -
--

CREATE INDEX idx_td_user_session_cleanup ON usr.td_user_session USING btree (idle_expires_at, absolute_expires_at, revoked_at);


--
-- Name: md_bed md_bed_bed_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_bed_category_id_fkey FOREIGN KEY (bed_category_id) REFERENCES public.md_bed_category(id);


--
-- Name: md_bed md_bed_bed_status_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_bed_status_id_fkey FOREIGN KEY (bed_status_id) REFERENCES public.md_bed_status(id);


--
-- Name: md_bed md_bed_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_bed md_bed_ward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_ward_id_fkey FOREIGN KEY (ward_id) REFERENCES public.md_ward(id);


--
-- Name: md_department md_department_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_department
    ADD CONSTRAINT md_department_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_designation md_designation_staff_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_designation
    ADD CONSTRAINT md_designation_staff_category_id_fkey FOREIGN KEY (staff_category_id) REFERENCES public.md_staff_category(id);


--
-- Name: md_employee md_employee_designation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_designation_id_fkey FOREIGN KEY (designation_id) REFERENCES public.md_designation(id);


--
-- Name: md_employee md_employee_staff_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_staff_category_id_fkey FOREIGN KEY (staff_category_id) REFERENCES public.md_staff_category(id);


--
-- Name: md_employee md_employee_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_number_series md_number_series_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_number_series
    ADD CONSTRAINT md_number_series_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_package md_package_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_package
    ADD CONSTRAINT md_package_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_product md_product_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.md_category(id);


--
-- Name: md_product md_product_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_group_id_fkey FOREIGN KEY (group_id) REFERENCES public.md_product_group(id);


--
-- Name: md_product_group md_product_group_subcategory_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product_group
    ADD CONSTRAINT md_product_group_subcategory_id_fkey FOREIGN KEY (subcategory_id) REFERENCES public.md_subcategory(id);


--
-- Name: md_product md_product_manufacturer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_manufacturer_id_fkey FOREIGN KEY (manufacturer_id) REFERENCES public.md_manufacturer(id);


--
-- Name: md_product md_product_subcategory_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_subcategory_id_fkey FOREIGN KEY (subcategory_id) REFERENCES public.md_subcategory(id);


--
-- Name: md_product md_product_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_unit_id_fkey FOREIGN KEY (unit_id) REFERENCES public.md_unit(id);


--
-- Name: md_product md_product_vendor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_vendor_id_fkey FOREIGN KEY (vendor_id) REFERENCES public.md_vendor(id);


--
-- Name: md_rate md_rate_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_rate
    ADD CONSTRAINT md_rate_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_scheme md_scheme_payment_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_scheme
    ADD CONSTRAINT md_scheme_payment_category_id_fkey FOREIGN KEY (payment_category_id) REFERENCES public.md_payment_category(id);


--
-- Name: md_store_reorder md_store_reorder_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_store_reorder
    ADD CONSTRAINT md_store_reorder_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: md_store_reorder md_store_reorder_store_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_store_reorder
    ADD CONSTRAINT md_store_reorder_store_id_fkey FOREIGN KEY (store_id) REFERENCES public.md_store(id);


--
-- Name: md_store md_store_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_store
    ADD CONSTRAINT md_store_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_store md_store_ward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_store
    ADD CONSTRAINT md_store_ward_id_fkey FOREIGN KEY (ward_id) REFERENCES public.md_ward(id);


--
-- Name: md_subcategory md_subcategory_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_subcategory
    ADD CONSTRAINT md_subcategory_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.md_category(id);


--
-- Name: md_vendor_banking md_vendor_banking_vendor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor_banking
    ADD CONSTRAINT md_vendor_banking_vendor_id_fkey FOREIGN KEY (vendor_id) REFERENCES public.md_vendor(id) ON DELETE CASCADE;


--
-- Name: md_vendor_contact md_vendor_contact_vendor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor_contact
    ADD CONSTRAINT md_vendor_contact_vendor_id_fkey FOREIGN KEY (vendor_id) REFERENCES public.md_vendor(id) ON DELETE CASCADE;


--
-- Name: md_vendor md_vendor_vendor_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_vendor
    ADD CONSTRAINT md_vendor_vendor_type_id_fkey FOREIGN KEY (vendor_type_id) REFERENCES public.md_vendor_type(id);


--
-- Name: md_ward md_ward_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_ward
    ADD CONSTRAINT md_ward_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.md_department(id);


--
-- Name: md_ward md_ward_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.md_ward
    ADD CONSTRAINT md_ward_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_admission_audit td_admission_audit_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission_audit
    ADD CONSTRAINT td_admission_audit_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_admission(id);


--
-- Name: td_admission td_admission_doctor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES public.md_employee(id);


--
-- Name: td_admission td_admission_nurse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_nurse_id_fkey FOREIGN KEY (nurse_id) REFERENCES public.md_employee(id);


--
-- Name: td_admission td_admission_package_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_package_id_fkey FOREIGN KEY (package_id) REFERENCES public.md_package(id);


--
-- Name: td_admission td_admission_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id);


--
-- Name: td_admission td_admission_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_batch td_batch_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_batch
    ADD CONSTRAINT td_batch_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_bed_history td_bed_history_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_bed_history
    ADD CONSTRAINT td_bed_history_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_admission(id);


--
-- Name: td_bed_history td_bed_history_bed_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_bed_history
    ADD CONSTRAINT td_bed_history_bed_id_fkey FOREIGN KEY (bed_id) REFERENCES public.md_bed(id);


--
-- Name: td_count_item td_count_item_count_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_count_item
    ADD CONSTRAINT td_count_item_count_id_fkey FOREIGN KEY (count_id) REFERENCES public.td_count(id) ON DELETE CASCADE;


--
-- Name: td_count_item td_count_item_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_count_item
    ADD CONSTRAINT td_count_item_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_count td_count_store_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_count
    ADD CONSTRAINT td_count_store_id_fkey FOREIGN KEY (store_id) REFERENCES public.md_store(id);


--
-- Name: td_count td_count_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_count
    ADD CONSTRAINT td_count_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_damage_item td_damage_item_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage_item
    ADD CONSTRAINT td_damage_item_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_damage_item td_damage_item_damage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage_item
    ADD CONSTRAINT td_damage_item_damage_id_fkey FOREIGN KEY (damage_id) REFERENCES public.td_damage(id);


--
-- Name: td_damage_item td_damage_item_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage_item
    ADD CONSTRAINT td_damage_item_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_damage td_damage_store_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage
    ADD CONSTRAINT td_damage_store_id_fkey FOREIGN KEY (store_id) REFERENCES public.md_store(id);


--
-- Name: td_damage td_damage_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_damage
    ADD CONSTRAINT td_damage_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_discharge_summary td_discharge_summary_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_discharge_summary
    ADD CONSTRAINT td_discharge_summary_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_admission(id);


--
-- Name: td_discharge_summary_history td_discharge_summary_history_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_discharge_summary_history
    ADD CONSTRAINT td_discharge_summary_history_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_discharge_summary(admission_id);


--
-- Name: td_equipment td_equipment_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_equipment
    ADD CONSTRAINT td_equipment_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_equipment_use td_equipment_use_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_equipment_use
    ADD CONSTRAINT td_equipment_use_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_admission(id);


--
-- Name: td_equipment_use td_equipment_use_equipment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_equipment_use
    ADD CONSTRAINT td_equipment_use_equipment_id_fkey FOREIGN KEY (equipment_id) REFERENCES public.td_equipment(id);


--
-- Name: td_equipment td_equipment_ward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_equipment
    ADD CONSTRAINT td_equipment_ward_id_fkey FOREIGN KEY (ward_id) REFERENCES public.md_ward(id);


--
-- Name: td_issue td_issue_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_admission(id);


--
-- Name: td_issue_item td_issue_item_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue_item
    ADD CONSTRAINT td_issue_item_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_issue_item td_issue_item_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue_item
    ADD CONSTRAINT td_issue_item_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.td_issue(id);


--
-- Name: td_issue_item td_issue_item_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue_item
    ADD CONSTRAINT td_issue_item_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_issue td_issue_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id);


--
-- Name: td_issue td_issue_prescriber_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_prescriber_id_fkey FOREIGN KEY (prescriber_id) REFERENCES public.md_employee(id);


--
-- Name: td_issue td_issue_store_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_store_id_fkey FOREIGN KEY (store_id) REFERENCES public.md_store(id);


--
-- Name: td_issue td_issue_surgeon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_surgeon_id_fkey FOREIGN KEY (surgeon_id) REFERENCES public.md_employee(id);


--
-- Name: td_issue td_issue_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_number_counter td_number_counter_series_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_number_counter
    ADD CONSTRAINT td_number_counter_series_id_fkey FOREIGN KEY (series_id) REFERENCES public.md_number_series(id);


--
-- Name: td_patient_emergency_contact td_patient_emergency_contact_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_emergency_contact
    ADD CONSTRAINT td_patient_emergency_contact_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id) ON DELETE CASCADE;


--
-- Name: td_patient_insurance td_patient_insurance_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_insurance
    ADD CONSTRAINT td_patient_insurance_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id) ON DELETE CASCADE;


--
-- Name: td_patient_insurance td_patient_insurance_scheme_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_insurance
    ADD CONSTRAINT td_patient_insurance_scheme_id_fkey FOREIGN KEY (scheme_id) REFERENCES public.md_scheme(id);


--
-- Name: td_patient_medical_history td_patient_medical_history_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient_medical_history
    ADD CONSTRAINT td_patient_medical_history_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id) ON DELETE CASCADE;


--
-- Name: td_patient td_patient_merged_into_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_merged_into_fkey FOREIGN KEY (merged_into) REFERENCES public.td_patient(id);


--
-- Name: td_patient td_patient_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_requisition td_requisition_from_store_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition
    ADD CONSTRAINT td_requisition_from_store_id_fkey FOREIGN KEY (from_store_id) REFERENCES public.md_store(id);


--
-- Name: td_requisition_item td_requisition_item_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition_item
    ADD CONSTRAINT td_requisition_item_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_requisition_item td_requisition_item_requisition_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition_item
    ADD CONSTRAINT td_requisition_item_requisition_id_fkey FOREIGN KEY (requisition_id) REFERENCES public.td_requisition(id);


--
-- Name: td_requisition td_requisition_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition
    ADD CONSTRAINT td_requisition_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_requisition td_requisition_to_store_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_requisition
    ADD CONSTRAINT td_requisition_to_store_id_fkey FOREIGN KEY (to_store_id) REFERENCES public.md_store(id);


--
-- Name: td_return td_return_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_return
    ADD CONSTRAINT td_return_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.td_issue(id);


--
-- Name: td_return_item td_return_item_issue_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_return_item
    ADD CONSTRAINT td_return_item_issue_item_id_fkey FOREIGN KEY (issue_item_id) REFERENCES public.td_issue_item(id);


--
-- Name: td_return_item td_return_item_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_return_item
    ADD CONSTRAINT td_return_item_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.td_return(id);


--
-- Name: td_return td_return_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_return
    ADD CONSTRAINT td_return_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_sale_rate td_sale_rate_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_sale_rate
    ADD CONSTRAINT td_sale_rate_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_sale_rate td_sale_rate_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_sale_rate
    ADD CONSTRAINT td_sale_rate_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_sale_rate td_sale_rate_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_sale_rate
    ADD CONSTRAINT td_sale_rate_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_stock td_stock_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_stock_in_item td_stock_in_item_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in_item
    ADD CONSTRAINT td_stock_in_item_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_stock_in_item td_stock_in_item_stock_in_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in_item
    ADD CONSTRAINT td_stock_in_item_stock_in_id_fkey FOREIGN KEY (stock_in_id) REFERENCES public.td_stock_in(id) ON DELETE CASCADE;


--
-- Name: td_stock_in_item td_stock_in_item_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in_item
    ADD CONSTRAINT td_stock_in_item_unit_id_fkey FOREIGN KEY (unit_id) REFERENCES public.md_unit(id);


--
-- Name: td_stock_in td_stock_in_store_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in
    ADD CONSTRAINT td_stock_in_store_id_fkey FOREIGN KEY (store_id) REFERENCES public.md_store(id);


--
-- Name: td_stock_in td_stock_in_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in
    ADD CONSTRAINT td_stock_in_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_stock_in td_stock_in_vendor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_in
    ADD CONSTRAINT td_stock_in_vendor_id_fkey FOREIGN KEY (vendor_id) REFERENCES public.md_vendor(id);


--
-- Name: td_stock td_stock_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_stock td_stock_store_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_store_id_fkey FOREIGN KEY (store_id) REFERENCES public.md_store(id);


--
-- Name: td_stock td_stock_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_stock_txn td_stock_txn_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_stock_txn td_stock_txn_count_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_count_id_fkey FOREIGN KEY (count_id) REFERENCES public.td_count(id);


--
-- Name: td_stock_txn td_stock_txn_damage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_damage_id_fkey FOREIGN KEY (damage_id) REFERENCES public.td_damage(id);


--
-- Name: td_stock_txn td_stock_txn_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.td_issue(id);


--
-- Name: td_stock_txn td_stock_txn_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_stock_txn td_stock_txn_requisition_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_requisition_id_fkey FOREIGN KEY (requisition_id) REFERENCES public.td_requisition(id);


--
-- Name: td_stock_txn td_stock_txn_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.td_return(id);


--
-- Name: td_stock_txn td_stock_txn_stock_in_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_stock_in_id_fkey FOREIGN KEY (stock_in_id) REFERENCES public.td_stock_in(id);


--
-- Name: td_stock_txn td_stock_txn_store_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_store_id_fkey FOREIGN KEY (store_id) REFERENCES public.md_store(id);


--
-- Name: td_stock_txn td_stock_txn_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_transfer_item td_transfer_item_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_transfer_item
    ADD CONSTRAINT td_transfer_item_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_transfer_item td_transfer_item_requisition_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.td_transfer_item
    ADD CONSTRAINT td_transfer_item_requisition_item_id_fkey FOREIGN KEY (requisition_item_id) REFERENCES public.td_requisition_item(id);


--
-- Name: md_role_permissions FK_f84dd02571f6b59b49fa52d2654; Type: FK CONSTRAINT; Schema: usr; Owner: -
--

ALTER TABLE ONLY usr.md_role_permissions
    ADD CONSTRAINT "FK_f84dd02571f6b59b49fa52d2654" FOREIGN KEY (role_id) REFERENCES usr.md_roles(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict 3YLpWp7EFBcLpj71tKA0fxa4UaCujoNitc6bbbtWN029UHq3ghjbqd9fxg2u3s3

