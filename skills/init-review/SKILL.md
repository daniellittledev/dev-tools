---
name: init-review
description: Create or update a repository's REVIEW.md, the short list of what its code reviews should and should not look for. Use when asked to write, build or improve a REVIEW.md or reviewer file, or when reviews keep missing the same problem or raising the same noise.
argument-hint: "[path of a subfolder]"
---

# Init review

`REVIEW.md` tells a reviewer what matters in this repository that they could not guess. `CLAUDE.md` already covers how to work here, so don't repeat it.

## Find the rules

Look for evidence, not good advice in general:

- What reviews and fixes keep turning up: `pwsh -File "${CLAUDE_SKILL_DIR}/scripts/Get-ReviewHistory.ps1"` lists recent review comments, what PR descriptions say reviews found, and fix commits.
- Rules the code depends on but nothing enforces, found in the docs, decision records and the code itself.
- What linters, types and CI already catch, which reviewers should skip.

Ask the user what they most fear breaking, and which review comments they are tired of.

## Write it

Aim for one page in plain English, at the repository root unless a subfolder was asked for:

- **What matters here:** what counts as a serious problem in this project.
- **Always check:** each rule, why it exists, and where it applies.
- **Don't report:** known noise, and anything a tool already checks.

If a rule could be a type, test or lint check, suggest that instead.

## Done when

- Every rule traces to a real bug, review comment, document or answer from the user.
- A reviewer could tell from each rule whether a change breaks it.
- You have tried it on a recent change, and it would have caught something real or cut some noise. If not, trim it.

Reviews read this file from the base branch, so it takes effect once merged.
