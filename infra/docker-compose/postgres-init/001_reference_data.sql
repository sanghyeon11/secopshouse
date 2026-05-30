CREATE TABLE IF NOT EXISTS departments (
    department_id BIGSERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS users (
    user_id VARCHAR(64) PRIMARY KEY,
    user_name VARCHAR(100) NOT NULL,
    department_id BIGINT REFERENCES departments(department_id),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS assets (
    asset_id VARCHAR(64) PRIMARY KEY,
    host_name VARCHAR(255) NOT NULL,
    owner_user_id VARCHAR(64) REFERENCES users(user_id),
    ip_address INET NOT NULL,
    criticality VARCHAR(20) NOT NULL DEFAULT 'MEDIUM',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS ip_reputation (
    ip_address INET PRIMARY KEY,
    reputation VARCHAR(20) NOT NULL,
    source VARCHAR(100) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO departments (department_name)
VALUES ('Engineering'), ('Security'), ('Finance')
ON CONFLICT DO NOTHING;
