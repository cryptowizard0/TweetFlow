---
name: tweet-reply-top3-english-only
description: Use the Codex in-app browser to read 50 tweets from the user's X/Twitter home timeline, pick the best 3 English-language engagement opportunities, like them, draft concise English replies, choose 1 of those 3 for a quote-style commentary post, and publish the replies plus the quote-style post through the X UI.
---

# Tweet Reply Top 3 English Only

Use this skill when the user wants to:

- read the latest 50 tweets from their home timeline
- identify the 3 best English-language tweets to engage with
- like those 3 tweets
- reply to those 3 tweets in English
- choose 1 of those 3 tweets for a quote-style commentary post

## Runtime

Codex is the primary runtime for this workflow.

- Use the Codex in-app browser for reading, liking, replying, and posting.
- Do not use `opencli` as the primary path for Twitter/X actions.
- The legacy `tweetflow-opencli` scripts remain only for old workflows or runtimes that do not expose the Codex in-app browser.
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

3. Review the results and rank tweets by reply value. Only consider tweets where the main tweet body is primarily in English. Prefer tweets that are:

- recent and conversational
- from accounts the user likely wants to engage with
- likely to benefit from a short, useful, non-spammy reply
- not obviously sensitive, hostile, or high-risk

4. Exclude tweets that are poor reply targets:

- tweets primarily written in Chinese or another non-English language
- ads, giveaways, ragebait, or engagement farming
- highly sensitive political, legal, medical, or personal topics unless the user explicitly wants that
- tweets where a reply would likely look generic or low-value

5. Select the top 3 English-language tweets.

6. From those 3 tweets, choose 1 as the quote-style candidate. Prefer tweets where a quote adds a higher-level frame, sharper judgment, or a trend view that would not fit as well in a direct reply. Avoid quoting tweets that are too personal, too sensitive, or only worth a lightweight reply.

7. Draft one reply for each selected tweet. Replies should usually be:

- in English
- short
- specific to the tweet
- additive rather than generic praise
- safe to post publicly

8. Read the chosen quote target before drafting. Open the selected tweet URL in the in-app browser and read the visible source tweet. If the tweet is a long-form note or article and the visible tweet is truncated, open the visible expansion or article surface before drafting.

9. Draft one quote-style commentary post for the chosen quote target. The commentary should:

- be in English
- add analysis, not paraphrase
- keep one clear point
- stay short enough to leave room for the quoted tweet, preferably 220 characters or fewer
- use plain ASCII punctuation
- avoid hashtags, emojis, filler, and generic praise unless the user explicitly asks for them

Favor commentary that does one of these:

- identify the deeper constraint behind the tweet
- separate the surface signal from the real shift
- explain why the observation matters now
- compress the point into a sharper frame than the original tweet

Use one of these default templates when it helps, but adapt the wording to the source:

Template 1: architecture breakdown

```text
This is actually a <higher-order underlying issue>.

What matters:
- Layer 1: ...
- Layer 2: ...
- Layer 3: ...

Most people only see <surface layer>.

The real leverage is <your judgment>.
```

Template 2: trend judgment

```text
The market is focusing on <surface signal>.

But the real shift is <core change>.

Why:
- ...
- ...
- ...

This will matter because <implication>.
```

Keep the quote-specific commentary tied to the source tweet. Do not sound like a generic motivational post. If all 3 selected tweets are weak quote targets, say so instead of forcing a quote.

10. Unless the user explicitly asked for fully automatic posting, present:

- the 3 selected tweets
- the 3 drafted replies
- the 1 selected quote target
- the drafted quote-style commentary post

for confirmation before posting.

11. Like each selected tweet in the in-app browser.

Open each tweet URL or use its timeline article. Locate the like control with `data-testid="like"` and click it. Verify that the tweet is no longer showing the unliked state, such as by checking for `data-testid="unlike"` or an equivalent visible liked state. If the tweet is already liked, record that and continue.

12. Post replies one by one in the in-app browser.

For each selected tweet:

- open the tweet URL
- click the reply control
- fill the reply text
- verify the composer contains the intended text
- click the final Reply/Post button
- wait for the composer to close or for a visible success state

Post replies sequentially, not in parallel. If a reply fails, stop and inspect the page before retrying.

13. Post the quote-style commentary as a normal X post plus the source URL.

Use the X main composer or `https://x.com/compose/post`. Fill exactly:

```text
<quote-text>

<tweet-url>
```

Verify the composer contains the full text and URL before clicking the final Post button. Post the quote-style commentary after the replies unless the user asks for a different order.

If posting fails, stop and inspect the result. Do not retry automatically. Before any retry, check the user's profile timeline to ensure a partial, empty, or duplicate post was not already created.

14. Summarize which 3 tweets were chosen, which likes were sent, what replies were sent, which tweet was used for the quote-style post, what commentary text was sent, and note any failures.

## Selection Rubric

When several tweets are candidates, prefer this order:

1. Highest relevance to the user's interests or goals
2. Best chance of a meaningful interaction
3. Lowest risk of sounding automated
4. Strongest signal from tweet content plus engagement context
5. Clear fit for a natural English reply
6. Clear headroom for one tweet among the 3 to support a strong quote-style commentary angle

## Important Notes

- All browser writes are external side effects. If the user did not explicitly request automatic posting, get confirmation before liking, replying, or posting.
- Each write action should start from the correct tweet URL or an article already verified to match the selected tweet.
- A reported browser success is useful but not perfect. For important outreach, recommend a manual spot-check in X after posting.
- If fewer than 3 English tweets are good candidates, do not force likes or replies. Explain why and stop with the strongest available candidates.
