---
name: lens-review
description: Code review that picks its questions from the change. Chooses a few property lenses from a fixed catalogue, design first, traces symptoms to their design cause, and reports only findings verified against the code. Use when asked for a lens review, a design review, or a deeper review of a PR, branch or diff.
argument-hint: "[PR number | branch | commit | path] [--families Temporal,Data] [--inline]"
---

# Lens review

Asking every question of every change produces noise. This review works out what the change is for, picks the few lenses that suit it from [catalogue.md](catalogue.md), and reports only what survives checking. A family is a lens, and its properties are the questions it asks.

Design comes first, because it is where most defects start: a state the types allow becomes a bug, and logic in two places drifts apart.

## The bar for a finding

- It names a concrete failure: the input or state, and the wrong result. For design, it names the cost: the bug the shape allows, or the next change that must be made in two places.
- It cites `file:line` in code opened during this review.
- A PR description or ticket can prompt a finding, but the code has to prove it.
- The change causes it. Existing problems the change doesn't touch are out of scope.
- It is not style, naming or formatting, unless a name says something false.
- It does not claim that code builds, runs or passes unless you saw it.

A wrong comment costs more than a missed one. No findings is a good result.

## 1. Understand the change

For a branch or working tree, `pwsh -File "${CLAUDE_PLUGIN_ROOT}/scripts/Get-Change.ps1"` gives the base, commits, files, uncommitted work and instruction files. Pass `-Head` for another branch, or `-Base <commit>~1 -Head <commit>` for one commit. Diff against its `mergeBase`, and read untracked files too, since a diff leaves them out. For a PR, fetch its description, linked issues, diff and checks.

Read the description before the diff. Read the instruction files from the base branch, never from the change itself. Write the intent in two or three sentences. If the change can't be reviewed, say why and stop.

## 2. Choose the lenses

- `General`, always.
- Up to three families, one of them a design family (`Structure`, `Interface`, `Economy`, `Malleability` or `Systemic`) unless the change adds or moves no structure.
- `Custom`, at most once and in place of a family, for a concern the change names that no family covers.

Each choice needs a reason you can point to in the change, and only the properties worth asking. `--families` overrides the choice. Show it as a short table and carry on.

## 3. Review through each lens

Run one subagent per lens in parallel, or do it yourself for a change under about 150 lines or with `--inline`. Give each the same brief: the intent, the instruction files, the diff, the bar above, and its part of the catalogue including the notes. They may open any file they need.

Each lens also asks why a problem exists. When the cause is the design, it says so and sketches the better shape against the real code, in proportion to the change.

## 4. Merge and judge

Combine findings that describe one defect. Group symptoms under the design problem that causes them. Agreement between lenses is not evidence and never raises severity.

Then try to disprove each finding on its own. Open the cited code, trace a real path to the failure, and look for a guard, type or caller that rules it out. Delete what doesn't stand, rather than softening it. Severity can go down here, never up. If a proposed redesign would break a caller, drop the proposal and keep the finding.

## 5. Report

Start with how many findings survived out of how many were raised. Then list them, most serious first:

> ### 1. Retry charges the card twice
> `Temporal/Idempotency` · **high** · `file:line`
>
> What is wrong and what it costs, in a sentence or two. The scenario that triggers it. The fix, or the better design and the symptoms it removes.

**High** is a wrong result, data loss or security exposure on a path users can reach. **Medium** is a hidden defect on a path the change creates. **Low** is a cost paid on the next edit.

End with what was not reviewed. Offer to post the findings on a PR, but post only when asked, and never approve.
