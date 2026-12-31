--
-- PostgreSQL database dump
--

\restrict cYWMqAUtw4RGbctTEUgI5UjrNEv0rxUMG5ZyEHnpN2BhIeKgfbSQ65Q963NJNRH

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
-- Name: usr; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA usr;


ALTER SCHEMA usr OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: md_bed; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_bed OWNER TO postgres;

--
-- Name: md_bed_category; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_bed_category OWNER TO postgres;

--
-- Name: md_bed_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_bed_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_bed_category_id_seq OWNER TO postgres;

--
-- Name: md_bed_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_bed_category_id_seq OWNED BY public.md_bed_category.id;


--
-- Name: md_bed_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_bed_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_bed_id_seq OWNER TO postgres;

--
-- Name: md_bed_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_bed_id_seq OWNED BY public.md_bed.id;


--
-- Name: md_bed_status; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_bed_status OWNER TO postgres;

--
-- Name: md_bed_status_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_bed_status_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_bed_status_id_seq OWNER TO postgres;

--
-- Name: md_bed_status_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_bed_status_id_seq OWNED BY public.md_bed_status.id;


--
-- Name: md_category; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_category OWNER TO postgres;

--
-- Name: md_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_category_id_seq OWNER TO postgres;

--
-- Name: md_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_category_id_seq OWNED BY public.md_category.id;


--
-- Name: md_department; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_department OWNER TO postgres;

--
-- Name: md_department_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_department_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_department_id_seq OWNER TO postgres;

--
-- Name: md_department_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_department_id_seq OWNED BY public.md_department.id;


--
-- Name: md_designation; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_designation OWNER TO postgres;

--
-- Name: md_designation_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_designation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_designation_id_seq OWNER TO postgres;

--
-- Name: md_designation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_designation_id_seq OWNED BY public.md_designation.id;


--
-- Name: md_employee; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_employee OWNER TO postgres;

--
-- Name: md_employee_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_employee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_employee_id_seq OWNER TO postgres;

--
-- Name: md_employee_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_employee_id_seq OWNED BY public.md_employee.id;


--
-- Name: md_manufacturer; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_manufacturer OWNER TO postgres;

--
-- Name: md_manufacturer_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_manufacturer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_manufacturer_id_seq OWNER TO postgres;

--
-- Name: md_manufacturer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_manufacturer_id_seq OWNED BY public.md_manufacturer.id;


--
-- Name: md_number_series; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_number_series OWNER TO postgres;

--
-- Name: md_number_series_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_number_series_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_number_series_id_seq OWNER TO postgres;

--
-- Name: md_number_series_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_number_series_id_seq OWNED BY public.md_number_series.id;


--
-- Name: md_package; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_package OWNER TO postgres;

--
-- Name: md_package_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_package_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_package_id_seq OWNER TO postgres;

--
-- Name: md_package_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_package_id_seq OWNED BY public.md_package.id;


--
-- Name: md_payment_category; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_payment_category OWNER TO postgres;

--
-- Name: md_payment_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_payment_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_payment_category_id_seq OWNER TO postgres;

--
-- Name: md_payment_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_payment_category_id_seq OWNED BY public.md_payment_category.id;


--
-- Name: md_product; Type: TABLE; Schema: public; Owner: postgres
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
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.md_product OWNER TO postgres;

--
-- Name: md_product_group; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_product_group OWNER TO postgres;

--
-- Name: md_product_group_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_product_group_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_product_group_id_seq OWNER TO postgres;

--
-- Name: md_product_group_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_product_group_id_seq OWNED BY public.md_product_group.id;


--
-- Name: md_product_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_product_id_seq OWNER TO postgres;

--
-- Name: md_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_product_id_seq OWNED BY public.md_product.id;


--
-- Name: md_rate; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_rate OWNER TO postgres;

--
-- Name: md_rate_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_rate_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_rate_id_seq OWNER TO postgres;

--
-- Name: md_rate_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_rate_id_seq OWNED BY public.md_rate.id;


--
-- Name: md_scheme; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_scheme OWNER TO postgres;

--
-- Name: md_scheme_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_scheme_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_scheme_id_seq OWNER TO postgres;

--
-- Name: md_scheme_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_scheme_id_seq OWNED BY public.md_scheme.id;


--
-- Name: md_staff_category; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_staff_category OWNER TO postgres;

--
-- Name: md_staff_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_staff_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_staff_category_id_seq OWNER TO postgres;

--
-- Name: md_staff_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_staff_category_id_seq OWNED BY public.md_staff_category.id;


--
-- Name: md_staff_code_counter; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.md_staff_code_counter (
    prefix character varying(4) NOT NULL,
    last_no integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.md_staff_code_counter OWNER TO postgres;

--
-- Name: md_subcategory; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_subcategory OWNER TO postgres;

--
-- Name: md_subcategory_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_subcategory_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_subcategory_id_seq OWNER TO postgres;

--
-- Name: md_subcategory_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_subcategory_id_seq OWNED BY public.md_subcategory.id;


--
-- Name: md_tenant; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_tenant OWNER TO postgres;

--
-- Name: md_tenant_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_tenant_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_tenant_id_seq OWNER TO postgres;

--
-- Name: md_tenant_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_tenant_id_seq OWNED BY public.md_tenant.id;


--
-- Name: md_unit; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_unit OWNER TO postgres;

--
-- Name: md_unit_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_unit_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_unit_id_seq OWNER TO postgres;

--
-- Name: md_unit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_unit_id_seq OWNED BY public.md_unit.id;


--
-- Name: md_vendor; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_vendor OWNER TO postgres;

--
-- Name: md_vendor_banking; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_vendor_banking OWNER TO postgres;

--
-- Name: md_vendor_banking_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_vendor_banking_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_vendor_banking_id_seq OWNER TO postgres;

--
-- Name: md_vendor_banking_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_vendor_banking_id_seq OWNED BY public.md_vendor_banking.id;


--
-- Name: md_vendor_contact; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_vendor_contact OWNER TO postgres;

--
-- Name: md_vendor_contact_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_vendor_contact_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_vendor_contact_id_seq OWNER TO postgres;

--
-- Name: md_vendor_contact_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_vendor_contact_id_seq OWNED BY public.md_vendor_contact.id;


--
-- Name: md_vendor_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_vendor_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_vendor_id_seq OWNER TO postgres;

--
-- Name: md_vendor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_vendor_id_seq OWNED BY public.md_vendor.id;


--
-- Name: md_vendor_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.md_vendor_type (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE public.md_vendor_type OWNER TO postgres;

--
-- Name: md_vendor_type_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_vendor_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_vendor_type_id_seq OWNER TO postgres;

--
-- Name: md_vendor_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_vendor_type_id_seq OWNED BY public.md_vendor_type.id;


--
-- Name: md_ward; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.md_ward OWNER TO postgres;

--
-- Name: md_ward_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.md_ward_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.md_ward_id_seq OWNER TO postgres;

--
-- Name: md_ward_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.md_ward_id_seq OWNED BY public.md_ward.id;


--
-- Name: patient_lsm_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.patient_lsm_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.patient_lsm_seq OWNER TO postgres;

--
-- Name: seq_bed_category_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_bed_category_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_bed_category_code OWNER TO postgres;

--
-- Name: seq_bed_status_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_bed_status_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_bed_status_code OWNER TO postgres;

--
-- Name: seq_category_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_category_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_category_code OWNER TO postgres;

--
-- Name: seq_damage_no; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_damage_no
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_damage_no OWNER TO postgres;

--
-- Name: seq_department_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_department_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_department_code OWNER TO postgres;

--
-- Name: seq_designation_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_designation_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_designation_code OWNER TO postgres;

--
-- Name: seq_group_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_group_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_group_code OWNER TO postgres;

--
-- Name: seq_issue_no; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_issue_no
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_issue_no OWNER TO postgres;

--
-- Name: seq_manufacturer_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_manufacturer_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_manufacturer_code OWNER TO postgres;

--
-- Name: seq_payment_category_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_payment_category_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_payment_category_code OWNER TO postgres;

--
-- Name: seq_product_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_product_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_product_code OWNER TO postgres;

--
-- Name: seq_return_no; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_return_no
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_return_no OWNER TO postgres;

--
-- Name: seq_scheme_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_scheme_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_scheme_code OWNER TO postgres;

--
-- Name: seq_staff_category_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_staff_category_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_staff_category_code OWNER TO postgres;

--
-- Name: seq_stock_in_no; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_stock_in_no
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_stock_in_no OWNER TO postgres;

--
-- Name: seq_subcategory_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_subcategory_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_subcategory_code OWNER TO postgres;

--
-- Name: seq_tenant_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_tenant_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_tenant_code OWNER TO postgres;

--
-- Name: seq_unit_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_unit_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_unit_code OWNER TO postgres;

--
-- Name: seq_vendor_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_vendor_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_vendor_code OWNER TO postgres;

--
-- Name: seq_ward_code; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_ward_code
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_ward_code OWNER TO postgres;

--
-- Name: td_admission; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_admission OWNER TO postgres;

--
-- Name: td_admission_audit; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_admission_audit OWNER TO postgres;

--
-- Name: td_admission_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_admission_audit_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_admission_audit_id_seq OWNER TO postgres;

--
-- Name: td_admission_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_admission_audit_id_seq OWNED BY public.td_admission_audit.id;


--
-- Name: td_admission_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_admission_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_admission_id_seq OWNER TO postgres;

--
-- Name: td_admission_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_admission_id_seq OWNED BY public.td_admission.id;


--
-- Name: td_batch; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.td_batch (
    id integer NOT NULL,
    product_id integer NOT NULL,
    batch_no character varying(50) NOT NULL,
    expiry_date date,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.td_batch OWNER TO postgres;

--
-- Name: td_batch_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_batch_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_batch_id_seq OWNER TO postgres;

--
-- Name: td_batch_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_batch_id_seq OWNED BY public.td_batch.id;


--
-- Name: td_bed_history; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_bed_history OWNER TO postgres;

--
-- Name: td_bed_history_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_bed_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_bed_history_id_seq OWNER TO postgres;

--
-- Name: td_bed_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_bed_history_id_seq OWNED BY public.td_bed_history.id;


--
-- Name: td_damage; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.td_damage (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    damage_no character varying(20) NOT NULL,
    damage_date date DEFAULT CURRENT_DATE NOT NULL,
    reason character varying(50) NOT NULL,
    remarks text,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.td_damage OWNER TO postgres;

--
-- Name: td_damage_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_damage_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_damage_id_seq OWNER TO postgres;

--
-- Name: td_damage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_damage_id_seq OWNED BY public.td_damage.id;


--
-- Name: td_damage_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.td_damage_item (
    id integer NOT NULL,
    damage_id integer NOT NULL,
    product_id integer NOT NULL,
    batch_id integer,
    quantity numeric(14,3) NOT NULL,
    CONSTRAINT td_damage_item_quantity_check CHECK ((quantity > (0)::numeric))
);


ALTER TABLE public.td_damage_item OWNER TO postgres;

--
-- Name: td_damage_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_damage_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_damage_item_id_seq OWNER TO postgres;

--
-- Name: td_damage_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_damage_item_id_seq OWNED BY public.td_damage_item.id;


--
-- Name: td_discharge_summary; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_discharge_summary OWNER TO postgres;

--
-- Name: td_discharge_summary_history; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_discharge_summary_history OWNER TO postgres;

--
-- Name: td_discharge_summary_history_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_discharge_summary_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_discharge_summary_history_id_seq OWNER TO postgres;

--
-- Name: td_discharge_summary_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_discharge_summary_history_id_seq OWNED BY public.td_discharge_summary_history.id;


--
-- Name: td_issue; Type: TABLE; Schema: public; Owner: postgres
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
    awaiting_admission boolean DEFAULT false NOT NULL
);


ALTER TABLE public.td_issue OWNER TO postgres;

--
-- Name: td_issue_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_issue_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_issue_id_seq OWNER TO postgres;

--
-- Name: td_issue_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_issue_id_seq OWNED BY public.td_issue.id;


--
-- Name: td_issue_item; Type: TABLE; Schema: public; Owner: postgres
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
    CONSTRAINT td_issue_item_quantity_check CHECK ((quantity > (0)::numeric))
);


ALTER TABLE public.td_issue_item OWNER TO postgres;

--
-- Name: td_issue_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_issue_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_issue_item_id_seq OWNER TO postgres;

--
-- Name: td_issue_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_issue_item_id_seq OWNED BY public.td_issue_item.id;


--
-- Name: td_number_counter; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.td_number_counter (
    series_id integer NOT NULL,
    fin_year character(4) NOT NULL,
    last_no integer NOT NULL
);


ALTER TABLE public.td_number_counter OWNER TO postgres;

--
-- Name: td_patient; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_patient OWNER TO postgres;

--
-- Name: td_patient_audit; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_patient_audit OWNER TO postgres;

--
-- Name: td_patient_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_patient_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_patient_audit_id_seq OWNER TO postgres;

--
-- Name: td_patient_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_patient_audit_id_seq OWNED BY public.td_patient_audit.id;


--
-- Name: td_patient_emergency_contact; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_patient_emergency_contact OWNER TO postgres;

--
-- Name: td_patient_emergency_contact_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_patient_emergency_contact_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_patient_emergency_contact_id_seq OWNER TO postgres;

--
-- Name: td_patient_emergency_contact_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_patient_emergency_contact_id_seq OWNED BY public.td_patient_emergency_contact.id;


--
-- Name: td_patient_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_patient_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_patient_id_seq OWNER TO postgres;

--
-- Name: td_patient_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_patient_id_seq OWNED BY public.td_patient.id;


--
-- Name: td_patient_insurance; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_patient_insurance OWNER TO postgres;

--
-- Name: td_patient_insurance_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_patient_insurance_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_patient_insurance_id_seq OWNER TO postgres;

--
-- Name: td_patient_insurance_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_patient_insurance_id_seq OWNED BY public.td_patient_insurance.id;


--
-- Name: td_patient_medical_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.td_patient_medical_history (
    id integer NOT NULL,
    patient_id integer NOT NULL,
    condition character varying(150) NOT NULL,
    since_year integer,
    remarks text
);


ALTER TABLE public.td_patient_medical_history OWNER TO postgres;

--
-- Name: td_patient_medical_history_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_patient_medical_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_patient_medical_history_id_seq OWNER TO postgres;

--
-- Name: td_patient_medical_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_patient_medical_history_id_seq OWNED BY public.td_patient_medical_history.id;


--
-- Name: td_return; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_return OWNER TO postgres;

--
-- Name: td_return_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_return_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_return_id_seq OWNER TO postgres;

--
-- Name: td_return_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_return_id_seq OWNED BY public.td_return.id;


--
-- Name: td_return_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.td_return_item (
    id integer NOT NULL,
    return_id integer NOT NULL,
    issue_item_id integer NOT NULL,
    quantity numeric(14,3) NOT NULL,
    CONSTRAINT td_return_item_quantity_check CHECK ((quantity > (0)::numeric))
);


ALTER TABLE public.td_return_item OWNER TO postgres;

--
-- Name: td_return_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_return_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_return_item_id_seq OWNER TO postgres;

--
-- Name: td_return_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_return_item_id_seq OWNED BY public.td_return_item.id;


--
-- Name: td_sale_rate; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.td_sale_rate OWNER TO postgres;

--
-- Name: td_sale_rate_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_sale_rate_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_sale_rate_id_seq OWNER TO postgres;

--
-- Name: td_sale_rate_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_sale_rate_id_seq OWNED BY public.td_sale_rate.id;


--
-- Name: td_stock; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.td_stock (
    id integer NOT NULL,
    tenant_id integer NOT NULL,
    product_id integer NOT NULL,
    batch_id integer,
    quantity numeric(14,3) DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT td_stock_quantity_check CHECK ((quantity >= (0)::numeric))
);


ALTER TABLE public.td_stock OWNER TO postgres;

--
-- Name: td_stock_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_stock_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_stock_id_seq OWNER TO postgres;

--
-- Name: td_stock_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_stock_id_seq OWNED BY public.td_stock.id;


--
-- Name: td_stock_in; Type: TABLE; Schema: public; Owner: postgres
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
    CONSTRAINT td_stock_in_status_check CHECK (((status)::text = ANY ((ARRAY['DRAFT'::character varying, 'FINAL'::character varying])::text[])))
);


ALTER TABLE public.td_stock_in OWNER TO postgres;

--
-- Name: td_stock_in_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_stock_in_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_stock_in_id_seq OWNER TO postgres;

--
-- Name: td_stock_in_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_stock_in_id_seq OWNED BY public.td_stock_in.id;


--
-- Name: td_stock_in_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.td_stock_in_item (
    id integer NOT NULL,
    stock_in_id integer NOT NULL,
    product_id integer NOT NULL,
    batch_no character varying(50),
    expiry_date date,
    quantity numeric(14,3) NOT NULL,
    unit_id integer,
    CONSTRAINT td_stock_in_item_quantity_check CHECK ((quantity > (0)::numeric))
);


ALTER TABLE public.td_stock_in_item OWNER TO postgres;

--
-- Name: td_stock_in_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_stock_in_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_stock_in_item_id_seq OWNER TO postgres;

--
-- Name: td_stock_in_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_stock_in_item_id_seq OWNED BY public.td_stock_in_item.id;


--
-- Name: td_stock_txn; Type: TABLE; Schema: public; Owner: postgres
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
    return_id integer
);


ALTER TABLE public.td_stock_txn OWNER TO postgres;

--
-- Name: td_stock_txn_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.td_stock_txn_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.td_stock_txn_id_seq OWNER TO postgres;

--
-- Name: td_stock_txn_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.td_stock_txn_id_seq OWNED BY public.td_stock_txn.id;


--
-- Name: md_hrms_department; Type: TABLE; Schema: usr; Owner: postgres
--

CREATE TABLE usr.md_hrms_department (
    dept_id integer NOT NULL,
    department_name character varying(100) NOT NULL
);


ALTER TABLE usr.md_hrms_department OWNER TO postgres;

--
-- Name: md_hrms_department_dept_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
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
-- Name: md_hrms_designation; Type: TABLE; Schema: usr; Owner: postgres
--

CREATE TABLE usr.md_hrms_designation (
    desig_id integer NOT NULL,
    designation_name character varying(100) NOT NULL
);


ALTER TABLE usr.md_hrms_designation OWNER TO postgres;

--
-- Name: md_hrms_designation_desig_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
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
-- Name: md_hrms_employee; Type: TABLE; Schema: usr; Owner: postgres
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


ALTER TABLE usr.md_hrms_employee OWNER TO postgres;

--
-- Name: md_hrms_employee_emp_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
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
-- Name: md_menus; Type: TABLE; Schema: usr; Owner: postgres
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


ALTER TABLE usr.md_menus OWNER TO postgres;

--
-- Name: md_menus_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
--

CREATE SEQUENCE usr.md_menus_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE usr.md_menus_id_seq OWNER TO postgres;

--
-- Name: md_menus_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: postgres
--

ALTER SEQUENCE usr.md_menus_id_seq OWNED BY usr.md_menus.id;


--
-- Name: md_role_permissions; Type: TABLE; Schema: usr; Owner: postgres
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


ALTER TABLE usr.md_role_permissions OWNER TO postgres;

--
-- Name: md_role_permissions_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
--

CREATE SEQUENCE usr.md_role_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE usr.md_role_permissions_id_seq OWNER TO postgres;

--
-- Name: md_role_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: postgres
--

ALTER SEQUENCE usr.md_role_permissions_id_seq OWNED BY usr.md_role_permissions.id;


--
-- Name: md_roles; Type: TABLE; Schema: usr; Owner: postgres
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


ALTER TABLE usr.md_roles OWNER TO postgres;

--
-- Name: md_roles_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
--

CREATE SEQUENCE usr.md_roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE usr.md_roles_id_seq OWNER TO postgres;

--
-- Name: md_roles_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: postgres
--

ALTER SEQUENCE usr.md_roles_id_seq OWNED BY usr.md_roles.id;


--
-- Name: td_user; Type: TABLE; Schema: usr; Owner: postgres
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


ALTER TABLE usr.td_user OWNER TO postgres;

--
-- Name: td_user_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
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
-- Name: td_user_login_history; Type: TABLE; Schema: usr; Owner: postgres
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


ALTER TABLE usr.td_user_login_history OWNER TO postgres;

--
-- Name: td_user_login_history_event_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
--

CREATE SEQUENCE usr.td_user_login_history_event_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE usr.td_user_login_history_event_id_seq OWNER TO postgres;

--
-- Name: td_user_login_history_event_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: postgres
--

ALTER SEQUENCE usr.td_user_login_history_event_id_seq OWNED BY usr.td_user_login_history.event_id;


--
-- Name: td_user_roles; Type: TABLE; Schema: usr; Owner: postgres
--

CREATE TABLE usr.td_user_roles (
    id integer NOT NULL,
    tenant_id character varying(50) DEFAULT 'DEFAULT'::character varying NOT NULL,
    user_id integer NOT NULL,
    role_id integer NOT NULL,
    assigned_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE usr.td_user_roles OWNER TO postgres;

--
-- Name: td_user_roles_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
--

CREATE SEQUENCE usr.td_user_roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE usr.td_user_roles_id_seq OWNER TO postgres;

--
-- Name: td_user_roles_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: postgres
--

ALTER SEQUENCE usr.td_user_roles_id_seq OWNED BY usr.td_user_roles.id;


--
-- Name: td_user_session; Type: TABLE; Schema: usr; Owner: postgres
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


ALTER TABLE usr.td_user_session OWNER TO postgres;

--
-- Name: td_user_session_id_seq; Type: SEQUENCE; Schema: usr; Owner: postgres
--

CREATE SEQUENCE usr.td_user_session_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE usr.td_user_session_id_seq OWNER TO postgres;

--
-- Name: td_user_session_id_seq; Type: SEQUENCE OWNED BY; Schema: usr; Owner: postgres
--

ALTER SEQUENCE usr.td_user_session_id_seq OWNED BY usr.td_user_session.id;


--
-- Name: md_bed id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed ALTER COLUMN id SET DEFAULT nextval('public.md_bed_id_seq'::regclass);


--
-- Name: md_bed_category id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed_category ALTER COLUMN id SET DEFAULT nextval('public.md_bed_category_id_seq'::regclass);


--
-- Name: md_bed_status id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed_status ALTER COLUMN id SET DEFAULT nextval('public.md_bed_status_id_seq'::regclass);


--
-- Name: md_category id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_category ALTER COLUMN id SET DEFAULT nextval('public.md_category_id_seq'::regclass);


--
-- Name: md_department id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_department ALTER COLUMN id SET DEFAULT nextval('public.md_department_id_seq'::regclass);


--
-- Name: md_designation id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_designation ALTER COLUMN id SET DEFAULT nextval('public.md_designation_id_seq'::regclass);


--
-- Name: md_employee id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_employee ALTER COLUMN id SET DEFAULT nextval('public.md_employee_id_seq'::regclass);


--
-- Name: md_manufacturer id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_manufacturer ALTER COLUMN id SET DEFAULT nextval('public.md_manufacturer_id_seq'::regclass);


--
-- Name: md_number_series id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_number_series ALTER COLUMN id SET DEFAULT nextval('public.md_number_series_id_seq'::regclass);


--
-- Name: md_package id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_package ALTER COLUMN id SET DEFAULT nextval('public.md_package_id_seq'::regclass);


--
-- Name: md_payment_category id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_payment_category ALTER COLUMN id SET DEFAULT nextval('public.md_payment_category_id_seq'::regclass);


--
-- Name: md_product id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product ALTER COLUMN id SET DEFAULT nextval('public.md_product_id_seq'::regclass);


--
-- Name: md_product_group id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product_group ALTER COLUMN id SET DEFAULT nextval('public.md_product_group_id_seq'::regclass);


--
-- Name: md_rate id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_rate ALTER COLUMN id SET DEFAULT nextval('public.md_rate_id_seq'::regclass);


--
-- Name: md_scheme id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_scheme ALTER COLUMN id SET DEFAULT nextval('public.md_scheme_id_seq'::regclass);


--
-- Name: md_staff_category id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_staff_category ALTER COLUMN id SET DEFAULT nextval('public.md_staff_category_id_seq'::regclass);


--
-- Name: md_subcategory id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_subcategory ALTER COLUMN id SET DEFAULT nextval('public.md_subcategory_id_seq'::regclass);


--
-- Name: md_tenant id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_tenant ALTER COLUMN id SET DEFAULT nextval('public.md_tenant_id_seq'::regclass);


--
-- Name: md_unit id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_unit ALTER COLUMN id SET DEFAULT nextval('public.md_unit_id_seq'::regclass);


--
-- Name: md_vendor id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor ALTER COLUMN id SET DEFAULT nextval('public.md_vendor_id_seq'::regclass);


--
-- Name: md_vendor_banking id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor_banking ALTER COLUMN id SET DEFAULT nextval('public.md_vendor_banking_id_seq'::regclass);


--
-- Name: md_vendor_contact id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor_contact ALTER COLUMN id SET DEFAULT nextval('public.md_vendor_contact_id_seq'::regclass);


--
-- Name: md_vendor_type id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor_type ALTER COLUMN id SET DEFAULT nextval('public.md_vendor_type_id_seq'::regclass);


--
-- Name: md_ward id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_ward ALTER COLUMN id SET DEFAULT nextval('public.md_ward_id_seq'::regclass);


--
-- Name: td_admission id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission ALTER COLUMN id SET DEFAULT nextval('public.td_admission_id_seq'::regclass);


--
-- Name: td_admission_audit id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission_audit ALTER COLUMN id SET DEFAULT nextval('public.td_admission_audit_id_seq'::regclass);


--
-- Name: td_batch id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_batch ALTER COLUMN id SET DEFAULT nextval('public.td_batch_id_seq'::regclass);


--
-- Name: td_bed_history id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_bed_history ALTER COLUMN id SET DEFAULT nextval('public.td_bed_history_id_seq'::regclass);


--
-- Name: td_damage id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_damage ALTER COLUMN id SET DEFAULT nextval('public.td_damage_id_seq'::regclass);


--
-- Name: td_damage_item id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_damage_item ALTER COLUMN id SET DEFAULT nextval('public.td_damage_item_id_seq'::regclass);


--
-- Name: td_discharge_summary_history id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_discharge_summary_history ALTER COLUMN id SET DEFAULT nextval('public.td_discharge_summary_history_id_seq'::regclass);


--
-- Name: td_issue id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue ALTER COLUMN id SET DEFAULT nextval('public.td_issue_id_seq'::regclass);


--
-- Name: td_issue_item id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue_item ALTER COLUMN id SET DEFAULT nextval('public.td_issue_item_id_seq'::regclass);


--
-- Name: td_patient id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient ALTER COLUMN id SET DEFAULT nextval('public.td_patient_id_seq'::regclass);


--
-- Name: td_patient_audit id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_audit ALTER COLUMN id SET DEFAULT nextval('public.td_patient_audit_id_seq'::regclass);


--
-- Name: td_patient_emergency_contact id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_emergency_contact ALTER COLUMN id SET DEFAULT nextval('public.td_patient_emergency_contact_id_seq'::regclass);


--
-- Name: td_patient_insurance id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_insurance ALTER COLUMN id SET DEFAULT nextval('public.td_patient_insurance_id_seq'::regclass);


--
-- Name: td_patient_medical_history id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_medical_history ALTER COLUMN id SET DEFAULT nextval('public.td_patient_medical_history_id_seq'::regclass);


--
-- Name: td_return id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_return ALTER COLUMN id SET DEFAULT nextval('public.td_return_id_seq'::regclass);


--
-- Name: td_return_item id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_return_item ALTER COLUMN id SET DEFAULT nextval('public.td_return_item_id_seq'::regclass);


--
-- Name: td_sale_rate id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_sale_rate ALTER COLUMN id SET DEFAULT nextval('public.td_sale_rate_id_seq'::regclass);


--
-- Name: td_stock id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock ALTER COLUMN id SET DEFAULT nextval('public.td_stock_id_seq'::regclass);


--
-- Name: td_stock_in id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in ALTER COLUMN id SET DEFAULT nextval('public.td_stock_in_id_seq'::regclass);


--
-- Name: td_stock_in_item id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in_item ALTER COLUMN id SET DEFAULT nextval('public.td_stock_in_item_id_seq'::regclass);


--
-- Name: td_stock_txn id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_txn ALTER COLUMN id SET DEFAULT nextval('public.td_stock_txn_id_seq'::regclass);


--
-- Name: md_menus id; Type: DEFAULT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_menus ALTER COLUMN id SET DEFAULT nextval('usr.md_menus_id_seq'::regclass);


--
-- Name: md_role_permissions id; Type: DEFAULT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_role_permissions ALTER COLUMN id SET DEFAULT nextval('usr.md_role_permissions_id_seq'::regclass);


--
-- Name: md_roles id; Type: DEFAULT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_roles ALTER COLUMN id SET DEFAULT nextval('usr.md_roles_id_seq'::regclass);


--
-- Name: td_user_login_history event_id; Type: DEFAULT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user_login_history ALTER COLUMN event_id SET DEFAULT nextval('usr.td_user_login_history_event_id_seq'::regclass);


--
-- Name: td_user_roles id; Type: DEFAULT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user_roles ALTER COLUMN id SET DEFAULT nextval('usr.td_user_roles_id_seq'::regclass);


--
-- Name: td_user_session id; Type: DEFAULT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user_session ALTER COLUMN id SET DEFAULT nextval('usr.td_user_session_id_seq'::regclass);


--
-- Data for Name: md_bed; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_bed (id, tenant_id, ward_id, bed_no, bed_category_id, bed_status_id, remarks, is_active, created_by, created_at, updated_by, updated_at, status_since, status_note) FROM stdin;
\.


--
-- Data for Name: md_bed_category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_bed_category (id, name, sort_order, is_active, description, created_by, created_at, updated_by, updated_at, code) FROM stdin;
1	General	1	t	\N	\N	2026-12-21 14:21:36.344047+05:30	\N	2026-12-21 14:21:36.347025+05:30	BCT-0001
2	Semi-Private	2	t	\N	\N	2026-12-21 14:21:36.344047+05:30	\N	2026-12-21 14:21:36.347025+05:30	BCT-0002
3	Private	3	t	\N	\N	2026-12-21 14:21:36.344047+05:30	\N	2026-12-21 14:21:36.347025+05:30	BCT-0003
4	ICU	4	t	\N	\N	2026-12-21 14:21:36.344047+05:30	\N	2026-12-21 14:21:36.347025+05:30	BCT-0004
5	CTICU	5	t	\N	\N	2026-12-21 14:21:36.344047+05:30	\N	2026-12-21 14:21:36.347025+05:30	BCT-0005
6	HDU	6	t	\N	\N	2026-12-21 14:21:36.344047+05:30	\N	2026-12-21 14:21:36.347025+05:30	BCT-0006
\.


--
-- Data for Name: md_bed_status; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_bed_status (id, name, description, is_default, is_active, is_system, color, created_by, created_at, updated_by, updated_at, code) FROM stdin;
1	Vacant	\N	t	t	t	green	\N	2026-12-21 14:18:46.930131+05:30	hmstest	2026-12-21 14:20:13.665302+05:30	BST-0001
2	Occupied	Patient is admitted to the bed	f	t	t	red	\N	2026-12-21 14:18:46.930131+05:30	\N	2026-12-21 14:18:46.930971+05:30	BST-0002
3	Transferred	Bed transferred to another ward	f	t	t	amber	\N	2026-12-21 14:18:46.930131+05:30	\N	2026-12-21 14:18:46.930971+05:30	BST-0003
4	Repair	Bed under maintenance work	f	t	t	slate	\N	2026-12-21 14:18:46.930131+05:30	\N	2026-12-21 14:18:46.930971+05:30	BST-0004
38	Blocked	Not to be allotted	f	t	t	slate	\N	2026-12-28 13:44:16.731847+05:30	\N	2026-12-28 13:44:16.731847+05:30	BST-0006
39	Cleaning	Released; waiting for the ward to mark it ready	f	t	t	amber	\N	2026-12-28 13:44:16.731847+05:30	\N	2026-12-28 13:44:16.731847+05:30	BST-0007
\.


--
-- Data for Name: md_category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_category (id, code, name, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	CAT-0001	CARDIOLOGY	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
2	CAT-0002	CTVS	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
3	CAT-0003	SUTURE	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
4	CAT-0004	DIALYSIS CONSUMABLES	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
5	CAT-0005	ANESTHESIA CONSUMABLES	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
6	CAT-0006	CANNULA	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
7	CAT-0007	BOVINE PERICARDIAL PATCH	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
\.


--
-- Data for Name: md_department; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_department (id, tenant_id, code, name, description, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	1	DEP-0001	Cardio Thoracic & Vascular Surgery (CTVS)	\N	t	\N	2026-12-21 13:13:32.240535+05:30	\N	2026-12-21 13:13:32.240535+05:30
\.


--
-- Data for Name: md_designation; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_designation (id, code, staff_category_id, name, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	DSG-0001	1	CTVS Consultant Surgeon	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
2	DSG-0002	1	Cardiac Anaesthetist	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
3	DSG-0003	1	Intensivist	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
4	DSG-0004	1	Cardiologist	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
5	DSG-0005	1	Resident / RMO	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
6	DSG-0006	1	Duty Medical Officer	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
7	DSG-0007	2	Nursing Superintendent	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
8	DSG-0008	2	Sister / Nurse In-Charge	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
9	DSG-0009	2	ICU Staff Nurse	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
10	DSG-0010	2	OT / Scrub Nurse	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
11	DSG-0011	2	Ward Staff Nurse	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
12	DSG-0012	3	Perfusionist	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
13	DSG-0013	3	OT Technician	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
14	DSG-0014	3	Anaesthesia Technician	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
15	DSG-0015	3	Cath Lab Technician	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
16	DSG-0016	3	Respiratory Therapist	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
17	DSG-0017	3	Physiotherapist	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
18	DSG-0018	3	Dietitian	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
19	DSG-0019	3	Lab Technician	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
20	DSG-0020	4	Registered Pharmacist	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
21	DSG-0021	4	Pharmacy Assistant	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
22	DSG-0022	4	Clerk	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
23	DSG-0023	5	Ward Attendant / GDA	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
24	DSG-0024	5	Ward Clerk / Data-Entry Operator	t	\N	2026-12-21 18:22:48.745626+05:30	\N	2026-12-21 18:22:48.745626+05:30
\.


--
-- Data for Name: md_employee; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_employee (id, tenant_id, staff_code, staff_category_id, title, full_name, designation_id, mobile, registration_no, status, created_by, created_at, modified_by, modified_at) FROM stdin;
\.


--
-- Data for Name: md_manufacturer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_manufacturer (id, code, name, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	MFR-0001	ACE CATHTECH	t	\N	2026-08-18 18:57:36.21812+05:30	\N	2026-08-18 18:57:36.21812+05:30
2	MFR-0002	GETINGE	t	\N	2026-09-08 17:32:38.152112+05:30	\N	2026-09-08 17:32:38.152112+05:30
3	MFR-0003	ABBOTT (ST. JUDE)	t	\N	2026-09-08 17:33:01.091362+05:30	\N	2026-09-08 17:33:01.091362+05:30
4	MFR-0004	CHASE MEDICAL	t	\N	2026-09-08 17:33:21.722468+05:30	\N	2026-09-08 17:33:21.722468+05:30
5	MFR-0005	MEDTRONIC	t	\N	2026-09-08 17:33:30.935088+05:30	\N	2026-09-08 17:33:30.935088+05:30
6	MFR-0006	AMS (ADVANCED MEDTECH SOLUTION)	t	\N	2026-09-08 17:33:51.576672+05:30	\N	2026-09-08 17:33:51.576672+05:30
7	MFR-0007	ADVANCED MEDICAL SOLUTION (PETERS SURGICAL)	t	\N	2026-09-08 17:34:19.799451+05:30	\N	2026-09-08 17:34:19.799451+05:30
8	MFR-0008	AVATAR	t	\N	2026-09-08 17:34:36.176756+05:30	\N	2026-09-08 17:34:36.176756+05:30
9	MFR-0009	CHASE MEDICAL	t	\N	2026-09-08 17:34:48.046127+05:30	\N	2026-09-08 17:34:48.046127+05:30
10	MFR-0010	TERUMO	t	\N	2026-09-08 17:34:55.562696+05:30	\N	2026-09-08 17:34:55.562696+05:30
11	MFR-0011	HEMONART	t	\N	2026-09-08 17:35:01.202103+05:30	\N	2026-09-08 17:35:01.202103+05:30
12	MFR-0012	CENTINIAL	t	\N	2026-09-08 17:35:53.783721+05:30	\N	2026-09-08 17:35:53.783721+05:30
13	MFR-0013	TELEFLEX	t	\N	2026-09-08 17:36:42.588329+05:30	\N	2026-09-08 17:36:42.588329+05:30
14	MFR-0014	INTEGRA	t	\N	2026-09-08 17:37:04.34297+05:30	\N	2026-09-08 17:37:04.34297+05:30
15	MFR-0015	SYNKROMAX	t	\N	2026-09-08 17:37:21.238068+05:30	\N	2026-09-08 17:37:21.238068+05:30
16	MFR-0016	HELMIER	t	\N	2026-09-08 17:37:31.936559+05:30	\N	2026-09-08 17:37:31.936559+05:30
17	MFR-0017	CAPTURE MEDITECH	t	\N	2026-09-08 17:37:48.720026+05:30	\N	2026-09-08 17:37:48.720026+05:30
\.


--
-- Data for Name: md_number_series; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_number_series (id, tenant_id, doc_type, prefix, digits, updated_by, updated_at) FROM stdin;
12	1	STOCK_IN	SIN1	5	\N	2026-12-28 13:06:14.818203+05:30
13	1	ISSUE	ISS1	5	\N	2026-12-28 13:06:14.818203+05:30
14	1	DAMAGE	DMG1	5	\N	2026-12-28 13:06:14.818203+05:30
15	1	RETURN	RET1	5	\N	2026-12-28 13:06:14.818203+05:30
16	1	INVOICE	INV1	5	\N	2026-12-28 13:06:14.818203+05:30
17	1	CREDIT_NOTE	CRN1	5	\N	2026-12-28 13:06:14.818203+05:30
18	1	DEBIT_NOTE	DBN1	5	\N	2026-12-28 13:06:14.818203+05:30
\.


--
-- Data for Name: md_package; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_package (id, tenant_id, payer_type, code, name, amount, upper_limit, effective_from, effective_to, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- Data for Name: md_payment_category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_payment_category (id, code, name, description, sort_order, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	PCT-0001	Govt Scheme	\N	1	t	\N	2026-12-21 16:21:23.178638+05:30	\N	2026-12-21 16:21:23.178638+05:30
2	PCT-0002	Insurance	\N	2	t	\N	2026-12-21 16:21:23.178638+05:30	\N	2026-12-21 16:21:23.178638+05:30
3	PCT-0003	Corporate	\N	3	t	\N	2026-12-21 16:21:23.178638+05:30	\N	2026-12-21 16:21:23.178638+05:30
4	PCT-0004	CGHS	\N	0	t	admin	2026-12-21 16:24:04.809331+05:30	admin	2026-12-21 16:24:12.644471+05:30
\.


--
-- Data for Name: md_product; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_product (id, code, product_type, name, short_name, manufacturer_id, vendor_id, category_id, subcategory_id, group_id, unit_id, pack_size, hsn_code, gst_rate, purchase_price, mrp, reorder_level, barcode, description, attributes, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	PRD-0001	medicine	Cetrizine	CTZ	3	4	2	2	1	1	10	684954	2.50	5.00	10.00	10	10000000	Anti Allergic	{"route": "Oral", "storage": "Room temperature", "strength": "500mg", "high_alert": false, "dosage_form": "Tablet", "generic_name": "Cetzine", "drug_schedule": "H", "prescription_required": false}	t	admin	2026-12-28 10:07:24.135328+05:30	admin	2026-12-28 10:07:24.135328+05:30
\.


--
-- Data for Name: md_product_group; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_product_group (id, code, subcategory_id, name, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	GRP-0001	2	GROUP TEST	t	admin	2026-12-28 10:05:52.97178+05:30	admin	2026-12-28 10:05:52.97178+05:30
\.


--
-- Data for Name: md_rate; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_rate (id, tenant_id, charge_type, ward_type, name, unit, amount, effective_from, effective_to, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- Data for Name: md_scheme; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_scheme (id, code, payment_category_id, name, description, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	SCH-0001	1	PM-JAY	Ayushman Bharat Pradhan Mantri Jan Arogya Yojana	t	\N	2026-12-21 16:21:23.18185+05:30	\N	2026-12-21 16:21:23.18185+05:30
2	SCH-0002	1	WBHS	West Bengal Health Scheme	t	\N	2026-12-21 16:21:23.18185+05:30	\N	2026-12-21 16:21:23.18185+05:30
3	SCH-0003	1	CGHS	Central Government Health Scheme	t	\N	2026-12-21 16:21:23.18185+05:30	\N	2026-12-21 16:21:23.18185+05:30
4	SCH-0004	1	ECHS	Ex-Servicemen Contributory Health Scheme	t	\N	2026-12-21 16:21:23.18185+05:30	\N	2026-12-21 16:21:23.18185+05:30
5	SCH-0005	1	ESIC	Employees' State Insurance Corporation	t	\N	2026-12-21 16:21:23.18185+05:30	\N	2026-12-21 16:21:23.18185+05:30
\.


--
-- Data for Name: md_staff_category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_staff_category (id, code, name, description, sort_order, is_active, created_by, created_at, updated_by, updated_at, code_prefix) FROM stdin;
2	MSC-0002	Nurse	\N	2	t	\N	2026-12-21 17:02:15.543207+05:30	\N	2026-12-21 17:02:15.543207+05:30	NS
3	MSC-0003	Allied Health	\N	3	t	\N	2026-12-21 17:02:15.543207+05:30	\N	2026-12-21 17:02:15.543207+05:30	AH
4	MSC-0004	Pharmacy	\N	4	t	\N	2026-12-21 17:02:15.543207+05:30	\N	2026-12-21 17:02:15.543207+05:30	PH
5	MSC-0005	Support	\N	5	t	\N	2026-12-21 17:02:15.543207+05:30	\N	2026-12-21 17:02:15.543207+05:30	SP
1	MSC-0001	Doctor	\N	1	t	\N	2026-12-21 17:02:15.543207+05:30	admin	2026-12-21 18:42:01.027646+05:30	DR
\.


--
-- Data for Name: md_staff_code_counter; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_staff_code_counter (prefix, last_no) FROM stdin;
\.


--
-- Data for Name: md_subcategory; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_subcategory (id, code, category_id, name, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	SCT-0001	2	BOVINE PERICARDIAL CONDUIT VALVE	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
2	SCT-0002	2	ANNULOPLASTY RING	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
3	SCT-0003	2	SOVERING BAND TRICUSPID	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
4	SCT-0004	2	TISSUE AORTIC HEART VALVE	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
5	SCT-0005	2	TISSUE MITRAL HEART VALVE	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
6	SCT-0006	2	MECHANICAL MITRAL HEART VALVE	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
7	SCT-0007	2	MECHANICAL AORTIC HEART VALVE	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
8	SCT-0008	2	PERFUSION CONSUMABLES	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
9	SCT-0009	2	SURGICAL CONSUBALES	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
\.


--
-- Data for Name: md_tenant; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_tenant (id, code, name, tenant_type, address, phone, email, is_active, created_by, created_at, updated_by, updated_at, issues_ip_number) FROM stdin;
1	TNT-0001	KPC Hospital	HOSPITAL	\N	\N	\N	t	\N	2026-12-21 13:13:32.238557+05:30	admin	2026-12-21 14:27:06.353161+05:30	f
\.


--
-- Data for Name: md_unit; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_unit (id, code, name, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	UNT-0001	UNIT	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
2	UNT-0002	BOX	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
3	UNT-0003	ROLL	t	\N	2026-12-26 10:42:50.0791+05:30	\N	2026-12-26 10:42:50.0791+05:30
\.


--
-- Data for Name: md_vendor; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_vendor (id, code, name, vendor_type_id, reg_address_line1, reg_address_line2, reg_city, reg_state, reg_pincode, reg_country, billing_address_line1, billing_city, billing_state, billing_pincode, shipping_address_line1, shipping_city, shipping_state, shipping_pincode, gstin, pan, tan, status, onboarding_date, created_by, created_at, updated_by, updated_at) FROM stdin;
4	Ven01	KOLK	1	OKKL	okdd	kolkstat	wbs	712232	India	OKKL	kolkstat	wbs	712232	OKKL	kolkstat	wbs	712232	GSTIN0235	APJE02356	TAN236	Active	2026-09-23	System	2026-09-23 19:10:43.379671+05:30	\N	2026-09-23 19:10:43.379671+05:30
5	VEN-0001	TEST	1	3825 Mapleshade Lane	\N	Dallas	TX	75075	India	3825 Mapleshade Lane	Dallas	TX	75075	3825 Mapleshade Lane	Dallas	TX	75075	\N	AWFPT2971E	\N	Active	2026-12-28	admin	2026-12-28 10:30:01.613159+05:30	admin	2026-12-28 10:30:01.613159+05:30
\.


--
-- Data for Name: md_vendor_banking; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_vendor_banking (id, vendor_id, bank_name, account_no, ifsc_code, branch_name, payment_mode_pref, is_primary) FROM stdin;
1	4	SBI	895869563	SBIN05656	UTTARPARA	NEFT	t
\.


--
-- Data for Name: md_vendor_contact; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_vendor_contact (id, vendor_id, contact_person, designation, phone_no, email, website, is_primary) FROM stdin;
1	4	DEBRAJ	MANAGER	9898989898	abc@gmail.com	www.dde.com	t
\.


--
-- Data for Name: md_vendor_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_vendor_type (id, name, is_active) FROM stdin;
1	Manufacturer	t
2	Distributor	t
3	Service Provider	t
4	AMC Vendor	t
5	Raw Material Supplier	t
\.


--
-- Data for Name: md_ward; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.md_ward (id, tenant_id, department_id, code, name, is_active, created_by, created_at, updated_by, updated_at, ward_type) FROM stdin;
\.


--
-- Data for Name: td_admission; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_admission (id, tenant_id, patient_id, ip_number, admitted_at, admission_type, source, diagnosis, doctor_id, nurse_id, payer_type, package_id, package_amount, approved_limit, charge_basis, status, cancel_reason, cancelled_by, cancelled_at, created_by, created_at, updated_by, updated_at, discharged_at, discharge_type, discharge_note, discharged_by, items_returned, issues_closed, equipment_released, clearance_override_reason) FROM stdin;
\.


--
-- Data for Name: td_admission_audit; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_admission_audit (id, admission_id, field, old_value, new_value, reason, changed_by, changed_at) FROM stdin;
\.


--
-- Data for Name: td_batch; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_batch (id, product_id, batch_no, expiry_date, created_at) FROM stdin;
1	1	67486	2026-12-28	2026-12-28 10:09:45.642208+05:30
\.


--
-- Data for Name: td_bed_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_bed_history (id, admission_id, bed_id, from_at, to_at, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: td_damage; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_damage (id, tenant_id, damage_no, damage_date, reason, remarks, created_by, created_at) FROM stdin;
1	1	DMG-000001	2026-12-28	Expired	\N	admin	2026-12-28 10:10:48.996591+05:30
\.


--
-- Data for Name: td_damage_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_damage_item (id, damage_id, product_id, batch_id, quantity) FROM stdin;
1	1	1	1	1.000
\.


--
-- Data for Name: td_discharge_summary; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_discharge_summary (admission_id, diagnosis, procedure_done, course, medicines, advice, follow_up, is_final, finalised_by, finalised_at, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- Data for Name: td_discharge_summary_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_discharge_summary_history (id, admission_id, content, finalised_by, finalised_at, reason, reopened_by, reopened_at) FROM stdin;
\.


--
-- Data for Name: td_issue; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_issue (id, tenant_id, issue_no, issue_date, patient_id, remarks, created_by, created_at, admission_id, awaiting_admission) FROM stdin;
1	1	ISS-000001	2026-12-28	2	\N	admin	2026-12-28 10:14:59.475784+05:30	\N	f
\.


--
-- Data for Name: td_issue_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_issue_item (id, issue_id, product_id, batch_id, quantity, sale_rate, discount_percent, gst_rate, gst_inclusive, taxable_amount, gst_amount, net_amount) FROM stdin;
1	1	1	1	1.000	2.50	\N	\N	\N	\N	\N	\N
\.


--
-- Data for Name: td_number_counter; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_number_counter (series_id, fin_year, last_no) FROM stdin;
\.


--
-- Data for Name: td_patient; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_patient (id, tenant_id, lsm_patient_id, hospital_uhid, registration_date, abha_no, title, first_name, middle_name, last_name, gender, date_of_birth, age_estimated, marital_status, guardian_name, blood_group, occupation, photo, mobile, alt_mobile, email, address_line1, address_line2, city, district, state, pin_code, country, id_type, id_number, id_upload, known_allergies, allergy_details, current_medications, smoking_alcohol, referred_by_doctor, referring_hospital, patient_status, incomplete_registration, merged_into, created_by, created_at, modified_by, modified_at) FROM stdin;
2	1	LSP-000002	KPC	2026-12-28	12345678901234	Mr.	Somnath 	\N	Thakur	Male	1994-01-31	f	Single	Bhaskar Thakur	AB+	SDE	\N	9836751294	6290759694	somnath.thakur16@gmail.com	Naktala	\N	Kolkata	Kolkata	West Bengal	700047	India	PAN	AWFPT2971E	\N	No	[]	\N	Never	Soibal Moitra	Allergy Centre, Hindustan Park	Active	f	\N	admin	2026-12-28 10:14:32.539639+05:30	admin	2026-12-28 10:14:32.539639+05:30
\.


--
-- Data for Name: td_patient_audit; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_patient_audit (id, patient_id, field, old_value, new_value, changed_by, changed_at) FROM stdin;
\.


--
-- Data for Name: td_patient_emergency_contact; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_patient_emergency_contact (id, patient_id, name, relationship, mobile, address, is_primary) FROM stdin;
6	2	Bhaskar Thakur	Father	9836376150	3825 Mapleshade Lane	t
\.


--
-- Data for Name: td_patient_insurance; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_patient_insurance (id, patient_id, coverage_type, scheme_name, tpa, card_no, member_id, policy_holder, holder_relationship, sum_insured, valid_from, valid_till, card_upload, scheme_id) FROM stdin;
2	2	Govt Scheme	CGHS	55555	55555	55555	55555	Self	5.00	2026-12-28	2027-01-08	\N	3
\.


--
-- Data for Name: td_patient_medical_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_patient_medical_history (id, patient_id, condition, since_year, remarks) FROM stdin;
\.


--
-- Data for Name: td_return; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_return (id, tenant_id, return_no, return_date, issue_id, remarks, created_by, created_at) FROM stdin;
1	1	RET-000001	2026-12-28	1	\N	admin	2026-12-28 10:17:43.364897+05:30
\.


--
-- Data for Name: td_return_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_return_item (id, return_id, issue_item_id, quantity) FROM stdin;
1	1	1	1.000
\.


--
-- Data for Name: td_sale_rate; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_sale_rate (id, tenant_id, product_id, sale_rate, effective_from, created_by, created_at, batch_id, discount_percent, gst_inclusive) FROM stdin;
1	1	1	2.50	2026-12-28	admin	2026-12-28 10:24:13.056869+05:30	\N	10.000000	t
\.


--
-- Data for Name: td_stock; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_stock (id, tenant_id, product_id, batch_id, quantity, updated_at) FROM stdin;
1	1	1	1	9.000	2026-12-28 10:17:43.364897+05:30
\.


--
-- Data for Name: td_stock_in; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_stock_in (id, tenant_id, entry_no, entry_date, invoice_no, vendor_id, remarks, created_by, created_at, status, updated_by, updated_at, finalized_by, finalized_at) FROM stdin;
1	1	SIN-000001	2026-12-28	INV1234	4	\N	admin	2026-12-28 10:09:27.394015+05:30	FINAL	\N	\N	admin	2026-12-28 10:09:45.642208+05:30
\.


--
-- Data for Name: td_stock_in_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_stock_in_item (id, stock_in_id, product_id, batch_no, expiry_date, quantity, unit_id) FROM stdin;
1	1	1	67486	2026-12-28	10.000	\N
\.


--
-- Data for Name: td_stock_txn; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.td_stock_txn (id, tenant_id, txn_type, stock_in_id, product_id, batch_id, quantity, created_by, created_at, issue_id, damage_id, return_id) FROM stdin;
1	1	IN	1	1	1	10.000	admin	2026-12-28 10:09:45.642208+05:30	\N	\N	\N
2	1	DAMAGE	\N	1	1	1.000	admin	2026-12-28 10:10:48.996591+05:30	\N	1	\N
3	1	OUT	\N	1	1	1.000	admin	2026-12-28 10:14:59.475784+05:30	1	\N	\N
4	1	RETURN	\N	1	1	1.000	admin	2026-12-28 10:17:43.364897+05:30	\N	\N	1
\.


--
-- Data for Name: md_hrms_department; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.md_hrms_department (dept_id, department_name) FROM stdin;
1	Accounts & Finance
2	Sales & Marketing
3	Bio-Medical
4	HR
5	General Services
6	Delivery
\.


--
-- Data for Name: md_hrms_designation; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.md_hrms_designation (desig_id, designation_name) FROM stdin;
1	Account- Executive
2	Sr. Account- Executive
3	Jr. Account- Executive
4	Sr. Accounts- Manager
5	Billing Head
6	Store- Incharge
7	Sales Co-ordinator
8	General Office Work
10	Service Engineer
9	IT Operations Executive
11	Sales Manager
12	Area Sales Manager
\.


--
-- Data for Name: md_hrms_employee; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.md_hrms_employee (emp_id, emp_code, first_name, middle_name, last_name, gender, date_of_joining, date_of_birth, marital_status, blood_group, dept_id, desig_id, cat_id, job_applicant, confirmation_date, notice_period, offer_date, contract_end_date, date_of_retirement, personal_email, mobile_number, mobile_number2, address_line1, address_line2, landmark_location, city, pin, state_province, bank_name, bank_account_no, ifsc_code, ctc, status, created_at, updated_at, created_by, updated_by, branch_id, profile_pic) FROM stdin;
37	LSM063	Dipankar	Kumar	Biswas	M	2026-09-15	1982-08-16	S	O+	2	11	1		2026-09-15	90	2026-09-15	2026-09-15	2042-08-16	dipankar.biswas@lifesafemedical.org.in	7278007557	7278007557										0.00	A	2026-09-15 11:33:32.325	2026-11-24 13:12:50.655	\N	\N	1	\N
12	LSM022	Susanta		Mahapatra	M	2020-10-01	1991-02-05	M	O+	3	10	1	TESTS	2020-10-01	60	2020-10-01	2026-08-16	2051-02-05	susantamahapatra131@gmail.com	9749952080	9749952080	Sadarchak, Dasagram, Paschim Medinipur		Dasagram High School	Kolkata	721467	West Bengal	Canara Bank In India	110188013979	CNRB0019795	0.00	A	2026-08-16 20:32:41.457	2026-11-10 13:03:37.447	\N	\N	1	\N
16	LSM076	Subhasis		 Sau	M	2026-01-26	2003-07-04	S	A+	1	1	1	xyz	2026-08-26	30	2026-08-26	2026-08-26	2063-07-04	abc@gmail.com	9647033329	9647033329	n,,	dsdsd	sdsd	dsfsd	712200	wb				0.00	A	2026-08-26 17:26:29.603	2026-11-30 19:48:38.238	\N	\N	1	\N
20	LSM087	Raj		Paul	M	2026-09-08	1990-09-15	M	O+	1	1	2	N.A	2026-09-08	30	2026-09-09	2026-09-08	2050-09-15	raj.bittu.15@gmail.com	6290519627	6290519627	N.A	N.A	N.A	Howrah	711201	W.B				0.00	A	2026-09-08 13:14:28.712	2026-09-08 13:14:28.811658	\N	\N	1	\N
18	LSM078	Paramita		Sinha	F	2026-09-01	1980-09-10	M	O+	1	1	2	N.A.	2026-09-08	60	2026-09-08	2026-09-08	2040-09-10	paramitabose567@gmail.com	9898989898	9898989	sss	sss	ss	kolk	712232	wb				0.00	A	2026-09-08 12:53:50.138	2026-12-08 13:18:56.861	\N	\N	1	\N
50	LSM002	Debraj		Bhoumik	M	2018-06-15	1979-06-15	S	O+	2	11	2		2026-09-15	90	2026-09-15	2026-09-15	2039-06-15	debraj@lifesafemedical.org.in	9804646402	9804646402										0.00	A	2026-09-15 11:51:22.624	2026-11-24 13:16:05.198	\N	\N	1	\N
19	LSM014	Prasenjit	 Roy	 Choudhury	M	2024-06-27	1997-07-09	M	O+	1	1	2	N.A	2026-09-08	30	2026-09-08	2026-09-08	2057-07-09	prasenjitr1997@gmail.com	9123344204	9123344204	7/1	Barrister P.Mitra Road	Dakhneswar	kolkata	700035	W.B				0.00	A	2026-09-08 13:02:20.591	2026-11-24 13:18:32.424	\N	\N	1	\N
38	LSM073	Amoy		Bosak	M	2026-09-15	1986-02-22	M	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2046-02-22	amoybasak007@gmail.com	8240731760	8240731760										0.00	A	2026-09-15 11:34:59.77	2026-11-04 15:54:13.502	\N	\N	1	\N
52	LSM006	Sudip	Kumar	Dey	M	2026-09-15	1965-08-02	S	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2025-08-02		7044536111	7044536111										0.00	A	2026-09-15 11:53:52.144	2026-09-15 17:14:11.787	\N	\N	1	\N
14	LSM083	Imran		Islam	M	2026-01-16	1994-08-18	S	O+	3	10	2	N.A	2025-11-05	60	2026-08-16	2026-08-16	2054-08-18	service@lifesafemedical.org.in	8967765828	8967765828	N.A.	N.A.	N.A.	KOLKATA	700001	W.B.	CANARA BANK			0.00	I	2026-08-16 20:41:30.457	2026-12-05 12:39:28.786	\N	\N	1	\N
48	LSM096	Atanu		Ganguly	M	2026-09-15	1992-02-10	S	O+	5	8	2		2026-09-15	90	2026-09-15	2026-09-15	2052-02-10	xzsd@gmail.com												0.00	A	2026-09-15 11:47:44.198	2026-11-24 12:00:58.479	\N	\N	1	\N
21	LSM013	Anindita		Ghosh	F	2026-09-08	1988-02-02	M	O+	1	5	2	N.A	2026-09-15	30	2026-09-08	2026-09-08	2048-02-02	abc@gmail.com	9898989898	98989898	lkolk	kol	kol	kolkata	70000	W.B				0.00	A	2026-09-08 13:22:02.461	2026-11-24 13:06:19.483	\N	\N	1	\N
31	LSM021	KAUSHIK		MISTRY	M	2026-09-15	2003-08-04	S	O+	6	8	2		2026-09-15	90	2026-09-15	2026-09-15	2063-08-04	lifesafemedical2017@gmail.com												0.00	A	2026-09-15 11:16:28.833	2026-11-24 13:18:04.323	\N	\N	1	\N
13	LSM023	Amitabha		Roy	M	2026-08-16	1986-02-11	S	O+	3	10	2	N.A.	2025-09-03	30	2025-12-03	2026-08-17	2046-02-11	service@lifesafemedical.org.in	9735431843	9735431843	N.A.	N.A.	N.A.	Kolkata	700001	W.B.	CANARA BANK			0.00	A	2026-08-16 20:35:35.726	2026-11-24 12:03:17.37	\N	\N	1	\N
43	LSM085	Debajyoti		Choudhury	M	2026-09-15	2026-09-15	S	O+	2	8	2		2026-09-15	90	2026-09-15	2026-09-15	2086-09-15	lifesafemedical2017@gmail.com	9903321010	9903321010										0.00	I	2026-09-15 11:41:25.167	2026-11-24 13:49:00.982	\N	\N	1	\N
45	LSM092	Samir		Senapati	M	2026-09-15	1991-03-17	S	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2051-03-17	lifesafemedical2017@gmail.com	9679762115	9679762115										0.00	A	2026-09-15 11:43:54.363	2026-11-24 13:20:09.073	\N	\N	1	\N
30	LSM020	Pradip	Kumar	Mahapatra	M	2021-12-01	1984-12-06	M	O+	6	8	1	Pradip Kumar Mahapatra	2021-12-01	60	2021-11-30	2026-09-15	2044-12-06	pradipmahapatra84@gmail.com	6296086248		Ramchak, Dasagram, Paschim Medinipur		Dasagram High School	Kolkata	721467	West Bengal	State Bank Of India	40147586974	SBIN0014098	0.00	A	2026-09-15 11:15:04.042	2026-11-24 12:02:15.909	\N	\N	1	\N
47	LSM095	Hirak		Nag	M	2026-09-15	1981-02-19	S	O+	2	11	2		2026-09-15	90	2026-09-15	2026-09-15	2041-02-19	hirak.nag@lifesafemedical.org.in	9933394294	9933394294										0.00	A	2026-09-15 11:46:05.835	2026-11-24 13:12:36.444	\N	\N	1	\N
41	LSM082	Anjan		Dey	M	2026-09-15	1998-09-27	S	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2058-09-27	gjcanjandey@gmail.com	8597318012	8597318012										0.00	A	2026-09-15 11:38:48.13	2026-12-10 12:06:02.652	\N	\N	1	\N
32	LSM025	Tutun 		Dey	M	2023-03-15	1980-01-01	M	O+	5	8	1		2026-09-15	90	2026-09-15	2026-09-15	2040-01-01	abc@gmail.com												0.00	A	2026-09-15 11:18:09.446	2026-11-21 16:42:47.641	\N	\N	1	\N
39	LSM074	Tapan	Kumar	Mukherjee	M	2026-09-15	1967-01-25	S	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2027-01-25		9830067999	9830067999										0.00	A	2026-09-15 11:36:15.742	2026-09-15 17:28:21.059	\N	\N	1	\N
40	LSM079	Krutidipta		Mudli	M	2026-09-15	1998-06-15	S	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2058-06-15		9178092813	9178092813										0.00	A	2026-09-15 11:37:29.897	2026-09-15 17:28:48.794	\N	\N	1	\N
33	LSM091	PRASENJIT		SARDAR	M	2026-09-15	1991-12-25	M	O+	5	8	2		2026-09-15	90	2026-09-15	2026-09-15	2051-12-25	lifesafemedical2017@gmail.com												0.00	I	2026-09-15 11:23:02.664	2026-12-11 18:19:00.971	\N	\N	1	\N
34	LSM026	TRIBUBHAN		DUBEY	M	2026-09-15	1973-12-17	M	O+	5	8	2		2026-09-15	90	2026-09-15	2026-09-15	2033-12-17	lifesafemedical2017@gmail.com												0.00	A	2026-09-15 11:26:13.133	2026-11-24 13:21:30.628	\N	\N	1	\N
28	LSM017	Sushanta		Halder	M	2026-09-15	1985-01-01	S	O+	6	8	2		2026-09-15	90	2026-09-15	2026-09-15	2045-01-01	sushantahalder1953@gmail.com	6294664619											0.00	A	2026-09-15 11:11:55.759	2026-12-08 13:52:34.27	\N	\N	1	\N
22	LSM064	Soumen		Ghorai	M	2026-09-08	1994-04-18	S	O+	1	2	2	N.A	2026-09-08	60	2026-09-08	2026-09-08	2054-04-18	abc@gmail.com	8906570240	8906570240	Kolkaa	kolata	LSM	Kolkata	700099	W.B				0.00	A	2026-09-08 14:25:44.83	2026-11-24 13:20:41.239	\N	\N	1	\N
46	LSM093	Nirmalya		Ganguly	M	2026-09-15	1984-12-24	S	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2044-12-24		9836649574	9836649574										0.00	A	2026-09-15 11:44:59.448	2026-09-15 17:31:05.683	\N	\N	1	\N
27	LSM015	Sujata		Bera	F	2026-09-15	1996-12-25	S	O+	1	4	2		2026-09-15	30	2026-09-15	2026-09-15	2056-12-25	abc@gmail.com	9123351820											0.00	A	2026-09-15 11:10:30.859	2026-12-04 20:34:14.204	\N	\N	1	\N
44	LSM086	Naba	Kr	Ghosh	M	2026-09-15	1993-11-08	M	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2053-11-08	lifesafemedical2017@gmail.com	9547303003	9547303003										0.00	A	2026-09-15 11:42:46.314	2026-11-24 13:16:48.007	\N	\N	1	\N
15	LSM094	Buddhadeb		Midya	M	2026-08-16	1986-12-12	S	O+	3	6	2	N.A.	2026-08-01	90	2026-08-09	2026-08-04	2046-12-12	service@lifesafemedical.org.in	9875588132	9875588132	N.A.	N.A.	N.A.	KOLKATA	700001	W.B.	CANRA BANK			0.00	A	2026-08-16 20:45:03.645	2026-11-24 13:13:15.311	\N	\N	1	\N
35	LSM056	Sahasrangshu		 Maity	M	2026-09-15	2002-02-12	S	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2062-02-12	lifesafemedical2017@gmail.com	9547353100	9547353100										0.00	A	2026-09-15 11:30:56.935	2026-11-24 13:19:50.309	\N	\N	1	\N
53	LSM008	Mintu		Sardar	M	2026-09-15	1991-06-16	S	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2051-06-16		9830253562	9830253562										0.00	A	2026-09-15 11:55:01.036	2026-09-15 17:15:27.273	\N	\N	1	\N
77	LSM102	Machcha 		Prasad	M	2026-12-01	1991-06-27	M	B+	2	12	1	Machcha Prasad	2026-11-27	60	2026-11-27	2051-06-27	2051-06-27	abs@gmail.com	8017417919	9230524805	kolkata	kolkata	kolkata	kolkata	700009	west ebngal				0.00	I	2026-12-01 15:11:33.804	2026-12-18 18:40:34.412	\N	\N	1	\N
55	LSM010	Joyjit		Akhuli	M	2026-09-15	1986-01-26	M	O+	2	7	2		2026-09-15	90	2026-09-15	2026-09-15	2046-01-26		8167010144	8167010144										0.00	A	2026-09-15 11:57:23.397	2026-09-15 17:16:29.625	\N	\N	1	\N
60	admin	SUPPORT	USER		M	2026-09-22	2026-01-01	S	O+	1	1	2	N.A.	2026-09-22	30	2026-09-22	2026-09-22	2086-01-01	abc@gmail.com	9898989898	9898989898	Kolkatat	kolkaat	Uttarpara	kolk	712232	W.B.				0.00	A	2026-09-22 18:23:54.102	2026-09-22 18:23:54.169229	\N	\N	1	\N
51	LSM004	Achintya		Changri	M	2023-09-01	1985-03-17	M	O+	2	12	1		2023-08-23	60	2023-08-23	0001-01-01	2045-03-17	achintyachangri274@gmail.com	8617679286	9230524808	Vill-Hetamchak, PO- Ankari Srirampore,	PS- Pursurah, Dist- Hooghly, West Bengal-712401	Ankari Srirampore	Hooghly	712401	West Bengal	Canara Bank	110263534525	CNRB0019795	0.00	A	2026-09-15 11:52:31.01	2026-12-02 11:08:30.337	\N	\N	1	\N
62	LSM097	Pranab 		Sasmal	M	2026-11-01	2003-11-05	S	A+	4	9	1		2026-10-31	0	2026-10-29	2026-10-25	2063-11-05	prmbsasmal@gmail.com		9749482168	Sadarchak, Dasagram, Paschim Medinipur		Dasagram High School	Kolkata	721467	West Bengal				0.00	A	2026-11-02 10:59:20.872	2026-11-10 13:15:19.437	\N	\N	1	\N
76	LSM101	Raj 	Kumar	Bose	M	2026-09-01	1986-08-12	M	O+	2	7	1	Raj Kumar Bosh	2026-09-01	30	2026-09-01	2026-08-28	2046-08-12	boserajkr@gmail.com	6291209750		61/3 South Baksara Road			Howrah	700110	West Bengal	NA	NA	NA	0.00	A	2026-11-21 14:14:41.3	2026-11-21 16:42:07.126	\N	\N	1	\N
54	LSM009	Amit	Kumar	Roy	M	2025-04-01	1989-09-07	M	O+	2	12	1		2025-03-26	90	2025-03-25	2026-09-15	2049-09-07	amitkrroy1989d@gmail.com	6289197292	9230524810	11H/4, Seal Lane, Tangra, 	Kolkata- 700015		Kolkata	700015	W.B.	Canara Bank	110238196486	CNRB0019795	0.00	A	2026-09-15 11:56:03.603	2026-11-24 15:51:20.308	\N	\N	1	\N
61	LSM1	DEMO	DEMO	DEMO	M	2026-10-18	2026-10-18	S	O+	1	1	1		2026-10-01	30	2026-10-18	2026-10-18	2086-10-18	abc@gmail.com												0.00	A	2026-10-18 12:03:23.866	2026-11-21 17:30:18.357	\N	\N	1	\N
56	SSMD02	NILANJAN		PRADHAN	M	2026-09-15	1976-09-30	S	O+	2	11	2		2026-09-15	30	2026-09-15	2026-09-15	2036-09-30	lifesafemedical2017@gmail.com												0.00	A	2026-09-15 17:40:24.405	2026-11-24 13:17:07.012	\N	\N	1	\N
58	MDE01	SAHADEB		JANA	M	2026-09-15	2003-02-28	S	O+	6	8	2		2026-09-15	30	2026-09-15	2026-09-15	2063-02-28	lifesafemedical2017@gmail.com												0.00	A	2026-09-15 17:43:19.301	2026-11-24 13:19:29.213	\N	\N	1	\N
42	LSM084	Abhinab		Parida	M	2026-04-15	1984-09-09	M	B+	1	4	1	Abhinab Parida	2026-04-15	60	2026-04-14	2027-08-11	2044-09-09	abhinab.parida@gmail.com	9230524822	8375853542	Manihar Co-operative Housing Society, 1050/2 Survey Park, Kolkata- 700075	Manihar Co-operative Housing Society, 1050/2 Survey Park, Kolkata- 700075	Kolkata Green	Kolkata	700075	West Bengal	State Bank of India	32793693185	SBIN0003219	0.00	A	2026-09-15 11:40:22.85	2026-12-01 16:07:29.393	\N	\N	1	\N
59	LSM01	DEMO		USER	M	2026-09-17	2026-01-01	S	O+	1	1	2		2026-09-17	30	2026-09-17	2026-09-17	2086-01-01													0.00	A	2026-09-17 11:04:20.422	2026-11-24 13:47:14.108	\N	\N	1	\N
36	LSM058	Ajoy		 Modak	M	2025-07-04	1979-11-21	M	O+	6	8	1		2025-07-02	90	2026-09-15	2026-09-15	2039-11-21	lifesafemedical2017@gmail.com	9903878074	9903878074	7 Lane, Saradamoni Park	Banshdroni, South 24 Pgs, West Bengal-700070		South 24 Parganas	700070	West Bengal	State Bank of India	10222234863	SBIN0005371	0.00	A	2026-09-15 11:32:09.074	2026-11-24 13:51:48.862	\N	\N	1	\N
78	LSM103	Rituraj 		Adhikary	M	2026-12-07	2004-10-14	S	B+	2	8	1	Rituraj Adhikary	2026-12-07	60	2026-12-05	\N	2064-10-14	riturajadhikari3253@gmail.com	7439381236		17/4/8/1, South baksara, Howrah		Santragachi Station	Howrah	711110	West Bengal				0.00	A	2026-12-07 17:21:57.29	2026-12-07 17:21:57.352016	\N	\N	1	\N
29	LSM019	Ajit		Mahapatra	M	2017-01-01	1973-01-01	M	O+	5	8	1	Ajit Mahapatra	2017-04-01	60	2017-04-01	2026-09-15	2033-01-01	mahapatraajit37@gmail.com	9748816680		Dasagram, Sabang, Paschim Medinipur		Dasagram High School	Kolkata	721467	West Bengal	Canara Bank	110188012935	CNRB0019795	0.00	A	2026-09-15 11:13:14.164	2026-11-30 13:17:59.218	\N	\N	1	\N
57	SSMD03	Soumyajit 		Das	M	2026-09-15	2003-06-18	S	O+	2	7	2		2026-09-15	30	2026-09-15	2026-09-15	2063-06-18	abc@gmail.com												0.00	A	2026-09-15 17:41:52.857	2026-12-09 14:04:41.019	\N	\N	1	\N
17	SSMD01	SNIGDHANJAN		KAR	M	2026-02-24	1995-10-08	M	O+	5	6	2	SNIGDHANJAN KAR	2023-02-06	60	2023-02-06	2026-09-01	2055-10-08	snigdhanjankar@gmail.com	9933160400	7003816855	VILL & PO - RUDRANAGAR, 	PS - SAGAR	CHOWRANGEE BAZAR BUS STOP	GANGASAGAR	743373	WEST BENGAL 	CANARA BANK 	110187947221	CNRB0019795	0.00	A	2026-09-05 17:04:40.892	2026-12-11 18:20:10.848	\N	\N	1	\N
\.


--
-- Data for Name: md_menus; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.md_menus (id, menu, submenu, menu_label, submenu_label, route_path, icon, sort_order, is_active, created_at, updated_at) FROM stdin;
91	DASHBOARD		Dashboard		/dashboard	LayoutDashboard	1	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
92	HRMS	DASHBOARD	HRMS	Dashboard	/hrms/dashboard	Clock3	2	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
93	HRMS	MASTER_DEPARTMENT	HRMS	Master / Department	/hrms/department	Building2	3	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
94	HRMS	MASTER_DESIGNATION	HRMS	Master / Designation	/hrms/designation	BadgeCheck	4	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
95	HRMS	MASTER_CATEGORY	HRMS	Master / Category	/hrms/category	Tags	5	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
96	HRMS	MASTER_DOCUMENT	HRMS	Master / Document	/hrms/document	FileText	6	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
97	HRMS	MASTER_BRANCH	HRMS	Master / Branch	/hrms/branch	Building2	7	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
98	HRMS	MASTER_SHIFT	HRMS	Master / Shift	/hrms/shift	Clock3	8	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
99	HRMS	MASTER_EMPLOYEE	HRMS	Master / Employee	/hrms/employee	UserRound	9	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
100	HRMS	ATTENDANCE_DASHBOARD	HRMS	Attendance / Dashboard	/hrms/attendance/attendance-dashboard	Clock3	10	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
101	HRMS	ATTENDANCE_REGULARIZE	HRMS	Attendance / Regularize	/hrms/attendance/regularizationlist	Clock3	11	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
102	HRMS	LEAVE_CONFIG	HRMS	Leave / Leave Config	/hrms/leave/config	Building2	12	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
103	HRMS	LEAVE_ALLOCATION	HRMS	Leave / Allocation	/hrms/leave/allocation	Building2	13	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
104	HRMS	LEAVE_APPLICATION	HRMS	Leave / Application	/hrms/leave/applications	Building2	14	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
105	HRMS	LEAVE_ABSENT_EMPLOYEE	HRMS	Leave / Absent Employee	/hrms/leave/absentmarking	Building2	15	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
106	HRMS	LEAVE_CALENDAR	HRMS	Leave / LeaveCalender	/hrms/leave/calendarview	Building2	16	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
107	HRMS	LEAVE_BALANCE	HRMS	Leave / LeaveBalance	/hrms/reports/balancesview	Building2	17	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
108	HRMS	LEAVE_COMP_OFF_REQUEST	HRMS	Leave / Comp Off Request	/hrms/leave/compoffrequest	Building2	18	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
109	HRMS	HOLIDAY	HRMS	Holiday	/hrms/holidaylist	Clock3	19	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
110	HRMS	PAYROLL_PAYHEAD_LIST	HRMS	Payroll / Payhead List	/hrms/payroll/payheadlist	Building2	20	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
111	HRMS	PAYROLL_EARNING_DEDUCTION	HRMS	Payroll / Earning Deduction	/hrms/payroll/emppayheadlist	Building2	21	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
112	HRMS	PAYROLL_SALARY_GENERATE	HRMS	Payroll / Salary Generate	/hrms/payroll/salgen	Building2	22	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
113	HRMS	PAYROLL_PAYSLIP	HRMS	Payroll / Payslip	/hrms/payroll/payslip	Building2	23	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
114	HRMS	REPORTS_ATTENDANCE_DEPARTMENT	HRMS	Reports(Attendance) / Department Attendance	/hrms/reports/departmentattendance	Building2	24	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
115	HRMS	REPORTS_ATTENDANCE_LATE_EARLY	HRMS	Reports(Attendance) / Late Early Report	/hrms/reports/lateearlyreport	Clock	25	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
116	HRMS	REPORTS_ATTENDANCE_REGISTER	HRMS	Reports(Attendance) / Attendance Register	/hrms/reports/attenregister	CalendarCheck	26	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
117	HRMS	REPORTS_ATTENDANCE_CHART	HRMS	Reports(Attendance) / Attendance Chart	/hrms/reports/attendancechart	BarChart3	27	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
118	HRMS	REPORTS_LEAVE_ABSENT	HRMS	Reports(Leave) / Absent	/hrms/reports/absentlist	CalendarOff	28	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
119	HRMS	REPORTS_LEAVE_BALANCE	HRMS	Reports(Leave) / Leave Balance Report	/hrms/reports/balancesview	Scale	29	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
120	HRMS	REPORTS_LEAVE_REGISTER	HRMS	Reports(Leave) / Leave Register	/hrms/reports/registerview	ClipboardList	30	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
121	HRMS	REPORTS_SALARY_MONTHLY	HRMS	Reports(Salary) / Monthly Salary	/hrms/reports/monthlyslary	Wallet	31	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
122	AMS	MASTER_CATEGORY	AMS	Master / Category	/ams/category	FolderTree	32	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
123	AMS	MASTER_SUBCATEGORY	AMS	Master / Subcategory	/ams/subcategory	Layers	33	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
124	AMS	MASTER_DISPOSAL_REASON	AMS	Master / Disposal Reason	/ams/disposal	FileText	34	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
125	AMS	MASTER_ASSET_STATUS	AMS	Master / Asset Status	/ams/assetstatus	BadgeCheck	35	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
126	AMS	MASTER_INSURANCE	AMS	Master / Insurance	/ams/insurance	ClipboardList	36	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
127	AMS	TRANSACTIONS_ASSET	AMS	Transactions / Asset	/ams/asset	Boxes	37	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
128	AMS	TRANSACTIONS_ASSET_ASSIGNMENT	AMS	Transactions / Asset Assignment	/ams/assetassignment	UserRound	38	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
129	AMS	TRANSACTIONS_ASSET_ALLOCATION	AMS	Transactions / Asset Allocation	/ams/assetallocation	UserRound	39	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
130	AMS	TRANSACTIONS_ASSET_MAINTENANCE	AMS	Transactions / Asset Maintenance	/ams/assetmaintenance	UserRound	40	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
131	AMS	TRANSACTIONS_ASSET_DEPRECIATION	AMS	Transactions / Asset Depreciation	/ams/assetdepreciation	Scale	41	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
132	AMS	TRANSACTIONS_ASSET_LIFECYCLE	AMS	Transactions / Asset Lifecycle	/ams/assetlifecycle	Clock3	42	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
133	AMS	TRANSACTIONS_ASSET_MEDIA	AMS	Transactions / Asset Media	/ams/assetmedia	FileText	43	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
134	AMS	REPORTS_ASSET_SNAP_DASHBOARD	AMS	Reports / Asset Snap Dashboard	/ams/assetsnapshotdashboard	ClipboardList	44	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
135	AMS	REPORTS_ASSET_REGISTER	AMS	Reports / Asset Register Reports	/ams/assetregisterreport	ClipboardList	45	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
136	AMS	REPORTS_DEPRECIATION_SCHEDULE	AMS	Reports / Depreciation Schedule Report	/ams/depreciationsch	CalendarCheck	46	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
137	AMS	REPORTS_ASSET_MAINTENANCE	AMS	Reports / Asset Maintenance Report	/ams/assetmaintenancereport	CalendarCheck	47	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
138	AMS	REPORTS_ASSET_BOOK_VALUE	AMS	Reports / Asset Book Value	/ams/assetbookvaluereport	BarChart3	48	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
139	AMS	REPORTS_ASSET_VALUE	AMS	Reports / Asset Value Report	/ams/assetrevaluationreport	FileText	49	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
140	AMS	REPORTS_LIFECYCLE_AGING	AMS	Reports / Lifecycle & Aging Report	/ams/assetlifecyclereport	ClipboardList	50	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
141	AMS	REPORTS_UTILIZATION_ANALYTICS	AMS	Reports / Utilization Analytics	/ams/assetstatuscategoryreport	ClipboardList	51	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
142	AMS	REPORTS_MAINTENANCE_RISK	AMS	Reports / Maintenance & Risk Analytics	/ams/maintenanceriskalerts	ClipboardList	52	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
143	CRM	DASHBOARD	CRM	Dashboard	/crm/dashboard	Users	53	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
144	CRM	CUSTOMER	CRM	Customer	/crm/customer	Users	54	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
145	CRM	SUPPORT_LOG	CRM	Support Log	/crm/call-log	FileText	55	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
146	CRM	ACTIVITY_VISIT_LOG	CRM	Activity / Visit Log	/crm/activity/visit-log	FileText	56	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
147	CRM	ACTIVITY_CALL_LOG	CRM	Activity / Call Log	/crm/activity/call-logs	FileText	57	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
148	CRM	ACTIVITY_MEETING_LOG	CRM	Activity / Meeting Log	/crm/activity/meeting-log	FileText	58	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
149	CRM	LEAD_CAPTURE	CRM	Lead / Lead Capture	/crm/activity/lead-capture	FileText	59	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
150	CRM	LEAD_TRACKING	CRM	Lead / Lead Tracking	/crm/lead/lead-tracking	FileText	60	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
151	CRM	LEAD_OPPORTUNITY_MANAGEMENT	CRM	Lead / Opportunity Management	/crm/lead/OpportunityPipeline	FileText	61	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
152	CRM	REPORTS_SUPPORT	CRM	Reports / Support	/crm/reports/support	FileText	62	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
153	CRM	REPORTS_SOURCE_FUNNEL	CRM	Reports / Source Funnel	/crm/reports/sourcefunnel	FileText	63	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
154	CRM	REPORTS_PIPELINE_STATUS	CRM	Reports / Pipeline Status	/crm/reports/pipeline-status	FileText	64	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
155	CRM	REPORTS_OWNER_SCORECARD	CRM	Reports / Owner Scorecard	/crm/reports/owner-scorecard	FileText	65	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
156	USERS	USER_LIST	Users	User List	/users/list	UserRound	66	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
157	USERS	APPROVALS	Users	Approvals	/users/approvals	BadgeCheck	67	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
158	RBAC	ROLE_LIST	Rbac	Role List	/users/role	UserRound	68	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
159	RBAC	APPROVALS	Rbac	Approvals	/users/approvals	BadgeCheck	69	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
160	INVENTORY	MASTER_TAX	Inventory	Master / Tax	/inventory/tax	FolderTree	70	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
161	INVENTORY	MASTER_CATEGORY	Inventory	Master / Category	/inventory/category	FolderTree	71	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
162	INVENTORY	MASTER_SUBCATEGORY	Inventory	Master / Subcategory	/inventory/subcategory	Layers	72	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
163	INVENTORY	MASTER_MANUFACTURER	Inventory	Master / Manufacturer	/inventory/manufacturer	Factory	73	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
164	INVENTORY	MASTER_UNIT	Inventory	Master / Unit	/inventory/unit	Ruler	74	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
165	INVENTORY	MASTER_PRODUCTS	Inventory	Master / Products	/inventory/products	Package	75	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
166	INVENTORY	MASTER_VENDORS	Inventory	Master / Vendors	/inventory/vendors	Package	76	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
167	INVENTORY	MASTER_STOCK_POINTS	Inventory	Master / Stock Points	/inventory/stockpoint	FolderTree	77	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
168	INVENTORY	PURCHASE_REQUISITION	Inventory	Purchase / Purchase Requisition	/inventory/purchase-requisition	Package	78	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
169	INVENTORY	PURCHASE_REQUISITION_APPROVAL	Inventory	Purchase / Requisition Approval	/inventory/purchase-requisition-approval	Package	79	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
170	INVENTORY	PURCHASE_RFQ	Inventory	Purchase / Request for Quotation	/inventory/request-for-quotation	Package	80	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
171	INVENTORY	PURCHASE_ORDERS	Inventory	Purchase / Purchase Orders	/inventory/purchase-order	Package	81	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
172	INVENTORY	PURCHASE_RETURN	Inventory	Purchase / Purchase Return	/inventory/purchase-return	Package	82	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
173	INVENTORY	STOCK_GRN	Inventory	Stock / Goods Receipt Notes	/inventory/grn	Package	83	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
174	INVENTORY	STOCK_GRN_APPROVAL	Inventory	Stock / G.R.N. Approval	/inventory/grn/approve	Package	84	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
175	INVENTORY	STOCK_MATERIAL_ISSUE_DELIVERY	Inventory	Stock / Material issue / Delivery	/inventory/stock-delivery	Package	85	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
176	INVENTORY	STOCK_TRANSFER	Inventory	Stock / Stock Transfer	/inventory/stock-transfer	Package	86	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
177	INVENTORY	STOCK_ADJUSTMENT	Inventory	Stock / Stock Adjustment	/inventory/stock-adjustment	Package	87	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
178	INVENTORY	REPORTS_ALL_STOCK	Inventory	Reports / All Stock	/inventory/reports/all-stock	Package	88	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
179	INVENTORY	REPORTS_STOCK_LEDGER	Inventory	Reports / Stock Ledger	/inventory/reports/stock-ledger	Package	89	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
180	INVENTORY	REPORTS_PO_WISE_GRN	Inventory	Reports / PO Wise GRN	/inventory/reports/po-wise-grn	Package	90	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
181	INVENTORY	REPORTS_STOCK_DELIVERY	Inventory	Reports / Stock Delivery	/inventory/reports/stock-delivery	Package	91	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
182	INVENTORY	REPORTS_STOCK_TRANSFER	Inventory	Reports / Stock Transfer	/inventory/reports/stock-transfer	Package	92	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
183	INVENTORY	REPORTS_INVENTORY_TRACKING	Inventory	Reports / Inventory Tracking	/inventory/reports/inventory-tracking	Package	93	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
184	INVENTORY	REPORTS_REALTIME_QUERY	Inventory	Reports / Realtime Query	/inventory/reports/realtime-query	Package	94	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
185	INVENTORY	CONTRACTS_INSTALLED_PRODUCTS	Inventory	Contracts / Installed Products	/inventory/installed-products	Package	95	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
186	INVENTORY	CONTRACTS_AMC_CONTRACTS	Inventory	Contracts / AMC Contracts	/inventory/amc-contracts	Package	96	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
187	INVENTORY	CONTRACTS_DEVICE_SEARCH	Inventory	Contracts / Device Search	/inventory/device-search	Package	97	t	2026-12-18 19:05:04.995873+05:30	2026-12-18 19:05:04.995873+05:30
\.


--
-- Data for Name: md_role_permissions; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.md_role_permissions (id, role_id, menu, submenu, can_view, can_add, can_edit, can_delete, can_approve, can_export, created_at, updated_at) FROM stdin;
1	1	DASHBOARD		t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
2	1	HRMS	DASHBOARD	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
3	1	HRMS	MASTER_DEPARTMENT	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
4	1	HRMS	MASTER_DESIGNATION	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
5	1	HRMS	MASTER_CATEGORY	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
6	1	HRMS	MASTER_DOCUMENT	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
7	1	HRMS	MASTER_BRANCH	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
8	1	HRMS	MASTER_SHIFT	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
9	1	HRMS	MASTER_EMPLOYEE	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
10	1	HRMS	ATTENDANCE_DASHBOARD	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
11	1	HRMS	ATTENDANCE_REGULARIZE	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
12	1	HRMS	LEAVE_CONFIG	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
13	1	HRMS	LEAVE_ALLOCATION	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
14	1	HRMS	LEAVE_APPLICATION	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
15	1	HRMS	LEAVE_ABSENT_EMPLOYEE	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
16	1	HRMS	LEAVE_CALENDAR	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
17	1	HRMS	LEAVE_BALANCE	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
18	1	HRMS	LEAVE_COMP_OFF_REQUEST	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
19	1	HRMS	HOLIDAY	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
20	1	HRMS	PAYROLL_PAYHEAD_LIST	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
21	1	HRMS	PAYROLL_EARNING_DEDUCTION	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
22	1	HRMS	PAYROLL_SALARY_GENERATE	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
23	1	HRMS	PAYROLL_PAYSLIP	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
24	1	HRMS	REPORTS_ATTENDANCE_DEPARTMENT	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
25	1	HRMS	REPORTS_ATTENDANCE_LATE_EARLY	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
26	1	HRMS	REPORTS_ATTENDANCE_REGISTER	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
27	1	HRMS	REPORTS_ATTENDANCE_CHART	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
28	1	HRMS	REPORTS_LEAVE_ABSENT	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
29	1	HRMS	REPORTS_LEAVE_BALANCE	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
30	1	HRMS	REPORTS_LEAVE_REGISTER	t	t	t	t	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
31	1	HRMS	REPORTS_SALARY_MONTHLY	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
32	1	AMS	MASTER_CATEGORY	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
33	1	AMS	MASTER_SUBCATEGORY	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
34	1	AMS	MASTER_DISPOSAL_REASON	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
35	1	AMS	MASTER_ASSET_STATUS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
36	1	AMS	MASTER_INSURANCE	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
37	1	AMS	TRANSACTIONS_ASSET	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
38	1	AMS	TRANSACTIONS_ASSET_ASSIGNMENT	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
39	1	AMS	TRANSACTIONS_ASSET_ALLOCATION	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
40	1	AMS	TRANSACTIONS_ASSET_MAINTENANCE	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
41	1	AMS	TRANSACTIONS_ASSET_DEPRECIATION	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
42	1	AMS	TRANSACTIONS_ASSET_LIFECYCLE	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
43	1	AMS	TRANSACTIONS_ASSET_MEDIA	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
44	1	AMS	REPORTS_ASSET_SNAP_DASHBOARD	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
45	1	AMS	REPORTS_ASSET_REGISTER	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
46	1	AMS	REPORTS_DEPRECIATION_SCHEDULE	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
47	1	AMS	REPORTS_ASSET_MAINTENANCE	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
48	1	AMS	REPORTS_ASSET_BOOK_VALUE	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
49	1	AMS	REPORTS_ASSET_VALUE	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
50	1	AMS	REPORTS_LIFECYCLE_AGING	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
51	1	AMS	REPORTS_UTILIZATION_ANALYTICS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
52	1	AMS	REPORTS_MAINTENANCE_RISK	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
53	1	CRM	DASHBOARD	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
54	1	CRM	CUSTOMER	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
55	1	CRM	SUPPORT_LOG	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
56	1	CRM	ACTIVITY_VISIT_LOG	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
57	1	CRM	ACTIVITY_CALL_LOG	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
58	1	CRM	ACTIVITY_MEETING_LOG	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
59	1	CRM	LEAD_CAPTURE	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
60	1	CRM	LEAD_TRACKING	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
61	1	CRM	LEAD_OPPORTUNITY_MANAGEMENT	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
62	1	CRM	REPORTS_SUPPORT	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
63	1	CRM	REPORTS_SOURCE_FUNNEL	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
64	1	CRM	REPORTS_PIPELINE_STATUS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
65	1	CRM	REPORTS_OWNER_SCORECARD	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
66	1	USERS	USER_LIST	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
67	1	USERS	APPROVALS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
68	1	RBAC	ROLE_LIST	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
69	1	RBAC	APPROVALS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
70	1	INVENTORY	MASTER_TAX	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
71	1	INVENTORY	MASTER_CATEGORY	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
72	1	INVENTORY	MASTER_SUBCATEGORY	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
73	1	INVENTORY	MASTER_MANUFACTURER	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
74	1	INVENTORY	MASTER_UNIT	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
75	1	INVENTORY	MASTER_PRODUCTS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
76	1	INVENTORY	MASTER_VENDORS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
77	1	INVENTORY	MASTER_STOCK_POINTS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
78	1	INVENTORY	PURCHASE_REQUISITION	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
79	1	INVENTORY	PURCHASE_REQUISITION_APPROVAL	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
80	1	INVENTORY	PURCHASE_RFQ	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
81	1	INVENTORY	PURCHASE_ORDERS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
82	1	INVENTORY	PURCHASE_RETURN	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
83	1	INVENTORY	STOCK_GRN	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
84	1	INVENTORY	STOCK_GRN_APPROVAL	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
85	1	INVENTORY	STOCK_MATERIAL_ISSUE_DELIVERY	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
86	1	INVENTORY	STOCK_TRANSFER	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
87	1	INVENTORY	STOCK_ADJUSTMENT	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
88	1	INVENTORY	REPORTS_ALL_STOCK	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
89	1	INVENTORY	REPORTS_STOCK_LEDGER	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
90	1	INVENTORY	REPORTS_PO_WISE_GRN	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
91	1	INVENTORY	REPORTS_STOCK_DELIVERY	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
92	1	INVENTORY	REPORTS_STOCK_TRANSFER	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
93	1	INVENTORY	REPORTS_INVENTORY_TRACKING	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
94	1	INVENTORY	REPORTS_REALTIME_QUERY	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
95	1	INVENTORY	CONTRACTS_INSTALLED_PRODUCTS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
96	1	INVENTORY	CONTRACTS_AMC_CONTRACTS	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
97	1	INVENTORY	CONTRACTS_DEVICE_SEARCH	f	f	f	f	f	f	2026-12-18 19:07:24.363672+05:30	2026-12-18 19:07:24.363672+05:30
\.


--
-- Data for Name: md_roles; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.md_roles (id, tenant_id, code, name, description, is_active, created_at, updated_at) FROM stdin;
1	DEFAULT	HR	HR MANAGER	Manage Human Resource	t	2026-12-10 16:45:26.258295+05:30	2026-12-10 16:45:26.258295+05:30
\.


--
-- Data for Name: td_user; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.td_user (id, user_id, password, usertype, user_status, device_id, usermode, date_of_birth, is_approved, approved_by, approved_at, rejection_reason, created_at, updated_at, work_mode, shift_id, permission_version, tenant_id, department_scope) FROM stdin;
74	LSM017	$2b$10$UJ6n1KAJoXWHhFXDDbVnneh2Sz5J4erbisUGlZnz7lUI/hu.fTllC	U	A	0c34d891-58e5-42de-a4bf-4ead9344993c	M	\N	t	\N	\N	\N	2026-11-19 18:16:19.636076+05:30	2026-12-10 18:30:05.172856+05:30	O	2	3	DEFAULT	[]
83	LSM006	$2b$10$9UlCRv2lu6N5/7uZPEX87.6JdBrm81.GdVMD8Fo.1QQ4ordiZ3t9i	U	A	e5279f7b-90f0-46dd-8d6b-203214a77d2d	M	\N	t	\N	\N	\N	2026-11-21 13:36:11.163338+05:30	2026-11-21 13:38:37.643836+05:30	F	1	1	DEFAULT	[]
78	LSM014	$2b$10$eURFcAvc5ekhJ09nmeFCOu1bd1pp03mOILRzO0HWZEP5krF8CiZqa	U	A	dbe9c9ca-d8d3-46b5-9f0a-0a32ac913aee	M	\N	t	\N	\N	\N	2026-11-20 17:59:03.798583+05:30	2026-11-20 18:05:49.199212+05:30	O	1	1	DEFAULT	[]
77	LSM013	$2b$10$PKP2t2QWiBMLUdGtmSt9bukuL1zSDw0RYOKKDXGCrtOJPbElJ6/bS	U	A	ee09df10-72a3-45e1-a195-ce1cdedd5145	M	\N	t	\N	\N	\N	2026-11-20 12:52:25.048398+05:30	2026-11-20 18:06:18.176775+05:30	O	1	1	DEFAULT	[]
80	LSM021	$2b$10$WpmXAxTXs0/MPx47DEObP.61Gp8X7/pO1Is8abVsTTi4koOKXVF46	U	A	f71ce957-32e3-4eba-a2e7-26ff09b6b81e	M	\N	t	\N	\N	\N	2026-11-20 18:06:46.751918+05:30	2026-12-14 17:38:24.877261+05:30	O	2	3	DEFAULT	[]
82	LSM025	$2b$10$fj0tW/gsBG/SsXTn.CP4tuej8SnVIaKPL73fjPVzVW527jnH6XuTG	U	A	76b11981-281b-4bf1-a517-658d427c407e	M	\N	t	\N	\N	\N	2026-11-20 19:08:46.199094+05:30	2026-11-21 13:15:31.815638+05:30	O	2	1	DEFAULT	[]
44	LSM094	$2b$10$8LRT4NB/2w6p/glOVGQMPeVfG0kUnVarN03MGgYM43Hq5jMIch7Ly	U	A	67df4ca5-42db-4e0f-b9c4-17b04bebecdc	M	\N	t	\N	\N	\N	2026-09-17 14:28:08.48635+05:30	2026-09-19 12:00:38.12809+05:30	F	2	1	DEFAULT	[]
66	LSM084	$2b$10$Nrpfy0MLQmrNDzh9OSkMNeu5Im3uSOgrbeuNEU3a97xViDt5M6QVy	U	A	6c3bc540-0918-45b1-a4e5-714add15175d	M	\N	t	\N	\N	\N	2026-11-16 19:13:23.175508+05:30	2026-11-26 10:36:52.187661+05:30	O	1	1	DEFAULT	[]
84	LSM101	$2b$10$CUNh6O7A4beR32cjxcu.AuWeI9hR9rQCIKqVLCAAC.0vMFMGdtkZG	U	A	16e9a6b1-333b-478b-9c94-41c2cb1d3427	M	\N	t	\N	\N	\N	2026-11-21 14:18:59.408529+05:30	2026-11-21 14:19:42.289618+05:30	F	1	1	DEFAULT	[]
85	LSM082	$2b$10$eQe0dKJk2kGV9aq7/83erurM5dvbmWwzNelVhlro3ld6RJqKKG.gG	U	A	77198152-21db-46ba-9214-203ede98a122	M	\N	t	\N	\N	\N	2026-11-23 18:33:40.801201+05:30	2026-11-23 18:35:28.988432+05:30	F	1	1	DEFAULT	[]
86	LSM096	$2b$10$D5uDJdGTIOgTSMeVVw02eupJ.7144KKYsWcQWMtD0G5aA0S9nwpFW	U	A	6c3c512f-77ca-4287-af45-798851f53e49	M	\N	t	\N	\N	\N	2026-11-23 18:46:54.430266+05:30	2026-11-23 18:48:43.988056+05:30	O	1	1	DEFAULT	[]
8	admin	$2b$10$YJ8GE2Qcb5Z4w66fPrfYCeHDkH.xG22I0E3Z0BdkNR6T3qnCvADti	S	A	NULL	W	\N	t	\N	\N	\N	2026-08-31 10:58:06.575843+05:30	2026-08-31 10:58:06.575843+05:30	O	1	1	DEFAULT	[]
87	LSM079	$2b$10$BgMLz2N9Zn4X6ywynVJDWu1VNjIaSwu7Ckj8VGOLFPMre9n/okvoS	U	A	4e0c7ae9-05f6-43d3-82ca-32e0e529b428	M	\N	t	\N	\N	\N	2026-11-24 13:01:38.34087+05:30	2026-11-24 13:03:22.160606+05:30	F	1	1	DEFAULT	[]
88	LSM087	$2b$10$w0QORJI/lHiQbt5suCRpv.cSqwy3HZ8leerqYl/PiSgQGFRuQJKVe	U	A	dd128313-a22f-43a2-990a-35b18d6efa5c	M	\N	t	\N	\N	\N	2026-11-24 18:34:54.19675+05:30	2026-11-24 18:35:20.434014+05:30	O	1	1	DEFAULT	[]
61	LSM097	$2b$10$v/Qo0XV912w4PHGj580eFu6r9F0vqV1aoRdzcgUYDDncpJtb.BsiO	U	A	57558a05-18a4-420e-8618-9c9a12119693	M	\N	t	\N	\N	\N	2026-11-02 11:00:05.802166+05:30	2026-12-18 19:08:00.491425+05:30	O	1	4	DEFAULT	[]
89	LSM009	$2b$10$z3zjKXJW06RoeX5OWWnHq.n3GW1Z/86Qo358vCrYRBKyxGH3QUyhC	U	A	f94a42cd-ddbb-4d63-af58-f7a8ca44b4a1	M	\N	t	\N	\N	\N	2026-11-25 13:30:55.767924+05:30	2026-11-25 13:41:02.511655+05:30	F	1	1	DEFAULT	[]
90	LSM073	$2b$10$D3eLTNeXecq2JCn0Eo09ceJgqWHbweAUvxUJZq9gqsZAXJ31TWXQK	U	A	84c274de-7a9d-4c02-947f-22f5cc9c372a	M	\N	t	\N	\N	\N	2026-11-28 12:14:16.530255+05:30	2026-11-28 12:14:49.577081+05:30	F	1	1	DEFAULT	[]
94	LSM102	$2b$10$EHiR4hYdDewGQJag9cCWXuZLHDLbDp3/flpVeDtYwDspnTKjJs8QG	U	A	07a56369-a438-4b5f-90bc-2eb2a8861f74	M	\N	t	\N	\N	\N	2026-12-03 12:21:02.909066+05:30	2026-12-03 12:22:01.65415+05:30	F	1	1	DEFAULT	[]
91	LSM056	$2b$10$txMGznaA0qNuYhqHbm0Od.8TB/fSu7R5quQf198nGLmu9kW0C5F2i	U	A	4c72482b-8ce5-4db2-a061-cca363d8a433	M	\N	t	\N	\N	\N	2026-11-28 15:24:28.785174+05:30	2026-11-28 15:28:24.172996+05:30	F	1	1	DEFAULT	[]
92	LSM023	$2b$10$7eCrhoIt6Sg7ejpkrI6CI.An.Pgnc95eHbZxqlu8BbyfDWfYcC/jW	U	A	0602781f-8992-4211-81d7-194147492aa9	M	\N	t	\N	\N	\N	2026-12-01 20:59:30.302634+05:30	2026-12-01 21:00:00.69876+05:30	F	1	1	DEFAULT	[]
95	LSM004	$2b$10$FgspLLK/h7Ogo9sVnKgfhuYB5N2xbTwFzhDtD8wHJ1vWfgmaKYXP2	U	A	d2355ff0-4b27-4d35-90ad-9cad1368dedb	M	\N	t	\N	\N	\N	2026-12-05 12:15:21.820242+05:30	2026-12-05 12:16:07.885885+05:30	F	1	1	DEFAULT	[]
68	LSM064	$2b$10$2toieAOEbYn1XOWQ3lmCqebxAorVHTGC2a0piIRlsW2AEpJtbscIS	U	A	025ef58d-37a7-44fb-b83c-68dc3ea92339	M	\N	t	\N	\N	\N	2026-11-19 17:20:23.488795+05:30	2026-12-04 11:37:40.254498+05:30	O	1	1	DEFAULT	[]
96	LSM008	$2b$10$VSTA69ykvZ/s6C1HxmAef.dCV2OJNMsNRpFLuGQFpbglAPsxU2xZ6	U	A	d4c073db-3a0d-4103-a123-12fdfbbb6671	M	\N	t	\N	\N	\N	2026-12-05 15:50:21.010464+05:30	2026-12-05 15:52:17.972513+05:30	F	1	1	DEFAULT	[]
97	LSM103	$2b$10$w4GQRMq5uzEHhNDhtrC0DeShs438AYwaoWGIa2JznIKZQEcv0CtnG	U	A	f88cec10-3971-4925-8eba-e053c2e11efb	M	\N	t	\N	\N	\N	2026-12-07 17:23:09.087332+05:30	2026-12-07 17:23:33.235707+05:30	F	1	1	DEFAULT	[]
71	LSM076	$2b$10$vUSbV.ki19slaruDv7yUyOSHA/ukZ..3j1xGNDDHLw5Q0ri.0ZDu2	U	A	838b8b13-d09a-4696-b621-bd0655c5cd2a	M	\N	t	\N	\N	\N	2026-11-19 18:06:51.315706+05:30	2026-12-17 22:39:44.792929+05:30	O	1	7	DEFAULT	[]
55	LSM1	$2b$10$dsMQlAqISP3m3m1JgH9cdu2OsZeAPBWEqEkLEBDec35RT3w21NZHy	U	A	29fb1c51-5fd3-4b27-a627-440a3dda00a1	M	\N	t	\N	\N	\N	2026-10-18 13:04:24.566565+05:30	2026-12-18 19:07:24.363672+05:30	O	1	3	DEFAULT	[]
98	LSM091	$2b$10$7xyv3ksTOPzy//cDPHNlTuQ6HOZ0284NAvlnYs2kGDkxGZNSS96Xy	U	A	4420ed62-be45-41cf-be23-128e90168102	M	\N	t	\N	\N	\N	2026-12-14 12:03:55.103947+05:30	2026-12-14 20:38:30.884366+05:30	F	1	3	DEFAULT	[]
33	LSM019	$2b$10$..JpBK1aZSFPWVamJkAaPeClNpoA70L8jqHE3lpfpQCIbVX0bwPzG	U	A	8e3c3e32-32c4-439f-a2b0-e29918376da6	M	\N	t	\N	\N	\N	2026-09-16 13:18:13.38924+05:30	2026-09-16 13:19:13.659535+05:30	O	1	1	DEFAULT	[]
81	LSM058	$2b$10$pCBhIi0wosDbMyrbwW3VL.XKAt/c0OUC7bQjTxyvFF56o8MpK63Uu	U	A	0c701ad3-1ce0-40af-b457-e47ecd17df76	M	\N	t	\N	\N	\N	2026-11-20 18:34:00.25687+05:30	2026-12-14 17:38:13.137764+05:30	O	1	3	DEFAULT	[]
75	LSM092	$2b$10$IKQYm8axzbIgx55CilTH0uGlJh00y6ZST2CAPTBBTWnFfENNgxkVC	U	A	28cfc686-7859-42af-97b8-722bfe2bab38	M	\N	t	\N	\N	\N	2026-11-19 18:19:46.121946+05:30	2026-11-19 18:34:11.99576+05:30	F	1	1	DEFAULT	[]
46	LSM01	$2b$10$Cm3xMQscXiaqweily89CluY72LeVlpgqj.rtc5HS35YcZ7DtOa2Iu	U	A	8f624f72-c069-491b-bb8b-b583a71ae167	M	\N	t	\N	\N	\N	2026-09-17 19:31:49.922079+05:30	2026-09-19 10:04:13.50993+05:30	O	2	1	DEFAULT	[]
50	LSM02	$2b$10$v/fTJbvxKZ1IT4avdvW21.Iz2bAXdBY.1arC2sWpAdLtDkobJBsAm	U	A	0158d962-73ae-466e-9082-a47555e847a8	M	\N	f	\N	\N	\N	2026-09-23 15:27:24.346432+05:30	2026-09-23 15:27:24.346432+05:30	O	0	1	DEFAULT	[]
70	SSMD01	$2b$10$6PL9CIwUk32NWC0qvnNI1ucXZwtp301hTYLGjwWrtiCRGNVrcTYbW	U	A	b60dac1e-5ac1-4b05-92c5-c5dab06c8579	M	\N	t	\N	\N	\N	2026-11-19 18:04:37.577612+05:30	2026-11-19 18:05:58.827344+05:30	O	1	1	DEFAULT	[]
76	LSM020	$2b$10$fWDngu2EILpG6Pe4rYplfuyAFLcAscPFWFDhjAz7XU5wL4amN2OHa	U	A	2dc04582-51e5-41c0-bda7-7208e4f48b45	M	\N	t	\N	\N	\N	2026-11-20 10:51:44.647943+05:30	2026-11-20 10:53:25.414681+05:30	O	2	1	DEFAULT	[]
62	LSM093	$2b$10$T1oeWPF.F6DUP3PpuozDKeUC6HmCtFfIHbJKcwlC99YrNUKJJmgiu	U	A	11220b25-5eaf-4693-ac44-77dd3686e7a4	M	\N	t	\N	\N	\N	2026-11-02 13:01:07.861325+05:30	2026-11-02 13:06:13.257102+05:30	F	1	1	DEFAULT	[]
63	SSMD03	$2b$10$uaHNNesUaDR6ILgvP5SaCeAdfnhUjOxWSj8sVjYeuwREZzbV5W.fS	U	A	21d7d2b6-af3b-4c23-a035-ea53bd6fcca3	M	\N	t	\N	\N	\N	2026-11-04 15:13:43.918033+05:30	2026-11-04 15:14:08.041472+05:30	F	1	1	DEFAULT	[]
72	LSM022	$2b$10$ahj.PywF2jWaHTWTRxbtJeE15X/TOQWvpqQ4FT59ysIWPo31.Vpma	U	A	33d33476-3166-46b9-9bdf-6afaaef97591	M	\N	t	\N	\N	\N	2026-11-19 18:11:13.064531+05:30	2026-11-19 18:11:50.415486+05:30	F	1	1	DEFAULT	[]
73	LSM078	$2b$10$vYosV2ZMgNfcUp90upTB4uKTl7eN2sAXF2g0Pi0pmhKrb/kd/0Fzy	U	A	c414f490-1e9c-4db8-ac5d-a154d641674c	M	\N	t	\N	\N	\N	2026-11-19 18:15:08.978226+05:30	2026-11-19 18:15:45.196357+05:30	O	1	1	DEFAULT	[]
\.


--
-- Data for Name: td_user_login_history; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.td_user_login_history (event_id, tenant_id, user_id, session_hash, event_type, ip, user_agent, metadata, occurred_at) FROM stdin;
1	DEFAULT	admin	cb756c3205cd9899b0a454547434f88e07d8aa25fe280f6d53f5f7d4232bc0b0	LOGIN	\N	\N	{}	2026-12-10 14:06:30.17+05:30
2	DEFAULT	admin	7af0c419f2b571c9a015658c91e11d8d2fe0fdae07a42418520a43aec465af72	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 14:06:30.184+05:30
3	DEFAULT	admin	ab7660f07e1ba9b09c78573ac0c6f9f900cd70c19f4b3feb4222c35fd4930753	LOGIN	\N	\N	{}	2026-12-10 14:52:32.761+05:30
4	DEFAULT	admin	f6e741067b52105ff084034508dbeb279a23d9990fdc9a5caff909f69f4a1258	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 14:52:32.771+05:30
5	DEFAULT	admin	55f62ff6deb603d2f88ec287389b05f069c9e55463c12d49d83ae4cb5910c14b	LOGIN	\N	\N	{}	2026-12-10 16:40:08.618+05:30
6	DEFAULT	admin	e4ea979a5c567eb05491418a276527c3704c52c0e14f7304470ba241f69e9c7a	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 16:40:08.632+05:30
7	DEFAULT	admin	f9737eec753c80068d95b0b053b76ada1d22005a2f017676d1f66eeae372e116	LOGIN	\N	\N	{}	2026-12-10 16:40:24.248+05:30
8	DEFAULT	admin	d55fce0dbed5e01c7befa9ce16557b45a3006087d2fb03b9843b602daf004578	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 16:40:24.26+05:30
9	DEFAULT	admin	ce489ca0cee05d8447bf17e31131aad2d09a172fcd118d188e8fd956682f7052	LOGIN	\N	\N	{}	2026-12-10 16:40:28.674+05:30
10	DEFAULT	admin	0a6ee14421b4346241accc9869821c2f5f5c81011c816344808823aa2f461841	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 16:40:28.682+05:30
11	DEFAULT	admin	9ee4f4abe22996739ea3eb91ad08b967fe08e7d26b71993d369b4d78123abeaf	LOGIN	\N	\N	{}	2026-12-10 16:40:42.141+05:30
12	DEFAULT	admin	d6740d37d5121b740fde1f84e994554bd598336be70517a0876ae5bdc85dfc02	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 16:40:42.152+05:30
13	DEFAULT	admin	5bcb9bb468574c52efc7d53741bdfcabe49d20ffde0776e15853fe1a630ade71	LOGIN	\N	\N	{}	2026-12-10 16:41:00.864+05:30
14	DEFAULT	admin	c44a2a907959d11fca7ed65b271f1d5a2bcd85cef405b5e24d6270645176f85a	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 16:41:00.876+05:30
15	DEFAULT	admin	7d7f4b8d4dbbb9c182dbedb176bd88f3e87f74e90c77b63d35b3bb75018fd378	LOGIN	\N	\N	{}	2026-12-10 16:41:17.504+05:30
16	DEFAULT	admin	bf5962b0ce4dcb7f66f375550682715b8f4bcb15ba47946aeb5b4845e0ed550c	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 16:41:17.515+05:30
17	DEFAULT	admin	868a712883b067abe03afb2fa08968a0feafe06417aa470eb5abc6bdf095e961	LOGIN	\N	\N	{}	2026-12-10 16:42:14.3+05:30
18	DEFAULT	admin	f8c15b1f53b42e0b4912d1a1107663db4ba2b24f72bd26210e71e93aa651448b	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 16:42:14.31+05:30
19	DEFAULT	admin	1f25070f24f3931b7c899503e1298fa9193a9ce309513c6dd79e09e083b64849	LOGIN	\N	\N	{}	2026-12-10 16:42:37.726+05:30
20	DEFAULT	admin	18083960e07819953f8961b2f0ae34ceeadc50b7b3759e602b6cddbe570e13ff	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 16:42:37.734+05:30
21	DEFAULT	admin	09706af26221504efdeefd027d970a6850d54bd51f4ffea580a7536606e56a15	LOGIN	\N	\N	{}	2026-12-10 16:42:59.692+05:30
22	DEFAULT	admin	c832626b0dfa6b032b77693cb26f759f955fba0920711f8ffb6752e52674a050	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 16:42:59.703+05:30
23	DEFAULT	admin	25472d2762f06b1fffe6b930e23f567418160a7b2194008a47e917ca2fb7d82b	LOGIN	\N	\N	{}	2026-12-10 16:44:08.089+05:30
24	DEFAULT	admin	859ed010ae067a29ce6aed7897b88567274decb770f1723bde463eed0c3e41cd	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 16:44:08.099+05:30
25	DEFAULT	admin	7ec5d7de252575055b39bba91063d95c6aca432c92d81c46b3768ea3a97ca2b2	LOGIN	\N	\N	{}	2026-12-10 16:44:39.341+05:30
26	DEFAULT	admin	a438b01752c26fa40759383cb159e86672708ed4e7d042f435a6dccb44b11cee	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 16:44:39.35+05:30
27	DEFAULT	admin	5188aa748f9e69e0f538c49ce2803af93a318c9fe6ebfd3b4f81e81e387317c2	LOGIN	\N	\N	{}	2026-12-10 16:46:06.908+05:30
28	DEFAULT	admin	18af2800f6d4a5d64796709bc45d0ff76ecdd704bdd4a8bc4837a64c387bf61c	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 16:46:06.917+05:30
29	DEFAULT	admin	ff81dd6e742efae044b926b3263ebb65a7f75e2cf1585de888a7f6619bd27dd6	LOGIN	\N	\N	{}	2026-12-10 16:48:25.919+05:30
30	DEFAULT	admin	f0dea3956b91825edea62d7de76ba23e7a73a6e7216bd662211fd3c19537644c	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 16:48:25.927+05:30
31	DEFAULT	admin	0fe8e769bf686034b2f389c7f1554af7f0e2f9596ce1e5b11dc8ed6b4cb7ead8	LOGIN	\N	\N	{}	2026-12-10 16:49:40.555+05:30
32	DEFAULT	admin	4851ccbf9a492ee0b1ea42e8b1710bad84d425e4bfabf5c565dbd69cf4dcb181	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 16:49:40.564+05:30
33	DEFAULT	admin	7d9eedb05777f92a3c6e5b6f591c9d850ab9bc52d920f0af4779f7dc720ca733	LOGIN	\N	\N	{}	2026-12-10 16:49:46.375+05:30
34	DEFAULT	admin	05a1b6bb3ba4b67dafb7288451c50990027960581bb33422b18e3750101313e1	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 16:49:46.382+05:30
35	DEFAULT	admin	dd19336e7c62540c11984c69995529b53a0803e94382d4424d5aacc55eb295c8	LOGIN	\N	\N	{}	2026-12-10 18:00:37.483+05:30
36	DEFAULT	admin	57c4f82b151bb39022f5e4369f8263645e7f6c9f7e6d786e2efed56f8ab149e5	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 18:00:37.496+05:30
37	DEFAULT	admin	ddffba8823dcd3ca49f5b10ed5c10ad6a86189975e461c366ca1d07ef1ae29ba	LOGIN	\N	\N	{}	2026-12-10 18:28:12.242+05:30
38	DEFAULT	admin	ed1678d60e4fa9c1f469c07d5a82f9a819bdb80e31a538b27861bdbcaa5327ec	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 18:28:12.254+05:30
39	DEFAULT	admin	5d6c98dd8fcfc8b3e868355d7f4e13657c2ea511f733956da0cae2dd5d91b319	LOGIN	\N	\N	{}	2026-12-10 20:14:20.884+05:30
40	DEFAULT	admin	bb314c19a56def3ba15e528274c666a19e2352d6df7668894006e309db844706	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 20:14:20.895+05:30
41	DEFAULT	admin	c4d044d129874fbde90a1ce22b823e5f82362ce392735889269aa28a737445b3	LOGIN	\N	\N	{}	2026-12-10 20:43:15.975+05:30
42	DEFAULT	admin	346c7f309b56aaa80096fa1d686cbc9ddce8996690c67d8b88fb3246abe4721e	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 20:43:15.987+05:30
43	DEFAULT	admin	01ab1ef92ac2a6c5f014307895b5f655c194f21cb3c203fa4b72b3223ed3f241	LOGIN	\N	\N	{}	2026-12-10 20:43:21.847+05:30
44	DEFAULT	admin	43cd903da9edc8840ac3bce127ff8d1e4a3a7b64d92b6fe282607bd4ac750ed4	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 20:43:21.855+05:30
45	DEFAULT	admin	31370fee9c83d3918bcbcef9606385dc20686d5368e684751fbac214d9439efe	LOGIN	\N	\N	{}	2026-12-10 20:43:34.754+05:30
46	DEFAULT	admin	a5a3a0176516c27f7f631243f1d257a2ba094adfba160bcceea62fcb179063e3	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-10 20:43:34.764+05:30
47	DEFAULT	admin	9386e78ff1f6787bf3647a57d91781d1d9b165277a11f560ca4fcc7266625c14	LOGIN	\N	\N	{}	2026-12-10 22:26:26.001+05:30
48	DEFAULT	admin	eb93db08eacdf7e15bd0163082d56b341d613844068dfeb87bb95f5ab9106de9	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 22:26:26.008+05:30
49	DEFAULT	admin	3e8ffc0ebdde76bdc832cd55d13410a22220c6574c8df38c5a6e9700d748174b	LOGIN	\N	\N	{}	2026-12-10 23:17:58.074+05:30
50	DEFAULT	admin	ae35223819a93e3d78833b3b379fafb7539b1f72d5688183f22adb9d3a8a1096	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-10 23:17:58.084+05:30
51	DEFAULT	admin	83b7658eea0a04ad9913d9b623be80397f27207f3e8f37ca871865bcd9b5539d	LOGIN	\N	\N	{}	2026-12-11 10:50:58.036+05:30
52	DEFAULT	admin	27d7437cef165a09decb5b01c1d095bbff61409154a3f2c7d6e494fe154ba4aa	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-11 10:50:58.048+05:30
53	DEFAULT	LSM1	241164f3560c6f847a02bf4c128b79f84e44ae6c7de0d388319a5daab5857708	LOGIN	\N	\N	{}	2026-12-11 10:52:27.573+05:30
54	DEFAULT	admin	6a7f7ff3e98db7673e11aa3af0a962ab0e6a696d00b65a105847f44b953540dd	LOGIN	\N	\N	{}	2026-12-11 10:52:41.518+05:30
55	DEFAULT	admin	697080976568fefa974cb86a879f0871f17f9c53c482a61fd956ee77ccf9f18d	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-11 10:52:41.527+05:30
56	DEFAULT	admin	69fd63127810cefc9b8eec9bc615279d857f797699fb3bf07327289a2a08e782	LOGIN	\N	\N	{}	2026-12-11 11:06:19.597+05:30
57	DEFAULT	admin	e423b9757291094356f5ca8170d10b7b3c162e7dddf1d5491e9b4c00c7ed79c3	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-11 11:06:19.61+05:30
58	DEFAULT	admin	7a2dbfa27837fd428005d66d524ead3ca3b1f12eb457d3619ab1aeedbbc7fedb	LOGIN	\N	\N	{}	2026-12-11 11:25:47.227+05:30
59	DEFAULT	admin	6bfc47004aa58b8d30bebc831031f4210b100951dcb4b4ce37e11c0deab9c0b8	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-11 11:25:47.242+05:30
60	DEFAULT	admin	3fef7892568b492cf5def463ca28bb4597f6a49a9d3a8ca6832aa2f4e64cd6ac	LOGIN	\N	\N	{}	2026-12-11 11:31:35.105+05:30
61	DEFAULT	admin	0e6273f06ada2c13e2ddc80a490951e08a3e86f67c66b347742a25bdd718b484	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-11 11:31:35.114+05:30
62	DEFAULT	admin	7c5fd7302590c527989da1ff437c90a64391fe1427e2c202bb57db52746b29be	LOGIN	\N	\N	{}	2026-12-11 13:20:51.608+05:30
63	DEFAULT	admin	c0d456319765f29ddd7fdc6af1c55ab16df0cb036657c23998702e5f927b9dac	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-11 13:20:51.627+05:30
64	DEFAULT	admin	07e6e70e577713b0e69345c1cc2bd888b402f14ec2a785bda43c805386163f0f	LOGIN	\N	\N	{}	2026-12-11 14:00:34.319+05:30
65	DEFAULT	admin	74e645f4f31a43b4bc4856fb16d402ca083ae12d1cd836c53d6fc969bd102e65	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-11 14:00:34.33+05:30
66	DEFAULT	admin	6138e93dfe4a240d9bd149b9c83da3fc1d6b2f78dc4adf409533418163551dd3	LOGIN	\N	\N	{}	2026-12-11 14:02:34.842+05:30
67	DEFAULT	admin	a7e3088c3e2fe43856529784ab7a2254f173cf96ce853411e5f2fdbaf8225d31	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-11 14:02:34.85+05:30
68	DEFAULT	admin	14005a57d61a414a62cc624bfcd3b02cea71eff9847dd5a77aac58093fdf987e	LOGIN	\N	\N	{}	2026-12-11 18:17:18.655+05:30
69	DEFAULT	admin	0e811435b1be4925cb1e0591441d3ce38dda2913e22cd7bc82e62f505128e0bf	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-11 18:17:18.688+05:30
70	DEFAULT	admin	7a9666c37a2f8b352934918849a13f901fd20fab822b775ac50df27dacbce547	LOGIN	\N	\N	{}	2026-12-11 18:18:50.856+05:30
71	DEFAULT	admin	c68bd0dd47d69b0fafe8ebe3e6fbe106c90b7dac7fe601f2ae2c2d0c56e5ff78	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-11 18:18:50.864+05:30
72	DEFAULT	admin	b1e98efb4aadb92280d4176e61945c5badb92ac44ba2af5c7538971c4749d35d	LOGIN	\N	\N	{}	2026-12-11 19:08:51.453+05:30
73	DEFAULT	admin	e9ff76074fdf384d31e74c94f727c63857074a414fd9f6e73f64da7793fac913	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-11 19:08:51.472+05:30
74	DEFAULT	admin	9f5c4b80cb4c72bac30cdcb24a180b2e2da54c716a33e91c4a6131b8fe68bfc2	LOGIN	\N	\N	{}	2026-12-11 19:09:03.868+05:30
75	DEFAULT	admin	b7f47a7157449b43e7056c75eddf4aa6caeafdf591c69c036ac1e83bec146eea	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-11 19:09:03.875+05:30
76	DEFAULT	admin	143cd8013aec542bae58aa3f5a5e26716fbe311e855f4835365f5f5d815d507c	LOGIN	\N	\N	{}	2026-12-11 20:52:42.235+05:30
77	DEFAULT	admin	66f73097cbdfbb9abdfe62def4188a86e0cae83447838a966878a76418cb0dc3	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-11 20:52:42.246+05:30
78	DEFAULT	admin	4ce0c3f257778bde59d19c7907190766e86dc60c72a58a469f71a096f7e8280a	LOGIN	\N	\N	{}	2026-12-12 10:56:42.239+05:30
79	DEFAULT	admin	5120a0e9d5deddf4a9a7fcfbfc351ae23bc50149ee538c9d230865dd8ecc5a51	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 10:56:42.251+05:30
80	DEFAULT	admin	b79157118dd81a68f446348f18b8f0e5af865ff5df419283a5f9ee746414140c	LOGIN	\N	\N	{}	2026-12-12 10:57:50.203+05:30
81	DEFAULT	admin	224b3593d7db3d689e4bce4f5587169ab5751f5b24379d0c9e519c5afa34d0a6	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 10:57:50.234+05:30
82	DEFAULT	admin	3fb0d36a1b9eb6315af12c43d6501e066404e176cc8fd337c49fd983b514d358	LOGIN	\N	\N	{}	2026-12-12 13:05:28.505+05:30
83	DEFAULT	admin	97cb41de01ed99a6fc13d2fd08d8bd61d42ba0e9c6fd1b6253d385409fc2be9e	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-12 13:05:28.522+05:30
84	DEFAULT	admin	1d6365a50755b606ca31947fef90ead208986c026ee404e0d0744480b113e539	LOGIN	\N	\N	{}	2026-12-12 13:21:26.171+05:30
85	DEFAULT	admin	2936e94cf83ca10ed569d788c373c23ee5fbf205dff7ea508064e2c89f94ae3e	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 13:21:26.18+05:30
86	DEFAULT	admin	5e22dc1ee4cdada926363d85af4afd975f9c139e91507a2264e02a73b680820c	LOGIN	\N	\N	{}	2026-12-12 13:24:35.839+05:30
87	DEFAULT	admin	7d27e20fccaefd3f6f477e15b6bfa3e628f070ee574f9a5ea51ee0c0c0e68580	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 13:24:35.847+05:30
88	DEFAULT	admin	2c0b51f04a5156a327842f503a576c9e8d65dbbd1d64627ab138b4ca2f215877	LOGIN	\N	\N	{}	2026-12-12 15:30:55.059+05:30
89	DEFAULT	admin	35c0506fbb5dc781f91fb590688d5a56f7f48edc59c352bcababec0406b915e6	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 15:30:55.071+05:30
90	DEFAULT	admin	44f9b04b7d1e73c1e3ebeecbb36dc3a69decd8902c84f79017353ec26520a389	LOGIN	\N	\N	{}	2026-12-12 15:39:34.663+05:30
91	DEFAULT	admin	94ed70fb51b5e8a9ba5b16016e88ac2f7d559c00ec422952bafa594bc90b81a0	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 15:39:34.675+05:30
92	DEFAULT	admin	8955be3635fcd1528eecd0173bfce11d97973b3aefb61f8f26c7f8a738968b49	LOGIN	\N	\N	{}	2026-12-12 15:48:24.786+05:30
93	DEFAULT	admin	e1ef18dc84b92661555fd2904819e403cd11d9614356d126511be4804874d64e	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 15:48:24.798+05:30
94	DEFAULT	admin	f97aef9ab23b0fbc62d165a562bb7d8e9f3e30deedf7a5c6dbb6657155d12e98	LOGIN	\N	\N	{}	2026-12-12 15:49:57.391+05:30
95	DEFAULT	admin	012f0ae9bd422fdfb15b7b255f47f6977fc687e653c44cef89ca768d31f8baf2	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-12 15:49:57.408+05:30
96	DEFAULT	admin	e1aaa4e1588bb903227b2f04a647141dd9b585593065d7cd0be9005753c10e2e	LOGIN	\N	\N	{}	2026-12-12 17:03:11.187+05:30
97	DEFAULT	admin	3505da4437b433aafc11c99ff4a502da8d557923465b5bca05b0aea6eb8fc8e3	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-12 17:03:11.198+05:30
98	DEFAULT	LSM1	cd60bdebef360a18f1aaac196eea2cf05d1a2805d5e670596c1c2a2f3a16c7b5	LOGIN	\N	\N	{}	2026-12-12 17:27:00.96+05:30
99	DEFAULT	admin	7431b0ed5a6775789c1a22a4c5c3ed44406d13ab1d4001696501f4617b607621	LOGIN	\N	\N	{}	2026-12-12 17:27:12.478+05:30
100	DEFAULT	admin	6f70fbcdaec4d4cce407c4f96e263e578c07f5fa9057004e0f42130d97059f4a	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 17:27:12.485+05:30
101	DEFAULT	LSM1	fc86b7317f52cdefc5a4a9601e070cec0878eb62e3a468110da54f6ff753183f	LOGIN	\N	\N	{}	2026-12-12 17:28:31.984+05:30
102	DEFAULT	admin	b808a14f341f18fd84193d6ef52df5ecf75ae3e3f351ff8e74f4862659110037	LOGIN	\N	\N	{}	2026-12-12 17:28:43.248+05:30
103	DEFAULT	admin	fb64dc8ae01260d2eb7ba2158e90fa46162217227a070844c7b157670a2cc61a	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 17:28:43.258+05:30
104	DEFAULT	LSM1	\N	ROLE_CHANGED	\N	\N	{}	2026-12-12 17:34:13.187+05:30
105	DEFAULT	LSM1	0dc8c05614b87542562910e3cd12d7bd111da14d47b9699bf046f2467f2716ef	LOGIN	\N	\N	{}	2026-12-12 17:34:53.839+05:30
106	DEFAULT	LSM1	34ab7d11611089cde5e64a30648a855a76bf22ef71bd5509e980464434a87e63	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 17:34:53.86+05:30
107	DEFAULT	LSM1	050f8e48787153e9147966cc509aca9e149cf0376299e7b24f7a44c35c993452	LOGIN	\N	\N	{}	2026-12-12 17:35:18.978+05:30
108	DEFAULT	LSM1	95eb876c6e78b2bc403ea50e9d48739a7217776cb7d615c3933d1333656db43c	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 17:35:18.989+05:30
109	DEFAULT	admin	298a09408e0bd8191082a144770c277788c52de491af98e8c35a0f423349aa40	LOGIN	\N	\N	{}	2026-12-12 17:35:28.08+05:30
110	DEFAULT	admin	ed5443f3c2949fa16d0a413cd0dba14788d87fa7e3214c2f14d9cc2525ad2c91	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 17:35:28.089+05:30
111	DEFAULT	LSM1	a8af9877ac9735facd634e723d615f9135cb90277c23814dd0cd395843ba5eee	LOGIN	\N	\N	{}	2026-12-12 17:35:54.813+05:30
112	DEFAULT	LSM1	34d4e0f30988cdb7b1767620a841fdd2cf977ac7281547e923bb8118af8466d9	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-12 17:35:54.831+05:30
113	DEFAULT	admin	b064cfeb05b4849fcfb04f268864c79db2e4ca7e898b2f659018414fa7b38d2a	LOGIN	\N	\N	{}	2026-12-14 11:13:58.244+05:30
114	DEFAULT	admin	3e53e00635fcfbde8b2ebdbd5e462d3bdaf82fecef758ca6defec70f6f980881	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 11:13:58.266+05:30
115	DEFAULT	LSM1	7a929c33f2e292e72c51a47d7fcf87da1e1862b8586b20661dcf5c4264cff6d5	LOGIN	\N	\N	{}	2026-12-14 11:32:24.905+05:30
116	DEFAULT	LSM1	1837129f5479a16368d11cf525c66aa58bfa56d84be797beac8f18bff7afb032	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 11:32:24.93+05:30
117	DEFAULT	LSM1	5d47fa7ae090f50ff58091ad18bab4fde0cd1fb6c860711b201e0e1d9e674d50	LOGIN	\N	\N	{}	2026-12-14 11:32:58.792+05:30
118	DEFAULT	LSM1	27511860a5e42d80d323efe4c7f6d6d61d7d21c21abcf678df7b4d222364009e	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 11:32:58.813+05:30
119	DEFAULT	admin	a5a21f9242ced836a53a56aacdfa0a7a11027c9c200fc02876344159addafc53	LOGIN	\N	\N	{}	2026-12-14 11:33:13.652+05:30
120	DEFAULT	admin	5f329433764b8dd3e23a6da4f1c2217d9d2e96b49756ae50bb9c6baf6f20930b	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 11:33:13.661+05:30
121	DEFAULT	admin	a9bfc5ff616c6bb772e55ae8913da93cc045277733ee18cb48e7259bda76f9f8	LOGIN	\N	\N	{}	2026-12-14 11:59:37.559+05:30
122	DEFAULT	admin	9d06aa4627d71f0ef3d783388ebce74aa586493d18bfd24b28a6ee4ebc5fed87	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 11:59:37.572+05:30
123	DEFAULT	admin	787912cec44e30e7cb1f04358157468535e77963d1a021aa364b72a02b2364dc	LOGIN	\N	\N	{}	2026-12-14 12:55:13.159+05:30
124	DEFAULT	admin	c32534d5835a701273d7c0be6b0833b3ca56718c18322c8f3d95cee1fa9e9724	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-14 12:55:13.198+05:30
125	DEFAULT	admin	20772a871b6dcc1a768ff915a271e8cd39a34929c78e0cc0dc2090fae6175d09	LOGIN	\N	\N	{}	2026-12-14 13:24:59.092+05:30
126	DEFAULT	admin	b084e1026c7d8883b304ac21f38b07c5b28ba7f688ead10dc5d49c34359cc1e2	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-14 13:24:59.103+05:30
127	DEFAULT	admin	c1e97c607c8e12ddf6ef39d47fa293bfb4bbd2fc2df3051cbd0a0ce70d792487	LOGIN	\N	\N	{}	2026-12-14 14:09:57.485+05:30
128	DEFAULT	admin	78e77bb75a204579a00e3c0249a077a4dfa138b7fb164078701df8066b4d401d	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 14:09:57.495+05:30
129	DEFAULT	admin	c10aaf5f5ac4ad933bf8e72f02133c6fee41176890d3a46b746c18edf3c9896f	LOGIN	\N	\N	{}	2026-12-14 16:09:56.687+05:30
130	DEFAULT	admin	8e3e84b6bbc43c83fcdfdff239fb98876b1a34355f3f413c37bbc0799f3caeb8	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 16:09:56.711+05:30
131	DEFAULT	admin	db01e15ba5dac84206908da3acc4c53d128730e913461c379ae859cc4195afea	LOGIN	\N	\N	{}	2026-12-14 16:21:38.61+05:30
132	DEFAULT	admin	d1f03c7ce9d59aaf7e42539f5bf5cc7a117a55441efd7fd680b5d6a11c48a2a3	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 16:21:38.625+05:30
133	DEFAULT	admin	13d02fa64f35e4769b41109d828513b89e77aca17f3c3d6b5855979c6ad2ba57	LOGIN	\N	\N	{}	2026-12-14 16:38:45.062+05:30
134	DEFAULT	admin	4305509eff6924643f22cf11a3c7211a73a050417fe6cae1f45030772138bb93	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-14 16:38:45.074+05:30
135	DEFAULT	admin	c18bfe447e0b85e4ca86223466ab0e37e75efad17cec2cf368f14af5451384c2	LOGIN	\N	\N	{}	2026-12-14 17:16:54.955+05:30
136	DEFAULT	admin	1f45960d593ef1731460b6eb5f8de139e2d913024738f0908d62673021d5499c	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 17:16:54.966+05:30
137	DEFAULT	admin	223d7f3e5668f45012c0eb532bc0e221ffb1507ef8293aa7e499742b3381f860	LOGIN	\N	\N	{}	2026-12-14 17:18:19.425+05:30
138	DEFAULT	admin	9be7d462b60292c059a72ad8923d65570bcc6466820323d4bae096ff7375a92c	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-14 17:18:19.437+05:30
139	DEFAULT	admin	8c1e56ea5fe7e83d20bc0eae4d7ac83b2fcf11da5c26bf2bf33a0a306762e8c5	LOGIN	\N	\N	{}	2026-12-14 20:25:28.112+05:30
140	DEFAULT	admin	c0fa5f807236f95216d4a69fc22f701c94768988155fafffd4d378b4cd14d20e	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-14 20:25:28.131+05:30
141	DEFAULT	admin	51469bd1608f83e490b1cce44cf69493f0707005a66b27dc16416219dc11888b	LOGIN	\N	\N	{}	2026-12-14 21:54:36.53+05:30
142	DEFAULT	admin	826ae376e23d281d9539e425d1c7ec41ec5b7641539d8611cabfad0c315fb09b	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-14 21:54:36.54+05:30
143	DEFAULT	admin	a524c86f85b4d1aabd2b025a749f883379b943d6ff169c2b07b24a2207bf5590	LOGIN	\N	\N	{}	2026-12-15 10:47:48.549+05:30
144	DEFAULT	admin	e0d30e1a5cd18b78fd803584b20fd973221b7b1bc29f4f1d8f9b782bbae53296	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-15 10:47:48.564+05:30
145	DEFAULT	LSM1	08a81c6e24a83bbc10126ac4120cd79f06514b67e7f3e7ef8fe1b9a6276dc829	LOGIN	\N	\N	{}	2026-12-15 10:55:01.65+05:30
146	DEFAULT	LSM1	8f7314b1251873e160415681f41ed77b74c553f2ab5aed85b29c66addd1762f8	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-15 10:55:01.674+05:30
147	DEFAULT	admin	581dd5734338a3b54c35ceb3cced16159ede7969631477c9d70d0adf8e024424	LOGIN	\N	\N	{}	2026-12-15 10:58:22.145+05:30
148	DEFAULT	admin	390d6238c3abfdc420a185493ddb55372e9ee4d9ab3effe70715ed1effb7a5ae	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-15 10:58:22.154+05:30
149	DEFAULT	admin	50dc1e19a73211c1a2a8be8dd32a32d3fc7696df84df49c07f9df2cc97243e8f	LOGIN	\N	\N	{}	2026-12-15 15:13:25.299+05:30
150	DEFAULT	admin	eedef3b51a455e6e68c7d9d7560db3fcf53a577d56dd885de46477c20c353125	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-15 15:13:25.326+05:30
151	DEFAULT	admin	7b5538a61ef0846207b31f8b49a551bb530ec12eef04ac03a12c1f78d0f865dd	LOGIN	\N	\N	{}	2026-12-15 18:57:12.141+05:30
152	DEFAULT	admin	5c5362ee95f3c73c84fe0df8e756fba4adc4c3522e8fede1eec05471c6bcaf0c	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-15 18:57:12.155+05:30
153	DEFAULT	admin	ee1bf31ed907b2f303d4963910d1ebdba5f0d865c7d71ca71e0dfe994ebfca7f	LOGIN	\N	\N	{}	2026-12-15 19:32:41.263+05:30
154	DEFAULT	admin	85d6b8e8ea6bd073557e7df34ebefc418b78376dd5c8218733f695bdf945f1da	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-15 19:32:41.285+05:30
155	DEFAULT	admin	273c380d2ddf52205731526468387d7cb6d79ea3bfe1e9f510b483f088fe3131	LOGIN	\N	\N	{}	2026-12-16 10:59:45.77+05:30
156	DEFAULT	admin	86283478210d42e49e6d7275fa1b6898bb7a7bb3e78021a28cdb0f0b08f5c576	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-16 10:59:45.785+05:30
157	DEFAULT	admin	c9e217ba62060e444d7dcf970db3b74b25297828efbfbe7a25efd43521b26925	LOGIN	\N	\N	{}	2026-12-16 11:01:40.863+05:30
158	DEFAULT	admin	d478e70a5264d43387ff4881b36c966a4861e748e41d70a924c3ded77d66030f	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-16 11:01:40.873+05:30
159	DEFAULT	admin	a0882e2dcdb3feb5d2b3a5f549523a7f82faf73903c21818d80f46c35b96a157	LOGIN	\N	\N	{}	2026-12-16 14:56:28.724+05:30
160	DEFAULT	admin	3fdfb84f197efea222843c00ac109ae4d9a25d98a5569967599b556f4f7f1bcf	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-16 14:56:28.754+05:30
161	DEFAULT	admin	c02166974a83a584ff7c8ffb4b748adefad961900c2634af2c6ee340e14cf053	LOGIN	\N	\N	{}	2026-12-16 15:44:10.971+05:30
162	DEFAULT	admin	7fbc1ce7eb8d89ac29260ffff238fd6ff932f0d5350349fa7b82e327eea91f09	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-16 15:44:10.988+05:30
163	DEFAULT	admin	aa929a5714d2da99d6015733bb1e28681a1cdfa552d886261cfe4fe8d924f3a0	LOGIN	\N	\N	{}	2026-12-16 18:01:47.305+05:30
164	DEFAULT	admin	580e823cf2e2fafbdab8731bbfa30e375504a29519b91f51b871567b9dec1206	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-16 18:01:47.32+05:30
165	DEFAULT	admin	6c4f6b63e3523335f5b5191a5655665809495e3e48e1a93f12fa739e4f9e29e9	LOGIN	\N	\N	{}	2026-12-16 18:33:40.099+05:30
166	DEFAULT	admin	746f869bd8de6e75a0a8e7b12d690bd806e781c14f794a7b7746b7ed3893795a	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-16 18:33:40.113+05:30
167	DEFAULT	admin	d4655629a9562f6d4ee23a62cea08fe16ff820cccd4ec90e8c818b98cc4e42c9	LOGIN	\N	\N	{}	2026-12-17 10:56:39.705+05:30
168	DEFAULT	admin	e53fabd14dc5da4d940e291dc92f767a501d1b7e3b046dcc8ffbffc0b5286ae8	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-17 10:56:39.734+05:30
169	DEFAULT	admin	2d16f94831413895badbd2a57d2bc3bb33a1caaa4b54bbc89d9e7ceac76c927a	LOGIN	\N	\N	{}	2026-12-17 16:14:06.728+05:30
170	DEFAULT	admin	56887cb9e1192ea5ce7cacf75281f7a0aee612fb2ba518888cc591b9de412d50	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-17 16:14:06.751+05:30
171	DEFAULT	admin	386d8c933f85b29eab27b32d4e961b3b3da0fa96684cf089a21077bac0edb9a2	LOGIN	\N	\N	{}	2026-12-17 16:51:28.911+05:30
172	DEFAULT	admin	192c051bb758bccaadcc8610c7e1af71e41deb93456f2bd913187bc5060b0e45	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-17 16:51:28.924+05:30
173	DEFAULT	admin	3140f35b327ad1da9efa6caf5a54ae959311acde290c02149892065e4e3e9efe	LOGIN	\N	\N	{}	2026-12-17 17:50:23.571+05:30
174	DEFAULT	admin	169f73f9b2e1990ee5ca64391b7712b0208224f81c24779d44f547f1fefc5197	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-17 17:50:23.586+05:30
175	DEFAULT	admin	d24f5f3f3411a8beb9ee3b0765347172dbe670c4ac721550c701c5db045e1e07	LOGIN	\N	\N	{}	2026-12-17 18:31:51.088+05:30
176	DEFAULT	admin	d79fb6a954672277847b625e66f777ffdb229ad556d2fbac54db9833e46e9ab4	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	{}	2026-12-17 18:31:51.101+05:30
177	DEFAULT	admin	2f7aaf7f09acf67a187cef0a874519603c92ece42bde34fb82e75875d4404fd6	LOGIN	\N	\N	{}	2026-12-17 18:55:50.018+05:30
178	DEFAULT	admin	7d791bde6c6318ada0b8dd6fd6622a8d9a0d32bed01517ebe100ff3ee3fa1d35	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-17 18:55:50.029+05:30
179	DEFAULT	admin	6f39ef7f3cc0cf56dfcea502861df721ef482993efaf39f63f8adb0b2d9aa1e6	LOGIN	\N	\N	{}	2026-12-17 22:38:05.334+05:30
180	DEFAULT	admin	39cd1d1b757551e7e4c2a87ec0b05c5eea9c200fa657904e51d731eb6de1ef44	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-17 22:38:05.359+05:30
181	DEFAULT	admin	77babbbedb4459ca8aa9761f28cb9a41b8efec2338c8b9894b3622634bfd584c	LOGIN	\N	\N	{}	2026-12-18 10:58:59.198+05:30
182	DEFAULT	admin	8ec486b5585fbad8fcbea990374bcce6d4ec39c44a83bf586a2863a44a46f7db	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-18 10:58:59.212+05:30
183	DEFAULT	admin	3fdb1a4033138594770fce1d1330d9a7f6d1fdccc088db1748a5df3fc5c723d4	LOGIN	\N	\N	{}	2026-12-18 11:02:05.596+05:30
184	DEFAULT	admin	7d8282fe78267f962f7c19be6a1ecf17b687b843993e93288149bf3777585383	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 11:02:05.607+05:30
185	DEFAULT	admin	f3ea61a45bb40fd5a8b7b47a43fff1d527cbcec73747deeb15367fca0f5cba02	LOGIN	\N	\N	{}	2026-12-18 12:55:41.4+05:30
186	DEFAULT	admin	3e75525930e0b357a88addbfc38f6b380f86424ed944034ab69bf342bb733619	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-18 12:55:41.423+05:30
187	DEFAULT	admin	afc70f172e130deff9546c4ed7405b70d0ca7ebf8013a8dd2773ffdcc62a09c6	LOGIN	\N	\N	{}	2026-12-18 13:44:46.102+05:30
188	DEFAULT	admin	120e2b880b93bf3165109f62f90d4b3c1374ccb048c7f70c9db40fb7047d07e7	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 13:44:46.115+05:30
189	DEFAULT	admin	f16b91f3cfe4f3707539a29c31eaa908c0add05bab42f97bc8536b454c2f8897	LOGIN	\N	\N	{}	2026-12-18 13:45:56.039+05:30
190	DEFAULT	admin	1c029eddc3f6bea26b678a448b33df0bf4247f5f0789e89c05c1a667fe864190	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 13:45:56.055+05:30
191	DEFAULT	admin	7bb0f74c79d1d6776e317b2a5f8ec62cb30a8cdfc9ab246117906288597b993f	LOGIN	\N	\N	{}	2026-12-18 17:16:28.258+05:30
192	DEFAULT	admin	3162c1bc907d688d2399b65412df543da46e7c80749cc23c46378f2eca2be2e4	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 17:16:28.272+05:30
193	DEFAULT	admin	dcb8e689225705b935af6b0f08e67a4c92c310b1e889e15480757f5ecfe31dd3	LOGIN	\N	\N	{}	2026-12-18 17:16:55.138+05:30
194	DEFAULT	admin	9ffc3feb222a6920b715fbd067c8c4e28e591ebbaef47602edac4b1b7e43249a	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-18 17:16:55.15+05:30
195	DEFAULT	admin	023092be571349298e9a85a4f550dff0d14d8489bad63aec909c1625608992bd	LOGIN	\N	\N	{}	2026-12-18 17:20:52.943+05:30
196	DEFAULT	admin	a04f1ebdf1b873bedb523d223f87729bff4b846b4a3b638347c96ee246c23594	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 17:20:52.953+05:30
197	DEFAULT	admin	aa1c8e5c6e6ce671cadabf2d868edb46e9da7d4edd26040a58fd2925ff6c3841	LOGIN	\N	\N	{}	2026-12-18 17:28:16.58+05:30
198	DEFAULT	admin	6ccd9cd1b2ab900288400e9b5778ecf57e099fbe785d3db1e595b9761b728153	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 17:28:16.592+05:30
199	DEFAULT	admin	bb7d27b29a62a04508fc3f3487b8434e460bed04ce0d11281bff726084041cd6	LOGIN	\N	\N	{}	2026-12-18 17:56:31.777+05:30
200	DEFAULT	admin	c1c4a694f4b12d723e56ee519403d231ac694873d15d91e32ebfe3f6389796fb	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-18 17:56:31.792+05:30
201	DEFAULT	admin	5f28aa48bc58559f99f52141fed2c5d5689e4fa9e3335e1076f0b237c7bcdeaf	LOGIN	\N	\N	{}	2026-12-18 18:01:35.485+05:30
202	DEFAULT	admin	de0fe54efd86a03acf697f5cfa94b5dd2f2a83fef0c0af489b024323f58877c6	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 18:01:35.495+05:30
203	DEFAULT	admin	8b228ad1949f42486951bd3f1fb7336f2bdace5d93a84db67deeb2acdb47035b	LOGIN	\N	\N	{}	2026-12-18 18:32:50.289+05:30
204	DEFAULT	admin	ac996a29a8cdae90177d83ddc10fd0350273b79f4374e7207e42f69dcbb3a672	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 18:32:50.299+05:30
205	DEFAULT	admin	a4d20f432b935c63d1bd70da2453df4762593780340e5f882a86a0e3a92952ec	LOGIN	\N	\N	{}	2026-12-18 19:06:10.563+05:30
206	DEFAULT	admin	5aefe7be6d58e48d715f4df835535826ed5e5d9acbf6682e75ff67f8e047b4ca	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 19:06:10.577+05:30
207	DEFAULT	LSM097	\N	ROLE_CHANGED	\N	\N	{}	2026-12-18 19:08:00.511+05:30
208	DEFAULT	LSM097	c896316652ca5e7333fc55bd1ed6dad89d83c269d46ff75ea4b972a4d23bb317	LOGIN	\N	\N	{}	2026-12-18 19:08:32.259+05:30
209	DEFAULT	LSM097	ee609df4b36785db43ad1f663afb185c2e4cca3fa000142dd28e04d7b0004d9c	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 19:08:32.279+05:30
210	DEFAULT	admin	2e154d34a81bfb4b603241b6fa5e06fb3b16bd16a13c0151afe76c054a75f7e7	LOGIN	\N	\N	{}	2026-12-18 19:10:07+05:30
211	DEFAULT	admin	2c4d10bc23bd6dee5fb4939eebfe748d4b91245adf88b4d53060af8b9d66ff38	LOGIN	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	{}	2026-12-18 19:10:07.011+05:30
212	DEFAULT	admin	fb0b8f4295536d6e29c9ef1fd6d89288b1b8bac04e64a0123186a8c039095073	LOGIN	\N	\N	{}	2026-12-18 19:12:16.913+05:30
213	DEFAULT	admin	85d4dea66d416e43aaa6428735671c0691ecf8d6a33e443f22bdcb236dc6c428	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 19:12:16.923+05:30
214	DEFAULT	admin	8fe5147f4ed789ca5f7efc94730f381359d21027abe9b820f93069d8a40b1459	LOGIN	\N	\N	{}	2026-12-18 19:13:13.087+05:30
215	DEFAULT	admin	df8d1573106292aaaf31f536331a5b3c7d94012c46fecec4edbcc5acfad3d2b0	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-18 19:13:13.097+05:30
216	DEFAULT	admin	fae9368c69b9fb723eee177c512e6cffb21dcc49fe6fc50ca45ab854facb41e4	LOGIN	\N	\N	{}	2026-12-19 00:44:48.71+05:30
217	DEFAULT	admin	e9a90e94f8b5e924122fb7b31a9672d69e212ca8069e3100f7a1cc73dbea1a8f	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36 Edg/159.0.0.0	{}	2026-12-19 00:44:48.73+05:30
218	DEFAULT	admin	20fbff59062bfc13209b863cfeb13f4e59a9a0c4477c2547578d54796cf377bc	LOGIN	\N	\N	{}	2026-12-19 02:10:49.766+05:30
219	DEFAULT	admin	abfa3d028a2fce7dbe2765901f6cf70f2ad70f99ef2da131dd84e8454b23e2d4	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36 Edg/159.0.0.0	{}	2026-12-19 02:10:49.78+05:30
220	DEFAULT	admin	1c637150c883dece56190ee3781b3e2247f039936b32152892b00d9c5ce88ab7	LOGIN	\N	\N	{}	2026-12-19 11:00:48.307+05:30
221	DEFAULT	admin	cfe7bf327605c704ad602c67aedf46509e86af77a849f11c6d72391d7b2349cf	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-19 11:00:48.32+05:30
222	DEFAULT	admin	cf4dc03203df2c40136d6b2d26e35c2da48990a30521e681c49b34f5727a73b4	LOGIN	\N	\N	{}	2026-12-19 13:02:56.5+05:30
223	DEFAULT	admin	ebf7486403866832974bf65ff59a05a7794dd37809dcba917c0502d3c13eb0fd	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-19 13:02:56.525+05:30
224	DEFAULT	admin	bf448614bb1543b421913e316efc57d9f4f4a010566b77b970c7f1a68fb3785a	LOGIN	\N	\N	{}	2026-12-19 18:12:18.107+05:30
225	DEFAULT	admin	754d2ca92a0f3e30c7bc8319ccaadaac514cad1b95ab6a78e23b540a549b6e06	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-19 18:12:18.122+05:30
226	DEFAULT	admin	b097703713dc30f000675793c0161b1ac124b074b54c9eb8d73f803277ca4644	LOGIN	\N	\N	{}	2026-12-21 10:24:02.82+05:30
227	DEFAULT	admin	fb4044d3ee5731916cfe8863ccc37a9ac1b5523c292117929e5ab44858a01784	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 10:24:02.853+05:30
228	DEFAULT	admin	4944af105695b51ec40f69680a2b6be044cc96b80fb02c518749ad60e8071255	LOGIN	\N	\N	{}	2026-12-21 10:45:07.73+05:30
229	DEFAULT	admin	01e63fb459dc363b55f92f3aa5241d49f4db290a5e042f59d8f3990d287715cd	LOGIN	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 10:45:07.743+05:30
233	DEFAULT	admin	8cd7e669b7fba6aca625cdf9ce28775b09d88bd09472925ac1c9488b4d8cd311	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:21:46.947607+05:30
234	DEFAULT	admin	8cd7e669b7fba6aca625cdf9ce28775b09d88bd09472925ac1c9488b4d8cd311	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:21:52.625564+05:30
235	DEFAULT	admin	ce63967cab321c41f8b8cc61da5cc540e45fd636a91663ffbc65840334635166	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:22:04.512075+05:30
236	DEFAULT	admin	ce63967cab321c41f8b8cc61da5cc540e45fd636a91663ffbc65840334635166	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:22:38.137376+05:30
237	DEFAULT	admin	a5abd2ab759b510ed49f7a3ce7f271212e0354c4dfaf5c3084cf0792ae84fe2b	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:23:55.438424+05:30
240	DEFAULT	admin	a5abd2ab759b510ed49f7a3ce7f271212e0354c4dfaf5c3084cf0792ae84fe2b	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:28:47.920335+05:30
241	DEFAULT	admin	25a99c2ef32165503751c0c5f2d87313cc5a6551529697175d42f11e5dc26d8a	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:28:58.80871+05:30
243	DEFAULT	admin	25a99c2ef32165503751c0c5f2d87313cc5a6551529697175d42f11e5dc26d8a	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:38:58.836622+05:30
250	DEFAULT	admin	aea6f3f4a4796e95a2271d0e37dc9b0f46c6efedcc7e1525d43cf4eda7db50a5	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:52:17.194611+05:30
245	DEFAULT	admin	16edf6016d94ae1ced9e1399701addfd8272c20e80fa4050a570854d12b9ab4a	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:40:40.660756+05:30
247	DEFAULT	admin	16edf6016d94ae1ced9e1399701addfd8272c20e80fa4050a570854d12b9ab4a	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:48:25.835906+05:30
253	DEFAULT	admin	d53bb999eda5fac5c0b56b0b7025adec083d20df763637876129a5271cdc1c79	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:55:45.63344+05:30
248	DEFAULT	admin	aea6f3f4a4796e95a2271d0e37dc9b0f46c6efedcc7e1525d43cf4eda7db50a5	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:48:57.532155+05:30
252	DEFAULT	admin	d53bb999eda5fac5c0b56b0b7025adec083d20df763637876129a5271cdc1c79	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:54:17.460522+05:30
255	DEFAULT	admin	a3358ffde800d34b62286439fae01e0accedf7e6c665a50a14811022f7c684b8	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 13:58:56.065834+05:30
257	DEFAULT	admin	a3358ffde800d34b62286439fae01e0accedf7e6c665a50a14811022f7c684b8	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 14:08:51.283094+05:30
258	DEFAULT	admin	65883f70bcbc6570276641e371a338c651c0db034e5a6bf4cf0ba703e3321612	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 14:09:51.99129+05:30
263	DEFAULT	admin	d2ad9666d19797eeb9c771350549483ede58035ca385df59b927c1fd6154b303	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 15:21:18.252012+05:30
265	DEFAULT	admin	d2ad9666d19797eeb9c771350549483ede58035ca385df59b927c1fd6154b303	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 15:32:44.441675+05:30
266	DEFAULT	admin	d9114c438b2843bc9dc7dd2609f85dea5aafa3b33a87dddf12f5fc0ea4884d83	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 15:32:54.949536+05:30
272	DEFAULT	admin	4931db8c34442659026ac3083b47279453a453ade67155a6eb1ea5ff059ecaab	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 17:03:22.681371+05:30
273	DEFAULT	admin	5eafe8516d80b4859ff24b183bdac7198e2695bc6aded9c6929c49099a5c7b68	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 17:51:55.413925+05:30
278	DEFAULT	admin	5eafe8516d80b4859ff24b183bdac7198e2695bc6aded9c6929c49099a5c7b68	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-21 18:49:35.426071+05:30
279	DEFAULT	admin	21922d7f37e32693df2b14ccad9644fbc53ed8a0a2d6c0c24a881b210e7dbc16	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-26 09:53:20.455076+05:30
280	DEFAULT	admin	56efce59a9f05e5ec2eb3bd4ea98e10846af503b880716eed6aa94b87fff8746	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-26 13:26:05.735899+05:30
281	DEFAULT	admin	df3f1162ef67cf2dfa94c418e303f463b424662b18677894827bc4bf88dad8be	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-26 14:11:50.34172+05:30
282	DEFAULT	admin	\N	LOGIN_FAILED	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 08:14:24.288536+05:30
283	DEFAULT	admin	\N	LOGIN_FAILED	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 08:14:48.759527+05:30
284	DEFAULT	admin	\N	LOGIN_FAILED	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 10:05:05.694373+05:30
285	DEFAULT	admin	\N	LOGIN_FAILED	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 10:05:09.034177+05:30
286	DEFAULT	admin	a7087a07734695763c3f63b49f63fcafecf96e444150931baa67f61d5e8811a9	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 10:05:14.781586+05:30
287	DEFAULT	admin	\N	LOGIN_FAILED	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 10:08:27.977302+05:30
288	DEFAULT	admin	02349a4d3d61b2817f103b9c74a98cac6f27cd388521329d2feb206f61a33f60	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 10:08:35.464792+05:30
289	DEFAULT	admin	02349a4d3d61b2817f103b9c74a98cac6f27cd388521329d2feb206f61a33f60	LOGOUT	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 11:09:56.518542+05:30
290	DEFAULT	admin	\N	LOGIN_FAILED	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 11:09:58.005505+05:30
291	DEFAULT	admin	5b607b545d925ac36afbfe41d6cef4485647134c0413d74e188b3ac3eaea296c	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 11:10:03.874757+05:30
292	DEFAULT	admin	\N	LOGIN_FAILED	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 12:15:15.69617+05:30
293	DEFAULT	admin	644aff94c86bb4b09afc51f8fe496b0a96c54e1f255418cad10ac2eb7fca746d	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 12:15:26.80514+05:30
294	DEFAULT	admin	265bb8f6183f39a500e180ccd78c9bda19eb237c4291d92efc807ace7fb6b54b	LOGIN	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	{}	2026-12-28 12:43:35.513462+05:30
\.


--
-- Data for Name: td_user_roles; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.td_user_roles (id, tenant_id, user_id, role_id, assigned_at) FROM stdin;
1	DEFAULT	55	1	2026-12-12 17:34:13.148486+05:30
2	DEFAULT	61	1	2026-12-18 19:08:00.491425+05:30
\.


--
-- Data for Name: td_user_session; Type: TABLE DATA; Schema: usr; Owner: postgres
--

COPY usr.td_user_session (id, session_hash, tenant_id, user_id, permission_version, department_scope, csrf_token, ip, user_agent, created_at, last_seen_at, idle_expires_at, absolute_expires_at, revoked_at) FROM stdin;
1	cb756c3205cd9899b0a454547434f88e07d8aa25fe280f6d53f5f7d4232bc0b0	DEFAULT	admin	1	[]	TWk2rm4zpoh35Crf_rI0BFNfMTE6mCSahCcx4yX1xss	\N	\N	2026-12-10 14:06:30.152131+05:30	2026-12-10 14:06:30.148+05:30	2026-12-10 14:31:30.148+05:30	2026-12-10 22:06:30.148+05:30	\N
122	787912cec44e30e7cb1f04358157468535e77963d1a021aa364b72a02b2364dc	DEFAULT	admin	1	[]	bJSbkp9rX5pUiBv_hLlXRkLbSovuiHzOraAUQ1og4Cw	\N	\N	2026-12-14 12:55:13.119905+05:30	2026-12-14 12:55:13.117+05:30	2026-12-14 13:20:13.117+05:30	2026-12-14 20:55:13.117+05:30	\N
2	7af0c419f2b571c9a015658c91e11d8d2fe0fdae07a42418520a43aec465af72	DEFAULT	admin	1	[]	uFhmmKqxchG2PEI2mPp9qHeZjLui7kYXDIzyvzPUgjw	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 14:06:30.181029+05:30	2026-12-10 14:08:39.297+05:30	2026-12-10 14:33:39.297+05:30	2026-12-10 22:06:30.18+05:30	\N
3	ab7660f07e1ba9b09c78573ac0c6f9f900cd70c19f4b3feb4222c35fd4930753	DEFAULT	admin	1	[]	nCrXC3hp_9jZkR7-lweRuI-QzDZ5JpiMOALXBwtOG2s	\N	\N	2026-12-10 14:52:32.746516+05:30	2026-12-10 14:52:32.739+05:30	2026-12-10 15:17:32.739+05:30	2026-12-10 22:52:32.739+05:30	\N
4	f6e741067b52105ff084034508dbeb279a23d9990fdc9a5caff909f69f4a1258	DEFAULT	admin	1	[]	jbxYrA_OrTcJCptiLbyLd4zPhcxF5NPseSa-CMI9OCs	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 14:52:32.768489+05:30	2026-12-10 14:52:32.766+05:30	2026-12-10 15:17:32.766+05:30	2026-12-10 22:52:32.766+05:30	\N
5	55f62ff6deb603d2f88ec287389b05f069c9e55463c12d49d83ae4cb5910c14b	DEFAULT	admin	1	[]	vo2o8mnLgniGb6Jp5O_QNoxnENZl36h1w0sE6dLXqBU	\N	\N	2026-12-10 16:40:08.600246+05:30	2026-12-10 16:40:08.593+05:30	2026-12-10 17:05:08.593+05:30	2026-12-11 00:40:08.593+05:30	\N
6	e4ea979a5c567eb05491418a276527c3704c52c0e14f7304470ba241f69e9c7a	DEFAULT	admin	1	[]	Lzh9xJ5aObuJoFuQ3HKEvSIZxAr_Vxh4kJvcUkuzN1E	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 16:40:08.62868+05:30	2026-12-10 16:40:08.627+05:30	2026-12-10 17:05:08.627+05:30	2026-12-11 00:40:08.627+05:30	\N
7	f9737eec753c80068d95b0b053b76ada1d22005a2f017676d1f66eeae372e116	DEFAULT	admin	1	[]	tJuv0XLEJIw-T_AIAuDa1bItm7ZdMuWCDVYL9gdkY9U	\N	\N	2026-12-10 16:40:24.239352+05:30	2026-12-10 16:40:24.236+05:30	2026-12-10 17:05:24.236+05:30	2026-12-11 00:40:24.236+05:30	\N
8	d55fce0dbed5e01c7befa9ce16557b45a3006087d2fb03b9843b602daf004578	DEFAULT	admin	1	[]	9RMcYXddeL8CJUYB1teKJR0SwlqmalQxFvYWQWB_vDY	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 16:40:24.257009+05:30	2026-12-10 16:40:24.255+05:30	2026-12-10 17:05:24.255+05:30	2026-12-11 00:40:24.255+05:30	\N
9	ce489ca0cee05d8447bf17e31131aad2d09a172fcd118d188e8fd956682f7052	DEFAULT	admin	1	[]	E9ph4C160Bc0cnT9mEqr4Dr0kbU5mPCozF5g8HS5m9M	\N	\N	2026-12-10 16:40:28.669798+05:30	2026-12-10 16:40:28.668+05:30	2026-12-10 17:05:28.668+05:30	2026-12-11 00:40:28.668+05:30	\N
10	0a6ee14421b4346241accc9869821c2f5f5c81011c816344808823aa2f461841	DEFAULT	admin	1	[]	lyCmdSxi0oaE7uidIL-9EXmmb5eMY_7TeerTqf6Fr-0	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 16:40:28.680444+05:30	2026-12-10 16:40:28.678+05:30	2026-12-10 17:05:28.678+05:30	2026-12-11 00:40:28.678+05:30	\N
11	9ee4f4abe22996739ea3eb91ad08b967fe08e7d26b71993d369b4d78123abeaf	DEFAULT	admin	1	[]	NkKAfJnTuwzMQZTaav4B0V0wtwk_WoK01tglQtuNs_s	\N	\N	2026-12-10 16:40:42.134194+05:30	2026-12-10 16:40:42.132+05:30	2026-12-10 17:05:42.132+05:30	2026-12-11 00:40:42.132+05:30	\N
12	d6740d37d5121b740fde1f84e994554bd598336be70517a0876ae5bdc85dfc02	DEFAULT	admin	1	[]	oTl4Pjw1V9d6pVjUE6N3Jmenh4PWfuzijj1GeiVhyJI	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 16:40:42.149342+05:30	2026-12-10 16:40:42.147+05:30	2026-12-10 17:05:42.147+05:30	2026-12-11 00:40:42.147+05:30	\N
13	5bcb9bb468574c52efc7d53741bdfcabe49d20ffde0776e15853fe1a630ade71	DEFAULT	admin	1	[]	Ec0w6MG64qI-RpPfuuvylulHDCE-b1823k0ETYVTzSc	\N	\N	2026-12-10 16:41:00.860277+05:30	2026-12-10 16:41:00.859+05:30	2026-12-10 17:06:00.859+05:30	2026-12-11 00:41:00.859+05:30	\N
14	c44a2a907959d11fca7ed65b271f1d5a2bcd85cef405b5e24d6270645176f85a	DEFAULT	admin	1	[]	4o65dFNl4yfPsghl3Wwv9SDg0l3Af2oYzcZxs7AnYWM	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 16:41:00.873395+05:30	2026-12-10 16:41:00.871+05:30	2026-12-10 17:06:00.871+05:30	2026-12-11 00:41:00.871+05:30	\N
15	7d7f4b8d4dbbb9c182dbedb176bd88f3e87f74e90c77b63d35b3bb75018fd378	DEFAULT	admin	1	[]	QoqJ81dzowtHLZFnHR0m2MSJJPgozMaHrKi9zWZ62o8	\N	\N	2026-12-10 16:41:17.497998+05:30	2026-12-10 16:41:17.495+05:30	2026-12-10 17:06:17.495+05:30	2026-12-11 00:41:17.495+05:30	\N
16	bf5962b0ce4dcb7f66f375550682715b8f4bcb15ba47946aeb5b4845e0ed550c	DEFAULT	admin	1	[]	RvZgQUW6WRgwuZtx6r8L8GbBuRBqumNrdFtOYRHNcNU	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 16:41:17.511768+05:30	2026-12-10 16:41:17.51+05:30	2026-12-10 17:06:17.51+05:30	2026-12-11 00:41:17.51+05:30	\N
17	868a712883b067abe03afb2fa08968a0feafe06417aa470eb5abc6bdf095e961	DEFAULT	admin	1	[]	mNP8kYYjgbyDPVZpcV12CBMiXErytRo2dK2xJA-BTiQ	\N	\N	2026-12-10 16:42:14.292669+05:30	2026-12-10 16:42:14.291+05:30	2026-12-10 17:07:14.291+05:30	2026-12-11 00:42:14.291+05:30	\N
18	f8c15b1f53b42e0b4912d1a1107663db4ba2b24f72bd26210e71e93aa651448b	DEFAULT	admin	1	[]	LHbKVj7frXqLIEaM85WvyhDu84-QbEhRttNr0hAJLI4	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 16:42:14.307526+05:30	2026-12-10 16:42:14.306+05:30	2026-12-10 17:07:14.306+05:30	2026-12-11 00:42:14.306+05:30	\N
19	1f25070f24f3931b7c899503e1298fa9193a9ce309513c6dd79e09e083b64849	DEFAULT	admin	1	[]	Ua3i-tKjSswWs0qR_JIOXL0fu688AhOpQ6at4hNpsIM	\N	\N	2026-12-10 16:42:37.718367+05:30	2026-12-10 16:42:37.717+05:30	2026-12-10 17:07:37.717+05:30	2026-12-11 00:42:37.717+05:30	\N
20	18083960e07819953f8961b2f0ae34ceeadc50b7b3759e602b6cddbe570e13ff	DEFAULT	admin	1	[]	pjX84wzqxYaQbHKlGkYlNF7i0hpgdhLtrivBjp04uUg	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 16:42:37.731982+05:30	2026-12-10 16:42:37.73+05:30	2026-12-10 17:07:37.73+05:30	2026-12-11 00:42:37.73+05:30	\N
21	09706af26221504efdeefd027d970a6850d54bd51f4ffea580a7536606e56a15	DEFAULT	admin	1	[]	6Yix7ckhc63i2Ij417rpm-xEqJl0BCARhM2D9ZfCcsQ	\N	\N	2026-12-10 16:42:59.686045+05:30	2026-12-10 16:42:59.684+05:30	2026-12-10 17:07:59.684+05:30	2026-12-11 00:42:59.684+05:30	\N
22	c832626b0dfa6b032b77693cb26f759f955fba0920711f8ffb6752e52674a050	DEFAULT	admin	1	[]	ncB4bxkMwoiQd-WeWXZib420BsACZUpR_RjLPT_XfC0	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 16:42:59.699338+05:30	2026-12-10 16:42:59.698+05:30	2026-12-10 17:07:59.698+05:30	2026-12-11 00:42:59.698+05:30	\N
23	25472d2762f06b1fffe6b930e23f567418160a7b2194008a47e917ca2fb7d82b	DEFAULT	admin	1	[]	grwkEuppRWoBrCnC3IQ2ACX5hFIS7PI0itmAw9YVQSs	\N	\N	2026-12-10 16:44:08.083061+05:30	2026-12-10 16:44:08.081+05:30	2026-12-10 17:09:08.081+05:30	2026-12-11 00:44:08.081+05:30	\N
24	859ed010ae067a29ce6aed7897b88567274decb770f1723bde463eed0c3e41cd	DEFAULT	admin	1	[]	si3li0zo_9g8Qd4SB2Enav3GrjAQTdPqomk2xyb5Eso	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 16:44:08.096635+05:30	2026-12-10 16:44:08.095+05:30	2026-12-10 17:09:08.095+05:30	2026-12-11 00:44:08.095+05:30	\N
25	7ec5d7de252575055b39bba91063d95c6aca432c92d81c46b3768ea3a97ca2b2	DEFAULT	admin	1	[]	abaYQpXTeqVoGPBHwVIeVeEKpA3vCxbeveAjGAJ-qMg	\N	\N	2026-12-10 16:44:39.335273+05:30	2026-12-10 16:44:39.334+05:30	2026-12-10 17:09:39.334+05:30	2026-12-11 00:44:39.334+05:30	\N
26	a438b01752c26fa40759383cb159e86672708ed4e7d042f435a6dccb44b11cee	DEFAULT	admin	1	[]	gf-Z7kxru81_nTiJrAicnkoWy070wNae0rx9quv9n_U	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 16:44:39.347509+05:30	2026-12-10 16:44:39.346+05:30	2026-12-10 17:09:39.346+05:30	2026-12-11 00:44:39.346+05:30	\N
27	5188aa748f9e69e0f538c49ce2803af93a318c9fe6ebfd3b4f81e81e387317c2	DEFAULT	admin	1	[]	XagBrOHqiHUVa1Og94ImJTwSxPcOdKw8GVVZDrAvzXI	\N	\N	2026-12-10 16:46:06.900126+05:30	2026-12-10 16:46:06.898+05:30	2026-12-10 17:11:06.898+05:30	2026-12-11 00:46:06.898+05:30	\N
128	c10aaf5f5ac4ad933bf8e72f02133c6fee41176890d3a46b746c18edf3c9896f	DEFAULT	admin	1	[]	EsZ2s22zS5-A3-XIxi3z5SQZ4ybzKUn3Ft4INgqxBG0	\N	\N	2026-12-14 16:09:56.649958+05:30	2026-12-14 16:09:56.644+05:30	2026-12-14 16:34:56.644+05:30	2026-12-15 00:09:56.644+05:30	\N
29	ff81dd6e742efae044b926b3263ebb65a7f75e2cf1585de888a7f6619bd27dd6	DEFAULT	admin	1	[]	rY8DTo4_eI4y95kJeupngayOe2USvRYRhg5kmyWBqjE	\N	\N	2026-12-10 16:48:25.914014+05:30	2026-12-10 16:48:25.912+05:30	2026-12-10 17:13:25.912+05:30	2026-12-11 00:48:25.912+05:30	\N
30	f0dea3956b91825edea62d7de76ba23e7a73a6e7216bd662211fd3c19537644c	DEFAULT	admin	1	[]	8-zJycIR5EYuymtPh1ONvXs3TSvlA4xVchh9RRhbhec	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 16:48:25.925578+05:30	2026-12-10 16:48:25.924+05:30	2026-12-10 17:13:25.924+05:30	2026-12-11 00:48:25.924+05:30	\N
31	0fe8e769bf686034b2f389c7f1554af7f0e2f9596ce1e5b11dc8ed6b4cb7ead8	DEFAULT	admin	1	[]	I7qNiXjhnGiTjUlalvfMdZ2ICxt7_Xet8kMcfNMfdQ0	\N	\N	2026-12-10 16:49:40.548959+05:30	2026-12-10 16:49:40.547+05:30	2026-12-10 17:14:40.547+05:30	2026-12-11 00:49:40.547+05:30	\N
32	4851ccbf9a492ee0b1ea42e8b1710bad84d425e4bfabf5c565dbd69cf4dcb181	DEFAULT	admin	1	[]	s0H71mjuTe-70bCr6mxwk3Gwq95m4DMfUg2hvnZiBWE	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 16:49:40.562227+05:30	2026-12-10 16:49:40.56+05:30	2026-12-10 17:14:40.56+05:30	2026-12-11 00:49:40.56+05:30	\N
33	7d9eedb05777f92a3c6e5b6f591c9d850ab9bc52d920f0af4779f7dc720ca733	DEFAULT	admin	1	[]	RXPuKH3D7aHrzWiexOciYaSZBLbfsrwAELtZmM-2ZGM	\N	\N	2026-12-10 16:49:46.372238+05:30	2026-12-10 16:49:46.37+05:30	2026-12-10 17:14:46.37+05:30	2026-12-11 00:49:46.37+05:30	\N
123	c32534d5835a701273d7c0be6b0833b3ca56718c18322c8f3d95cee1fa9e9724	DEFAULT	admin	1	[]	hUoT1uuYAQj1OfhS6uuPk5iE6eSoi_hWjKbV_1_w4oM	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-14 12:55:13.195975+05:30	2026-12-14 12:56:18.346+05:30	2026-12-14 13:21:18.346+05:30	2026-12-14 20:55:13.194+05:30	\N
28	18af2800f6d4a5d64796709bc45d0ff76ecdd704bdd4a8bc4837a64c387bf61c	DEFAULT	admin	1	[]	VVNjpzuYYDhM7Md7o3ir5Qux3F_4Gg0PwbXu437BiWc	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 16:46:06.91515+05:30	2026-12-10 16:50:27.115+05:30	2026-12-10 17:15:27.115+05:30	2026-12-11 00:46:06.913+05:30	\N
34	05a1b6bb3ba4b67dafb7288451c50990027960581bb33422b18e3750101313e1	DEFAULT	admin	1	[]	RMZzj2Ykz-8GtXSPnrwXHHH7iurff-BI7d6c2mCGmgA	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 16:49:46.379932+05:30	2026-12-10 16:52:30.64+05:30	2026-12-10 17:17:30.64+05:30	2026-12-11 00:49:46.378+05:30	\N
35	dd19336e7c62540c11984c69995529b53a0803e94382d4424d5aacc55eb295c8	DEFAULT	admin	1	[]	wDnYuYA4FBiDCKRk6S3tQ0RsXVG3InhmB-0ysibA970	\N	\N	2026-12-10 18:00:37.469057+05:30	2026-12-10 18:00:37.464+05:30	2026-12-10 18:25:37.464+05:30	2026-12-11 02:00:37.464+05:30	\N
36	57c4f82b151bb39022f5e4369f8263645e7f6c9f7e6d786e2efed56f8ab149e5	DEFAULT	admin	1	[]	z1Pm3NVNWNbufFXguOsrbeXlgyQGFx6VqPEjbRQiHn0	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 18:00:37.492678+05:30	2026-12-10 18:01:41.118+05:30	2026-12-10 18:26:41.118+05:30	2026-12-11 02:00:37.492+05:30	\N
37	ddffba8823dcd3ca49f5b10ed5c10ad6a86189975e461c366ca1d07ef1ae29ba	DEFAULT	admin	1	[]	lbCHhEBtvHgDIV-nGmDjGzkgvwjxvsX6UwvjNDug1Ok	\N	\N	2026-12-10 18:28:12.237544+05:30	2026-12-10 18:28:12.235+05:30	2026-12-10 18:53:12.235+05:30	2026-12-11 02:28:12.235+05:30	\N
130	db01e15ba5dac84206908da3acc4c53d128730e913461c379ae859cc4195afea	DEFAULT	admin	1	[]	damcasqjnz4mSFA3sHHsKOy259a_-PL4Jrs9Jvtv0JY	\N	\N	2026-12-14 16:21:38.602014+05:30	2026-12-14 16:21:38.6+05:30	2026-12-14 16:46:38.6+05:30	2026-12-15 00:21:38.6+05:30	\N
38	ed1678d60e4fa9c1f469c07d5a82f9a819bdb80e31a538b27861bdbcaa5327ec	DEFAULT	admin	1	[]	uVr1ovViCncxmC1tcMyaHY8DreI7W8WohF85nxB3IDg	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 18:28:12.25078+05:30	2026-12-10 18:29:57.493+05:30	2026-12-10 18:54:57.493+05:30	2026-12-11 02:28:12.249+05:30	\N
39	5d6c98dd8fcfc8b3e868355d7f4e13657c2ea511f733956da0cae2dd5d91b319	DEFAULT	admin	1	[]	ZwoDX1FK2Dlh2TfZRgWPlSD1iZO-uV2rLwUq6j891PM	\N	\N	2026-12-10 20:14:20.86891+05:30	2026-12-10 20:14:20.866+05:30	2026-12-10 20:39:20.866+05:30	2026-12-11 04:14:20.866+05:30	\N
40	bb314c19a56def3ba15e528274c666a19e2352d6df7668894006e309db844706	DEFAULT	admin	1	[]	PFt73VrwaR2p9BdRvlLdRieGa9CHcHxVgEMSrrLMIrQ	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 20:14:20.892776+05:30	2026-12-10 20:14:20.89+05:30	2026-12-10 20:39:20.89+05:30	2026-12-11 04:14:20.89+05:30	\N
41	c4d044d129874fbde90a1ce22b823e5f82362ce392735889269aa28a737445b3	DEFAULT	admin	1	[]	rsKRhhElEA6YNpg2Xwp5INRs3dvj0POH2ngWf0RTn80	\N	\N	2026-12-10 20:43:15.964371+05:30	2026-12-10 20:43:15.959+05:30	2026-12-10 21:08:15.959+05:30	2026-12-11 04:43:15.959+05:30	\N
42	346c7f309b56aaa80096fa1d686cbc9ddce8996690c67d8b88fb3246abe4721e	DEFAULT	admin	1	[]	dae-HJaoreeWr41o2w_PDdlZjacYhtqcX9bU-Zw1jsQ	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 20:43:15.985403+05:30	2026-12-10 20:43:15.984+05:30	2026-12-10 21:08:15.984+05:30	2026-12-11 04:43:15.984+05:30	\N
43	01ab1ef92ac2a6c5f014307895b5f655c194f21cb3c203fa4b72b3223ed3f241	DEFAULT	admin	1	[]	Ytk_ls5ZRPsD2cQts7bkzi4rD5X7gzdbLTvIhDdoDJY	\N	\N	2026-12-10 20:43:21.844178+05:30	2026-12-10 20:43:21.842+05:30	2026-12-10 21:08:21.842+05:30	2026-12-11 04:43:21.842+05:30	\N
44	43cd903da9edc8840ac3bce127ff8d1e4a3a7b64d92b6fe282607bd4ac750ed4	DEFAULT	admin	1	[]	Q6AEJfV8qyWXBlQPV0CTBZE0l6QBfp1ZOnn8BlsKyGc	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 20:43:21.852791+05:30	2026-12-10 20:43:21.85+05:30	2026-12-10 21:08:21.85+05:30	2026-12-11 04:43:21.85+05:30	\N
45	31370fee9c83d3918bcbcef9606385dc20686d5368e684751fbac214d9439efe	DEFAULT	admin	1	[]	5oA1v5oaNzcGMKzlLT5DYiHQlq6qlJT6MhAKRvaR7E0	\N	\N	2026-12-10 20:43:34.746154+05:30	2026-12-10 20:43:34.743+05:30	2026-12-10 21:08:34.743+05:30	2026-12-11 04:43:34.743+05:30	\N
131	d1f03c7ce9d59aaf7e42539f5bf5cc7a117a55441efd7fd680b5d6a11c48a2a3	DEFAULT	admin	1	[]	fO0oE5_XsC5Qqy8f1Y7a-d_XxWD8cqWDLSmMw2JR4WA	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 16:21:38.622944+05:30	2026-12-14 16:21:38.622+05:30	2026-12-14 16:46:38.622+05:30	2026-12-15 00:21:38.622+05:30	\N
46	a5a3a0176516c27f7f631243f1d257a2ba094adfba160bcceea62fcb179063e3	DEFAULT	admin	1	[]	73drYQwTyy-Ea3Po6mprx7vmn6Piy3rn6-MQN1-CJBw	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-10 20:43:34.762313+05:30	2026-12-10 20:47:46.229+05:30	2026-12-10 21:12:46.229+05:30	2026-12-11 04:43:34.761+05:30	\N
47	9386e78ff1f6787bf3647a57d91781d1d9b165277a11f560ca4fcc7266625c14	DEFAULT	admin	1	[]	OdVFevA0VtGXDLRv0m8yPY6cgX-M2qevpD4Jd9E7-Tw	\N	\N	2026-12-10 22:26:25.995391+05:30	2026-12-10 22:26:25.994+05:30	2026-12-10 22:51:25.994+05:30	2026-12-11 06:26:25.994+05:30	\N
48	eb93db08eacdf7e15bd0163082d56b341d613844068dfeb87bb95f5ab9106de9	DEFAULT	admin	1	[]	vHgOs1hydH6ZnexC3moq_eiLJT8w6FWk4HVhPbw6Y2U	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 22:26:26.006805+05:30	2026-12-10 22:26:26.005+05:30	2026-12-10 22:51:26.005+05:30	2026-12-11 06:26:26.005+05:30	\N
49	3e8ffc0ebdde76bdc832cd55d13410a22220c6574c8df38c5a6e9700d748174b	DEFAULT	admin	1	[]	nhtmAXqKzw7yejKyi36tXK8rYZuGp_NPpL8ryNk738Q	\N	\N	2026-12-10 23:17:58.066226+05:30	2026-12-10 23:17:58.064+05:30	2026-12-10 23:42:58.064+05:30	2026-12-11 07:17:58.064+05:30	\N
50	ae35223819a93e3d78833b3b379fafb7539b1f72d5688183f22adb9d3a8a1096	DEFAULT	admin	1	[]	K5kJuJXJDAIcI7EgqjYdiEqyBH0133BwXP-axry3SXM	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-10 23:17:58.08275+05:30	2026-12-10 23:18:59.167+05:30	2026-12-10 23:43:59.167+05:30	2026-12-11 07:17:58.081+05:30	\N
51	83b7658eea0a04ad9913d9b623be80397f27207f3e8f37ca871865bcd9b5539d	DEFAULT	admin	1	[]	wKmFtwxDfWkWVlFKoesBXOUEyDuFFQ5LsP84hDKWZOw	\N	\N	2026-12-11 10:50:58.02546+05:30	2026-12-11 10:50:58.024+05:30	2026-12-11 11:15:58.024+05:30	2026-12-11 18:50:58.024+05:30	\N
54	6a7f7ff3e98db7673e11aa3af0a962ab0e6a696d00b65a105847f44b953540dd	DEFAULT	admin	1	[]	3p2RvZJqAzldD-4O8E2Fy1MM7cyEGLLOqr6o1jIi8i8	\N	\N	2026-12-11 10:52:41.514178+05:30	2026-12-11 10:52:41.513+05:30	2026-12-11 11:17:41.513+05:30	2026-12-11 18:52:41.513+05:30	\N
55	697080976568fefa974cb86a879f0871f17f9c53c482a61fd956ee77ccf9f18d	DEFAULT	admin	1	[]	NZrhIyaBv_XYwkYuosOSPUfMFoSR8SJHwmCk5fi4K7E	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-11 10:52:41.523265+05:30	2026-12-11 11:04:49.785+05:30	2026-12-11 11:29:49.785+05:30	2026-12-11 18:52:41.522+05:30	\N
56	69fd63127810cefc9b8eec9bc615279d857f797699fb3bf07327289a2a08e782	DEFAULT	admin	1	[]	5FG5ABfUJX6OCANHo31QDTZk8NlOqI-0RV5O2c4rgx8	\N	\N	2026-12-11 11:06:19.589835+05:30	2026-12-11 11:06:19.587+05:30	2026-12-11 11:31:19.587+05:30	2026-12-11 19:06:19.587+05:30	\N
52	27d7437cef165a09decb5b01c1d095bbff61409154a3f2c7d6e494fe154ba4aa	DEFAULT	admin	1	[]	VpvbB_Y9Qm7vB7VifWuxEYdHsRdg6cJheLF91FV5icU	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-11 10:50:58.045363+05:30	2026-12-11 11:32:57.507+05:30	2026-12-11 11:57:57.507+05:30	2026-12-11 18:50:58.044+05:30	\N
53	241164f3560c6f847a02bf4c128b79f84e44ae6c7de0d388319a5daab5857708	DEFAULT	LSM1	1	[]	JDLkrL2fX1ep9B1lAyH_1zSVv4uNqiqxrhk2hmC7WQQ	\N	\N	2026-12-11 10:52:27.565171+05:30	2026-12-11 10:52:27.563+05:30	2026-12-11 11:17:27.563+05:30	2026-12-11 18:52:27.563+05:30	2026-12-12 17:34:13.183+05:30
57	e423b9757291094356f5ca8170d10b7b3c162e7dddf1d5491e9b4c00c7ed79c3	DEFAULT	admin	1	[]	6Ofz-SMfDXf3jByw-U05LkcSYifh8snHN4tbif0DofY	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-11 11:06:19.607366+05:30	2026-12-11 11:06:19.605+05:30	2026-12-11 11:31:19.605+05:30	2026-12-11 19:06:19.605+05:30	\N
58	7a2dbfa27837fd428005d66d524ead3ca3b1f12eb457d3619ab1aeedbbc7fedb	DEFAULT	admin	1	[]	9Y3HOnXPvBa1r8Yo_JwUlBld-bbfEr9EkfbavpEMbWk	\N	\N	2026-12-11 11:25:47.21045+05:30	2026-12-11 11:25:47.204+05:30	2026-12-11 11:50:47.204+05:30	2026-12-11 19:25:47.204+05:30	\N
124	20772a871b6dcc1a768ff915a271e8cd39a34929c78e0cc0dc2090fae6175d09	DEFAULT	admin	1	[]	1sECozorEdZmxpij80cYaeHpIvfwxHqp6uaQzmvy5r8	\N	\N	2026-12-14 13:24:59.082417+05:30	2026-12-14 13:24:59.08+05:30	2026-12-14 13:49:59.08+05:30	2026-12-14 21:24:59.08+05:30	\N
59	6bfc47004aa58b8d30bebc831031f4210b100951dcb4b4ce37e11c0deab9c0b8	DEFAULT	admin	1	[]	IfPHwNICddByY_sAPRfC7v5Lj2xCDNdighJgPHA0I3s	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-11 11:25:47.238164+05:30	2026-12-11 11:26:50.348+05:30	2026-12-11 11:51:50.348+05:30	2026-12-11 19:25:47.236+05:30	\N
60	3fef7892568b492cf5def463ca28bb4597f6a49a9d3a8ca6832aa2f4e64cd6ac	DEFAULT	admin	1	[]	qRqW2c7tEpEyYTi6na4b-7c5zMKwiuqSRAW3UV7gX2Q	\N	\N	2026-12-11 11:31:35.097996+05:30	2026-12-11 11:31:35.096+05:30	2026-12-11 11:56:35.096+05:30	2026-12-11 19:31:35.096+05:30	\N
61	0e6273f06ada2c13e2ddc80a490951e08a3e86f67c66b347742a25bdd718b484	DEFAULT	admin	1	[]	Rq7m33CmSmM-4dqDvrUW6r2C0FEYilUachJjfw7S-vg	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-11 11:31:35.112909+05:30	2026-12-11 11:31:35.112+05:30	2026-12-11 11:56:35.112+05:30	2026-12-11 19:31:35.112+05:30	\N
62	7c5fd7302590c527989da1ff437c90a64391fe1427e2c202bb57db52746b29be	DEFAULT	admin	1	[]	QgFHTKVQQAMQuCyJY81_-j--L0e5tVDJN2gGmVZHsuA	\N	\N	2026-12-11 13:20:51.586539+05:30	2026-12-11 13:20:51.584+05:30	2026-12-11 13:45:51.584+05:30	2026-12-11 21:20:51.584+05:30	\N
125	b084e1026c7d8883b304ac21f38b07c5b28ba7f688ead10dc5d49c34359cc1e2	DEFAULT	admin	1	[]	KnB8U0z84y1tg46S5w4AOQb672XvEOXG9xUY7_jEujM	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-14 13:24:59.10073+05:30	2026-12-14 13:24:59.099+05:30	2026-12-14 13:49:59.099+05:30	2026-12-14 21:24:59.099+05:30	\N
63	c0d456319765f29ddd7fdc6af1c55ab16df0cb036657c23998702e5f927b9dac	DEFAULT	admin	1	[]	DWSXBQ1W09BsoUlkAMOch7w1DE8UGTlH4FtmiqLFgqo	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-11 13:20:51.626086+05:30	2026-12-11 13:29:38.61+05:30	2026-12-11 13:54:38.61+05:30	2026-12-11 21:20:51.624+05:30	\N
64	07e6e70e577713b0e69345c1cc2bd888b402f14ec2a785bda43c805386163f0f	DEFAULT	admin	1	[]	nCkiEyQY6lkIFxatw7PdZXdJjiALPBUkyxy5wOoRPl0	\N	\N	2026-12-11 14:00:34.311431+05:30	2026-12-11 14:00:34.31+05:30	2026-12-11 14:25:34.31+05:30	2026-12-11 22:00:34.31+05:30	\N
66	6138e93dfe4a240d9bd149b9c83da3fc1d6b2f78dc4adf409533418163551dd3	DEFAULT	admin	1	[]	sNVjHAdBMnH0SeLTjtgtpVgeDdgs2rx7QeGDmhX_sJw	\N	\N	2026-12-11 14:02:34.836196+05:30	2026-12-11 14:02:34.835+05:30	2026-12-11 14:27:34.835+05:30	2026-12-11 22:02:34.835+05:30	\N
67	a7e3088c3e2fe43856529784ab7a2254f173cf96ce853411e5f2fdbaf8225d31	DEFAULT	admin	1	[]	E-TeU9pbEJthJ5ZJ8YhWWGbFwqPlWwU69V7rJHkbQEA	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-11 14:02:34.848578+05:30	2026-12-11 14:02:34.847+05:30	2026-12-11 14:27:34.847+05:30	2026-12-11 22:02:34.847+05:30	\N
65	74e645f4f31a43b4bc4856fb16d402ca083ae12d1cd836c53d6fc969bd102e65	DEFAULT	admin	1	[]	fDUUan1MsCVE_BUH7fjpUqDy7OQtX6ZEHOayTVY7OL4	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-11 14:00:34.327777+05:30	2026-12-11 14:05:44.874+05:30	2026-12-11 14:30:44.874+05:30	2026-12-11 22:00:34.326+05:30	\N
68	14005a57d61a414a62cc624bfcd3b02cea71eff9847dd5a77aac58093fdf987e	DEFAULT	admin	1	[]	z7DYEZtb-jXbq9k2Jv45ppnn1apycmG04UfqK2r7UO8	\N	\N	2026-12-11 18:17:18.610078+05:30	2026-12-11 18:17:18.608+05:30	2026-12-11 18:42:18.608+05:30	2026-12-12 02:17:18.608+05:30	\N
70	7a9666c37a2f8b352934918849a13f901fd20fab822b775ac50df27dacbce547	DEFAULT	admin	1	[]	S62dF-0WDHphzmu76qyZpxUJU_zt5z87G-XTLih-4NY	\N	\N	2026-12-11 18:18:50.851417+05:30	2026-12-11 18:18:50.849+05:30	2026-12-11 18:43:50.849+05:30	2026-12-12 02:18:50.849+05:30	\N
71	c68bd0dd47d69b0fafe8ebe3e6fbe106c90b7dac7fe601f2ae2c2d0c56e5ff78	DEFAULT	admin	1	[]	RhWOkv4bQ9bQgAGA-ofew_JaUCV2owWpiB-1woo1ohQ	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-11 18:18:50.862586+05:30	2026-12-11 18:20:16.595+05:30	2026-12-11 18:45:16.595+05:30	2026-12-12 02:18:50.861+05:30	\N
69	0e811435b1be4925cb1e0591441d3ce38dda2913e22cd7bc82e62f505128e0bf	DEFAULT	admin	1	[]	-XrG3BL93EsvaffallIETv3uJBHzDi_WSfp788UX6O0	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-11 18:17:18.684503+05:30	2026-12-11 18:32:49.307+05:30	2026-12-11 18:57:49.307+05:30	2026-12-12 02:17:18.683+05:30	\N
72	b1e98efb4aadb92280d4176e61945c5badb92ac44ba2af5c7538971c4749d35d	DEFAULT	admin	1	[]	hP972Q7_r_bgjLgUcvA2-zP7YnMZwK5SCaP843sHwc8	\N	\N	2026-12-11 19:08:51.437801+05:30	2026-12-11 19:08:51.437+05:30	2026-12-11 19:33:51.437+05:30	2026-12-12 03:08:51.437+05:30	\N
74	9f5c4b80cb4c72bac30cdcb24a180b2e2da54c716a33e91c4a6131b8fe68bfc2	DEFAULT	admin	1	[]	ZTOMJ-Ly8am2_VP3OXEB9CTn_zYRtWh-OAi8cG97dS4	\N	\N	2026-12-11 19:09:03.86318+05:30	2026-12-11 19:09:03.862+05:30	2026-12-11 19:34:03.862+05:30	2026-12-12 03:09:03.862+05:30	\N
73	e9ff76074fdf384d31e74c94f727c63857074a414fd9f6e73f64da7793fac913	DEFAULT	admin	1	[]	WlUdQDJY3oW9Cqge7FfvE0NA0xDikx4QoTmtNUciPYM	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-11 19:08:51.469908+05:30	2026-12-11 19:19:23.383+05:30	2026-12-11 19:44:23.383+05:30	2026-12-12 03:08:51.469+05:30	\N
75	b7f47a7157449b43e7056c75eddf4aa6caeafdf591c69c036ac1e83bec146eea	DEFAULT	admin	1	[]	bNJ8Q-S-meQ0Abm0v053PLl1MJzpvsOFJr9E8083y2Q	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-11 19:09:03.873598+05:30	2026-12-11 19:23:16.809+05:30	2026-12-11 19:48:16.809+05:30	2026-12-12 03:09:03.873+05:30	\N
76	143cd8013aec542bae58aa3f5a5e26716fbe311e855f4835365f5f5d815d507c	DEFAULT	admin	1	[]	CrVGov5Loh6hqfB-O1RZdvgk-qQJFpRKOU4Oxwe1uTI	\N	\N	2026-12-11 20:52:42.226714+05:30	2026-12-11 20:52:42.225+05:30	2026-12-11 21:17:42.225+05:30	2026-12-12 04:52:42.225+05:30	\N
77	66f73097cbdfbb9abdfe62def4188a86e0cae83447838a966878a76418cb0dc3	DEFAULT	admin	1	[]	pSX86jIRgoc6V08umx-EXZg84SY6XFU3HJA86216XgQ	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-11 20:52:42.244209+05:30	2026-12-11 20:52:42.242+05:30	2026-12-11 21:17:42.242+05:30	2026-12-12 04:52:42.242+05:30	\N
78	4ce0c3f257778bde59d19c7907190766e86dc60c72a58a469f71a096f7e8280a	DEFAULT	admin	1	[]	wl1Ri86TxPt3uBTkiS74D5_cgJikYKfjQqT6VcOU4pM	\N	\N	2026-12-12 10:56:42.109477+05:30	2026-12-12 10:56:42.108+05:30	2026-12-12 11:21:42.108+05:30	2026-12-12 18:56:42.108+05:30	\N
80	b79157118dd81a68f446348f18b8f0e5af865ff5df419283a5f9ee746414140c	DEFAULT	admin	1	[]	PRz5QpXcVkN1L5IEZFR7gEcOB1HxUdR1M7EpMZ_BGHM	\N	\N	2026-12-12 10:57:50.196583+05:30	2026-12-12 10:57:50.195+05:30	2026-12-12 11:22:50.195+05:30	2026-12-12 18:57:50.195+05:30	\N
81	224b3593d7db3d689e4bce4f5587169ab5751f5b24379d0c9e519c5afa34d0a6	DEFAULT	admin	1	[]	L_DwNfkjpcygg6QfysKd17ZpUC2o4WPvqYFi07NUODU	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 10:57:50.227405+05:30	2026-12-12 10:57:50.225+05:30	2026-12-12 11:22:50.225+05:30	2026-12-12 18:57:50.225+05:30	\N
79	5120a0e9d5deddf4a9a7fcfbfc351ae23bc50149ee538c9d230865dd8ecc5a51	DEFAULT	admin	1	[]	IrRzCCROHDLXyT5a-4wWfXmTX0Rs6h5AbbP9WfWAKu0	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 10:56:42.248443+05:30	2026-12-12 10:59:06.747+05:30	2026-12-12 11:24:06.747+05:30	2026-12-12 18:56:42.247+05:30	\N
82	3fb0d36a1b9eb6315af12c43d6501e066404e176cc8fd337c49fd983b514d358	DEFAULT	admin	1	[]	3zGNMFNYlIfJ4vEHqY1GmzsSHoRZAm2Of4DOtuiXGwk	\N	\N	2026-12-12 13:05:28.486347+05:30	2026-12-12 13:05:28.484+05:30	2026-12-12 13:30:28.484+05:30	2026-12-12 21:05:28.484+05:30	\N
84	1d6365a50755b606ca31947fef90ead208986c026ee404e0d0744480b113e539	DEFAULT	admin	1	[]	ySbaeZvut0Hp04bBr_8ZrN8X2OuTMNBSxNnzJeb_1-E	\N	\N	2026-12-12 13:21:26.164599+05:30	2026-12-12 13:21:26.162+05:30	2026-12-12 13:46:26.162+05:30	2026-12-12 21:21:26.162+05:30	\N
83	97cb41de01ed99a6fc13d2fd08d8bd61d42ba0e9c6fd1b6253d385409fc2be9e	DEFAULT	admin	1	[]	HtMWrS9xRWMTfVI1hb4cPKtFLf3thTVdQMXIx4VdjSc	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-12 13:05:28.520607+05:30	2026-12-12 14:04:54.428+05:30	2026-12-12 14:29:54.428+05:30	2026-12-12 21:05:28.518+05:30	\N
85	2936e94cf83ca10ed569d788c373c23ee5fbf205dff7ea508064e2c89f94ae3e	DEFAULT	admin	1	[]	gNL5YVRRZD3dTE8zf-r0eYNyKWPp-YC9Rke1Rb8Klmo	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 13:21:26.177778+05:30	2026-12-12 13:24:04.774+05:30	2026-12-12 13:49:04.774+05:30	2026-12-12 21:21:26.176+05:30	\N
86	5e22dc1ee4cdada926363d85af4afd975f9c139e91507a2264e02a73b680820c	DEFAULT	admin	1	[]	X6CXoMD9S9xpYBg2FjOyVzk7lulphbsyX_RIILtU6Es	\N	\N	2026-12-12 13:24:35.831724+05:30	2026-12-12 13:24:35.831+05:30	2026-12-12 13:49:35.831+05:30	2026-12-12 21:24:35.831+05:30	\N
87	7d27e20fccaefd3f6f477e15b6bfa3e628f070ee574f9a5ea51ee0c0c0e68580	DEFAULT	admin	1	[]	5gP7Af1srCgO78j3v_jjiev4_7RokvPWgU-IRSO6AVA	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 13:24:35.844798+05:30	2026-12-12 13:25:52.101+05:30	2026-12-12 13:50:52.101+05:30	2026-12-12 21:24:35.843+05:30	\N
88	2c0b51f04a5156a327842f503a576c9e8d65dbbd1d64627ab138b4ca2f215877	DEFAULT	admin	1	[]	Z6fBA1LywIKCvWYIjCR_gPFfBz7yFs6EsfsxIPSWfWU	\N	\N	2026-12-12 15:30:55.042273+05:30	2026-12-12 15:30:55.041+05:30	2026-12-12 15:55:55.041+05:30	2026-12-12 23:30:55.041+05:30	\N
89	35c0506fbb5dc781f91fb590688d5a56f7f48edc59c352bcababec0406b915e6	DEFAULT	admin	1	[]	qxaNwLmNQMUA8fd53QR-HE8TkHHLyE95D8-jKDSfoyw	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 15:30:55.067935+05:30	2026-12-12 15:32:51.842+05:30	2026-12-12 15:57:51.842+05:30	2026-12-12 23:30:55.066+05:30	\N
90	44f9b04b7d1e73c1e3ebeecbb36dc3a69decd8902c84f79017353ec26520a389	DEFAULT	admin	1	[]	mtmPHYoddsnlDitWXyxG4zOaevAadtUzg3y0cKLQkd0	\N	\N	2026-12-12 15:39:34.649292+05:30	2026-12-12 15:39:34.644+05:30	2026-12-12 16:04:34.644+05:30	2026-12-12 23:39:34.644+05:30	\N
92	8955be3635fcd1528eecd0173bfce11d97973b3aefb61f8f26c7f8a738968b49	DEFAULT	admin	1	[]	YK_J2HDU4ndU-n-vueZlfzytsEZQD-BpichRG5mfFgY	\N	\N	2026-12-12 15:48:24.777376+05:30	2026-12-12 15:48:24.775+05:30	2026-12-12 16:13:24.775+05:30	2026-12-12 23:48:24.775+05:30	\N
93	e1ef18dc84b92661555fd2904819e403cd11d9614356d126511be4804874d64e	DEFAULT	admin	1	[]	KDDnBYPDgsCWAwALlU5C6VqALYNAmE2P3EdfQquR6Qs	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 15:48:24.795231+05:30	2026-12-12 15:48:24.793+05:30	2026-12-12 16:13:24.793+05:30	2026-12-12 23:48:24.793+05:30	\N
94	f97aef9ab23b0fbc62d165a562bb7d8e9f3e30deedf7a5c6dbb6657155d12e98	DEFAULT	admin	1	[]	AZd5pwMmaP7-7XflFWzd49k8ENRxmWI2yVjxzB-HKWk	\N	\N	2026-12-12 15:49:57.381942+05:30	2026-12-12 15:49:57.38+05:30	2026-12-12 16:14:57.38+05:30	2026-12-12 23:49:57.38+05:30	\N
95	012f0ae9bd422fdfb15b7b255f47f6977fc687e653c44cef89ca768d31f8baf2	DEFAULT	admin	1	[]	RNohiique_FeW3sTUgLVj_azBxXjg5hxlP6Qsd2yu5U	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-12 15:49:57.3989+05:30	2026-12-12 16:03:36.537+05:30	2026-12-12 16:28:36.537+05:30	2026-12-12 23:49:57.397+05:30	\N
91	94ed70fb51b5e8a9ba5b16016e88ac2f7d559c00ec422952bafa594bc90b81a0	DEFAULT	admin	1	[]	NnFAEKvASX4p53NHnEneH6SPtT4i-uP86j9OuvbKRC8	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 15:39:34.672998+05:30	2026-12-12 16:15:49.522+05:30	2026-12-12 16:40:49.522+05:30	2026-12-12 23:39:34.671+05:30	\N
96	e1aaa4e1588bb903227b2f04a647141dd9b585593065d7cd0be9005753c10e2e	DEFAULT	admin	1	[]	aQFWCeMP2wJUeI1pOjxcha785NFcy37jvl01qcuQX9Y	\N	\N	2026-12-12 17:03:11.171777+05:30	2026-12-12 17:03:11.17+05:30	2026-12-12 17:28:11.17+05:30	2026-12-13 01:03:11.17+05:30	\N
97	3505da4437b433aafc11c99ff4a502da8d557923465b5bca05b0aea6eb8fc8e3	DEFAULT	admin	1	[]	fklYJ1N2OWFBm8zDEEFfdJkSzECSeTaHiWGcjCC4XbY	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-12 17:03:11.195964+05:30	2026-12-12 17:12:34.72+05:30	2026-12-12 17:37:34.72+05:30	2026-12-13 01:03:11.195+05:30	\N
99	7431b0ed5a6775789c1a22a4c5c3ed44406d13ab1d4001696501f4617b607621	DEFAULT	admin	1	[]	zI0J8K_373R2W7-vTybrhaDvmPyW3LUi93cxbUwan1k	\N	\N	2026-12-12 17:27:12.474733+05:30	2026-12-12 17:27:12.473+05:30	2026-12-12 17:52:12.473+05:30	2026-12-13 01:27:12.473+05:30	\N
100	6f70fbcdaec4d4cce407c4f96e263e578c07f5fa9057004e0f42130d97059f4a	DEFAULT	admin	1	[]	ffbh0W_ac2M-VDKV9F_uBHrvLrUmZXYUAhsu8CuCT8Q	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 17:27:12.482744+05:30	2026-12-12 17:27:12.481+05:30	2026-12-12 17:52:12.481+05:30	2026-12-13 01:27:12.481+05:30	\N
102	b808a14f341f18fd84193d6ef52df5ecf75ae3e3f351ff8e74f4862659110037	DEFAULT	admin	1	[]	uR-PRsZScPjwtxlK4X4gEWIfiQlzkO-V5d-MpgmBhOU	\N	\N	2026-12-12 17:28:43.241664+05:30	2026-12-12 17:28:43.24+05:30	2026-12-12 17:53:43.24+05:30	2026-12-13 01:28:43.24+05:30	\N
103	fb64dc8ae01260d2eb7ba2158e90fa46162217227a070844c7b157670a2cc61a	DEFAULT	admin	1	[]	eIXIt96HZ6ICL44uo1d7De2zR-0IajCf05Z1GAwtDuA	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 17:28:43.255993+05:30	2026-12-12 17:33:47.302+05:30	2026-12-12 17:58:47.302+05:30	2026-12-13 01:28:43.254+05:30	\N
98	cd60bdebef360a18f1aaac196eea2cf05d1a2805d5e670596c1c2a2f3a16c7b5	DEFAULT	LSM1	1	[]	g5YwNY_N7bBxGmx9L8Qr_rYTyNNrn9JhB5lUtXpjDKs	\N	\N	2026-12-12 17:27:00.952061+05:30	2026-12-12 17:27:00.951+05:30	2026-12-12 17:52:00.951+05:30	2026-12-13 01:27:00.951+05:30	2026-12-12 17:34:13.183+05:30
101	fc86b7317f52cdefc5a4a9601e070cec0878eb62e3a468110da54f6ff753183f	DEFAULT	LSM1	1	[]	iSfTmygK5tplBYX0cp0YTKWaNYgzlc9tDa3LO_GRx1Y	\N	\N	2026-12-12 17:28:31.976944+05:30	2026-12-12 17:28:31.974+05:30	2026-12-12 17:53:31.974+05:30	2026-12-13 01:28:31.974+05:30	2026-12-12 17:34:13.183+05:30
104	0dc8c05614b87542562910e3cd12d7bd111da14d47b9699bf046f2467f2716ef	DEFAULT	LSM1	2	[]	A0RuTiu3n4r2xLzC-RRszwaY6QtH_0D97nXHpL16Ww0	\N	\N	2026-12-12 17:34:53.833081+05:30	2026-12-12 17:34:53.831+05:30	2026-12-12 17:59:53.831+05:30	2026-12-13 01:34:53.831+05:30	\N
105	34ab7d11611089cde5e64a30648a855a76bf22ef71bd5509e980464434a87e63	DEFAULT	LSM1	2	[]	8Cl9e65BZwfFOw2T2XLC7MZVeyZ3nVuztd9QfCth6fY	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 17:34:53.857492+05:30	2026-12-12 17:34:53.855+05:30	2026-12-12 17:59:53.855+05:30	2026-12-13 01:34:53.855+05:30	\N
106	050f8e48787153e9147966cc509aca9e149cf0376299e7b24f7a44c35c993452	DEFAULT	LSM1	2	[]	eBJtmyuLna0BU18k8L3-m99qVHTRkVcbG8iLNu0UtB4	\N	\N	2026-12-12 17:35:18.975283+05:30	2026-12-12 17:35:18.972+05:30	2026-12-12 18:00:18.972+05:30	2026-12-13 01:35:18.972+05:30	\N
107	95eb876c6e78b2bc403ea50e9d48739a7217776cb7d615c3933d1333656db43c	DEFAULT	LSM1	2	[]	WIVq4nuxRZ0n3KF4lfq1hwZJRKsgbXuTHORvZGtx_XQ	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 17:35:18.9856+05:30	2026-12-12 17:35:18.983+05:30	2026-12-12 18:00:18.983+05:30	2026-12-13 01:35:18.983+05:30	\N
108	298a09408e0bd8191082a144770c277788c52de491af98e8c35a0f423349aa40	DEFAULT	admin	1	[]	LFD86Pv-WRbYu9uINvZQVuLkxGL8nhAkUHmgqt54W5M	\N	\N	2026-12-12 17:35:28.078318+05:30	2026-12-12 17:35:28.076+05:30	2026-12-12 18:00:28.076+05:30	2026-12-13 01:35:28.076+05:30	\N
109	ed5443f3c2949fa16d0a413cd0dba14788d87fa7e3214c2f14d9cc2525ad2c91	DEFAULT	admin	1	[]	FlVgg_6s1Dc_wNwSP_JM595IIhexwtKhqxubzdESG7o	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 17:35:28.087338+05:30	2026-12-12 17:35:28.085+05:30	2026-12-12 18:00:28.085+05:30	2026-12-13 01:35:28.085+05:30	\N
110	a8af9877ac9735facd634e723d615f9135cb90277c23814dd0cd395843ba5eee	DEFAULT	LSM1	2	[]	E4K7kU0fnmgU8hu3DdGzZc4CT67v3OGebnJnui_KRXY	\N	\N	2026-12-12 17:35:54.804895+05:30	2026-12-12 17:35:54.803+05:30	2026-12-12 18:00:54.803+05:30	2026-12-13 01:35:54.803+05:30	\N
111	34d4e0f30988cdb7b1767620a841fdd2cf977ac7281547e923bb8118af8466d9	DEFAULT	LSM1	2	[]	qdhb1GUUwcXnkyK_fTvCyQpfI_u1qzGt2b_doZli9jo	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-12 17:35:54.828487+05:30	2026-12-12 17:35:54.827+05:30	2026-12-12 18:00:54.827+05:30	2026-12-13 01:35:54.827+05:30	\N
112	b064cfeb05b4849fcfb04f268864c79db2e4ca7e898b2f659018414fa7b38d2a	DEFAULT	admin	1	[]	M_TMiV8tkKT5-8sIUe-Q4rQVyvqJnBX0MIr0FiuB0bY	\N	\N	2026-12-14 11:13:58.22061+05:30	2026-12-14 11:13:58.218+05:30	2026-12-14 11:38:58.218+05:30	2026-12-14 19:13:58.218+05:30	\N
113	3e53e00635fcfbde8b2ebdbd5e462d3bdaf82fecef758ca6defec70f6f980881	DEFAULT	admin	1	[]	qAIl72hNrEp-EbzNrMuh7fMe0PXRQLQzYOhkyKoh5cs	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 11:13:58.263536+05:30	2026-12-14 11:31:47.338+05:30	2026-12-14 11:56:47.338+05:30	2026-12-14 19:13:58.262+05:30	\N
114	7a929c33f2e292e72c51a47d7fcf87da1e1862b8586b20661dcf5c4264cff6d5	DEFAULT	LSM1	2	[]	HtddEcJUbZui17GypFTKRzvFaXJlrGOLw_trVZPhsr4	\N	\N	2026-12-14 11:32:24.894538+05:30	2026-12-14 11:32:24.894+05:30	2026-12-14 11:57:24.894+05:30	2026-12-14 19:32:24.894+05:30	\N
115	1837129f5479a16368d11cf525c66aa58bfa56d84be797beac8f18bff7afb032	DEFAULT	LSM1	2	[]	_l5r-CyJNg0RniUM9dfQpmHLmNjmEoHC9KdC0WjQIk4	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 11:32:24.925383+05:30	2026-12-14 11:32:24.924+05:30	2026-12-14 11:57:24.924+05:30	2026-12-14 19:32:24.924+05:30	\N
116	5d47fa7ae090f50ff58091ad18bab4fde0cd1fb6c860711b201e0e1d9e674d50	DEFAULT	LSM1	2	[]	e4EIuC4dyz3irOyMk0v2HaahHzxsO8kC20q6SMU4czY	\N	\N	2026-12-14 11:32:58.785763+05:30	2026-12-14 11:32:58.784+05:30	2026-12-14 11:57:58.784+05:30	2026-12-14 19:32:58.784+05:30	\N
117	27511860a5e42d80d323efe4c7f6d6d61d7d21c21abcf678df7b4d222364009e	DEFAULT	LSM1	2	[]	W6_J397938S52d4priCsRcqSZrZOALu3yfOG0OvefOQ	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 11:32:58.810838+05:30	2026-12-14 11:32:58.809+05:30	2026-12-14 11:57:58.809+05:30	2026-12-14 19:32:58.809+05:30	\N
118	a5a21f9242ced836a53a56aacdfa0a7a11027c9c200fc02876344159addafc53	DEFAULT	admin	1	[]	qpEK-40lw_6pjZIDDNqYkekzB7JylfnVoS8Bi3K4Iu8	\N	\N	2026-12-14 11:33:13.645621+05:30	2026-12-14 11:33:13.644+05:30	2026-12-14 11:58:13.644+05:30	2026-12-14 19:33:13.644+05:30	\N
119	5f329433764b8dd3e23a6da4f1c2217d9d2e96b49756ae50bb9c6baf6f20930b	DEFAULT	admin	1	[]	47EmrtTBFNE5enjE9DupylC9uLsJGeZGU0iQTcfAazM	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 11:33:13.658734+05:30	2026-12-14 11:33:13.658+05:30	2026-12-14 11:58:13.658+05:30	2026-12-14 19:33:13.658+05:30	\N
120	a9bfc5ff616c6bb772e55ae8913da93cc045277733ee18cb48e7259bda76f9f8	DEFAULT	admin	1	[]	Rrwr6USZk2GYTCHBdinsbYDNkt54W2K3_-Cz8-MJyV8	\N	\N	2026-12-14 11:59:37.54304+05:30	2026-12-14 11:59:37.541+05:30	2026-12-14 12:24:37.541+05:30	2026-12-14 19:59:37.541+05:30	\N
126	c1e97c607c8e12ddf6ef39d47fa293bfb4bbd2fc2df3051cbd0a0ce70d792487	DEFAULT	admin	1	[]	_mBfe9lJgSe_lppCpr4TKF47c4G2LlnIJbvzFkktqUc	\N	\N	2026-12-14 14:09:57.474487+05:30	2026-12-14 14:09:57.473+05:30	2026-12-14 14:34:57.473+05:30	2026-12-14 22:09:57.473+05:30	\N
121	9d06aa4627d71f0ef3d783388ebce74aa586493d18bfd24b28a6ee4ebc5fed87	DEFAULT	admin	1	[]	xGf1gDIlQot6lVnJ52NRVHbVwSMhknP_sOS9d7jMObI	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 11:59:37.568436+05:30	2026-12-14 12:04:12.648+05:30	2026-12-14 12:29:12.648+05:30	2026-12-14 19:59:37.567+05:30	\N
127	78e77bb75a204579a00e3c0249a077a4dfa138b7fb164078701df8066b4d401d	DEFAULT	admin	1	[]	XxeEdwvCb5gU2dISR1N_IWAgvZMl1mg1Sapi7lvdxZo	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 14:09:57.493096+05:30	2026-12-14 15:28:33.381+05:30	2026-12-14 15:53:33.381+05:30	2026-12-14 22:09:57.491+05:30	\N
132	13d02fa64f35e4769b41109d828513b89e77aca17f3c3d6b5855979c6ad2ba57	DEFAULT	admin	1	[]	B2Ebl45GgFXTsMgGIKjCNIHyTycfzfhttSS-fD1cDno	\N	\N	2026-12-14 16:38:45.047421+05:30	2026-12-14 16:38:45.045+05:30	2026-12-14 17:03:45.045+05:30	2026-12-15 00:38:45.045+05:30	\N
129	8e3e84b6bbc43c83fcdfdff239fb98876b1a34355f3f413c37bbc0799f3caeb8	DEFAULT	admin	1	[]	rmKWgcIV9VSrRz90_uPSQH9ui4T_bmbudHo7_fJAil4	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 16:09:56.708546+05:30	2026-12-14 16:51:12.208+05:30	2026-12-14 17:16:12.208+05:30	2026-12-15 00:09:56.707+05:30	\N
134	c18bfe447e0b85e4ca86223466ab0e37e75efad17cec2cf368f14af5451384c2	DEFAULT	admin	1	[]	YAbnHTddarsgSn7mJn15qtVu80-UWoaYkisSQTMRnns	\N	\N	2026-12-14 17:16:54.944023+05:30	2026-12-14 17:16:54.942+05:30	2026-12-14 17:41:54.942+05:30	2026-12-15 01:16:54.942+05:30	\N
136	223d7f3e5668f45012c0eb532bc0e221ffb1507ef8293aa7e499742b3381f860	DEFAULT	admin	1	[]	0HCsh9_xWTEjj7tJlufGGIO_dyqowb4gmksU2aju6H0	\N	\N	2026-12-14 17:18:19.418399+05:30	2026-12-14 17:18:19.416+05:30	2026-12-14 17:43:19.416+05:30	2026-12-15 01:18:19.416+05:30	\N
137	9be7d462b60292c059a72ad8923d65570bcc6466820323d4bae096ff7375a92c	DEFAULT	admin	1	[]	UbjaK5Hd1wNF7uPL1B7OQP_qIgMTE0Ej_dJqJWvF3EA	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 17:18:19.433243+05:30	2026-12-14 17:18:19.432+05:30	2026-12-14 17:43:19.432+05:30	2026-12-15 01:18:19.432+05:30	\N
133	4305509eff6924643f22cf11a3c7211a73a050417fe6cae1f45030772138bb93	DEFAULT	admin	1	[]	HNtQa5yqqE_Udbw84I8UKEVrQ_aUidquCMr_vgnoPYg	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-14 16:38:45.070476+05:30	2026-12-14 17:48:43.68+05:30	2026-12-14 18:13:43.68+05:30	2026-12-15 00:38:45.07+05:30	\N
135	1f45960d593ef1731460b6eb5f8de139e2d913024738f0908d62673021d5499c	DEFAULT	admin	1	[]	oUMwEdKJgJvwgtEkbS5AE2dy4ZBjrVl69TuB67NQZPw	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-14 17:16:54.964524+05:30	2026-12-14 18:06:23.969+05:30	2026-12-14 18:31:23.969+05:30	2026-12-15 01:16:54.962+05:30	\N
138	8c1e56ea5fe7e83d20bc0eae4d7ac83b2fcf11da5c26bf2bf33a0a306762e8c5	DEFAULT	admin	1	[]	AWihYgl2r-ckwPIMvbdGCHbsYMGZWi1XawwsmEe-yHQ	\N	\N	2026-12-14 20:25:28.092035+05:30	2026-12-14 20:25:28.09+05:30	2026-12-14 20:50:28.09+05:30	2026-12-15 04:25:28.09+05:30	\N
139	c0fa5f807236f95216d4a69fc22f701c94768988155fafffd4d378b4cd14d20e	DEFAULT	admin	1	[]	UGF6HrZB-JPy3x1KL0BZ4xYdylN2DgF6dM9qfZknRZo	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-14 20:25:28.128253+05:30	2026-12-14 20:40:02.043+05:30	2026-12-14 21:05:02.043+05:30	2026-12-15 04:25:28.128+05:30	\N
140	51469bd1608f83e490b1cce44cf69493f0707005a66b27dc16416219dc11888b	DEFAULT	admin	1	[]	XcnbahMquEWi9CAzLL8fSuqPox_M25NoXZHUITqAKvs	\N	\N	2026-12-14 21:54:36.514448+05:30	2026-12-14 21:54:36.513+05:30	2026-12-14 22:19:36.513+05:30	2026-12-15 05:54:36.513+05:30	\N
141	826ae376e23d281d9539e425d1c7ec41ec5b7641539d8611cabfad0c315fb09b	DEFAULT	admin	1	[]	32GxIZ0SuPzlTtk-J2AoEvXs1U71E9rgiJRuQhGkYHE	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-14 21:54:36.53721+05:30	2026-12-14 21:54:36.535+05:30	2026-12-14 22:19:36.535+05:30	2026-12-15 05:54:36.535+05:30	\N
142	a524c86f85b4d1aabd2b025a749f883379b943d6ff169c2b07b24a2207bf5590	DEFAULT	admin	1	[]	Rr9jwgLV6fKHp-Jm_l1sT0CI94uHfDlr4ipe8VWTrKs	\N	\N	2026-12-15 10:47:48.536795+05:30	2026-12-15 10:47:48.535+05:30	2026-12-15 11:12:48.535+05:30	2026-12-15 18:47:48.535+05:30	\N
143	e0d30e1a5cd18b78fd803584b20fd973221b7b1bc29f4f1d8f9b782bbae53296	DEFAULT	admin	1	[]	oUaqu1i0CbYMxm_gn9TXcJQfkqTLyslnDLlcHq3Fy1E	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-15 10:47:48.559151+05:30	2026-12-15 10:49:07.462+05:30	2026-12-15 11:14:07.462+05:30	2026-12-15 18:47:48.557+05:30	\N
144	08a81c6e24a83bbc10126ac4120cd79f06514b67e7f3e7ef8fe1b9a6276dc829	DEFAULT	LSM1	2	[]	jXW_B7qfF6YBQa2zXVeCD4WtkUeLFxIEv_cwbeOADb8	\N	\N	2026-12-15 10:55:01.630285+05:30	2026-12-15 10:55:01.629+05:30	2026-12-15 11:20:01.629+05:30	2026-12-15 18:55:01.629+05:30	\N
145	8f7314b1251873e160415681f41ed77b74c553f2ab5aed85b29c66addd1762f8	DEFAULT	LSM1	2	[]	Jn69Iukg5WXf8JiQIKu0r6wgdmJ4l7t2ITHTVgLFkt4	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-15 10:55:01.672461+05:30	2026-12-15 10:55:01.671+05:30	2026-12-15 11:20:01.671+05:30	2026-12-15 18:55:01.671+05:30	\N
146	581dd5734338a3b54c35ceb3cced16159ede7969631477c9d70d0adf8e024424	DEFAULT	admin	1	[]	T3TdWDKPW7ZhhBgm6aDsepc4UhAY83S44lyCqt3Hj38	\N	\N	2026-12-15 10:58:22.138542+05:30	2026-12-15 10:58:22.137+05:30	2026-12-15 11:23:22.137+05:30	2026-12-15 18:58:22.137+05:30	\N
147	390d6238c3abfdc420a185493ddb55372e9ee4d9ab3effe70715ed1effb7a5ae	DEFAULT	admin	1	[]	jOpCB8I_M6mpnxG5biGiDqOLwc_pz5le6Bl5tJiguqE	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-15 10:58:22.151337+05:30	2026-12-15 11:16:03.614+05:30	2026-12-15 11:41:03.614+05:30	2026-12-15 18:58:22.15+05:30	\N
148	50dc1e19a73211c1a2a8be8dd32a32d3fc7696df84df49c07f9df2cc97243e8f	DEFAULT	admin	1	[]	PZ2ECg7iLU23J_e0g8FIs3GezAmVqMiXrB3VE-XrzHs	\N	\N	2026-12-15 15:13:25.266906+05:30	2026-12-15 15:13:25.26+05:30	2026-12-15 15:38:25.26+05:30	2026-12-15 23:13:25.26+05:30	\N
149	eedef3b51a455e6e68c7d9d7560db3fcf53a577d56dd885de46477c20c353125	DEFAULT	admin	1	[]	0AoIyb8o4U1TJPVSHQZS4hgqAPNpJJKp-WxOdak2hGg	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-15 15:13:25.320179+05:30	2026-12-15 15:13:25.318+05:30	2026-12-15 15:38:25.318+05:30	2026-12-15 23:13:25.318+05:30	\N
150	7b5538a61ef0846207b31f8b49a551bb530ec12eef04ac03a12c1f78d0f865dd	DEFAULT	admin	1	[]	GmZrvJu6i6SCu20NpcGFY50NwwDTmpoLVgXe37it5gc	\N	\N	2026-12-15 18:57:12.130515+05:30	2026-12-15 18:57:12.128+05:30	2026-12-15 19:22:12.128+05:30	2026-12-16 02:57:12.128+05:30	\N
174	d24f5f3f3411a8beb9ee3b0765347172dbe670c4ac721550c701c5db045e1e07	DEFAULT	admin	1	[]	oYEFfpnh-LUqSwT_RlHeC5NJ2oUFfivQlhAjarfHcpg	\N	\N	2026-12-17 18:31:51.07804+05:30	2026-12-17 18:31:51.076+05:30	2026-12-17 18:56:51.076+05:30	2026-12-18 02:31:51.076+05:30	\N
175	d79fb6a954672277847b625e66f777ffdb229ad556d2fbac54db9833e46e9ab4	DEFAULT	admin	1	[]	pP_dGs3O7HnLWxmYSXVmnQi5NouL6uqWcrX9rTyoLuw	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-17 18:31:51.097447+05:30	2026-12-17 18:33:56.911+05:30	2026-12-17 18:58:56.911+05:30	2026-12-18 02:31:51.095+05:30	\N
176	2f7aaf7f09acf67a187cef0a874519603c92ece42bde34fb82e75875d4404fd6	DEFAULT	admin	1	[]	7IqOZE-xiussG06zsA3nHllO-lCAxMSiBjcUqG36xVQ	\N	\N	2026-12-17 18:55:50.0099+05:30	2026-12-17 18:55:50.008+05:30	2026-12-17 19:20:50.008+05:30	2026-12-18 02:55:50.008+05:30	\N
177	7d791bde6c6318ada0b8dd6fd6622a8d9a0d32bed01517ebe100ff3ee3fa1d35	DEFAULT	admin	1	[]	cSvalL66AmTqhX-352K182Br0HDidU99XOV_sv0jFQQ	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-17 18:55:50.027032+05:30	2026-12-17 18:59:15.215+05:30	2026-12-17 19:24:15.215+05:30	2026-12-18 02:55:50.026+05:30	\N
178	6f39ef7f3cc0cf56dfcea502861df721ef482993efaf39f63f8adb0b2d9aa1e6	DEFAULT	admin	1	[]	eft7ffZSuxRdTyKnW3Fth7pQiIfuak30TIozqkRLc8s	\N	\N	2026-12-17 22:38:05.295655+05:30	2026-12-17 22:38:05.29+05:30	2026-12-17 23:03:05.29+05:30	2026-12-18 06:38:05.29+05:30	\N
180	77babbbedb4459ca8aa9761f28cb9a41b8efec2338c8b9894b3622634bfd584c	DEFAULT	admin	1	[]	e0N9Q_MxfatY9yQFBF6gl4qpgBZYZ-Hi1ZfHfJRAyiQ	\N	\N	2026-12-18 10:58:59.183853+05:30	2026-12-18 10:58:59.183+05:30	2026-12-18 11:23:59.183+05:30	2026-12-18 18:58:59.183+05:30	\N
152	ee1bf31ed907b2f303d4963910d1ebdba5f0d865c7d71ca71e0dfe994ebfca7f	DEFAULT	admin	1	[]	vcawfYZrbjoXH_CoN3JGjMFx5CguPxOYIlYGuYVQWkM	\N	\N	2026-12-15 19:32:41.241438+05:30	2026-12-15 19:32:41.24+05:30	2026-12-15 19:57:41.24+05:30	2026-12-16 03:32:41.24+05:30	\N
153	85d6b8e8ea6bd073557e7df34ebefc418b78376dd5c8218733f695bdf945f1da	DEFAULT	admin	1	[]	TLxJUHAozA4cFB-vJcy1VsKvvDvPsBDv-KJJLtAPwbE	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-15 19:32:41.281708+05:30	2026-12-15 19:32:41.28+05:30	2026-12-15 19:57:41.28+05:30	2026-12-16 03:32:41.28+05:30	\N
151	5c5362ee95f3c73c84fe0df8e756fba4adc4c3522e8fede1eec05471c6bcaf0c	DEFAULT	admin	1	[]	ZiJTnJlv4IZzL6g7qWbMA_H_a6eRTixlnEU-FEXPh7k	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-15 18:57:12.153005+05:30	2026-12-15 19:48:31.934+05:30	2026-12-15 20:13:31.934+05:30	2026-12-16 02:57:12.151+05:30	\N
154	273c380d2ddf52205731526468387d7cb6d79ea3bfe1e9f510b483f088fe3131	DEFAULT	admin	1	[]	YKUj5kwABRpvE6NmOildtLFX2m5hiccAthMkXp5PkQk	\N	\N	2026-12-16 10:59:45.759709+05:30	2026-12-16 10:59:45.758+05:30	2026-12-16 11:24:45.758+05:30	2026-12-16 18:59:45.758+05:30	\N
156	c9e217ba62060e444d7dcf970db3b74b25297828efbfbe7a25efd43521b26925	DEFAULT	admin	1	[]	uyFTowni1_W0OKa8zEss-fNMIZKovEDRVwmDlUQh0Xo	\N	\N	2026-12-16 11:01:40.844432+05:30	2026-12-16 11:01:40.844+05:30	2026-12-16 11:26:40.844+05:30	2026-12-16 19:01:40.844+05:30	\N
155	86283478210d42e49e6d7275fa1b6898bb7a7bb3e78021a28cdb0f0b08f5c576	DEFAULT	admin	1	[]	txqWn3WlfbQ1ijwCaBnQQzz7YqnJtuC7-0Cz2xgWMyU	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-16 10:59:45.782108+05:30	2026-12-16 11:10:59.607+05:30	2026-12-16 11:35:59.607+05:30	2026-12-16 18:59:45.78+05:30	\N
157	d478e70a5264d43387ff4881b36c966a4861e748e41d70a924c3ded77d66030f	DEFAULT	admin	1	[]	kY1VK9TldSSnZuX-vMujz-DlmsPL_mOe8xM1cf6SFNw	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-16 11:01:40.868975+05:30	2026-12-16 11:31:00.743+05:30	2026-12-16 11:56:00.743+05:30	2026-12-16 19:01:40.868+05:30	\N
158	a0882e2dcdb3feb5d2b3a5f549523a7f82faf73903c21818d80f46c35b96a157	DEFAULT	admin	1	[]	TRkvMrVmsMnkTVYjt0pkvX7Um2mZCt-5yFmdUe-I0DM	\N	\N	2026-12-16 14:56:28.673439+05:30	2026-12-16 14:56:28.667+05:30	2026-12-16 15:21:28.667+05:30	2026-12-16 22:56:28.667+05:30	\N
159	3fdfb84f197efea222843c00ac109ae4d9a25d98a5569967599b556f4f7f1bcf	DEFAULT	admin	1	[]	Es2nay25A2X_BywOi3ZFkq7Jd8ms3DIfCsIMsk2LT-w	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-16 14:56:28.750016+05:30	2026-12-16 14:56:28.749+05:30	2026-12-16 15:21:28.749+05:30	2026-12-16 22:56:28.749+05:30	\N
160	c02166974a83a584ff7c8ffb4b748adefad961900c2634af2c6ee340e14cf053	DEFAULT	admin	1	[]	iCSqpdFNV5lI96UfKWpPo0IWu5pCc7SKrDskgipK1yM	\N	\N	2026-12-16 15:44:10.953569+05:30	2026-12-16 15:44:10.949+05:30	2026-12-16 16:09:10.949+05:30	2026-12-16 23:44:10.949+05:30	\N
161	7fbc1ce7eb8d89ac29260ffff238fd6ff932f0d5350349fa7b82e327eea91f09	DEFAULT	admin	1	[]	w5-uiadG6ZK31BXN7ngiAOLnTYS74OJAcwnLzzpUras	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-16 15:44:10.983872+05:30	2026-12-16 15:44:10.982+05:30	2026-12-16 16:09:10.982+05:30	2026-12-16 23:44:10.982+05:30	\N
162	aa929a5714d2da99d6015733bb1e28681a1cdfa552d886261cfe4fe8d924f3a0	DEFAULT	admin	1	[]	Gf9B3tjbni38DLOOyGY-5Uwq-PnZnDFp1yskvvmd1hc	\N	\N	2026-12-16 18:01:47.287305+05:30	2026-12-16 18:01:47.285+05:30	2026-12-16 18:26:47.285+05:30	2026-12-17 02:01:47.285+05:30	\N
163	580e823cf2e2fafbdab8731bbfa30e375504a29519b91f51b871567b9dec1206	DEFAULT	admin	1	[]	ft10WplWGOIga7TyyN06jFINQroC-4hDR5S9ttX9-vY	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-16 18:01:47.316501+05:30	2026-12-16 18:12:46.42+05:30	2026-12-16 18:37:46.42+05:30	2026-12-17 02:01:47.315+05:30	\N
164	6c4f6b63e3523335f5b5191a5655665809495e3e48e1a93f12fa739e4f9e29e9	DEFAULT	admin	1	[]	xxcIC2m3R9noVP0ShQwDYDrtt9Kadl0_ZqhUAlQvGhA	\N	\N	2026-12-16 18:33:40.091551+05:30	2026-12-16 18:33:40.09+05:30	2026-12-16 18:58:40.09+05:30	2026-12-17 02:33:40.09+05:30	\N
165	746f869bd8de6e75a0a8e7b12d690bd806e781c14f794a7b7746b7ed3893795a	DEFAULT	admin	1	[]	agFsFeBdaGH8uZR6v_ZKsbQeVXBO317_RkHmGopBmpE	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-16 18:33:40.110499+05:30	2026-12-16 18:33:40.108+05:30	2026-12-16 18:58:40.108+05:30	2026-12-17 02:33:40.108+05:30	\N
166	d4655629a9562f6d4ee23a62cea08fe16ff820cccd4ec90e8c818b98cc4e42c9	DEFAULT	admin	1	[]	JTh8aHrcPrumpCxP53f_6J3cNWYIwMkBjN05iZEb-gE	\N	\N	2026-12-17 10:56:39.6203+05:30	2026-12-17 10:56:39.619+05:30	2026-12-17 11:21:39.619+05:30	2026-12-17 18:56:39.619+05:30	\N
167	e53fabd14dc5da4d940e291dc92f767a501d1b7e3b046dcc8ffbffc0b5286ae8	DEFAULT	admin	1	[]	Cmk0xkR66O0eRZhmvmv1b4KyhVTiX5bp5KcekG1czow	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-17 10:56:39.726773+05:30	2026-12-17 10:56:39.726+05:30	2026-12-17 11:21:39.726+05:30	2026-12-17 18:56:39.726+05:30	\N
168	2d16f94831413895badbd2a57d2bc3bb33a1caaa4b54bbc89d9e7ceac76c927a	DEFAULT	admin	1	[]	fRxQfo3J7m8mQJ0-e18GOxcuRmNSRbX8hY1Y982rW3M	\N	\N	2026-12-17 16:14:06.695138+05:30	2026-12-17 16:14:06.688+05:30	2026-12-17 16:39:06.688+05:30	2026-12-18 00:14:06.688+05:30	\N
169	56887cb9e1192ea5ce7cacf75281f7a0aee612fb2ba518888cc591b9de412d50	DEFAULT	admin	1	[]	P7u7Dj3SeX9XONWVPHxefI_soh1V66nLFPF6yVT43-0	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-17 16:14:06.748785+05:30	2026-12-17 16:15:07.223+05:30	2026-12-17 16:40:07.223+05:30	2026-12-18 00:14:06.747+05:30	\N
170	386d8c933f85b29eab27b32d4e961b3b3da0fa96684cf089a21077bac0edb9a2	DEFAULT	admin	1	[]	ZoBNYq4q3e2fs67t2n72doUUNZktaDFQjadtdPvCM5M	\N	\N	2026-12-17 16:51:28.900943+05:30	2026-12-17 16:51:28.899+05:30	2026-12-17 17:16:28.899+05:30	2026-12-18 00:51:28.899+05:30	\N
171	192c051bb758bccaadcc8610c7e1af71e41deb93456f2bd913187bc5060b0e45	DEFAULT	admin	1	[]	PyK2QyJnckoPvfdpwKzTm5lIg6F5IuzFdtdQ7Zb78n4	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-17 16:51:28.921284+05:30	2026-12-17 16:51:28.92+05:30	2026-12-17 17:16:28.92+05:30	2026-12-18 00:51:28.92+05:30	\N
172	3140f35b327ad1da9efa6caf5a54ae959311acde290c02149892065e4e3e9efe	DEFAULT	admin	1	[]	nt7OVa3MTALXcyQOykZCprUJ7dLgpPK8CbfmwU4DF30	\N	\N	2026-12-17 17:50:23.546212+05:30	2026-12-17 17:50:23.54+05:30	2026-12-17 18:15:23.54+05:30	2026-12-18 01:50:23.54+05:30	\N
173	169f73f9b2e1990ee5ca64391b7712b0208224f81c24779d44f547f1fefc5197	DEFAULT	admin	1	[]	5Ki-l2tXzPIbyhiuZX-fBFt7Y3iKOcBULiAc0aHJkbI	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-12-17 17:50:23.583419+05:30	2026-12-17 17:51:31.444+05:30	2026-12-17 18:16:31.444+05:30	2026-12-18 01:50:23.581+05:30	\N
179	39cd1d1b757551e7e4c2a87ec0b05c5eea9c200fa657904e51d731eb6de1ef44	DEFAULT	admin	1	[]	VmwidNoab_4ZPN-t9fwHjjraG6NWuj-6o_0mZxHCmmE	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-17 22:38:05.356192+05:30	2026-12-17 22:39:44.971+05:30	2026-12-17 23:04:44.971+05:30	2026-12-18 06:38:05.355+05:30	\N
182	3fdb1a4033138594770fce1d1330d9a7f6d1fdccc088db1748a5df3fc5c723d4	DEFAULT	admin	1	[]	eYW6XsL-vQfU9sgWb_s_Ilov5eVSVijJWpo2BsU9hTc	\N	\N	2026-12-18 11:02:05.58067+05:30	2026-12-18 11:02:05.58+05:30	2026-12-18 11:27:05.58+05:30	2026-12-18 19:02:05.58+05:30	\N
183	7d8282fe78267f962f7c19be6a1ecf17b687b843993e93288149bf3777585383	DEFAULT	admin	1	[]	pTMzv4VGcwZPLUoczfvPiFIy_XGWtN95JP0wAr-FZi4	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 11:02:05.603606+05:30	2026-12-18 11:02:05.603+05:30	2026-12-18 11:27:05.603+05:30	2026-12-18 19:02:05.603+05:30	\N
181	8ec486b5585fbad8fcbea990374bcce6d4ec39c44a83bf586a2863a44a46f7db	DEFAULT	admin	1	[]	0Fr9QTfThnOPbEzWaARDaUrQa3V6SynPwCbIpuzpZdo	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-18 10:58:59.208801+05:30	2026-12-18 11:53:52.174+05:30	2026-12-18 12:18:52.174+05:30	2026-12-18 18:58:59.208+05:30	\N
184	f3ea61a45bb40fd5a8b7b47a43fff1d527cbcec73747deeb15367fca0f5cba02	DEFAULT	admin	1	[]	BnRHuI6RDa48MMCM9B4ID5EX9Arrhyjxuc9PJ8nVFIY	\N	\N	2026-12-18 12:55:41.37177+05:30	2026-12-18 12:55:41.371+05:30	2026-12-18 13:20:41.371+05:30	2026-12-18 20:55:41.371+05:30	\N
185	3e75525930e0b357a88addbfc38f6b380f86424ed944034ab69bf342bb733619	DEFAULT	admin	1	[]	tFdqhVE34kLND4-OayCgpvinJOyJlsQSOk73gxgZTrw	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-18 12:55:41.419357+05:30	2026-12-18 12:55:41.419+05:30	2026-12-18 13:20:41.419+05:30	2026-12-18 20:55:41.419+05:30	\N
186	afc70f172e130deff9546c4ed7405b70d0ca7ebf8013a8dd2773ffdcc62a09c6	DEFAULT	admin	1	[]	CGIX0q20eKybtq94ERW1qHe4V9cJ0I1PsiNsnDHZPUw	\N	\N	2026-12-18 13:44:46.092393+05:30	2026-12-18 13:44:46.092+05:30	2026-12-18 14:09:46.092+05:30	2026-12-18 21:44:46.092+05:30	\N
187	120e2b880b93bf3165109f62f90d4b3c1374ccb048c7f70c9db40fb7047d07e7	DEFAULT	admin	1	[]	C-EesOojywTZroP7wFfQYCpHlKP9OzaUkZA2NNM0McU	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 13:44:46.110649+05:30	2026-12-18 13:44:46.11+05:30	2026-12-18 14:09:46.11+05:30	2026-12-18 21:44:46.11+05:30	\N
188	f16b91f3cfe4f3707539a29c31eaa908c0add05bab42f97bc8536b454c2f8897	DEFAULT	admin	1	[]	_4FC-5VCO3TLk4XHOTzIiVhveNQlhC_61aLV-AOr6jU	\N	\N	2026-12-18 13:45:56.021091+05:30	2026-12-18 13:45:56.016+05:30	2026-12-18 14:10:56.016+05:30	2026-12-18 21:45:56.016+05:30	\N
189	1c029eddc3f6bea26b678a448b33df0bf4247f5f0789e89c05c1a667fe864190	DEFAULT	admin	1	[]	v72AB8673DnCrTkZ7ZeJko0zZWev2GlL8IDuwn39Zg8	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 13:45:56.050675+05:30	2026-12-18 13:45:56.049+05:30	2026-12-18 14:10:56.049+05:30	2026-12-18 21:45:56.049+05:30	\N
190	7bb0f74c79d1d6776e317b2a5f8ec62cb30a8cdfc9ab246117906288597b993f	DEFAULT	admin	1	[]	hTgggRdWFT-KcDbP8FLJDRCWZ8JT_AC35v5kytzp-vM	\N	\N	2026-12-18 17:16:28.239012+05:30	2026-12-18 17:16:28.234+05:30	2026-12-18 17:41:28.234+05:30	2026-12-19 01:16:28.234+05:30	\N
192	dcb8e689225705b935af6b0f08e67a4c92c310b1e889e15480757f5ecfe31dd3	DEFAULT	admin	1	[]	QAyYE7zGatKbRkXMqBsaj1XO0g-whAZhOSWqmuXgDjI	\N	\N	2026-12-18 17:16:55.130522+05:30	2026-12-18 17:16:55.129+05:30	2026-12-18 17:41:55.129+05:30	2026-12-19 01:16:55.129+05:30	\N
193	9ffc3feb222a6920b715fbd067c8c4e28e591ebbaef47602edac4b1b7e43249a	DEFAULT	admin	1	[]	EWpmq0TYNECt2euNy01f3L30excNEcdCLW__kNdAWC8	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-18 17:16:55.146515+05:30	2026-12-18 17:16:55.145+05:30	2026-12-18 17:41:55.145+05:30	2026-12-19 01:16:55.145+05:30	\N
191	3162c1bc907d688d2399b65412df543da46e7c80749cc23c46378f2eca2be2e4	DEFAULT	admin	1	[]	RASNT4Hci7kwKgmqL6PQgKFk-UwtTTKYJPTZeKMe6Eo	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 17:16:28.269111+05:30	2026-12-18 17:20:39.944+05:30	2026-12-18 17:45:39.944+05:30	2026-12-19 01:16:28.268+05:30	\N
194	023092be571349298e9a85a4f550dff0d14d8489bad63aec909c1625608992bd	DEFAULT	admin	1	[]	BTMWnS2XsmUmucGEuv3nTSYtTouvxsMt37aAi3JCFeo	\N	\N	2026-12-18 17:20:52.934597+05:30	2026-12-18 17:20:52.932+05:30	2026-12-18 17:45:52.932+05:30	2026-12-19 01:20:52.932+05:30	\N
195	a04f1ebdf1b873bedb523d223f87729bff4b846b4a3b638347c96ee246c23594	DEFAULT	admin	1	[]	u2JRWhiNL6bnRLz8vfG0apoZaSYhajmLXTQJZaUaxB0	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 17:20:52.950196+05:30	2026-12-18 17:20:52.949+05:30	2026-12-18 17:45:52.949+05:30	2026-12-19 01:20:52.949+05:30	\N
196	aa1c8e5c6e6ce671cadabf2d868edb46e9da7d4edd26040a58fd2925ff6c3841	DEFAULT	admin	1	[]	I-701MobRjVRZqyLrk_oZE3e1IUiwZmppJZEryvPEes	\N	\N	2026-12-18 17:28:16.571084+05:30	2026-12-18 17:28:16.57+05:30	2026-12-18 17:53:16.57+05:30	2026-12-19 01:28:16.57+05:30	\N
197	6ccd9cd1b2ab900288400e9b5778ecf57e099fbe785d3db1e595b9761b728153	DEFAULT	admin	1	[]	BkbDzzf3FJ3A0RD5UwtuNI2gdrT4G_VdZET7vw6Xhqo	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 17:28:16.588184+05:30	2026-12-18 17:32:15.283+05:30	2026-12-18 17:57:15.283+05:30	2026-12-19 01:28:16.587+05:30	\N
198	bb7d27b29a62a04508fc3f3487b8434e460bed04ce0d11281bff726084041cd6	DEFAULT	admin	1	[]	La3ynmR0iSVWYUCwTGAcUvJl9aqEQZ4Af7jyl9lBxvg	\N	\N	2026-12-18 17:56:31.768529+05:30	2026-12-18 17:56:31.767+05:30	2026-12-18 18:21:31.767+05:30	2026-12-19 01:56:31.767+05:30	\N
200	5f28aa48bc58559f99f52141fed2c5d5689e4fa9e3335e1076f0b237c7bcdeaf	DEFAULT	admin	1	[]	LptUjVeiQBziT_2VnMjQcScZcPIq1ZQAAsH7N_adIGI	\N	\N	2026-12-18 18:01:35.477171+05:30	2026-12-18 18:01:35.476+05:30	2026-12-18 18:26:35.476+05:30	2026-12-19 02:01:35.476+05:30	\N
201	de0fe54efd86a03acf697f5cfa94b5dd2f2a83fef0c0af489b024323f58877c6	DEFAULT	admin	1	[]	9O4_j3EaqgblrELbnvQacD8bsL7FnsNclhKNpSUEnoY	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 18:01:35.492568+05:30	2026-12-18 18:01:35.492+05:30	2026-12-18 18:26:35.492+05:30	2026-12-19 02:01:35.492+05:30	\N
202	8b228ad1949f42486951bd3f1fb7336f2bdace5d93a84db67deeb2acdb47035b	DEFAULT	admin	1	[]	DqGRXZlxvXUpRafTCSSmycVhxapAj-Or0OdCKuwgzr4	\N	\N	2026-12-18 18:32:50.280269+05:30	2026-12-18 18:32:50.278+05:30	2026-12-18 18:57:50.278+05:30	2026-12-19 02:32:50.278+05:30	\N
203	ac996a29a8cdae90177d83ddc10fd0350273b79f4374e7207e42f69dcbb3a672	DEFAULT	admin	1	[]	YkV6rkW3UOQyDO4PJiEI4ZATB0E2-TAICPiAHKM1LRM	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 18:32:50.295758+05:30	2026-12-18 18:32:50.295+05:30	2026-12-18 18:57:50.295+05:30	2026-12-19 02:32:50.295+05:30	\N
199	c1c4a694f4b12d723e56ee519403d231ac694873d15d91e32ebfe3f6389796fb	DEFAULT	admin	1	[]	j2_l4b010IAw15hyyLTIF0Vw5nGyBpwth8_qRTxg0mE	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-18 17:56:31.788319+05:30	2026-12-18 18:40:19.271+05:30	2026-12-18 19:05:19.271+05:30	2026-12-19 01:56:31.787+05:30	\N
204	a4d20f432b935c63d1bd70da2453df4762593780340e5f882a86a0e3a92952ec	DEFAULT	admin	1	[]	ss7ulwb_cGJSaMMuY-QHTxwmS-nDkblf9E9C5jte5I8	\N	\N	2026-12-18 19:06:10.549195+05:30	2026-12-18 19:06:10.547+05:30	2026-12-18 19:31:10.547+05:30	2026-12-19 03:06:10.547+05:30	\N
205	5aefe7be6d58e48d715f4df835535826ed5e5d9acbf6682e75ff67f8e047b4ca	DEFAULT	admin	1	[]	xCVlRMODliE2Ih8KYdNAPsbwSQsty4PIuqInELHBlFM	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 19:06:10.573689+05:30	2026-12-18 19:07:24.329+05:30	2026-12-18 19:32:24.329+05:30	2026-12-19 03:06:10.573+05:30	\N
206	c896316652ca5e7333fc55bd1ed6dad89d83c269d46ff75ea4b972a4d23bb317	DEFAULT	LSM097	4	[]	PT7NpZAMACxWooAmzIABtGcmBeepVHBA9aaA-l30aZ0	\N	\N	2026-12-18 19:08:32.252295+05:30	2026-12-18 19:08:32.251+05:30	2026-12-18 19:33:32.251+05:30	2026-12-19 03:08:32.251+05:30	\N
207	ee609df4b36785db43ad1f663afb185c2e4cca3fa000142dd28e04d7b0004d9c	DEFAULT	LSM097	4	[]	Kdn4Jheny14muB5Gan_3HjPZ9CxVODujjfaGzk_F7rQ	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 19:08:32.275494+05:30	2026-12-18 19:08:32.274+05:30	2026-12-18 19:33:32.274+05:30	2026-12-19 03:08:32.274+05:30	\N
208	2e154d34a81bfb4b603241b6fa5e06fb3b16bd16a13c0151afe76c054a75f7e7	DEFAULT	admin	1	[]	aE_85kmYOHZYcqzM158scmiUEze2fxd5jm66DXP1Q0g	\N	\N	2026-12-18 19:10:06.993938+05:30	2026-12-18 19:10:06.992+05:30	2026-12-18 19:35:06.992+05:30	2026-12-19 03:10:06.992+05:30	\N
209	2c4d10bc23bd6dee5fb4939eebfe748d4b91245adf88b4d53060af8b9d66ff38	DEFAULT	admin	1	[]	aw2M6z0TGmN3DnWYHKPd8n2vZb1sO25sA64UQ3HLxkI	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15	2026-12-18 19:10:07.00814+05:30	2026-12-18 19:11:21.212+05:30	2026-12-18 19:36:21.212+05:30	2026-12-19 03:10:07.007+05:30	\N
210	fb0b8f4295536d6e29c9ef1fd6d89288b1b8bac04e64a0123186a8c039095073	DEFAULT	admin	1	[]	C8eEj30eI-GKS4sodlBpKP9b0fwA3uE7-YEeBn5OQ7Y	\N	\N	2026-12-18 19:12:16.907609+05:30	2026-12-18 19:12:16.906+05:30	2026-12-18 19:37:16.906+05:30	2026-12-19 03:12:16.906+05:30	\N
212	8fe5147f4ed789ca5f7efc94730f381359d21027abe9b820f93069d8a40b1459	DEFAULT	admin	1	[]	xGCgZMapP5g8ZeAfSu4sDPpr6I6TQD3WoAqSGj2bKXw	\N	\N	2026-12-18 19:13:13.080394+05:30	2026-12-18 19:13:13.079+05:30	2026-12-18 19:38:13.079+05:30	2026-12-19 03:13:13.079+05:30	\N
211	85d4dea66d416e43aaa6428735671c0691ecf8d6a33e443f22bdcb236dc6c428	DEFAULT	admin	1	[]	OcI0C0Q79zIfrStMgnLKP740r171v1adSa9y3plQOv8	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 19:12:16.920821+05:30	2026-12-18 19:15:08.053+05:30	2026-12-18 19:40:08.053+05:30	2026-12-19 03:12:16.919+05:30	\N
213	df8d1573106292aaaf31f536331a5b3c7d94012c46fecec4edbcc5acfad3d2b0	DEFAULT	admin	1	[]	lUQrfG9oQhY3ZiEZlK9nv7QDj7qEtRHJIpaKHK6YB2s	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-18 19:13:13.094717+05:30	2026-12-18 19:16:58.424+05:30	2026-12-18 19:41:58.424+05:30	2026-12-19 03:13:13.092+05:30	\N
214	fae9368c69b9fb723eee177c512e6cffb21dcc49fe6fc50ca45ab854facb41e4	DEFAULT	admin	1	[]	gGKY6cLaShg7DJwxJOlpl2YIo-ish9hnQ-Wcn6uHfJk	\N	\N	2026-12-19 00:44:48.683009+05:30	2026-12-19 00:44:48.682+05:30	2026-12-19 01:09:48.682+05:30	2026-12-19 08:44:48.682+05:30	\N
215	e9a90e94f8b5e924122fb7b31a9672d69e212ca8069e3100f7a1cc73dbea1a8f	DEFAULT	admin	1	[]	TpThLf8Aquc-r7rKrzoWVlmmYVd0flLs3sQ9NKXtFpk	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36 Edg/159.0.0.0	2026-12-19 00:44:48.727293+05:30	2026-12-19 00:47:30.025+05:30	2026-12-19 01:12:30.025+05:30	2026-12-19 08:44:48.726+05:30	\N
216	20fbff59062bfc13209b863cfeb13f4e59a9a0c4477c2547578d54796cf377bc	DEFAULT	admin	1	[]	0XheXRJnXVHyKYp6T_FmiF9uzTMOsPUPepGUmAfsBNw	\N	\N	2026-12-19 02:10:49.749271+05:30	2026-12-19 02:10:49.743+05:30	2026-12-19 02:35:49.743+05:30	2026-12-19 10:10:49.743+05:30	\N
217	abfa3d028a2fce7dbe2765901f6cf70f2ad70f99ef2da131dd84e8454b23e2d4	DEFAULT	admin	1	[]	Cv8OmDRXjEEhtfjfMmMMXxRzuDdFEPliRGIzrviCQmo	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36 Edg/159.0.0.0	2026-12-19 02:10:49.776535+05:30	2026-12-19 02:15:13.522+05:30	2026-12-19 02:40:13.522+05:30	2026-12-19 10:10:49.775+05:30	\N
218	1c637150c883dece56190ee3781b3e2247f039936b32152892b00d9c5ce88ab7	DEFAULT	admin	1	[]	pL2w-bqo0elUQOTyZbxEp2ibp8Vf2w0EhwtbARF4QKY	\N	\N	2026-12-19 11:00:48.290547+05:30	2026-12-19 11:00:48.289+05:30	2026-12-19 11:25:48.289+05:30	2026-12-19 19:00:48.289+05:30	\N
219	cfe7bf327605c704ad602c67aedf46509e86af77a849f11c6d72391d7b2349cf	DEFAULT	admin	1	[]	kLBOsIDa8un-K0bmW1eYzTAT1XitdIgUr6iNZBMTYxY	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-19 11:00:48.31718+05:30	2026-12-19 11:00:48.316+05:30	2026-12-19 11:25:48.316+05:30	2026-12-19 19:00:48.316+05:30	\N
220	cf4dc03203df2c40136d6b2d26e35c2da48990a30521e681c49b34f5727a73b4	DEFAULT	admin	1	[]	8ik7zlyxTiLZ7waeNuCXp9603v1fal7II1-XDr9XbRA	\N	\N	2026-12-19 13:02:56.469099+05:30	2026-12-19 13:02:56.467+05:30	2026-12-19 13:27:56.467+05:30	2026-12-19 21:02:56.467+05:30	\N
221	ebf7486403866832974bf65ff59a05a7794dd37809dcba917c0502d3c13eb0fd	DEFAULT	admin	1	[]	2yVJtdL1gL2RmH7QZOeb387k_3zsI7fVH_GmcBXjLoc	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-19 13:02:56.522727+05:30	2026-12-19 13:07:34.882+05:30	2026-12-19 13:32:34.882+05:30	2026-12-19 21:02:56.52+05:30	\N
222	bf448614bb1543b421913e316efc57d9f4f4a010566b77b970c7f1a68fb3785a	DEFAULT	admin	1	[]	D2fuBEaHW1wGRqbtDPSWiMdE3FTmkuGr4xMkWuFaTZM	\N	\N	2026-12-19 18:12:18.088269+05:30	2026-12-19 18:12:18.086+05:30	2026-12-19 18:37:18.086+05:30	2026-12-20 02:12:18.086+05:30	\N
223	754d2ca92a0f3e30c7bc8319ccaadaac514cad1b95ab6a78e23b540a549b6e06	DEFAULT	admin	1	[]	vzOqaMzLEe-cvXPUamVFPm7HoY3MLae6EYzK7UdiC8w	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-19 18:12:18.117224+05:30	2026-12-19 18:17:46.879+05:30	2026-12-19 18:42:46.879+05:30	2026-12-20 02:12:18.115+05:30	\N
224	b097703713dc30f000675793c0161b1ac124b074b54c9eb8d73f803277ca4644	DEFAULT	admin	1	[]	mGBDMvS2g-gFFhoTcCPzyPaHXL9udA373fddo9E01g4	\N	\N	2026-12-21 10:24:02.772047+05:30	2026-12-21 10:24:02.771+05:30	2026-12-21 10:49:02.771+05:30	2026-12-21 18:24:02.771+05:30	\N
226	4944af105695b51ec40f69680a2b6be044cc96b80fb02c518749ad60e8071255	DEFAULT	admin	1	[]	QRyEjmz8YBl0Tn9jkJ05WRRQfdZF9pT0DQvt8ByMZlU	\N	\N	2026-12-21 10:45:07.721472+05:30	2026-12-21 10:45:07.721+05:30	2026-12-21 11:10:07.721+05:30	2026-12-21 18:45:07.721+05:30	\N
227	01e63fb459dc363b55f92f3aa5241d49f4db290a5e042f59d8f3990d287715cd	DEFAULT	admin	1	[]	JkobB2dIWwF_iRgOJlC0hNxcK5A75f2BDt6jA5jFUIA	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 10:45:07.739023+05:30	2026-12-21 10:51:43.268+05:30	2026-12-21 11:16:43.268+05:30	2026-12-21 18:45:07.738+05:30	\N
225	fb4044d3ee5731916cfe8863ccc37a9ac1b5523c292117929e5ab44858a01784	DEFAULT	admin	1	[]	Zb9jmrLBQ45NTRdf49dgZ1SbFprf5zJJcG1XaQbNOKA	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 10:24:02.850076+05:30	2026-12-21 11:09:34.308+05:30	2026-12-21 11:34:34.308+05:30	2026-12-21 18:24:02.849+05:30	\N
254	d9114c438b2843bc9dc7dd2609f85dea5aafa3b33a87dddf12f5fc0ea4884d83	DEFAULT	admin	1	[]	93zk0IL6GJqJBP0UPKcMAieIwcSyQAoJlGV-qinQRvQ	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 15:32:54.949536+05:30	2026-12-21 16:28:27.793834+05:30	2026-12-21 16:58:27.793815+05:30	2026-12-22 03:32:55.001059+05:30	\N
235	25a99c2ef32165503751c0c5f2d87313cc5a6551529697175d42f11e5dc26d8a	DEFAULT	admin	1	[]	xGZA2mwnwytjT9jXy94ZXH6Bh_65nc9yTW-GNzDzeaY	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 13:28:58.80871+05:30	2026-12-21 13:38:58.831833+05:30	2026-12-21 14:08:58.834321+05:30	2026-12-22 01:28:58.92455+05:30	2026-12-21 13:38:58.836622+05:30
252	d2ad9666d19797eeb9c771350549483ede58035ca385df59b927c1fd6154b303	DEFAULT	admin	1	[]	cc8J8OEhrug5AiKPYzBHlZML15IXu9ndKFzAYkN2MU4	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 15:21:18.252012+05:30	2026-12-21 15:32:44.434415+05:30	2026-12-21 16:02:44.434775+05:30	2026-12-22 03:21:18.307802+05:30	2026-12-21 15:32:44.441675+05:30
260	4931db8c34442659026ac3083b47279453a453ade67155a6eb1ea5ff059ecaab	DEFAULT	admin	1	[]	MChIbngDZQe6DqFY23PMHZF7HMkWHK4kE3wpIyEfrio	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 17:03:22.681371+05:30	2026-12-21 17:03:23.014481+05:30	2026-12-21 17:33:23.014273+05:30	2026-12-22 05:03:22.732612+05:30	\N
266	21922d7f37e32693df2b14ccad9644fbc53ed8a0a2d6c0c24a881b210e7dbc16	DEFAULT	admin	1	[]	-re8-QmHzlxIAX08jQKLIQiSBVbqFDv4BKT6qm9n6YE	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-26 09:53:20.455076+05:30	2026-12-26 12:55:08.535841+05:30	2026-12-26 13:25:08.536732+05:30	2026-12-26 21:53:20.506887+05:30	\N
247	65883f70bcbc6570276641e371a338c651c0db034e5a6bf4cf0ba703e3321612	DEFAULT	admin	1	[]	RrgCoS8c4P-J_5IMwX6V8xyKMM8YJMLGyZBBqwWSlNw	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 14:09:51.99129+05:30	2026-12-21 14:27:48.991368+05:30	2026-12-21 14:57:48.991184+05:30	2026-12-22 02:09:52.05284+05:30	\N
238	16edf6016d94ae1ced9e1399701addfd8272c20e80fa4050a570854d12b9ab4a	DEFAULT	admin	1	[]	yNSHEDjNKte6FcXjRbfzzkBp3feNz7VoadmLeiosOio	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 13:40:40.660756+05:30	2026-12-21 13:48:25.82905+05:30	2026-12-21 14:18:25.828753+05:30	2026-12-22 01:40:40.714229+05:30	2026-12-21 13:48:25.835906+05:30
261	5eafe8516d80b4859ff24b183bdac7198e2695bc6aded9c6929c49099a5c7b68	DEFAULT	admin	1	[]	KJfxlvhV5axwBYvnUm3uMDbQjjKgjJldSrKaHmMUn0o	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 17:51:55.413925+05:30	2026-12-21 18:49:35.420561+05:30	2026-12-21 19:19:35.422767+05:30	2026-12-22 05:51:55.468214+05:30	2026-12-21 18:49:35.426071+05:30
243	d53bb999eda5fac5c0b56b0b7025adec083d20df763637876129a5271cdc1c79	DEFAULT	admin	1	[]	X-U096YUOKBpmZgpgQjuerlVWxq9UgKGJ0KugZw4jhs	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 13:54:17.460522+05:30	2026-12-21 13:55:45.631411+05:30	2026-12-21 14:25:45.632137+05:30	2026-12-22 01:54:17.510566+05:30	2026-12-21 13:55:45.63344+05:30
269	a7087a07734695763c3f63b49f63fcafecf96e444150931baa67f61d5e8811a9	DEFAULT	admin	1	[]	5Csy4k2N5gBfosMIsw6y1e738xpIrjrC1JMu5Rewbiw	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-28 10:05:14.781586+05:30	2026-12-28 10:08:03.502972+05:30	2026-12-28 10:38:03.508674+05:30	2026-12-28 22:05:14.836456+05:30	\N
267	56efce59a9f05e5ec2eb3bd4ea98e10846af503b880716eed6aa94b87fff8746	DEFAULT	admin	1	[]	Wj9Z5wJ1Hpk_XC5AaqOgbAGmEVyr35wkW1ayKbD8ZNg	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-26 13:26:05.735899+05:30	2026-12-26 13:29:10.395173+05:30	2026-12-26 13:59:10.395668+05:30	2026-12-27 01:26:05.794373+05:30	\N
232	a5abd2ab759b510ed49f7a3ce7f271212e0354c4dfaf5c3084cf0792ae84fe2b	DEFAULT	admin	1	[]	5aFTC5PMrNsG1EyEKSmvx0Cco8Ezn-TqPEYa7evMdRE	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 13:23:55.438424+05:30	2026-12-21 13:28:47.914936+05:30	2026-12-21 13:58:47.91742+05:30	2026-12-22 01:23:55.490274+05:30	2026-12-21 13:28:47.920335+05:30
230	8cd7e669b7fba6aca625cdf9ce28775b09d88bd09472925ac1c9488b4d8cd311	DEFAULT	admin	1	[]	BiCjaN05SzSxiJTTKm8p_x_k4E-EPFkLthGEZ-RIStg	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 13:21:46.947607+05:30	2026-12-21 13:21:52.618863+05:30	2026-12-21 13:51:52.618639+05:30	2026-12-22 01:21:46.998236+05:30	2026-12-21 13:21:52.625564+05:30
240	aea6f3f4a4796e95a2271d0e37dc9b0f46c6efedcc7e1525d43cf4eda7db50a5	DEFAULT	admin	1	[]	G4ZUb8g2_F0UtCZQHKvChau8FlId6lxpUXQ-k-Uyov8	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 13:48:57.532155+05:30	2026-12-21 13:52:17.187859+05:30	2026-12-21 14:22:17.187785+05:30	2026-12-22 01:48:57.58665+05:30	2026-12-21 13:52:17.194611+05:30
268	df3f1162ef67cf2dfa94c418e303f463b424662b18677894827bc4bf88dad8be	DEFAULT	admin	1	[]	WJWQDMRqQKMazmFyetBduvjCFb7oe9KX-CSkmjH4D3g	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-26 14:11:50.34172+05:30	2026-12-26 14:13:50.8541+05:30	2026-12-26 14:43:50.855249+05:30	2026-12-27 02:11:50.424437+05:30	\N
245	a3358ffde800d34b62286439fae01e0accedf7e6c665a50a14811022f7c684b8	DEFAULT	admin	1	[]	PgVSNyTR49_M3LEnfNkkWD6ztsvq_nVrmQQucaoRVeA	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 13:58:56.065834+05:30	2026-12-21 14:08:51.27726+05:30	2026-12-21 14:38:51.279742+05:30	2026-12-22 01:58:56.126799+05:30	2026-12-21 14:08:51.283094+05:30
231	ce63967cab321c41f8b8cc61da5cc540e45fd636a91663ffbc65840334635166	DEFAULT	admin	1	[]	7PXec4I6mFj5uWXrm-m7a8SrthamlFLKRhXTlGXTxH4	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-21 13:22:04.512075+05:30	2026-12-21 13:22:38.131199+05:30	2026-12-21 13:52:38.131356+05:30	2026-12-22 01:22:04.591993+05:30	2026-12-21 13:22:38.137376+05:30
270	02349a4d3d61b2817f103b9c74a98cac6f27cd388521329d2feb206f61a33f60	DEFAULT	admin	1	[]	AWmv2Ibr8KyO3f2mCCLXeuB0TPjSdsNQEAbC699sI8U	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-28 10:08:35.464792+05:30	2026-12-28 11:09:56.511304+05:30	2026-12-28 11:39:56.511293+05:30	2026-12-28 22:08:35.515649+05:30	2026-12-28 11:09:56.518542+05:30
271	5b607b545d925ac36afbfe41d6cef4485647134c0413d74e188b3ac3eaea296c	DEFAULT	admin	1	[]	Jq7V3u96PfuufqvJt0YemljYALT2I4VmQSEquZ2x1pU	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-28 11:10:03.874757+05:30	2026-12-28 11:21:04.304444+05:30	2026-12-28 11:51:04.30437+05:30	2026-12-28 23:10:03.925834+05:30	\N
272	644aff94c86bb4b09afc51f8fe496b0a96c54e1f255418cad10ac2eb7fca746d	DEFAULT	admin	1	[]	forvElMlrtMpX-NrLRyXV5FlfsZQDDZT7WaQox3klA4	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-28 12:15:26.80514+05:30	2026-12-28 13:06:30.752464+05:30	2026-12-28 13:36:30.753043+05:30	2026-12-29 00:15:26.857454+05:30	\N
273	265bb8f6183f39a500e180ccd78c9bda19eb237c4291d92efc807ace7fb6b54b	DEFAULT	admin	1	[]	TB2QsmdLSA6Mscb-He1YuAgckRFiaHE8OyI8YO_XYXc	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36	2026-12-28 12:43:35.513462+05:30	2026-12-28 13:46:32.195294+05:30	2026-12-28 14:16:32.19591+05:30	2026-12-29 00:43:35.567467+05:30	\N
\.


--
-- Name: md_bed_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_bed_category_id_seq', 51, true);


--
-- Name: md_bed_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_bed_id_seq', 29, true);


--
-- Name: md_bed_status_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_bed_status_id_seq', 39, true);


--
-- Name: md_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_category_id_seq', 8, false);


--
-- Name: md_department_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_department_id_seq', 6, true);


--
-- Name: md_designation_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_designation_id_seq', 24, true);


--
-- Name: md_employee_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_employee_id_seq', 28, true);


--
-- Name: md_manufacturer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_manufacturer_id_seq', 18, false);


--
-- Name: md_number_series_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_number_series_id_seq', 19, true);


--
-- Name: md_package_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_package_id_seq', 4, true);


--
-- Name: md_payment_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_payment_category_id_seq', 4, true);


--
-- Name: md_product_group_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_product_group_id_seq', 1, true);


--
-- Name: md_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_product_id_seq', 10, true);


--
-- Name: md_rate_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_rate_id_seq', 2, true);


--
-- Name: md_scheme_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_scheme_id_seq', 7, true);


--
-- Name: md_staff_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_staff_category_id_seq', 7, true);


--
-- Name: md_subcategory_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_subcategory_id_seq', 10, false);


--
-- Name: md_tenant_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_tenant_id_seq', 6, true);


--
-- Name: md_unit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_unit_id_seq', 4, false);


--
-- Name: md_vendor_banking_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_vendor_banking_id_seq', 2, false);


--
-- Name: md_vendor_contact_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_vendor_contact_id_seq', 2, false);


--
-- Name: md_vendor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_vendor_id_seq', 5, true);


--
-- Name: md_vendor_type_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_vendor_type_id_seq', 6, false);


--
-- Name: md_ward_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.md_ward_id_seq', 16, true);


--
-- Name: patient_lsm_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.patient_lsm_seq', 2, true);


--
-- Name: seq_bed_category_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_bed_category_code', 7, true);


--
-- Name: seq_bed_status_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_bed_status_code', 7, true);


--
-- Name: seq_category_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_category_code', 8, false);


--
-- Name: seq_damage_no; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_damage_no', 1, true);


--
-- Name: seq_department_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_department_code', 2, true);


--
-- Name: seq_designation_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_designation_code', 24, true);


--
-- Name: seq_group_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_group_code', 1, true);


--
-- Name: seq_issue_no; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_issue_no', 1, true);


--
-- Name: seq_manufacturer_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_manufacturer_code', 18, false);


--
-- Name: seq_payment_category_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_payment_category_code', 4, true);


--
-- Name: seq_product_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_product_code', 1, true);


--
-- Name: seq_return_no; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_return_no', 1, true);


--
-- Name: seq_scheme_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_scheme_code', 7, true);


--
-- Name: seq_staff_category_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_staff_category_code', 7, true);


--
-- Name: seq_stock_in_no; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_stock_in_no', 1, true);


--
-- Name: seq_subcategory_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_subcategory_code', 10, false);


--
-- Name: seq_tenant_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_tenant_code', 2, true);


--
-- Name: seq_unit_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_unit_code', 4, false);


--
-- Name: seq_vendor_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_vendor_code', 1, true);


--
-- Name: seq_ward_code; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.seq_ward_code', 15, true);


--
-- Name: td_admission_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_admission_audit_id_seq', 31, true);


--
-- Name: td_admission_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_admission_id_seq', 47, true);


--
-- Name: td_batch_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_batch_id_seq', 11, true);


--
-- Name: td_bed_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_bed_history_id_seq', 32, true);


--
-- Name: td_damage_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_damage_id_seq', 2, true);


--
-- Name: td_damage_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_damage_item_id_seq', 2, true);


--
-- Name: td_discharge_summary_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_discharge_summary_history_id_seq', 2, true);


--
-- Name: td_issue_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_issue_id_seq', 25, true);


--
-- Name: td_issue_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_issue_item_id_seq', 25, true);


--
-- Name: td_patient_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_patient_audit_id_seq', 14, true);


--
-- Name: td_patient_emergency_contact_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_patient_emergency_contact_id_seq', 7, true);


--
-- Name: td_patient_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_patient_id_seq', 33, true);


--
-- Name: td_patient_insurance_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_patient_insurance_id_seq', 2, true);


--
-- Name: td_patient_medical_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_patient_medical_history_id_seq', 1, false);


--
-- Name: td_return_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_return_id_seq', 4, true);


--
-- Name: td_return_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_return_item_id_seq', 4, true);


--
-- Name: td_sale_rate_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_sale_rate_id_seq', 4, true);


--
-- Name: td_stock_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_stock_id_seq', 15, true);


--
-- Name: td_stock_in_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_stock_in_id_seq', 11, true);


--
-- Name: td_stock_in_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_stock_in_item_id_seq', 11, true);


--
-- Name: td_stock_txn_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.td_stock_txn_id_seq', 42, true);


--
-- Name: md_hrms_department_dept_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.md_hrms_department_dept_id_seq', 6, true);


--
-- Name: md_hrms_designation_desig_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.md_hrms_designation_desig_id_seq', 12, true);


--
-- Name: md_hrms_employee_emp_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.md_hrms_employee_emp_id_seq', 78, true);


--
-- Name: md_menus_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.md_menus_id_seq', 187, true);


--
-- Name: md_role_permissions_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.md_role_permissions_id_seq', 97, true);


--
-- Name: md_roles_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.md_roles_id_seq', 1, true);


--
-- Name: td_user_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.td_user_id_seq', 119, true);


--
-- Name: td_user_login_history_event_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.td_user_login_history_event_id_seq', 294, true);


--
-- Name: td_user_roles_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.td_user_roles_id_seq', 2, true);


--
-- Name: td_user_session_id_seq; Type: SEQUENCE SET; Schema: usr; Owner: postgres
--

SELECT pg_catalog.setval('usr.td_user_session_id_seq', 273, true);


--
-- Name: md_bed_category md_bed_category_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed_category
    ADD CONSTRAINT md_bed_category_name_key UNIQUE (name);


--
-- Name: md_bed_category md_bed_category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed_category
    ADD CONSTRAINT md_bed_category_pkey PRIMARY KEY (id);


--
-- Name: md_bed md_bed_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_pkey PRIMARY KEY (id);


--
-- Name: md_bed_status md_bed_status_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed_status
    ADD CONSTRAINT md_bed_status_name_key UNIQUE (name);


--
-- Name: md_bed_status md_bed_status_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed_status
    ADD CONSTRAINT md_bed_status_pkey PRIMARY KEY (id);


--
-- Name: md_bed md_bed_ward_id_bed_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_ward_id_bed_no_key UNIQUE (ward_id, bed_no);


--
-- Name: md_category md_category_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_category
    ADD CONSTRAINT md_category_code_key UNIQUE (code);


--
-- Name: md_category md_category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_category
    ADD CONSTRAINT md_category_pkey PRIMARY KEY (id);


--
-- Name: md_department md_department_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_department
    ADD CONSTRAINT md_department_pkey PRIMARY KEY (id);


--
-- Name: md_department md_department_tenant_id_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_department
    ADD CONSTRAINT md_department_tenant_id_code_key UNIQUE (tenant_id, code);


--
-- Name: md_designation md_designation_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_designation
    ADD CONSTRAINT md_designation_code_key UNIQUE (code);


--
-- Name: md_designation md_designation_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_designation
    ADD CONSTRAINT md_designation_pkey PRIMARY KEY (id);


--
-- Name: md_employee md_employee_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_pkey PRIMARY KEY (id);


--
-- Name: md_employee md_employee_staff_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_staff_code_key UNIQUE (staff_code);


--
-- Name: md_manufacturer md_manufacturer_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_manufacturer
    ADD CONSTRAINT md_manufacturer_code_key UNIQUE (code);


--
-- Name: md_manufacturer md_manufacturer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_manufacturer
    ADD CONSTRAINT md_manufacturer_pkey PRIMARY KEY (id);


--
-- Name: md_number_series md_number_series_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_number_series
    ADD CONSTRAINT md_number_series_pkey PRIMARY KEY (id);


--
-- Name: md_number_series md_number_series_tenant_id_doc_type_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_number_series
    ADD CONSTRAINT md_number_series_tenant_id_doc_type_key UNIQUE (tenant_id, doc_type);


--
-- Name: md_package md_package_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_package
    ADD CONSTRAINT md_package_pkey PRIMARY KEY (id);


--
-- Name: md_payment_category md_payment_category_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_payment_category
    ADD CONSTRAINT md_payment_category_code_key UNIQUE (code);


--
-- Name: md_payment_category md_payment_category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_payment_category
    ADD CONSTRAINT md_payment_category_pkey PRIMARY KEY (id);


--
-- Name: md_product md_product_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_code_key UNIQUE (code);


--
-- Name: md_product_group md_product_group_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product_group
    ADD CONSTRAINT md_product_group_code_key UNIQUE (code);


--
-- Name: md_product_group md_product_group_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product_group
    ADD CONSTRAINT md_product_group_pkey PRIMARY KEY (id);


--
-- Name: md_product md_product_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_pkey PRIMARY KEY (id);


--
-- Name: md_rate md_rate_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_rate
    ADD CONSTRAINT md_rate_pkey PRIMARY KEY (id);


--
-- Name: md_scheme md_scheme_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_scheme
    ADD CONSTRAINT md_scheme_code_key UNIQUE (code);


--
-- Name: md_scheme md_scheme_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_scheme
    ADD CONSTRAINT md_scheme_pkey PRIMARY KEY (id);


--
-- Name: md_staff_category md_staff_category_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_staff_category
    ADD CONSTRAINT md_staff_category_code_key UNIQUE (code);


--
-- Name: md_staff_category md_staff_category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_staff_category
    ADD CONSTRAINT md_staff_category_pkey PRIMARY KEY (id);


--
-- Name: md_staff_code_counter md_staff_code_counter_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_staff_code_counter
    ADD CONSTRAINT md_staff_code_counter_pkey PRIMARY KEY (prefix);


--
-- Name: md_subcategory md_subcategory_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_subcategory
    ADD CONSTRAINT md_subcategory_code_key UNIQUE (code);


--
-- Name: md_subcategory md_subcategory_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_subcategory
    ADD CONSTRAINT md_subcategory_pkey PRIMARY KEY (id);


--
-- Name: md_tenant md_tenant_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_tenant
    ADD CONSTRAINT md_tenant_code_key UNIQUE (code);


--
-- Name: md_tenant md_tenant_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_tenant
    ADD CONSTRAINT md_tenant_pkey PRIMARY KEY (id);


--
-- Name: md_unit md_unit_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_unit
    ADD CONSTRAINT md_unit_code_key UNIQUE (code);


--
-- Name: md_unit md_unit_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_unit
    ADD CONSTRAINT md_unit_pkey PRIMARY KEY (id);


--
-- Name: md_vendor_banking md_vendor_banking_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor_banking
    ADD CONSTRAINT md_vendor_banking_pkey PRIMARY KEY (id);


--
-- Name: md_vendor md_vendor_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor
    ADD CONSTRAINT md_vendor_code_key UNIQUE (code);


--
-- Name: md_vendor_contact md_vendor_contact_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor_contact
    ADD CONSTRAINT md_vendor_contact_pkey PRIMARY KEY (id);


--
-- Name: md_vendor md_vendor_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor
    ADD CONSTRAINT md_vendor_pkey PRIMARY KEY (id);


--
-- Name: md_vendor_type md_vendor_type_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor_type
    ADD CONSTRAINT md_vendor_type_name_key UNIQUE (name);


--
-- Name: md_vendor_type md_vendor_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor_type
    ADD CONSTRAINT md_vendor_type_pkey PRIMARY KEY (id);


--
-- Name: md_ward md_ward_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_ward
    ADD CONSTRAINT md_ward_pkey PRIMARY KEY (id);


--
-- Name: md_ward md_ward_tenant_id_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_ward
    ADD CONSTRAINT md_ward_tenant_id_code_key UNIQUE (tenant_id, code);


--
-- Name: td_admission_audit td_admission_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission_audit
    ADD CONSTRAINT td_admission_audit_pkey PRIMARY KEY (id);


--
-- Name: td_admission td_admission_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_pkey PRIMARY KEY (id);


--
-- Name: td_batch td_batch_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_batch
    ADD CONSTRAINT td_batch_pkey PRIMARY KEY (id);


--
-- Name: td_batch td_batch_product_id_batch_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_batch
    ADD CONSTRAINT td_batch_product_id_batch_no_key UNIQUE (product_id, batch_no);


--
-- Name: td_bed_history td_bed_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_bed_history
    ADD CONSTRAINT td_bed_history_pkey PRIMARY KEY (id);


--
-- Name: td_damage td_damage_damage_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_damage
    ADD CONSTRAINT td_damage_damage_no_key UNIQUE (damage_no);


--
-- Name: td_damage_item td_damage_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_damage_item
    ADD CONSTRAINT td_damage_item_pkey PRIMARY KEY (id);


--
-- Name: td_damage td_damage_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_damage
    ADD CONSTRAINT td_damage_pkey PRIMARY KEY (id);


--
-- Name: td_discharge_summary_history td_discharge_summary_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_discharge_summary_history
    ADD CONSTRAINT td_discharge_summary_history_pkey PRIMARY KEY (id);


--
-- Name: td_discharge_summary td_discharge_summary_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_discharge_summary
    ADD CONSTRAINT td_discharge_summary_pkey PRIMARY KEY (admission_id);


--
-- Name: td_issue td_issue_issue_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_issue_no_key UNIQUE (issue_no);


--
-- Name: td_issue_item td_issue_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue_item
    ADD CONSTRAINT td_issue_item_pkey PRIMARY KEY (id);


--
-- Name: td_issue td_issue_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_pkey PRIMARY KEY (id);


--
-- Name: td_number_counter td_number_counter_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_number_counter
    ADD CONSTRAINT td_number_counter_pkey PRIMARY KEY (series_id, fin_year);


--
-- Name: td_patient_audit td_patient_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_audit
    ADD CONSTRAINT td_patient_audit_pkey PRIMARY KEY (id);


--
-- Name: td_patient_emergency_contact td_patient_emergency_contact_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_emergency_contact
    ADD CONSTRAINT td_patient_emergency_contact_pkey PRIMARY KEY (id);


--
-- Name: td_patient_insurance td_patient_insurance_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_insurance
    ADD CONSTRAINT td_patient_insurance_pkey PRIMARY KEY (id);


--
-- Name: td_patient td_patient_lsm_patient_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_lsm_patient_id_key UNIQUE (lsm_patient_id);


--
-- Name: td_patient_medical_history td_patient_medical_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_medical_history
    ADD CONSTRAINT td_patient_medical_history_pkey PRIMARY KEY (id);


--
-- Name: td_patient td_patient_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_pkey PRIMARY KEY (id);


--
-- Name: td_patient td_patient_tenant_id_hospital_uhid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_tenant_id_hospital_uhid_key UNIQUE (tenant_id, hospital_uhid);


--
-- Name: td_return_item td_return_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_return_item
    ADD CONSTRAINT td_return_item_pkey PRIMARY KEY (id);


--
-- Name: td_return td_return_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_return
    ADD CONSTRAINT td_return_pkey PRIMARY KEY (id);


--
-- Name: td_return td_return_return_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_return
    ADD CONSTRAINT td_return_return_no_key UNIQUE (return_no);


--
-- Name: td_sale_rate td_sale_rate_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_sale_rate
    ADD CONSTRAINT td_sale_rate_pkey PRIMARY KEY (id);


--
-- Name: td_stock_in td_stock_in_entry_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in
    ADD CONSTRAINT td_stock_in_entry_no_key UNIQUE (entry_no);


--
-- Name: td_stock_in_item td_stock_in_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in_item
    ADD CONSTRAINT td_stock_in_item_pkey PRIMARY KEY (id);


--
-- Name: td_stock_in td_stock_in_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in
    ADD CONSTRAINT td_stock_in_pkey PRIMARY KEY (id);


--
-- Name: td_stock td_stock_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_pkey PRIMARY KEY (id);


--
-- Name: td_stock td_stock_tenant_id_product_id_batch_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_tenant_id_product_id_batch_id_key UNIQUE NULLS NOT DISTINCT (tenant_id, product_id, batch_id);


--
-- Name: td_stock_txn td_stock_txn_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_pkey PRIMARY KEY (id);


--
-- Name: md_menus PK_2069221287ac86e31548e1017f9; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_menus
    ADD CONSTRAINT "PK_2069221287ac86e31548e1017f9" PRIMARY KEY (id);


--
-- Name: td_user_session PK_36a952a929247bd22ffd50f48fd; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user_session
    ADD CONSTRAINT "PK_36a952a929247bd22ffd50f48fd" PRIMARY KEY (id);


--
-- Name: md_roles PK_372d626f9df591320cdca78c1c2; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_roles
    ADD CONSTRAINT "PK_372d626f9df591320cdca78c1c2" PRIMARY KEY (id);


--
-- Name: md_role_permissions PK_647089446dac723a45550eb50ca; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_role_permissions
    ADD CONSTRAINT "PK_647089446dac723a45550eb50ca" PRIMARY KEY (id);


--
-- Name: td_user_login_history PK_e23130844de483120eb9f4c0e52; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user_login_history
    ADD CONSTRAINT "PK_e23130844de483120eb9f4c0e52" PRIMARY KEY (event_id);


--
-- Name: td_user_roles PK_f7e0f83deebb63f608791d03555; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user_roles
    ADD CONSTRAINT "PK_f7e0f83deebb63f608791d03555" PRIMARY KEY (id);


--
-- Name: md_menus UQ_05fec473a1e871bb85f156fbc17; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_menus
    ADD CONSTRAINT "UQ_05fec473a1e871bb85f156fbc17" UNIQUE (menu, submenu);


--
-- Name: td_user_session UQ_311ba669149f985339d795e3da2; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user_session
    ADD CONSTRAINT "UQ_311ba669149f985339d795e3da2" UNIQUE (session_hash);


--
-- Name: td_user_roles UQ_6369d3980ec23617d72d15c73e8; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user_roles
    ADD CONSTRAINT "UQ_6369d3980ec23617d72d15c73e8" UNIQUE (tenant_id, user_id, role_id);


--
-- Name: md_role_permissions UQ_d48642e1cd85f009fe979d3afee; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_role_permissions
    ADD CONSTRAINT "UQ_d48642e1cd85f009fe979d3afee" UNIQUE (role_id, menu, submenu);


--
-- Name: td_user UQ_df49c8c5ad50e92e27e2a540a73; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user
    ADD CONSTRAINT "UQ_df49c8c5ad50e92e27e2a540a73" UNIQUE (user_id);


--
-- Name: md_hrms_department md_hrms_department_pkey; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_hrms_department
    ADD CONSTRAINT md_hrms_department_pkey PRIMARY KEY (dept_id);


--
-- Name: md_hrms_designation md_hrms_designation_pkey; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_hrms_designation
    ADD CONSTRAINT md_hrms_designation_pkey PRIMARY KEY (desig_id);


--
-- Name: md_hrms_employee md_hrms_employee_emp_code_key; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_hrms_employee
    ADD CONSTRAINT md_hrms_employee_emp_code_key UNIQUE (emp_code);


--
-- Name: md_hrms_employee md_hrms_employee_pkey; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_hrms_employee
    ADD CONSTRAINT md_hrms_employee_pkey PRIMARY KEY (emp_id);


--
-- Name: td_user td_user_pkey; Type: CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.td_user
    ADD CONSTRAINT td_user_pkey PRIMARY KEY (id);


--
-- Name: uq_admission_ip_open; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_admission_ip_open ON public.td_admission USING btree (tenant_id, upper((ip_number)::text)) WHERE (((status)::text <> 'Cancelled'::text) AND ((discharge_type)::text IS DISTINCT FROM 'Transferred to another department'::text));


--
-- Name: uq_admission_one_bed; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_admission_one_bed ON public.td_bed_history USING btree (admission_id) WHERE (to_at IS NULL);


--
-- Name: uq_admission_open; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_admission_open ON public.td_admission USING btree (tenant_id, patient_id) WHERE ((status)::text = 'Admitted'::text);


--
-- Name: uq_bed_category_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_bed_category_code ON public.md_bed_category USING btree (code);


--
-- Name: uq_bed_category_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_bed_category_name ON public.md_bed_category USING btree (lower((name)::text));


--
-- Name: uq_bed_one_patient; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_bed_one_patient ON public.td_bed_history USING btree (bed_id) WHERE (to_at IS NULL);


--
-- Name: uq_bed_status_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_bed_status_code ON public.md_bed_status USING btree (code);


--
-- Name: uq_bed_status_default; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_bed_status_default ON public.md_bed_status USING btree (is_default) WHERE is_default;


--
-- Name: uq_bed_status_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_bed_status_name ON public.md_bed_status USING btree (lower((name)::text));


--
-- Name: uq_designation_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_designation_name ON public.md_designation USING btree (staff_category_id, lower((name)::text));


--
-- Name: uq_number_series_prefix; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_number_series_prefix ON public.md_number_series USING btree (upper((prefix)::text));


--
-- Name: uq_payment_category_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_payment_category_name ON public.md_payment_category USING btree (lower((name)::text));


--
-- Name: uq_product_barcode; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_product_barcode ON public.md_product USING btree (barcode);


--
-- Name: uq_product_code_ci; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_product_code_ci ON public.md_product USING btree (lower((code)::text));


--
-- Name: uq_sale_rate_batch; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_sale_rate_batch ON public.td_sale_rate USING btree (tenant_id, product_id, batch_id, effective_from) NULLS NOT DISTINCT;


--
-- Name: uq_scheme_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_scheme_name ON public.md_scheme USING btree (payment_category_id, lower((name)::text));


--
-- Name: uq_staff_category_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_staff_category_name ON public.md_staff_category USING btree (lower((name)::text));


--
-- Name: uq_staff_category_prefix; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_staff_category_prefix ON public.md_staff_category USING btree (code_prefix);


--
-- Name: IDX_1ff766f322e8c4cfe20adf9934; Type: INDEX; Schema: usr; Owner: postgres
--

CREATE INDEX "IDX_1ff766f322e8c4cfe20adf9934" ON usr.td_user_roles USING btree (user_id);


--
-- Name: IDX_78b0f08659dc0a4d292a13edae; Type: INDEX; Schema: usr; Owner: postgres
--

CREATE INDEX "IDX_78b0f08659dc0a4d292a13edae" ON usr.td_user_roles USING btree (role_id);


--
-- Name: IDX_844bf255a05e69efe5349c327b; Type: INDEX; Schema: usr; Owner: postgres
--

CREATE INDEX "IDX_844bf255a05e69efe5349c327b" ON usr.md_menus USING btree (sort_order);


--
-- Name: idx_td_user_login_history_user_time; Type: INDEX; Schema: usr; Owner: postgres
--

CREATE INDEX idx_td_user_login_history_user_time ON usr.td_user_login_history USING btree (tenant_id, user_id, occurred_at);


--
-- Name: idx_td_user_session_active; Type: INDEX; Schema: usr; Owner: postgres
--

CREATE INDEX idx_td_user_session_active ON usr.td_user_session USING btree (tenant_id, user_id) WHERE (revoked_at IS NULL);


--
-- Name: idx_td_user_session_cleanup; Type: INDEX; Schema: usr; Owner: postgres
--

CREATE INDEX idx_td_user_session_cleanup ON usr.td_user_session USING btree (idle_expires_at, absolute_expires_at, revoked_at);


--
-- Name: md_bed md_bed_bed_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_bed_category_id_fkey FOREIGN KEY (bed_category_id) REFERENCES public.md_bed_category(id);


--
-- Name: md_bed md_bed_bed_status_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_bed_status_id_fkey FOREIGN KEY (bed_status_id) REFERENCES public.md_bed_status(id);


--
-- Name: md_bed md_bed_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_bed md_bed_ward_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_bed
    ADD CONSTRAINT md_bed_ward_id_fkey FOREIGN KEY (ward_id) REFERENCES public.md_ward(id);


--
-- Name: md_department md_department_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_department
    ADD CONSTRAINT md_department_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_designation md_designation_staff_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_designation
    ADD CONSTRAINT md_designation_staff_category_id_fkey FOREIGN KEY (staff_category_id) REFERENCES public.md_staff_category(id);


--
-- Name: md_employee md_employee_designation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_designation_id_fkey FOREIGN KEY (designation_id) REFERENCES public.md_designation(id);


--
-- Name: md_employee md_employee_staff_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_staff_category_id_fkey FOREIGN KEY (staff_category_id) REFERENCES public.md_staff_category(id);


--
-- Name: md_employee md_employee_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_employee
    ADD CONSTRAINT md_employee_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_number_series md_number_series_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_number_series
    ADD CONSTRAINT md_number_series_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_package md_package_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_package
    ADD CONSTRAINT md_package_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_product md_product_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.md_category(id);


--
-- Name: md_product md_product_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_group_id_fkey FOREIGN KEY (group_id) REFERENCES public.md_product_group(id);


--
-- Name: md_product_group md_product_group_subcategory_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product_group
    ADD CONSTRAINT md_product_group_subcategory_id_fkey FOREIGN KEY (subcategory_id) REFERENCES public.md_subcategory(id);


--
-- Name: md_product md_product_manufacturer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_manufacturer_id_fkey FOREIGN KEY (manufacturer_id) REFERENCES public.md_manufacturer(id);


--
-- Name: md_product md_product_subcategory_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_subcategory_id_fkey FOREIGN KEY (subcategory_id) REFERENCES public.md_subcategory(id);


--
-- Name: md_product md_product_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_unit_id_fkey FOREIGN KEY (unit_id) REFERENCES public.md_unit(id);


--
-- Name: md_product md_product_vendor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_product
    ADD CONSTRAINT md_product_vendor_id_fkey FOREIGN KEY (vendor_id) REFERENCES public.md_vendor(id);


--
-- Name: md_rate md_rate_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_rate
    ADD CONSTRAINT md_rate_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_scheme md_scheme_payment_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_scheme
    ADD CONSTRAINT md_scheme_payment_category_id_fkey FOREIGN KEY (payment_category_id) REFERENCES public.md_payment_category(id);


--
-- Name: md_subcategory md_subcategory_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_subcategory
    ADD CONSTRAINT md_subcategory_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.md_category(id);


--
-- Name: md_vendor_banking md_vendor_banking_vendor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor_banking
    ADD CONSTRAINT md_vendor_banking_vendor_id_fkey FOREIGN KEY (vendor_id) REFERENCES public.md_vendor(id) ON DELETE CASCADE;


--
-- Name: md_vendor_contact md_vendor_contact_vendor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor_contact
    ADD CONSTRAINT md_vendor_contact_vendor_id_fkey FOREIGN KEY (vendor_id) REFERENCES public.md_vendor(id) ON DELETE CASCADE;


--
-- Name: md_vendor md_vendor_vendor_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_vendor
    ADD CONSTRAINT md_vendor_vendor_type_id_fkey FOREIGN KEY (vendor_type_id) REFERENCES public.md_vendor_type(id);


--
-- Name: md_ward md_ward_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_ward
    ADD CONSTRAINT md_ward_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.md_department(id);


--
-- Name: md_ward md_ward_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.md_ward
    ADD CONSTRAINT md_ward_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_admission_audit td_admission_audit_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission_audit
    ADD CONSTRAINT td_admission_audit_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_admission(id);


--
-- Name: td_admission td_admission_doctor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_doctor_id_fkey FOREIGN KEY (doctor_id) REFERENCES public.md_employee(id);


--
-- Name: td_admission td_admission_nurse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_nurse_id_fkey FOREIGN KEY (nurse_id) REFERENCES public.md_employee(id);


--
-- Name: td_admission td_admission_package_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_package_id_fkey FOREIGN KEY (package_id) REFERENCES public.md_package(id);


--
-- Name: td_admission td_admission_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id);


--
-- Name: td_admission td_admission_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_admission
    ADD CONSTRAINT td_admission_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_batch td_batch_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_batch
    ADD CONSTRAINT td_batch_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_bed_history td_bed_history_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_bed_history
    ADD CONSTRAINT td_bed_history_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_admission(id);


--
-- Name: td_bed_history td_bed_history_bed_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_bed_history
    ADD CONSTRAINT td_bed_history_bed_id_fkey FOREIGN KEY (bed_id) REFERENCES public.md_bed(id);


--
-- Name: td_damage_item td_damage_item_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_damage_item
    ADD CONSTRAINT td_damage_item_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_damage_item td_damage_item_damage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_damage_item
    ADD CONSTRAINT td_damage_item_damage_id_fkey FOREIGN KEY (damage_id) REFERENCES public.td_damage(id);


--
-- Name: td_damage_item td_damage_item_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_damage_item
    ADD CONSTRAINT td_damage_item_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_damage td_damage_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_damage
    ADD CONSTRAINT td_damage_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_discharge_summary td_discharge_summary_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_discharge_summary
    ADD CONSTRAINT td_discharge_summary_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_admission(id);


--
-- Name: td_discharge_summary_history td_discharge_summary_history_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_discharge_summary_history
    ADD CONSTRAINT td_discharge_summary_history_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_discharge_summary(admission_id);


--
-- Name: td_issue td_issue_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_admission_id_fkey FOREIGN KEY (admission_id) REFERENCES public.td_admission(id);


--
-- Name: td_issue_item td_issue_item_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue_item
    ADD CONSTRAINT td_issue_item_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_issue_item td_issue_item_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue_item
    ADD CONSTRAINT td_issue_item_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.td_issue(id);


--
-- Name: td_issue_item td_issue_item_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue_item
    ADD CONSTRAINT td_issue_item_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_issue td_issue_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id);


--
-- Name: td_issue td_issue_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_issue
    ADD CONSTRAINT td_issue_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_number_counter td_number_counter_series_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_number_counter
    ADD CONSTRAINT td_number_counter_series_id_fkey FOREIGN KEY (series_id) REFERENCES public.md_number_series(id);


--
-- Name: td_patient_emergency_contact td_patient_emergency_contact_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_emergency_contact
    ADD CONSTRAINT td_patient_emergency_contact_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id) ON DELETE CASCADE;


--
-- Name: td_patient_insurance td_patient_insurance_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_insurance
    ADD CONSTRAINT td_patient_insurance_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id) ON DELETE CASCADE;


--
-- Name: td_patient_insurance td_patient_insurance_scheme_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_insurance
    ADD CONSTRAINT td_patient_insurance_scheme_id_fkey FOREIGN KEY (scheme_id) REFERENCES public.md_scheme(id);


--
-- Name: td_patient_medical_history td_patient_medical_history_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient_medical_history
    ADD CONSTRAINT td_patient_medical_history_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.td_patient(id) ON DELETE CASCADE;


--
-- Name: td_patient td_patient_merged_into_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_merged_into_fkey FOREIGN KEY (merged_into) REFERENCES public.td_patient(id);


--
-- Name: td_patient td_patient_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_patient
    ADD CONSTRAINT td_patient_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_return td_return_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_return
    ADD CONSTRAINT td_return_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.td_issue(id);


--
-- Name: td_return_item td_return_item_issue_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_return_item
    ADD CONSTRAINT td_return_item_issue_item_id_fkey FOREIGN KEY (issue_item_id) REFERENCES public.td_issue_item(id);


--
-- Name: td_return_item td_return_item_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_return_item
    ADD CONSTRAINT td_return_item_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.td_return(id);


--
-- Name: td_return td_return_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_return
    ADD CONSTRAINT td_return_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_sale_rate td_sale_rate_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_sale_rate
    ADD CONSTRAINT td_sale_rate_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_sale_rate td_sale_rate_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_sale_rate
    ADD CONSTRAINT td_sale_rate_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_sale_rate td_sale_rate_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_sale_rate
    ADD CONSTRAINT td_sale_rate_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_stock td_stock_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_stock_in_item td_stock_in_item_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in_item
    ADD CONSTRAINT td_stock_in_item_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_stock_in_item td_stock_in_item_stock_in_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in_item
    ADD CONSTRAINT td_stock_in_item_stock_in_id_fkey FOREIGN KEY (stock_in_id) REFERENCES public.td_stock_in(id) ON DELETE CASCADE;


--
-- Name: td_stock_in_item td_stock_in_item_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in_item
    ADD CONSTRAINT td_stock_in_item_unit_id_fkey FOREIGN KEY (unit_id) REFERENCES public.md_unit(id);


--
-- Name: td_stock_in td_stock_in_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in
    ADD CONSTRAINT td_stock_in_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_stock_in td_stock_in_vendor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_in
    ADD CONSTRAINT td_stock_in_vendor_id_fkey FOREIGN KEY (vendor_id) REFERENCES public.md_vendor(id);


--
-- Name: td_stock td_stock_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_stock td_stock_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock
    ADD CONSTRAINT td_stock_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: td_stock_txn td_stock_txn_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.td_batch(id);


--
-- Name: td_stock_txn td_stock_txn_damage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_damage_id_fkey FOREIGN KEY (damage_id) REFERENCES public.td_damage(id);


--
-- Name: td_stock_txn td_stock_txn_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.td_issue(id);


--
-- Name: td_stock_txn td_stock_txn_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.md_product(id);


--
-- Name: td_stock_txn td_stock_txn_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.td_return(id);


--
-- Name: td_stock_txn td_stock_txn_stock_in_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_stock_in_id_fkey FOREIGN KEY (stock_in_id) REFERENCES public.td_stock_in(id);


--
-- Name: td_stock_txn td_stock_txn_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.td_stock_txn
    ADD CONSTRAINT td_stock_txn_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.md_tenant(id);


--
-- Name: md_role_permissions FK_f84dd02571f6b59b49fa52d2654; Type: FK CONSTRAINT; Schema: usr; Owner: postgres
--

ALTER TABLE ONLY usr.md_role_permissions
    ADD CONSTRAINT "FK_f84dd02571f6b59b49fa52d2654" FOREIGN KEY (role_id) REFERENCES usr.md_roles(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict cYWMqAUtw4RGbctTEUgI5UjrNEv0rxUMG5ZyEHnpN2BhIeKgfbSQ65Q963NJNRH

