# SecOpsHouse 프로젝트 정리

## 결론

이직용 프로젝트는 `Mini SIEM / Real-Time Log Analytics Platform`을 메인으로 진행한다.

단, 단순 로그 수집/검색 서비스로 끝내지 않고 `ClickHouse Query Benchmark Lab`의 요소를 프로젝트 내부에 포함한다.

또한 `Streaming CDC Data Warehouse` 아이디어는 외부 시스템 연동 모듈로 흡수한다.

즉, 최종 포지셔닝은 다음과 같다.

> Kafka, ClickHouse, Kubernetes 기반 실시간 로그 분석 플랫폼을 직접 설계/구현하고, 대용량 합성 로그 및 외부 CDC 이벤트를 기반으로 ClickHouse 테이블 설계와 쿼리 최적화 효과를 벤치마크로 증명하는 프로젝트

## 프로젝트 이름

```text
SecOpsHouse
```

저장소 이름은 `secopshouse`.

부제는 다음과 같이 사용한다.

```text
Real-Time Security Log Analytics Platform
```

## 목표 포지션

- 데이터 플랫폼 개발자
- 실시간 데이터 엔지니어
- 플랫폼 백엔드 개발자
- Observability / Log Analytics Platform Engineer
- Kafka / ClickHouse 기반 데이터 인프라 개발자

## 핵심 어필 포인트

- 대용량 실시간 데이터 수집 파이프라인 설계
- Kafka Producer/Consumer 처리 및 장애 대응
- Consumer Lag, Backpressure, 재처리, 중복 처리 대응
- ClickHouse 기반 로그 저장/검색/집계 구조 설계
- Partition, Order Key, TTL, Materialized View 기반 성능 최적화
- 쿼리 성능 개선 결과를 벤치마크 수치로 증명
- 외부 DB 변경 데이터를 Debezium/Kafka로 수집하는 CDC 연동 구조 설계
- 외부 연동 데이터의 정합성, 재처리, DLQ 처리 흐름 구현
- Docker Compose 기반 로컬 실행 환경 구성
- Kubernetes/Helm 기반 배포 환경 구성
- Prometheus/Grafana 기반 모니터링 구성

## 확정 목표치

대표 목표는 다음과 같이 잡는다.

```text
단일 로컬 노드 환경에서 1억 건 보안 로그 데이터셋과 50K EPS 수집 부하를 처리하고,
ClickHouse 테이블 설계 최적화를 통해 주요 검색/집계 쿼리 성능을 baseline 대비 70% 이상 개선한다.
```

### MVP 목표

```text
데이터 규모: 1,000만 rows
처리량: 10K EPS
지속 시간: 10분 이상
데이터 유실: 0건
검색 API: p95 500ms 이하
통계 API: p95 300ms 이하
```

### 포트폴리오 목표

```text
데이터 규모: 1억 rows
처리량: 50K EPS
지속 시간: 30분 이상
End-to-End 적재 지연: p95 10초 이하
Consumer Lag: 부하 종료 후 3분 이내 회복
검색 API: p95 1초 이하
통계 API: p95 500ms 이하
ClickHouse 최적화: baseline 대비 70% 이상 개선
```

### Stretch 목표

```text
데이터 규모: 3억 rows
처리량: 100K EPS
지속 시간: 10분 이상
End-to-End 적재 지연: p95 15초 이하
검색 API: p95 2초 이하
Materialized View 통계 API: p95 200ms 이하
Consumer 재시작 후 데이터 유실 0건
```

### CDC 목표

```text
PostgreSQL 기준정보 변경 이벤트를 Debezium/Kafka를 통해 ClickHouse에 반영한다.
CDC 처리량: 1K changes/sec
CDC 반영 지연: p95 5초 이하
정합성 검증: 원천 DB와 ClickHouse 간 100% 통과
```

## 전체 아키텍처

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
Grafana / Simple Admin UI / Benchmark Report
```

## 모듈 구성

```text
secopshouse/
  generator/          # 합성 로그 생성기
  collector/          # Kafka Producer optional
  external-connectors/ # 외부 DB CDC 연동, Debezium 설정, 정합성 검증
  processor/          # Kafka Consumer, 정제, 중복 제거, ClickHouse 적재
  api/                # 검색/통계/탐지 API
  benchmark/          # ClickHouse 쿼리 벤치마크
  infra/
    docker-compose/   # 로컬 실행 환경
    k8s/              # Kubernetes manifest
    helm/             # Helm Chart
  docs/               # 아키텍처, 벤치마크, 장애 시나리오 문서
```

## 1차 MVP

목표: 프로젝트가 실제로 동작하고, README에서 흐름을 설명할 수 있는 상태.

### 기능

- 합성 보안 로그 생성
- Kafka Topic 적재
- Kafka Consumer 처리
- ClickHouse 저장
- 검색 API
- 통계 API
- Docker Compose로 전체 실행

### 로그 필드 예시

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

### API 예시

```text
GET /api/logs/search
GET /api/logs/stats/event-type
GET /api/logs/stats/severity
GET /api/logs/stats/top-source-ip
GET /api/logs/timeline
```

### 완료 기준

- `docker compose up`으로 Kafka, ClickHouse, API 실행 가능
- 로그 생성 후 ClickHouse에 적재 확인 가능
- 검색/통계 API 응답 가능
- README에 실행 방법 작성

## 2차 핵심 확장: ClickHouse Benchmark 흡수

목표: 이 프로젝트의 가장 강한 포트폴리오 포인트를 만드는 단계.

### 비교 대상

동일한 로그 데이터를 여러 ClickHouse 테이블 구조에 적재하고 성능을 비교한다.

```text
logs_raw
logs_partitioned
logs_orderkey_optimized
logs_mv_hourly_stats
```

### 비교 항목

- `PARTITION BY` 적용 전후
- `ORDER BY` 설계 차이
- `LowCardinality` 적용 전후
- `TTL` 적용 전후
- `Materialized View` 적용 전후
- 대량 데이터 검색 쿼리
- 시간 범위 필터 쿼리
- Top-N 집계 쿼리
- Severity/Event Type 기준 집계 쿼리

### 벤치마크 결과 형식

```text
Query: 최근 1시간 severity=HIGH 로그 검색

Baseline Table: 2.8s
Partitioned Table: 1.1s
Order Key Optimized Table: 420ms

Improvement: 85%
```

### 산출물

- `benchmark/result.md`
- `benchmark/result.csv`
- 쿼리별 latency 비교표
- 최적화 전후 ClickHouse DDL
- README에 대표 개선 수치 요약

## 3차 운영/플랫폼 확장

목표: 단순 기능 구현이 아니라 운영 가능한 데이터 플랫폼이라는 인상을 주는 단계.

### 기능

- Consumer Lag 모니터링
- 처리량, 실패율, 적재 지연 시간 메트릭
- Prometheus/Grafana 대시보드
- Consumer 재시작 시 재처리
- 중복 이벤트 idempotent 처리
- Dead Letter Queue
- ClickHouse Query Cancellation
- TTL 기반 보관 기간 관리
- Kubernetes Manifest
- Helm Chart

### 장애 시나리오 문서

- Consumer가 중간에 죽었을 때
- Kafka Lag가 급격히 증가할 때
- ClickHouse 적재 실패가 발생할 때
- 동일 event_id가 중복 유입될 때
- 오래된 데이터 TTL 삭제가 필요한 때

## 4차 외부연동 확장: CDC Connector 흡수

목표: 단일 로그 파이프라인을 넘어 외부 시스템 데이터를 Kafka/ClickHouse 분석 플랫폼에 연결할 수 있음을 보여주는 단계.

3번 아이디어였던 `Streaming CDC Data Warehouse`를 별도 프로젝트로 만들지 않고, 외부연동 모듈로 흡수한다.

### 외부연동 흐름

```text
MySQL/PostgreSQL -> Debezium -> Kafka -> ClickHouse
```

### 주요 기능

- 외부 MySQL 또는 PostgreSQL 변경 데이터 수집
- Debezium 기반 CDC 이벤트 발행
- Kafka Topic 분리
  - `security-logs`
  - `external-db-changes`
  - `dead-letter-events`
- Insert/Update/Delete 이벤트 처리
- ClickHouse 분석용 테이블 반영
- CDC 이벤트 idempotent 처리
- Kafka replay 기반 재처리
- Dead Letter Queue
- 원천 DB와 ClickHouse 간 row count/hash 기반 정합성 검증
- 외부 연동 장애 시나리오 문서화

### 외부연동 예시 도메인

보안 로그 플랫폼이라는 메인 컨셉과 연결하기 위해 외부 DB는 사용자/자산/조직 정보처럼 로그 분석에 JOIN될 수 있는 데이터를 다룬다.

```text
users
assets
departments
ip_reputation
policy_rules
```

### 어필 포인트

- 단순 로그 적재가 아니라 외부 비즈니스/운영 데이터를 결합하는 분석 플랫폼으로 확장
- CDC, 정합성 검증, 재처리, DLQ 등 실무형 데이터 파이프라인 주제를 포함
- 현재 경력의 다양한 데이터 소스 기반 JOIN/UNION 분석 기능과 자연스럽게 연결

## 5차 선택 확장

시간이 남을 경우에만 진행한다.

### Rust 로그 생성기

고성능 로그 생성기를 Rust로 구현하면 현재 경력의 Rust/LZ4 경험과도 연결할 수 있다.

```text
Rust Log Generator -> Kafka
```

단, 초기에는 Java 또는 간단한 스크립트로 시작하고, 프로젝트가 안정된 뒤 Rust로 교체하는 편이 좋다.

## 추천 기술 스택

### Backend

- Java 21
- Spring Boot 3
- Spring Kafka
- JDBC or ClickHouse Java Client
- Debezium connector config

### Data Platform

- Kafka
- ClickHouse
- Debezium
- MySQL or PostgreSQL

### Infra

- Docker
- Docker Compose
- Kubernetes
- Helm

### Monitoring

- Prometheus
- Grafana

### Benchmark

- Java benchmark runner
- Shell script or Makefile
- Markdown/CSV report

## README에서 강조할 내용

README는 단순 실행 방법보다 다음 내용이 중요하다.

- 왜 Kafka + ClickHouse 구조를 선택했는지
- 외부 DB 변경 데이터를 왜 CDC로 수집하는지
- 로그 데이터 모델을 어떻게 설계했는지
- 로그 데이터와 외부 기준 정보를 어떻게 JOIN/결합하는지
- ClickHouse 테이블 설계를 어떻게 비교했는지
- Partition/Order Key/Materialized View 적용 전후 수치
- Consumer Lag와 Backpressure를 어떻게 관찰했는지
- 장애 상황에서 데이터 유실/중복/재처리를 어떻게 다뤘는지
- 원천 DB와 ClickHouse 간 정합성을 어떻게 검증했는지
- Kubernetes/Helm으로 어떻게 배포했는지

## 이력서용 한 줄 요약

> Kafka, ClickHouse, Kubernetes 기반 실시간 로그 분석 플랫폼을 설계 및 구현하고, Debezium CDC 외부연동과 대용량 합성 로그 데이터셋을 활용해 ClickHouse Partition/Order Key/Materialized View 적용 전후의 검색 및 집계 성능 개선 효과를 벤치마크로 검증했습니다.

## 이력서용 상세 bullet

- Kafka 기반 로그 수집 파이프라인과 Consumer 처리 모듈을 구현하고, Consumer Lag 및 재처리 시나리오를 고려한 적재 구조를 설계
- ClickHouse MergeTree 기반 로그 저장소를 구성하고, Partition/Order Key/TTL/Materialized View 적용 전후의 검색 및 집계 성능을 비교
- Debezium 기반 외부 DB CDC 연동 모듈을 추가하고, 사용자/자산/정책 기준 정보와 로그 데이터를 결합하는 분석 흐름을 구현
- CDC 이벤트의 Insert/Update/Delete 반영, idempotent 처리, 재처리, DLQ, 원천 DB-ClickHouse 간 정합성 검증 기능을 설계
- 합성 로그 데이터셋을 이용한 벤치마크 환경을 구축하고, 쿼리별 latency와 처리량을 Markdown/CSV 리포트로 자동화
- Docker Compose 기반 로컬 실행 환경과 Kubernetes/Helm 기반 배포 구성을 작성
- Prometheus/Grafana를 통해 Kafka Lag, Consumer 처리량, ClickHouse 쿼리 지연 등 핵심 메트릭을 시각화

## 최종 우선순위

1. MVP 구현
2. ClickHouse 벤치마크 구현
3. README/문서/결과 수치 정리
4. 모니터링 추가
5. 외부연동 CDC 모듈 추가
6. Kubernetes/Helm 추가
7. Rust 로그 생성기 선택 확장

## 첫 작업 순서

1. 저장소 구조 생성
2. Docker Compose로 Kafka, ClickHouse 실행
3. 합성 로그 스키마 정의
4. Log Generator 구현
5. Consumer 구현
6. ClickHouse DDL 작성
7. 검색/통계 API 구현
8. 100만 건 데이터 기준 첫 벤치마크 작성
9. 외부 DB CDC 연동 설계
