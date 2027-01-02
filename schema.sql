-- HMS schema (hms_db). Idempotent.
CREATE TABLE IF NOT EXISTS md_tenant (
  id SERIAL PRIMARY KEY,
  code VARCHAR(30) UNIQUE NOT NULL,
  name VARCHAR(150) NOT NULL,
  tenant_type VARCHAR(20) NOT NULL DEFAULT 'HOSPITAL',   -- HOSPITAL | OPERATOR
  address TEXT, phone VARCHAR(20), email VARCHAR(120),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(50), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS md_department (
  id SERIAL PRIMARY KEY,
  tenant_id INT NOT NULL REFERENCES md_tenant(id),
  code VARCHAR(30) NOT NULL, name VARCHAR(150) NOT NULL, description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(50), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, code)
);
CREATE TABLE IF NOT EXISTS md_bed_category (
  id SERIAL PRIMARY KEY, name VARCHAR(50) UNIQUE NOT NULL, sort_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE TABLE IF NOT EXISTS md_bed_status (
  id SERIAL PRIMARY KEY, name VARCHAR(30) UNIQUE NOT NULL, description TEXT,
  is_default BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE TABLE IF NOT EXISTS md_ward (
  id SERIAL PRIMARY KEY,
  tenant_id INT NOT NULL REFERENCES md_tenant(id),
  department_id INT NOT NULL REFERENCES md_department(id),
  code VARCHAR(30) NOT NULL, name VARCHAR(150) NOT NULL,
  total_beds INT NOT NULL CHECK (total_beds >= 0),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(50), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, code)
);
CREATE TABLE IF NOT EXISTS md_bed (
  id SERIAL PRIMARY KEY,
  tenant_id INT NOT NULL REFERENCES md_tenant(id),
  ward_id INT NOT NULL REFERENCES md_ward(id),
  bed_no VARCHAR(20) NOT NULL,
  bed_category_id INT NOT NULL REFERENCES md_bed_category(id),
  bed_status_id INT NOT NULL REFERENCES md_bed_status(id),
  remarks TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(50), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (ward_id, bed_no)
);
CREATE SEQUENCE IF NOT EXISTS patient_lsm_seq START 1;
CREATE TABLE IF NOT EXISTS td_patient (
  id SERIAL PRIMARY KEY,
  tenant_id INT NOT NULL REFERENCES md_tenant(id),
  lsm_patient_id VARCHAR(20) UNIQUE NOT NULL,
  hospital_uhid VARCHAR(50) NOT NULL,
  registration_date DATE NOT NULL DEFAULT CURRENT_DATE,
  abha_no VARCHAR(14),
  title VARCHAR(10) NOT NULL, first_name VARCHAR(80) NOT NULL, middle_name VARCHAR(80), last_name VARCHAR(80),
  gender VARCHAR(15) NOT NULL, date_of_birth DATE, age_estimated BOOLEAN NOT NULL DEFAULT FALSE,
  marital_status VARCHAR(20), guardian_name VARCHAR(150), blood_group VARCHAR(10), occupation VARCHAR(100),
  photo TEXT,
  mobile VARCHAR(10) NOT NULL, alt_mobile VARCHAR(10), email VARCHAR(120),
  address_line1 VARCHAR(200) NOT NULL, address_line2 VARCHAR(200), city VARCHAR(100) NOT NULL,
  district VARCHAR(100) NOT NULL, state VARCHAR(100) NOT NULL, pin_code VARCHAR(6) NOT NULL, country VARCHAR(60) NOT NULL DEFAULT 'India',
  id_type VARCHAR(30), id_number VARCHAR(30), id_upload TEXT,
  known_allergies VARCHAR(10) NOT NULL, allergy_details JSONB NOT NULL DEFAULT '[]',
  current_medications TEXT, smoking_alcohol VARCHAR(10),
  referred_by_doctor VARCHAR(150), referring_hospital VARCHAR(200),
  patient_status VARCHAR(15) NOT NULL DEFAULT 'Active',
  incomplete_registration BOOLEAN NOT NULL DEFAULT FALSE,
  merged_into INT REFERENCES td_patient(id),
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  modified_by VARCHAR(50), modified_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, hospital_uhid)
);
CREATE TABLE IF NOT EXISTS td_patient_emergency_contact (
  id SERIAL PRIMARY KEY, patient_id INT NOT NULL REFERENCES td_patient(id) ON DELETE CASCADE,
  name VARCHAR(150) NOT NULL, relationship VARCHAR(30) NOT NULL, mobile VARCHAR(10) NOT NULL,
  address TEXT, is_primary BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE TABLE IF NOT EXISTS td_patient_insurance (
  id SERIAL PRIMARY KEY, patient_id INT NOT NULL REFERENCES td_patient(id) ON DELETE CASCADE,
  coverage_type VARCHAR(20) NOT NULL, scheme_name VARCHAR(150) NOT NULL, tpa VARCHAR(150),
  card_no VARCHAR(60) NOT NULL, member_id VARCHAR(60), policy_holder VARCHAR(150), holder_relationship VARCHAR(30),
  sum_insured NUMERIC(14,2), valid_from DATE, valid_till DATE, card_upload TEXT
);
CREATE TABLE IF NOT EXISTS td_patient_medical_history (
  id SERIAL PRIMARY KEY, patient_id INT NOT NULL REFERENCES td_patient(id) ON DELETE CASCADE,
  condition VARCHAR(150) NOT NULL, since_year INT, remarks TEXT
);
CREATE TABLE IF NOT EXISTS td_patient_audit (
  id BIGSERIAL PRIMARY KEY, patient_id INT NOT NULL, field VARCHAR(80) NOT NULL,
  old_value TEXT, new_value TEXT, changed_by VARCHAR(50), changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO md_bed_category(name, sort_order) VALUES
 ('General',1),('Semi-Private',2),('Private',3),('ICU',4),('CTICU',5),('HDU',6) ON CONFLICT DO NOTHING;
INSERT INTO md_bed_status(name, description, is_default) VALUES
 ('Vacant','Bed is vacant by default',TRUE),
 ('Occupied','Patient is admitted to the bed',FALSE),
 ('Transferred','Bed transferred to another ward',FALSE),
 ('Repair','Bed under maintenance work',FALSE) ON CONFLICT DO NOTHING;
INSERT INTO md_tenant(code,name,tenant_type) SELECT 'KPC','KPC Hospital','HOSPITAL' WHERE NOT EXISTS (SELECT 1 FROM md_tenant);
INSERT INTO md_department(tenant_id,code,name)
 SELECT id,'CTVS','Cardio Thoracic & Vascular Surgery (CTVS)' FROM md_tenant WHERE name='KPC Hospital' AND NOT EXISTS (SELECT 1 FROM md_department);

-- Bed status master extensions
ALTER TABLE md_bed_status ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE md_bed_status ADD COLUMN IF NOT EXISTS is_system BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE md_bed_status ADD COLUMN IF NOT EXISTS color VARCHAR(10) NOT NULL DEFAULT 'slate';
ALTER TABLE md_bed_status ADD COLUMN IF NOT EXISTS created_by VARCHAR(50);
ALTER TABLE md_bed_status ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT now();
ALTER TABLE md_bed_status ADD COLUMN IF NOT EXISTS updated_by VARCHAR(50);
ALTER TABLE md_bed_status ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT now();
UPDATE md_bed_status SET is_system = TRUE, color = CASE name WHEN 'Vacant' THEN 'green' WHEN 'Occupied' THEN 'red' WHEN 'Transferred' THEN 'amber' ELSE 'slate' END
 WHERE name IN ('Vacant','Occupied','Transferred','Repair');
CREATE UNIQUE INDEX IF NOT EXISTS uq_bed_status_name ON md_bed_status (lower(name));
CREATE UNIQUE INDEX IF NOT EXISTS uq_bed_status_default ON md_bed_status (is_default) WHERE is_default;

-- Bed category master extensions
ALTER TABLE md_bed_category ADD COLUMN IF NOT EXISTS description TEXT;
ALTER TABLE md_bed_category ADD COLUMN IF NOT EXISTS created_by VARCHAR(50);
ALTER TABLE md_bed_category ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT now();
ALTER TABLE md_bed_category ADD COLUMN IF NOT EXISTS updated_by VARCHAR(50);
ALTER TABLE md_bed_category ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT now();
CREATE UNIQUE INDEX IF NOT EXISTS uq_bed_category_name ON md_bed_category (lower(name));

-- Auto-generated master codes
CREATE SEQUENCE IF NOT EXISTS seq_tenant_code;
CREATE SEQUENCE IF NOT EXISTS seq_department_code;
CREATE SEQUENCE IF NOT EXISTS seq_ward_code;
CREATE SEQUENCE IF NOT EXISTS seq_bed_category_code;
CREATE SEQUENCE IF NOT EXISTS seq_bed_status_code;
ALTER TABLE md_bed_category ADD COLUMN IF NOT EXISTS code VARCHAR(20);
ALTER TABLE md_bed_status ADD COLUMN IF NOT EXISTS code VARCHAR(20);
UPDATE md_bed_category SET code = 'BCT-' || lpad(nextval('seq_bed_category_code')::text, 4, '0') WHERE code IS NULL;
UPDATE md_bed_status   SET code = 'BST-' || lpad(nextval('seq_bed_status_code')::text, 4, '0') WHERE code IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_bed_category_code ON md_bed_category (code);
CREATE UNIQUE INDEX IF NOT EXISTS uq_bed_status_code ON md_bed_status (code);

-- Normalise any hand-typed codes to the auto-generated format (idempotent)
UPDATE md_tenant     SET code = 'TNT-' || lpad(nextval('seq_tenant_code')::text, 4, '0')     WHERE code !~ '^TNT-\d+$';
UPDATE md_department SET code = 'DEP-' || lpad(nextval('seq_department_code')::text, 4, '0') WHERE code !~ '^DEP-\d+$';
UPDATE md_ward       SET code = 'WRD-' || lpad(nextval('seq_ward_code')::text, 4, '0')       WHERE code !~ '^WRD-\d+$';

-- Payment category & scheme masters
CREATE SEQUENCE IF NOT EXISTS seq_payment_category_code;
CREATE SEQUENCE IF NOT EXISTS seq_scheme_code;
CREATE TABLE IF NOT EXISTS md_payment_category (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE,
  name VARCHAR(60) NOT NULL, description TEXT, sort_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(50), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_payment_category_name ON md_payment_category (lower(name));
CREATE TABLE IF NOT EXISTS md_scheme (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE,
  payment_category_id INT NOT NULL REFERENCES md_payment_category(id),
  name VARCHAR(100) NOT NULL, description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(50), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_scheme_name ON md_scheme (payment_category_id, lower(name));
ALTER TABLE td_patient_insurance ADD COLUMN IF NOT EXISTS scheme_id INT REFERENCES md_scheme(id);

INSERT INTO md_payment_category(code,name,sort_order)
 SELECT 'PCT-' || lpad(nextval('seq_payment_category_code')::text, 4, '0'), v.name, v.ord
 FROM (VALUES ('Govt Scheme',1),('Insurance',2),('Corporate',3)) v(name, ord)
 WHERE NOT EXISTS (SELECT 1 FROM md_payment_category);
INSERT INTO md_scheme(code,payment_category_id,name,description)
 SELECT 'SCH-' || lpad(nextval('seq_scheme_code')::text, 4, '0'), c.id, v.name, v.descr
 FROM md_payment_category c, (VALUES
   ('PM-JAY','Ayushman Bharat Pradhan Mantri Jan Arogya Yojana'),
   ('WBHS','West Bengal Health Scheme'),
   ('CGHS','Central Government Health Scheme'),
   ('ECHS','Ex-Servicemen Contributory Health Scheme'),
   ('ESIC','Employees'' State Insurance Corporation')) v(name, descr)
 WHERE c.name = 'Govt Scheme' AND NOT EXISTS (SELECT 1 FROM md_scheme);

-- Medical staff category master
CREATE SEQUENCE IF NOT EXISTS seq_staff_category_code;
CREATE TABLE IF NOT EXISTS md_staff_category (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE,
  name VARCHAR(60) NOT NULL, description TEXT, sort_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(50), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_staff_category_name ON md_staff_category (lower(name));
INSERT INTO md_staff_category(code,name,sort_order)
 SELECT 'MSC-' || lpad(nextval('seq_staff_category_code')::text, 4, '0'), v.name, v.ord
 FROM (VALUES ('Doctor',1),('Nurse',2),('Allied Health',3),('Pharmacy',4),('Support',5)) v(name, ord)
 WHERE NOT EXISTS (SELECT 1 FROM md_staff_category);

-- HRMS: staff category prefix, designation master, employee master
ALTER TABLE md_staff_category ADD COLUMN IF NOT EXISTS code_prefix VARCHAR(4);
UPDATE md_staff_category SET code_prefix = CASE name WHEN 'Doctor' THEN 'DR' WHEN 'Nurse' THEN 'NS' WHEN 'Allied Health' THEN 'AH' WHEN 'Pharmacy' THEN 'PH' WHEN 'Support' THEN 'SP' END
 WHERE code_prefix IS NULL AND name IN ('Doctor','Nurse','Allied Health','Pharmacy','Support');
UPDATE md_staff_category SET code_prefix = upper(left(regexp_replace(name,'[^A-Za-z]','','g'),2)) || id WHERE code_prefix IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_staff_category_prefix ON md_staff_category (code_prefix);

CREATE SEQUENCE IF NOT EXISTS seq_designation_code;
CREATE TABLE IF NOT EXISTS md_designation (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE,
  staff_category_id INT NOT NULL REFERENCES md_staff_category(id),
  name VARCHAR(100) NOT NULL, is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(50), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_designation_name ON md_designation (staff_category_id, lower(name));
INSERT INTO md_designation(code, staff_category_id, name)
 SELECT 'DSG-' || lpad(nextval('seq_designation_code')::text, 4, '0'), c.id, v.dname
 FROM (VALUES
  ('Doctor','CTVS Consultant Surgeon'),('Doctor','Cardiac Anaesthetist'),('Doctor','Intensivist'),('Doctor','Cardiologist'),('Doctor','Resident / RMO'),('Doctor','Duty Medical Officer'),
  ('Nurse','Nursing Superintendent'),('Nurse','Sister / Nurse In-Charge'),('Nurse','ICU Staff Nurse'),('Nurse','OT / Scrub Nurse'),('Nurse','Ward Staff Nurse'),
  ('Allied Health','Perfusionist'),('Allied Health','OT Technician'),('Allied Health','Anaesthesia Technician'),('Allied Health','Cath Lab Technician'),
  ('Allied Health','Respiratory Therapist'),('Allied Health','Physiotherapist'),('Allied Health','Dietitian'),('Allied Health','Lab Technician'),
  ('Pharmacy','Registered Pharmacist'),('Pharmacy','Pharmacy Assistant'),('Pharmacy','Clerk'),
  ('Support','Ward Attendant / GDA'),('Support','Ward Clerk / Data-Entry Operator')) v(cname, dname)
 JOIN md_staff_category c ON c.name = v.cname
 WHERE NOT EXISTS (SELECT 1 FROM md_designation);

CREATE TABLE IF NOT EXISTS md_staff_code_counter (prefix VARCHAR(4) PRIMARY KEY, last_no INT NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS md_employee (
  id SERIAL PRIMARY KEY,
  tenant_id INT NOT NULL REFERENCES md_tenant(id),
  staff_code VARCHAR(20) UNIQUE NOT NULL,
  staff_category_id INT NOT NULL REFERENCES md_staff_category(id),
  title VARCHAR(10) NOT NULL,
  full_name VARCHAR(150) NOT NULL,
  designation_id INT NOT NULL REFERENCES md_designation(id),
  mobile VARCHAR(10), registration_no VARCHAR(50),
  status VARCHAR(10) NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Inactive')),
  created_by VARCHAR(50), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  modified_by VARCHAR(50), modified_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Vendor & manufacturer masters (data imported from lsm_hms: scripts/import_lsm_vendors.py)
CREATE TABLE IF NOT EXISTS md_manufacturer (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE NOT NULL,
  name VARCHAR(100) NOT NULL, is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS md_vendor_type (
  id SERIAL PRIMARY KEY, name VARCHAR(50) UNIQUE NOT NULL, is_active BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE TABLE IF NOT EXISTS md_vendor (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE NOT NULL, name VARCHAR(150) NOT NULL,
  vendor_type_id INT NOT NULL REFERENCES md_vendor_type(id),
  reg_address_line1 VARCHAR(255) NOT NULL, reg_address_line2 VARCHAR(255),
  reg_city VARCHAR(100) NOT NULL, reg_state VARCHAR(100) NOT NULL, reg_pincode VARCHAR(10) NOT NULL,
  reg_country VARCHAR(100) NOT NULL DEFAULT 'India',
  billing_address_line1 VARCHAR(255), billing_city VARCHAR(100), billing_state VARCHAR(100), billing_pincode VARCHAR(10),
  shipping_address_line1 VARCHAR(255), shipping_city VARCHAR(100), shipping_state VARCHAR(100), shipping_pincode VARCHAR(10),
  gstin VARCHAR(15), pan VARCHAR(10) NOT NULL, tan VARCHAR(10),
  status VARCHAR(20) NOT NULL DEFAULT 'Active', onboarding_date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS md_vendor_contact (
  id SERIAL PRIMARY KEY, vendor_id INT NOT NULL REFERENCES md_vendor(id) ON DELETE CASCADE,
  contact_person VARCHAR(100) NOT NULL, designation VARCHAR(100), phone_no VARCHAR(20) NOT NULL,
  email VARCHAR(100) NOT NULL, website VARCHAR(150), is_primary BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE TABLE IF NOT EXISTS md_vendor_banking (
  id SERIAL PRIMARY KEY, vendor_id INT NOT NULL REFERENCES md_vendor(id) ON DELETE CASCADE,
  bank_name VARCHAR(100) NOT NULL, account_no VARCHAR(30) NOT NULL, ifsc_code VARCHAR(11) NOT NULL,
  branch_name VARCHAR(100), payment_mode_pref VARCHAR(20) NOT NULL DEFAULT 'NEFT',
  is_primary BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE SEQUENCE IF NOT EXISTS seq_manufacturer_code;
CREATE SEQUENCE IF NOT EXISTS seq_vendor_code;

-- Product and product classification masters (units / categories imported: scripts/import_lsm_product_masters.py)
CREATE SEQUENCE IF NOT EXISTS seq_unit_code;
CREATE SEQUENCE IF NOT EXISTS seq_category_code;
CREATE SEQUENCE IF NOT EXISTS seq_subcategory_code;
CREATE SEQUENCE IF NOT EXISTS seq_group_code;
CREATE SEQUENCE IF NOT EXISTS seq_product_code;
CREATE TABLE IF NOT EXISTS md_unit (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE NOT NULL, name VARCHAR(100) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS md_category (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE NOT NULL, name VARCHAR(100) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS md_subcategory (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE NOT NULL,
  category_id INT NOT NULL REFERENCES md_category(id), name VARCHAR(100) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS md_product_group (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE NOT NULL,
  subcategory_id INT NOT NULL REFERENCES md_subcategory(id), name VARCHAR(100) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS md_product (
  id SERIAL PRIMARY KEY, code VARCHAR(20) UNIQUE NOT NULL,
  product_type VARCHAR(20) NOT NULL,               -- medicine | instrument (more types later)
  name VARCHAR(255) NOT NULL, short_name VARCHAR(100),
  manufacturer_id INT NOT NULL REFERENCES md_manufacturer(id),
  vendor_id INT REFERENCES md_vendor(id),
  category_id INT NOT NULL REFERENCES md_category(id),
  subcategory_id INT REFERENCES md_subcategory(id),
  group_id INT REFERENCES md_product_group(id),
  unit_id INT NOT NULL REFERENCES md_unit(id),
  pack_size VARCHAR(50), hsn_code VARCHAR(20),
  gst_rate NUMERIC(5,2) NOT NULL DEFAULT 0, purchase_price NUMERIC(14,2), mrp NUMERIC(14,2),
  reorder_level INT, barcode VARCHAR(50), description TEXT,
  attributes JSONB NOT NULL DEFAULT '{}',          -- fields specific to the product type
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_product_barcode ON md_product (barcode);

-- Inventory: stock in, batches, stock balance, stock transactions, sale rates (all per tenant)
CREATE SEQUENCE IF NOT EXISTS seq_stock_in_no;
CREATE TABLE IF NOT EXISTS td_stock_in (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  entry_no VARCHAR(20) UNIQUE NOT NULL, entry_date DATE NOT NULL DEFAULT CURRENT_DATE,
  invoice_no VARCHAR(50), vendor_id INT REFERENCES md_vendor(id), remarks TEXT,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- batch number and expiry of a product
CREATE TABLE IF NOT EXISTS td_batch (
  id SERIAL PRIMARY KEY, product_id INT NOT NULL REFERENCES md_product(id),
  batch_no VARCHAR(50) NOT NULL, expiry_date DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (product_id, batch_no)
);
-- current balance
CREATE TABLE IF NOT EXISTS td_stock (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  product_id INT NOT NULL REFERENCES md_product(id), batch_id INT REFERENCES td_batch(id),
  quantity NUMERIC(14,3) NOT NULL DEFAULT 0 CHECK (quantity >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE NULLS NOT DISTINCT (tenant_id, product_id, batch_id)
);
-- every movement of stock
CREATE TABLE IF NOT EXISTS td_stock_txn (
  id BIGSERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  txn_type VARCHAR(10) NOT NULL,                   -- IN (more types with future modules)
  stock_in_id INT REFERENCES td_stock_in(id),
  product_id INT NOT NULL REFERENCES md_product(id), batch_id INT REFERENCES td_batch(id),
  quantity NUMERIC(14,3) NOT NULL,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS td_sale_rate (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  product_id INT NOT NULL REFERENCES md_product(id),
  sale_rate NUMERIC(14,2) NOT NULL CHECK (sale_rate > 0),   -- inclusive of GST
  effective_from DATE NOT NULL,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, product_id, effective_from)
);

-- Products: only name, code (typed by the user) and HSN code are mandatory
ALTER TABLE md_product ALTER COLUMN manufacturer_id DROP NOT NULL;
ALTER TABLE md_product ALTER COLUMN category_id DROP NOT NULL;
ALTER TABLE md_product ALTER COLUMN unit_id DROP NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_product_code_ci ON md_product (lower(code));

-- Stock in is saved as a draft; stock moves only when it is finalized
ALTER TABLE td_stock_in ADD COLUMN IF NOT EXISTS status VARCHAR(10) NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT','FINAL'));
ALTER TABLE td_stock_in ADD COLUMN IF NOT EXISTS updated_by VARCHAR(100);
ALTER TABLE td_stock_in ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ;
ALTER TABLE td_stock_in ADD COLUMN IF NOT EXISTS finalized_by VARCHAR(100);
ALTER TABLE td_stock_in ADD COLUMN IF NOT EXISTS finalized_at TIMESTAMPTZ;
CREATE TABLE IF NOT EXISTS td_stock_in_item (
  id SERIAL PRIMARY KEY, stock_in_id INT NOT NULL REFERENCES td_stock_in(id) ON DELETE CASCADE,
  product_id INT NOT NULL REFERENCES md_product(id),
  batch_no VARCHAR(50), expiry_date DATE,
  quantity NUMERIC(14,3) NOT NULL CHECK (quantity > 0)
);

-- Issue of items to patients (stock out)
CREATE SEQUENCE IF NOT EXISTS seq_issue_no;
CREATE TABLE IF NOT EXISTS td_issue (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  issue_no VARCHAR(20) UNIQUE NOT NULL, issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
  patient_id INT NOT NULL REFERENCES td_patient(id), remarks TEXT,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS td_issue_item (
  id SERIAL PRIMARY KEY, issue_id INT NOT NULL REFERENCES td_issue(id),
  product_id INT NOT NULL REFERENCES md_product(id), batch_id INT REFERENCES td_batch(id),
  quantity NUMERIC(14,3) NOT NULL CHECK (quantity > 0),
  sale_rate NUMERIC(14,2)                          -- rate in force when issued, if one was set
);
ALTER TABLE td_stock_txn ADD COLUMN IF NOT EXISTS issue_id INT REFERENCES td_issue(id);

-- Unit entered on each stock-in item row
ALTER TABLE td_stock_in_item ADD COLUMN IF NOT EXISTS unit_id INT REFERENCES md_unit(id);

-- Damage (stock written off) and patient returns (stock added back)
CREATE SEQUENCE IF NOT EXISTS seq_damage_no;
CREATE SEQUENCE IF NOT EXISTS seq_return_no;
CREATE TABLE IF NOT EXISTS td_damage (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  damage_no VARCHAR(20) UNIQUE NOT NULL, damage_date DATE NOT NULL DEFAULT CURRENT_DATE,
  reason VARCHAR(50) NOT NULL, remarks TEXT,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS td_damage_item (
  id SERIAL PRIMARY KEY, damage_id INT NOT NULL REFERENCES td_damage(id),
  product_id INT NOT NULL REFERENCES md_product(id), batch_id INT REFERENCES td_batch(id),
  quantity NUMERIC(14,3) NOT NULL CHECK (quantity > 0)
);
CREATE TABLE IF NOT EXISTS td_return (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  return_no VARCHAR(20) UNIQUE NOT NULL, return_date DATE NOT NULL DEFAULT CURRENT_DATE,
  issue_id INT NOT NULL REFERENCES td_issue(id), remarks TEXT,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS td_return_item (
  id SERIAL PRIMARY KEY, return_id INT NOT NULL REFERENCES td_return(id),
  issue_item_id INT NOT NULL REFERENCES td_issue_item(id),
  quantity NUMERIC(14,3) NOT NULL CHECK (quantity > 0)
);
ALTER TABLE td_stock_txn ADD COLUMN IF NOT EXISTS damage_id INT REFERENCES td_damage(id);
ALTER TABLE td_stock_txn ADD COLUMN IF NOT EXISTS return_id INT REFERENCES td_return(id);

-- Sale rate per batch, with discount and GST treatment. A rate without a batch applies to batches that have none of their own.
ALTER TABLE td_sale_rate ADD COLUMN IF NOT EXISTS batch_id INT REFERENCES td_batch(id);
ALTER TABLE td_sale_rate ADD COLUMN IF NOT EXISTS discount_percent NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (discount_percent BETWEEN 0 AND 100);
ALTER TABLE td_sale_rate ADD COLUMN IF NOT EXISTS gst_inclusive BOOLEAN NOT NULL DEFAULT TRUE;   -- whether sale_rate already contains GST
ALTER TABLE td_sale_rate DROP CONSTRAINT IF EXISTS td_sale_rate_tenant_id_product_id_effective_from_key;
CREATE UNIQUE INDEX IF NOT EXISTS uq_sale_rate_batch ON td_sale_rate (tenant_id, product_id, batch_id, effective_from) NULLS NOT DISTINCT;
-- the price calculation as it stood when issued
ALTER TABLE td_issue_item ADD COLUMN IF NOT EXISTS discount_percent NUMERIC(5,2);
ALTER TABLE td_issue_item ADD COLUMN IF NOT EXISTS gst_rate NUMERIC(5,2);
ALTER TABLE td_issue_item ADD COLUMN IF NOT EXISTS gst_inclusive BOOLEAN;
ALTER TABLE td_issue_item ADD COLUMN IF NOT EXISTS taxable_amount NUMERIC(14,2);
ALTER TABLE td_issue_item ADD COLUMN IF NOT EXISTS gst_amount NUMERIC(14,2);
ALTER TABLE td_issue_item ADD COLUMN IF NOT EXISTS net_amount NUMERIC(14,2);

-- extra decimals so that a discount typed as an amount comes back to the same paise
ALTER TABLE td_sale_rate ALTER COLUMN discount_percent TYPE NUMERIC(9,6);
ALTER TABLE td_issue_item ALTER COLUMN discount_percent TYPE NUMERIC(9,6);

-- ADM-1: ward type (day rates can differ by it); the bed count now comes from md_bed
ALTER TABLE md_ward ADD COLUMN IF NOT EXISTS ward_type VARCHAR(10) NOT NULL DEFAULT 'General'
  CHECK (ward_type IN ('ITU','General','Executive'));
ALTER TABLE md_ward DROP COLUMN IF EXISTS total_beds;

-- ADM-3: package master and rate card, per hospital, with effective dates
CREATE TABLE IF NOT EXISTS md_package (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  payer_type VARCHAR(20) NOT NULL CHECK (payer_type IN ('Ayushman Bharat','Medical insurance','Direct cash')),
  code VARCHAR(30) NOT NULL, name VARCHAR(200) NOT NULL,
  amount NUMERIC(14,2) NOT NULL CHECK (amount > 0), upper_limit NUMERIC(14,2) NOT NULL CHECK (upper_limit > 0),
  effective_from DATE NOT NULL, effective_to DATE CHECK (effective_to >= effective_from),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS md_rate (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  charge_type VARCHAR(10) NOT NULL CHECK (charge_type IN ('Day rate','Test','Procedure','Equipment')),
  ward_type VARCHAR(10) CHECK (ward_type IN ('ITU','General','Executive')),   -- day rates only
  name VARCHAR(200),                                                        -- test, procedure or equipment
  unit VARCHAR(15) NOT NULL CHECK (unit IN ('Per day','Per hour','Per test','Per procedure')),
  amount NUMERIC(14,2) NOT NULL CHECK (amount > 0),
  effective_from DATE NOT NULL, effective_to DATE CHECK (effective_to >= effective_from),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK ((charge_type = 'Day rate') = (ward_type IS NOT NULL) AND (charge_type = 'Day rate') = (name IS NULL))
);

-- ADM-4: document numbers, one series per hospital and document type, restarting each financial year
CREATE TABLE IF NOT EXISTS md_number_series (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id),
  doc_type VARCHAR(20) NOT NULL, prefix VARCHAR(8) NOT NULL, digits INT NOT NULL DEFAULT 5 CHECK (digits BETWEEN 3 AND 8),
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, doc_type)
);
-- unique across hospitals: GST invoice numbers must not repeat within a financial year
CREATE UNIQUE INDEX IF NOT EXISTS uq_number_series_prefix ON md_number_series (upper(prefix));
CREATE TABLE IF NOT EXISTS td_number_counter (
  series_id INT NOT NULL REFERENCES md_number_series(id), fin_year CHAR(4) NOT NULL, last_no INT NOT NULL,
  PRIMARY KEY (series_id, fin_year)
);

-- REG-3: an incomplete (quick) registration may leave these blank; a complete one may not
ALTER TABLE td_patient ALTER COLUMN hospital_uhid DROP NOT NULL, ALTER COLUMN title DROP NOT NULL,
  ALTER COLUMN mobile DROP NOT NULL, ALTER COLUMN address_line1 DROP NOT NULL, ALTER COLUMN city DROP NOT NULL,
  ALTER COLUMN district DROP NOT NULL, ALTER COLUMN state DROP NOT NULL, ALTER COLUMN pin_code DROP NOT NULL;
-- remove the placeholder values earlier quick registrations had to store
UPDATE td_patient SET title=NULL, mobile=NULLIF(mobile,'0000000000'), address_line1=NULLIF(address_line1,'Unknown'),
  city=NULLIF(city,'Unknown'), district=NULLIF(district,'Unknown'), state=CASE WHEN pin_code='000000' THEN NULL ELSE state END,
  pin_code=NULLIF(pin_code,'000000') WHERE incomplete_registration;
ALTER TABLE td_patient DROP CONSTRAINT IF EXISTS ck_patient_complete;
ALTER TABLE td_patient ADD CONSTRAINT ck_patient_complete CHECK (incomplete_registration OR
  (hospital_uhid IS NOT NULL AND title IS NOT NULL AND mobile IS NOT NULL AND address_line1 IS NOT NULL
   AND city IS NOT NULL AND district IS NOT NULL AND state IS NOT NULL AND pin_code IS NOT NULL));

-- IPD-1 to IPD-4: admissions
ALTER TABLE md_tenant ADD COLUMN IF NOT EXISTS issues_ip_number BOOLEAN NOT NULL DEFAULT FALSE;   -- we run the whole hospital
CREATE TABLE IF NOT EXISTS td_admission (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id), patient_id INT NOT NULL REFERENCES td_patient(id),
  ip_number VARCHAR(30) NOT NULL, admitted_at TIMESTAMPTZ NOT NULL,
  admission_type VARCHAR(20) NOT NULL, source VARCHAR(30) NOT NULL, diagnosis TEXT NOT NULL,
  doctor_id INT NOT NULL REFERENCES md_employee(id), nurse_id INT NOT NULL REFERENCES md_employee(id),
  payer_type VARCHAR(20) NOT NULL CHECK (payer_type IN ('Ayushman Bharat','Medical insurance','Direct cash')),
  package_id INT REFERENCES md_package(id), package_amount NUMERIC(14,2), approved_limit NUMERIC(14,2) CHECK (approved_limit > 0),
  charge_basis VARCHAR(20),                                        -- only when there is no package
  status VARCHAR(12) NOT NULL DEFAULT 'Admitted' CHECK (status IN ('Admitted','Discharged','Cancelled')),
  cancel_reason TEXT, cancelled_by VARCHAR(100), cancelled_at TIMESTAMPTZ,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),   -- time of entry, kept apart from admitted_at
  updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK ((package_id IS NOT NULL AND package_amount IS NOT NULL AND approved_limit IS NOT NULL AND charge_basis IS NULL)
      OR (package_id IS NULL AND package_amount IS NULL AND approved_limit IS NULL AND charge_basis IS NOT NULL))
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_admission_open ON td_admission (tenant_id, patient_id) WHERE status = 'Admitted';
CREATE UNIQUE INDEX IF NOT EXISTS uq_admission_ip ON td_admission (tenant_id, upper(ip_number)) WHERE status <> 'Cancelled';
CREATE TABLE IF NOT EXISTS td_admission_audit (
  id SERIAL PRIMARY KEY, admission_id INT NOT NULL REFERENCES td_admission(id),
  field VARCHAR(30) NOT NULL, old_value TEXT, new_value TEXT, reason TEXT,
  changed_by VARCHAR(100), changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- DIS-1: discharge or transfer out
ALTER TABLE td_admission ADD COLUMN IF NOT EXISTS discharged_at TIMESTAMPTZ;
ALTER TABLE td_admission ADD COLUMN IF NOT EXISTS discharge_type VARCHAR(40)
  CHECK (discharge_type IN ('Normal','Against advice','Referred','Transferred to another department','Death'));
ALTER TABLE td_admission ADD COLUMN IF NOT EXISTS discharge_note TEXT;
ALTER TABLE td_admission ADD COLUMN IF NOT EXISTS discharged_by VARCHAR(100);
-- a patient who comes back after a transfer to another department keeps the same IP number
DROP INDEX IF EXISTS uq_admission_ip;
CREATE UNIQUE INDEX IF NOT EXISTS uq_admission_ip_open ON td_admission (tenant_id, upper(ip_number))
  WHERE status <> 'Cancelled' AND discharge_type IS DISTINCT FROM 'Transferred to another department';
-- BED-2: which bed each admission had, and when
CREATE TABLE IF NOT EXISTS td_bed_history (
  id SERIAL PRIMARY KEY, admission_id INT NOT NULL REFERENCES td_admission(id), bed_id INT NOT NULL REFERENCES md_bed(id),
  from_at TIMESTAMPTZ NOT NULL, to_at TIMESTAMPTZ CHECK (to_at >= from_at),
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_bed_one_patient ON td_bed_history (bed_id) WHERE to_at IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_admission_one_bed ON td_bed_history (admission_id) WHERE to_at IS NULL;
-- PHA-1: issues belong to an admission
ALTER TABLE td_issue ADD COLUMN IF NOT EXISTS admission_id INT REFERENCES td_admission(id);
ALTER TABLE td_issue ADD COLUMN IF NOT EXISTS awaiting_admission BOOLEAN NOT NULL DEFAULT FALSE;   -- issued to a quick registration

-- BED-1 and BED-3: bed board, cleaning after release, blocked beds
ALTER TABLE md_bed ADD COLUMN IF NOT EXISTS status_since TIMESTAMPTZ;
ALTER TABLE md_bed ADD COLUMN IF NOT EXISTS status_note TEXT;          -- why a bed is blocked
INSERT INTO md_bed_status(code,name,description,color,is_system)
  SELECT 'BST-' || lpad(nextval('seq_bed_status_code')::text, 4, '0'), v.name, v.description, v.color, TRUE
  FROM (VALUES ('Cleaning','Released; waiting for the ward to mark it ready','amber'),
               ('Blocked','Not to be allotted','slate')) AS v(name, description, color)
  WHERE NOT EXISTS (SELECT 1 FROM md_bed_status s WHERE lower(s.name)=lower(v.name));
UPDATE md_bed_status SET is_system=TRUE, is_active=TRUE WHERE name IN ('Cleaning','Blocked');

-- DIS-2: clearance before discharge
ALTER TABLE td_admission ADD COLUMN IF NOT EXISTS items_returned BOOLEAN;
ALTER TABLE td_admission ADD COLUMN IF NOT EXISTS issues_closed BOOLEAN;
ALTER TABLE td_admission ADD COLUMN IF NOT EXISTS equipment_released BOOLEAN;
ALTER TABLE td_admission ADD COLUMN IF NOT EXISTS clearance_override_reason TEXT;
-- DIS-3: discharge summary; a finalised one changes only by amendment, and the earlier text is kept
CREATE TABLE IF NOT EXISTS td_discharge_summary (
  admission_id INT PRIMARY KEY REFERENCES td_admission(id),
  diagnosis TEXT, procedure_done TEXT, course TEXT, medicines TEXT, advice TEXT, follow_up TEXT,
  is_final BOOLEAN NOT NULL DEFAULT FALSE, finalised_by VARCHAR(100), finalised_at TIMESTAMPTZ,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS td_discharge_summary_history (
  id SERIAL PRIMARY KEY, admission_id INT NOT NULL REFERENCES td_discharge_summary(admission_id), content JSONB NOT NULL,
  finalised_by VARCHAR(100), finalised_at TIMESTAMPTZ, reason TEXT NOT NULL,
  reopened_by VARCHAR(100), reopened_at TIMESTAMPTZ NOT NULL DEFAULT now());

-- INV-4: stock points. Every balance and movement belongs to one.
CREATE TABLE IF NOT EXISTS md_store (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id), name VARCHAR(100) NOT NULL,
  store_type VARCHAR(12) NOT NULL CHECK (store_type IN ('Main store','Pharmacy','OT','Ward')),
  ward_id INT REFERENCES md_ward(id), is_default BOOLEAN NOT NULL DEFAULT FALSE, is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now());
CREATE UNIQUE INDEX IF NOT EXISTS uq_store_name ON md_store (tenant_id, lower(name));
CREATE UNIQUE INDEX IF NOT EXISTS uq_store_default ON md_store (tenant_id) WHERE is_default;
INSERT INTO md_store(tenant_id,name,store_type,is_default)
  SELECT t.id,'Main store','Main store',TRUE FROM md_tenant t WHERE NOT EXISTS (SELECT 1 FROM md_store s WHERE s.tenant_id=t.id AND s.is_default);
CREATE TABLE IF NOT EXISTS md_store_reorder (
  store_id INT NOT NULL REFERENCES md_store(id), product_id INT NOT NULL REFERENCES md_product(id),
  reorder_level NUMERIC(14,3) NOT NULL CHECK (reorder_level >= 0), PRIMARY KEY (store_id, product_id));

ALTER TABLE td_stock ADD COLUMN IF NOT EXISTS store_id INT REFERENCES md_store(id);
ALTER TABLE td_stock_txn ADD COLUMN IF NOT EXISTS store_id INT REFERENCES md_store(id);
ALTER TABLE td_stock_in ADD COLUMN IF NOT EXISTS store_id INT REFERENCES md_store(id);
ALTER TABLE td_issue ADD COLUMN IF NOT EXISTS store_id INT REFERENCES md_store(id);
ALTER TABLE td_damage ADD COLUMN IF NOT EXISTS store_id INT REFERENCES md_store(id);
UPDATE td_stock x SET store_id=s.id FROM md_store s WHERE x.store_id IS NULL AND s.tenant_id=x.tenant_id AND s.is_default;
UPDATE td_stock_txn x SET store_id=s.id FROM md_store s WHERE x.store_id IS NULL AND s.tenant_id=x.tenant_id AND s.is_default;
UPDATE td_stock_in x SET store_id=s.id FROM md_store s WHERE x.store_id IS NULL AND s.tenant_id=x.tenant_id AND s.is_default;
UPDATE td_issue x SET store_id=s.id FROM md_store s WHERE x.store_id IS NULL AND s.tenant_id=x.tenant_id AND s.is_default;
UPDATE td_damage x SET store_id=s.id FROM md_store s WHERE x.store_id IS NULL AND s.tenant_id=x.tenant_id AND s.is_default;
ALTER TABLE td_stock ALTER COLUMN store_id SET NOT NULL;
ALTER TABLE td_stock DROP CONSTRAINT IF EXISTS td_stock_tenant_id_product_id_batch_id_key;
CREATE UNIQUE INDEX IF NOT EXISTS uq_stock_store ON td_stock (store_id, product_id, batch_id) NULLS NOT DISTINCT;
-- signed change, so that the ledger can carry a running balance
ALTER TABLE td_stock_txn ADD COLUMN IF NOT EXISTS delta NUMERIC(14,3);
UPDATE td_stock_txn SET delta = CASE WHEN txn_type IN ('OUT','DAMAGE') THEN -quantity ELSE quantity END WHERE delta IS NULL;

-- INV-1, INV-2: pack conversion, and what a batch cost and may be sold for (per base unit)
ALTER TABLE md_product ADD COLUMN IF NOT EXISTS packs JSONB NOT NULL DEFAULT '[]';
ALTER TABLE td_batch ADD COLUMN IF NOT EXISTS mrp NUMERIC(14,4);
ALTER TABLE td_batch ADD COLUMN IF NOT EXISTS purchase_rate NUMERIC(14,4);
ALTER TABLE td_batch ADD COLUMN IF NOT EXISTS mfg_date DATE;
ALTER TABLE td_batch ADD COLUMN IF NOT EXISTS is_blocked BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE td_batch ADD COLUMN IF NOT EXISTS block_reason TEXT;
ALTER TABLE td_stock_in_item ADD COLUMN IF NOT EXISTS pack_name VARCHAR(50);
ALTER TABLE td_stock_in_item ADD COLUMN IF NOT EXISTS pack_qty NUMERIC(14,3) NOT NULL DEFAULT 1 CHECK (pack_qty > 0);
ALTER TABLE td_stock_in_item ADD COLUMN IF NOT EXISTS free_quantity NUMERIC(14,3) NOT NULL DEFAULT 0 CHECK (free_quantity >= 0);
ALTER TABLE td_stock_in_item ADD COLUMN IF NOT EXISTS purchase_rate NUMERIC(14,4);
ALTER TABLE td_stock_in_item ADD COLUMN IF NOT EXISTS mrp NUMERIC(14,2);
ALTER TABLE td_stock_in_item ADD COLUMN IF NOT EXISTS mfg_date DATE;
-- a finalised stock-in is corrected by reversal
ALTER TABLE td_stock_in DROP CONSTRAINT IF EXISTS td_stock_in_status_check;
ALTER TABLE td_stock_in ADD CONSTRAINT td_stock_in_status_check CHECK (status IN ('DRAFT','FINAL','REVERSED'));
ALTER TABLE td_stock_in ADD COLUMN IF NOT EXISTS reversed_by VARCHAR(100);
ALTER TABLE td_stock_in ADD COLUMN IF NOT EXISTS reversed_at TIMESTAMPTZ;
ALTER TABLE td_stock_in ADD COLUMN IF NOT EXISTS reverse_reason TEXT;

-- PHA-2, PHA-5, PHA-6: batch choice, prescriber, surgeon and serial number
ALTER TABLE td_issue ADD COLUMN IF NOT EXISTS prescriber_id INT REFERENCES md_employee(id);
ALTER TABLE td_issue ADD COLUMN IF NOT EXISTS surgeon_id INT REFERENCES md_employee(id);
ALTER TABLE td_issue_item ADD COLUMN IF NOT EXISTS serial_no VARCHAR(80);
ALTER TABLE td_issue_item ADD COLUMN IF NOT EXISTS batch_reason VARCHAR(300);
ALTER TABLE td_issue_item ADD COLUMN IF NOT EXISTS is_implant BOOLEAN NOT NULL DEFAULT FALSE;

-- PHA-3: condition of what comes back; an opened item does not reduce the patient's total
ALTER TABLE td_return_item ADD COLUMN IF NOT EXISTS condition VARCHAR(20) NOT NULL DEFAULT 'Resaleable'
  CHECK (condition IN ('Resaleable','Damaged','Opened or unsealed'));
ALTER TABLE td_return_item ADD COLUMN IF NOT EXISTS reason VARCHAR(300);

-- INV-6: write-off needs approval and carries a value
ALTER TABLE td_damage ADD COLUMN IF NOT EXISTS status VARCHAR(10) NOT NULL DEFAULT 'Approved' CHECK (status IN ('Pending','Approved','Rejected'));
ALTER TABLE td_damage ADD COLUMN IF NOT EXISTS approved_by VARCHAR(100);
ALTER TABLE td_damage ADD COLUMN IF NOT EXISTS approved_at TIMESTAMPTZ;
ALTER TABLE td_damage ADD COLUMN IF NOT EXISTS note TEXT;
ALTER TABLE td_damage ADD COLUMN IF NOT EXISTS photo TEXT;
ALTER TABLE td_damage_item ADD COLUMN IF NOT EXISTS unit_cost NUMERIC(14,4);

-- INV-5: requisition and transfer between stock points
CREATE TABLE IF NOT EXISTS td_requisition (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id), req_no VARCHAR(20) UNIQUE NOT NULL,
  from_store_id INT NOT NULL REFERENCES md_store(id),   -- sends
  to_store_id INT NOT NULL REFERENCES md_store(id),     -- asked for it
  status VARCHAR(10) NOT NULL DEFAULT 'Raised' CHECK (status IN ('Raised','Part sent','Sent','Received','Rejected','Cancelled')),
  remarks TEXT, closed_reason TEXT, created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (from_store_id <> to_store_id));
CREATE TABLE IF NOT EXISTS td_requisition_item (
  id SERIAL PRIMARY KEY, requisition_id INT NOT NULL REFERENCES td_requisition(id),
  product_id INT NOT NULL REFERENCES md_product(id), quantity NUMERIC(14,3) NOT NULL CHECK (quantity > 0));
CREATE TABLE IF NOT EXISTS td_transfer_item (
  id SERIAL PRIMARY KEY, requisition_item_id INT NOT NULL REFERENCES td_requisition_item(id),
  batch_id INT REFERENCES td_batch(id), sent NUMERIC(14,3) NOT NULL CHECK (sent > 0),
  received NUMERIC(14,3) CHECK (received >= 0 AND received <= sent),
  sent_by VARCHAR(100), sent_at TIMESTAMPTZ NOT NULL DEFAULT now(), received_by VARCHAR(100), received_at TIMESTAMPTZ);
ALTER TABLE td_stock_txn ADD COLUMN IF NOT EXISTS requisition_id INT REFERENCES td_requisition(id);

-- INV-7: opening stock, physical count and adjustment
CREATE TABLE IF NOT EXISTS td_count (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id), count_no VARCHAR(20) UNIQUE NOT NULL,
  store_id INT NOT NULL REFERENCES md_store(id),
  count_type VARCHAR(20) NOT NULL CHECK (count_type IN ('Opening stock','Physical count','Adjustment')),
  status VARCHAR(10) NOT NULL DEFAULT 'Draft' CHECK (status IN ('Draft','Approved','Cancelled')),
  remarks TEXT, created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), approved_by VARCHAR(100), approved_at TIMESTAMPTZ);
CREATE TABLE IF NOT EXISTS td_count_item (
  id SERIAL PRIMARY KEY, count_id INT NOT NULL REFERENCES td_count(id) ON DELETE CASCADE,
  product_id INT NOT NULL REFERENCES md_product(id), batch_no VARCHAR(50), expiry_date DATE,
  system_qty NUMERIC(14,3) NOT NULL, counted_qty NUMERIC(14,3) NOT NULL CHECK (counted_qty >= 0));
ALTER TABLE td_stock_txn ADD COLUMN IF NOT EXISTS count_id INT REFERENCES td_count(id);

-- EQP-1, EQP-2: equipment register and allotment to a patient
CREATE TABLE IF NOT EXISTS td_equipment (
  id SERIAL PRIMARY KEY, tenant_id INT NOT NULL REFERENCES md_tenant(id), name VARCHAR(150) NOT NULL, serial_no VARCHAR(80) NOT NULL,
  ward_id INT REFERENCES md_ward(id),
  status VARCHAR(12) NOT NULL DEFAULT 'Available' CHECK (status IN ('Available','In use','Under repair')),
  notes TEXT, is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(100), updated_at TIMESTAMPTZ NOT NULL DEFAULT now());
CREATE UNIQUE INDEX IF NOT EXISTS uq_equipment_serial ON td_equipment (tenant_id, lower(name), lower(serial_no));
CREATE TABLE IF NOT EXISTS td_equipment_use (
  id SERIAL PRIMARY KEY, equipment_id INT NOT NULL REFERENCES td_equipment(id), admission_id INT NOT NULL REFERENCES td_admission(id),
  started_at TIMESTAMPTZ NOT NULL, stopped_at TIMESTAMPTZ CHECK (stopped_at >= started_at),
  rate_amount NUMERIC(14,2), rate_unit VARCHAR(15),
  created_by VARCHAR(100), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), stopped_by VARCHAR(100));
CREATE UNIQUE INDEX IF NOT EXISTS uq_equipment_one_use ON td_equipment_use (equipment_id) WHERE stopped_at IS NULL;

-- ===== OPD flow =====

-- 5.1 Hospital switch (ADM-2)
ALTER TABLE md_tenant ADD COLUMN IF NOT EXISTS opd_enabled boolean NOT NULL DEFAULT false;

-- 5.2 Doctors and staff (STF-1, USR-3)
ALTER TABLE md_employee ADD COLUMN IF NOT EXISTS department_id integer REFERENCES md_department(id);
ALTER TABLE md_employee ADD COLUMN IF NOT EXISTS specialty varchar(100);
-- Holds usr.td_user.user_id. No foreign key: schema.sql does not create the usr schema.
ALTER TABLE md_employee ADD COLUMN IF NOT EXISTS login_user_id varchar(50);
CREATE UNIQUE INDEX IF NOT EXISTS uq_employee_login ON md_employee (tenant_id, login_user_id);

-- 5.3 Doctor schedule: days, times and slots (OPD-1)
CREATE TABLE IF NOT EXISTS md_doctor_schedule (
    id serial PRIMARY KEY,
    tenant_id integer NOT NULL REFERENCES md_tenant(id),
    doctor_id integer NOT NULL REFERENCES md_employee(id),
    weekday smallint NOT NULL CHECK (weekday BETWEEN 1 AND 7),   -- 1 = Monday, 7 = Sunday
    start_time time NOT NULL,
    end_time time NOT NULL,
    slot_minutes smallint NOT NULL CHECK (slot_minutes BETWEEN 5 AND 120),
    is_active boolean NOT NULL DEFAULT true,
    created_by varchar(100),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_by varchar(100),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (end_time > start_time)
);
CREATE INDEX IF NOT EXISTS ix_doctor_schedule ON md_doctor_schedule (tenant_id, doctor_id, weekday);

-- 5.4 Appointments (OPD-1)
CREATE TABLE IF NOT EXISTS td_appointment (
    id serial PRIMARY KEY,
    tenant_id integer NOT NULL REFERENCES md_tenant(id),
    patient_id integer NOT NULL REFERENCES td_patient(id),
    doctor_id integer NOT NULL REFERENCES md_employee(id),
    appointment_date date NOT NULL,
    start_time time NOT NULL,
    end_time time NOT NULL,
    status varchar(12) NOT NULL DEFAULT 'Booked'
        CHECK (status IN ('Booked', 'Checked in', 'Cancelled', 'No-show')),
    cancel_reason varchar(300),
    created_by varchar(100),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_by varchar(100),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (end_time > start_time),
    CHECK (status <> 'Cancelled' OR cancel_reason IS NOT NULL)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_appointment_slot
    ON td_appointment (doctor_id, appointment_date, start_time) WHERE status IN ('Booked', 'Checked in');
CREATE UNIQUE INDEX IF NOT EXISTS uq_appointment_patient_day
    ON td_appointment (patient_id, doctor_id, appointment_date) WHERE status = 'Booked';
CREATE INDEX IF NOT EXISTS ix_appointment_day ON td_appointment (tenant_id, appointment_date, doctor_id);

-- 5.5 OPD visit and queue (OPD-2)
CREATE TABLE IF NOT EXISTS td_opd_token_counter (
    doctor_id integer NOT NULL REFERENCES md_employee(id),
    visit_date date NOT NULL,
    last_no integer NOT NULL,
    PRIMARY KEY (doctor_id, visit_date)
);

CREATE TABLE IF NOT EXISTS td_opd_visit (
    id serial PRIMARY KEY,
    tenant_id integer NOT NULL REFERENCES md_tenant(id),
    visit_no varchar(30) NOT NULL,
    visit_date date NOT NULL,
    patient_id integer NOT NULL REFERENCES td_patient(id),
    doctor_id integer NOT NULL REFERENCES md_employee(id),
    appointment_id integer REFERENCES td_appointment(id),        -- empty = walk-in
    token_no integer NOT NULL,
    arrived_at timestamptz NOT NULL,                             -- actual time; created_at is the entry time
    status varchar(16) NOT NULL DEFAULT 'Waiting'
        CHECK (status IN ('Waiting', 'In consultation', 'Completed', 'Cancelled')),
    cancel_reason varchar(300),
    created_by varchar(100),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_by varchar(100),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, visit_no),
    UNIQUE (doctor_id, visit_date, token_no),
    CHECK (status <> 'Cancelled' OR cancel_reason IS NOT NULL)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_opd_visit_open
    ON td_opd_visit (patient_id, doctor_id, visit_date) WHERE status IN ('Waiting', 'In consultation');
CREATE UNIQUE INDEX IF NOT EXISTS uq_opd_visit_appointment
    ON td_opd_visit (appointment_id) WHERE status <> 'Cancelled';
CREATE INDEX IF NOT EXISTS ix_opd_visit_day ON td_opd_visit (tenant_id, visit_date, doctor_id);
CREATE INDEX IF NOT EXISTS ix_opd_visit_patient ON td_opd_visit (patient_id);

-- Change log for appointments and visits, same pattern as td_admission_audit (AUD-1)
CREATE TABLE IF NOT EXISTS td_opd_audit (
    id serial PRIMARY KEY,
    appointment_id integer REFERENCES td_appointment(id),
    visit_id integer REFERENCES td_opd_visit(id),
    field varchar(50) NOT NULL,
    old_value text,
    new_value text,
    reason text,
    changed_by varchar(100),
    changed_at timestamptz NOT NULL DEFAULT now(),
    CHECK (num_nonnulls(appointment_id, visit_id) = 1)
);
CREATE INDEX IF NOT EXISTS ix_opd_audit_visit ON td_opd_audit (visit_id);
CREATE INDEX IF NOT EXISTS ix_opd_audit_appointment ON td_opd_audit (appointment_id);

-- 5.6 Vitals (VIT-1). The limits only stop typing errors. They are not clinical limits.
CREATE TABLE IF NOT EXISTS td_vitals (
    id serial PRIMARY KEY,
    tenant_id integer NOT NULL REFERENCES md_tenant(id),
    visit_id integer NOT NULL REFERENCES td_opd_visit(id),
    recorded_at timestamptz NOT NULL,
    pulse smallint CHECK (pulse BETWEEN 0 AND 350),
    bp_systolic smallint CHECK (bp_systolic BETWEEN 0 AND 350),
    bp_diastolic smallint CHECK (bp_diastolic BETWEEN 0 AND 250),
    temperature_f numeric(4,1) CHECK (temperature_f BETWEEN 70 AND 115),
    respiration smallint CHECK (respiration BETWEEN 0 AND 120),
    spo2 smallint CHECK (spo2 BETWEEN 0 AND 100),
    pain_score smallint CHECK (pain_score BETWEEN 0 AND 10),
    blood_sugar smallint CHECK (blood_sugar BETWEEN 0 AND 1500),  -- mg/dL
    is_cancelled boolean NOT NULL DEFAULT false,
    cancel_reason varchar(300),
    created_by varchar(100),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_by varchar(100),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (num_nonnulls(pulse, bp_systolic, bp_diastolic, temperature_f, respiration, spo2,
                        pain_score, blood_sugar) > 0),
    CHECK ((bp_systolic IS NULL) = (bp_diastolic IS NULL)),
    CHECK (bp_systolic >= bp_diastolic),
    CHECK (NOT is_cancelled OR cancel_reason IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS ix_vitals_visit ON td_vitals (visit_id);

-- 5.7 Consultation (OPD-3)
CREATE TABLE IF NOT EXISTS td_opd_consultation (
    visit_id integer PRIMARY KEY REFERENCES td_opd_visit(id),
    complaint text,
    diagnosis text,
    advice text,
    follow_up_date date,
    signed_by integer REFERENCES md_employee(id),
    signed_at timestamptz,
    created_by varchar(100),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_by varchar(100),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK ((signed_by IS NULL) = (signed_at IS NULL)),
    CHECK (signed_at IS NULL OR (complaint IS NOT NULL AND diagnosis IS NOT NULL))
);

-- Notes added after signing (BR-17)
CREATE TABLE IF NOT EXISTS td_opd_addendum (
    id serial PRIMARY KEY,
    visit_id integer NOT NULL REFERENCES td_opd_visit(id),
    note text NOT NULL,
    created_by varchar(100),
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS ix_opd_addendum ON td_opd_addendum (visit_id);

-- 5.8 Prescription (RX-1 to RX-3)
CREATE TABLE IF NOT EXISTS td_prescription_item (
    id serial PRIMARY KEY,
    tenant_id integer NOT NULL REFERENCES md_tenant(id),
    visit_id integer NOT NULL REFERENCES td_opd_visit(id),
    product_id integer NOT NULL REFERENCES md_product(id),
    dose varchar(50) NOT NULL,
    route varchar(30) NOT NULL,
    frequency varchar(50) NOT NULL,
    duration_days smallint CHECK (duration_days > 0),
    instructions varchar(300),
    warning_reason varchar(300),                                 -- why the doctor continued after a warning (RX-2)
    status varchar(10) NOT NULL DEFAULT 'Active' CHECK (status IN ('Active', 'Completed', 'Stopped')),
    stop_reason varchar(300),
    created_by varchar(100),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_by varchar(100),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (status <> 'Stopped' OR stop_reason IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS ix_prescription_visit ON td_prescription_item (visit_id);

-- 5.9 Test list and orders (LAB-1, RAD-1). Ordering only.
CREATE SEQUENCE IF NOT EXISTS seq_test_code;
CREATE TABLE IF NOT EXISTS md_test (
    id serial PRIMARY KEY,
    tenant_id integer NOT NULL REFERENCES md_tenant(id),
    code varchar(30) NOT NULL,
    name varchar(200) NOT NULL,
    test_type varchar(12) NOT NULL CHECK (test_type IN ('Laboratory', 'Radiology')),
    is_active boolean NOT NULL DEFAULT true,
    created_by varchar(100),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_by varchar(100),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, code)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_test_name ON md_test (tenant_id, lower(name));

CREATE TABLE IF NOT EXISTS td_test_order (
    id serial PRIMARY KEY,
    tenant_id integer NOT NULL REFERENCES md_tenant(id),
    visit_id integer NOT NULL REFERENCES td_opd_visit(id),
    test_id integer NOT NULL REFERENCES md_test(id),
    status varchar(15) NOT NULL DEFAULT 'Ordered' CHECK (status IN ('Ordered', 'Cancelled')),
    cancel_reason varchar(300),
    created_by varchar(100),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_by varchar(100),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (status <> 'Cancelled' OR cancel_reason IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS ix_test_order_visit ON td_test_order (visit_id);

-- 5.10 Admit from OPD (OPD-4)
ALTER TABLE td_admission ADD COLUMN IF NOT EXISTS opd_visit_id integer REFERENCES td_opd_visit(id);
CREATE UNIQUE INDEX IF NOT EXISTS uq_admission_opd_visit
    ON td_admission (opd_visit_id) WHERE status <> 'Cancelled';

-- 5.11 Pharmacy issue to an OPD visit (BR-10)
ALTER TABLE td_issue ADD COLUMN IF NOT EXISTS opd_visit_id integer REFERENCES td_opd_visit(id);
ALTER TABLE td_issue DROP CONSTRAINT IF EXISTS ck_issue_one_target;
ALTER TABLE td_issue ADD CONSTRAINT ck_issue_one_target
    CHECK (opd_visit_id IS NULL OR (admission_id IS NULL AND NOT awaiting_admission));
CREATE INDEX IF NOT EXISTS ix_issue_opd_visit ON td_issue (opd_visit_id);
