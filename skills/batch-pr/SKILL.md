---
name: batch-pr
description: Work through several issues in one pull request, with one reviewed commit per issue. Use when asked to work through a list of issues or changes one at a time, review each as it is built, and open a single PR for all of them.
argument-hint: "[issues or a description of the work]"
---

# Batch PR

Several small PRs cost several builds, deploys and context switches. One PR made of reviewed commits costs one, and stays readable because each commit stands alone.

If there is a spec, lens review it before building, then follow it and its order of work. Otherwise agree the list of issues first, and the order if some depend on others. Leave out anything too large or risky to share a PR, and say why. Start a branch from the latest default branch, unless the work already has one.

## For each issue

1. Build it, with tests, and run the checks it affects.
2. Commit it on its own with `dev:commit`, naming the issue. If the project keeps a backlog, close or update the issue in the same commit.
3. Run `dev:lens-review` on that commit before starting the next issue. Reviewing only the combined change at the end is not enough. Follow any further review the project asks for.
4. Fix what is real, then lens review the fix too. If the same part still has real findings after three rounds, rethink the design.

When an issue needs a decision from the user, set out the options and your recommendation, then carry on with the others. Collect small questions and ask them together.

## Finish

Run the full checks locally, then push once and open one PR using `dev:pr`, which records what the reviews found. List what still needs testing by hand.

Merge only if the user asked for it.

## Done when

- Every issue is finished, or listed as left out with the reason.
- Every commit has been lens reviewed, including the fixes. `pwsh -File "${CLAUDE_PLUGIN_ROOT}/scripts/Get-Change.ps1"` lists the commits to check against.
- The full checks pass on the final commit.
