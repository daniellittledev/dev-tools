---
name: verify
description: Walk the user through testing a change by hand, covering what automated tests cannot. Use when asked to verify, playtest or manually test a change, to run something so the user can try it, or to ask what still needs checking before a merge.
argument-hint: "[PR number | branch | feature]"
---

# Verify

Automated tests show the code does what it was told. This covers the rest: how it looks and feels, real devices, real accounts, and services the tests fake.

## Plan

Read the change (`pwsh -File "${CLAUDE_PLUGIN_ROOT}/scripts/Get-Change.ps1"` describes the branch) and the tests that cover it. List only what those tests leave unproven, riskiest first. If nothing is left, say so and stop.

Do every check you can do yourself, such as driving the app, calling the API or comparing screenshots. Keep the user's list for what needs their eyes, hands, device or sign-in.

## Walk through

Get everything running first, using the project's own run skill or scripts if it has them. Check that another session is not already using the same ports. Give the user a link, and turn on any logging or tracing that would help explain a failure.

Show the whole list briefly, then go one check at a time: what to do, and what they should see. Wait for the answer before moving on.

When something is wrong, or the user says they are done, read the logs or trace before offering a cause. Record problems as they come up, and keep going unless one blocks the rest.

## Finish

Stop what you started. Report each check as passed, failed or not tested, and who checked it. Offer to add the result to the PR, and to file the failures as issues, with `dev:backlog` if the project keeps one.

If a check could be automated cheaply, suggest the test, so the list is shorter next time.

## Done when

Every item has a result, and nothing is reported as passed that neither you nor the user saw work.
