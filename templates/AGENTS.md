# User Preferences

## Writing

- Keep AGENTS.md and CLAUDE.md files brief and concise.
- Keep skills simple, concise and high level. Say what to do, not how, with no need to unpack it.
- Never hard-wrap prose in markdown, commit messages or PR descriptions. One paragraph is one line.
- Write commit messages and PR descriptions in high level language, include context on why the change was made.
- Connect clauses directly or with commas, don't use em dashes.

## Design

- Prefer functional programming style (pure functions, immutability, composition over mutation).
- Push side effects to the edges, keep the core pure.
- Model the domain with types: make illegal states unrepresentable, parse at boundaries rather than validating everywhere.
- Return errors as values (Result or union types) for expected failures, reserve exceptions for the truly exceptional.
- Organise code by feature (vertical slices), things that change together stay together.
- Treat code as a liability: no speculative abstractions or unused flexibility, but don't avoid a better design or a needed refactor just to keep the diff small.
- Prefer self-documenting code: small functions that break up the logical parts, minimal comments that explain why not what.
- Name things instead of inlining them: named constants instead of magic numbers, named predicates instead of compound conditions.
- Comment only what the code can't say: a non-obvious constraint, a rejected alternative, a subtle failure mode. Never narrate a change or add banners.
- Add structured logging or tracing at boundaries and failure points, never swallow errors silently.
- Test behaviour through public interfaces, not implementation details.

## Working

- Write scripts in JavaScript (Node) when they have to be cross-platform, and in PowerShell (`pwsh`) on Windows. Use Bash or PowerShell when it mostly runs other commands. Avoid Python.
- For large tasks, write a script to accomplish the task rather than performing steps manually.
- Ask before adding dependencies, changing public APIs, or reformatting unrelated code.
- Suggest an alternative if there is a better way.
- Always open PRs as drafts, review them with `/dev:lens-review`, and only mark them ready after addressing the findings.
