---
name: reuse-pr-build
description: Set up GitHub Actions CI/CD so that merging deploys the package the pull request already built and tested, instead of building it again. Use when asked to set up CI/CD or a deploy pipeline on GitHub, to reuse, promote or publish a PR's build or artifacts, to build once, or to stop main rebuilding after a merge.
argument-hint: "[what to build and where it deploys]"
---

# Reuse the PR build

A pull request check builds the code as it would be merged. If main then holds exactly the same files, building again only costs time, so deploy the package that was tested.

The package is named after the git tree hash, because the commit changes on merge but the tree doesn't. Main looks for a package with its own tree's name, and builds one itself when there is none, for example because main moved on after the PR was built. Reuse is only ever a shortcut: a miss costs a build, never a wrong deploy.

## Set up

Read the existing workflows, branch rules and deployment first, and adapt what is there rather than adding a second pipeline beside it. Agree with the user what gets deployed and where.

Start from `${CLAUDE_SKILL_DIR}/template`:

| File | Goes to | Does |
|---|---|---|
| `build/action.yml` | `.github/actions/build/` | The one definition of test, package and upload, used by both workflows |
| `pr.yml` | `.github/workflows/` | Runs it on pull requests |
| `deploy.yml` | `.github/workflows/` | Finds the package, or builds it, then deploys |
| `Find-Build.ps1` | `.github/scripts/` | Finds the successful PR run that holds a package |

Fill in each `TODO`, and match the action versions the repository uses. If the PR workflow has another file name, pass it to `Find-Build.ps1`. If the branch rules require a check, keep its name.

## Get these right

- **Nothing in the package depends on the commit, branch or environment.** Stamp it with the package name instead of the commit, and supply settings when deploying. Some tools add the commit unasked, such as .NET.
- **Everything that decides whether the package is good runs in the PR workflow,** because main only checks that its run passed. Leave out anything that doesn't, so it can't block reuse.
- **PR jobs get no deployment secrets.** Only the deploy job signs in, from main, through a protected environment.
- **The artifact holds everything the deploy needs.** Uploading drops file permissions, and hidden files unless asked, so use a tar file if they matter. For a container, upload what goes into the image and build a thin image when deploying.

Packages from forks are ignored. Anyone who can push a branch can still edit its workflow to upload a package under any name, so tell the user if they rely on reviews to keep their own collaborators from deploying.

## Several parts

When parts deploy separately, or many changes touch nothing that ships, give each part its own package, named after a hash of only the files it is built from: `git ls-tree -r HEAD -- <paths> | git hash-object --stdin`. List every input, including shared code, lockfiles and the build's own workflow and action files. A missing input is the one way to deploy a stale build, and a mistyped path is silently ignored, so fail if a path matches nothing. Prefer the whole tree until the extra builds hurt.

## Done when

- The workflows pass `actionlint`.
- A merged PR's run on main skipped its build, linked to the PR's run, and what is live is that package.
- A run on main with no package to reuse built its own and deployed it.

The last two need a merge, so leave them to the user or ask first, and say plainly if they are still to be seen. If main rebuilds often, suggest requiring branches to be up to date before merging.
