#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
OPENCLI_WRAPPER="${ROOT_DIR}/plugins/tweetflow/scripts/tweetflow-opencli"
SETUP_SCRIPT="${ROOT_DIR}/plugins/tweetflow/scripts/tweetflow-setup"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

assert_line_equals() {
  local haystack="$1"
  local needle="$2"
  if ! printf '%s\n' "${haystack}" | grep -Fxq "${needle}"; then
    fail "expected output to contain exact line: ${needle}"
  fi
}

assert_contains() {
  local haystack="$1"
  local needle="$2"
  if ! printf '%s\n' "${haystack}" | grep -Fq "${needle}"; then
    fail "expected output to contain: ${needle}"
  fi
}

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

cat >"${tmpdir}/fake-opencli-bin" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
printf 'spawn=%s\n' "${OPENCLI_DAEMON_SPAWN_TIMEOUT:-}"
printf 'status=%s\n' "${OPENCLI_DAEMON_STATUS_TIMEOUT:-}"
printf 'connect=%s\n' "${OPENCLI_BROWSER_CONNECT_TIMEOUT:-}"
printf 'command=%s\n' "${OPENCLI_BROWSER_COMMAND_TIMEOUT:-}"
EOF
chmod +x "${tmpdir}/fake-opencli-bin"

env_output="$(
  OPENCLI_DAEMON_SPAWN_TIMEOUT=15000 \
  OPENCLI_DAEMON_STATUS_TIMEOUT=5000 \
  OPENCLI_BROWSER_CONNECT_TIMEOUT=15 \
  OPENCLI_BROWSER_COMMAND_TIMEOUT=45 \
  TWEETFLOW_OPENCLI_BIN="${tmpdir}/fake-opencli-bin" \
    "${OPENCLI_WRAPPER}"
)"

assert_line_equals "${env_output}" 'spawn=15000'
assert_line_equals "${env_output}" 'status=5000'
assert_line_equals "${env_output}" 'connect=15'
assert_line_equals "${env_output}" 'command=45'

cat >"${tmpdir}/fake-opencli-preflight-fail" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "${1:-}" == "daemon" && "${2:-}" == "status" ]]; then
  exit 1
fi
printf 'unexpected command reached: %s\n' "$*"
EOF
chmod +x "${tmpdir}/fake-opencli-preflight-fail"

set +e
preflight_output="$(
  CODEX_SANDBOX=seatbelt \
  TWEETFLOW_OPENCLI_BIN="${tmpdir}/fake-opencli-preflight-fail" \
    "${OPENCLI_WRAPPER}" twitter tweets aleabitoreddit --limit 1 -f json 2>&1
)"
preflight_status=$?
set -e

if [[ "${preflight_status}" -ne 69 ]]; then
  printf '%s\n' "${preflight_output}" >&2
  fail "expected tweetflow-opencli to exit 69 on sandbox preflight failure, got ${preflight_status}"
fi

assert_contains "${preflight_output}" 'Browser-backed Twitter commands need the local opencli daemon'
assert_contains "${preflight_output}" "Run 'plugins/tweetflow/scripts/tweetflow-setup' first"

cat >"${tmpdir}/fake-opencli-preflight-pass" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "${1:-}" == "daemon" && "${2:-}" == "status" ]]; then
  printf 'Daemon: running\n'
  exit 0
fi
printf 'passed-through: %s\n' "$*"
EOF
chmod +x "${tmpdir}/fake-opencli-preflight-pass"

preflight_pass_output="$(
  CODEX_SANDBOX=seatbelt \
  TWEETFLOW_OPENCLI_BIN="${tmpdir}/fake-opencli-preflight-pass" \
    "${OPENCLI_WRAPPER}" twitter tweets aleabitoreddit --limit 1 -f json
)"

assert_line_equals "${preflight_pass_output}" 'passed-through: twitter tweets aleabitoreddit --limit 1 -f json'

cat >"${tmpdir}/fake-wrapper" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "${1:-}" == "--tweetflow-which" ]]; then
  printf '/tmp/fake-opencli\n'
  exit 0
fi
if [[ "${1:-}" == "doctor" && "${2:-}" == "--help" ]]; then
  printf 'Usage: opencli doctor [options]\n'
  exit 0
fi
if [[ "${1:-}" == "doctor" ]]; then
  sleep 2
  exit 0
fi
printf 'unexpected args: %s\n' "$*" >&2
exit 99
EOF
chmod +x "${tmpdir}/fake-wrapper"

set +e
setup_output="$(
  TWEETFLOW_OPENCLI_WRAPPER="${tmpdir}/fake-wrapper" \
  TWEETFLOW_SETUP_DOCTOR_TIMEOUT=1 \
    "${SETUP_SCRIPT}" 2>&1
)"
setup_status=$?
set -e

if [[ "${setup_status}" -ne 2 ]]; then
  printf '%s\n' "${setup_output}" >&2
  fail "expected tweetflow-setup to exit 2 on doctor timeout, got ${setup_status}"
fi

assert_line_equals "${setup_output}" 'STATUS: needs browser bridge'
assert_line_equals "${setup_output}" 'opencli doctor timed out after 1s.'

cat >"${tmpdir}/fake-wrapper-sandbox" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "${1:-}" == "--tweetflow-which" ]]; then
  printf '/tmp/fake-opencli\n'
  exit 0
fi
if [[ "${1:-}" == "doctor" && "${2:-}" == "--help" ]]; then
  printf 'Usage: opencli doctor [options]\n'
  exit 0
fi
if [[ "${1:-}" == "doctor" ]]; then
  cat <<'OUT'
opencli v1.8.0 doctor (node v23.5.0)

[MISSING] Daemon: not running
[MISSING] Extension: not connected
[FAIL] Connectivity: failed (Failed to start opencli daemon)
OUT
  exit 0
fi
printf 'unexpected args: %s\n' "$*" >&2
exit 99
EOF
chmod +x "${tmpdir}/fake-wrapper-sandbox"

set +e
setup_output="$(
  CODEX_SANDBOX=seatbelt \
  TWEETFLOW_OPENCLI_WRAPPER="${tmpdir}/fake-wrapper-sandbox" \
    "${SETUP_SCRIPT}" 2>&1
)"
setup_status=$?
set -e

if [[ "${setup_status}" -ne 4 ]]; then
  printf '%s\n' "${setup_output}" >&2
  fail "expected tweetflow-setup to exit 4 on sandbox daemon bind failure, got ${setup_status}"
fi

assert_line_equals "${setup_output}" 'STATUS: needs local access'
assert_line_equals "${setup_output}" 'TweetFlow detected a sandboxed run that cannot start the local opencli daemon.'

printf 'ok\n'
