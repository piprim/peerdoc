# A third kind, technical — design

Date: 2026-12-19, revised the same day after a builder check and two external reviews (see "Review log"). Status: implemented on 2026-12-20, verified in part: see `docs/verification-report.md`, "A third kind, technical". Size: a project. "My call" marks a choice the user did not make.

## Intent

`write-doc` writes two kinds of documentation: `functional`, for product and business readers, and `reference`, the public surface for developers who write clients. Neither serves the developer who works **inside** the project. That reader needs to know how the code is organised, how to get the project running from a fresh clone, how it is configured, and which tasks the project's task runner offers, with what each is for.

The user's words: the functional kind is about the domains, the reference about the contract, and the new kind about how the project is architectured, "how to bootstrap the project, configure it, which action can be done with [the task runner] and why they must be done".

What makes it worth doing with peerdoc: such pages exist by hand in most projects and go stale. Here every page is checked against the code by the Critic and fixed until it is approved.

`docs/write-doc-design.md` kept "how the code is wired" as a non-goal and named an architecture kind as a later, third kind of the same command. This is it.

## Goals

- `/peerdoc:write-doc technical`: a third kind of the same command, through the same run (preconditions, branch, checkpoint, loop, subagents, `auto`, map, site, report).
- Four topics, fixed: architecture, bootstrap, configuration, tasks. A page exists only when the code has matter for its topic.
- The "why" follows the rule peerdoc already has. A why the code shows is written as a fact. A why of intent needs a named source in the repository. Otherwise it is an open question.
- Functional and reference runs behave as they do today, on projects already documented too. Two things change for them, and only these: `technical` is one more word that cannot be a scope, and the anomalies hash leaves out the technical folders as well.

## Non-goals

- A page on a topic outside the four: deployment and operations, CI as a topic of its own, contribution rules, a tutorial on a framework the project uses. CI jobs and git hooks appear only as what calls a task.
- Pages that follow the business features. The split of the code is the code's.
- Links between a technical page and a page of another kind: different branches, and the site build fails on a broken link.
- Checking the project's hand-written pages (a README, an architecture note). That is `doc-audit`. A technical run reads them only as a source for a why of intent, and never edits them.
- Proving that the bootstrap steps work. Nothing of the documented project is run: the steps are read, not tried.
- A check that the page list misses nothing in code no page covers. The same limit as the reference.

## Anti-goals

- A rationale nobody wrote down, invented because an architecture page "should explain why". Example: "hexagonal, so that the database can be swapped" with no source that says it.
- A pattern name (DDD, hexagonal, clean) put on code because its folders look like it, when nothing in the repository uses the name.
- A change in what a functional or a reference run reads or writes. `.peerdoc/inventory.md` is the same, byte for byte, before and after a technical run.
- A second copy of the run logic.
- A secret value on a page.
- A hand-written file under `docs/technical/` taken for a peerdoc page and overwritten.
- A page set that differs between two runs on the same code.
- The name of a private project, or anything read in one, in any file of peerdoc. Examples come from public code.

## Constraints

- Everything `docs/design.md` and `docs/write-doc-design.md` say on peerloop holds: the command, the exit codes, one snapshot per working tree, so one page at a time.
- **The cut after compaction.** `## The loop` must start before byte 19,000 of `SKILL.md`. Measured on 2026-12-19: it starts at byte 18,969, and `## One subagent per sheet` at 15,406. That leaves 31 bytes. The third kind costs an estimated 1,500 to 1,700 bytes before the cut: the column, the "Page list" row, the arguments, precondition 6, the form, the marker checks. How it is paid, in this order (my call):

  1. Whatever only `technical` says goes to `technical/page-rules.md`, not to `SKILL.md`: the whole of its step 5, its order of pages in step 7, its checkpoint lines.
  2. The body of step 8, the map, moves to a section `## The map` after the cut, behind the same guard as steps 9 and 10 ("if it is not in front of you word for word, read it again"). Step 8 is 1,184 bytes; with the guard line left in place, about 1,000 are freed.
  3. The body of step 6a, the checkpoint, moves to a section after the cut behind the same guard (order changed after the review). It runs once, before any loop, when a compaction is least likely, and `auto` skips it.
  4. Last, and only for what is still missing: the text of steps 1 to 7 is tightened. Tightening is the riskiest payment: it can lose an edge case for all three kinds.

  "Never", the preconditions, the `auto` table and `## One subagent per sheet` stay before the cut. No rule moves into `functional/` or `reference/`: check 2 wants those folders unchanged.
- Nothing of the documented project is run, its task runner included: no `mise tasks`, no `make -n`. The task files are read.
- The site template is plain Markdown with `onBrokenLinks: 'throw'`.
- `.peerdoc/` is outside git: the same on every branch of one clone, absent from a fresh clone.

## Approaches

1. **A third kind with fixed topics and a page list of its own.** Picked by the user. The kind's rules name the four topics. The list of pages is kept in `.peerdoc/technical/pages.md`, apart from the shared inventory. Functional and reference are untouched, and the page set is predictable. Cost: a project with matter outside the four topics gets no page for it until the rules gain a topic.
2. **A third column in the shared inventory, with one architecture page per module.** One list for three kinds. But every rule on the inventory changes (the old-form conversion, the split taken from the other kind, what a subagent may edit), the code's units need not match the business features, and bootstrap, configuration and tasks belong to no module: most rows would carry `—`. Not picked.
3. **A separate skill.** About 400 lines of run logic copied and kept in step by hand. Dropped.
4. **Extra pages in the reference.** Two readers in one site, and the reference forbids the internals this kind is for. Dropped.
5. **Pages the run invents per project.** Two runs on the same code could give two page sets. Dropped.

## The command

```
/peerdoc:write-doc [kind] [language] [scope] [page path] [auto]
```

- **kind**: `functional`, `reference` or `technical`, as a word on its own. A page path under `docs/technical/` gives the kind when no kind word is there.
- **Stops**, before step 3: two or three kind words; a kind word and a page path under another kind's folder.
- **scope**, for `technical`: one topic, `architecture`, `bootstrap`, `configuration` or `tasks` (my call). It limits the run to the pages of that topic. Anything else as a scope matches nothing: interactive, say so and ask; in `auto`, stop at step 5 as today.
- A module or feature named `technical` cannot be given as a scope of the other kinds, as for `functional`, `reference` and `auto`.
- **language**, **page path**, **auto**: as today. The kind keeps its own language.

The name `technical` is my call. The user said "technical usage documentation".

## What the kind writes

| | technical |
|---|---|
| Branch | `peerdoc/technical-doc` |
| Pages | `docs/technical/<page>.md`, flat |
| Map | `docs/technical/README.md` |
| Shared behaviour | none: no conventions page |
| Open questions | `docs/technical/open-questions.md` |
| Anomalies, not in the site | `docs/technical-anomalies.md` |
| Site | `docs-technical-site/` |
| Working files | `.peerdoc/technical/` |
| Page list | `.peerdoc/technical/pages.md` |
| Commits | `docs(technical): …` |
| Kind marker | `<!-- peerdoc:technical -->`, line 2 of every file under `docs/technical/` |

- `<page>` is the topic, or `<topic>-<part>` when the topic is split: `architecture.md`, `tasks-release.md`. No module folder (my call): four topics do not need one, and a split topic's parts sort together.
- The `<id>` of a page's working files is `<page>`. Its heading in the anomalies file and the open questions is `## <page>`. Its commit is `docs(technical): <page>`. The form's `Feature:` line holds `<page>`.
- The kind marker works as the reference's: precondition 6 stops on a file under `docs/technical/` whose line 2 is not the marker; the not-approved marker goes on line 3; the session checks line 2 after each answer and before each commit. `docs/technical/` is a likely place for hand-written pages.

## The page list

`.peerdoc/technical/pages.md`:

```
technical: English en

| page | topic | elements |
```

- One row per page. `elements` holds what the page must cover. An element is a name the code has, so that two runs list the same ones (my call):

  | Topic | Elements |
  |---|---|
  | architecture | the code units (see "architecture"), the entry points (each main or binary), the files that enforce a rule (a linter's or an architecture test's configuration) |
  | bootstrap | the tools the tool files and manifests name as prerequisites, and the tasks its steps call |
  | configuration | the keys, each under one name: the one the code's own configuration structure or its main file gives it. Its environment variable and its flag are forms of that key, not other elements |
  | tasks | the task names |

  A step of the bootstrap is not an element: it has no name in the code. An overview page (see the split) also has each of its parts as an element, written `<page> (part)` in the row and in `## Elements` of the plan (`tasks-release (part)`), so that the Critic knows which elements are owed a link when their file exists.
- **A run with a scope, or with a page path, keeps every other row** of this file as it is, `(missing)` marks included: at step 5 and at step 6b. As `.peerdoc/inventory.md` is kept by a scoped run of the other kinds.
- The language line of the kind is the `technical:` line of this file. Wherever the run takes the language from "the kind's line in the inventory", a technical run reads it here.
- **peerdoc's own output is never matter** (my call): `docs/functional/`, `docs/reference/`, `docs/technical/`, the anomalies files, the three site folders with their package scripts, `.peerdoc/`. They are neither elements nor a source of intent. Otherwise a second run would find the site's scripts as new tasks.
- A technical run reads and writes this file, and never `.peerdoc/inventory.md`. A functional or reference run never reads this file. There is no split to take from another kind.
- Step 5, for `technical`, builds the list from the code: see "The topics". In `auto` a subagent does it (`Role: inventory`) and answers this table, with each page's state.
- **`(missing)`**, as for the reference: a later run that finds an element the code has and that the row of an existing page lacks adds it to that row, marked `(missing)`. The page is then "to loop again". Only the session removes a mark, after a verified `approved` or its own commit. A project gains tasks and configuration keys after its pages are approved: this is how a later run sees them.
- **A page that meets an element the list does not have**: the table of "Fixing" in `reference/page-rules.md`, read with `pages.md` in place of the inventory. The page's subagent may add an element or a `(missing)` mark there, and nothing else.
- **A split** (my call, rewritten after the builder check). A topic is split only by groups the code itself gives, never by count alone:

  | Topic | Parts |
  |---|---|
  | tasks, with more than 15 | one per task runner; within one runner, one per task file, else one per namespace its task names carry (the text before the first `:`). A namespace of fewer than 3 tasks, and a task without one, stay on the overview |
  | configuration, with more than 15 keys | one per top-level section of the keys (the first segment of the key's name, cut at the project's own delimiter: a dot or a nested block in a configuration file, an underscore when the keys exist only as environment variables). A section of fewer than 3 keys, and a key without one, stay on the overview. Never by source: one key often has a file form, a variable and a flag, and it is documented once, with all three |
  | architecture | whatever the count: one per build-system module (a workspace member, a package of a monorepo manifest) that has more than one unit inside, holding that module's own units. A project of one module has one architecture page |
  | bootstrap | never split |

  - No such group, or one group alone over 15: one page, however long. Whether that fits a Critic pass is not verified.
  - The first run decides the split. A later run keeps the existing pages and their paths. A topic that grows past 15 afterwards is not split: its page grows. A new group of a topic already split gets a new part, by the same naming rule; that is also the only case where the last row of "Fixing" ("no row") adds a row, otherwise the element joins the topic's single page.
  - `<part>` is the group's name in kebab-case. With several task runners that are split further, it is `<runner>-<group>`, so that two runners cannot collide.
- **The overview.** With parts, `<topic>.md` stays: what the parts share, and a link to each. Its elements are its parts and whatever of the topic belongs to no part. It links to every part that exists and names in plain text a part not written yet (trimmed at the checkpoint, dropped at the round limit), as a reference page does for an element owned elsewhere: the site build fails on a link to a file that is not there. A part added later is a `(missing)` element of the overview, which is then looped again: whoever adds the part's row, step 5 or a page's subagent while fixing, adds the part to the overview's row in the same edit: marked `(missing)` when the overview's page exists, as a plain element when it is still to be written, so that it names the part when its turn comes. For configuration the overview holds where configuration comes from and the order of precedence. For architecture the overview holds the modules and their dependencies, the rules enforced across them, the entry points, the call end to end, what the project builds on and the diagram; a part holds the inside of one module. The specification is the same file, told which form the page has: see "The Critic's specifications".
- Lost with `.peerdoc/` on a fresh clone: the list and its `(missing)` marks. Step 5 builds it again, and `technical/page-rules.md` says how: read the existing pages of `docs/technical/` first and keep their paths and their split; list the elements from the code; an element the code has and that its page does not name is marked `(missing)`.

## The topics

What each page holds. In every table below, a row with no evidence in the code is left out, and a table with no rows is left out.

### architecture

For a developer who must find where a change goes.

- **The units**: what the code is cut into, each with its path, what it holds, and which units it depends on. The level is fixed (my call, changed after the review): the build-system modules when the project has several; otherwise the top-level directories that hold code, where a container directory (`src`, `lib`, `app`, `internal`, `pkg`, `cmd`) is replaced by its immediate subdirectories, files that sit directly in it counting as one unit under its name. Inside a part, the same rule applies to that module. On git-zf: `cmd/`, `branch/`, `commit/`, `tracker/` and the others, and who imports whom.
- **The rules the code enforces**: a dependency rule, a visibility rule, a layering rule, each with where it is enforced (a linter's configuration, an architecture test, a language feature such as Go's `internal/`), by `path:line`.
- **The rules the code follows but nothing enforces**: stated as a deduction and marked as one. Example: no unit under one folder imports another, with no check that says so.
- **The entry points**: the binaries or mains, and what each wires together.
- **One call, end to end**: one real path through the units, with the files it crosses, so that the reader sees the layers at work.
- **What the project builds on**: a framework or a platform library named in the manifests, and what of it this project uses, as the code shows. The page does not document the framework.
- **A diagram** of the units and their dependencies is allowed, in Mermaid. The Critic checks it like any statement.
- **Pattern names.** "Hexagonal", "DDD", "modular monolith" and the like are used only when a source in the repository uses the name: a README, an architecture note, a configuration file, a doc comment. The page cites it. Without one, the page describes the structure in plain words and the name becomes an open question.

### bootstrap

From a fresh clone to a project that builds, runs and passes its tests.

- **Prerequisites**: tools and versions, as the manifests and tool files state them.
- **The steps, in order**, each with the command, what it needs before it, and what it produces. A step is on the page when the code shows it is needed: a task another depends on, a generated file the build reads, a variable the program requires at start. A step or an order that only a hand-written page gives is not on the page: it becomes an open question, which names that page (my call, from the user's rule: only what the code shows).
- **The ways to run it**, when the code has several (one process or several, a watch mode).
- **How to check it works**: the test and lint commands the project defines.
- Every task, script and path on the page exists in the repository. A tool is taken as given when a file of the repository implies it (`make` for a Makefile, `go` for a `go.mod`, the runner for its task file), and so are `git` and the standard shell commands (my call).
- The page says once, near its top, that the steps were read in the code and not run (my call).

### configuration

Everything a person sets to build, test or run the project from its sources.

- **Where configuration comes from**, and in which order one source overrides another: files, environment variables, flags.
- **Each key**: name, type, default, required or not, where the code reads it, what it changes.
- **Secrets**: how the project handles them (which files, which tool, which variables), by name. Never a value. That holds for a default too: when a committed file or the code gives a secret key a value (a development password, a fallback signing key), the page says that a default exists and where, never what it is, and the anomalies file gets an entry.
- The names of internal hosts, data stores and secret variables are allowed here, as the committed code and configuration have them. This is what the reference leaves out, and this kind's reader needs it. See "Publishing".
- Overlap with a reference page on the caller's configuration is accepted (my call): the readers differ, the branches differ, and a project may have only one of the two kinds.

### tasks

The project's task runner or runners: mise, make, package scripts, just, a Taskfile, composer scripts. A plain script is a task of its own only when a git hook or a CI job calls it directly; one that a task calls is part of that task.

For each task:

| | From |
|---|---|
| What it does | the commands it runs, read in its definition and in the scripts it calls |
| What it needs | the tasks it depends on, its arguments, the variables it reads |
| What it produces | files written, a binary, a generated tree |
| When and why | what calls it or needs its result: another task's dependency, a git hook, a CI job, a file the build reads |

- "When and why" is the why the code shows. On git-zf: `docs` depends on `docs-gen`, so the generated pages exist before the site is built. A task that a pre-commit hook runs is one a commit cannot skip. A task with no caller and no consumer in the repository has no "why" on the page: its question goes to the open questions.
- A task's own description string is a source for what it is meant to do. It is quoted as the project's wording, and the page still says what the commands do. Where the two disagree, one line on the page, and an entry in the anomalies file. A description string is part of the task file, so it is code for this purpose; a README or any other hand-written page is not, and its disagreements are not reported.
- Aliases and shell shortcuts the task files define are listed with the task.

## The why

One rule, for every topic, as the user settled it:

1. **A why the code shows** is a fact: a dependency between tasks, a hook, a CI job, a generated file something else reads, a check that refuses a commit. The Critic verifies it like any statement.
2. **A why of intent** (why this architecture, why this tool) is on the page only with a named source: a file git tracks in the repository, such as a README, an architecture note, a specification, a comment in the code. The page cites its path. The Critic checks that the file exists and says it. A commit message is not a source for this kind (my call). peerloop's Critic prompt forbids shell commands (`src/core/prompts.ts:43` of peerloop, read on 2026-12-19), so it cannot read the history, and criterion 4 asks it to check the source. A tracked file also survives a squashed history.
3. **Anything else** becomes a question in `docs/technical/open-questions.md`.

A hand-written page of the project is a source for intent only, never for a fact about the code. Where it contradicts the code, the technical page says what the code does, and does not report the contradiction: `doc-audit` does that.

## The run

`SKILL.md` keeps the run for three kinds. What changes:

- **Arguments, "What you produce"**: the third kind, its column, and a row "Page list" (`.peerdoc/inventory.md` for the two others).
- **The opening paragraph**: three kinds; "a sheet is a page" for `technical` too.
- **The scope**: for `technical`, a topic. **No kind word**: the question names the three kinds.
- **"`.peerdoc/inventory.md` serves both kinds"**: it serves `functional` and `reference`; `<list>` is defined with `<work>` and the others.
- **"Running it again"**, its first line: git is the state, and for `reference` and `technical` the page list too.
- **Step 2 and the Language row of the `auto` table**: "the kind's line in the inventory" becomes "the kind's line in its page list".
- **The form**: `Kind: <functional | reference | technical>`. For `technical`, `Feature:` is `<page>` and `Entry points:` is the row of `pages.md` as it is now, `(missing)` elements as plain ones.
- **Every rule written "`reference`:" on the kind marker** holds for `technical` with its own marker: step 7 item 3, the checks after an answer, "The loop" before a commit, the not-approved marker on line 3, "Anomalies" and "Open questions" (the heading is `## <page>`).
- **"The loop"**: `<id>` is `<page>`; `{{FEATURE}}` is `<page>`; two more placeholders, both from `pages.md`: `{{TOPIC}}`, the row's topic, and `{{FORM}}`, which is `whole` when the row is the only one of its topic, `overview` when the topic has several rows and the page is `<topic>`, `part` otherwise; the commit is `docs(technical): <page>`; the map plan's `## Inventory` is every row of `pages.md`.
- **"The site" and the report**: `__WORKFLOW_NAME__` is one of three; "the other kind's site" becomes "another kind's site".
- **"The other kind"** becomes "another kind" wherever the rule is about branches: step 3, the Branch row of the `auto` table. A technical run started on `peerdoc/functional-doc` or `peerdoc/reference-doc` stops, and the reverse.
- **Precondition 6**, for `technical`: `docs-technical-site/`, if it exists, reads `../docs/technical`; every file under `docs/technical/` has the kind marker on line 2.
- **Step 5**: for `technical`, the kind's page rules say the whole step. Nothing of the shared inventory applies. The shared rules on kebab-case names and on how to explore the code stay.
- **Step 6a**: the pages by topic, any split, and that no duration is measured yet for this kind. Also the sentence of "Publishing".
- **Step 6b**: `mkdir -p <work>` comes before the list is saved, for every kind: `pages.md` is inside `<work>`. Then `pages.md` is saved and the run log there emptied. `.peerdoc/inventory.md` is not created and not touched.
- **Step 7**: the pages are written in the order architecture, configuration, tasks, bootstrap, and within a topic the overview after its parts: a page is written after the pages it links to (my call, changed after the review: the bootstrap names tasks and keys). The map keeps the reading order: architecture, bootstrap, configuration, tasks. After each page the session reads `pages.md` again, as it reads the inventory for `reference`, and orders what is left by the same rule: a part added by the page just written comes before its overview.
- **Step 8**: body moved to `## The map` (see "Constraints"). The texts are unchanged apart from the third kind.
- **Step 10**: the `(missing)` elements, read from `pages.md`; the sentence of "Publishing"; the rule to paste: "If this change alters the architecture, the bootstrap, the configuration or the tasks described in `docs/technical/`, update the affected page in the same change." "Both would compete" for the one Pages site becomes all the kinds' sites that exist.
- **"The shared inventory"**: says that it is shared by `functional` and `reference` only, and that "the other kind" there means the other of those two.
- **"Running it again"**: what it says of a `(missing)` element for `reference` holds for `technical`. The line on the conventions page stays `reference` only.
- **"Anomalies"**, the commit hash: "of either kind" becomes "of any kind"; it also excludes `docs/technical`, `docs/technical-anomalies.md`, `docs-technical-site`.
- **"If you are a subagent"**: the inventory answer for `technical` is the table of `pages.md`, every existing row kept, with each page's state and the names changed to avoid a collision. It never answers with branch names: there is no `Split from:` for this kind. A `sheet` subagent edits `pages.md` only as "Fixing" says.
- **The rounds, the exit codes, the round limit, the no-commit fallback, the answer of a subagent**: unchanged.

## What the page rules hold

`technical/page-rules.md`, read before step 5 by the session and every subagent, with the sections the two other kinds have:

| Section | Holds |
|---|---|
| The topics | the four topics, when a page exists, the split |
| The page list | the form of `pages.md`, `(missing)`, how step 5 builds it, from existing pages first |
| Where to look | manifests and tool files, task files and the scripts they call, git hooks, CI files, configuration loaders and committed configuration files, linter and architecture-test configuration, mains and composition roots, the import graph |
| The page | per topic, as "The topics" above; the kind marker; the rule of the why; secrets; a placeholder in angle brackets goes in backticks outside a code block (`` `<env>` ``), or it vanishes when rendered |
| Fixing | the table on an element the list does not have |
| Before a new loop | the kind marker on line 2, the topic's tables, links to the pages that exist by then |
| The plan | `# Page plan: <page>`, then `## Elements`, `## Source areas`, `## Owned elsewhere`, `## Decision Log` |
| The map | below |
| Open questions | for the maintainers: a why with no source, a pattern name nothing in the repository uses, a task with no caller, a deduction of the page |

**The map**, `docs/technical/README.md`, line 2 the kind marker: one paragraph on what the project is made of (languages, main frameworks, from the manifests); the pages in reading order, with links; nothing else. No glossary.

## The Critic's specifications

`technical/page-spec.md`, with `{{SHEET_PATH}}`, `{{FEATURE}}` (the `<page>`), `{{LANGUAGE}}`, `{{TOPIC}}` and `{{FORM}}` (my call: one file, the Critic told which topic and which form apply, rather than several files). `{{FORM}}` is `whole` (the topic's only page), `overview` or `part`, and the loop fills it from `pages.md`.

**Scope**, as in `reference/page-spec.md`, in this kind's paths: the file under review and its entries under `## {{FEATURE}}` in `docs/technical-anomalies.md`; that file's absence, or the absence of a section, is no defect; both are read in full from the working tree; every other file of the snapshot is ignored; the plan's three lists; the kind marker on line 2, the not-approved marker on line 3 and its sentence are expected and not under review.

**What each form must hold**, per topic. The Critic asks a page only for its own column:

| Topic | `whole` | `overview` | `part` |
|---|---|---|---|
| architecture | everything of "architecture" | the modules and their dependencies, the rules enforced across them, the entry points, one call end to end, what the project builds on | one module's units, their dependencies, the rules enforced inside it |
| configuration | everything of "configuration" | the sources and their order of precedence, how secrets are handled, the keys that belong to no part | its keys, each with every form it has |
| tasks | everything of "tasks" | the runners, the tasks that belong to no part | its tasks |
| bootstrap | everything of "bootstrap" | | |

An overview names every part: a link when the part's file exists, plain text otherwise. A link to a file that does not exist is a defect; a part named in plain text is not.

Blocking, for every topic:

1. **Fidelity.** A statement the code contradicts. A deduction is marked as one.
2. **Completeness.** Three parts. Every element of `## Elements` is on the page, with what its topic asks for each. Every section its topic and form ask of the page as a whole is there when the code has matter for it: the steps in order, the ways to run, one call end to end, a rule the language itself enforces. And an element the source areas have, of this topic, that is in neither `## Elements` nor `## Owned elsewhere`, is a defect, named with its `path:line`.
3. **Commands exist.** A task, a script or a path on the page that the repository does not have. Not concerned: a tool a file of the repository implies, `git`, a standard shell command.
4. **The why.** A why that is neither shown by the code nor attributed to a tracked file of the repository; a file that does not exist or does not say it; a pattern name with no source; a step that only a hand-written page gives.
5. **Secrets.** A copied secret value, a default of a secret key included. Names are not concerned.
6. **Anomalies file.** Each entry for this page is real and carries `path:line` evidence.

Per topic, what "what its topic asks" means: the lists of "The topics".

Never blocking:

- Wording, the order of sections, a missing diagram.
- A disagreement between the page and a hand-written page of the project. A task's description string is not such a page: it is in the task file, and criterion 1 covers what the page says of it.
- Links to other pages, beyond what an overview owes its parts.
- The anomalies file is not meant to be exhaustive. A code defect that is not listed (dead code, a missing test, a code smell) is a remark, never a reason for `CHANGES_REQUIRED`. "This overrides the general review criteria you were given."

The specification ends as the reference's: criteria 1 to 6 are substantive, everything else is a remark and does not justify `CHANGES_REQUIRED`, and that overrides the general review criteria.

`technical/map-spec.md`, on the model of `reference/map-spec.md`, with its scope clause and the same override sentence: every existing page listed and linked; no link to a page that does not exist; nothing the code or the pages contradict; the why; secret values. Never blocking: the open questions, detail a page already carries, the form, a code defect.

## Publishing

A technical page names internals: hosts, data stores, the variables that hold secrets. The site template is the same as for the other kinds, `github-pages.yml` included and inactive. The checkpoint and the report say (my call): "This documentation describes the inside of the project. A GitHub Pages site is public on most plans: publish this one only if that is acceptable." The README says the same.

The anomalies file stays outside the site, as for the other kinds.

## The site

The template's placeholders, for `technical`: `__DOCS_PATH__` is `../docs/technical`; `__WORKFLOW_NAME__` is `Technical documentation`; `__DOCS_DIR__` is `docs/technical`; `__SITE_DIR__` is `docs-technical-site`. Nothing in the template changes.

## Files

- `skills/write-doc/SKILL.md`: as "The run" says; the front matter's description names the third kind.
- `skills/write-doc/technical/`: `page-rules.md`, `page-spec.md`, `map-spec.md`. New.
- `skills/write-doc/functional/`, `skills/write-doc/reference/`, `skills/write-doc/site/`: unchanged.
- `skills/doc-audit/SKILL.md`: a directory also leaves out the files under `docs/technical/` whose line 2 is `<!-- peerdoc:technical -->`.
- `README.md`: three kinds; what the technical kind produces; the scope by topic; the sentence of "Publishing"; the rule to paste; three sites compete for the one Pages site. It describes the tool as it is.
- `.claude-plugin/plugin.json`: the description.
- `docs/write-doc-design.md`: a dated note pointing here.
- `docs/verification-report.md`: the checks below.

## Check before done

Static:

1. **Compaction.** Bytes of `SKILL.md` before `## The loop`: under 19,000. The guard of step 8 is in the run, and the guard of step 6a if its body moved.
2. **The other kinds untouched.** `git diff` on `skills/write-doc/functional/`, `skills/write-doc/reference/` and `skills/write-doc/site/`: empty. Every sentence that left step 8 is in `## The map`, and every sentence that left step 6a is in its section, if it moved.
3. **Manifests and placeholders.** `claude plugin validate`. `grep -o '{{[^}]*}}'` over the two new specifications: only the agreed placeholders. After a technical site is created: no `__[A-Z_]*__` left in `docs-technical-site/`.
4. **No private name.** `grep -r -i` for the private project's name over the repository: nothing.

With the stand-in `peerloop`, no code sent anywhere:

5. **The two kinds, as before.** The checks of `docs/write-doc-design.md` that the stand-in runs, numbers 4 to 9 there, pass again.
6. **The new stops and paths**, each on a fresh copy: two kind words with `technical`; `technical` against a page path of another kind; a page path under `docs/technical/` gives the kind; a technical run started on each of the two other branches, and each of the two other kinds started on `peerdoc/technical-doc`; a file without the marker under `docs/technical/`; a scope that is not a topic, in `auto`; a topic as scope, in `auto`: only its pages are written, and the rows of the other topics in `pages.md` are the same after it, `(missing)` marks included; a project with no matter for one topic: no page for it.
7. **The inventory is not touched.** A project with a `.peerdoc/inventory.md`: the same bytes after a technical run. A project without one: none after it.
8. **A split and a `(missing)` element.** A task file with more than 15 tasks: one page per group and the overview. A task added after approval: the next run marks it, loops the page again, and removes the mark only on approval; a pass that fails, then a round limit: the mark is still there. A mark added by a page's subagent while fixing: the same. A part added while fixing: its row, the mark in the overview's row, and the part written before the overview when the overview is still to come.
9. **The markers.** A technical page at the round limit, kept: line 2 the kind marker, line 3 the not-approved marker, the site builds, the next run passes precondition 6. A subagent answer for a page whose line 2 is not the kind marker, then one where `docs/technical/open-questions.md` lacks it: the session stops each time. An overview with a part trimmed at the checkpoint: the part is in plain text and the site builds.
10. **`doc-audit` on a mixed folder.** `docs/technical/` with a marked page and a hand-written one: only the marked one is left out.
11. **The anomalies hash.** A commit that touches only `docs/technical/`, `docs/technical-anomalies.md` or `docs-technical-site/`: the hash that the command of "Anomalies" prints does not move, for any kind.

With the real Critic, on public code (git-zf, with the user's agreement for each run):

12. **A whole run**, `auto`. Expected: the pages of the four topics that git-zf has matter for; no pattern name without a source; every command on the bootstrap page defined in the repository. Measured: minutes and rounds per page.
13. **Known errors.** Three approved pages, each committed with one false statement of its topic and looped again by its own path: on the tasks page, a dependency between two tasks that does not exist; on the configuration page, a wrong default of a key; on the architecture page, an import between two units in the wrong direction. Expected: round 1 of each asks for changes and names it.
14. **An invented why.** An approved architecture page committed with one rationale that no source states. Expected: round 1 names it.

## Left to the builder

- The wording of every rule and specification.
- How the text before `## The loop` is tightened, within the constraint.
- The exact tables of each topic's page.
- How the stand-in `peerloop` is reused.

## Not verified

- Whether the Critic checks an import graph as well as it checks a business rule. Check 13 gives one data point.
- Whether following the bootstrap page works: nothing is run.
- Whether the threshold of 15 elements fits a pass for tasks and for keys, and whether a page that cannot be split (one flat file of 40 tasks) fits one.
- A monorepo of many small modules: one architecture part per module with more than one unit may be many pages.
- Whether the container directories named (`src`, `lib`, `app`, `internal`, `pkg`, `cmd`) give useful units on a layout that nests further (`src/main/java/…`).
- Whether the four topics are enough for a project with several runtimes or several task runners.
- The duration of a technical page.
- Whether step 5 finds every task of a runner whose tasks are spread over many files, when nothing may be run to list them.
- A project larger than git-zf: no public one is named for a trial.

## Review log

2026-12-19, builder check (a fresh agent reading the document as the one who must plan it). Six questions, all settled here as my calls, none put to the user:

- What an element is, per topic: the table in "The page list". A bootstrap step is no element.
- The split when the code gives no group, and the overview page: "The page list". A split follows groups the code gives, never a count alone; architecture parts are build-system modules.
- Which sources put a step on the bootstrap page: the code only; a step a README alone gives is an open question. Which commands "exist": criterion 3.
- A commit message as a source of intent: dropped for this kind; tracked files only.
- The byte budget: step 8 frees about 1,000 bytes, not 1,300, against 1,500 to 1,700 needed; the order of payment in "Constraints".
- Lines of `SKILL.md` the first draft did not name (step 2, the form, the loop's placeholders, the marker rules, the site names): added to "The run". peerdoc's own output is never matter.

2026-12-19, external review, pasted by the user. Each point was checked against the files. All held; none was rejected.

- Blocking 1, overview and part: the overview links to the parts that exist and names the others in plain text; `{{FORM}}` and the table of what each form must hold.
- Blocking 2, the unit level collapses to `src/` on a single-root project (true of peerloop: `src/core/…`): container directories are replaced by their subdirectories.
- Blocking 3, configuration split by source leaves a multi-source key with no owner: split by the top-level section of the keys; a key is one element with all its forms.
- Blocking 4, the specification lacked the scope clause, the override sentences and the non-exhaustive anomalies file; completeness now covers the sections a page owes as a whole.
- Important 5 to 9: a scoped run keeps the other rows of `pages.md`; a part added while fixing reaches the overview's row and is written before it; a default of a secret key is never copied; the writing order is architecture, configuration, tasks, bootstrap, the reading order unchanged; the lines of `SKILL.md` the reviewer listed (8, 20, 26, 43, 161-162, 299, 340, 384, 428) are in "The run". On 161-162 the reviewer is right that `mkdir -p <work>` must come first.
- Minor 10 to 13: the angle-bracket rule; `<runner>-<group>` and a floor of 3 for a namespace or a section (my call for the number); a description string is code, a README is not; how step 5 rebuilds the list on a fresh clone.
- Compaction: step 6a moves before any tightening, as suggested.
- The monorepo question: the count applied to top-level modules only, so five modules with forty units inside stayed one page. Not intended. Architecture parts no longer depend on the count.
- The commit-message question: checked. peerloop's Critic prompt forbids shell commands, so it cannot read the history. The restriction stays, with that reason and the one the reviewer gave (squashed histories).
- Checks: check 13 was self-contradictory (three topics on one page), now three pages. Added: a topic as scope, a missing kind marker, the mark after a failed pass and one added while fixing, a topic with no matter, the anomalies hash, the guard of step 6a.

2026-12-19, second external review, pasted by the user. No blocking point; one important and three minor, all taken:

- `{{FORM}}` was in the specification and not in "The run": added, with the rule that derives it from `pages.md`.
- Check 2 also covers the sentences of step 6a, if it moves.
- A part added while fixing before the overview is written joins the overview's row as a plain element.
- A part is written `<page> (part)` among an overview's elements; a key's first segment is cut at the project's own delimiter.

2026-12-19, the user: the why is "only what the code shows", with the rule peerdoc already has for intent. The user picked fixed topics with a page list of their own over a column in the shared inventory. The user asked that no private project be an example: git-zf is the example and the trial project.
