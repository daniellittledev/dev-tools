# dev-tools

Our shared Claude Code skills, for local and cloud sessions.

| Skill | Use it to |
|---|---|
| [`dev:address-review`](skills/address-review/SKILL.md) | Work through the review comments on a PR |
| [`dev:adr`](skills/adr/SKILL.md) | Record a decision, why it was made and what lost |
| [`dev:backlog`](skills/backlog/SKILL.md) | Set up a backlog in the repository, and file, update and close its issues |
| [`dev:batch-pr`](skills/batch-pr/SKILL.md) | Work through several issues in one PR, with a lens reviewed commit for each |
| [`dev:commit`](skills/commit/SKILL.md) | Commit with a message that explains why |
| [`dev:init-review`](skills/init-review/SKILL.md) | Build a `REVIEW.md` from what reviews and bugs keep turning up |
| [`dev:lens-review`](skills/lens-review/SKILL.md) | Review a change through the few questions that suit it, design first |
| [`dev:model`](skills/model/SKILL.md) | Design a feature types-first, before writing it |
| [`dev:pr`](skills/pr/SKILL.md) | Open a draft PR that explains why, lens review it, then mark it ready |
| [`dev:scripting`](skills/scripting/SKILL.md) | Write a script that gathers everything up front and can be run again safely |
| [`dev:spec`](skills/spec/SKILL.md) | Write a lasting high-level spec, and a detailed one to build from, before work starts |
| [`dev:verify`](skills/verify/SKILL.md) | Walk through the testing that automated tests can't cover |

Run one with `/dev:<skill>`, or describe what you want and Claude will pick it.

## Install

This adds the skills, and makes [our preferences](templates/AGENTS.md) the default `CLAUDE.md` for all your sessions. A project's own `CLAUDE.md` or `AGENTS.md` still applies on top.

### Cloud sessions

Once per Claude account:

1. At [claude.ai/customize/plugins](https://claude.ai/customize/plugins), add `daniellittledev/dev-tools` as a marketplace, install `dev` and turn on automatic sync.
2. Set this as the setup script of each cloud environment you use. It installs the preferences, and PowerShell for the skill scripts:

```bash
curl -fsSL --retry 3 https://raw.githubusercontent.com/daniellittledev/dev-tools/main/scripts/cloud-setup.sh | bash
```

To install the .NET 11 SDK too, end the line with `| bash -s -- --dotnet`.

New sessions then have it all, in every repository. Claude saves the result and reruns the script about every two days, which is when changes to the preferences arrive.

### Local sessions

Once per computer, with [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell) installed:

```powershell
claude plugin marketplace add https://github.com/daniellittledev/dev-tools.git
claude plugin install dev@dev-tools
```

Then put this line in `~/.claude/CLAUDE.md`, replacing any earlier copy of the template, with anything personal to you below it:

```markdown
@~/.claude/plugins/marketplaces/dev-tools/templates/AGENTS.md
```

Turn on auto-update for `dev-tools` in `/plugin` under Marketplaces, from a terminal session, and both stay current.

## Contribute

Open a PR. [CLAUDE.md](CLAUDE.md) says how we write skills. Merged changes reach everyone at their next update.
