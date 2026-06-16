-- Create schemas
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dw;
CREATE SCHEMA IF NOT EXISTS etl;

-- Control table for processed files
CREATE TABLE IF NOT EXISTS etl.processed_files (
    filename text PRIMARY KEY,
    processed_at timestamptz DEFAULT now(),
    checksum text
);

-- Staging tables (simple types)
CREATE TABLE IF NOT EXISTS staging.policy_holder (
    policy_holder_id integer PRIMARY KEY,
    first_name text,
    last_name text,
    dob date,
    address text,
    phone text,
    email text
);

CREATE TABLE IF NOT EXISTS staging.policy (
    policy_id integer PRIMARY KEY,
    policy_number text,
    policy_holder_id integer,
    effective_date date,
    expiration_date date,
    policy_type text,
    premium_amount numeric(12,2)
);

CREATE TABLE IF NOT EXISTS staging.driver (
    driver_id integer PRIMARY KEY,
    policy_id integer,
    first_name text,
    last_name text,
    dob date,
    license_number text,
    relationship text
);

CREATE TABLE IF NOT EXISTS staging.claim (
    claim_id integer PRIMARY KEY,
    policy_id integer,
    claim_date date,
    claim_type text,
    amount numeric(12,2),
    status text,
    description text
);

-- Warehouse (dimensional)
CREATE TABLE IF NOT EXISTS dw.dim_policy_holder (
    policy_holder_id integer PRIMARY KEY,
    first_name text,
    last_name text,
    dob date,
    address text,
    phone text,
    email text
);

CREATE TABLE IF NOT EXISTS dw.dim_policy (
    policy_id integer PRIMARY KEY,
    policy_number text,
    policy_holder_id integer,
    effective_date date,
    expiration_date date,
    policy_type text,
    premium_amount numeric(12,2)
);

CREATE TABLE IF NOT EXISTS dw.dim_driver (
    driver_id integer PRIMARY KEY,
    policy_id integer,
    first_name text,
    last_name text,
    dob date,
    license_number text,
    relationship text
);

CREATE TABLE IF NOT EXISTS dw.fact_claim (
    claim_id integer PRIMARY KEY,
    policy_id integer,
    claim_date date,
    claim_type text,
    amount numeric(12,2),
    status text,
    description text
);
