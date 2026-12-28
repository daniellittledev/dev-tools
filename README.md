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
| [`dev:pr`](skills/pr/SKILL.md) | Lens review a change, then open a PR that explains why |
| [`dev:verify`](skills/verify/SKILL.md) | Walk through the testing that automated tests can't cover |

Run one with `/dev:<skill>`, or describe what you want and Claude will pick it.

## Install

Each person does this once per Claude account, and once per computer.

**Cloud sessions.** At [claude.ai/customize/plugins](https://claude.ai/customize/plugins), add `daniellittledev/dev-tools` as a marketplace, install `dev` and turn on automatic sync. It then applies to new cloud sessions in every repository.

The scripts need PowerShell, which cloud sessions don't include. Paste [`scripts/cloud-setup.sh`](scripts/cloud-setup.sh) into the setup script of your cloud environment.

**Local sessions.** Needs [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell).

```powershell
claude plugin marketplace add https://github.com/daniellittledev/dev-tools.git
claude plugin install dev@dev-tools
```

Then turn on auto-update for `dev-tools` in `/plugin` under Marketplaces, from a terminal session.

## Contribute

Open a PR. [CLAUDE.md](CLAUDE.md) says how we write skills. Merged changes reach everyone at their next update.

## Templates

[`AGENTS.md`](templates/AGENTS.md) holds our general preferences for coding agents. Copy it to `~/.claude/CLAUDE.md`.
