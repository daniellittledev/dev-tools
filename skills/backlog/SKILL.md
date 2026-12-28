---
name: backlog
description: Set up and look after a backlog kept in the repository, with one Markdown file per issue and a generated index. Use when asked to set up a backlog or issue tracker in a repo, to file, update, prioritise, defer or close an issue in it, or to say what is ready to work on.
argument-hint: "[set up | what to file or change | issue id]"
---

# Backlog

Issues live beside the code, so a change and the reason for it travel together, and any session can see what is ready without another service.

If the repository already has a backlog, follow its own README and tools, even where they differ from this. If the project tracks work elsewhere, such as GitHub Issues, ask before starting a second place.

## Set up

1. Copy the files in `${CLAUDE_SKILL_DIR}/template` to `issues/`, and set the id prefix and areas in `backlog.json` to suit the project. Agree the prefix with the user, since ids last.
2. If the project uses GitHub Actions, copy `${CLAUDE_SKILL_DIR}/backlog.yml` to `.github/workflows/`, and correct the branch if the default is not `main`.
3. Add a line to the project's `CLAUDE.md` saying the backlog is in `issues/` and to start from its `INDEX.md`.
4. Run `issues/backlog.ps1`, then file the work already known.

## File

Search the index and `closed/` first, in case it is already there or was decided against. Then use `backlog.ps1 -New`, and write the Detail for someone with none of this conversation: what is wanted, why, and how to tell it is done. Keep the user's own words where they matter, and add the evidence if there is any.

One issue is one thing that can be finished on its own. Use `after` when order matters.

Mark it `ready` only if nothing is left to decide. When unsure, use `needs-decision` and set out the options and your recommendation.

## Update

- **Decided:** record the answer and its reason, then make it `ready`.
- **Deferred:** record what would bring it back.
- **Finished:** use `backlog.ps1 -Finish`, then add a dated note of what was done and how it was checked. Use `-As wontfix` only when the user decides against it, after changing any issue that waits for it.
- **Needs testing:** it stays open until a person has tried it. Passing tests don't close it.

Add dated notes rather than rewriting history. If two branches took the same id, renumber the one not yet merged. Run `backlog.ps1` after a merge instead of resolving `INDEX.md` by hand.

## Done when

- `issues/backlog.ps1 -Check` passes, and the index is committed with the change.
- Someone new could start any `ready` issue without asking a question.
