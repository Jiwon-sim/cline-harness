# OpenManager Cline 파일 매칭 규칙 (File Matching Rules)

## 목적

이 문서는 특정 파일이나 디렉터리를 작업할 때만 적용되는 규칙을 정의합니다.
`.clinerules` Part 3에서 참조하는 상세 규칙입니다.

> **Cline 한계**: Claude Code는 YAML Frontmatter의 `paths` 조건을 기반으로 Rule을 자동 로딩하지만,
> Cline은 이 기능을 지원하지 않습니다. 작업 대상 파일에 따라 아래 규칙을 수동으로 참조해야 합니다.

---

## Backend Go

> **적용 조건**: `**/*.go`, `go.mod`, `go.sum`, `cmd/**/*`, `pkg/**/*`, `.golangci.yml`, `Makefile` 파일 작업 시.
> **미적용 조건**: 위 경로 외 파일만 작업할 때.
> **참조**: `.claude/rules/om/backend-go.md`

### Search-First
- `cmd/`, `pkg/`에서 기존 Interface, 구현체, Error 처리 방식, Config 로딩 방식을 먼저 탐색
- 기존 Test 파일, Mock, Fixture 확인

### 변경 원칙
- 기존 Package 구조와 Naming Convention 준수
- 요청 범위 밖 대규모 리팩터링 금지
- 공개 API/Interface 변경 시 영향 범위 먼저 보고
- 새 외부 의존성 추가 시 필요성과 대체 방안 보고
- 생성 코드와 Vendor 코드는 명시적 요청 없이 수정 금지
- 오류 무시 금지
- 로그에 Secret, Token, Credential 출력 금지

### 검증
```bash
gofmt -w <변경한-go-파일>
go test <영향받는-package>
go test ./...
golangci-lint run
```

### OSS 수정 시 보고 항목
| 항목 | 내용 |
|---|---|
| 변경 파일 | 직접 수정이 필요한 파일 목록 |
| 변경 이유 | OM 확장으로 해결할 수 없는 이유 |
| API 호환성 영향 | API 변경이 다른 모듈에 미치는 영향 |
| 데이터 모델 영향 | 데이터 구조 변경 영향 |
| upstream 병합 위험 | 향후 병합 충돌 가능성 |

---

## Frontend React

> **적용 조건**: `frontend/**/*.ts`, `frontend/**/*.tsx`, `frontend/**/*.js`, `frontend/**/*.jsx`, `frontend/**/*.json`, `frontend/**/*.css`, `frontend/**/*.scss` 파일 작업 시.
> **미적용 조건**: 위 경로 외 파일만 작업할 때.
> **참조**: `.claude/rules/om/frontend-react.md`

### Search-First
- 기존 Component, Hook, Utility, API Client, Type 정의, 스타일 패턴 확인
- 기존 테스트와 `data-testid` 확인

### 변경 원칙
- 기존 Frontend 구조와 Naming Convention 준수
- 요청 범위 밖 UI 리팩터링 금지
- 새 Package 추가 시 필요성과 대체 방안 보고
- API 응답 Type 임의 추정 금지
- 접근성 속성과 기존 `data-testid` 불필요하게 제거 금지
- 상태 기반 검증 우선, 고정 시간 대기 지양
- 기존 Playwright Agent와 E2E Fixture 임의 수정 금지

### 검증
```bash
npm run lint
npm run typecheck
npm test
npm run build
```

Package Manager와 Script 이름은 저장소의 실제 설정(`frontend/package.json`)을 우선합니다.

### E2E 테스트 원칙
- 통과 중인 테스트 불필요하게 재작성 금지
- Assertion 약화 금지
- `test.only` Commit 금지
- 테스트 데이터는 독립적으로 생성하고 정리
- 고정 시간 대기보다 상태 기반 검증 사용

---

## OpenTelemetry Pipeline

> **적용 조건**: `conf/**/*`, `**/*otel*.yaml`, `**/*otel*.yml`, `**/*opentelemetry*.yaml`, `**/*collector*.yaml`, `deploy/**/*otel*`, `deploy/**/*collector*` 파일 작업 시.
> **미적용 조건**: 위 경로 외 파일만 작업할 때.
> **참조**: `.claude/rules/om/otel-pipeline.md`

### 기본 원칙
- Logs, Metrics, Traces 신호 구분
- 기존 Receiver, Processor, Exporter, Extension 구성 확인
- Pipeline 순서 임의 변경 금지
- 기존 데이터 흐름과 호환성 유지
- Endpoint, Token, Credential 값 출력 금지
- 운영환경 설정은 사용자 승인 없이 변경 금지

### 변경 전 확인 항목
| 항목 | 확인 내용 |
|---|---|
| 대상 신호 | Logs, Metrics, Traces |
| Receiver | 데이터 수신 방식 |
| Processor | 필터, 배치, 변환, 메모리 제한 |
| Exporter | 데이터 전달 대상 |
| Extension | 인증, Health Check 등 |
| 영향 범위 | 수집, 처리, 저장, 조회 영향 |
| 롤백 방법 | 기존 설정 복구 방식 |

### 변경 원칙
- OM 전용 요구사항은 별도 설정으로 분리
- 기존 Pipeline 제거 금지
- Processor 순서 변경 시 영향 범위 설명
- Sampling/Filtering/Attribute 변환은 데이터 유실 가능성 검토
- Secret 값은 설정 파일에 직접 기록 금지

### 검증
```text
YAML 또는 설정 문법 확인
변경 전후 Diff 확인
Receiver, Processor, Exporter 연결 관계 확인
Logs, Metrics, Traces별 영향 범위 확인
운영 반영 전 개발환경 검증
```

실제 Collector 실행이나 운영 반영은 사용자의 명시적인 승인 후 진행합니다.

---

## Kubernetes 배포

> **적용 조건**: `deploy/**/*.yaml`, `deploy/**/*.yml`, `deploy/**/*.tpl`, `deploy/**/*.sh`, `**/Chart.yaml`, `**/values*.yaml`, `**/values*.yml`, `**/*helm*/**/*`, `**/*k8s*/**/*.yaml`, `**/*kubernetes*/**/*.yaml` 파일 작업 시.
> **미적용 조건**: 위 경로 외 파일만 작업할 때.
> **참조**: `.claude/rules/om/deploy-kubernetes.md`

### 환경 구분
```text
Local        — 개발자 PC와 로컬 검증 환경
Development  — 개발 및 통합 테스트 환경
Staging      — 운영 반영 전 검증 환경
Production   — 운영환경
```

환경이 불명확하면 운영환경으로 간주하고 변경을 수행하지 않습니다.

### 위험 작업 제한
다음 명령은 사용자의 명시적 승인 없이 실행 금지:
```bash
kubectl apply
kubectl delete
kubectl patch
kubectl edit
kubectl scale
helm install
helm upgrade
helm uninstall
```

### 변경 원칙
- 기존 Namespace, Label, Annotation, Selector 확인
- Secret 값을 Manifest/Values 파일에 직접 기록 금지
- 운영환경 Values 파일 임의 수정 금지
- Resource Request/Limit 변경 시 영향 범위 보고
- Probe 변경 시 장애 감지와 복구 영향 범위 보고
- PersistentVolume 변경 시 데이터 유실 가능성 검토
- Helm Chart 변경 시 Template과 Values의 연결 관계 확인

### 검증
```bash
helm lint <chart-path>
helm template <release-name> <chart-path>
kubectl apply --dry-run=client -f <manifest>
```

실제 명령은 저장소 구조와 설치 도구를 확인한 뒤 실행합니다.
운영환경 반영은 사용자의 명시적인 승인 후 진행합니다.

### 결과 보고 항목
- 대상 환경
- 변경 파일
- 변경 리소스
- 영향 범위
- 정적 검증 결과
- 롤백 방법
- 운영 반영 승인 필요 여부