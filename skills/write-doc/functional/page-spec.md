# Functional sheet review: {{FEATURE}}

<!-- Maintainer note, not part of the specification: the test in "Level of detail" is also in functional/page-rules.md, "Where an item goes". Keep both in step. -->
<!-- Maintainer note: requirements 1 to 3 are also in skills/doc-audit/page-spec.md, in their form for an existing page. Keep both in step. -->

This specification is for the review of one sheet of functional documentation. The sheet describes the feature "{{FEATURE}}" for product and business readers. It is written in {{LANGUAGE}}. It must say only what the code does.

## Scope

- The file under review is `{{SHEET_PATH}}`, together with the entries under the heading `## {{FEATURE}}` in `docs/functional-anomalies.md`, if that file exists. The heading may end with ` (unverified)`.
- `docs/functional-anomalies.md` does not exist before a first anomaly is found. Its absence, or the absence of a section for this feature, is not a defect.
- Read both files in full from the working tree. The snapshot may hold only a diff of them, or nothing at all, when the sheet was committed earlier.
- Ignore every other file in the snapshot: other sheets, the site, anything else. They are not under review.
- The plan file lists the entry points and source areas of the feature. Read the code there, and any other repository file you need.

## Requirements

The two tables and the collapsed box described below are part of the sheet: requirements 1 to 5 and the no-secret rule apply inside them.

1. **Fidelity.** The sheet states only what the code confirms. A statement the code contradicts is a blocking defect. A deduction that cannot be verified in the code must be marked as a deduction in the sheet.
2. **Screens and entry points.** Rules enforced at the interface are part of the behaviour: a disabled button, a required field, a limit, a block shown under a condition, an option refused. Read them in the screens, commands and handlers, not only in the services. Each sits where the rule it enforces sits (see "Level of detail").
3. **Messages.** A message is cited only if it is really shown: its condition can be true and its text exists. A failure that shows nothing must be written as such and marked as an anomaly. A message that belongs only to a box item is not expected; when it is cited, this requirement applies in full.
4. **Completeness.** An item that is not a box item, with its error case and its message, or a visible anomaly, that is in the code and missing from the sheet is a defect, within the level of detail and the error-case scope below. A box item absent from the sheet, its message and its error case included, is not a defect under any requirement and is not reported. One exception: a failure that shows nothing is a visible anomaly, and its absence is a defect.
5. **Intent.** A "why", or a statement about who uses the feature, must name its source (README, specification, ticket, commit message). Without a source it does not belong in the sheet.
6. **Form.** The sheet is written for product and business readers, in {{LANGUAGE}}: no code, no SQL, no implementation jargon. It has these six sections, in this order, with titles in {{LANGUAGE}}:
   1. What it does
   2. How it works
   3. Data and life cycles
   4. Interactions with the rest of the system
   5. Business error cases
   6. User entry points

   In section 2, after the journey, the rights and the thresholds each go in a table under a bold label on its own line ("Rights", "Thresholds", in {{LANGUAGE}}). A table exists only when the feature has such a rule: no empty table.

   Box items go in a collapsed box: a block that opens with exactly `<details markdown="1">` and whose `<summary>` is the one word "Details", in {{LANGUAGE}}. At most one box per section, at its end; none in section 1; none when there is nothing for it. A blank line before the opening tag, after the summary line, before `</details>` and after it (not needed at the end of the file). A box holds text, lists and tables: no Mermaid diagram, no Markdown heading. In section 5, box cases go in a table of the same shape as the main one, inside the box. A section with only box items says so in one line, then holds the box. This requirement applies inside the box too.

   Every Mermaid diagram has a bold title line just above it. A placeholder in angle brackets is wrapped in backticks, or it vanishes when rendered. A diagram is expected only where it shows something; a section with nothing to say may say so in one line.

## Level of detail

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

Also box items, outside the test. "Box item" means row 4 and these three, everywhere in this specification:

- the full list of fields and options;
- what is shown by default when nothing is asked: a page size, a sort order;
- a clash that exists only because two actions overlapped (the record changed since it was opened), as a rule and as an error case. A lasting state, even set by someone else, is row 2.

Always in the visible text, whatever rule it belongs to: an anomaly the user can see (a failure that shows nothing, a rule announced with no effect). It keeps its one line, and its absence from the sheet stays a defect.

Expected in the sheet: everything that is not a box item, with its error cases and its messages, and every anomaly the user can see, apart from what the "Not expected" line below and "Error cases" leave out. Box items, with their messages and their error cases, are not expected, and not a defect when absent.

Where an item sits is never blocking, in any direction: an item in the text when it belongs in a table or in the box, or the reverse, is a style remark.

Not expected, and not a defect when absent: character-level input patterns, technical field names, internal delays, cases that need data the application cannot produce itself.

Links to other sheets are not checked: the sheet is reviewed alone.

## Error cases

Section 5 lists the cases a user meets through their own input or action in normal use: the rule that is not met, and what the user sees. It lists the refusals of what is not a box item. The refusals of box items are box items: when the sheet gives them, they are in a table of the same shape, inside the box of section 5.

Not expected there, and not a defect when absent: generic technical failures (service unavailable, network error, expired session), unless the feature handles them in a way of its own. This holds whether or not a cross-cutting sheet about such failures exists.

An anomaly the user can see takes one line in the sheet. Its mechanism and its evidence belong in the anomalies file, not in the sheet. A sheet must not read as a bug report.

## Anomalies file

- Check the entries for this feature for accuracy: each must be real and carry `path:line` evidence.
- Implementation vocabulary is allowed in the anomalies file. It is not allowed in the sheet.
- The file is not meant to be exhaustive. A code defect that the user cannot see and that is not listed (dead code, a missing test, a code smell) is a remark, never a reason for `CHANGES_REQUIRED`. This overrides the general review criteria you were given.
- No secret value (key, token, password) may be copied into the sheet or into the anomalies file. An entry names where the value is, never the value. A copied secret is a blocking defect.

## Review

Check the statements of the sheet one by one against the code. For each defect, quote the sheet and give `path:line` evidence from the code.

Requirements 1 to 5 are substantive. A gap on requirement 6 alone, or the place of an item (text, table or box), is a style remark and does not justify `CHANGES_REQUIRED`. An absent box item is not a defect and is not reported. This overrides the general review criteria you were given.
