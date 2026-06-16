-- Merge staging into warehouse (upserts)

-- Policy holders
INSERT INTO dw.dim_policy_holder (policy_holder_id, first_name, last_name, dob, address, phone, email)
SELECT policy_holder_id, first_name, last_name, dob, address, phone, email FROM staging.policy_holder
ON CONFLICT (policy_holder_id) DO UPDATE SET
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name,
    dob = EXCLUDED.dob,
    address = EXCLUDED.address,
    phone = EXCLUDED.phone,
    email = EXCLUDED.email;

-- Policies
INSERT INTO dw.dim_policy (policy_id, policy_number, policy_holder_id, effective_date, expiration_date, policy_type, premium_amount)
SELECT policy_id, policy_number, policy_holder_id, effective_date, expiration_date, policy_type, premium_amount FROM staging.policy
ON CONFLICT (policy_id) DO UPDATE SET
    policy_number = EXCLUDED.policy_number,
    policy_holder_id = EXCLUDED.policy_holder_id,
    effective_date = EXCLUDED.effective_date,
    expiration_date = EXCLUDED.expiration_date,
    policy_type = EXCLUDED.policy_type,
    premium_amount = EXCLUDED.premium_amount;

-- Drivers
INSERT INTO dw.dim_driver (driver_id, policy_id, first_name, last_name, dob, license_number, relationship)
SELECT driver_id, policy_id, first_name, last_name, dob, license_number, relationship FROM staging.driver
ON CONFLICT (driver_id) DO UPDATE SET
    policy_id = EXCLUDED.policy_id,
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name,
    dob = EXCLUDED.dob,
    license_number = EXCLUDED.license_number,
    relationship = EXCLUDED.relationship;

-- Claims (facts) - insert new claims; update if exists
INSERT INTO dw.fact_claim (claim_id, policy_id, claim_date, claim_type, amount, status, description)
SELECT claim_id, policy_id, claim_date, claim_type, amount, status, description FROM staging.claim
ON CONFLICT (claim_id) DO UPDATE SET
    policy_id = EXCLUDED.policy_id,
    claim_date = EXCLUDED.claim_date,
    claim_type = EXCLUDED.claim_type,
    amount = EXCLUDED.amount,
    status = EXCLUDED.status,
    description = EXCLUDED.description;
