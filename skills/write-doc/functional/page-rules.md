<!-- Maintainer note: the rules of a functional run that a reference run does not share. SKILL.md has the run; the session and every subagent of a functional run read this file before step 5. Its sentences come from SKILL.md as it was before the reference kind: keep their wording. -->

## Which features get a sheet

- Every feature that carries a business or regulatory rule gets a sheet, even a cross-cutting one.
- Technical failures that are handled the same way everywhere (service unavailable, network error, expired session) get one cross-cutting sheet, if the project has such handling.

## Where rules live

| Layer | Where to look |
|---|---|
| Interface | templates and views, form definitions, validators, route guards |
| Command line | argument parsers, option validation, help texts |
| API | handlers, middleware, request schemas |
| Domain | services, entities, policies |
| Data | constraints, migrations, triggers |
| Scheduled work | job definitions, queues, cron entries |
| Configuration | defaults, feature flags, environment variables |
| Messages | translation files, error catalogues |

A rule often lives in more than one layer, and the layers may disagree. The sheet says what the user gets; the disagreement is an anomaly.

## The sheet

Written for product and business readers, in the documentation language: no code, no SQL, no implementation jargon. Six sections, in this order, titles translated:

1. **What it does.** 2 to 5 sentences: the behaviour and the rules it guarantees.
2. **How it works.** The journey from end to end, then the Rights and Thresholds tables when the feature has such rules.
3. **Data and life cycles.** The business entities and their states.
4. **Interactions with the rest of the system.**
5. **Business error cases.** A table: the case, the rule not met, what the user actually sees. Box cases in a table of the same shape, inside the box.
6. **User entry points.**

Rules:

- **Fidelity.** State only what the code confirms. Mark a deduction you cannot verify as a deduction.
- **Rules at the interface.** They are part of the behaviour: a disabled button, a required field, a limit, a block shown under a condition, an option refused. Read the screens, commands and handlers, not only the services. Each sits where the rule it enforces sits (see "Where an item goes").
- **Messages.** Cite a message only if it is really shown: its condition can be true and its text exists. A failure that shows nothing is written as such and marked as an anomaly: one line in the sheet, the mechanism in the anomalies file.
- **Intent.** A "why", or who uses the feature, needs a named source (README, specification, ticket, commit message). Without one, it becomes an open question.
- **Level of detail.** See "Where an item goes" below. Not character-level input patterns, technical field names, internal delays, or cases that need data the application cannot produce itself: the box is not a place for them either.
- **Error cases.** Section 5 lists what a user meets through their own input or action in normal use. Generic technical failures (service unavailable, network error, expired session) stay out, unless the feature handles them in a way of its own. An anomaly the user can see takes one line, without code references. Section 5 lists the refusals of what is not a box item; the refusals of box items are box items.
- **Diagrams.** Text carries the rules; Mermaid diagrams carry flow, data and states. Draw a diagram only where it shows something: no state diagram for an object without states. Every diagram has a bold title line just above it. None inside a box.
- A section with nothing to say says so in one line.
- Wrap a placeholder in angle brackets in backticks (`` `<name>` ``), or it vanishes when rendered.

### Where an item goes

<!-- This test is also in page-spec.md, "Level of detail". Keep both in step. -->

One test per rule, read in the code: what does the check look at? Take the first that fits.

| The check looks at | The item goes | 
|---|---|
| 1. Who is acting (a role, an access right) | the **Rights** table, in "How it works" |
| 2. The state of the thing (closed, locked, already approved) | "Data and life cycles" |
| 3. A quantity (an amount, a count, a duration, a size) compared with a limit at which what happens next changes: another step, another result, another requirement (an approval threshold, a tier limit) | the **Thresholds** table, in "How it works" |
| 4. Only what was typed or given in this action, to refuse it for its size, its format, or its combination with the other inputs of the same action | the **box** |
| 5. Anything else (an input the action cannot proceed without, stored data, a configuration setting, an optional input that changes the journey) | the text of the section it belongs to |

How the test applies:

- **The test is per rule, not per screen element.** A disabled button, a block shown under a condition, a required field, a refused option: each sits where the rule it enforces sits. A button that enforces several rules does not move them.
- **The value typed changes nothing.** A value refused because of who is acting is a right; because of the state, a state; for its size or format alone, a box item.
- **An error case and a message sit with the rule they belong to.** Section 5 keeps the refusals of everything that is not a box item, with what the user sees; the refusals of box items are box items.

Also box items, outside the test. "Box item" means row 4 and these three, everywhere in this skill:

- the full list of fields and options;
- what is shown by default when nothing is asked: a page size, a sort order;
- a clash that exists only because two actions overlapped (the record changed since it was opened), as a rule and as an error case. A lasting state, even set by someone else, is row 2.

Always in the visible text, whatever rule it belongs to: an anomaly the user can see (a failure that shows nothing, a rule announced with no effect). It keeps its one line, and its absence from the sheet stays a defect.

When you hesitate between the box and the visible text, pick the visible text.

The Critic does not ask for a box item that is missing: writing the ones you find is your job alone.

### The tables

In "How it works", after the journey and before the box. Each has a bold label on its own line, translated, and exists only when the feature has such a rule: no empty table, no "none" line.

```markdown
**Rights**

| Who | May | Condition |
|---|---|---|
| Any member | create an order | |
| An administrator | make an order public | |

**Thresholds**

| Threshold | What changes |
|---|---|
| Amount above 10 000 | the order waits for an approval, and a justification is required |
```

- The tables say the rule. Section 5 says what the user sees when it is broken.
- The journey may name a threshold in one clause where it changes the path; the table carries the rest.
- A bold label, not a heading: the outline stays six sections.

### The box

```markdown
<details markdown="1">
<summary>Details</summary>

- The reference accepts at most 40 characters.

</details>
```

- At most one box per section, at its end; none when there is nothing for it. Section 1 never has one.
- The box opens with `<details markdown="1">`, exactly. Sites built on Python-Markdown (MkDocs, Zensical) render the Markdown inside the block only with that attribute; other renderers ignore it.
- Four blank lines, all required: one before the opening tag, one after the summary line, one before `</details>`, one after `</details>` (not needed at the end of the file). Without them the Markdown inside may not render, a table may swallow a tag, or the next `##` heading shows as raw text.
- The summary is the one word "Details", translated, the same in every section.
- A box holds text, lists and tables. No Mermaid diagram and no Markdown heading. To group items, use a bold label on its own line.
- In section 5, box cases go in a table of the same shape as the main one, inside the box.
- A section with only box items says so in one line, then holds the box.
- The box is part of the sheet: every rule above applies inside it.

## Fixing

When you fix a sheet, do not let it turn into a bug report: the "Error cases" rule of "The sheet" applies to every round. An item you add goes where "Where an item goes" puts it. If a review asks for a box item that is missing, check it in the code and put it in the box: another round runs anyway.

## Before a new loop

- A sheet that goes through the loop again, named as argument or unapproved, is first put in the form of "The sheet" (tables, box), before round 1: the Critic will not ask for it. Not when the same round is run again after a failed pass: the sheet is not touched then.

## The plan

```markdown
# Sheet plan: <feature>

## Entry points
- ...

## Source areas
- path/to/area

## Decision Log
```

If the file exists, refresh the first two sections and keep `## Decision Log` as it is: it holds the findings already rejected, with their reasons.

## The map

Write `docs/functional/README.md` in the documentation language: an overview, the modules with links to their sheets, a diagram of the interactions between modules, a glossary of the business terms.

## Open questions

`docs/functional/open-questions.md` lists, for the business, what the code cannot tell. When a sheet is approved, write under `## <module> / <feature>` its passages marked as deductions and the "why" questions that found no source, as questions. It is written after approval and is not reviewed.
