#!/usr/bin/env bash

set -u

project_root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$project_root" || exit 1

check_mode="${1:-full}"
case "$check_mode" in
  full|--security-only) ;;
  *)
    printf 'Usage: %s [--security-only]\n' "$0" >&2
    exit 2
    ;;
esac

failure_count=0
warning_count=0

pass() {
  printf '[PASS] %s\n' "$1"
}

fail() {
  printf '[FAIL] %s\n' "$1"
  failure_count=$((failure_count + 1))
}

warn() {
  printf '[WARN] %s\n' "$1"
  warning_count=$((warning_count + 1))
}

required_files=(
  "README.md"
  "Dockerfile"
  ".dockerignore"
  ".gitignore"
  "nginx/default.conf"
  "site/index.html"
  "site/styles.css"
  "scripts/sanitize-log.sh"
  "scripts/pre-submit-check.sh"
)

for required_file in "${required_files[@]}"; do
  if [ -f "$required_file" ] && [ -s "$required_file" ] && [ ! -L "$required_file" ]; then
    pass "필수 파일 존재: $required_file"
  else
    fail "필수 파일이 없거나 비어 있거나 심볼릭 링크임: $required_file"
  fi
done

required_evidence_files=(
  "logs/01-environment.txt"
  "logs/02-cli-permissions.txt"
  "logs/03-docker-basic.txt"
  "logs/04-web-server.txt"
  "logs/05-bind-mount.txt"
  "logs/06-volume.txt"
  "logs/07-git.txt"
  "evidence/port-mapping-browser.png"
  "evidence/vscode-github-link.png"
)

if [ "$check_mode" = "full" ]; then
  placeholder_regex='PENDING|TODO|YOUR_[A-Z_]+|\[실제 [^]]*(붙여넣기|기록)\]|\[제출 직전 교체\]'
  if command -v rg >/dev/null 2>&1; then
    placeholder_matches="$(rg -n "$placeholder_regex" README.md 2>/dev/null)"
    placeholder_status=$?
  else
    placeholder_matches="$(grep -En "$placeholder_regex" README.md 2>/dev/null)"
    placeholder_status=$?
  fi

  if [ "$placeholder_status" -gt 1 ]; then
    fail "README 자리표시자 검색 명령이 실패함"
  elif [ -n "$placeholder_matches" ]; then
    fail "README에 제출 전 교체할 표시가 남아 있습니다."
    printf '%s\n' "$placeholder_matches"
  else
    pass "README의 제출 전 교체 표시 없음"
  fi

  mandatory_unchecked_regex='^- \[ \] \*\*필수\*\*'
  if command -v rg >/dev/null 2>&1; then
    mandatory_unchecked="$(
      rg -n "$mandatory_unchecked_regex" README.md 2>/dev/null
    )"
    mandatory_status=$?
  else
    mandatory_unchecked="$(
      grep -En "$mandatory_unchecked_regex" README.md 2>/dev/null
    )"
    mandatory_status=$?
  fi

  if [ "$mandatory_status" -gt 1 ]; then
    fail "필수 체크리스트 검색 명령이 실패함"
  elif [ -n "$mandatory_unchecked" ]; then
    fail "완료하지 않은 필수 체크 항목이 있습니다."
    printf '%s\n' "$mandatory_unchecked"
  else
    pass "필수 수행 체크리스트 완료"
  fi

  for evidence_file in "${required_evidence_files[@]}"; do
    if [ -f "$evidence_file" ] && [ -s "$evidence_file" ] && [ ! -L "$evidence_file" ]; then
      pass "증거 파일 존재: $evidence_file"
    else
      fail "증거 파일이 없거나 비어 있거나 심볼릭 링크임: $evidence_file"
    fi
  done

  if command -v file >/dev/null 2>&1; then
    for image_file in \
      "evidence/port-mapping-browser.png" \
      "evidence/vscode-github-link.png"; do
      if [ -f "$image_file" ]; then
        if file -b "$image_file" | grep -q '^PNG image data'; then
          pass "PNG 형식 확인: $image_file"
        else
          fail "확장자와 실제 PNG 형식이 다름: $image_file"
        fi
      fi
    done
  else
    fail "PNG 형식 확인에 필요한 file 명령을 찾을 수 없음"
  fi
fi

git_root=""
if git_root="$(git rev-parse --show-toplevel 2>/dev/null)"; then
  canonical_git_root="$(CDPATH= cd -- "$git_root" && pwd -P)"
  canonical_project_root="$(pwd -P)"
  canonical_parent_root="$(CDPATH= cd -- .. && pwd -P)"
  # 미션 폴더 자체가 저장소이거나, 제출 저장소의 직속 서브폴더인 경우만 허용합니다.
  # 그보다 상위(홈 디렉터리 등)가 저장소 루트라면 무관한 개인 파일이 함께 커밋될 수 있습니다.
  if [ "$canonical_git_root" = "$canonical_project_root" ]; then
    pass "현재 프로젝트 루트가 독립 Git 저장소임"
  elif [ "$canonical_git_root" = "$canonical_parent_root" ]; then
    pass "제출 저장소의 서브폴더로 관리됨: $git_root"
  else
    fail "저장소 루트가 상위 폴더에 있음: $git_root"
  fi

  tracked_sensitive_files="$(
    git ls-files |
      grep -E '(^|/)(\.env($|\.)|id_(rsa|ed25519)($|\.)|.*\.(key|pem)$)' ||
      true
  )"
  tracked_sensitive_files="$(
    printf '%s\n' "$tracked_sensitive_files" |
      grep -Ev '(^|/)\.env\.example$|\.pub$' ||
      true
  )"
  if [ -n "$tracked_sensitive_files" ]; then
    fail "민감할 수 있는 파일이 Git 추적 대상입니다."
    printf '%s\n' "$tracked_sensitive_files"
  else
    pass "Git 추적 파일명에서 대표적인 비밀 파일 미검출"
  fi

  current_branch="$(git branch --show-current 2>/dev/null || true)"
  if [ "$current_branch" = "main" ]; then
    pass "현재 브랜치가 main임"
  else
    fail "현재 브랜치가 main이 아님: ${current_branch:-unknown}"
  fi

  for required_file in "${required_files[@]}"; do
    if git ls-files --error-unmatch "$required_file" >/dev/null 2>&1; then
      pass "Git 추적 필수 파일: $required_file"
    else
      fail "Git에 추가되지 않은 필수 파일: $required_file"
    fi
  done

  if [ "$check_mode" = "full" ]; then
    origin_url="$(git remote get-url origin 2>/dev/null || true)"
    if [ -n "$origin_url" ]; then
      case "$origin_url" in
        http://*@*|https://*@*)
          fail "origin URL에 자격 증명처럼 보이는 사용자 정보가 포함됨"
          ;;
        https://github.com/*|git@github.com:*|ssh://git@github.com/*)
          pass "GitHub origin 원격 저장소가 설정됨"
          ;;
        *)
          fail "origin이 github.com 저장소 형식이 아님"
          ;;
      esac
    else
      fail "origin 원격 저장소가 설정되지 않음"
    fi

    upstream_branch="$(
      git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null ||
        true
    )"
    if [ -n "$upstream_branch" ]; then
      pass "원격 추적 브랜치 설정됨: $upstream_branch"
      behind_count="$(git rev-list --count 'HEAD..@{upstream}' 2>/dev/null || true)"
      ahead_count="$(git rev-list --count '@{upstream}..HEAD' 2>/dev/null || true)"
      if [ "$behind_count" = "0" ] && [ "$ahead_count" = "0" ]; then
        pass "로컬 HEAD와 원격 추적 브랜치가 동기화됨"
      else
        fail "로컬/원격 추적 브랜치 차이: behind=${behind_count:-?}, ahead=${ahead_count:-?}"
      fi
    else
      fail "현재 브랜치에 원격 추적 브랜치가 없음"
    fi

    for evidence_file in "${required_evidence_files[@]}"; do
      if git ls-files --error-unmatch "$evidence_file" >/dev/null 2>&1; then
        pass "Git 추적 증거: $evidence_file"
      else
        fail "Git에 추가되지 않은 증거: $evidence_file"
      fi
    done
  fi

  if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
    warn "Git 작업 트리에 아직 커밋할 변경이 있습니다."
  else
    pass "Git 작업 트리가 깨끗함"
  fi
else
  fail "현재 프로젝트가 독립 Git 저장소가 아님"
fi

secret_regex='((ghp|gho|ghu|ghs|ghr)_[[:alnum:]]{20,}|github_pat_[[:alnum:]_]{20,}|glpat-[[:alnum:]_-]{20,}|xox[baprs]-[[:alnum:]-]{20,}|npm_[[:alnum:]]{20,}|sk-(proj|svcacct)-[[:alnum:]_-]{20,}|A(KIA|SIA)[[:alnum:]]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----)'
if command -v rg >/dev/null 2>&1; then
  secret_files="$(
    rg -l --hidden --no-ignore \
      -g '!.git/**' \
      -g '!scripts/pre-submit-check.sh' \
      "$secret_regex" . 2>/dev/null
  )"
  secret_status=$?
else
  secret_files=""
  secret_status=1
  secret_file_list="$(
    mktemp "${TMPDIR:-/tmp}/pre-submit-files.XXXXXX" 2>/dev/null ||
      true
  )"
  if [ -z "$secret_file_list" ]; then
    secret_status=2
  elif find . -type f \
    ! -path './.git/*' \
    ! -path './scripts/pre-submit-check.sh' \
    -print0 >"$secret_file_list" 2>/dev/null; then
    while IFS= read -r -d '' candidate_file; do
      grep -IlE "$secret_regex" "$candidate_file" >/dev/null 2>&1
      grep_status=$?
      if [ "$grep_status" -eq 0 ]; then
        if [ -n "$secret_files" ]; then
          secret_files="${secret_files}
${candidate_file}"
        else
          secret_files="$candidate_file"
        fi
        secret_status=0
      elif [ "$grep_status" -gt 1 ]; then
        secret_status=2
        break
      fi
    done <"$secret_file_list"
  else
    secret_status=2
  fi
  if [ -n "$secret_file_list" ]; then
    rm -f "$secret_file_list"
  fi
fi

if [ "$secret_status" -gt 1 ]; then
  fail "텍스트 비밀 패턴 검색 명령이 실패함"
elif [ -n "$secret_files" ]; then
  fail "토큰 또는 개인키 패턴이 의심되는 파일이 있습니다. 값은 출력하지 않습니다."
  printf '%s\n' "$secret_files"
else
  pass "텍스트 파일에서 대표적인 토큰·개인키 패턴 미검출"
fi

if [ -n "$git_root" ]; then
  staged_secret_files="$(
    git grep --cached -Il -E "$secret_regex" \
      -- . ':(exclude)scripts/pre-submit-check.sh' 2>/dev/null
  )"
  staged_secret_status=$?
  if [ "$staged_secret_status" -gt 1 ]; then
    fail "Git 인덱스 비밀 패턴 검색 명령이 실패함"
  elif [ -n "$staged_secret_files" ]; then
    fail "Git 인덱스에서 토큰 또는 개인키 패턴이 의심되는 파일이 있음"
    printf '%s\n' "$staged_secret_files"
  else
    pass "Git 인덱스에서 대표적인 토큰·개인키 패턴 미검출"
  fi
fi

printf '\n검사 요약: 실패 %d건, 경고 %d건\n' "$failure_count" "$warning_count"
printf 'PNG/JPG 내부 문자열과 화면 노출은 자동 검사할 수 없으므로 직접 확인하세요.\n'

if [ "$failure_count" -gt 0 ]; then
  exit 1
fi
