# Cline Harness 기능 매핑 (Claude Code → Cline)

## 목적

Claude Code에서 사용하는 기능을 Cline에서 사용할 수 있는지 매핑하고,
지원되지 않는 기능에 대한 대체 방안을 제시합니다.

> **최종 업데이트**: Cline v3.36+ Hook 지원 반영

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

### 2.1 PreToolUse Hook / PostToolUse Hook (Cline v3.36+ 지원)

| 항목 | Claude Code | Cline (v3.36+) |
|---|---|---|
| 기본 메커니즘 | ✅ `.claude/settings.json`에 Hook 정의 | ✅ `.clinerules/hooks/`에 스크립트 파일 |
| Hook 타입 | PreToolUse, PostToolUse, PostToolUseFailure | PreToolUse, PostToolUse, UserPromptSubmit, TaskStart, TaskResume, TaskCancel |
| 입력 형식 | Claude Code 전용 JSON 스키마 | Cline 전용 JSON 스키마 (다름) |
| 출력 형식 | `permissionDecision: "deny"` 형식 | `{"cancel": true/false, "errorMessage": "..."}` 형식 |
| 스크립트 파일명 | 자유로운 이름 (예: `om-block-dangerous-bash.sh`) | Hook 타입과 정확히 일치 (예: `PreToolUse`), 확장자 없음 |
| 스크립트 위치 | `.claude/hooks/om/` | `.clinerules/hooks/` (프로젝트) 또는 `~/Documents/Cline/Rules/Hooks/` (전역) |
| OS 지원 | 모든 OS | macOS, Linux (WSL2 포함), Windows ❌ |

**중요: 기존 `.claude/hooks/om/*.sh` 파일은 Claude Code 전용 포맷입니다.**
Cline에서 사용하려면 다음 항목을 변환해야 합니다:
- 파일명: `om-block-dangerous-bash.sh` → `PreToolUse` (확장자 없음)
- 위치: `.claude/hooks/om/` → `.clinerules/hooks/`
- 입력 JSON 처리: Cline의 JSON 스키마에 맞게 수정
- 출력 JSON: `{"cancel": true/false}` 형식으로 변경
- 권한: 실행 가능(`chmod +x`) 설정

```bash
# Cline Hook 출력 형식 예시
# 차단:
echo '{"cancel": true, "errorMessage": "차단 사유"}'

# 허용 + 컨텍스트 주입:
echo '{"cancel": false, "contextModification": "WORKSPACE_RULES: 규칙 내용"}'
```

**Cline Hook 제약사항:**
- Windows는 미지원 (WSL2에서는 Linux로 동작하므로 사용 가능)
- PostToolUseFailure는 별도 Hook 타입 없음 (PostToolUse에서 error 필드로 확인)
- ContextModification은 현재 API 요청에는 영향 없음, 이후 대화에만 영향

### 2.2 Sub-Agent (전문 검토 Agent)

| 항목 | Claude Code | Cline |
|---|---|---|
| Sub-Agent 호출 | ✅ 자동 라우팅으로 특정 Agent 호출 가능 | ❌ Sub-Agent 자동 호출 미지원 |

**Cline 대체 방안:**
- `use_skill` 도구로 Skill을 호출하여 유사 기능 수행
- Sub-Agent 파일(`.claude/agents/om/*.md`)을 수동으로 읽어 검토 기준 참조
- 예: `om-architecture-reviewer` → `om-project-context` Skill + 수동 참조

**한계:** Claude Code의 자동 라우팅만큼 매끄럽지 않습니다. 사용자가 명시적으로 Skill 호출을 요청해야 합니다.

### 2.3 권한 제어 (Permissions)

| 항목 | Claude Code | Cline |
|---|---|---|
| 세분화 | ✅ allow/ask/deny 3단계 + 툴별/패턴별 세부 설정 | ⚠️ `requires_approval: true/false` 2단계만 지원 |

**Cline 대체 방안:**
- `requires_approval: true` — 위험 명령에 설정
- `requires_approval: false` — 안전한 명령에 설정
- `.clinerules`에 금지 명령 목록과 민감 파일 목록을 명시
- Cline Hook(`PreToolUse`)으로 실시간 차단 가능 (단, JSON 스키마 변환 필요)

---

## 3. 지원하지 않는 기능 (❌ → 제외 또는 우회)

| Claude Code 기능 | Cline 상태 | 처리 방안 |
|---|---|---|
| **Sandbox** | ❌ 미지원 | `.clinerules` 규칙으로 안전 장치 제공, 사용자 주의에 의존 |
| **paths 기반 Rule 자동 로딩** | ❌ 미지원 | 작업 대상에 맞는 Rule 파일을 수동으로 참조 |
| **`.claude/settings.json` 권한 설정** | ❌ 미지원 | Cline은 `.clinerules`의 `requires_approval`만 지원 |
| **`CLAUDE.md` 자동 로딩** | ❌ 미지원 | `.clinerules`가 CLAUDE.md 역할을 대체 |
| **`AGENTS.md` 자동 로딩** | ❌ 미지원 | `.clinerules` 1.4에서 수동 참조 지시 |
| **PostToolUseFailure 전용 Hook** | ❌ 미지원 | PostToolUse Hook에서 error 필드로 확인 |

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
| 위험 명령 차단 | PreToolUse Hook (`om-block-dangerous-bash.sh`) | ⚠️ **변환 후 Cline Hook** (`.clinerules/hooks/PreToolUse`) 또는 `requires_approval: true` |
| 민감 파일 보호 | PreToolUse Hook (`om-protect-sensitive-files.sh`) | ⚠️ **변환 후 Cline Hook** (`.clinerules/hooks/PreToolUse`) 또는 `.clinerules` 금지 목록 |
| Tool 사용 감사 | PostToolUse Hook (`om-log-tool-usage.sh`) | ⚠️ **변환 후 Cline Hook** (`.clinerules/hooks/PostToolUse`) 또는 수동 Audit 로그 |
| 전문 검토 | Sub-Agent (`om-*-reviewer.md`) | `use_skill` + 수동 파일 참조 |
| 규칙 조건부 적용 | paths 기반 자동 로딩 | 수동 참조 테이블 |
| 코드 실행 격리 | Sandbox | 규칙 기반 안전 장치 |
| 권한 세분화 | allow/ask/deny 3단계 | `requires_approval` 2단계 + Cline Hook 보조 |

> **현재 상태**: `.cline/hooks/PreToolUse`와 `.cline/hooks/PostToolUse`가 이미 생성되어 있습니다.
> Cline 설정에서 Hook을 활성화하면 위험 명령 차단 및 민감 파일 접근 차단이 실시간으로 동작합니다.
> 감사 로그는 `~/.local/state/openmanager/cline/tool-usage.jsonl`에 자동 기록됩니다.

---

## 5. Claude Code Hook → Cline Hook 변환 가이드

### 5.1 입력 JSON 비교

| 필드 | Claude Code (입력) | Cline (입력) |
|---|---|---|
| Hook 이벤트명 | `hook_event_name` | `hookName` |
| Tool 이름 | `tool_name` | `tool` |
| Command | `tool_input.command` | `input.command` |
| 파일 경로 | `tool_input.file_path` | `input.filePath` |
| CWD | `cwd` | (별도 없음, `workspaceRoots`에서 확인) |
| 세션 ID | `session_id` | `taskId` |
| Permission 모드 | `permission_mode` | (별도 없음) |
| 실행 시간 | `duration_ms` | (별도 없음) |
| 오류 | `error` | `output` (PostToolUse 전용) |

### 5.2 출력 JSON 비교

| 동작 | Claude Code | Cline |
|---|---|---|
| 차단 | `{"hookSpecificOutput": {"permissionDecision": "deny", ...}}` | `{"cancel": true, "errorMessage": "사유"}` |
| 허용 | (기본 출력 없음) | `{"cancel": false}` |
| 허용 + 규칙 주입 | 지원 안 함 | `{"cancel": false, "contextModification": "WORKSPACE_RULES: ..."}` |

### 5.3 변환 예시 (om-block-dangerous-bash.sh → PreToolUse)

```bash
#!/usr/bin/env bash
set -u

INPUT="$(cat)"

# Cline 입력 JSON 파싱
HOOK_NAME="$(printf '%s' "$INPUT" | jq -r '.hookName // ""' 2>/dev/null)"
TOOL_NAME="$(printf '%s' "$INPUT" | jq -r '.tool // ""' 2>/dev/null)"
COMMAND="$(printf '%s' "$INPUT" | jq -r '.input.command // ""' 2>/dev/null)"

# Bash PreToolUse만 처리
if [ "$HOOK_NAME" != "PreToolUse" ] || [ "$TOOL_NAME" != "Bash" ]; then
  echo '{"cancel": false}'
  exit 0
fi

NORMALIZED_COMMAND="$(
  printf '%s' "$COMMAND" \
    | tr '\n' ' ' \
    | sed -E 's/[[:space:]]+/ /g; s/^[[:space:]]+//; s/[[:space:]]+$//'
)"

LOWER_COMMAND="$(printf '%s' "$NORMALIZED_COMMAND" | tr '[:upper:]' '[:lower:]')"

# 차단 규칙 (Claude Code Hook과 동일한 로직)
if [[ "$LOWER_COMMAND" =~ (^|[[:space:];&|])sudo[[:space:]]+rm[[:space:]]+(-[^[:space:]]*r|-[^[:space:]]*f) ]]; then
  echo '{"cancel": true, "errorMessage": "OpenManager Guardrail: sudo rm 계열 명령은 차단되었습니다."}'
  exit 0
fi

# ... 추가 차단 규칙 ...

echo '{"cancel": false}'
```

---

## 6. Cline Harness 권장 설정 요약

```text
Cline에서 다음 파일이 실제로 동작합니다:
├── .clinerules                      ← ✅ Always Rule (핵심 규칙)
├── .clinerules/hooks/
│   ├── PreToolUse                   ← ⚠️ Cline Hook (변환 후, 선택 사항)
│   └── PostToolUse                  ← ⚠️ Cline Hook (변환 후, 선택 사항)
├── .mcp.json                        ← ✅ MCP 서버 연결
├── docs/harness/cline-rules/
│   ├── conditional-rules.md         ← ✅ Conditional Rule 상세
│   ├── file-matching-rules.md       ← ✅ File Matching Rule 상세
│   └── cline-capability-mapping.md  ← ✅ 기능 매핑 가이드

다음 파일은 Cline에서 무시되지만 참조용으로 보존:
├── CLAUDE.md                        ← ❌ 자동 로딩 안 됨 (수동 참조)
├── AGENTS.md                        ← ❌ 자동 로딩 안 됨 (수동 참조)
├── .claude/
│   ├── settings.json                ← ❌ Claude Code 전용 설정
│   ├── hooks/om/*.sh               ← ❌ Claude Code 전용 Hook (Cline 변환 필요)
│   ├── agents/om/*.md              ← ❌ Sub-Agent 무시됨 (참조용)
│   └── rules/om/*.md               ← ⚠️ paths 자동 로딩 안 됨 (수동 참조)
```

## 7. Cline 전환 체크리스트

| 단계 | 항목 | 상태 | 비고 |
|---|---|---|---|
| 1 | `.clinerules` 작성 | ✅ 완료 | CLAUDE.md + AGENTS.md 통합 |
| 2 | Cline 기능 매핑 문서 | ✅ 완료 | `docs/harness/cline-rules/cline-capability-mapping.md` |
| 3 | 조건부 규칙 문서 | ✅ 완료 | `docs/harness/cline-rules/conditional-rules.md` |
| 4 | 파일 매칭 규칙 문서 | ✅ 완료 | `docs/harness/cline-rules/file-matching-rules.md` |
| 5 | Claude Code Hook → Cline Hook 변환 | ⚠️ 선택 사항 | `.clinerules/hooks/` 생성 필요 |
| 6 | `.mcp.json` MCP 서버 설정 | ⚠️ 선택 사항 | 필요 시 MCP 서버 연결 |