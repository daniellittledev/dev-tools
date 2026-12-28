---
name: address-review
description: Work through the review comments on a pull request, fixing those that hold up and answering the rest, so that every thread ends with an outcome. Use when asked to address, respond to, action or work through review feedback on a PR.
argument-hint: "[PR number] [--no-push]"
---

# Address review

A review comment is a claim about the code, not an order. Some are right, some are wrong, and some are right about something that doesn't matter.

## Decide

Work on the PR's own branch, up to date with its remote. If there is uncommitted work, stop and ask.

Take the unresolved threads that are waiting on us, and any requests in the review summaries. Only GitHub's GraphQL API and GitHub MCP tools say whether a thread is resolved, and cloud sessions block GraphQL.

Open the code each one cites, trace whether the problem can really happen, and choose an outcome:

- **Fix:** it holds, and the fix is small and in scope.
- **Propose:** it holds, but the fix is large or a design choice. Describe the change and let the author decide.
- **Decline:** something rules it out, or the fix costs more than the problem. Never decline a security comment on cost alone, ask the user.
- **Done:** an earlier commit fixed it.
- **Ask:** the comment is unclear.

Accept a style or naming preference unless it says something false or breaks a project rule. When several comments share a cause, fix the cause once.

Show the outcomes as a short table, then carry on.

## Fix

Change only what the comment needs, with one commit per cause, using `dev:commit`. Run the checks it affects, then run `dev:lens-review` on each commit. Fix what is real and review that too, before pushing. If a fix grows, turn it into a proposal.

## Reply

Being asked to address a review covers pushing the fixes and replying. With `--no-push`, show the drafts and post nothing.

Push first, so the commits you name exist. Reply to each thread in a sentence or three: the commit and what it changed, or what rules the problem out with `file:line`. Resolve what is fixed or done, and leave the rest for the reviewer. Then ask for another review from anyone who requested changes.

Never approve, merge, dismiss a review or rewrite pushed history.

## Done when

- Every thread has a visible outcome.
- Every fix is lens reviewed, pushed and named in its reply.
- The user knows what is still waiting, and on whom.
