# ClickHouse Benchmark Plan

The benchmark module validates whether schema and query design changes actually improve search and aggregation latency.

## Dataset

The benchmark dataset is generated from synthetic security logs.

Planned fields:

```text
event_id
event_time
source_ip
destination_ip
user_id
host_name
event_type
severity
action
bytes_in
bytes_out
raw_message
```

## Table Variants

```text
security_logs_raw
security_logs_partitioned
security_logs_orderkey_optimized
security_logs_hourly_stats
```

## Query Groups

- recent high-severity event search
- time-range search by source IP
- event type distribution
- top source IP aggregation
- hourly severity timeline
- user or asset enriched search after CDC integration

## Metrics

Each query run should record:

- latency
- rows read
- bytes read
- memory usage when available
- query id
- table variant

## Output

Benchmark outputs are written to:

```text
benchmark/results/result.csv
benchmark/results/result.md
```

The README should only summarize representative improvements. Detailed data should stay in benchmark result files.
