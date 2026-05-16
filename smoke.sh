#!/usr/bin/env bash
# Smoke-test для Hugo Source (PR2). Запускается ПОСЛЕ деплоя.
# Usage:  ./smoke.sh https://<slug>.layero.ru
set -u
BASE="${1:-}"
[[ -z "$BASE" ]] && { echo "usage: $0 <base_url>" >&2; exit 2; }
BASE="${BASE%/}"

pass=0; fail=0
check() {
    local label="$1" url="$2" marker="$3" body
    body="$(curl -fsS -L --max-time 10 "$url" 2>/dev/null || true)"
    if [[ -z "$body" ]]; then
        printf "  ✗ %-40s — empty response\n" "$label"; fail=$((fail+1)); return
    fi
    if grep -qF "$marker" <<<"$body"; then
        printf "  ✓ %-40s\n" "$label"; pass=$((pass+1))
    else
        printf "  ✗ %-40s — '%s' missing\n" "$label" "$marker"; fail=$((fail+1))
    fi
}

echo "Smoke against $BASE"
check "home /"                       "$BASE/"                          'data-page="home"'
check "single /about/"               "$BASE/about/"                    'data-page="single"'
check "single /about (no slash)"     "$BASE/about"                     'data-page="single"'
check "list /posts/"                 "$BASE/posts/"                    'data-page="list"'
check "nested single /posts/hello-world/" "$BASE/posts/hello-world/"   'data-page="single"'
check "spa fallback /totally-missing" "$BASE/totally-missing"          'data-page="home"'

echo; echo "passed: $pass, failed: $fail"
[[ $fail -eq 0 ]] && exit 0 || exit 1
