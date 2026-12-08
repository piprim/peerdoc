# Functional documentation map review

This specification is for the review of the map of a set of functional documentation: its `README.md`. The map is written in {{LANGUAGE}}, for product and business readers. It is not a feature sheet.

## Scope

- The file under review is `docs/functional/README.md`.
- Read it in full from the working tree. The snapshot may hold only a diff of it, or nothing at all.
- Ignore every other file in the snapshot. The feature sheets are not under review; read them only to check what the map says about them.
- The plan file gives the list of the feature sheets that exist, and the inventory of all features, written or not.

## Blocking criteria

1. **Every existing feature sheet is listed and linked.** A feature sheet is a file `docs/functional/<module>/<feature>.md`. `docs/functional/README.md` itself and `docs/functional/open-questions.md` are not feature sheets. Every feature sheet that exists appears in the map, with a relative link to its file.
2. **No link to a sheet that does not exist.** A feature of the inventory that has no sheet yet may be listed as planned, without a link, or be absent. Neither is a defect.
3. **Nothing contradicted.** The overview, the interaction diagram and the glossary say nothing that the code or the sheets contradict.
4. **Intent and form.** A "why", or a statement about who uses the system, must name its source (README, specification, ticket, commit message); without one it does not belong in the map. The map is written in {{LANGUAGE}}, with no code, no SQL and no implementation jargon. Every Mermaid diagram has a bold title line just above it. A gap of form alone is a style remark.

## Review

For each defect, quote the map and give the evidence: a `path:line` in the code, or the path of the sheet concerned.

The map is not expected to repeat the content of the sheets. Missing detail that a sheet already carries is not a defect.

The map ends with a line saying it was generated with peerdoc and how the sheets are checked. That line is expected and is not under review.
