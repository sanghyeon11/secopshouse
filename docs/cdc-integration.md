# CDC Integration

The CDC module brings external operational data into the same Kafka and ClickHouse pipeline as the security logs.

## Purpose

Security events are more useful when they can be joined with reference data:

- user profile
- asset ownership
- department
- IP reputation
- policy rule metadata

## Initial Flow

```text
PostgreSQL -> Debezium -> Kafka -> Processor -> ClickHouse
```

## Source Tables

```text
users
assets
departments
ip_reputation
policy_rules
```

## Processing Requirements

- handle insert, update, and delete events
- keep CDC processing idempotent
- support Kafka replay
- route malformed records to `dead-letter-events`
- compare source database and ClickHouse row counts
- produce consistency reports

## Performance Target

```text
CDC throughput: 1K changes/sec
CDC apply delay: p95 <= 5 seconds
Consistency check: 100% pass between source DB and ClickHouse
```

## Portfolio Value

This module connects the log analytics project to common data platform problems: external data integration, CDC, replay, consistency validation, and analytical enrichment.
