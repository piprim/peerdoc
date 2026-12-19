# Documentation page check: {{PAGE_PATH}}

<!-- Maintainer note, not part of the specification: requirements 1 to 3 are also in skills/write-doc/functional/page-spec.md, in their form for a sheet. Keep both in step. -->

This specification is for the check of one page of existing documentation against the code. The page was written by hand, for the people who use the project. Nobody is going to rewrite it from this review: the result is a list of the places where the page and the code disagree, and of what the page leaves out.

## Scope

- The file under review is `{{PAGE_PATH}}`. Read it in full from the working tree.
- No code change is under review. The snapshot is expected to be empty (no diff, no untracked file): that is normal and not a defect. Ignore anything it does hold.
- The plan file lists the entry points the page names and the source areas behind them. They are a place to start, not a limit: read the code there, and any other repository file you need.
- Other documentation pages are not under review. A link to another page is not checked.
- `docs/audit.md` is not read, if it exists. Nothing under `.peerdoc/` is read either, except this specification and the plan file: what another reader wrote about the page is there.
- The `## Decision Log` of the plan is respected. A finding rejected there is not reported again, unless `{{PAGE_PATH}}` or the code files its line names changed since the commit the line gives.

## Requirements

1. **Fidelity.** Each statement of the page about what the tool does must be confirmed by the code. A statement the code contradicts is a disagreement.
2. **Rules at the interface.** Rules enforced in commands, options, prompts and handlers are behaviour: an option refused, a default answer, a confirmation, a step skipped under a condition. Read them there, not only in the packages underneath.
3. **Messages.** A message, a command or an option the page quotes must exist as quoted and be reachable under the condition the page gives.

## A disagreement takes no side

The page may state what was intended, and the code may be the one that is wrong. Do not decide. Write each disagreement as: what the page says (quoted), what the code does (`path:line`), and the input or situation in which the two differ. Do not write "the page should say" or "the code should".

How to read the page:

- A sentence that is true under one reasonable reading of a word is not a disagreement. It goes to "Not settled", with the reading under which it fails.
- The order of a numbered list of steps is a statement: the code must do the steps in that order.
- Advice (a way out, a recommendation) is checked only for the commands and the messages it quotes.
- When another tool's behaviour is the premise of a sentence and this tool's reaction is the claim, take the premise as given and check the reaction.
- Evidence is written as plain `path:line`, relative to the repository root. Never a link.

## Omissions

All omissions are reported, in a list of their own. An omission is behaviour of an entry point the page documents that the page does not mention: a refusal, a condition, a step, a question asked, a side effect.

A page documents an entry point when it says what it does: its steps, its conditions or its result. A command shown in passing, named in a list or linked to is not documented there, and its behaviour is not an omission of this page.

Not reported as omissions: character-level input patterns, technical field names, internal delays.

## Not settled

What you suspect and could not establish by reading the code goes here, not under the disagreements: say what you suspect, where you looked, and what is missing to settle it.

## Not checkable

A statement about why something was designed, or about how git, a forge, a tracker or another tool behaves on its own (not how this tool calls it), has no evidence in this repository. Do not judge it. List it, quoted.

## Not reported

- Level of detail, wording, structure, style.
- Defects of the code that the page says nothing about (dead code, a missing test, a code smell). This overrides the general review criteria you were given.

No secret value (key, token, password) is copied into the review.

## Review

Check the statements of the page one by one against the code, the tables row by row. Reply with these four headings, in this order, each followed by a numbered list, or by `None.` when it has no item:

```markdown
## Disagreements

1. Page (line <n>): "<quote>". Code: <what it does> (<path:line>). They differ when: <situation>.

## Omissions

1. Section "<heading of the page>": <what the code does that the page does not say> (<path:line>).

## Not settled

1. <what is suspected> (<path:line>). Missing: <what would settle it>.

## Not checkable

1. "<quote>"
```

Each item is one line.

Last line: `VERDICT: CHANGES_REQUIRED` if the list under "Disagreements" holds at least one item, `VERDICT: APPROVED` otherwise. Omissions and the two other lists do not change the verdict. This overrides the general review criteria you were given.
