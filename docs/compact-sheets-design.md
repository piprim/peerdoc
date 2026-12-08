# Compact sheets: rule tables and a collapsed box — design

Date: 2026-12-08. Status: approved by the user on 2026-12-08, after six external reviews. Size: small change.

## Intent

Sheets are too long to read: every rule and detail sits in the running text, and the review loop only makes sheets grow (a missing rule is a defect, extra text never is). The text must carry the journey; rights and thresholds go in tables; minor details go in a collapsed box.

## Goals

- "How it works" tells the journey, not every rule.
- Rights and thresholds are read in a table; states stay in "Data and life cycles".
- Minor details go in one collapsed box at the end of the section they belong to.
- The Critic stops pushing sheets to grow.

## Non-goals

- The six-section outline: unchanged. No new section.
- The map (`docs/functional/README.md`) and `map-spec.md`: unchanged.
- A length limit in lines or words.
- Bulk-rewriting existing sheets: one gets the new form when it is next sent through the loop.
- A Critic-enforced guarantee that the box is complete (see "The trade-off").

## Anti-goals

- A rule that decides what happens, lost because it was judged minor.
- More review rounds spent arguing over where an item sits.
- Empty tables or sections added to a feature that has no rights and no thresholds.

## Approaches

For the minor details:

- **A. Collapsed box (picked by the user).** Reading is short and the detail stays one click away. The Critic still checks the box, so review cost stays about the same.
- **B. Drop minor details.** Shortest and cheapest, but a wrong call on "minor" loses a real rule silently.
- **C. A details page per sheet.** Dropped: the loop reviews one file at a time, and links are not checked.

For where a rule goes (the earlier line, a four-row table with six points, drew a blocking finding in each of four reviews):

- **Tables inside the existing sections (picked by the user).** Rights and thresholds in two tables in "How it works", only when the feature has any.
- **Two new sections, "Rights" and "Thresholds".** The user's first idea. Dropped: empty in most sheets of a tool or a library, and it breaks the outline of every existing sheet.

## Where an item goes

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

Also box items, outside the test. "Box item" means row 4 and these three, everywhere in this document:

- the full list of fields and options;
- what is shown by default when nothing is asked: a page size, a sort order;
- a clash that exists only because two actions overlapped (the record changed since it was opened), as a rule and as an error case. A lasting state, even set by someone else, is row 2.

Always in the visible text, whatever rule it belongs to: an anomaly the user can see (a failure that shows nothing, a rule announced with no effect). It keeps its one line, and its absence from the sheet stays a defect.

What stays out of the sheet today stays out (character-level patterns, technical field names, internal delays, impossible cases): the box is not a place for them.

When the Builder hesitates between the box and the visible text, it picks the visible text.

## The tables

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

## The box

```markdown
<details>
<summary>Details</summary>

- The reference accepts at most 40 characters.

</details>
```

My calls:

- At most one box per section, at its end; none when there is nothing for it. Section 1 ("What it does") never has one.
- Four blank lines, all required: one before `<details>`, one after the summary line, one before `</details>`, one after `</details>` (not needed at the end of the file). Without them the Markdown inside may not render, a table may swallow a tag, or the next `##` heading shows as raw text.
- The summary is the one word "Details", translated, the same in every section.
- A box holds text, lists and tables. No Mermaid diagram (it can come out empty or clipped in a closed box) and no Markdown heading (the site would list it in the table of contents). To group items, use a bold label on its own line.
- In section 5, box cases go in a table of the same shape as the main one, inside the box.
- A section with only box items says so in one line, then holds the box.
- The box is part of the sheet: every rule of the sheet applies inside it (fidelity, messages, intent, no secret, no jargon).

## The Critic (`sheet-spec.md`)

- **Fidelity** covers the tables and the box: a false statement there is blocking.
- **Completeness**: every item that is not a box item, with its error case and its message, and every visible anomaly, must appear somewhere in the sheet. A box item absent from the sheet, its message and its error case included, is not a defect under any requirement, and the Critic says nothing about it. One exception: a failure that shows nothing is a visible anomaly, and its absence is a defect.
- **Placement** is never blocking, in any direction: an item in the text when it belongs in a table or in the box, or the reverse, is a style remark. Written in "Level of detail" and repeated in "Review", not left to requirement 6 alone.
- **Requirement 2** (screens and entry points) no longer says its five entries "are business rules". It opens with: "Rules enforced at the interface are part of the behaviour: read them in the screens, commands and handlers, not only in the services. Each sits where the rule it enforces sits (see 'Level of detail')." The five examples stay (a disabled button, a required field, a limit, a block shown under a condition, an option refused).
- **Requirement 3** (messages) gets one clause: a message that belongs only to a box item is not expected; when it is cited, the requirement applies in full.
- **Requirement 4** says "an item that is not a box item, with its error case and its message, or a visible anomaly" where it said "a business rule or an error case".
- **Error cases**: section 5 lists the refusals of what is not a box item. The refusals of box items are box items.
- **Level of detail** replaces its flat list with the test, in full: the five-row table, the three points on how it applies, and the three other box items.
- **Form** (requirement 6): the two tables and their place, the box rules above. Requirement 6 applies inside the box too. Never blocking, like the rest of it.
- **Review** (the closing rule): requirements 1 to 5 are substantive. A gap on requirement 6 alone, or the placement of an item, is a style remark and does not justify `CHANGES_REQUIRED`. An absent box item is not a defect and is not reported. This overrides the general review criteria the Critic was given.

## The trade-off

Keeping minor details in the box is a rule for the Builder only. The Critic does not ask for them, on purpose: that is what stops the growth. The cost: a detail the Builder leaves out is not caught, and leaving one out is safer for the Builder than writing it (a false detail blocks, a missing one does not). Accepted, because every right, state and threshold, and everything of row 5 but the three named box items, stays checked.

A business limit that only refuses an input ("at most 5 lines per order") is a box item by the test. The user's first line already called exact limits minor; the Builder may still keep one in the visible text.

## The Builder (`SKILL.md`)

- "The sheet": the test (the table, how it applies, the three other box items), the two tables, the box rules, and one short example.
- A sheet sent through the loop again (its path given, or an existing unapproved sheet: "Running it again") is put in the new form before round 1 of that fresh loop: the Critic will not ask for it. Not when the same round is run again after a failed pass: the sheet is not touched then.
- When fixing after a review, an added item goes where the test puts it (next to the existing "not a bug report" reminder). If the review asks for an absent box item: check it in the code and put it in the box. Another round runs anyway.

## Files

- `skills/functional-doc/SKILL.md`: "The sheet" (the "Rules at the interface", "Level of detail", "Error cases" and "Diagrams" bullets, the tables, the box), the loop's fix reminder, "Running it again".
- `skills/functional-doc/sheet-spec.md`: the head of "Requirements" (the tables and the box are part of the sheet: requirements 1 to 5 and the no-secret rule apply inside them; this must not sit in requirement 6, which never blocks), requirements 2, 3, 4 and 6, "Level of detail", "Error cases", "Review".
- Both files carry the test in full: the Critic reads only `sheet-spec.md`, the Builder only `SKILL.md`. Each gets a one-line comment saying the other must be kept in step.
- `docs/design.md`: a short summary in "Sheet template" and "Sheet spec template", with a link to this document. The test is not copied a third time.

## Check before done

The site renders plain Markdown, not MDX (`format: 'md'`). Build it with one test sheet, and open the built page in a browser. Confirm:

- the two tables under their bold labels render in "How it works";
- the box is closed by default, and a list, a table and a bold label inside it render;
- the section 5 layout renders whole: main table, then a box holding a second table, then the next `##` heading shown as a heading and listed in the table of contents; nothing from inside a box is listed there;
- a relative link to another sheet inside the box works, and a broken one still fails the build;
- a placeholder in backticks (`` `<name>` ``) and a bare `<` or `{` inside the box show as text;
- a box right after a list, a box that ends the file with no blank line after `</details>`, and a summary with a non-ASCII word ("Détails") all render.

After editing `sheet-spec.md`, `grep -o '{{[^}]*}}' skills/functional-doc/sheet-spec.md | sort -u` prints only `{{FEATURE}}`, `{{LANGUAGE}}` and `{{SHEET_PATH}}`.

The results go in `docs/verification-report.md`. If a render check fails, come back to the user before changing the site configuration.

Left to the user: the same file seen on GitHub, once it is pushed. The builder does not push.

Not checked here: that the Critic really stops asking for box items. That is seen on the next real run; a pass costs minutes and sends code to an outside service.

## Left to the builder

Exact wording of the rules, adapted to each file ("everywhere in this document" becomes "below" or "in this specification"). In `sheet-spec.md`, "Level of detail" keeps its "Not expected" list and its "Links to other sheets are not checked" line. Whether `README.md` needs a line about the tables and the box.
