---
name: tweet-reply-top3-english-only
description: Apply TweetFlow's canonical top-three timeline engagement workflow to English-language candidates and English output only.
---

# Tweet Reply Top 3 English Only

Before acting, read [the canonical reply workflow](../tweet-reply-top3/SKILL.md) completely and follow it as the source of truth for browser reads, ranking, confirmation, likes, replies, quote-style posting, verification, and failure handling.

Apply these overrides:

- Only consider tweets whose main body is primarily English.
- Exclude Chinese and other non-English candidates even if their engagement value is otherwise high.
- Draft all replies in English.
- Draft the quote-style commentary in English.
- Prefer candidates that support a natural, specific English reply.
- If fewer than 3 English tweets are good candidates, stop with the strongest available candidates rather than lowering the quality bar.

Do not relax or duplicate the canonical workflow's write confirmation, target verification, prior-interaction checks, length checks, sequential execution, or no-automatic-retry rules.
