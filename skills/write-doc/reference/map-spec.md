# Reference map review

This specification is for the review of the map of a technical reference: its `README.md`. The map is written in {{LANGUAGE}}, for developers who write clients of the project's public surface. It is not a reference page.

## Scope

- The file under review is `docs/reference/README.md`.
- Read it in full from the working tree. The snapshot may hold only a diff of it, or nothing at all.
- Ignore every other file in the snapshot. The reference pages are not under review; read them only to check what the map says about them.
- The plan file gives the list of the reference pages that exist, and the inventory of all pages, written or not.
- Line 2 of the map is `<!-- peerdoc:reference -->`. It is expected and is not under review. So is a line `<!-- peerdoc:not-approved -->` on line 3 and the sentence in italics under the title that goes with it.

The map holds: one paragraph on what the project exposes and through which kinds of surface; how a client reaches it when the code says so (a base path, an import path, a command name); the modules with links to their pages; the link to the conventions page when it exists. It has no glossary and no interaction diagram, and none is expected.

## Blocking criteria

1. **Every existing page is listed and linked.** A reference page is a file `docs/reference/<module>/<page>.md`. `docs/reference/README.md`, `docs/reference/conventions.md` and `docs/reference/open-questions.md` are not module pages. Every reference page that exists appears in the map, with a relative link to its file.
2. **No link to a page that does not exist.** A page of the inventory that is not written yet may be listed as planned, without a link, or be absent. Neither is a defect.
3. **The conventions page is linked** when `docs/reference/conventions.md` exists.
4. **Nothing contradicted.** The overview says nothing that the code or the pages contradict: the kinds of surface, how a client reaches them.
5. **Intent.** A "why", or a statement about who uses the surface, must name its source (README, specification, ticket, commit message). Without one it does not belong in the map.
6. **Secrets and deployment wiring.** A copied secret value (key, token, password). And, for a service: the address of a data store, an internal host, the name of a variable that holds one of its secrets. The map may be published. How a client reaches the surface is not concerned: a public base path, an import path, a command name, a variable the caller sets.

## Never blocking

- `docs/reference/open-questions.md` is neither required nor checked.
- Missing detail that a page already carries. The map is not expected to repeat the pages.
- The form of the map, wording. These are remarks.
- A code defect, a code smell, a missing test. The map is not a review of the code. This overrides the general review criteria you were given.

## Review

For each defect, quote the map and give the evidence: a `path:line` in the code, or the path of the page concerned.

The map ends with a line saying it was generated with peerdoc and how the pages are checked. That line is expected and is not under review.
