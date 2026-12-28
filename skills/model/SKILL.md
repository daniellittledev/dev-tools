---
name: model
description: Design a feature types-first, before writing its implementation, so that illegal states can't be represented and decisions are pure functions. Use when asked to model, design or plan a feature, domain or data shape before coding it, or when a change needs new domain types.
argument-hint: "[feature or issue]"
---

# Model

Most defects that reach review were designed in. A status beside optional fields lets a cancelled order keep a delivery date. Types that rule this out are cheaper before any code depends on them.

The result is a design: the rules, the types that enforce them, the function signatures and where they live. Don't write the implementation unless asked.

## Find the rules

List the domain's rules in plain language: what must always be true, what may happen in each state, and what can go wrong. Read the existing types and a neighbouring feature first, and reuse what fits.

If a missing rule would change the shape of the model, such as whether an order can be part-shipped, ask before going on. A guess becomes a type that everything depends on.

## Design

- **Alternatives are a union, not flags or nullable fields.** Give each state its own case, holding only what is known in that state. A field that is "set later" is a state you haven't named.
- **A primitive with a rule gets its own type,** with one way to create it that checks the rule.
- **Signatures are honest.** Expected failures are in the return type, and effects are visible.
- **Decisions are pure.** Validate the input, decide, then act. Loading, saving and the clock stay at the edges.
- **Outside data stays outside.** Input and database shapes are separate types, converted at the edge.
- **The feature lives together,** in the structure and style the codebase already uses. Share code only once a second feature needs it.

Every type must enforce a rule you can name. The smallest model that holds the rules is the right one.

## Test the design

Try to build a value that breaks each rule. Walk the main path and each failure through the signatures, checking that every step has the data it needs. Remove any type or step that does nothing.

## Present

Show the rules and how each is enforced, the types, the signatures, where they go, and what is still open. If the user wants them in the code, add the types and signatures only and run the type check.

## Done when

- Every rule is enforced by a type, a constructor or a function, or is listed as not enforced with the reason.
- Someone could implement it without making another design decision.
