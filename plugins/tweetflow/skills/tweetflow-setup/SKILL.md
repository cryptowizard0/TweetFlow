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
