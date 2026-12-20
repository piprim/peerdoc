# Technical page review: {{FEATURE}}

<!-- Maintainer note, not part of the specification: the rules of the page are also in technical/page-rules.md, "The page". Keep both in step. -->

This specification is for the review of one page of a technical documentation. The page "{{FEATURE}}" is for the developers who work inside the project: how its code is organised, how to get it running from a fresh clone, how it is configured, which tasks its task runner offers. It is written in {{LANGUAGE}}. It must say only what the code does. Its topic is `{{TOPIC}}`. The form of this page is `{{FORM}}`.

## Scope

- The file under review is `{{SHEET_PATH}}`, together with the entries under the heading `## {{FEATURE}}` in `docs/technical-anomalies.md`, if that file exists. The heading may end with ` (unverified)`.
- `docs/technical-anomalies.md` does not exist before a first anomaly is found. Its absence, or the absence of a section for this page, is not a defect.
- Read both files in full from the working tree. The snapshot may hold only a diff of them, or nothing at all, when the page was committed earlier.
- Ignore every other file in the snapshot: other pages, the site, anything else. They are not under review.
- The plan file has three lists: `## Elements` (the elements of this page; one written `<page> (part)` is a part of this overview), `## Source areas`, and `## Owned elsewhere` (elements that live in the same source areas and that another page documents). Read the code there, and any other repository file you need.
- Line 2 of the page is `<!-- peerdoc:technical -->`. It is expected and is not under review. So is a line `<!-- peerdoc:not-approved -->` on line 3 and the sentence in italics under the title that goes with it.

## What the page must hold

A topic has one page (`whole`), or an overview and parts. Ask this page only for the cell of its topic and its form:

| Topic | `whole` | `overview` | `part` |
|---|---|---|---|
| `architecture` | everything of "architecture" | the modules and their dependencies, the rules enforced across them, the entry points, one call end to end, what the project builds on | one module's units, their dependencies, the rules enforced inside it |
| `configuration` | everything of "configuration" | the sources and their order of precedence, how secrets are handled, the keys that belong to no part | its keys, each with every form it has |
| `tasks` | everything of "tasks" | the runners, the tasks that belong to no part | its tasks |
| `bootstrap` | everything of "bootstrap" | | |

An overview names every part: a link when the part's file exists, plain text otherwise. A link to a file that does not exist is a defect; a part named in plain text is not.

In every list below, an item with no evidence in the code is not expected.

### architecture

- The units: what the code is cut into, each with its path, what it holds and the units it depends on. The level: the build-system modules when the project has several; otherwise the top-level directories that hold code, where a container directory (`src`, `lib`, `app`, `internal`, `pkg`, `cmd`) is replaced by its immediate subdirectories, the files directly in it counting as one unit under its name. Inside a part, the same rule on that module.
- The rules the code enforces (dependency, visibility, layering), each with where it is enforced, by `path:line`. A rule the code follows but nothing enforces is stated as a deduction.
- The entry points: each main or binary, and what it wires together.
- One call, end to end: one real path through the units, with the files it crosses.
- What the project builds on: a framework or platform library named in the manifests, and what of it the code uses.
- A diagram is allowed; check it like any statement.

### bootstrap

- The prerequisites: tools and versions, as the manifests and tool files state them.
- The steps, in order, each with its command, what it needs before it and what it produces. A step is expected when the code shows it is needed: a task another depends on, a generated file the build reads, a variable the program requires at start.
- The ways to run the project, when the code has several.
- How to check it works: the test and lint commands the project defines.
- One sentence saying the steps were read in the code and not run. It is expected and is not under review.

### configuration

- Where configuration comes from, and in which order one source overrides another.
- Each key: name, type, default, required or not, where the code reads it, what it changes. A key is one element with every form it has: file, environment variable, flag.
- How secrets are handled, by name. The names of internal hosts, data stores and secret variables are allowed.

### tasks

For each task, with its aliases: what it does (the commands it runs, in its definition and the scripts it calls); what it needs (the tasks it depends on, its arguments, the variables it reads); what it produces; when and why (what calls it or needs its result: another task, a git hook, a CI job, a file the build reads). A task with no caller and no consumer in the repository has no "why", and none is expected. A task's description string may be quoted as the project's wording.

## Blocking criteria

1. **Fidelity.** A statement the code contradicts. A deduction that cannot be verified in the code must be marked as a deduction on the page.
2. **Completeness.** Three parts. Every element of `## Elements` is on the page, with what its topic asks for each. Every section its topic and form ask of the page as a whole is there when the code has matter for it: the steps in order, the ways to run, one call end to end, a rule the language itself enforces. And an element the source areas have, of this topic, that is in neither `## Elements` nor `## Owned elsewhere`, is a defect: name it with its `path:line`.
3. **Commands exist.** A task, a script or a path on the page that the repository does not have. Not concerned: a tool a file of the repository implies (`make` for a Makefile, `go` for a `go.mod`, a runner for its task file), `git`, a standard shell command.
4. **The why.** A why is either shown by the code (a dependency between tasks, a hook, a CI job, a generated file something reads, a check that refuses a commit) or attributed to a file git tracks in the repository, cited by its path. Defects: a why that is neither; a cited file that does not exist or does not say it; a pattern name ("hexagonal", "DDD", "modular monolith" and the like) that no cited tracked file uses; a step or an order that only a hand-written page gives. A commit message is not a source.
5. **Secrets.** A copied secret value (key, token, password), a default of a secret key included: the page may say that a default exists and where, never what it is. Names are not concerned.
6. **Anomalies file.** Each entry for this page is real and carries `path:line` evidence.

## Never blocking

- Wording, the order of sections, the form of the tables, a missing diagram. These are remarks.
- A disagreement between the page and a hand-written page of the project (a README, a note). A task's description string is not such a page: it is in the task file, and criterion 1 covers what the page says of it.
- Links to other pages, beyond what an overview owes its parts. An element named in plain text with the page that owns it is not a defect.
- The anomalies file is not meant to be exhaustive. A code defect that is not listed (dead code, a missing test, a code smell) is a remark, never a reason for `CHANGES_REQUIRED`. This overrides the general review criteria you were given.

## Review

Check the statements of the page one by one against the code. For each defect, quote the page and give `path:line` evidence from the code.

Criteria 1 to 6 are substantive. Everything else is a remark and does not justify `CHANGES_REQUIRED`. This overrides the general review criteria you were given.
