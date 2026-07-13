---
name: tweet-reply-top3
description: Use the Codex in-app browser to read 50 tweets from the user's X/Twitter home timeline, pick the best 3 engagement opportunities, like them, draft concise replies for all 3, choose 1 of those 3 for a quote-style commentary post, and publish the replies plus the quote-style post through the X UI.
---

# Tweet Reply Top 3

Use this skill when the user wants to:

- read the latest 50 tweets from their home timeline
- identify the 3 best tweets to engage with
- like those 3 tweets
- reply to those 3 tweets
- choose 1 of those 3 tweets for a quote-style commentary post

## Runtime

Codex is the primary runtime for this workflow.

- Use the Codex in-app browser for reading, liking, replying, and posting.
- If the in-app browser cannot open `https://x.com/home` as a signed-in user, stop and ask the user to sign in there.

## Steps

1. Open `https://x.com/home` in the Codex in-app browser.

2. Read 50 timeline tweets from visible tweet articles.

For each `article[data-testid="tweet"]`, extract at least:

- author display text
- handle, when visible
- tweet text
- status URL from the nearest link containing a `time`
- timestamp or visible relative time
- social context, when visible

Scroll incrementally until 50 unique tweet URLs have been collected, or until repeated scrolling stops producing new tweets. Deduplicate by status URL; if no URL is available, deduplicate by author plus text.

3. Review the results and rank tweets by engagement value. Prefer tweets that are:

- recent and conversational
- from accounts the user likely wants to engage with
- likely to benefit from a short, useful, non-spammy reply
- specific enough that a reply can mention one concrete detail from the tweet
- not obviously sensitive, hostile, or high-risk

4. Exclude tweets that are poor engagement targets:

- ads, giveaways, ragebait, or engagement farming
- highly sensitive political, legal, medical, or personal topics unless the user explicitly wants that
- tweets where a reply would likely look generic or low-value
- tweets where the only natural response is generic praise
- tweets that visibly show an existing reply from the user
- tweets already handled earlier in the same run

5. Select the top 3 tweets.

6. From those 3 tweets, choose 1 as the quote-style candidate. Prefer tweets where a quote adds a higher-level frame, sharper judgment, or a trend view that would not fit as well in a direct reply. Avoid quoting tweets that are too personal, too sensitive, or only worth a lightweight reply.

7. Draft one reply for each selected tweet. Replies should usually be:

- 45-120 characters by default
- 160 characters maximum unless the source is unusually substantive
- one sentence, or two very short sentences
- specific to the tweet
- additive rather than generic praise: add a concrete implication, caveat, question, or narrower framing
- conversational; it should read like a person replying, not an analyst summarizing
- safe to post publicly

Do not over-explain normal replies. Avoid generic AI-style openers such as "Love this", "Fascinating framing", "This is a crucial reality check", "Great point", "Well framed", or "Exactly" unless the rest of the reply is sharply specific. Avoid repeatedly using abstract phrases such as "the real shift", "not just X but Y", "deeper constraint", "leverage", "substrate", "runtime", and "workflow" unless those words are directly tied to the tweet.

Use a longer reply only when the source tweet is technical or unusually deep and the reply adds a non-obvious point. Even then, keep it under 220 characters.

8. Read the chosen quote target before drafting. Open the selected tweet URL in the in-app browser and read the visible source tweet. If the tweet is a long-form note or article and the visible tweet is truncated, open the visible expansion or article surface before drafting.

9. Draft one quote-style commentary post for the chosen quote target. The commentary should:

- add analysis, not paraphrase
- keep one clear point
- for English commentary, use 80-180 characters by default and stay at or below 220 characters before the source URL
- for Chinese or CJK-heavy commentary, use 40-90 characters by default and stay at or below 110 characters before the source URL
- for mixed-language commentary, use the more conservative CJK-heavy guidance
- treat these raw counts as drafting guidance; the filled X composer is the final length authority
- match the source tweet language: Chinese source tweets get Chinese commentary; English source tweets get English commentary
- use plain ASCII punctuation
- avoid hashtags, emojis, filler, and generic praise unless the user explicitly asks for them

Favor commentary that does one of these:

- identify one concrete constraint behind the tweet
- correct a surface-level reading with a more specific implication
- explain why the observation changes a decision now
- compress the point into a sharper frame than the original tweet

Use these patterns only when they fit the source. Compress them instead of preserving the full structure:

Pattern 1: concrete correction

```text
The important part is not <surface>. It is <specific constraint or implication>.
```

Pattern 2: practical implication

```text
If <source claim> is right, then <practical consequence>. That changes <one concrete decision>.
```

Keep the quote-specific commentary tied to the source tweet. Do not sound like a generic motivational post or a generic AI summary. If all 3 selected tweets are weak quote targets, say so instead of forcing a quote.

10. Unless the user explicitly asked for fully automatic execution, present one complete action plan containing:

- the 3 selected tweet URLs
- every like to send
- each reply text paired with its target URL
- the selected quote target
- the complete quote-style commentary text and source URL

Get confirmation for that complete plan before any like, reply, or post. Approval of draft wording alone is not approval to perform writes.

Before each write, reopen or inspect the target and verify that the visible tweet URL and author match the approved action. If either identity check fails, stop without clicking.

After any failed or ambiguous like, reply, or post, stop immediately. Before offering any retry, inspect both the target tweet and the user's profile for partial or duplicate results. Never retry automatically.

11. Like each selected tweet in the in-app browser.

Open each tweet URL or use its timeline article. Locate the like control with `data-testid="like"` and click it. Verify that the tweet is no longer showing the unliked state, such as by checking for `data-testid="unlike"` or an equivalent visible liked state. If the tweet is already liked, record that and continue.

12. Post replies one by one in the in-app browser.

Immediately before replying, check again for an existing reply from the user. If one is visible, skip the new reply and report it. If the existing-reply state cannot be established confidently, stop before replying and report the uncertainty.

For each selected tweet:

- open the tweet URL
- click the reply control
- fill the reply text
- verify the composer contains the intended text
- click the final Reply/Post button
- wait for the composer to close or for a visible success state

Post replies sequentially, not in parallel. If a reply fails, stop and inspect the page before retrying.

13. Post the quote-style commentary as a normal X post plus the source URL.

Use the home timeline composer by default:

1. Open `https://x.com/home`.
2. Fill the visible main composer.
3. Verify exactly one composer contains the full text and URL.

Fill exactly:

```text
<quote-text>

<tweet-url>
```

Use `https://x.com/compose/post` only as a fallback if the home composer is unavailable. If the compose page shows multiple composers, a disabled `tweetButton`, or stale text after clicking Post, stop and inspect the profile timeline before any retry.

Verify the composer contains the full text and URL. Post the quote-style commentary after the replies unless the user asks for a different order.

After filling the complete commentary, blank line, and source URL, verify that X shows no over-limit state and that the intended Post button is enabled. If the composer is over limit, shorten the commentary and re-check without removing or altering the source URL.

4. Click the enabled `tweetButtonInline`/Post button for that composer.

If posting fails, stop and inspect the result. Do not retry automatically. Before any retry, check the user's profile timeline to ensure a partial, empty, or duplicate post was not already created.

14. Summarize which 3 tweets were chosen, which likes were sent, what replies were sent, which tweet was used for the quote-style post, what commentary text was sent, and note any failures.

## Selection Rubric

When several tweets are candidates, prefer this order:

1. Highest relevance to the user's interests or goals
2. Best chance of a meaningful interaction
3. Lowest risk of sounding automated
4. Strongest signal from tweet content plus engagement context
5. Clear headroom for one tweet among the 3 to support a strong quote-style commentary angle

## Important Notes

- All browser writes are external side effects. If the user did not explicitly request automatic posting, get confirmation before liking, replying, or posting.
- Each write action should start from the correct tweet URL or an article already verified to match the selected tweet.
- A reported browser success is useful but not perfect. For important outreach, recommend a manual spot-check in X after posting.
- If all 50 tweets are poor candidates, do not force likes, replies, or quotes. Explain why and ask whether to draft anyway.
