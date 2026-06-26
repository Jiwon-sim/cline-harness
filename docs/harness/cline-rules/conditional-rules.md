# OpenManager Cline 조건부 규칙 (Conditional Rules)

## 목적

이 문서는 특정 조건에서만 적용되는 규칙을 정의합니다.
`.clinerules` Part 2에서 참조하는 상세 규칙입니다.

---

## CLI 명령 실행 시

> **적용 조건**: `execute_command` 도구를 사용하여 CLI 명령을 실행할 때.
> **미적용 조건**: 파일 읽기/쓰기, 검색 등 CLI 명령이 필요 없는 작업.

### 금지 명령 (Forbidden Commands)

다음 명령은 **절대 실행하지 마십시오.** 실행이 필요한 경우 반드시 사용자의 명시적 승인을 받으십시오.

| 금지 명령 | 위험 이유 |
|---|---|
| `git reset --hard` | 작업 내용 영구 삭제 |
| `git clean -fdx` | 추적되지 않은 파일 영구 삭제 |
| `git push --force`, `git push -f` | 원격 이력 강제 덮어쓰기 |
| `sudo rm -rf`, `rm -rf /` | 시스템 파일 삭제 |
| `chmod -R 777`, `chown -R` | 권한 설정 오류 |
| `mkfs.*`, `shutdown`, `reboot` | 시스템 손상 |
| `kubectl delete` (리소스 삭제) | 운영 리소스 삭제 |
| `helm upgrade` (운영 환경) | 운영 환경 변경 |

### Tool 사용 규칙 (Tool Usage Rules)

| 규칙 | 설명 |
|---|---|
| `requires_approval: true` | 위험 명령(삭제, 강제 Push, 운영 명령, 패키지 설치/제거, Docker/K8s 명령)은 반드시 `requires_approval: true`로 설정 |
| `requires_approval: false` | 안전한 명령(파일 읽기, 디렉토리 목록, grep 검색, 빌드, 테스트 실행)만 허용 |
| 민감 파일 접근 | 실수로 접근 시 즉시 중단하고 사용자에게 보고 |
| 명령 체이닝 | 복잡한 명령은 `&&`로 연결하여 하나의 명령으로 실행 |
| 실패 대비 | 실패 가능성이 있는 명령은 `2>&1`로 stderr를 stdout에 리디렉션 |

### Cline 한계

Claude Code의 PreToolUse Hook(`om-block-dangerous-bash.sh`)은 명령 실행 전 실시간으로 차단하지만, Cline은 이 기능이 없습니다.
따라서 위 금지 목록을 반드시 숙지하고, 실수로 입력한 경우 실행 전에 사용자가 차단할 수 있도록 `requires_approval: true`를 설정하십시오.

---

## 작업 완료(attempt_completion) 시

> **적용 조건**: 작업을 완료하고 `attempt_completion` 도구를 사용할 때.
> **미적용 조건**: 작업 진행 중, 분석 중, 단순 읽기 작업.

### Audit 로그 기록 (Audit Logging)

Claude Code의 Hook이 자동 기록하던 Tool Usage Audit을 Cline에서는 수동으로 기록해야 합니다.

모든 주요 Tool 사용 내역은 작업 완료 시 `attempt_completion` 결과에 포함하십시오.

Audit 기록 항목:
- 사용한 도구 목록 (read_file, write_to_file, replace_in_file, execute_command, search_files 등)
- 각 도구의 주요 파라미터
- 실행 결과 (성공/실패)
- 비정상 종료나 예외 상황

참조 양식: `docs/harness/templates/tool-usage-audit-template.md`

### Cline 한계

Claude Code의 PostToolUse Hook(`om-log-tool-usage.sh`)은 모든 Tool 사용을 자동으로 JSONL 파일에 기록하지만,
Cline은 이 기능이 없습니다. 작업 완료 시점에 수동으로 감사 로그를 기록해야 합니다.

---

## 위험/대규모 작업 시

> **적용 조건**: 다수 파일 변경, 아키텍처 변경, 운영 영향이 있는 작업.
> **미적용 조건**: 단순 읽기, 단순 버그 수정, 사전 분석.

### Plan Mode 활용

위험하거나 범위가 큰 작업은 다음 순서로 진행하십시오.

1. **Plan Mode**에서 요구사항 분석, 영향도 파악, Change Plan 수립
   - 작업 범위(In Scope)와 제외 범위(Out of Scope) 구분
   - 영향 영역(Impact Area)과 보호 영역(Protected Area) 식별
   - 변경할 파일 목록과 변경 사유 작성
   - 검증 방법 정의
2. 사용자 승인
3. **Act Mode**로 전환
4. Plan대로만 구현 (범위 이탈 금지)

---

## Git/K8s/DB 명령 실행 시

> **적용 조건**: `git`, `kubectl`, `helm`, 데이터베이스 관련 명령 실행 시.
> **미적용 조건**: 위 명령을 포함하지 않는 작업.

### 보호 영역 명령 제한

다음 작업도 사용자의 명시적인 요청 없이는 수행하지 않습니다.

- `git commit`
- `git push`
- `git push --force`
- `git reset --hard`
- `git clean -fd`
- `kubectl apply`
- `kubectl delete`
- `helm upgrade`
- 데이터베이스 데이터 삭제
- 운영환경 배포

### Cline 한계

Claude Code의 `.claude/settings.json` permissions 설정은 `allow`/`ask`/`deny`로 세분화된 제어가 가능하지만,
Cline은 `requires_approval` 파라미터만 지원합니다. 위 명령들은 항상 `requires_approval: true`로 설정하십시오.

---

## 특수 작업 필요 시

> **적용 조건**: 특수 분석, 검증, 계획 수립이 필요한 작업.
> **미적용 조건**: 단순 파일 읽기/수정.

### Skill 사용 규칙 (Skill Usage)

Cline에서 OpenManager Skill을 사용할 때는 `use_skill` 도구를 활용하십시오.

사용 가능한 Skill:
- `om-project-context` — 프로젝트 맥락 정렬
- `om-rule-router` — 적용 Rule 선택
- `om-change-risk-review` — 변경사항 위험 검토
- `om-validation-plan` — 검증 계획 수립
- `om-requirements-collector` — 기능별 요구사항 수집 및 정리
- `om-search-first-analysis` — 기존 구현 탐색
- `om-change-plan` — 변경 계획 수립
- `om-spec-request` — Spec 요청 정리
- `om-quality-gate` — 품질 게이트 검증
- `om-implementation-validation` — 구현 검증
- `om-tool-audit` — Tool 사용 감사
- `om-hookops-review` — HookOps 검토
- `om-scenario-validation` — 시나리오 검증
- `om-change-history` — 변경 이력 작성
- `om-lessons-metrics-review` — Lessons Learned 지표 검토
- `om-pilot-application` — Pilot 적용
- `om-team-onboarding-review` — 팀 온보딩 검토
- `om-worktree-review` — Worktree 검토
- `om-harness-operation` — Harness 운영
- `om-jira-readonly-analysis` — Jira 읽기 전용 분석

### Cline 한계

Claude Code는 Sub-Agent(전문 검토 Agent)를 호출하여 특정 도메인을 검토할 수 있지만,
Cline은 Sub-Agent 자동 호출을 지원하지 않습니다. 대신 `use_skill` 도구로 Skill을 호출하여 유사한 기능을 수행할 수 있습니다.

Sub-Agent 파일(`.claude/agents/om/*.md`)은 참조용으로 보존되어 있으며, 필요한 경우 수동으로 읽어서 활용할 수 있습니다.