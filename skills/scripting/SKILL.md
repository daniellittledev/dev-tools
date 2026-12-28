---
name: scripting
description: Write a script that gathers everything up front, saves what it fetches and can be run again safely. Use when asked to write or fix a script, automate or batch a task, migrate or process data, or pull data from an API or remote system, and when a task would otherwise take many separate commands or API calls.
argument-hint: "[what the script should do]"
---

# Scripting

One script that does the whole job beats many small steps. It asks for access once, and Claude reads one result instead of every step along the way.

## Choose the language

Use the language the repository already uses for scripts. Otherwise:

- **PowerShell** (`pwsh`) by default. It runs on Windows and Linux, and our cloud setup installs it.
- **Bash** for small jobs that mostly run other commands on Linux, or where PowerShell can't be relied on.
- **Node with JavaScript** when the project is already JavaScript, or a library the job needs is.
- **Not Python,** unless something the job needs exists only there.

Use what the language comes with, and add a dependency only when it saves real work.

## Shape

1. **Gather.** Fetch everything the job needs in one go, from every source, so a key or sign-in is needed only once. Read secrets from the environment or a prompt, and never print or save them.
2. **Save.** Write what was fetched to local CSV or JSON files as it arrives. A rerun of the same job picks up from those files. A new job, or a script run regularly, fetches again. Keep them out of git.
3. **Process.** Work from the saved files with small, pure functions, and print a short summary with when the data was fetched and the path to the full results.
4. **Change.** Leave anything that alters a remote system until last, check the data is still current before doing it, and offer a dry run when a mistake would be hard to undo.

Make it safe to run again. After a failure, fixing the script and rerunning it should carry on from where it stopped, without repeating finished work.

## Match the effort to its life

- **Used once:** keep it short and put it in a temporary folder. Skip options, tests and polish.
- **Saved to a repository:** give it clear names, a line on how to run it, and tests for any logic that could be wrong without anyone noticing.

Either way, stop on the first unexpected error and say what failed and on which item. When one bad item shouldn't stop the rest, record it, carry on, and report the failures at the end.

## Done when

- It has run on real input, and the result was checked.
- Running it again does no harm, and after a failure it fetches only what is missing.
- A failure would say enough to fix it.
