---
name: adr
description: Record an architecture decision, with the reasons for it and the alternatives turned down, so later changes can be checked against it. Use when asked to write, record or document a decision or an ADR, to replace an earlier one, or when a change makes a decision that future changes must respect.
argument-hint: "[title | PR number | branch]"
---

# Decision record

A decision record answers what a newcomer asks a year later: why is it like this, and can I change it? The code shows what was built, and PR descriptions get buried.

Record one decision at a time, and only those a later change could get wrong.

## Find the reasons

Look in the conversation, the PR and its discussion, the linked issues and the code. If you can't find what forced the decision or what else was considered, ask. Don't invent a reason.

## Write it

Follow the repository's existing records exactly, including their numbering and index. If there are none, start `docs/adr/` with `0001-<short-title>.md`, and say that you did. Keep it to one screen:

- **Title:** the decision, as a short statement.
- **Status and date:** accepted, unless it is still a proposal.
- **Context:** what made a decision necessary, and what limited the choice.
- **Decision:** a rule that a later change can be checked against, and where it applies. "Domain types never reference database types" is a rule. "We discussed layering" is not.
- **Alternatives:** each at its strongest, and the specific reason it lost.
- **Consequences:** what gets easier, what gets harder, and what would mean it is time to look again.

An accepted record doesn't change. When a decision changes, write a new record saying what is different now, and edit only the old one's status to point to it.

If the decision comes from an open PR, offer to add the record to that PR.

## Done when

- A reader could tell from the decision alone whether their change breaks it.
- Each alternative says enough to know when it would win.
- Every claim comes from the code, the discussion or the user.
