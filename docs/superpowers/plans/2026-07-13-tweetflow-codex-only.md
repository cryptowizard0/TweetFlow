# TweetFlow Codex-Only Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship TweetFlow 0.3.0 as a reproducible Codex-only plugin with safe browser writes, no legacy runtime surface, and dependency-free repository validation.

**Architecture:** Keep one Codex manifest, one local marketplace, and four browser-backed skills. Make `tweet-reply-top3` the canonical engagement workflow and reduce the English-only skill to a policy wrapper. A Bash validation entrypoint enforces the package contract locally and in GitHub Actions.

**Tech Stack:** Markdown skills and documentation, JSON manifests, Bash 3.2-compatible validation, Python 3 JSON parsing, GitHub Actions.

## Global Constraints

- Product runtime is Codex plus the Codex in-app browser only.
- Plugin version is exactly `0.3.0` in `plugins/tweetflow/.codex-plugin/plugin.json`.
- Do not retain supported-product claims for Claude, opencli, Browser Bridge, local daemon, or the adapter migration workflow.
- Do not add package-manager dependencies.
- Preserve the user-owned home-composer and duplicate-post protections currently present in the three modified social skill files.
- Confirm the complete like/reply/post action plan before any write unless the user explicitly requested fully automatic execution.
- English commentary guidance is 80-180 characters by default and at most 220 before the URL.
- CJK-heavy commentary guidance is 40-90 characters by default and at most 110 before the URL.
- The filled X composer, its over-limit state, and the enabled Post button are the final length authority.
- Stage named files only; never use `git add -A`.

---

### Task 1: Enforce the Codex-Only Repository Surface

**Files:**
- Create: `tests/validate-plugin.sh`
- Modify: `README.md`
- Modify: `AGENTS.md`
- Modify: `plugins/tweetflow/.codex-plugin/plugin.json`
- Delete: `CLAUDE.md`
- Delete: `plugins/tweetflow/.claude-plugin/plugin.json`
- Delete: `plugins/tweetflow/scripts/test-tweetflow-wrappers.sh`
- Delete: `plugins/tweetflow/scripts/tweetflow-opencli`
- Delete: `plugins/tweetflow/scripts/tweetflow-setup`
- Delete: `plugins/tweetflow/skills/cross-project-adapter-migration/SKILL.md`
- Delete: `reports/aleabitoreddit-daily.md`
- Test: `tests/validate-plugin.sh`

**Interfaces:**
- Consumes: the approved design at `docs/superpowers/specs/2026-07-13-tweetflow-codex-only-design.md`.
- Produces: executable `tests/validate-plugin.sh`, version `0.3.0`, and a repository with no supported legacy runtime surface.

- [ ] **Step 1: Write the failing repository-contract checks**

Create `tests/validate-plugin.sh` with this initial content:

```bash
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
```

Run:

```bash
chmod +x tests/validate-plugin.sh
tests/validate-plugin.sh
```

Expected: FAIL first with `expected plugin version 0.3.0, got 0.2.0`. Do not proceed unless the new validator catches the old repository state.

- [ ] **Step 2: Remove the unsupported runtime surface**

Run these exact removals:

```bash
git rm CLAUDE.md
git rm -r plugins/tweetflow/.claude-plugin
git rm -r plugins/tweetflow/scripts
git rm -r plugins/tweetflow/skills/cross-project-adapter-migration
git rm reports/aleabitoreddit-daily.md
```

Expected: only the named tracked legacy files are staged for deletion. The four browser-backed skill directories and assets remain.

- [ ] **Step 3: Replace README with the Codex-only user contract**

Replace `README.md` with content that contains these exact sections and commands:

```markdown
# TweetFlow

TweetFlow is a Codex plugin for reading and engaging with Twitter/X through the Codex in-app browser. It scans a signed-in timeline, drafts concise replies, and creates quote-style commentary while keeping every external write explicit and verifiable.

## Requirements

- Codex with the in-app browser available
- An authenticated `x.com` session in that browser
- The repository available locally when installing from the bundled marketplace

TweetFlow does not request or store X credentials. Sign in directly on `x.com` in the in-app browser.

## Install From This Repository

From the repository root, register its local marketplace:

```bash
codex plugin marketplace add .
```

Install TweetFlow:

```bash
codex plugin add tweetflow@tweetflow-local
```

Verify discovery:

```bash
codex plugin list
```

Start a new Codex task after installation so newly installed skills are loaded.

## Skills

| Skill | Purpose |
| --- | --- |
| `tweetflow-setup` | Verify that the in-app browser can read a signed-in X home timeline. |
| `tweet-reply-top3` | Review up to 50 timeline tweets, draft the top three replies, and prepare one quote-style post. |
| `tweet-reply-top3-english-only` | Apply the top-three workflow to English-language candidates only. |
| `tweet-quote-commentary` | Read one tweet URL and prepare a concise quote-style post. |

## First Run

Open `https://x.com/home` in the Codex in-app browser. TweetFlow is ready when the signed-in home timeline is visible and at least one tweet article can be read.

If X shows a login or error page, sign in or resolve the browser session before running a TweetFlow write workflow.

## Write Safety

Likes, replies, and posts are external side effects. Unless fully automatic execution was explicitly requested, TweetFlow presents the complete action plan and waits for confirmation before the first write.

Writes run sequentially. TweetFlow verifies the target before each click, skips known prior interactions, and does not retry an ambiguous write until the target tweet or profile has been checked for a partial or duplicate result.

## Local Development

Run the repository validator:

```bash
tests/validate-plugin.sh
```

Local plugin installations use a versioned cache. After changing published plugin content:

1. Bump `plugins/tweetflow/.codex-plugin/plugin.json`.
2. Remove the installed cache with `codex plugin remove tweetflow@tweetflow-local`.
3. Install it again with `codex plugin add tweetflow@tweetflow-local`.
4. Start a new task and verify the updated skill text.

Current plugin version: `0.3.0`.
```

- [ ] **Step 4: Replace AGENTS.md with Codex-only repository guidance**

Replace `AGENTS.md` with:

```markdown
# TweetFlow Agent Guide

## Product Contract

TweetFlow is a Codex-only plugin. Twitter/X reads and writes use the Codex in-app browser.

## Source Of Truth

- `.agents/plugins/marketplace.json` registers the local Codex plugin.
- `plugins/tweetflow/.codex-plugin/plugin.json` is the Codex manifest.
- `plugins/tweetflow/skills/` contains the browser workflows.
- `plugins/tweetflow/assets/` contains manifest icons.
- `tests/validate-plugin.sh` is the local validation entrypoint.

## Editing Rules

1. Keep the plugin root at `plugins/tweetflow`.
2. Do not add an alternate Twitter/X runtime or local credential handling.
3. Treat every like, reply, and post as an external side effect.
4. Preserve confirmation before writes unless the user explicitly requests automatic execution.
5. Verify the visible tweet URL and author immediately before each write.
6. Do not automatically retry ambiguous writes.
7. Keep `tweet-reply-top3` canonical; language-specific skills should be thin policy wrappers.
8. Bump the manifest version whenever published plugin content changes.

## Verification

Run:

```bash
tests/validate-plugin.sh
```

Also run `git diff --check` before reporting completion.
```

- [ ] **Step 5: Update the Codex manifest to 0.3.0**

Replace `plugins/tweetflow/.codex-plugin/plugin.json` with this complete manifest:

```json
{
  "name": "tweetflow",
  "version": "0.3.0",
  "description": "Codex browser workflows for reading Twitter/X, drafting engagement, and safely publishing approved replies and quote-style posts.",
  "author": {
    "name": "Webber Gao",
    "url": "https://github.com/cryptowizard0"
  },
  "homepage": "https://github.com/cryptowizard0/TweetFlow",
  "repository": "https://github.com/cryptowizard0/TweetFlow",
  "license": "MIT",
  "keywords": ["tweetflow", "twitter", "x", "automation", "browser"],
  "skills": "./skills/",
  "interface": {
    "displayName": "TweetFlow",
    "shortDescription": "Twitter/X workflows for the Codex in-app browser.",
    "longDescription": "TweetFlow uses the Codex in-app browser to read a signed-in X timeline or tweet URL, draft concise engagement, and perform approved likes, replies, and quote-style posts with target and duplicate checks.",
    "developerName": "Webber Gao",
    "category": "Developer Tools",
    "capabilities": ["Interactive", "Write"],
    "websiteURL": "https://github.com/cryptowizard0/TweetFlow",
    "composerIcon": "./assets/icon.svg",
    "logo": "./assets/logo.svg",
    "defaultPrompt": [
      "Check whether the in-app browser is signed in to X.",
      "Review 50 timeline tweets and draft the top 3 replies.",
      "Read a tweet URL, write a short judgment, and post it through the in-app browser."
    ],
    "brandColor": "#0F766E"
  }
}
```

The file must parse with `python3 -m json.tool`.

- [ ] **Step 6: Verify the repository contract is green**

Run:

```bash
tests/validate-plugin.sh
python3 -m json.tool plugins/tweetflow/.codex-plugin/plugin.json >/dev/null
git diff --check
```

Expected:

```text
surface ok
```

All commands exit 0. If the validator reports active skill references at this stage, do not add those checks until Task 2 as specified.

- [ ] **Step 7: Commit the surface cleanup**

Run:

```bash
git add README.md AGENTS.md plugins/tweetflow/.codex-plugin/plugin.json tests/validate-plugin.sh
git commit -m "feat: make TweetFlow Codex-only"
```

The staged deletions from Step 2 are included automatically because `git rm` staged those exact tracked paths. Verify with `git show --stat --oneline HEAD` that no social skill file was included in this commit.

---

### Task 2: Canonicalize And Harden Browser Skills

**Files:**
- Modify: `tests/validate-plugin.sh`
- Modify: `plugins/tweetflow/skills/tweetflow-setup/SKILL.md`
- Modify: `plugins/tweetflow/skills/tweet-quote-commentary/SKILL.md`
- Modify: `plugins/tweetflow/skills/tweet-reply-top3/SKILL.md`
- Modify: `plugins/tweetflow/skills/tweet-reply-top3-english-only/SKILL.md`
- Test: `tests/validate-plugin.sh`

**Interfaces:**
- Consumes: the Codex-only surface and validation helpers from Task 1.
- Produces: one canonical engagement workflow, one English-only policy wrapper, browser-only setup/quote skills, and explicit safety/length contracts.

- [ ] **Step 1: Extend validation with failing skill-contract checks**

Insert the following before `bash -n "${BASH_SOURCE[0]}"` in `tests/validate-plugin.sh`:

```bash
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
```

Run:

```bash
tests/validate-plugin.sh
```

Expected: FAIL because the English-only skill is still a full duplicate and the active skills still contain removed runtime references.

- [ ] **Step 2: Reduce tweetflow-setup to the browser readiness contract**

Replace `plugins/tweetflow/skills/tweetflow-setup/SKILL.md` with:

```markdown
---
name: tweetflow-setup
description: Prepare TweetFlow for Codex by checking that the in-app browser can open Twitter/X and read an authenticated home timeline.
---

# TweetFlow Setup

Use this skill before the first TweetFlow run on a new machine, or when browser automation starts failing.

## Readiness Check

1. Open `https://x.com/home` in the Codex in-app browser.
2. Verify that the URL remains on `x.com` rather than a login or error page.
3. Verify that the visible page is the signed-in home timeline.
4. Verify that at least one `article[data-testid="tweet"]` can be read.

TweetFlow is ready only when all four checks pass.

If X requires authentication, ask the user to sign in directly in the in-app browser, then rerun the readiness check. Do not request credentials in chat.

If the page is signed in but tweet articles cannot be read, stop and report the visible browser state. Do not proceed to a write workflow until the timeline is readable.
```

- [ ] **Step 3: Harden the canonical reply workflow**

Apply these exact behavioral changes to `plugins/tweetflow/skills/tweet-reply-top3/SKILL.md` while preserving its existing selection and writing-quality guidance:

1. Remove both legacy-runtime bullets from `## Runtime`.
2. In candidate exclusion, add:

```markdown
- tweets that visibly show an existing reply from the user
- tweets already handled earlier in the same run
```

3. Replace the commentary length bullets with:

```markdown
- for English commentary, use 80-180 characters by default and stay at or below 220 characters before the source URL
- for Chinese or CJK-heavy commentary, use 40-90 characters by default and stay at or below 110 characters before the source URL
- for mixed-language commentary, use the more conservative CJK-heavy guidance
- treat these raw counts as drafting guidance; the filled X composer is the final length authority
```

4. Replace the confirmation step with this exact contract:

```markdown
10. Unless the user explicitly asked for fully automatic execution, present one complete action plan containing:

- the 3 selected tweet URLs
- every like to send
- each reply text paired with its target URL
- the selected quote target
- the complete quote-style commentary text and source URL

Get confirmation for that complete plan before any like, reply, or post. Approval of draft wording alone is not approval to perform writes.
```

5. Immediately before the like step add:

```markdown
Before each write, reopen or inspect the target and verify that the visible tweet URL and author match the approved action. If either identity check fails, stop without clicking.
```

6. In the reply step add:

```markdown
Immediately before replying, check again for an existing reply from the user. If one is visible, skip the new reply and report it. If the existing-reply state cannot be established confidently, stop before replying and report the uncertainty.
```

7. Before the final Post click add:

```markdown
After filling the complete commentary, blank line, and source URL, verify that X shows no over-limit state and that the intended Post button is enabled. If the composer is over limit, shorten the commentary and re-check without removing or altering the source URL.
```

- [ ] **Step 4: Harden the single-tweet quote workflow**

Apply these exact changes to `plugins/tweetflow/skills/tweet-quote-commentary/SKILL.md` while preserving the current home-composer-first and duplicate-post inspection behavior:

1. Remove both legacy-runtime bullets from `## Runtime`.
2. Replace the raw length requirements with the same four English/CJK/mixed/composer bullets from Task 2 Step 3.
3. Replace the confirmation sentence with:

```markdown
3. Unless the user explicitly asked for fully automatic execution, present the source tweet URL, source summary, complete commentary text, and planned Post action. Get confirmation before clicking Post.
```

4. Immediately before filling the composer add:

```markdown
Reopen or inspect the source tweet immediately before posting. Verify that its visible URL and author match the approved source. If either check fails, stop without writing.
```

5. Immediately before the Post click add the exact over-limit validation paragraph from Task 2 Step 3.

- [ ] **Step 5: Replace the English-only duplicate with a thin policy skill**

Replace `plugins/tweetflow/skills/tweet-reply-top3-english-only/SKILL.md` with:

```markdown
---
name: tweet-reply-top3-english-only
description: Apply TweetFlow's canonical top-three timeline engagement workflow to English-language candidates and English output only.
---

# Tweet Reply Top 3 English Only

Before acting, read [the canonical reply workflow](../tweet-reply-top3/SKILL.md) completely and follow it as the source of truth for browser reads, ranking, confirmation, likes, replies, quote-style posting, verification, and failure handling.

Apply these overrides:

- Only consider tweets whose main body is primarily English.
- Exclude Chinese and other non-English candidates even if their engagement value is otherwise high.
- Draft all replies in English.
- Draft the quote-style commentary in English.
- Prefer candidates that support a natural, specific English reply.
- If fewer than 3 English tweets are good candidates, stop with the strongest available candidates rather than lowering the quality bar.

Do not relax or duplicate the canonical workflow's write confirmation, target verification, prior-interaction checks, length checks, sequential execution, or no-automatic-retry rules.
```

- [ ] **Step 6: Verify the skill contract is green**

Run:

```bash
tests/validate-plugin.sh
git diff --check
```

Expected:

```text
surface ok
```

Both commands exit 0. Inspect `git diff -- plugins/tweetflow/skills` and confirm the home-composer-first changes remain in the canonical and quote skills.

- [ ] **Step 7: Commit the browser workflow changes**

Run:

```bash
git add tests/validate-plugin.sh \
  plugins/tweetflow/skills/tweetflow-setup/SKILL.md \
  plugins/tweetflow/skills/tweet-quote-commentary/SKILL.md \
  plugins/tweetflow/skills/tweet-reply-top3/SKILL.md \
  plugins/tweetflow/skills/tweet-reply-top3-english-only/SKILL.md
git commit -m "feat: harden TweetFlow browser workflows"
```

Expected: the commit includes the three pre-existing user edits as incorporated behavior, not as reverted content.

---

### Task 3: Validate The Package In CI

**Files:**
- Modify: `tests/validate-plugin.sh`
- Create: `.github/workflows/ci.yml`
- Test: `tests/validate-plugin.sh`

**Interfaces:**
- Consumes: versioned Codex-only repository and hardened skills from Tasks 1-2.
- Produces: final dependency-free package validation running locally and on pushes/pull requests.

- [ ] **Step 1: Add failing manifest-path and CI checks**

Insert the following before `bash -n "${BASH_SOURCE[0]}"` in `tests/validate-plugin.sh`:

```bash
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
```

Replace the final output line with:

```bash
printf 'plugin validation ok\n'
```

Run:

```bash
tests/validate-plugin.sh
```

Expected: FAIL with `expected path to exist: .github/workflows/ci.yml`.

- [ ] **Step 2: Add the minimal GitHub Actions workflow**

Create `.github/workflows/ci.yml` with:

```yaml
name: CI

on:
  push:
  pull_request:

permissions:
  contents: read

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - name: Check out repository
        uses: actions/checkout@v4
      - name: Validate plugin package
        run: tests/validate-plugin.sh
```

- [ ] **Step 3: Run the complete verification suite**

Run:

```bash
tests/validate-plugin.sh
bash -n tests/validate-plugin.sh
python3 -m json.tool plugins/tweetflow/.codex-plugin/plugin.json >/dev/null
python3 -m json.tool .agents/plugins/marketplace.json >/dev/null
git diff --check
git status --short
```

Expected validator output:

```text
plugin validation ok
```

All validation commands exit 0. `git status --short` shows only the plan document plus Task 3 files if the plan has not yet been committed.

- [ ] **Step 4: Review the final package diff**

Run:

```bash
git diff --stat ea071fc..HEAD
git diff -- .github/workflows/ci.yml tests/validate-plugin.sh
find plugins/tweetflow/skills -name SKILL.md -type f | sort
```

Expected skill list contains exactly:

```text
plugins/tweetflow/skills/tweet-quote-commentary/SKILL.md
plugins/tweetflow/skills/tweet-reply-top3-english-only/SKILL.md
plugins/tweetflow/skills/tweet-reply-top3/SKILL.md
plugins/tweetflow/skills/tweetflow-setup/SKILL.md
```

- [ ] **Step 5: Commit CI and the implementation plan**

Run:

```bash
git add .github/workflows/ci.yml \
  tests/validate-plugin.sh \
  docs/superpowers/plans/2026-07-13-tweetflow-codex-only.md
git commit -m "ci: validate TweetFlow plugin package"
```

- [ ] **Step 6: Perform final post-commit verification**

Run:

```bash
tests/validate-plugin.sh
git diff --check HEAD^ HEAD
git status --short --branch
```

Expected:

- validator prints `plugin validation ok`;
- `git diff --check HEAD^ HEAD` exits 0;
- the working tree has no uncommitted files from this implementation;
- the branch may remain ahead of `origin/main`, but no push is performed unless the user separately requests it.
