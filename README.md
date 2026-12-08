# peerdoc

A Claude Code plugin that writes functional (business) documentation of the project you are in, for product teams. Every sheet is checked against the code by an independent, read-only model through [peerloop](https://github.com/piprim/peerloop), and fixed until that Critic approves it.

An example of the result: [the functional documentation of peerloop](https://piprim.github.io/peerloop/), ten sheets written and checked with peerdoc.

## What "approved" means

One independent reader compared the sheet with the code and found nothing left to fix. It does not mean the sheet is free of errors: the Critic does not find the same things on every pass. Treat the documentation as carefully reviewed, not as proven.

## Requirements

- A git repository with at least one commit, a clean working tree, and a configured author identity (`user.name`, `user.email`): the skill commits on its own branch.
- The **peerloop CLI on `PATH`** (`command -v peerloop`). Installing the peerloop plugin in Claude Code is not enough: it does not put the command on `PATH`.
- `agy` (Antigravity), installed and authenticated: it is the Critic.
- `critic.withRoborev` off in peerloop's configuration. With it on, peerloop's code gate is a general code review that checks nothing against the documentation. If it is on in your user configuration, turn it off for the project alone with a committed `.peerloop.json` at its root: `{ "critic": { "withRoborev": false } }`.
- Node and network access, for the site only. Without them you still get the Markdown.

> **The Critic sends the code it reads to an outside service.** Do not run peerdoc on code you may not share with it.

## Install

The repository is its own single-plugin marketplace. In Claude Code:

```
/plugin marketplace add piprim/peerdoc
/plugin install peerdoc@peerdoc
```

## Use

```
/peerdoc:functional-doc [language] [module or feature] [sheet path]
```

All arguments are optional:

- **language**: the language to write the documentation in (asked once if omitted; later runs keep the language of the existing sheets);
- **module or feature**: limits the run to it;
- **sheet path**: sends that existing sheet through the review loop again.

The skill lists the sheets it intends to write and waits for your agreement before it starts. It works on a branch of its own, `peerdoc/functional-doc`, commits there, and never merges or pushes.

## What it produces

| Path | For | Content |
|---|---|---|
| `docs/functional/README.md` | everyone | map of the system: overview, modules, interactions, glossary |
| `docs/functional/<module>/<feature>.md` | product and business | one sheet per feature |
| `docs/functional/open-questions.md` | the business | what the code cannot tell: intent, the "why" |
| `docs/functional-anomalies.md` | developers | defects found in the code on the way, with `path:line` evidence |
| `docs-site/` | everyone | a Docusaurus site that renders `docs/functional/` |

`docs/functional-anomalies.md` is deliberately **not** part of the site: it can hold unfixed security findings with exact code pointers. Read it before you push the branch.

To look at the site: `cd docs-site && npm run start`.

To publish it on GitHub Pages: copy `docs-site/github-pages.yml` to `.github/workflows/`, then choose "GitHub Actions" as the source in the repository's Pages settings. The site is rebuilt on each push to `main` or `master` that touches the documentation. peerdoc never does this for you: a Pages site is public on most plans, even when the repository is private. For another host, build with `DOCS_URL` and `DOCS_BASE_URL` set to where the site is served.

## Cost

Between 10 and 40 minutes per sheet, most of it the Critic reading the code: 6 to 15 minutes per sheet on a small command-line tool, about 40 on one feature of a web application. Two measurements, not a promise. For a long list, do one module per session: git records which sheets are done, and a later run skips them.

## Keeping it current

Paste this rule into the spec of any later change, or into your project's agent instructions:

> If this change alters behaviour described in `docs/functional/`, update the affected sheet in the same change.

With peerloop's ordinary code gate, the Critic then checks the sheet against the diff. This only holds while `critic.withRoborev` is off.

## License

MIT
