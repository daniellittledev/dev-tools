# Backlog

One Markdown file per issue. Start from [INDEX.md](INDEX.md), which lists every unfinished issue by what it needs, and open only the ones you are working on. Finished issues move to `closed/` and are kept, because the reasoning is often worth more than the fix.

```markdown
---
status: open
readiness: ready
priority: high          # high | medium | low
area: client            # one of the areas in backlog.json
milestone: M7           # optional
after:                  # optional: issues that must finish first
  - ABC-101
opened: 2026-01-31
refs:                   # optional: files, docs or links it touches
  - docs/spec.md#rooms
---

# Title

## Detail
What is wanted and why, what done looks like, and decisions as they are made. Date each later note.

## Evidence
Optional. The measurement or report behind the claim, so the priority can be argued with.
```

| Status | Meaning |
|---|---|
| `open` | To be done |
| `deferred` | Decided not to do it yet. Detail records what would change that |
| `closed` | Done |
| `wontfix` | Decided against. Detail records why |

Readiness says who has to be involved. Finished issues don't have one.

| Readiness | Meaning |
|---|---|
| `ready` | The goal, approach and finish line are settled, and tests or a scripted run can check it. Claude can take it start to finish |
| `needs-decision` | A person has to choose something first. Record the answer in Detail, then make it `ready` |
| `needs-testing` | Claude can build it, but a person has to try it before it closes |

## Commands

```powershell
./backlog.ps1                                  # check every issue and write INDEX.md
./backlog.ps1 -New 'Title' -Area client        # file an issue, with -Readiness and -Priority if known
./backlog.ps1 -Finish ABC-12                   # close an issue, or -As wontfix
./backlog.ps1 -Check                           # what CI runs
```

Commit INDEX.md with the change that caused it. After a merge, or if it conflicts, run `backlog.ps1` again instead of fixing it by hand.

Name other issues by id, and files by their path from the repository root. Relative links break when an issue moves to `closed/`.
