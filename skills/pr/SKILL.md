---
name: pr
description: Open a pull request, or rewrite an existing description, so a reviewer can read it cold. Explains why the change exists and the decisions behind it in plain language, and keeps it a draft until it has been lens reviewed. Use when asked to open, create, raise or describe a PR.
argument-hint: "[base branch]"
---

# Pull request

Write for a reviewer who has not seen the work, and for whoever finds it in `git blame` next year. The diff says what changed. The description says why.

## Gather

`pwsh -File "${CLAUDE_PLUGIN_ROOT}/scripts/Get-Change.ps1"` lists the commits, files and uncommitted work. Read the diff too, along with any linked issues and what the user has said. If there is uncommitted work, ask whether it belongs. If you can't find the reason for the change, ask rather than guess.

If the work is on the base branch, move it to a new branch first, and never push to the base. If the branch already has a PR, update it and keep what its author wrote by hand. Follow the repository's PR template and rules where it has them.

## Write

The title says what the change achieves, in under 70 characters. The body has these parts, each under its own heading, leaving out any with nothing to say:

- **Why:** the problem or need, from the user's or system's point of view.
- **What:** what the system does now that it didn't before.
- **Key decisions:** the two to four choices a reviewer might question, each with its reason and the alternative that lost.
- **Review notes:** where to look first, what is risky, how it was checked and what was not.
- **Reviews:** what the lens review found and changed, and which findings were declined and why. `dev:init-review` learns from this section.

Talk about behaviour, not files and functions. Keep it short, and shorter still for a small change. Don't wrap lines.

Keep secrets, private hostnames and personal data out. If a security finding is not fixed, raise it with the user instead of publishing it.

## Publish and review

Push the branch and open the PR as a draft. Run `dev:lens-review` on it, fix what is real and review the fix, then push, update the description and mark it ready. Do the same for anything added later.

If the work had a detailed spec and is now complete, move anything worth keeping to where it belongs, then delete it and push before marking the PR ready. What moved is reviewed like any other change, the deletion needs no review.

If each commit was already lens reviewed, as in `dev:batch-pr`, mark it ready without another review. If only the description changed, leave a draft as a draft.

Reply with the link.

## Done when

- Someone new to the code could say why the change exists after the first section.
- No sentence only restates the diff.
- Every commit has been lens reviewed, and the real findings are fixed, unless only the description changed or a detailed spec was deleted.
- Every claim, especially about testing, is something you saw.
