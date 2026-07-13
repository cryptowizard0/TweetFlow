---
name: tweet-quote-commentary
description: Use the Codex in-app browser to read a specific Twitter/X post from a tweet URL, extract the original tweet text, draft a short quote-style commentary with a clear judgment, and publish the commentary plus source URL through the X UI.
---

# Tweet Quote Commentary

Turn one tweet URL into a quote-style post in three phases: read the source, write a short take, then publish it.

## Runtime

Codex is the primary runtime for this workflow.

- Use the Codex in-app browser for reading and posting.
- If the in-app browser cannot open X as a signed-in user, stop and ask the user to sign in there.

## Workflow

1. Read the source tweet first.

Open the tweet URL directly in the Codex in-app browser. From the visible tweet article, read at least:

- author
- tweet text
- status URL
- timestamp or visible relative time

If the tweet is a long-form note or article and the visible tweet is truncated, open the visible expansion or article surface before drafting. If the tweet is mainly media with little text, mention that constraint in the commentary rather than pretending there is more substance than there is.

Do not write the quote-style post before reading the source text.

2. Write a short commentary that adds judgment.

Requirements:

- Add analysis, not paraphrase.
- Keep it short enough to leave room for the quoted tweet.
- for English commentary, use 80-180 characters by default and stay at or below 220 characters before the source URL
- for Chinese or CJK-heavy commentary, use 40-90 characters by default and stay at or below 110 characters before the source URL
- for mixed-language commentary, use the more conservative CJK-heavy guidance
- treat these raw counts as drafting guidance; the filled X composer is the final length authority
- Make one clear point.
- Match the source language. If the source tweet is in English, write the commentary in English. If the source tweet is in Chinese, write the commentary in Chinese.
- Use plain ASCII punctuation in the final post text. Prefer straight apostrophes and quotes; avoid smart quotes, em dashes, and other typographic punctuation.
- Avoid hashtags, emojis, and filler unless the user explicitly asks for them.
- Avoid direct insults, engagement bait, and generic praise.
- If you cannot add a non-obvious point, say so instead of forcing a weak quote-style post.

Style constraints:

- Write like a person with a clear take, not like an analyst summarizing a memo.
- Prefer concrete nouns from the source tweet over abstract labels.
- Avoid generic AI-style openers such as "Fascinating framing", "This is a crucial reality check", "Great point", "Well framed", or "Exactly".
- Do not repeatedly use abstract phrases such as "the real shift", "not just X but Y", "deeper constraint", "leverage", "substrate", "runtime", and "workflow" unless those words are directly tied to the source.

Use one of the patterns in [references/templates.md](references/templates.md) only when it helps. Compress or rewrite the pattern to fit the source; do not keep placeholder labels.

3. Unless the user explicitly asked for fully automatic execution, present the source tweet URL, source summary, complete commentary text, and planned Post action. Get confirmation before clicking Post.

4. Post the commentary as a normal X post plus the source URL.

Reopen or inspect the source tweet immediately before posting. Verify that its visible URL and author match the approved source. If either check fails, stop without writing.

Use the home timeline composer by default:

1. Open `https://x.com/home`.
2. Fill the visible main composer.
3. Verify exactly one composer contains the full commentary and URL.

Fill exactly:

```text
<your-commentary>

<tweet-url>
```

Use `https://x.com/compose/post` only as a fallback if the home composer is unavailable. If the compose page shows multiple composers, a disabled `tweetButton`, or stale text after clicking Post, stop and inspect the profile timeline before any retry.

Verify the composer contains the full commentary and URL.

After filling the complete commentary, blank line, and source URL, verify that X shows no over-limit state and that the intended Post button is enabled. If the composer is over limit, shorten the commentary and re-check without removing or altering the source URL.

4. Click the enabled `tweetButtonInline`/Post button for that composer.

If posting fails, stop and inspect the result. Do not retry automatically. Before any retry, check your profile timeline to ensure a partial, empty, or duplicate post was not already created.

## Writing Standard

Favor commentary that does one of these:

- Identify one concrete constraint behind the tweet.
- Correct a surface-level reading with a more specific implication.
- Explain why the observation changes a decision now.
- Compress the point into a sharper frame than the original tweet.

Good outcomes:

- Short
- Specific
- Opinionated
- Legible on first read
- Natural enough that it could have been typed directly after reading the source tweet

Bad outcomes:

- Merely restating the tweet
- Listing obvious facts
- Sounding like generic AI summary text
- Using three ideas when one would be stronger
- Forcing a grand trend frame onto a lightweight tweet

## Fallbacks

If the in-app browser cannot access the tweet, stop and explain the blocker. Do not switch to an external source for authenticated or private content.

If the generated commentary is too long, cut examples before cutting the core claim.
