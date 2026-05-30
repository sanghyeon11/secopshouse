# Services

Application modules will be implemented incrementally.

## Planned Modules

- `generator`: creates synthetic security logs at configurable throughput.
- `processor`: consumes Kafka records, normalizes events, handles duplicates, and writes to ClickHouse.
- `api`: exposes search, statistics, timeline, and detection endpoints.
- `benchmark`: runs repeatable ClickHouse query benchmarks and exports reports.
