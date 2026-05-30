# Roadmap

## Milestone 1: Local Pipeline

- synthetic security log generator
- Kafka topic setup
- processor module
- ClickHouse raw table
- basic search and statistics API

## Milestone 2: ClickHouse Benchmark

- generate a repeatable benchmark dataset
- create baseline and optimized table variants
- run query groups against each table
- export Markdown and CSV benchmark results
- summarize representative improvements in the README

## Milestone 3: Operations

- consumer lag metrics
- ingestion throughput metrics
- dead-letter topic
- duplicate event handling
- retry and replay scenarios
- Grafana dashboard

## Milestone 4: External CDC Integration

- PostgreSQL source database
- Debezium connector
- external reference tables
- CDC replay
- source-to-ClickHouse consistency check
- enriched log search

## Milestone 5: Kubernetes Delivery

- Kubernetes manifests
- Helm chart
- environment-specific values
- operational runbook
