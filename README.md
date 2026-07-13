# TweetFlow

TweetFlow is a plugin repository for Codex and Claude Code that helps automate Twitter/X workflows. It turns repetitive tasks such as checking runtime health, scanning the timeline, selecting engagement targets, drafting replies, and posting quote-style commentary into reusable skills.

Codex workflows use the Codex in-app browser as the primary runtime for reading, liking, replying, and posting on X/Twitter. The repository still keeps `opencli` wrapper scripts for older workflows, Claude compatibility, and manual fallback.

## Project Overview

TweetFlow is designed to make automated Twitter/X management more practical across a few common tasks:

- Automatically check whether the Codex in-app browser is signed in to X
- Read the timeline and identify better tweets to engage with
- Draft replies that feel specific and human rather than templated
- Turn a single tweet into a short quote-style post with a clear point of view
- Reuse the same plugin and skills in both Codex and Claude Code

The main implementation lives under `plugins/tweetflow/`:

- `scripts/` contains legacy `tweetflow-setup` and `tweetflow-opencli` wrapper scripts
- `skills/` contains the reusable Twitter/X workflow skills
- `.codex-plugin/` and `.claude-plugin/` provide the plugin entrypoints for the two runtimes

Repository-specific runtime split:

- `.agents/plugins/marketplace.json` is the Codex marketplace entry for this repo
- `plugins/tweetflow` is the Claude plugin root
- `plugins/tweetflow/skills/` and `plugins/tweetflow/scripts/` are shared by both runtimes

Important note:

- `.agents/plugins/marketplace.json` is for Codex only
- Claude should load the plugin directory directly with `--plugin-dir`

## Core Skills

The main TweetFlow skills are:

| Skill | What it does | Best used for |
| --- | --- | --- |
| `tweetflow-setup` | Checks that the Codex in-app browser can open `x.com/home` with a signed-in timeline | First-time setup on a new machine, or when browser automation starts failing |
| `tweet-reply-top3` | Reads the latest 50 timeline tweets in the in-app browser, picks the best 3 engagement opportunities, drafts replies, likes/replies, and selects 1 tweet for quote-style commentary | Maintaining account activity and improving engagement efficiency |
| `tweet-reply-top3-english-only` | Same workflow as `tweet-reply-top3`, but restricted to English-language engagement | English-only account workflows |
| `tweet-quote-commentary` | Reads a specific tweet URL in the in-app browser, extracts the source idea, drafts a short quote-style commentary, and posts it with the source URL | Reacting to a single tweet with a concise, opinionated take |
| `cross-project-adapter-migration` | Imports commands from an external CLI project into OpenCLI adapters | Adapter migration work across projects |

## First Run in Codex

Open the Codex in-app browser and visit:

```text
https://x.com/home
```

TweetFlow is ready when the in-app browser shows the signed-in home timeline and timeline tweet articles are readable. If X shows a login page, sign in inside the in-app browser first.

## Legacy OpenCLI Scripts

The repository still includes legacy opencli scripts:

```bash
./plugins/tweetflow/scripts/tweetflow-setup
./plugins/tweetflow/scripts/tweetflow-opencli
```

These scripts are retained for older workflows, Claude compatibility, and manual fallback. They may auto-install `opencli`, check the Browser Bridge, and report statuses such as `ready`, `needs browser bridge`, `needs local access`, or `needs login`.

If `tweetflow-setup` reports `needs local access`, the current agent run is sandboxed and cannot bind the local `opencli` daemon port on `127.0.0.1:19825`. Rerun from a normal local shell or an unsandboxed agent session before attempting legacy opencli workflows.

## Use in Codex

Codex uses the bundled marketplace file at `.agents/plugins/marketplace.json`.

Then enable the plugin in `~/.codex/config.toml`:

```toml
[plugins."tweetflow@tweetflow-local"]
enabled = true
```

Where:

- the plugin name comes from `plugins/tweetflow/.codex-plugin/plugin.json` as `tweetflow`
- the marketplace name comes from `.agents/plugins/marketplace.json` as `tweetflow-local`

Once enabled, you can ask Codex to run TweetFlow workflows directly, for example:

- `Check whether the in-app browser is signed in to X.`
- `Review 50 timeline tweets and draft the top 3 replies.`
- `Read a tweet URL, write a short judgment, and post it through the in-app browser.`

## Use in Claude Code

Claude Code should load the plugin directory, not the repository root:

```bash
claude --plugin-dir ./plugins/tweetflow
```

You can also load it with an absolute path:

```bash
claude --plugin-dir /Users/webbergao/work/src/TweetFlow/plugins/tweetflow
```

After loading, TweetFlow skills are available through the `tweetflow` namespace:

- `/tweetflow:tweetflow-setup`
- `/tweetflow:tweet-quote-commentary`
- `/tweetflow:tweet-reply-top3`
- `/tweetflow:tweet-reply-top3-english-only`
- `/tweetflow:cross-project-adapter-migration`

Codex and Claude Code share the same `plugins/tweetflow/skills/` and `plugins/tweetflow/scripts/`, but the current primary workflow is Codex-first because it depends on the Codex in-app browser. Claude users can still use the retained legacy opencli scripts where that runtime is available.

## Workflow Summary

A typical TweetFlow run looks like this:

1. Confirm the Codex in-app browser can open `https://x.com/home` as a signed-in X session.
2. Choose a skill based on the task.
3. Let the skill read the timeline or target tweet and extract context.
4. Draft replies or quote-style commentary that are short, specific, and opinionated.
5. Publish replies, likes, or quote-style posts through the in-app browser once the content is ready.

## Runtime Notes

- Codex primary runtime: Codex in-app browser
- Legacy opencli private install directory: `~/.tweetflow/vendor/opencli`
- Use `TWEETFLOW_OPENCLI_BIN` to point legacy scripts to an existing `opencli` binary
- Use `TWEETFLOW_OPENCLI_HOME` to change the legacy private install directory
