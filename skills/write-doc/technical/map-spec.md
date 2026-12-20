# Technical map review

This specification is for the review of the map of a technical documentation: its `README.md`. The map is written in {{LANGUAGE}}, for the developers who work inside the project. It is not a page of a topic.

## Scope

- The file under review is `docs/technical/README.md`.
- Read it in full from the working tree. The snapshot may hold only a diff of it, or nothing at all.
- Ignore every other file in the snapshot. The technical pages are not under review; read them only to check what the map says about them.
- The plan file gives the list of the technical pages that exist, and the list of all pages, written or not.
- Line 2 of the map is `<!-- peerdoc:technical -->`. It is expected and is not under review. So is a line `<!-- peerdoc:not-approved -->` on line 3 and the sentence in italics under the title that goes with it.

The map holds: one paragraph on what the project is made of (languages, main frameworks, from the manifests); the pages with links, in reading order: architecture, bootstrap, configuration, tasks. It has no glossary, and none is expected.

## Blocking criteria

1. **Every existing page is listed and linked.** A technical page is a file `docs/technical/<page>.md`. `docs/technical/README.md` and `docs/technical/open-questions.md` are not pages of a topic. Every technical page that exists appears in the map, with a relative link to its file.
2. **No link to a page that does not exist.** A page of the list that is not written yet may be listed as planned, without a link, or be absent. Neither is a defect.
3. **Nothing contradicted.** The map says nothing that the code or the pages contradict: the languages, the frameworks, what a page is about.
4. **The why.** A why is either shown by the code or attributed to a file git tracks in the repository, cited by its path, which says it. A pattern name ("hexagonal", "DDD" and the like) needs such a file too. A commit message is not a source. Without one it does not belong in the map.
5. **Secrets.** A copied secret value (key, token, password), a default of a secret key included. Names are not concerned.

## Never blocking

- `docs/technical/open-questions.md` is neither required nor checked.
- Missing detail that a page already carries. The map is not expected to repeat the pages.
- The form of the map, wording. These are remarks.
- A code defect, a code smell, a missing test. The map is not a review of the code. This overrides the general review criteria you were given.

## Review

For each defect, quote the map and give the evidence: a `path:line` in the code, or the path of the page concerned.

The map ends with a line saying it was generated with peerdoc and how the pages are checked. That line is expected and is not under review.
