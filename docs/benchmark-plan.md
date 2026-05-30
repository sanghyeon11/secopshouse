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

## Performance Targets

The benchmark suite uses three target levels.

### MVP Target

```text
Dataset size: 10M rows
Ingestion throughput: 10K EPS
Sustained load duration: 10+ minutes
Data loss: 0 events
Search API latency: p95 <= 500 ms
Stats API latency: p95 <= 300 ms
```

### Portfolio Target

```text
Dataset size: 100M rows
Ingestion throughput: 50K EPS
Sustained load duration: 30+ minutes
End-to-end ingestion delay: p95 <= 10 seconds
Consumer lag recovery: within 3 minutes after load stops
Search API latency: p95 <= 1 second
Stats API latency: p95 <= 500 ms
ClickHouse optimization: 70%+ improvement over baseline
```

### Stretch Target

```text
Dataset size: 300M rows
Ingestion throughput: 100K EPS
Sustained load duration: 10+ minutes
End-to-end ingestion delay: p95 <= 15 seconds
Search API latency: p95 <= 2 seconds
Materialized view stats latency: p95 <= 200 ms
Consumer restart recovery: 0 lost events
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
