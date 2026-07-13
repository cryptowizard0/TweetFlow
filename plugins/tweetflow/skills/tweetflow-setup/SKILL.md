---
name: tweetflow-setup
description: Prepare TweetFlow for Codex by checking that the in-app browser can open X/Twitter and has an authenticated x.com session. Legacy opencli setup scripts remain available for older workflows.
---

# TweetFlow Setup

Use this skill before the first TweetFlow run on a new machine, or whenever browser automation starts failing unexpectedly.

## Codex Primary Setup

Codex TweetFlow workflows use the Codex in-app browser as the primary runtime.

Check readiness by opening:

```text
https://x.com/home
```

TweetFlow is ready when:

- the page opens in the Codex in-app browser
- the URL remains on `x.com` instead of a login or error page
- the title or visible page state indicates the signed-in home timeline
- at least one `article[data-testid="tweet"]` can be read from the timeline

If the browser is not signed in, ask the user to sign in to `x.com` in the in-app browser and rerun the check.

## Legacy OpenCLI Compatibility

The repository still includes:

```bash
../../scripts/tweetflow-setup
../../scripts/tweetflow-opencli
```

These scripts are retained for older workflows, Claude compatibility, and manual fallback. They are no longer the primary Codex runtime for TweetFlow read/write actions.

The legacy setup script may report:

- `STATUS: ready`
  Legacy opencli browser-backed workflows can run on this machine.

- `STATUS: needs browser bridge`
  Install or reconnect the opencli Browser Bridge extension in Chrome, keep Chrome running, then rerun setup.

- `STATUS: needs local access`
  The current run is sandboxed and cannot start the local opencli daemon on `127.0.0.1:19825`. Rerun from a normal local shell or an unsandboxed agent session.

- `STATUS: needs login`
  Open `x.com` in Chrome, sign in with the target account, then rerun setup.

## Notes

- For Codex workflows, prefer fixing the in-app browser login state before using legacy opencli fallback.
- The legacy setup flow installs `@jackwener/opencli` into `~/.tweetflow/vendor/opencli` by default.
- Override the legacy runtime path with `TWEETFLOW_OPENCLI_BIN`.
- Override the legacy private install directory with `TWEETFLOW_OPENCLI_HOME`.
