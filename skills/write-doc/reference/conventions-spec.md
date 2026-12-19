# Conventions page review

<!-- Maintainer note, not part of the specification: what the page may hold is also in reference/page-rules.md, "The conventions page". Keep both in step. -->

This specification is for the review of the conventions page of a technical reference: `docs/reference/conventions.md`. It holds what many elements of the project's public surface share, so that their pages do not repeat it. It is written in {{LANGUAGE}}, for developers who write clients of that surface. It must cover these kinds of surface: {{SURFACE_KINDS}}.

## Scope

- The file under review is `docs/reference/conventions.md`, together with the entries under the heading `## conventions` in `docs/reference-anomalies.md`, if that file exists. The heading may end with ` (unverified)`.
- `docs/reference-anomalies.md` does not exist before a first anomaly is found. Its absence, or the absence of a section for this page, is not a defect.
- Read both files in full from the working tree. The snapshot may hold only a diff of them, or nothing at all.
- Ignore every other file in the snapshot. The other pages are not under review.
- The plan file lists the kinds of surface and the source areas of the shared code: middleware, error mappers, shared option parsers, shared error types. Read the code there, and any other repository file you need.
- Line 2 of the page is `<!-- peerdoc:reference -->`. It is expected and is not under review. So is a line `<!-- peerdoc:not-approved -->` on line 3 and the sentence in italics under the title that goes with it.

What the page may hold, per kind of surface: for a server (HTTP, gRPC, GraphQL, sockets), authentication, the error envelope, pagination, rate limits, versioning, content types, the base path; for a command-line tool, global options, where the configuration is looked up, exit codes common to all commands, output conventions; for a library, shared error types, cancellation and timeouts, safety for concurrent use.

## Blocking criteria

1. **Fidelity.** A convention the shared code does not implement as stated: a header, a status, a field of the error envelope, a default or a limit of pagination, an exit code. A deduction that cannot be verified in the code must be marked as a deduction.
2. **Coverage.** A kind of surface of {{SURFACE_KINDS}} that has shared behaviour in the code and that the page does not cover.
3. **Secrets and deployment wiring.** A copied secret value (key, token, password). And, for a service: the address of a data store, an internal host, the name of a variable that holds one of its secrets. The page may be published. What the caller sets is not concerned.
4. **Intent.** A "why", or a statement about who uses the surface, must name its source (README, specification, ticket, commit message). Without a source it does not belong on the page.
5. **Anomalies file.** Each entry under `## conventions` is real and carries `path:line` evidence.

## Never blocking

- An element that departs from a convention. The page states rules as general and does not list the exceptions: an exception is checked on the element's own page.
- A description of how the code works inside, the order of sections, wording. These are remarks.
- Links to other pages are not checked.
- The anomalies file is not meant to be exhaustive. A code defect that the caller cannot see and that is not listed (dead code, a missing test, a code smell) is a remark, never a reason for `CHANGES_REQUIRED`. This overrides the general review criteria you were given.

## Review

Check the statements of the page one by one against the code. For each defect, quote the page and give `path:line` evidence from the code.

Criteria 1 to 5 are substantive. Everything else is a remark and does not justify `CHANGES_REQUIRED`. This overrides the general review criteria you were given.
