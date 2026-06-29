# /analyze-feature — 기능 역추적 분석 커맨드

## 사용법

```
/analyze-feature <기능명>
```

**지원 기능명:** `traces` | `logs` | `dashboards` | `alerts` | `apm`

---

## 역할

이 커맨드는 SigNoz 코드베이스에서 **$ARGUMENTS** 기능의 구현을 역추적하여
`.claude/specs/$ARGUMENTS/requirements.md` 파일로 요구사항을 문서화한다.

구현 코드 → 동작 분석 → 요구사항 역도출 순서로 진행한다.
코드를 새로 작성하거나 수정하지 않는다.

---

## 실행 절차

### 1단계 — 탐색 범위 결정

**$ARGUMENTS** 에 해당하는 탐색 경로를 아래 매핑에서 선택한다.

| 기능명 | 탐색 경로 | 핵심 키워드 |
|---|---|---|
| `traces` | `frontend/src/**/Traces*`, `pkg/query-service/app/traces*`, `pkg/query-service/interfaces/` | `trace`, `span`, `TraceDetail`, `traceFilter`, `spanFilter` |
| `logs` | `frontend/src/**/Logs*`, `pkg/query-service/app/logs*`, `pkg/query-service/model/v3/` | `log`, `LogsExplorer`, `liveTail`, `logsQuery`, `logFields` |
| `dashboards` | `frontend/src/**/Dashboard*`, `pkg/query-service/app/dashboards*` | `dashboard`, `panel`, `widget`, `variable`, `DashboardPage` |
| `alerts` | `frontend/src/**/Alerts*`, `pkg/query-service/app/alerts*` | `alert`, `rule`, `RuleType`, `AlertChannel`, `notification` |
| `apm` | `frontend/src/**/Services*`, `frontend/src/**/APM*`, `pkg/query-service/app/metrics*` | `service`, `APM`, `RED`, `latency`, `errorRate`, `throughput` |

### 2단계 — 코드 탐색 (읽기 전용)

다음 명령을 순서대로 실행하여 구현을 파악한다.

```bash
# 2-1. 관련 파일 목록 확인
find . -type f \( -name "*.go" -o -name "*.tsx" -o -name "*.ts" \) \
  | grep -iE "$ARGUMENTS" | sort

# 2-2. 핵심 키워드로 전체 탐색
rg -l "$ARGUMENTS" --type go --type ts 2>/dev/null | head -40

# 2-3. API 엔드포인트 추출 (Go 라우터)
rg "router\.(GET|POST|PUT|DELETE|PATCH)" pkg/query-service/app/ \
  -g "*.go" | grep -i "$ARGUMENTS" | sort

# 2-4. 프론트엔드 라우트 추출
rg "path:|route:" frontend/src/ -g "*.tsx" -g "*.ts" \
  | grep -i "$ARGUMENTS" | head -20

# 2-5. 데이터 모델 추출 (Go struct / TS interface)
rg "^type .+ struct|^interface .+\{" . -g "*.go" -g "*.ts" \
  | grep -i "$ARGUMENTS" | sort
```

### 3단계 — 역추적 분석 항목

탐색 결과에서 아래 항목을 추출한다.

#### 3-1. 화면(UI) 흐름
- 진입점 라우트 경로
- 페이지 컴포넌트와 주요 UI 요소 (Table, Chart, Filter, Form, Modal)
- 사용자 인터랙션 (조회, 필터, 정렬, 드릴다운, 상세 보기)
- 실시간 기능 여부 (LiveTail, WebSocket, Polling)

#### 3-2. API 계층
- REST Endpoint 목록 (Method + Path)
- 요청 파라미터와 바디 구조
- 응답 데이터 구조
- 페이징·필터·정렬 지원 여부

#### 3-3. 데이터 모델
- ClickHouse 테이블 또는 스키마 참조
- 핵심 Go struct / TypeScript interface
- 보존 기간·집계 기준·인덱스 전략 (있는 경우)

#### 3-4. 비즈니스 로직
- 핵심 쿼리 빌더 또는 필터 로직
- 에디션 분기 (Community `pkg/` vs EE `ee/`)
- 외부 의존성 (OTel Collector, ClickHouse, Redis 등)

#### 3-5. 테스트 공백
- 기존 테스트 파일 위치와 커버리지 범위
- 테스트가 없는 핵심 경로

### 4단계 — EARS 형식 요구사항 작성

추출한 정보를 EARS(Easy Approach to Requirements Syntax) 형식으로 정리한다.

**EARS 패턴:**
- 기능: `시스템은 <무엇을> 해야 한다.`
- 조건부: `<조건>이면, 시스템은 <무엇을> 해야 한다.`
- 이벤트: `<이벤트>가 발생하면, 시스템은 <무엇을> 해야 한다.`
- 제약: `시스템은 <무엇을> 하지 않아야 한다.`

REQ-ID 형식: `REQ-<기능코드>-<번호>` (예: `REQ-TRC-001`, `REQ-LOG-001`)

| 기능명 | 코드 |
|---|---|
| traces | TRC |
| logs | LOG |
| dashboards | DSH |
| alerts | ALT |
| apm | APM |

### 5단계 — specs 파일 저장

분석 결과를 `.claude/specs/$ARGUMENTS/requirements.md` 에 저장한다.

파일이 이미 있으면 덮어쓰지 않고 차이점을 보고한 뒤 사용자 승인을 받는다.

---

## 출력 파일 형식

`.claude/specs/$ARGUMENTS/requirements.md` 에 아래 형식으로 저장한다.

```markdown
---
feature: $ARGUMENTS
analyzed-at: <YYYY-MM-DD>
source-branch: <현재 브랜치>
method: reverse-tracing
---

# <기능명> 요구사항 (역추적)

## 분석 요약

- 분석 대상 기능: $ARGUMENTS
- 탐색한 주요 파일 수: N개
- 식별한 API 엔드포인트 수: N개
- 식별한 데이터 모델 수: N개
- 테스트 공백 경로: N개

---

## 기능 요구사항

| REQ-ID | 구분 | 요구사항 (EARS 형식) | 출처 파일 | 우선순위 |
|---|---|---|---|---|
| REQ-XXX-001 | 기능 | 시스템은 ~ 해야 한다. | path/to/file.go | High |

---

## 화면 요구사항

### 진입점
- 라우트 경로:
- 진입 컴포넌트:

### 주요 UI 요소
| UI 요소 | 설명 | 출처 컴포넌트 |
|---|---|---|

---

## API 요구사항

| Method | Endpoint | 설명 | 요청 파라미터 | 응답 구조 |
|---|---|---|---|---|

---

## 데이터 요구사항

### 핵심 데이터 모델
| 모델명 | 종류 | 필드 요약 | 출처 파일 |
|---|---|---|---|

### 저장소
- ClickHouse 테이블:
- 보존 기간:
- 집계 기준:

---

## 비기능 요구사항

| REQ-ID | 구분 | 요구사항 | 근거 |
|---|---|---|---|
| REQ-XXX-NF-001 | 성능 | | |
| REQ-XXX-NF-002 | 보안 | | |
| REQ-XXX-NF-003 | 안정성 | | |

---

## 에디션 경계

| 항목 | Community (pkg/) | EE (ee/) |
|---|---|---|

---

## 테스트 공백 리포트

| 경로 | 현재 테스트 | 공백 유형 |
|---|---|---|

---

## 수용 기준 (Acceptance Criteria)

- [ ] AC-001:
- [ ] AC-002:

---

## 역추적 한계

분석 시점의 코드 기준이며, 다음 항목은 직접 확인이 필요하다.

- 런타임 동작 (실제 실행 없이 확인 불가)
- 암묵적 비즈니스 규칙 (코드 주석 없는 로직)
- 외부 시스템 동작 (OTel Collector, ClickHouse 등)

---

## 다음 단계

- [ ] `/create-spec $ARGUMENTS` — 설계(design.md)·작업(tasks.md) 작성
- [ ] `/gen-tests $ARGUMENTS` — 수용 기준 기반 테스트 케이스 생성
```

---

## 완료 보고 형식

분석이 완료되면 아래 형식으로 보고한다.

```
역추적 분석 완료: $ARGUMENTS

저장 위치: .claude/specs/$ARGUMENTS/requirements.md

탐색 결과 요약
- 탐색한 파일 수:
- 식별한 요구사항 수 (기능):
- 식별한 요구사항 수 (비기능):
- 식별한 API 수:
- 테스트 공백 경로 수:

에디션 경계
- Community 전용:
- EE 전용:
- 공통:

다음 단계: /create-spec $ARGUMENTS
```

---

## 금지 사항

- 코드를 수정하거나 새 파일을 생성하지 않는다 (specs 출력 파일 제외).
- 추측으로 요구사항을 작성하지 않는다. 코드에서 근거를 찾지 못하면 `미확인` 으로 표시한다.
- 실행하지 않은 테스트를 통과했다고 보고하지 않는다.
- `.env`, `secrets/`, `credentials/`, `.claude/settings.local.json` 을 읽지 않는다.
- `git commit`, `git push` 를 실행하지 않는다.
- 기존 SigNoz Playwright Agent를 수정하지 않는다.
