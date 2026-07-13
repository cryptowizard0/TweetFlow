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
