# 이직용 빅데이터 프로젝트 아이디어

## 최종 선택 방향

프로젝트 이름은 `SecOpsHouse`로 정한다.

`Mini SIEM / Real-Time Log Analytics Platform`을 메인 프로젝트로 진행하고, `ClickHouse Query Benchmark Lab`의 벤치마크 요소를 내부 핵심 기능으로 흡수한다.

`Streaming CDC Data Warehouse`는 별도 프로젝트로 분리하지 않고, 외부 DB 연동/CDC Connector 모듈로 흡수한다.

최종 구조:

```text
실시간 로그 수집/분석 플랫폼
  + ClickHouse 쿼리 벤치마크
  + 외부 DB CDC 연동
```

상세 실행 계획은 [REALTIME_LOG_PLATFORM_PLAN.md](./REALTIME_LOG_PLATFORM_PLAN.md)에 정리한다.

목표 포지션: 데이터 플랫폼 개발자, 실시간 데이터 엔지니어, 플랫폼 백엔드 개발자

현재 경력과 잘 이어지는 방향:

- Kafka, ClickHouse, Kubernetes 기반 대용량 데이터 처리 역량 강조
- 단순 웹 서비스보다 적재, 검색, 집계, 장애 대응, 운영 안정성 중심으로 설계
- README에 아키텍처, 벤치마크, 장애 시나리오, 최적화 전후 수치를 남기는 것을 목표로 함

## 1. Mini SIEM / Real-Time Log Analytics Platform

가장 추천하는 프로젝트.

### 핵심 컨셉

실시간 로그를 Kafka로 수집하고, Consumer가 정제/중복 제거 후 ClickHouse에 적재한 뒤, 검색/통계/탐지 API를 제공하는 미니 SIEM 플랫폼.

```text
Log Generator -> Kafka -> Stream Processor -> ClickHouse -> API -> Grafana or Simple UI
```

### 주요 기능

- 초당 N만 건 수준의 합성 로그 생성기
- Kafka Producer/Consumer
- 이벤트 중복 제거 및 재처리 대응
- Consumer Lag, 처리량, 실패율 모니터링
- ClickHouse MergeTree 테이블 설계
- Partition, Order Key, TTL, Materialized View 적용
- 검색 API, 통계 API, 이상 징후 탐지 룰
- Docker Compose 기반 로컬 실행
- Kubernetes 배포용 Helm Chart
- 장애 시나리오 문서화
  - Consumer 재시작
  - Kafka Lag 증가
  - ClickHouse 쿼리 지연
  - 중복 이벤트 유입

### 추천 기술 스택

- Java 21, Spring Boot
- Kafka
- ClickHouse
- Docker, Kubernetes, Helm
- Prometheus, Grafana
- k6 또는 자체 부하 생성기
- Rust 로그 생성기 optional

### 어필 포인트

- 현재 SIEM/대용량 실시간 탐지 플랫폼 경력과 가장 자연스럽게 연결됨
- Kafka, ClickHouse, Kubernetes, 성능 최적화, 운영 안정성을 한 번에 보여줄 수 있음
- 면접에서 설명할 거리가 많음

### 이력서 문장 예시

> Kafka, ClickHouse 기반 실시간 로그 분석 플랫폼을 설계 및 구현하고, 합성 로그 부하 환경에서 Partition/Order Key/TTL/Materialized View 최적화를 통해 검색 및 집계 성능을 개선했습니다.

## 2. ClickHouse Query Benchmark Lab

ClickHouse 성능 최적화 역량을 숫자로 증명하는 프로젝트.

### 핵심 컨셉

동일한 대용량 데이터셋을 여러 테이블 설계로 적재하고, 쿼리 성능 차이를 비교/분석하는 벤치마크 랩.

### 주요 기능

- 1억 건 이상 합성 로그 데이터 생성
- ClickHouse 테이블 설계 A/B/C 비교
- `ORDER BY`, `PARTITION BY`, `TTL`, `LowCardinality`, `Materialized View` 비교
- 검색/집계/필터/Top-N 쿼리 성능 측정
- 쿼리별 latency, scanned rows, memory usage 기록
- 결과를 Markdown 또는 HTML 리포트로 자동 생성
- OpenSearch vs ClickHouse 비교 optional

### 추천 기술 스택

- ClickHouse
- Java 또는 Python 기반 데이터 생성기
- Docker Compose
- Grafana optional
- Shell script 또는 Makefile 기반 실험 자동화

### 어필 포인트

- 결과가 수치로 남아서 포트폴리오 설득력이 높음
- 기존 경력의 "검색 기반 분석 속도 개선", "ClickHouse 중심 구조 개선"과 연결하기 좋음
- DBA와 데이터 플랫폼 개발자 사이의 강점을 보여줄 수 있음

### 결과 예시

```text
Baseline Table: 2.8s
Optimized Order Key: 740ms
Materialized View: 85ms
```

### 이력서 문장 예시

> 1억 건 규모의 합성 로그 데이터셋을 기반으로 ClickHouse 테이블 설계별 검색/집계 성능을 벤치마크하고, 정렬키와 Materialized View 적용 전후의 성능 차이를 정량화했습니다.

## 3. Streaming CDC Data Warehouse

SIEM보다 범용 데이터 엔지니어링 포지션에 어필하기 좋은 프로젝트.

### 핵심 컨셉

MySQL/PostgreSQL의 변경 데이터를 Debezium으로 Kafka에 적재하고, ClickHouse에 분석용 테이블로 반영하는 CDC 기반 실시간 데이터 웨어하우스.

```text
MySQL or PostgreSQL -> Debezium -> Kafka -> Consumer -> ClickHouse -> Analytics API
```

### 주요 기능

- CDC 이벤트 수집
- Insert/Update/Delete 반영
- Schema 변경 대응
- Kafka replay 기반 재처리
- Dead Letter Queue
- Idempotent 처리
- Backfill 기능
- 원천 DB와 ClickHouse 간 데이터 정합성 검증
- Consumer 장애 복구
- Docker Compose 기반 전체 실행 환경

### 추천 기술 스택

- Java 21, Spring Boot
- MySQL 또는 PostgreSQL
- Debezium
- Kafka
- ClickHouse
- Docker Compose
- Kubernetes/Helm optional

### 어필 포인트

- 커머스, 핀테크, SaaS, 데이터 플랫폼 회사에 두루 어필 가능
- CDC, 정합성, 재처리, DLQ 등 실무형 데이터 파이프라인 주제를 다룰 수 있음
- "대용량 로그 분석" 외에 일반적인 데이터 엔지니어링 역량도 보여줌

### 이력서 문장 예시

> Debezium, Kafka, ClickHouse 기반 CDC 파이프라인을 구현하고, Insert/Update/Delete 이벤트의 idempotent 처리, 재처리, DLQ, 데이터 정합성 검증 기능을 설계했습니다.

## 우선순위

1. Mini SIEM / Real-Time Log Analytics Platform
2. ClickHouse Query Benchmark Lab
3. Streaming CDC Data Warehouse

## 추천 진행 순서

처음부터 너무 크게 만들지 말고, 1번 Mini SIEM을 중심 프로젝트로 잡고 2번의 벤치마크 요소를 일부 흡수하는 방향이 가장 좋다.

1차 MVP:

- 로그 생성기
- Kafka 적재
- Consumer 처리
- ClickHouse 저장
- 검색/통계 API
- 기본 벤치마크 리포트

2차 확장:

- Kubernetes/Helm 배포
- Prometheus/Grafana 모니터링
- 장애 시나리오
- TTL/Hot-Warm 관리
- 이상 징후 탐지 룰

3차 확장:

- CDC 파이프라인을 외부연동 모듈로 추가
- OpenSearch vs ClickHouse 비교
- Rust 기반 고성능 로그 생성기 또는 Event Correlation Engine 추가
