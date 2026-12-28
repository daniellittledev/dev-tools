# dev-tools

Skills shared across our projects, published as one Claude Code plugin named `dev`, so every skill is `dev:<name>`. The skills are the product. This repository is public, so keep anything private or specific to one company or project out of it.

## Writing a skill

- Write for a capable colleague: what we want, why, and how to tell it is done. Leave out the how unless getting it wrong is common.
- Keep it to about a page of plain English. Cut anything Claude would do anyway.
- The description decides when a skill is used, so include the words a person would say.
- Name a tool or command only when it is needed every time.
- Put repeatable steps in a script, and judgement in the skill.
- Merging, posting and publishing need the user to ask for them.

## Scripts

PowerShell 7, in a functional style: small pure functions, side effects at the edges, JSON out when Claude reads the result. Keep a script beside the skill that uses it, or in `scripts/` when several do. They must run on Windows and Linux. `cloud-setup.sh` is Bash because it installs PowerShell.

## Before a PR

- Open it with `dev:pr`, so it is lens reviewed.
- Run `claude plugin validate .` and any script you changed.
- Try the skill on real work and say in the PR how it went.
- Keep the README table current.

There is no `version` in the manifest on purpose: without one, every merge to `main` is a release.
