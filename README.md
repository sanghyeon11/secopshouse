# SecOpsHouse

Real-time security log analytics platform for high-volume ingestion, ClickHouse query optimization, and external CDC data integration.

## Overview

SecOpsHouse is a portfolio-scale data platform project focused on the backend and infrastructure concerns behind SIEM-like systems:

- ingesting high-volume security events through Kafka
- processing and deduplicating events before storage
- storing searchable and aggregatable logs in ClickHouse
- benchmarking table designs and query strategies with measurable results
- integrating external operational data through Debezium CDC
- preparing the platform for Docker, Kubernetes, Helm, and observability workflows

## Architecture

```text
Synthetic Log Generator --------\
                                 v
External DB -> Debezium CDC -> Kafka
                                 |
                                 v
Log Consumer / Stream Processor
        |
        v
    ClickHouse
        |
        v
Spring Boot API
        |
        v
Grafana / Benchmark Reports
```

## Core Modules

```text
services/
  generator/           synthetic security event generator
  processor/           Kafka consumer, normalization, deduplication, ClickHouse ingestion
  api/                 search, timeline, statistics, and detection APIs
  benchmark/           ClickHouse query benchmark runner

infra/
  docker-compose/      local Kafka, ClickHouse, PostgreSQL, Debezium stack
  clickhouse/          schema and table design experiments
  debezium/            external CDC connector definitions

docs/
  architecture.md      platform architecture notes
  benchmark-plan.md    ClickHouse benchmark strategy
  cdc-integration.md   external data integration plan
  roadmap.md           implementation roadmap
```

## MVP Scope

The first milestone focuses on a working local pipeline:

1. generate synthetic security logs
2. publish logs to Kafka
3. consume and normalize events
4. insert logs into ClickHouse
5. expose search and statistics APIs
6. run initial ClickHouse benchmark queries

## Performance Targets

The main project target is intentionally measurable:

> Process a 100M-row synthetic security log dataset and sustain a 50K EPS ingestion workload on a single local node, while improving key ClickHouse search and aggregation queries by at least 70% compared with the baseline table design.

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

### CDC Target

```text
CDC throughput: 1K changes/sec
CDC apply delay: p95 <= 5 seconds
Consistency check: 100% pass between source DB and ClickHouse
```

## Benchmark Focus

SecOpsHouse treats ClickHouse performance as a first-class project output. The benchmark plan compares:

- baseline MergeTree table
- partitioned table
- optimized `ORDER BY` key
- `LowCardinality` columns
- TTL policies
- materialized views for hourly aggregations

Results will be exported as Markdown and CSV so that optimization changes can be explained with concrete latency and scan metrics.

## CDC Integration

The external integration module uses Debezium to stream changes from PostgreSQL or MySQL into Kafka. The intended use case is joining security logs with operational reference data such as:

- users
- assets
- departments
- IP reputation records
- policy rules

This keeps the project closer to a real data platform than a standalone log search demo.

## Local Infrastructure

The initial local infrastructure lives under `infra/docker-compose`.

```bash
make compose-up
make compose-down
```

The application services are intentionally scaffolded first. Implementation will be added incrementally by milestone.

## Status

Initial scaffold and project plan.
