#!/usr/bin/env bash
# =============================================================================
# OpenManager Cline Hook E2E Test
#
# PreToolUse와 PostToolUse Hook의 모든 기능을 종단간 검증합니다.
# =============================================================================

set -u

PASS=0
FAIL=0
TESTS=()

# 색상
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

HOOKS_DIR="$(cd "$(dirname "$0")" && pwd)"
PRETOOL="$HOOKS_DIR/PreToolUse"
POSTTOOL="$HOOKS_DIR/PostToolUse"

assert_blocked() {
  local desc="$1"
  local input="$2"
  local expected_msg="$3"

  local result
  result="$(printf '%s' "$input" | bash "$PRETOOL" 2>/dev/null)"

  if echo "$result" | jq -e '.cancel == true' >/dev/null 2>&1; then
    local msg
    msg="$(echo "$result" | jq -r '.errorMessage' 2>/dev/null)"
    if echo "$msg" | grep -q "$expected_msg"; then
      echo -e "  ${GREEN}✅ PASS${NC} $desc"
      PASS=$((PASS + 1))
    else
      echo -e "  ${RED}❌ FAIL${NC} $desc"
      echo "     기대 메시지 포함: $expected_msg"
      echo "     실제 메시지: $msg"
      FAIL=$((FAIL + 1))
    fi
  else
    echo -e "  ${RED}❌ FAIL${NC} $desc (차단되지 않음)"
    FAIL=$((FAIL + 1))
  fi
}

assert_allowed() {
  local desc="$1"
  local input="$2"

  local result
  result="$(printf '%s' "$input" | bash "$PRETOOL" 2>/dev/null)"

  if echo "$result" | jq -e '.cancel == false' >/dev/null 2>&1; then
    echo -e "  ${GREEN}✅ PASS${NC} $desc"
    PASS=$((PASS + 1))
  else
    local msg
    msg="$(echo "$result" | jq -r '.errorMessage // "알 수 없음"' 2>/dev/null)"
    echo -e "  ${RED}❌ FAIL${NC} $desc (차단됨: $msg)"
    FAIL=$((FAIL + 1))
  fi
}

assert_posttool_log() {
  local desc="$1"
  local input="$2"
  local expected_tool="$3"

  # PostToolUse 실행
  printf '%s' "$input" | bash "$POSTTOOL" >/dev/null 2>&1

  # 로그 파일 확인
  LOG_FILE="$HOME/.local/state/openmanager/cline/tool-usage.jsonl"
  if [ ! -f "$LOG_FILE" ]; then
    echo -e "  ${RED}❌ FAIL${NC} $desc (로그 파일 없음: $LOG_FILE)"
    FAIL=$((FAIL + 1))
    return
  fi

  # 마지막 로그 레코드 확인
  local last
  last="$(tail -1 "$LOG_FILE" 2>/dev/null)"
  if echo "$last" | jq -e ".tool == \"$expected_tool\"" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✅ PASS${NC} $desc"
    PASS=$((PASS + 1))
  else
    echo -e "  ${RED}❌ FAIL${NC} $desc (tool mismatch)"
    echo "     기대: $expected_tool"
    echo "     실제: $(echo "$last" | jq -r '.tool // "N/A"' 2>/dev/null)"
    FAIL=$((FAIL + 1))
  fi
}

echo "==========================================="
echo "  Cline Hook E2E 테스트"
echo "  Hook 디렉토리: $HOOKS_DIR"
echo "==========================================="
echo ""

# ==================================================================
echo "[01] PreToolUse: 위험 명령 차단"
echo "---------------------------------------------"

# 1.1 git reset --hard
assert_blocked "git reset --hard 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"git reset --hard HEAD"}}' \
  "git reset --hard"

# 1.2 rm -rf
assert_blocked "rm -rf 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"rm -rf /tmp/test"}}' \
  "rm -rf"

# 1.3 sudo rm -rf
assert_blocked "sudo rm -rf 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"sudo rm -rf /etc"}}' \
  "sudo rm"

# 1.4 git clean -fdx
assert_blocked "git clean -fdx 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"git clean -fdx"}}' \
  "git clean"

# 1.5 git push --force
assert_blocked "git push --force 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"git push --force origin main"}}' \
  "강제 Push"

# 1.6 chmod -R 777
assert_blocked "chmod -R 777 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"chmod -R 777 /some/dir"}}' \
  "chmod -R 777"

# 1.7 shutdown
assert_blocked "shutdown 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"sudo shutdown -h now"}}' \
  "시스템 종료"

# 1.8 kubectl delete namespace
assert_blocked "kubectl delete namespace 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"kubectl delete namespace test"}}' \
  "Kubernetes"

# 1.9 helm uninstall
assert_blocked "helm uninstall 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"helm uninstall my-release"}}' \
  "helm uninstall"

# 1.10 docker system prune
assert_blocked "docker system prune 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"docker system prune -a"}}' \
  "docker system prune"

# 1.11 dangerously-skip-permissions
assert_blocked "--dangerously-skip-permissions 차단" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"some-tool --dangerously-skip-permissions"}}' \
  "권한 우회"

echo ""

# ==================================================================
echo "[02] PreToolUse: 안전한 명령 통과"
echo "---------------------------------------------"

# 2.1 ls
assert_allowed "ls (안전)" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"ls -la"}}'

# 2.2 cat
assert_allowed "cat (안전)" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"cat README.md"}}'

# 2.3 git status
assert_allowed "git status (안전)" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"git status"}}'

# 2.4 npm install
assert_allowed "npm install (안전)" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"npm install"}}'

# 2.5 echo
assert_allowed "echo (안전)" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":"echo hello"}}'

echo ""

# ==================================================================
echo "[03] PreToolUse: 민감 파일 접근 차단"
echo "---------------------------------------------"

# 3.1 .env 읽기
assert_blocked ".env 파일 Read 차단" \
  '{"hookName":"PreToolUse","tool":"Read","input":{"filePath":".env"}}' \
  "민감 파일"

# 3.2 .env.production 읽기
assert_blocked ".env.* 파일 Read 차단" \
  '{"hookName":"PreToolUse","tool":"Read","input":{"filePath":"config/.env.production"}}' \
  "민감 파일"

# 3.3 credentials 파일 읽기
assert_blocked "credentials 파일 Read 차단" \
  '{"hookName":"PreToolUse","tool":"Read","input":{"filePath":"/path/to/credentials.json"}}' \
  "인증 정보"

# 3.4 .pem 파일 읽기
assert_blocked ".pem 인증서 파일 Read 차단" \
  '{"hookName":"PreToolUse","tool":"Read","input":{"filePath":"/path/to/cert.pem"}}' \
  "인증서"

# 3.5 일반 파일 (통과)
assert_allowed "일반 .ts 파일 Read (통과)" \
  '{"hookName":"PreToolUse","tool":"Read","input":{"filePath":"src/index.ts"}}'

# 3.6 일반 파일 Write (통과)
assert_allowed "일반 .md 파일 Write (통과)" \
  '{"hookName":"PreToolUse","tool":"Write","input":{"filePath":"README.md"}}'

echo ""

# ==================================================================
echo "[04] PreToolUse: 잘못된 입력 처리"
echo "---------------------------------------------"

# 4.1 빈 command (통과)
assert_allowed "빈 command (통과)" \
  '{"hookName":"PreToolUse","tool":"Bash","input":{"command":""}}'

# 4.2 알 수 없는 Hook 타입 (통과)
assert_allowed "알 수 없는 Hook 타입 (통과)" \
  '{"hookName":"UnknownHook","tool":"Bash","input":{"command":"rm -rf /"}}'

echo ""

# ==================================================================
echo "[05] PostToolUse: 감사 로그 기록"
echo "---------------------------------------------"

# 5.1 Bash 로깅
assert_posttool_log "Bash 명령 로깅" \
  '{"hookName":"PostToolUse","tool":"Bash","taskId":"e2e-test","sessionId":"e2e-session","input":{"command":"ls -la"},"durationMs":"50","error":""}' \
  "Bash"

# 5.2 Read 로깅
assert_posttool_log "Read 접근 로깅" \
  '{"hookName":"PostToolUse","tool":"Read","taskId":"e2e-test","sessionId":"e2e-session","input":{"filePath":"src/index.ts"},"durationMs":"30","error":""}' \
  "Read"

# 5.3 Write 로깅
assert_posttool_log "Write 접근 로깅" \
  '{"hookName":"PostToolUse","tool":"Write","taskId":"e2e-test","sessionId":"e2e-session","input":{"filePath":"output.txt"},"durationMs":"20","error":""}' \
  "Write"

# 5.4 에러 케이스 로깅
assert_posttool_log "에러 발생 로깅" \
  '{"hookName":"PostToolUse","tool":"Bash","taskId":"e2e-test","sessionId":"e2e-session","input":{"command":"invalid-command"},"durationMs":"100","error":"command not found"}' \
  "Bash"

echo ""

# ==================================================================
echo "[06] PostToolUse: 로그 파일 검증"
echo "---------------------------------------------"
LOG_FILE="$HOME/.local/state/openmanager/cline/tool-usage.jsonl"
if [ -f "$LOG_FILE" ]; then
  echo -e "  ${GREEN}✅ PASS${NC} 로그 파일 존재: $LOG_FILE"

  LINE_COUNT="$(wc -l < "$LOG_FILE")"
  echo -e "  ${YELLOW}ℹ️  INFO${NC} 로그 레코드 수: $LINE_COUNT"

  # 최근 3개 레코드 출력
  echo "  최근 3개 레코드:"
  tail -3 "$LOG_FILE" | while IFS= read -r line; do
    echo "    $line" | jq -c '{ts, tool, duration_ms, error_present}' 2>/dev/null
  done
  PASS=$((PASS + 1))
else
  echo -e "  ${RED}❌ FAIL${NC} 로그 파일 없음: $LOG_FILE"
  FAIL=$((FAIL + 1))
fi

echo ""

# ==================================================================
echo "==========================================="
echo -e "  결과: ${GREEN}$PASS 통과${NC} / ${RED}$FAIL 실패${NC}"
echo "==========================================="

# 종료 코드
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0