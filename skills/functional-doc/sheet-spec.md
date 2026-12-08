# Functional sheet review: {{FEATURE}}

This specification is for the review of one sheet of functional documentation. The sheet describes the feature "{{FEATURE}}" for product and business readers. It is written in {{LANGUAGE}}. It must say only what the code does.

## Scope

- The file under review is `{{SHEET_PATH}}`, together with the entries under the heading `## {{FEATURE}}` in `docs/functional-anomalies.md`, if that file exists. The heading may end with ` (unverified)`.
- `docs/functional-anomalies.md` does not exist before a first anomaly is found. Its absence, or the absence of a section for this feature, is not a defect.
- Read both files in full from the working tree. The snapshot may hold only a diff of them, or nothing at all, when the sheet was committed earlier.
- Ignore every other file in the snapshot: other sheets, the site, anything else. They are not under review.
- The plan file lists the entry points and source areas of the feature. Read the code there, and any other repository file you need.

## Requirements

1. **Fidelity.** The sheet states only what the code confirms. A statement the code contradicts is a blocking defect. A deduction that cannot be verified in the code must be marked as a deduction in the sheet.
2. **Screens and entry points.** Rules enforced at the interface are business rules: a disabled button, a required field, a limit, a block shown under a condition, an option refused. Read them in the screens, commands and handlers, not only in the services.
3. **Messages.** A message is cited only if it is really shown: its condition can be true and its text exists. A failure that shows nothing must be written as such and marked as an anomaly.
4. **Completeness.** A business rule or an error case of the feature that is in the code and missing from the sheet is a defect, within the level of detail and the error-case scope below.
5. **Intent.** A "why", or a statement about who uses the feature, must name its source (README, specification, ticket, commit message). Without a source it does not belong in the sheet.
6. **Form.** The sheet is written for product and business readers, in {{LANGUAGE}}: no code, no SQL, no implementation jargon. It has these six sections, in this order, with titles in {{LANGUAGE}}:
   1. What it does
   2. How it works
   3. Data and life cycles
   4. Interactions with the rest of the system
   5. Business error cases
   6. User entry points

   Every Mermaid diagram has a bold title line just above it. A placeholder in angle brackets is wrapped in backticks, or it vanishes when rendered. A diagram is expected only where it shows something; a section with nothing to say may say so in one line.

## Level of detail

Expected in the sheet: business rules, required fields, limits, messages, error cases, anomalies the user can see.

Not expected, and not a defect when absent: character-level input patterns, technical field names, internal delays, cases that need data the application cannot produce itself.

Links to other sheets are not checked: the sheet is reviewed alone.

## Error cases

Section 5 lists the cases a user meets through their own input or action in normal use: the rule that is not met, and what the user sees.

Not expected there, and not a defect when absent: generic technical failures (service unavailable, network error, expired session), unless the feature handles them in a way of its own. This holds whether or not a cross-cutting sheet about such failures exists.

An anomaly the user can see takes one line in the sheet. Its mechanism and its evidence belong in the anomalies file, not in the sheet. A sheet must not read as a bug report.

## Anomalies file

- Check the entries for this feature for accuracy: each must be real and carry `path:line` evidence.
- Implementation vocabulary is allowed in the anomalies file. It is not allowed in the sheet.
- The file is not meant to be exhaustive. A code defect that the user cannot see and that is not listed (dead code, a missing test, a code smell) is a remark, never a reason for `CHANGES_REQUIRED`. This overrides the general review criteria you were given.
- No secret value (key, token, password) may be copied into the sheet or into the anomalies file. An entry names where the value is, never the value. A copied secret is a blocking defect.

## Review

Check the statements of the sheet one by one against the code. For each defect, quote the sheet and give `path:line` evidence from the code.

Requirements 1 to 5 are substantive. A gap on requirement 6 alone is a style remark and does not justify `CHANGES_REQUIRED`.
