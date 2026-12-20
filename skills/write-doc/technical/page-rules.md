<!-- Maintainer note: read before step 5 by a technical run and its subagents. "The page" is also in technical/page-spec.md: keep both in step. -->

## The topics

The reader works inside the project. Four topics, fixed: `architecture` (where a change goes), `bootstrap` (from a fresh clone to a project that builds, runs and passes its tests), `configuration` (everything a person sets to build, test or run the project from its sources), `tasks` (what the task runners offer, and what each task is for). A page exists only when the code has matter for its topic.

A page is `docs/technical/<page>.md`: `<page>` is the topic, or `<topic>-<part>` when the topic is split. A topic is split only by groups the code itself gives, never by count alone:

| Topic | Parts |
|---|---|
| `tasks`, with more than 15 | one per runner; within a runner, one per task file, else one per namespace of the task names (the text before the first `:`). A namespace of fewer than 3 tasks, and a task without one, stay on the overview |
| `configuration`, with more than 15 keys | one per top-level section: the first segment of the key's name, cut at the project's own delimiter (a dot or a nested block in a file; an underscore when the keys are only environment variables). A section of fewer than 3 keys, and a key without one, stay on the overview. Never by source: a key is documented once, with all its forms |
| `architecture`, whatever the count | one per build-system module (a workspace member, a package of a monorepo manifest) that has more than one unit inside. A project of one module has one page |
| `bootstrap` | never split |

- No such group, or one alone: one page, however long.
- `<part>` is the group's name in kebab-case; with several task runners that are split further, `<runner>-<group>`.
- The first run decides. A later run keeps the existing pages, their paths and their split: a topic that grows past 15 afterwards is not split. A new group of a topic already split gets a new part.
- **The overview.** With parts, `<topic>.md` stays: what the parts share, what belongs to no part, and every part: a link when its file exists, plain text otherwise. `configuration`: the sources and their order of precedence, how secrets are handled. `architecture`: the modules and their dependencies, the rules enforced across them, the entry points, the call end to end, what the project builds on; a part holds the inside of one module.

## The page list

`.peerdoc/technical/pages.md`: the line `technical: <language> <tag>` (`technical: English en`), an empty line, then the table `| page | topic | elements |`, one row per page, `page` being `<page>`. An element is a name the code has:

| Topic | Elements |
|---|---|
| `architecture` | the code units (see "The page"), the entry points (each main or binary), the files that enforce a rule (a linter's configuration, an architecture test) |
| `bootstrap` | the tools the tool files and manifests name as prerequisites, and the tasks its steps call. A step is not an element |
| `configuration` | the keys, each under the one name the code's configuration structure or its main file gives it. Its variable and its flag are forms of it |
| `tasks` | the task names |

- An overview also has each part as an element, written `<page> (part)`: `tasks-release (part)`.
- A run with a scope (one topic) or a sheet path keeps every other row as it is, marks included, at step 5 and at step 6b.
- **peerdoc's own output is never matter**, neither elements nor a source: `docs/functional/`, `docs/reference/`, `docs/technical/`, the anomalies files, the three site folders with their package scripts, `.peerdoc/`.
- A technical run never reads or writes `.peerdoc/inventory.md`.

**Step 5, whole, for this kind:**

1. Read the existing pages of `docs/technical/` first; keep their paths and their split. Read `pages.md` if it exists.
2. List the elements of each topic from the code (see "Where to look"), and only of the scope's topic if there is one. A scope that is not one of the four topics matches nothing.
3. No page yet for a topic: decide its split as "The topics" says. A topic with no matter gets no row.
4. An element the code has that an existing page does not name (or, with `pages.md`, that its row lacks) is added to its row, marked `(missing)`: that page is to loop again. A new group of a split topic: a row for the part, and `<page> (part)` in the overview's row, marked `(missing)` when the overview's page exists.

## Where to look

Manifests and tool files; task files and the scripts they call; git hooks; CI files; configuration loaders and committed configuration files; linter and architecture-test configuration; mains and composition roots; the import graph. Nothing is run, not even the task runner: the files are read.

## The page

`# Title`, then `<!-- peerdoc:technical -->` on line 2 of every file under `docs/technical/`; it never moves. A row with no evidence in the code is left out, and so is a table with no rows.

### architecture

- **The units**, each with its path, what it holds and the units it depends on. The level is fixed: the build-system modules when there are several; otherwise the top-level directories that hold code, a container directory (`src`, `lib`, `app`, `internal`, `pkg`, `cmd`) being replaced by its immediate subdirectories, and the files directly in it counting as one unit under its name. Inside a part, the same rule on that module.
- **The rules the code enforces** (dependency, visibility, layering), each with where: a linter's configuration, an architecture test, a language feature, by `path:line`.
- **The rules it follows but nothing enforces**: a deduction, marked as one.
- **The entry points**: each main or binary, and what it wires together.
- **One call, end to end**: one real path through the units, with the files it crosses.
- **What the project builds on**: a framework or platform library of the manifests, and what of it the code uses.
- A Mermaid diagram of the units is allowed.
- **A pattern name** ("hexagonal", "DDD") only when a tracked file uses it; the page cites that file. Otherwise plain words, and the name is an open question.

### bootstrap

Near the top, once: the steps were read in the code and not run.

- **Prerequisites**: tools and versions, as the manifests and tool files state them.
- **The steps, in order**, each with its command, what it needs before it and what it produces. A step is on the page when the code shows it is needed: a task another depends on, a generated file the build reads, a variable required at start. A step or an order that only a hand-written page gives is an open question.
- **The ways to run it**, when the code has several.
- **How to check it works**: the test and lint commands the project defines.
- Every task, script and path on the page exists in the repository. Taken as given: a tool a file of the repository implies (`make` for a Makefile), `git`, the standard shell commands.

### configuration

- **Where it comes from**, and which source overrides which: files, environment variables, flags.
- **Each key**: name, type, default, required or not, where the code reads it, what it changes.
- **Secrets**: how the project handles them (files, tool, variables), by name. The names of internal hosts, data stores and secret variables are allowed, as the committed code has them.

### tasks

Every runner: make, package scripts, mise, just and the like. A plain script is a task of its own only when a git hook or a CI job calls it directly. For each task, with its aliases:

| | From |
|---|---|
| What it does | the commands it runs, in its definition and the scripts it calls |
| What it needs | the tasks it depends on, its arguments, the variables it reads |
| What it produces | files, a binary, a generated tree |
| When and why | what calls it or needs its result: another task, a git hook, a CI job, a file the build reads |

A task with no caller and no consumer has no "why": an open question. A task's description string is quoted as the project's wording; the page still says what the commands do, and where the two disagree, one line and an anomaly.

### Every topic

- **The why.** A why the code shows is a fact (a dependency, a hook, a CI job). A why of intent needs a file git tracks that says it (a README, a note, a comment), cited by its path; a commit message is not a source. Anything else is an open question. A hand-written page is a source for intent only, never for a fact; where it contradicts the code, the page says what the code does and reports nothing.
- **Fidelity.** Only what the code confirms; a deduction is marked as one.
- **Secrets.** Never a value. When a committed file or the code gives a secret key a default, the page says that a default exists and where, never what it is, and the anomalies file gets an entry.
- A placeholder in angle brackets goes in backticks outside a code block (`` `<env>` ``), or it vanishes when rendered.

## The order

Step 7 writes `architecture`, then `configuration`, `tasks`, `bootstrap`; within a topic, the overview after its parts: a page comes after the pages it links to. After each page, read `pages.md` again and order what is left by the same rule: a part added by the page just written comes before its overview.

## The checkpoint

Step 6a shows what it shows for the other kinds, with the pages by topic and any split, no duration (none is measured yet for this kind), and this sentence: "This documentation describes the inside of the project. A GitHub Pages site is public on most plans: publish this one only if that is acceptable." A part trimmed there stays an element of its overview, named in plain text.

## Fixing

These rules apply to every round. An element a review reports, or one you meet while you write, that the code has and that is not on this page: check it in the code, then:

| The element belongs to | You |
|---|---|
| this page | put it on the page, in the row's `elements` cell and in `## Elements` of the plan |
| a row whose page is not written yet | add it to that row's cell |
| a row whose page exists | add it to that row's cell, marked `(missing)` |
| no row | a new group of a topic already split: add a row for the part, with no page yet, and in the same edit `<page> (part)` to the overview's row, marked `(missing)` when the overview's page exists, plain when it is still to be written. Otherwise the element joins the topic's single page or its overview, as the rows above say |

In the last three cases, record the finding as rejected in `## Decision Log`, with that reason, and add the element to `## Owned elsewhere`. These are the only edits a page's subagent makes to `pages.md`. It may add a `(missing)` mark; it never removes one.

## Before a new loop

A page looped again is first put in the form of "The page": the kind marker on line 2, its topic's tables, links to the pages that exist by then.

## The plan

Built from `pages.md`: `# Page plan: <page>`, then `## Elements` (the page's row, `(missing)` elements as plain ones), `## Source areas`, `## Owned elsewhere` (the elements of the topic's other rows that live in the same source areas, each with its page) and `## Decision Log`. If the file exists, refresh every section but `## Decision Log`.

## The map

`docs/technical/README.md`, line 2 the kind marker: one paragraph on what the project is made of (languages, main frameworks, from the manifests); the pages with links, in reading order: architecture, bootstrap, configuration, tasks, a topic's parts under its overview. Nothing else; no glossary. Its specification is `technical/map-spec.md`.

## Open questions

`docs/technical/open-questions.md`, line 2 the kind marker, for the maintainers, under `## <page>`, as questions: a why with no source, a pattern name nothing in the repository uses, a task with no caller, a bootstrap step or order that only a hand-written page gives (name that page), the page's deductions.
