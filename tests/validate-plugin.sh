#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="${ROOT_DIR}/plugins/tweetflow/.codex-plugin/plugin.json"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

assert_exists() {
  [[ -e "$1" ]] || fail "expected path to exist: ${1#"${ROOT_DIR}/"}"
}

assert_missing() {
  [[ ! -e "$1" ]] || fail "legacy path must be removed: ${1#"${ROOT_DIR}/"}"
}

assert_contains() {
  local file="$1"
  local text="$2"
  grep -Fq -- "${text}" "${file}" || fail "${file#"${ROOT_DIR}/"} must contain: ${text}"
}

assert_no_legacy_claims() {
  local file
  for file in "$@"; do
    if grep -Eiq 'Claude|opencli|Browser Bridge|cross-project-adapter-migration' "${file}"; then
      fail "legacy runtime claim remains in ${file#"${ROOT_DIR}/"}"
    fi
  done
}

assert_exists "${MANIFEST}"

version="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "${MANIFEST}")"
[[ "${version}" == "0.3.0" ]] || fail "expected plugin version 0.3.0, got ${version}"

assert_missing "${ROOT_DIR}/CLAUDE.md"
assert_missing "${ROOT_DIR}/plugins/tweetflow/.claude-plugin"
assert_missing "${ROOT_DIR}/plugins/tweetflow/scripts/tweetflow-opencli"
assert_missing "${ROOT_DIR}/plugins/tweetflow/scripts/tweetflow-setup"
assert_missing "${ROOT_DIR}/plugins/tweetflow/scripts/test-tweetflow-wrappers.sh"
assert_missing "${ROOT_DIR}/plugins/tweetflow/skills/cross-project-adapter-migration"
assert_missing "${ROOT_DIR}/reports/aleabitoreddit-daily.md"

assert_contains "${ROOT_DIR}/README.md" 'codex plugin marketplace add .'
assert_contains "${ROOT_DIR}/README.md" 'codex plugin add tweetflow@tweetflow-local'
assert_contains "${ROOT_DIR}/README.md" 'codex plugin list'
assert_contains "${ROOT_DIR}/README.md" '0.3.0'

assert_no_legacy_claims \
  "${ROOT_DIR}/README.md" \
  "${ROOT_DIR}/AGENTS.md" \
  "${MANIFEST}"

bash -n "${BASH_SOURCE[0]}"
printf 'surface ok\n'
