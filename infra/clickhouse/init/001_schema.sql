CREATE DATABASE IF NOT EXISTS secopshouse;

CREATE TABLE IF NOT EXISTS secopshouse.security_logs_raw
(
    event_id UUID,
    event_time DateTime64(3, 'UTC'),
    ingestion_time DateTime64(3, 'UTC') DEFAULT now64(3),
    source_ip IPv4,
    destination_ip IPv4,
    user_id LowCardinality(String),
    host_name LowCardinality(String),
    event_type LowCardinality(String),
    severity LowCardinality(String),
    action LowCardinality(String),
    bytes_in UInt64,
    bytes_out UInt64,
    raw_message String
)
ENGINE = ReplacingMergeTree(ingestion_time)
PARTITION BY toYYYYMM(event_time)
ORDER BY (event_time, severity, event_type, source_ip, event_id)
TTL event_time + INTERVAL 30 DAY DELETE;

CREATE TABLE IF NOT EXISTS secopshouse.security_logs_hourly_stats
(
    bucket_time DateTime('UTC'),
    event_type LowCardinality(String),
    severity LowCardinality(String),
    event_count UInt64,
    bytes_in UInt64,
    bytes_out UInt64
)
ENGINE = SummingMergeTree
PARTITION BY toYYYYMM(bucket_time)
ORDER BY (bucket_time, severity, event_type);

CREATE MATERIALIZED VIEW IF NOT EXISTS secopshouse.security_logs_hourly_stats_mv
TO secopshouse.security_logs_hourly_stats
AS
SELECT
    toStartOfHour(event_time) AS bucket_time,
    event_type,
    severity,
    count() AS event_count,
    sum(bytes_in) AS bytes_in,
    sum(bytes_out) AS bytes_out
FROM secopshouse.security_logs_raw
GROUP BY
    bucket_time,
    event_type,
    severity;

CREATE TABLE IF NOT EXISTS secopshouse.external_users
(
    user_id String,
    user_name String,
    department_id UInt64,
    status LowCardinality(String),
    updated_at DateTime64(3, 'UTC')
)
ENGINE = ReplacingMergeTree(updated_at)
ORDER BY user_id;

CREATE TABLE IF NOT EXISTS secopshouse.external_assets
(
    asset_id String,
    host_name String,
    owner_user_id String,
    ip_address IPv4,
    criticality LowCardinality(String),
    updated_at DateTime64(3, 'UTC')
)
ENGINE = ReplacingMergeTree(updated_at)
ORDER BY asset_id;
