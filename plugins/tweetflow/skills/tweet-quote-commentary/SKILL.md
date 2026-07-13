---
name: tweet-quote-commentary
description: Use the Codex in-app browser to read a specific Twitter/X post from a tweet URL, extract the original tweet text, draft a short quote-style commentary with a clear judgment, and publish the commentary plus source URL through the X UI.
---

# Tweet Quote Commentary

Turn one tweet URL into a quote-style post in three phases: read the source, write a short take, then publish it.

## Runtime

Codex is the primary runtime for this workflow.

- Use the Codex in-app browser for reading and posting.
- Do not use `opencli` as the primary path for Twitter/X actions.
- The legacy `tweetflow-opencli` scripts remain only for old workflows or runtimes that do not expose the Codex in-app browser.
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
- Use 80-180 characters by default.
- Stay under 220 characters unless the source genuinely deserves a deeper take.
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

3. Unless the user explicitly asked for fully automatic posting, present the source tweet summary and drafted commentary for confirmation before posting.

4. Post the commentary as a normal X post plus the source URL.

Use the X main composer or `https://x.com/compose/post`. Fill exactly:

```text
<your-commentary>

<tweet-url>
```

Verify the composer contains the full commentary and URL before clicking the final Post button. If posting fails, stop and inspect the result. Do not retry automatically. Before any retry, check your profile timeline to ensure a partial, empty, or duplicate post was not already created.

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
