# TweetFlow Codex-Only Cleanup Design

## Goal

Convert TweetFlow from an inconsistently dual-runtime plugin into a small, honest Codex-only plugin. Remove the legacy Claude/opencli surface, preserve the current Codex browser workflows, close the identified write-safety and content-length gaps, and make installation and release validation reproducible.

## Product Contract

TweetFlow supports Codex and the Codex in-app browser only.

- Codex discovers the plugin through `.agents/plugins/marketplace.json` and `plugins/tweetflow/.codex-plugin/plugin.json`.
- All Twitter/X reads and writes use the Codex in-app browser.
- TweetFlow does not install or invoke `opencli`, start a local daemon, require a Browser Bridge extension, or claim Claude Code plugin support.
- The repository may still be edited by any development tool, but Claude Code is not a supported TweetFlow runtime.

This is a breaking product change, so the Codex plugin version becomes `0.3.0`.

## Repository Shape

Retain:

- `AGENTS.md`
- `README.md`
- `.agents/plugins/marketplace.json`
- `plugins/tweetflow/.codex-plugin/plugin.json`
- `plugins/tweetflow/assets/`
- `plugins/tweetflow/skills/tweetflow-setup/`
- `plugins/tweetflow/skills/tweet-quote-commentary/`
- `plugins/tweetflow/skills/tweet-reply-top3/`
- `plugins/tweetflow/skills/tweet-reply-top3-english-only/`

Remove:

- `CLAUDE.md`
- `plugins/tweetflow/.claude-plugin/`
- `plugins/tweetflow/scripts/tweetflow-opencli`
- `plugins/tweetflow/scripts/tweetflow-setup`
- `plugins/tweetflow/scripts/test-tweetflow-wrappers.sh`
- `plugins/tweetflow/skills/cross-project-adapter-migration/`
- `reports/aleabitoreddit-daily.md`

Add repository-only validation under `tests/` and a GitHub Actions workflow under `.github/workflows/`. Validation files are not part of the plugin runtime.

## Skill Structure

`tweet-reply-top3` remains the canonical workflow. It owns timeline collection, candidate ranking, drafting, confirmation, browser writes, verification, and final reporting.

`tweet-reply-top3-english-only` becomes a thin policy skill. It instructs the agent to load the canonical workflow and applies only these overrides:

- candidates must be primarily English;
- replies and quote commentary must be English;
- fewer than three valid English candidates is an acceptable outcome.

The thin skill must reference the canonical skill by a relative path resolved from its own directory. It must not duplicate the full browser workflow.

`tweet-quote-commentary` remains a focused single-tweet workflow. `tweetflow-setup` remains a browser sign-in/readiness check.

## Browser Write Safety

Every skill that can write to X must treat like, reply, and post actions as external side effects.

Before the first write, the skill must show one complete action plan containing:

- selected tweet URLs;
- likes to send;
- reply text and target for each reply;
- quote-style post text and source URL.

Unless the user explicitly requested fully automatic execution, the agent must receive confirmation for that complete plan before any like, reply, or post click.

Immediately before each write, the agent must re-check that the visible tweet URL and author match the approved target. Already-liked tweets are not clicked again. Tweets that visibly show an existing reply from the user, or that were already handled earlier in the same run, are excluded from new replies. If existing-reply state cannot be established confidently, the agent must stop before replying and report the uncertainty.

Writes remain sequential. A failed or ambiguous write is never retried automatically. The agent checks the profile or target tweet for a partial or duplicate result before offering a retry.

## Post Length Safety

Raw character count is guidance, not the final validator.

- English commentary defaults to 80-180 characters and should remain at or below 220 characters before the source URL.
- Chinese or CJK-heavy commentary defaults to 40-90 characters and should remain at or below 110 characters before the source URL.
- Mixed-language text uses the more conservative CJK-heavy guidance.

The complete text, blank line, and source URL must be inserted into the X composer before posting. The agent must verify that X shows no over-limit state and that the intended Post button is enabled. The composer state is the final authority. If the post is too long, shorten the commentary and re-check; do not remove or alter the source URL.

## Installation And Upgrade Documentation

README must document a complete Codex flow from the repository root:

1. Register the repository as a local marketplace with `codex plugin marketplace add .`.
2. Install the plugin with `codex plugin add tweetflow@tweetflow-local`.
3. Verify discovery with `codex plugin list`.
4. Restart Codex or start a new task when required for newly installed skill discovery.

README must also explain that local plugin installations are versioned caches. After changing published plugin content, maintainers must bump the manifest version and reinstall or update the plugin before testing the new content.

No documentation or manifest may claim Claude, opencli, daemon, Browser Bridge, or Chrome-extension runtime support.

## Validation And CI

Add `tests/validate-plugin.sh` as the single local validation entrypoint. It must:

- parse the Codex manifest and marketplace JSON;
- assert the plugin version is exactly `0.3.0`;
- verify manifest-referenced skill and asset paths exist;
- verify each `SKILL.md` starts with YAML frontmatter containing a name and description;
- verify the English-only skill references the canonical reply skill and does not contain a copied full workflow;
- reject tracked Claude manifests, legacy opencli scripts, the migration skill, and the runtime report;
- reject supported-product claims containing `Claude`, `opencli`, `Browser Bridge`, or the removed migration skill in README, AGENTS, the Codex manifest, and active skills;
- run `bash -n` on the validation script itself.

Add `.github/workflows/ci.yml` to run `tests/validate-plugin.sh` on pushes and pull requests. The workflow uses only tools available on a standard Ubuntu runner and installs no project dependencies.

## Existing Worktree Changes

The current uncommitted edits in the three social skills improve home-composer selection and duplicate-post checks. They are user-owned work and must not be discarded. The Codex-only cleanup incorporates their behavior into the final canonical workflow and quote skill.

## Acceptance Criteria

The cleanup is complete when:

1. Only the Codex plugin manifest and marketplace remain.
2. No tracked runtime file requires or advertises Claude/opencli.
3. The four Codex skills remain discoverable, with English-only implemented as a thin policy wrapper.
4. Confirmation occurs before any external write unless the user explicitly requested automatic execution.
5. Repeated runs avoid known prior interactions and ambiguous writes stop safely.
6. Full post length is validated in the X composer, with conservative CJK guidance.
7. README contains complete install, verification, and upgrade instructions.
8. Plugin version is `0.3.0`.
9. `tests/validate-plugin.sh` passes locally and in GitHub Actions.
10. The pre-existing worktree changes are preserved rather than reverted.
