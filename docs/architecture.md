# Architecture

SecOpsHouse is designed around a Kafka-first ingestion pipeline and a ClickHouse analytical storage layer.

## Data Flow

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

## Design Goals

- Keep ingestion decoupled from storage through Kafka topics.
- Make event processing idempotent by using stable event identifiers.
- Store raw events and optimized analytical tables separately.
- Measure query performance before and after ClickHouse table design changes.
- Treat CDC reference data as part of the analytics platform, not a side demo.

## Main Kafka Topics

```text
security-logs
external-db-changes
dead-letter-events
```

## ClickHouse Storage Strategy

The first storage layer keeps normalized security events in a raw table. Benchmark tables and materialized views are added separately so that each optimization can be measured.

Planned table groups:

- raw security logs
- partitioned security logs
- order-key optimized security logs
- hourly statistics materialized views
- external reference tables

## Failure Scenarios

The project will document and test the following operational scenarios:

- consumer restart during ingestion
- duplicate event delivery
- Kafka lag growth under burst load
- ClickHouse insert failure
- CDC connector restart
- source database and ClickHouse consistency drift
