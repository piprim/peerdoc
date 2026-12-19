# peerdoc: functional documentation checked against the code — design

Date: 2026-12-06. Status: approved 2026-12-07, implemented; dry run done by the user the same day (results and the few paths still unexercised: `docs/verification-report.md`). Revised twice after external reviews (see "Review log"). Changed on 2026-12-08 by [compact-sheets-design.md](compact-sheets-design.md): rule tables and a collapsed box in the sheets. Changed on 2026-12-09 by [one-shot-run-design.md](one-shot-run-design.md): a subagent per sheet, and an unattended mode. Changed on 2026-12-15 by [doc-audit-design.md](doc-audit-design.md): a second skill that audits existing pages. Changed on 2026-12-19 by [write-doc-design.md](write-doc-design.md): the command becomes `/peerdoc:write-doc` with a kind, `functional` or `reference` (a reference of the public surface); the functional documentation is unchanged. The non-goal "a technical architecture page" stays.

`peerdoc` is a working name. It was drafted inside the peerloop repository and is meant to be its own git repository: nothing in it may depend on living inside peerloop.

## Intent

Produce functional (business) documentation of any software project that product teams actually read, that says only what the code does, and that stays current.

The starting point is an existing skill written for one private application. It generates the documentation three times with three toolings, then writes a comparison. Its fidelity rules are good, but its output is a benchmark: the errors it finds are listed, not fixed, and the same model judges itself.

peerdoc replaces that with one documentation set, where every sheet goes through a Builder/Critic loop run by [peerloop](https://github.com/piprim/peerloop): an independent read-only model checks the sheet against the code, and the sheet is fixed until the Critic approves it.

## Evidence this rests on

One trial, on one feature of one private web application (Angular and Go), 2026-12-06. Its results are not part of this repository.

- Four single Critic passes (`peerloop critic code`) on two existing sheets with known, already-proven errors. The Critic found both known errors, with the right mechanism and `path:line` evidence, with a neutral spec as well as with a spec that hinted at them. It also found defects the earlier self-evaluation had missed; four were checked by hand and are real.
- One full loop (`peerloop run spec.md --from code`, headless Builder): approved at round 3 after 39 minutes, 7 then 2 findings, all checked by the Builder before being applied.
- A "level of detail" clause in the spec stopped the over-fine findings of the first passes (character-level input patterns, technical field names).
- One known weakness survived the approved sheet: a pass of the first trial had caught it, the loop's passes did not. The Critic does not find the same things every time.
- Without guidance the fixed sheet drifts towards a bug report: its error table went from 8 to 15 rows.

peerloop's current Critic prompt was enough. No change to peerloop is needed.

## Goals

- A Claude Code plugin, in its own repository, providing one skill that documents the current project.
- Generic: no project-specific content. Works for applications with screens and for projects without any (CLI tools, libraries, services), where the entry points are commands, options, configuration and API routes.
- Fidelity: every sheet is approved by the peerloop Critic against the code before it counts as done.
- The skill text, the templates and the specs it gives the Critic are in English. The documentation is written in a language chosen by the user.
- The documentation is plain Markdown readable without any tool, and is also published as a Docusaurus site.
- Anomalies found in the code along the way are kept, with evidence, in a file for developers that is not published.
- What the code cannot tell (intent, the "why") is collected as open questions for the business instead of being invented.

## Non-goals

- Making the portal configurable (another generator than Docusaurus, themes, options). Later work.
- A dedicated update mode that maps a diff to the sheets it affects. Keeping the documentation current is handled by a rule in each change's spec (see "Keeping it current").
- Comparing models or toolings; the three-variant benchmark and its evaluation file are dropped.
- A technical architecture page.
- Search in the site, deployment, CI. The skill never wires the documentation into a production build or deployment.
- Any change to peerloop.

## Anti-goals

- An approved sheet presented as error-free. Approval means one independent reader found nothing left; the skill and the README say so.
- Invented intent: who uses a feature and why, when no source says it.
- Sheets that read as bug reports.
- Unfixed security findings, or secret values, ending up in a published site.
- Anything specific to the project the original skill came from.

## Constraints

Checked in peerloop's source on 2026-12-06 (`src/core/git-snapshot.ts`, `orchestrator.ts`, `config.ts`, `prompts.ts`):

- The Critic sends the code it reads to an outside service (`agy`, Antigravity). The README and the checkpoint say so.
- `peerloop critic code` without `--base` hands the Critic a snapshot made of `git diff HEAD` plus the untracked files. An untracked file is embedded up to 64 KiB, all of them together up to 1 MiB; past that, files are listed by size and hash only. A file that is already committed and unchanged does not appear at all.
- One Critic call is limited to `timeoutSeconds` (default 600), and a reply without a valid verdict triggers a second call inside the same command. The trial used `PEERLOOP_TIMEOUT_SECONDS=1800`.
- peerloop fingerprints the working tree before and after each Critic call and fails with exit `1` if anything changed meanwhile.
- With `critic.withRoborev` on, the code gate is a general code review that checks nothing against the spec.
- Installing peerloop as a Claude Code plugin does not put `peerloop` on `PATH`.
- One snapshot per working tree: sheets are looped one at a time. About 40 minutes per sheet in the trial.
- Docusaurus needs Node, network access for the install, and files in the documented project.

## Approaches

1. **Standalone plugin repository** (chosen by the user). A skill, spec templates and Docusaurus template files; no code. Mirrors how peerloop itself is packaged. Costs the user two installs (the peerloop CLI, the peerdoc plugin).
2. **Second skill inside the peerloop plugin.** One install, always in step with the CLI, but mixes two subjects in one repository.
3. **A tool with code** that drives the per-sheet loops itself. Guaranteed sequencing and resume, but code and tests to write when the trial worked without any. To reconsider only if the skill-driven sequencing proves fragile.

## Design

### Repository

```
.claude-plugin/plugin.json        name "peerdoc", skills: ["./skills"]
.claude-plugin/marketplace.json   single-plugin marketplace, as peerloop does
skills/functional-doc/SKILL.md    the skill
skills/functional-doc/sheet-spec.md        spec template given to the Critic for a sheet
skills/functional-doc/map-spec.md          spec template given to the Critic for the README
skills/functional-doc/site/                Docusaurus template files
README.md, LICENSE (MIT)
```

The skill finds its own files through `${CLAUDE_PLUGIN_ROOT}`. It uses `peerloop` from `PATH`; if it is not there it stops and tells the human, and never downloads it. The README states that the peerloop CLI must be installed on `PATH`, the peerloop plugin alone not being enough.

### Arguments

All optional, in any order:

- a language (name or tag) for the documentation;
- a scope: one module or one feature, to limit the run;
- an existing sheet path, to force that sheet through the loop again.

### What the skill produces in the documented project

```
docs/functional/README.md              system map: overview, modules with links, interaction diagram, glossary
docs/functional/<module>/<feature>.md  one sheet per feature
docs/functional/open-questions.md      for the business: what the code cannot tell
docs/functional-anomalies.md           for developers: every anomaly, with path:line evidence; NOT in the site
docs-site/                             Docusaurus site that renders docs/functional/
```

File and folder names are fixed, ASCII and kebab-case whatever the documentation language; titles and contents are in that language. Links between pages are relative `.md` links, so they work in a plain Markdown viewer and in the site. The paths are my calls.

### Flow

1. **Preconditions.** Stop, saying why, unless all hold:
   - a git repository with at least one commit, `peerloop` and `agy` available;
   - a clean working tree, checked with `git status --porcelain=v1 --untracked-files=all` so that the user's git configuration cannot hide untracked files (ignored files do not count);
   - the effective `critic.withRoborev` is not `true`. `.peerloop.json` in the project overrides `~/.config/peerloop/config.json`, and `false` is a valid value: check the merged value, not the presence of the key. The skill does not edit the user's configuration.
2. **Language.** If `docs/functional/` already has sheets, keep their language. Otherwise use the argument, or ask once. The skill also derives the matching locale tag (`fr`, `en`, `pt-BR`) for the site.
3. **Branch.** All work happens on a dedicated branch, `peerdoc/functional-doc`. Three cases: it is the current branch, resume; it does not exist, create it from the current `HEAD` (this also covers a detached `HEAD` and needs no guess about the default branch); it exists and is not the current branch, stop and ask the human whether to switch to it and resume, or to delete or rename it first. The skill commits there and nowhere else, and never merges or pushes. If the user forbids commits, see "No-commit fallback".
4. **Identify the project.** Name and stacks, from the manifests and the README.
5. **Inventory the entry points before writing**: routes and pages (public ones included), commands and options, scheduled tasks, configuration keys, API endpoints. Group them into features. Every feature that carries a business or regulatory rule gets a sheet, even a cross-cutting one. Technical failures that are the same everywhere (service unavailable, network error, expired session) get one cross-cutting sheet when the project has such handling. When sheets already exist, read them first and keep their paths, so that a later run does not document the same feature under a new name. Explore with whatever the project already uses to navigate code (an index, a graph) or by reading; the skill names no tool.
6. **Checkpoint.** Show the human the list of sheets to write, with a rough duration (about 40 minutes each in the trial), the reminder that the Critic sends the code it reads to an outside service, and the advice to do a long list in batches of one module per session: a multi-hour session loses context, and git already records which sheets are done. Wait for approval; they may trim the list. The approved list is saved in `.peerdoc/inventory.md` for the following sessions.
   Changed on 2026-12-09: the step is split in two, the checkpoint and the setup, and the human also chooses between writing the sheets inline and with one subagent per sheet; with the argument `auto` the checkpoint is skipped. See [one-shot-run-design.md](one-shot-run-design.md).
7. **Per sheet:** write the sheet and its entries in the anomalies file, loop them (see "The per-sheet loop"), then on approval write the sheet's section in `open-questions.md` and commit the three files together. In the anomalies file and in `open-questions.md` a feature has one section, added the first time and replaced when the sheet is looped again, never duplicated.
8. **README** (map and glossary), through the same loop with `map-spec.md`, then committed. It is brought up to date in every run that added or changed a sheet, and looped again only if its text changed (changed 2026-12-07 after the dry run: looping an unchanged map doubled the cost of a one-sheet re-loop). Remarks carried by an approving review are never applied afterwards: they are listed in the report, so that the committed text is what the Critic read (same date: an anomaly added after approval had left a sheet out of step with the anomalies file). It links only to sheets that exist: after a partial run or a batch, features of the inventory not yet written are listed as planned, without a link, or left out.
9. **Site.** Copy the Docusaurus template into `docs-site/` if absent, set the project name and locale, install only when `docs-site/node_modules` is missing, and build. The build is the link check. Commit `docs-site/` whenever it has new or changed files (template files and lockfile; its own `.gitignore` covers everything generated), including the template alone when the install or the build was skipped; when nothing changed, the build is all there is to do.
10. **Report**: sheets approved, sheets not approved, anomaly count, a warning that the anomalies file may hold security findings and should be read before the branch is pushed, how to serve the site, and the "Keeping it current" rule.

The tree is clean again at the end of a run, so the next one passes the preconditions.

### Running it again

No state file; git is the state. A committed sheet is approved unless it carries the marker `<!-- peerdoc:not-approved -->` on the line right after its title. (Changed at build time, 2026-12-07: a marker before the title makes Docusaurus fall back to the file name as page title; checked with a build.) The marker is language-independent and invisible when rendered; a visible note in the documentation language sits under the title.

A later invocation skips approved sheets and writes the missing ones and the unapproved ones. A sheet named as argument goes through the loop again whatever its state.

A sheet that hits the round limit and is kept is committed with the marker, together with its anomaly entries, which are flagged as unverified in the anomalies file. Nothing is left uncommitted to leak into the next sheet's review. When such a sheet is approved in a later run, the marker, the visible note and the "unverified" flag on its anomaly entries are all removed.

### The per-sheet loop

The interactive session is the Builder; the Critic is `peerloop critic code`, as in the peerloop skill:

```sh
peerloop critic code --spec <sheet spec> --plan <sheet plan> --round <n> --out .peerdoc/reviews/<module>-<feature>-round-<n>.md
```

- The sheet spec is `sheet-spec.md` with the sheet path, the feature name and the documentation language filled in. The sheet plan is the short list, from the inventory, of the entry points and source areas the sheet covers. Both live in `.peerdoc/`, which the skill adds to git's local exclude file (found with `git rev-parse --git-path info/exclude`, so that worktrees work). `--out` keeps each sheet's reviews instead of letting the next sheet overwrite them.
- Run each pass in the background or with the longest timeout available, with `PEERLOOP_TIMEOUT_SECONDS` raised (the trial used 1800), and edit no file until it exits: any change to the tree during a pass fails it.
- Exit `0`: approved. Exit `10`: read the review, check each finding in the code before applying it, fix the sheet, record each rejected finding with its reason under `## Decision Log` in the sheet plan, re-run with the next round. Any other exit: stop and show the human.
- After 4 rounds without approval, stop and ask the human. A sheet that was not approved is never reported as done.
- An existing sheet plan is kept when its sheet is looped again in a later run, so that findings already rejected, with their reasons, are not argued again.

Changed on 2026-12-09. The loop itself is unchanged, but the Builder may be a subagent started for the one sheet instead of the session, and with `auto` a failed pass is run once more and a round limit keeps the sheet unapproved instead of asking. Full design: [one-shot-run-design.md](one-shot-run-design.md).

My call: the session as Builder with `critic`, not `peerloop run`. It matches the peerloop skill, needs no nested headless `claude`, and the session already holds what it read to write the sheet. The trial's full loop used `run`; the Critic side is identical, the fixing side is not, so this path still has to be exercised (see Verification).

### No-commit fallback

If the user forbids commits, everything stays uncommitted and the spec's scope clause (below) keeps each review to its sheet. Known limit: every earlier sheet is embedded again in each snapshot, and past 1 MiB of untracked content later files are only listed. The skill says so when it falls back. Re-running is then manual: there is no commit to tell approved sheets apart.

### Sheet spec template (`sheet-spec.md`)

**Scope**, first clause of the spec: the file under review is `<sheet path>`, with the entries for `<feature>` in `docs/functional-anomalies.md` if that file exists (it does not before a first anomaly is found, and its absence is not a defect). Read both in full from the working tree; the snapshot may hold only a diff, or nothing, when the sheet was committed earlier. Ignore every other file in the snapshot.

Six requirements, carried over from the trial's neutral spec:

1. **Fidelity.** State only what the code confirms. A statement the code contradicts is blocking. A deduction that cannot be verified is marked as such in the sheet.
2. **Screens and entry points.** Rules enforced at the interface are business rules: disabled button, required field, limit, block shown under a condition, option refused. They are read in the screens, commands and handlers, not only in services.
3. **Messages.** A message is cited only if it is really shown: its condition can be true and its text exists. A failure that shows nothing is written as such and marked as an anomaly.
4. **Completeness.** A business rule or error case of the feature that is in the code and missing from the sheet is a defect, within the level of detail and the error-case scope below.
5. **Intent.** A "why", or a statement about who uses the feature, must name its source (README, spec, ticket, commit message). Without one it does not belong in the sheet.
6. **Form.** Written for product and business readers, in the documentation language: no code, no SQL, no implementation jargon. The six sections below, in order. Every Mermaid diagram has a bold title line just above it. Placeholders in angle brackets are wrapped in backticks, or they vanish when rendered.

Four clauses:

- **Level of detail.** Expected: business rules, required fields, limits, messages, error cases, anomalies the user can see. Not expected, and not a defect when absent: character-level input patterns, technical field names, internal delays, cases that need data the application cannot produce itself. Links to other sheets are not checked: the sheet is reviewed alone.
- **Error cases.** This clause is what keeps a sheet from turning into a bug report, and it binds the Builder and the Critic alike. Section 5 of a sheet lists the cases a user meets through their own input or action in normal use: the rule not met and what they see. Not expected there, and not a defect when absent: generic technical failures (service unavailable, network error, expired session), unless the feature handles them in a way of its own. That holds whether or not the cross-cutting sheet has been written yet. An anomaly the user can see takes one line in the sheet; its mechanism and evidence go to the anomalies file.
- **Anomalies file.** The entries for this feature are checked for accuracy: each must be real and carry `path:line` evidence. Implementation vocabulary is allowed there, not in the sheet. The file is not meant to be exhaustive: a code defect the user cannot see and that is not listed (dead code, a missing test, a code smell) is a remark, never a reason for `CHANGES_REQUIRED`. This overrides the general review criteria of the Critic's prompt. No secret value (key, token, password) is ever copied into the sheet or the anomalies file; the entry names where it is.
- **Review.** Check the statements one by one. For each defect, quote the sheet and give `path:line` evidence. Requirements 1 to 5 are substantive; a gap on 6 alone is a style remark.

Changed on 2026-12-08. One test, read in the code, says where each item of a sheet goes: the rights and the thresholds in two tables, minor details in a collapsed box, the rest in the text. A box item missing from the sheet is not a defect and is not reported, and where an item sits never blocks approval. This supersedes, where they differ, the bullets above for requirements 2, 3, 4 and 6, "Level of detail", "Error cases" and "Review". Full design: [compact-sheets-design.md](compact-sheets-design.md).

### Map spec template (`map-spec.md`)

For the README, which is not a feature sheet. Same scope clause, on `docs/functional/README.md`. Blocking criteria: every feature sheet that exists (`docs/functional/<module>/<feature>.md`; not the README itself, nor `open-questions.md`) appears and links to its file, and no link points to a sheet that does not exist; a feature of the inventory that has no sheet yet may be listed as planned, without a link, or be absent; the overview, the interaction diagram and the glossary say nothing the code or the sheets contradict; the Intent and Form requirements of the sheet spec apply. The plan file gives the list of existing sheets and the inventory.

### Sheet template

Six sections, kept from the original skill, titles translated into the documentation language:

1. What it does — 2 to 5 sentences: behaviour and the rules it guarantees.
2. How it works — the end-to-end journey.
3. Data and life cycles — the business entities and their states.
4. Interactions with the rest of the system.
5. Business error cases — table: case, rule not met, what the user actually sees.
6. User entry points.

Text carries the rules; Mermaid diagrams carry flow, data and state. Changed from the original: a diagram appears only where it shows something (no state diagram for an object without states, no entity diagram for a feature without data). A section with nothing to say says so in one line.

Changed on 2026-12-08. The outline stays six sections. "How it works" tells the journey, then gives the rights and the thresholds in two tables, each only when the feature has such rules. Minor details go in one collapsed box at the end of the section they belong to. Full design: [compact-sheets-design.md](compact-sheets-design.md).

### Anomalies

- An anomaly the user can see (a failure with no message, a rule announced on screen that has no effect) is in the sheet, in one line, without code references.
- Every anomaly, visible or not (dead code, a handler wired to no route, a security finding), is written straight into `docs/functional-anomalies.md` with the feature, a one-line description and `path:line` evidence; it never transits through the sheet. That includes the ones the Critic reports, once the Builder has checked them.
- The file states the commit of the code it describes: the latest commit that touches anything outside `docs/functional/`, `docs/functional-anomalies.md` and `docs-site/`. Documentation commits, including those of an earlier session on the same branch, do not move it.
- It sits outside `docs/functional/` on purpose: it can hold unfixed security findings with exact code pointers, and must not be rendered into a site that may be published. The report reminds the human to read it before pushing the branch.

### Open questions

`open-questions.md` is fed sheet by sheet: when a sheet is approved, its passages marked as deductions and the "why" questions that found no source are written under the feature's heading, replacing an earlier section for the same feature. It is written after approval so that it is not in the Critic's way; it is a list of questions, not of statements, and is not reviewed.

### Docusaurus site

Template files only. The builder must check the current Docusaurus documentation rather than rely on memory or on this document for option names, conventions and versions. Requirements:

- Renders `docs/functional/` in place (no copy), with the sidebar generated from the folders.
- The site root shows the README. One reviewer states that a `README.md` is not served at `/` without extra configuration; this was not verified. Whatever the mechanism, the sheets keep working as plain Markdown.
- `.md` files are parsed as plain Markdown, not MDX, so that `<` and `{` in a sheet do not break the page.
- Mermaid rendering on. No blog.
- Broken links fail the build.
- Default locale set to the tag derived from the documentation language.
- The site's address comes from two environment variables, `DOCS_URL` and `DOCS_BASE_URL`, with local defaults. The template ships an inactive GitHub Pages workflow, `github-pages.yml`, that sets them; the human switches it on by copying it to `.github/workflows/`. The skill never publishes.
- Dependency versions pinned, lockfile committed. A `.gitignore` inside `docs-site/` covers `node_modules`, the build output and the generator's cache, so that a build leaves the tree clean.

If Node is missing, or the install fails (no network, as in a sandbox), the skill keeps the template and the Markdown, says why the build was skipped and prints the commands to run by hand.

### Keeping it current

The README and the skill's final report give one rule to paste into the spec of any later change (or into the project's agent instructions):

> If this change alters behaviour described in `docs/functional/`, update the affected sheet in the same change.

With peerloop's ordinary code gate, the Critic then checks the sheet against the diff, and the change's own spec supplies the intent the code lacks. This only holds while `critic.withRoborev` is off.

### Verification

No automated tests: the deliverable is instructions and templates. The checks are listed below; `docs/verification-report.md` gives their results and says plainly which ones were not run.

- **Plugin loading**: `claude --plugin-dir <path to peerdoc>` resolves the skill, both spec templates and `site/`.
- **Dry run on the peerloop project** (a project without screens), in a throwaway clone so that the real working copy gets no branch, commit or generated file: inventory, checkpoint, two sheets and the README taken through the loop, then a second invocation that must skip the approved sheets. This exercises the commit path and the isolation of the second sheet's review. It sends peerloop's code, which is public, to the Critic's service. `peerloop` is not on `PATH` on the authoring machine: the dry run puts a shim to `bin/peerloop.mjs` on `PATH` for its duration. The authoring session has a hook that refuses `git commit` while its working directory is on `master`; if that blocks the commits in the clone, the commit path goes on the human's list.
- **Preconditions**: the skill stops on a dirty tree; stops when the effective `critic.withRoborev` is `true`; proceeds when the user-level file says `true` and the project file says `false`.
- **Site**: the template builds with a sheet containing `<`, `{` and a Mermaid diagram; the root shows the README; relative `.md` links pass the broken-link check; a non-English locale builds; `git status --porcelain=v1 --untracked-files=all` is empty after the build.

The application used in the trial is private and was not available as a test target.

## Left to the builder

- Exact wording of the skill and of the README.
- The contents of the Docusaurus template, within the requirements above, including how the root route is obtained and whether broken anchors also fail the build.
- The format of the transient sheet plan and of `.peerdoc/inventory.md`.
- How the anomalies file and `open-questions.md` are laid out.
- Whether the stack-by-stack table of where rules live is kept as is or shortened. It is already generic. Its source is the original skill; the table must be rewritten in English inside peerdoc, with no reference left to that skill's project.

## Review log

An external review of the first version (2026-12-06) raised 11 issues, 6 minor points, 2 suggestions and 3 questions. Its claims about peerloop were checked in the source and hold. All were applied, except:

- **Root route of the site.** The claim that `README.md` is not served at `/` could not be verified here. Kept as a requirement ("the root shows the README") with the mechanism left to the builder. Settled at build time (2026-12-07, Docusaurus 3.10.2): with the docs served at the site root, `README.md` is rendered at `/` by Docusaurus's index convention, with no extra configuration and no redirect.
- **A `PEERLOOP_BIN` override.** Not added: the skill uses `peerloop` from `PATH` and the README says to install it there. To add if plugin-only installs turn out to be common.
- **A custom sidebar generator** for a developers' section. Made unnecessary: the anomalies file left the site (security), and `open-questions.md` sits at the root of the sidebar.

A second review (2026-12-07) raised 2 blocking issues, 3 important ones, 2 minor points and 1 question, all on the design's own consistency. All were applied: the README links only to existing sheets; the branch step covers a branch that exists but is not current; feature sections are replaced, not appended; markers and flags are cleared on later approval; the code commit recorded in the anomalies file is defined without reference to the run; `docs-site/` commit and install rules; the private path of the original skill was removed from this document.
