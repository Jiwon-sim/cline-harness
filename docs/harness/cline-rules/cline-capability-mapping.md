# Cline Harness 기능 매핑 (Claude Code → Cline)

## 목적

Claude Code에서 사용하는 기능을 Cline에서 사용할 수 있는지 매핑하고,
지원되지 않는 기능에 대한 대체 방안을 제시합니다.

---

## 1. 지원하는 기능 (✅ → 그대로 사용 가능)

| Claude Code 기능 | Cline 상태 | 비고 |
|---|---|---|
| `.clinerules` (전역 규칙) | ✅ 완전 지원 | Cline의 핵심 설정 파일, 모든 규칙을 이곳에 정의 |
| `execute_command` (CLI 명령) | ✅ 완전 지원 | `requires_approval` 파라미터로 권한 제어 |
| `read_file` / `write_to_file` / `replace_in_file` | ✅ 완전 지원 | 파일 읽기/쓰기 모두 동일 |
| `search_files` (Grep/Glob) | ✅ 완전 지원 | Claude Code의 Grep/Glob 도구와 동일 |
| `list_files` (디렉토리 목록) | ✅ 완전 지원 | Claude Code의 Glob 도구와 유사 |
| `list_code_definition_names` | ✅ 완전 지원 | 소스 코드 정의 탐색 |
| `ask_followup_question` | ✅ 완전 지원 | 사용자 질문 |
| `attempt_completion` | ✅ 완전 지원 | 작업 완료 보고 |
| `use_skill` (Skill 호출) | ✅ 완전 지원 | Claude Code Skill을 Cline에서도 호출 가능 |
| `use_mcp_tool` / `access_mcp_resource` | ✅ 완전 지원 | MCP 서버 연결 |
| `.mcp.json` (MCP 설정) | ✅ 완전 지원 | 동일 포맷 사용 |
| Markdown 문서 (docs/harness/) | ✅ 완전 지원 | 그대로 사용 가능 |
| `.claude/rules/om/*.md` (규칙 파일) | ✅ 완전 지원 | 참조용으로 그대로 사용 가능, 단 자동 로딩은 안 됨 |
| `.claude/skills/om-*/SKILL.md` | ✅ 완전 지원 | `use_skill`로 호출 가능 |

---

## 2. 일부만 지원하는 기능 (⚠️ → 대체 방안 필요)

### 2.1 PreToolUse Hook (명령 차단)

| 항목 | Claude Code | Cline |
|---|---|---|
| 실시간 차단 | ✅ `om-block-dangerous-bash.sh`가 명령 실행 전 차단 | ❌ Hook 메커니즘 없음 |
| 민감 파일 차단 | ✅ `om-protect-sensitive-files.sh`가 접근 차단 | ❌ Hook 메커니즘 없음 |

**Cline 대체 방안:**
- `.clinerules` 1.10(민감 파일 보호)에 차단 대상 명시
- 위험 명령은 `execute_command` 호출 시 `requires_approval: true` 설정
- 실수로 접근한 경우 `.clinerules` 규칙에 따라 즉시 중단 후 사용자에게 보고

**한계:** Claude Code는 Hook이 실시간으로 차단하지만, Cline은 AI가 스스로 규칙을 준수해야 합니다. 사용자가 최종 감시자 역할을 합니다.

### 2.2 PostToolUse Hook (감사 로그)

| 항목 | Claude Code | Cline |
|---|---|---|
| 자동 기록 | ✅ `om-log-tool-usage.sh`가 모든 Tool 사용을 JSONL에 기록 | ❌ 자동 기록 없음 |

**Cline 대체 방안:**
- 작업 완료 시 `attempt_completion` 결과에 수동 Audit 로그 포함
- Audit 기록 항목: 사용 도구, 파라미터, 성공/실패, 예외 상황
- 참조 양식: `docs/harness/templates/tool-usage-audit-template.md`

**한계:** 자동 기록이 불가능하므로, 모든 Tool 사용을 수동으로 추적해야 합니다. 일부 기록 누락 가능성이 있습니다.

### 2.3 Sub-Agent (전문 검토 Agent)

| 항목 | Claude Code | Cline |
|---|---|---|
| Sub-Agent 호출 | ✅ 자동 라우팅으로 특정 Agent 호출 가능 | ❌ Sub-Agent 자동 호출 미지원 |

**Cline 대체 방안:**
- `use_skill` 도구로 Skill을 호출하여 유사 기능 수행
- Sub-Agent 파일(`.claude/agents/om/*.md`)을 수동으로 읽어 검토 기준 참조
- 예: `om-architecture-reviewer` → `om-project-context` Skill + 수동 참조

**한계:** Claude Code의 자동 라우팅만큼 매끄럽지 않습니다. 사용자가 명시적으로 Skill 호출을 요청해야 합니다.

### 2.4 권한 제어 (Permissions)

| 항목 | Claude Code | Cline |
|---|---|---|
| 세분화 | ✅ allow/ask/deny 3단계 + 툴별/패턴별 세부 설정 | ⚠️ `requires_approval: true/false` 2단계만 지원 |

**Cline 대체 방안:**
- `requires_approval: true` — 위험 명령에 설정
- `requires_approval: false` — 안전한 명령에 설정
- `.clinerules`에 금지 명령 목록과 민감 파일 목록을 명시

**한계:** Claude Code처럼 특정 패턴(예: `git add *`만 ask)으로 세분화할 수 없습니다.

---

## 3. 지원하지 않는 기능 (❌ → 제외 또는 우회)

| Claude Code 기능 | Cline 상태 | 처리 방안 |
|---|---|---|
| **Sandbox** | ❌ 미지원 | `.clinerules` 규칙으로 안전 장치 제공, 사용자 주의에 의존 |
| **자동 Hook 실행** | ❌ 미지원 | Cline에 Hook 메커니즘 없음, 규칙 준수에 의존 |
| **paths 기반 Rule 자동 로딩** | ❌ 미지원 | 작업 대상에 맞는 Rule 파일을 수동으로 참조 |
| **`.claude/settings.json` 권한 설정** | ❌ 미지원 | Cline은 `.clinerules`의 `requires_approval`만 지원 |
| **`CLAUDE.md` 자동 로딩** | ❌ 미지원 | `.clinerules`가 CLAUDE.md 역할을 대체 |
| **`AGENTS.md` 자동 로딩** | ❌ 미지원 | `.clinerules` 1.4에서 수동 참조 지시 |

### 3.1 Sandbox 미지원 대응

Claude Code는 Sandbox에서 코드를 실행하여 시스템 영향을 격리하지만, Cline은 이 기능이 없습니다.

**대응 방안:**
- `.clinerules`에 금지 명령 목록을 명시적으로 작성
- 모든 위험 명령은 `requires_approval: true` 설정
- 민감 파일 경로를 명시하여 접근 금지
- 사용자가 최종 승인권자로서 모든 위험 작업을 검토

### 3.2 paths 기반 Rule 자동 로딩 미지원 대응

Claude Code는 `.claude/rules/om/backend-go.md`의 YAML Frontmatter에 정의된 `paths` 조건을 기반으로
해당 파일이 작업 중일 때만 자동 로딩합니다. Cline은 이 기능이 없습니다.

**대응 방안:**
- `.clinerules` Part 3(File Matching Rule)에 참조 테이블 제공
- 작업 대상 파일에 따라 `docs/harness/cline-rules/file-matching-rules.md`를 수동 참조
- AI가 작업 시작 전에 작업 대상 파일을 확인하고 적절한 규칙을 선택

---

## 4. 기능별 대체 방안 요약

| 필요한 기능 | Claude Code 방식 | Cline 방식 |
|---|---|---|
| 위험 명령 차단 | PreToolUse Hook (`om-block-dangerous-bash.sh`) | `requires_approval: true` + 금지 목록 |
| 민감 파일 보호 | PreToolUse Hook (`om-protect-sensitive-files.sh`) | `.clinerules` 금지 목록 + 규칙 준수 |
| Tool 사용 감사 | PostToolUse Hook (`om-log-tool-usage.sh`) | 작업 완료 시 수동 Audit 로그 |
| 전문 검토 | Sub-Agent (`om-*-reviewer.md`) | `use_skill` + 수동 파일 참조 |
| 규칙 조건부 적용 | paths 기반 자동 로딩 | 수동 참조 테이블 |
| 코드 실행 격리 | Sandbox | 규칙 기반 안전 장치 |
| 권한 세분화 | allow/ask/deny 3단계 | `requires_approval` 2단계 |

---

## 5. Cline Harness 권장 설정 요약

```text
Cline에서 다음 파일이 실제로 동작합니다:
├── .clinerules                    ← ✅ Always Rule (핵심 규칙)
├── .mcp.json                      ← ✅ MCP 서버 연결
├── docs/harness/cline-rules/
│   ├── conditional-rules.md       ← ✅ Conditional Rule 상세
│   ├── file-matching-rules.md     ← ✅ File Matching Rule 상세
│   └── cline-capability-mapping.md ← ✅ 기능 매핑 가이드

다음 파일은 Cline에서 무시되지만 참조용으로 보존:
├── CLAUDE.md                      ← ❌ 자동 로딩 안 됨 (수동 참조)
├── AGENTS.md                      ← ❌ 자동 로딩 안 됨 (수동 참조)
├── .claude/
│   ├── settings.json              ← ❌ Hook/Sandbox 무시됨
│   ├── hooks/om/*.sh             ← ❌ 자동 실행 안 됨 (참조용)
│   ├── agents/om/*.md            ← ❌ Sub-Agent 무시됨 (참조용)
│   └── rules/om/*.md             ← ⚠️ paths 자동 로딩 안 됨 (수동 참조)