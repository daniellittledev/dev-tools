---
name: commit
description: Commit changes with a message that explains why, splitting unrelated changes into separate commits. Use when asked to commit, write or improve a commit message, or split changes into commits.
argument-hint: "[what to include]"
---

# Commit

A commit message is read by someone who found the line in `git blame` and wants to know why it is like this. The diff already says what changed.

## Choose what goes in

Commit one logical change at a time, each one something a reviewer could revert on its own. A refactor and the feature built on it are two commits.

If something is already staged, that is the commit. Otherwise take what belongs to the work at hand, and ask about changes you can't account for. If the staged work holds unrelated changes, show how you would split it and let the user choose.

Look for secrets, build output and large files before committing, and ask about any you find.

## Write the message

Follow the repository's own format where it has one. Otherwise:

- **Subject:** what the change achieves, as an instruction, in under about 60 characters.
- **Body:** the problem or need, then any choice a reader would question and the alternative that lost. Leave it out when the subject says it all.

Use plain words, and don't wrap lines. "Webhooks from forks arrive without a sender, and parsing threw on them" is a reason. "Update parse to handle null" is not. If you can't find the reason, ask rather than guess.

## Commit

If a hook fails, fix what it reports instead of skipping it. Amend only commits that have not been pushed. Push only when asked.

## Done when

- Someone reading only the message could say why the change was made.
- It describes only what is in the commit, and claims no check you didn't see run.
