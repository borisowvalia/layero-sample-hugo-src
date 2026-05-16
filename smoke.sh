#!/usr/bin/env bash
# Smoke-test для Hugo Source (PR2). Запускается ПОСЛЕ деплоя.
# Usage:  ./smoke.sh https://<slug>.layero.ru
set -u
BASE="${1:-}"
[[ -z "$BASE" ]] && { echo "usage: $0 <base_url>" >&2; exit 2; }
BASE="${BASE%/}"

pass=0; fail=0
check() {
    local label="$1" url="$2" page_marker="$3" body
    body="$(curl -fsS -L --max-time 10 "$url" 2>/dev/null || true)"
    if [[ -z "$body" ]]; then
        printf "  ✗ %-40s — empty response\n" "$label"; fail=$((fail+1)); return
    fi
    # Hugo --minify strips attribute quotes (data-page="home" → data-page=home),
    # so accept both shapes via regex.
    if grep -qE "data-page=\"?${page_marker}\"?" <<<"$body"; then
        printf "  ✓ %-40s\n" "$label"; pass=$((pass+1))
    else
        printf "  ✗ %-40s — page='%s' not found\n" "$label" "$page_marker"; fail=$((fail+1))
    fi
}

echo "Smoke against $BASE"
check "home /"                            "$BASE/"                       'home'
check "single /about/"                    "$BASE/about/"                 'single'
check "single /about (no slash)"          "$BASE/about"                  'single'
check "list /posts/"                      "$BASE/posts/"                 'list'
check "nested single /posts/hello-world/" "$BASE/posts/hello-world/"     'single'
check "spa fallback /totally-missing"     "$BASE/totally-missing"        'home'

echo; echo "passed: $pass, failed: $fail"
[[ $fail -eq 0 ]] && exit 0 || exit 1
