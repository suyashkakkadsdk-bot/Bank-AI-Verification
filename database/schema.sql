-- database/schema.sql
-- Base schema for Bank AI Verification
-- Run FIRST, then apply migrations 001 -> 002 -> 003 -> 004 in order

-- ============================================================
-- loan_applications
-- ============================================================
CREATE TABLE IF NOT EXISTS loan_applications (
    application_id VARCHAR(50) PRIMARY KEY,
    applicant_id VARCHAR(50) NOT NULL,
    income DECIMAL(15,2) NOT NULL,
    credit_score INTEGER NOT NULL,
    employment_status VARCHAR(50) NOT NULL,
    existing_debt DECIMAL(15,2) NOT NULL DEFAULT 0,
    monthly_emi DECIMAL(15,2) NOT NULL,
    loan_amount DECIMAL(15,2) NOT NULL,
    loan_tenure INTEGER NOT NULL,
    repayment_history VARCHAR(20) NOT NULL,
    bank_ai_decision VARCHAR(20),
    verification_result VARCHAR(20),
    risk_score INTEGER,
    risk_level VARCHAR(20),
    reasons JSONB,
    final_status VARCHAR(20),
    model_probability FLOAT,
    used_fallback BOOLEAN,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================================
-- transactions
-- ============================================================
CREATE TABLE IF NOT EXISTS transactions (
    transaction_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    timestamp TIMESTAMP WITHOUT TIME ZONE NOT NULL,
    device VARCHAR(50) NOT NULL,
    location VARCHAR(100),
    merchant VARCHAR(100),
    bank_ai_decision VARCHAR(20),
    verification_result VARCHAR(20),
    risk_score INTEGER,
    risk_level VARCHAR(20),
    reasons JSONB,
    final_status VARCHAR(20),
    model_probability FLOAT,
    used_fallback BOOLEAN,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================================
-- verification_logs
-- ============================================================
CREATE TABLE IF NOT EXISTS verification_logs (
    id SERIAL PRIMARY KEY,
    case_type VARCHAR(10) NOT NULL CHECK (case_type IN ('LOAN', 'FRAUD')),
    case_id VARCHAR(50) NOT NULL,
    existing_decision VARCHAR(20) NOT NULL,
    verification_result VARCHAR(20) NOT NULL,
    risk_score INTEGER,
    risk_level VARCHAR(20),
    reasons JSONB,
    recommendation VARCHAR(100),
    final_status VARCHAR(20),
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_verification_logs_case ON verification_logs(case_type, case_id);
CREATE INDEX IF NOT EXISTS idx_verification_logs_created ON verification_logs(created_at);

-- ============================================================
-- verification_rules
-- ============================================================
CREATE TABLE IF NOT EXISTS verification_rules (
    id SERIAL PRIMARY KEY,
    rule_name VARCHAR(100) UNIQUE NOT NULL,
    rule_description TEXT,
    severity VARCHAR(20) DEFAULT 'MEDIUM',
    rule_type VARCHAR(10),
    parameters JSONB,
    is_active BOOLEAN DEFAULT true,
    version INTEGER DEFAULT 1,
    created_by TEXT,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    updated_by TEXT
);

-- ============================================================
-- admins
-- ============================================================
CREATE TABLE IF NOT EXISTS admins (
    id SERIAL PRIMARY KEY,
    username VARCHAR(100) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) DEFAULT 'admin' CHECK (role IN ('admin', 'manager', 'employee')),
    is_active BOOLEAN DEFAULT true,
    password_change_required BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    last_login TIMESTAMP WITHOUT TIME ZONE,
    created_by_admin_id INTEGER REFERENCES admins(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_admins_role ON admins(role);
CREATE INDEX IF NOT EXISTS idx_admins_created_by ON admins(created_by_admin_id);

-- ============================================================
-- policy_audit_log
-- ============================================================
CREATE TABLE IF NOT EXISTS policy_audit_log (
    id SERIAL PRIMARY KEY,
    admin_id INTEGER REFERENCES admins(id),
    action TEXT NOT NULL,
    rule_id INTEGER REFERENCES verification_rules(id),
    old_parameters JSONB,
    new_parameters JSONB,
    timestamp TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_policy_audit_log_admin ON policy_audit_log(admin_id);
CREATE INDEX IF NOT EXISTS idx_policy_audit_log_timestamp ON policy_audit_log(timestamp);