# peerdoc

A Claude Code plugin that writes documentation of the project you are in, of three kinds: **functional** documentation, for product and business teams; a **reference** of its public surface (HTTP API, gRPC, library, command line…), for the developers who write clients of it; and **technical** documentation (architecture, bootstrap, configuration, tasks), for the developers who work inside the project. Every sheet is checked against the code by an independent, read-only model through [peerloop](https://github.com/piprim/peerloop), and fixed until that Critic approves it.

A second skill checks pages you already wrote (a README, a documentation site) against the code, and lists where they disagree: see "Auditing existing pages".

An example of the result: [the functional documentation of peerloop](https://piprim.github.io/peerloop/), ten sheets written and checked with peerdoc.

## What "approved" means

One independent reader compared the sheet with the code and found nothing left to fix. It does not mean the sheet is free of errors: the Critic does not find the same things on every pass. Treat the documentation as carefully reviewed, not as proven.

## Requirements

- A git repository with at least one commit, a clean working tree, and a configured author identity (`user.name`, `user.email`): the skill commits on its own branch.
- The **peerloop CLI on `PATH`** (`command -v peerloop`). Installing the peerloop plugin in Claude Code is not enough: it does not put the command on `PATH`.
- `agy` (Antigravity), installed and authenticated: it is the Critic.
- `critic.withRoborev` off in peerloop's configuration. With it on, peerloop's code gate is a general code review that checks nothing against the documentation. If it is on in your user configuration, turn it off for the project alone with a committed `.peerloop.json` at its root: `{ "critic": { "withRoborev": false } }`.
- Node and network access, for the sites only. Without them you still get the Markdown.
- A reference site is meant for people outside the project, and a Pages site is public on most plans: a reference page documents only what a client can call or receive, never the deployment wiring of a service (database addresses, internal hosts, the names of the variables that hold its secrets). A technical site describes the inside of the project: its pages name internal hosts, data stores and the variables that hold secrets, never a secret value.

> **The Critic sends the code it reads to an outside service.** Do not run peerdoc on code you may not share with it. With `auto` (see "Running unattended"), nobody is asked before the code is sent: running it is the consent. The audit of existing pages sends the code its Critic reads in the same way.

## Install

The repository is its own single-plugin marketplace. In Claude Code:

```
/plugin marketplace add piprim/peerdoc
/plugin install peerdoc@peerdoc
```

## Use

```
/peerdoc:write-doc [kind] [language] [scope] [sheet path] [auto]
```

All arguments are optional:

- **kind**: `functional`, `reference` or `technical`, as a word on its own. Without it, a sheet path under `docs/functional/`, `docs/reference/` or `docs/technical/` gives the kind; otherwise it is asked, and with `auto` the run stops (`peerdoc: stopped: no kind given`). One run writes one kind;
- **language**: the language to write the documentation in (asked once if omitted; later runs keep the language of the existing sheets of the kind). Each kind keeps its own language;
- **scope**: one module or one feature, which limits the run to it; for `technical`, one topic: `architecture`, `bootstrap`, `configuration` or `tasks`;
- **sheet path**: sends that existing sheet through the review loop again;
- **auto**: the word on its own. Nobody is there: nothing is asked, and you accept in advance that the code is sent to the Critic's service. See "Running unattended". A module or feature named `auto`, `functional`, `reference` or `technical` cannot be given as a scope. Once its sheets exist, name one of them, one per run; interactively, give no scope and trim the list.

The skill lists the sheets it intends to write and waits for your agreement before it starts. After the list, it asks whether to write the sheets itself or with one subagent per sheet. If you forbid commits, it does not ask: it writes the sheets itself. It works on a branch of its own per kind, `peerdoc/functional-doc`, `peerdoc/reference-doc` or `peerdoc/technical-doc`, commits there, and never merges or pushes. A run started while another kind's branch is current stops: the new branch would carry its commits.

## Running unattended

For a script or a scheduled job. With `auto`, nothing is asked: the sheets are written by subagents, from the inventory the skill builds.

```sh
BASH_DEFAULT_TIMEOUT_MS=4200000 BASH_MAX_TIMEOUT_MS=7200000 CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 \
  claude -p "/peerdoc:write-doc functional French auto" --allowedTools "Read,Write,Edit,Bash" | tee /tmp/peerdoc.log
tail -n 1 /tmp/peerdoc.log
```

- **Be on the right branch first**: for a first run, the branch to document; afterwards, the kind's branch (`peerdoc/functional-doc`, `peerdoc/reference-doc` or `peerdoc/technical-doc`). If it exists and is not the current branch, or another kind's branch is current, the run stops: it never switches branch on its own.
- **The log is outside the repository.** A file created inside it fails the clean-tree check before the run starts.
- **The three variables are recommended, not required.** One Critic pass can last an hour, and the Critic may be called twice in one pass. 4200000 ms is 70 minutes; 7200000 ms is the longest the documentation allows.
- **`auto` is the consent to send the code out.** Nobody is asked.
- **`Bash` is allowed in full.** None of the narrower rules tried matched: the Critic command starts with a variable assignment in braces, and Claude Code refuses to match such a command against a narrow `Bash(...)` rule. So with nobody watching, the run can execute any shell command the model decides to run. By design it writes files, commits, and runs `npm install` in the site folder. Use it only on a project and a machine where that is acceptable. Starting a subagent needs no permission under `claude -p`.
- **The skill tells the agent never to run the documented project's own code, commands, scripts or tests**: it reads them. This is an instruction, not a sandbox; it held in the two measured runs. The agent may still run `git` or `node` on throwaway files under `/tmp` to check how those tools behave.
- **A refused call is not asked about**, because nobody is there. The agent may find another way, or stop.
- **With `auto`, a sheet path given without a scope limits the run to that sheet**, plus the map and the site.

The last line of the output says how it ended:

| Last line | Meaning |
|---|---|
| `peerdoc: done` | Everything this run wrote or looped was approved. |
| `peerdoc: done: <n> not approved` | The run went to its end; `<n>` sheets (the map counts) are kept unapproved, with a marker in the sheet. |
| `peerdoc: stopped: <reason>` | The run stopped and wrote nothing after that point. Before the first sheet, nothing that git shows is written, though the kind's branch may have been created. In the middle of a sheet, the map or the site, the files being written stay uncommitted (for a sheet: the sheet and the anomalies file); the reason said so in the two stops measured. |

Any other last line means the run itself died before it could finish (seen: the account's usage limit, an empty credit balance). Treat it as a failure, as for `peerdoc: stopped`, and run `git status --porcelain=v1 --untracked-files=all`. If it prints nothing, run the same command again: git records which sheets are done, and a later run skips them. If it lists files, the run ended in the middle of a sheet, the map or the site, and a new run refuses to start: discard those files first (do not commit them, even if the run's own message offers it: a committed sheet without the marker counts as approved), then run again, and that sheet is written anew.

## What it produces

**functional**, on `peerdoc/functional-doc`:

| Path | For | Content |
|---|---|---|
| `docs/functional/README.md` | everyone | map of the system: overview, modules, interactions, glossary |
| `docs/functional/<module>/<feature>.md` | product and business | one sheet per feature |
| `docs/functional/open-questions.md` | the business | what the code cannot tell: intent, the "why" |
| `docs/functional-anomalies.md` | developers | defects found in the code on the way, with `path:line` evidence |
| `docs-site/` | everyone | a Docusaurus site that renders `docs/functional/` |

**reference**, on `peerdoc/reference-doc`:

| Path | For | Content |
|---|---|---|
| `docs/reference/README.md` | client developers | map: what the project exposes, how a client reaches it, the pages by module |
| `docs/reference/conventions.md` | client developers | what many elements share (authentication, error envelope, pagination, exit codes…), when the code has any |
| `docs/reference/<module>/<page>.md` | client developers | one page per feature, or per part of a large one: each endpoint, method, function or command with its inputs, outputs, errors and an example |
| `docs/reference/open-questions.md` | the maintainers | what the code cannot tell a client: what is promised to stay stable, limits enforced outside the code |
| `docs/reference-anomalies.md` | developers | defects found in the code on the way, with `path:line` evidence |
| `docs-reference-site/` | client developers | a Docusaurus site that renders `docs/reference/` |

Every file under `docs/reference/` has `<!-- peerdoc:reference -->` on its line 2: a file there without it is yours, and the run stops rather than touch it. The reference pages follow the modules and features of the functional sheets when those exist. A reference page never holds the deployment wiring of a service: database addresses, internal hosts, the names of the variables that hold its secrets.

**technical**, on `peerdoc/technical-doc`:

| Path | For | Content |
|---|---|---|
| `docs/technical/README.md` | the project's developers | map: what the project is made of, the pages in reading order |
| `docs/technical/<page>.md` | the project's developers | one page per topic, `architecture`, `bootstrap`, `configuration`, `tasks`, when the code has matter for it; a large topic is an overview and one page per group the code gives (`tasks-release.md`) |
| `docs/technical/open-questions.md` | the maintainers | a "why" no file of the repository states, a pattern name nothing uses, a task nothing calls |
| `docs/technical-anomalies.md` | developers | defects found in the code on the way, with `path:line` evidence |
| `docs-technical-site/` | the project's developers | a Docusaurus site that renders `docs/technical/` |

Every file under `docs/technical/` has `<!-- peerdoc:technical -->` on its line 2, with the same effect. A "why" is on a technical page only when the code shows it or a tracked file states it; the steps of the bootstrap page are read in the code, not run. This documentation describes the inside of the project. A GitHub Pages site is public on most plans: publish this one only if that is acceptable.

The working files are in `.peerdoc/`, which git does not see: `.peerdoc/inventory.md` lists the functional sheets and the reference pages, `.peerdoc/technical/pages.md` the technical pages.

The anomalies files are deliberately **not** part of the sites: they can hold unfixed security findings with exact code pointers. Read them before you push the branch.

To look at a site: `cd docs-site && npm run start` (or `docs-reference-site`, `docs-technical-site`).

To publish it on GitHub Pages: copy its `github-pages.yml` to `.github/workflows/`, then choose "GitHub Actions" as the source in the repository's Pages settings. The site is rebuilt on each push to `main` or `master` that touches the documentation. peerdoc never does this for you: a Pages site is public on most plans, even when the repository is private, and that holds for the reference and technical sites too. A repository has one Pages site: every kind's site competes for it. For another host, build with `DOCS_URL` and `DOCS_BASE_URL` set to where the site is served.

## Auditing existing pages

```
/peerdoc:doc-audit <page or directory>… [auto]
```

For documentation written by hand: a README, the pages of a site. Each page is read against the code by two independent readers, a Claude subagent and the Critic. A third agent then checks every finding of theirs in the code, and sets aside those the code does not confirm, under a heading of their own with the reason. The result is one file, `docs/audit.md`, with the findings sorted by what is at stake: security first, then the user's work, then the logic of the workflow, then plain coherence between page and code. Nothing is edited: neither your pages nor the code. Each finding comes with a hint, and the fix is yours.

- **What it reports.** Where a page and the code disagree, and what a page leaves out about a command it documents. A finding quotes the page, points to the code (`path:line`), says what evidence the repository gives of which side is meant, and never decides it without that evidence.
- **What it writes.** `docs/audit.md`, which it does not commit, and working files under `.peerdoc/audit/`, which git does not see. No branch, no commit.
- **What "no finding" means.** Two independent readers found nothing. It does not mean the page is free of errors: the readers do not find the same things every time.
- **Nothing is run.** Every finding rests on reading the code, and says so.
- **Read `docs/audit.md` before you commit it.** It can hold unfixed security findings with exact code pointers, and it is published with your site if the project publishes `docs/`.
- **Pages reached through a directory** are the `.md` and `.mdx` files git tracks under it. Pages written by a generator (a command found in a Makefile, a script, a CI file) are proposed as skipped. The skill shows the list and waits for your agreement before it starts.
- **Running it again.** A new run needs a clean tree: commit `docs/audit.md`, or take it out of the repository, first. A directory skips the pages already audited at the same code; a page named by its own path is audited again. A finding the check rejected is written down with the code files it rests on, so that the readers do not report it again while the page and those files stay the same.
- **Cost.** About 15 to 25 minutes a page, short or long, and pages go one at a time: 13, 23 and 24 minutes on three pages of 71, 68 and 190 lines of a command-line tool (2026-12-15). The reader takes 3 to 6 minutes, the Critic 4 to 7, the check 5 to 11. In tokens: 140,000 to 240,000 for the reader and as much again for the check, while the session itself stays near 80,000. Those pages gave 25 to 49 findings each, four out of five of them omissions. Three measurements, not a promise.
- **One limit.** A page too large for one reading or one Critic pass stops the run, and cannot be split.

### Unattended

The call has the shape of "Running unattended". Of that section, these apply here too: the log kept outside the repository, the three variables, `auto` as the consent to send the code out, `Bash` allowed in full (so the run can execute any shell command the model decides to run), the project's own code never run, and a refused call not asked about. These do not: the branch rule, `npm install` and the commits (this skill makes no branch and no commit), the last lines and what to do after a stop, which are below.

```sh
BASH_DEFAULT_TIMEOUT_MS=4200000 BASH_MAX_TIMEOUT_MS=7200000 CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 \
  claude -p "/peerdoc:doc-audit website/docs auto" --allowedTools "Read,Write,Edit,Bash" | tee /tmp/peerdoc.log
tail -n 1 /tmp/peerdoc.log
```

| Last line | Meaning |
|---|---|
| `peerdoc: done: <n> findings` | The run went to its end. `docs/audit.md` holds `<n>` findings, those of earlier runs included; `<n>` may be `0`. |
| `peerdoc: stopped: <reason>` | The run stopped. `docs/audit.md` is as it was. |

Any other last line means the run itself died (seen: the account's usage limit, in the middle of a page). After a stop or a dead run `git status` shows nothing new, so run the same command again: the pages of a directory that were already checked are skipped, and the page that was being read is read anew.

## Cost

Between 10 and 40 minutes per sheet, most of it the Critic reading the code: 6 to 15 minutes per sheet on a small command-line tool, about 40 on one feature of a web application. Two measurements, not a promise. With subagents the session stays small, so a long list can be done in one run. Written inline, a long list is better done one module per session: git records which sheets are done, and a later run skips them. Two measured unattended functional runs, on a command-line tool: one module of three sheets with the map and the site, 43 minutes; then the nine other sheets and the map, 1 hour 51 minutes. A reference is measured too: a small web service with its command-line tool, client library and gRPC service, ten pages with the conventions, the map and the site, 43 minutes, one or two rounds per page; on the command-line tool above, one module of three pages with the conventions, the map and the site, 40 minutes. A technical run is not measured. One limit, seen once, holds for every kind: a run limited to one module turns the links to pages not written yet into plain text, so that the site builds, and the later runs do not restore them.

## Keeping it current

Paste the rule of each kind you use into the spec of any later change, or into your project's agent instructions:

> If this change alters behaviour described in `docs/functional/`, update the affected sheet in the same change.

> If this change alters the public surface described in `docs/reference/`, update the affected page in the same change.

> If this change alters the architecture, the bootstrap, the configuration or the tasks described in `docs/technical/`, update the affected page in the same change.

With peerloop's ordinary code gate, the Critic then checks the sheet against the diff. This only holds while `critic.withRoborev` is off.

A sheet that went stale anyway is sent through the loop again with `/peerdoc:write-doc <kind> <sheet path>`, which fixes it. A reference or technical run also finds an element the code gained since its page was approved (a route, a task, a configuration key), and loops that page again: in the same run, or, when the element turns up while another page is being written, in the next run in whose scope that page is. The audit only reports.

## License

MIT
