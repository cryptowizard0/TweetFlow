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
