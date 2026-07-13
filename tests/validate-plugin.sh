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

SKILLS_DIR="${ROOT_DIR}/plugins/tweetflow/skills"
CANONICAL_REPLY="${SKILLS_DIR}/tweet-reply-top3/SKILL.md"
ENGLISH_REPLY="${SKILLS_DIR}/tweet-reply-top3-english-only/SKILL.md"
QUOTE_SKILL="${SKILLS_DIR}/tweet-quote-commentary/SKILL.md"

while IFS= read -r skill; do
  [[ "$(sed -n '1p' "${skill}")" == "---" ]] || fail "missing opening frontmatter: ${skill#"${ROOT_DIR}/"}"
  awk 'NR == 1 { next } /^---$/ { exit } /^name: / { found = 1 } END { exit found ? 0 : 1 }' "${skill}" \
    || fail "missing frontmatter name: ${skill#"${ROOT_DIR}/"}"
  awk 'NR == 1 { next } /^---$/ { exit } /^description: / { found = 1 } END { exit found ? 0 : 1 }' "${skill}" \
    || fail "missing frontmatter description: ${skill#"${ROOT_DIR}/"}"
  if grep -Eiq 'Claude|opencli|Browser Bridge|cross-project-adapter-migration' "${skill}"; then
    fail "legacy runtime claim remains in ${skill#"${ROOT_DIR}/"}"
  fi
done < <(find "${SKILLS_DIR}" -name SKILL.md -type f | sort)

assert_contains "${ENGLISH_REPLY}" '../tweet-reply-top3/SKILL.md'
english_lines="$(wc -l < "${ENGLISH_REPLY}" | tr -d ' ')"
[[ "${english_lines}" -lt 60 ]] || fail "English-only skill must be a thin wrapper, got ${english_lines} lines"
if grep -Fq 'article[data-testid="tweet"]' "${ENGLISH_REPLY}"; then
  fail "English-only skill duplicates the canonical browser workflow"
fi

assert_contains "${CANONICAL_REPLY}" 'before any like, reply, or post'
assert_contains "${CANONICAL_REPLY}" 'existing reply from the user'
assert_contains "${CANONICAL_REPLY}" '40-90 characters'
assert_contains "${CANONICAL_REPLY}" '110 characters'
assert_contains "${CANONICAL_REPLY}" 'over-limit state'

assert_contains "${QUOTE_SKILL}" 'before clicking Post'
assert_contains "${QUOTE_SKILL}" '40-90 characters'
assert_contains "${QUOTE_SKILL}" '110 characters'
assert_contains "${QUOTE_SKILL}" 'over-limit state'

MARKETPLACE="${ROOT_DIR}/.agents/plugins/marketplace.json"
PLUGIN_ROOT="${ROOT_DIR}/plugins/tweetflow"
CI_WORKFLOW="${ROOT_DIR}/.github/workflows/ci.yml"

python3 -m json.tool "${MANIFEST}" >/dev/null
python3 -m json.tool "${MARKETPLACE}" >/dev/null

python3 - "${MANIFEST}" "${MARKETPLACE}" <<'PY'
import json
import sys

manifest = json.load(open(sys.argv[1], encoding="utf-8"))
marketplace = json.load(open(sys.argv[2], encoding="utf-8"))

assert manifest["name"] == "tweetflow"
assert manifest["version"] == "0.3.0"
assert manifest["skills"] == "./skills/"
assert manifest["interface"]["composerIcon"] == "./assets/icon.svg"
assert manifest["interface"]["logo"] == "./assets/logo.svg"

assert marketplace["name"] == "tweetflow-local"
assert len(marketplace["plugins"]) == 1
assert marketplace["plugins"][0]["name"] == "tweetflow"
assert marketplace["plugins"][0]["source"] == {
    "source": "local",
    "path": "./plugins/tweetflow",
}
PY

assert_exists "${PLUGIN_ROOT}/skills"
assert_exists "${PLUGIN_ROOT}/assets/icon.svg"
assert_exists "${PLUGIN_ROOT}/assets/logo.svg"
assert_exists "${CI_WORKFLOW}"
assert_contains "${CI_WORKFLOW}" 'tests/validate-plugin.sh'

bash -n "${BASH_SOURCE[0]}"
printf 'plugin validation ok\n'
