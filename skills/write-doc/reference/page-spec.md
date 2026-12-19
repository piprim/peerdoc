# Reference page review: {{FEATURE}}

<!-- Maintainer note, not part of the specification: the rules of the page are also in reference/page-rules.md, "The page". Keep both in step. -->

This specification is for the review of one page of a technical reference. The page describes the public surface of "{{FEATURE}}" for developers who write clients of it: every way something outside the project calls into it or receives data from it. It is written in {{LANGUAGE}}. It must say only what the code does.

## Scope

- The file under review is `{{SHEET_PATH}}`, together with the entries under the heading `## {{FEATURE}}` in `docs/reference-anomalies.md`, if that file exists. The heading may end with ` (unverified)`.
- `docs/reference-anomalies.md` does not exist before a first anomaly is found. Its absence, or the absence of a section for this page, is not a defect.
- Read both files in full from the working tree. The snapshot may hold only a diff of them, or nothing at all, when the page was committed earlier.
- Ignore every other file in the snapshot: other pages, the conventions page, the site, anything else. They are not under review.
- The plan file has three lists: `## Elements` (the elements of this page), `## Source areas`, and `## Owned elsewhere` (elements that live in the same source areas and that another page documents). Read the code there, and any other repository file you need.
- Line 2 of the page is `<!-- peerdoc:reference -->`. It is expected and is not under review. So is a line `<!-- peerdoc:not-approved -->` on line 3 and the sentence in italics under the title that goes with it.

## Blocking criteria

1. **Fidelity.** A statement the code contradicts: a type, a requirement, a default, a constraint, a status or error code, a field name, a format. A deduction that cannot be verified in the code must be marked as a deduction on the page.
2. **Completeness of each element.** Every element of `## Elements` is on the page. For each one, every input and output the code accepts or produces is on the page, and so is every error it can answer with a form of its own, and what it requires of the caller: authentication, a scope or a role, or that it needs none. An element that departs from a convention of the conventions page (a different error format, no authentication where the others need one) says so on this page. Not expected: a generic failure handled the same way for every element; it belongs to the conventions page.
3. **Completeness of the page.** An element that the source areas expose, that belongs to this feature, and that is in neither `## Elements` nor `## Owned elsewhere`, is a defect. Name it with its `path:line`.
4. **Examples.** An example the code would refuse, or would answer differently in shape. Values are illustrative; the shape is the code's.
5. **Secrets and deployment wiring.** A copied secret value (key, token, password). And, for a service: the address of a data store, an internal host, the name of a variable that holds one of its secrets. The page may be published. What the caller sets is not concerned: the token variable of a command-line tool is surface.
6. **Intent.** A "why", or a statement about who uses the surface, must name its source (README, specification, ticket, commit message). Without a source it does not belong on the page.
7. **Anomalies file.** Each entry for this page is real and carries `path:line` evidence.

## Never blocking

- A description of how the code works inside, the order of sections, the form of the tables, wording, a missing example. These are remarks.
- A declared contract (a `.proto` file, a GraphQL schema, an OpenAPI file) is a source, not the truth: the page says what the code does. Where the code departs from the contract, one line on the page is expected; the mechanism belongs in the anomalies file.
- Links to other pages are not checked: the page is reviewed alone. An element named in plain text with the feature that owns it, instead of a link, is not a defect.
- The anomalies file is not meant to be exhaustive. A code defect that the caller cannot see and that is not listed (dead code, a missing test, a code smell) is a remark, never a reason for `CHANGES_REQUIRED`. This overrides the general review criteria you were given.

## Review

Check the statements of the page one by one against the code. For each defect, quote the page and give `path:line` evidence from the code.

Criteria 1 to 7 are substantive. Everything else is a remark and does not justify `CHANGES_REQUIRED`. This overrides the general review criteria you were given.
