---
name: spec
description: Write the specs for a piece of work before starting it, a high-level one that explains the change and why it is wanted, and a detailed one to build from that is removed when the work is done. Use when asked to write a spec, specification or requirements, or to capture the plan and details before work starts.
argument-hint: "[the work]"
---

# Spec

A piece of work needs two documents, because they have different readers and lifetimes. The **high-level spec** tells people what the change is and why it was wanted, and is kept. The **detailed spec** holds everything needed to build it, and its use ends when the work does.

## Settle

Gather what the conversation, designs, docs and code already answer. Before writing, ask about anything left that would change the work.

Follow the repository's own convention for specs if it has one. Otherwise use `docs/specs/<yyyy-mm>-<name>.md`, and `<yyyy-mm>-<name>.detail.md` beside it. Commit only text and code, so describe a design in words and link to the original.

## High-level spec

A bird's eye view in plain language, for someone who knows the product but not the code. Keep it to a page or two:

- **Context:** the situation today, who it affects, and why a change is needed or wanted.
- **The change:** what will be different, described clearly from the outside.
- **Key decisions:** the choices that shaped it, why, and what was turned down.
- **Out of scope:** what it deliberately leaves alone.

Leave out files, types and tasks. They date quickly and hide the intent.

## Detailed spec

Enough for an agent to do the work without this conversation:

- **Requirements:** exact behaviour, values, edge cases and what must not change, each one checkable.
- **Non-functional requirements:** those that apply, such as performance, security, accessibility and observability.
- **References:** the systems, key files, docs and designs involved.
- **Tasks:** a section for each issue or area, in the order to build them, with how to tell each is done.
- **Open:** what still needs the user's yes.

Link to the high-level spec for the reasons instead of repeating them. Nothing that outlives the work should link to the detailed spec.

## Commit and begin

Commit both on their own, on the work's branch, before any code. Then start, unless the user asked only for the specs or wants to approve them first. Anything waiting for a yes stays untouched until it comes.

While building, keep the detailed spec current. If the scope or a key decision changes, add it to the end of the high-level spec with the date.

## Clean up

When all the work is complete, and before its pull request is marked ready, move anything still useful from the detailed spec to where it belongs, such as the docs, a decision record or the backlog. Then delete it. The high-level spec stays as a record of its time, and the docs say how things work now.

## Done when

- Someone new could say what the change is and why from the high-level spec alone.
- Someone without the conversation could build it from the detailed spec.
- Once the work is complete, only the high-level spec is left, and nothing of lasting use went with the other.
