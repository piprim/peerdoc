# Two kinds of documentation, one command — design

Date: 2026-12-18, revised the same day after three external reviews (see "Review log"). Status: approved by the user on 2026-12-18, after a builder check and three external reviews; implemented on 2026-12-19, verified in `docs/verification-report.md`, "Two kinds, one command". Size: a project. "My call" marks a choice the user did not make; they approved the document with those calls in it.

2026-12-20: the architecture kind this document names as later is designed in `docs/technical-kind-design.md`.

## Intent

peerdoc writes functional documentation, for product and business readers. The user also wants a **technical reference of the whole public surface** of a project: every way code or a person outside the project calls it or receives data from it. Their example is a large HTTP API with poor documentation: each endpoint, what it takes and what it returns. A library is another: each exported function or type, with its parameters, results and errors. The user's words: "HTTP API is an example, all public surface should be documented". The readers are developers who write clients of that surface. They read Markdown pages.

What makes it worth doing with peerdoc rather than by hand: every page is checked against the code by the Critic, and fixed until it is approved. A wrong type, a missing status code or a parameter marked required when it is optional are what the Critic is expected to catch by reading handlers and schemas. That expectation is not measured yet: see "Check before done", check 10.

This widens peerdoc's purpose. `docs/design.md` lists "a technical architecture page" as a non-goal. That stays a non-goal here: a reference page describes the surface, not how the code is built. An architecture kind may come later as a third kind of the same command.

## Goals

- One command, `/peerdoc:write-doc`, with a kind: `functional` (what peerdoc does today) or `reference` (new).
- Reference pages for every kind of public surface (see "The public surface"), each checked by the Critic through the same loop as the functional sheets.
- The reference pages follow the functional split into modules and features as far as possible: same module and feature names, same paths under another root.
- The run itself (preconditions, branch, inventory, checkpoint, loop, subagents, `auto`, map, site, report) is written once and serves both kinds.
- Functional documentation that already exists in a project resumes without any change: same branch, same folders, same working files.

## Non-goals

- How the code is wired: architecture, internal modules, data stores, the deployment configuration of a service. A later kind.
- An OpenAPI file, or pages rendered from one. Markdown pages only; the readers read them.
- Links between a functional sheet and its reference page. The two kinds live on different branches, and the site build fails on a broken link.
- Restoring a link that was written as plain text because its target did not exist yet. The same known limit as a functional run (`README.md`, "Cost").
- A check that the inventory misses no part of the surface. A page's review checks the code that page covers; code no page covers is not seen. See "Not verified".
- Keeping the old command name. The break is accepted: the README describes `/peerdoc:write-doc` as it is, with no mention of the old name.
- Moving the working files of functional documentation that already exist.

## Anti-goals

- A business-reader rule leaking into a reference page (no field names, no code), or the reverse. Each kind's page rules are read only by a run of that kind, and no rule of one kind stays in a shared section.
- A reference page that invents a field, a status or a value. Examples have illustrative values, but their shape is the code's.
- An element of the surface documented twice, on two pages that can drift apart.
- A default kind that quietly writes the wrong documentation.
- A second copy of the run logic to keep in step by hand.
- A hand-written file under `docs/reference/` taken for a peerdoc page and overwritten.
- Deployment wiring (database addresses, internal hosts, names of secret variables) published on a site that is usually public.

## Constraints

- Everything in `docs/design.md`, "Constraints", on peerloop holds unchanged: the command, the exit codes, one snapshot per working tree, so one page at a time.
- **The cut after compaction.** A long session keeps about the first 19,900 characters of the skill. `## One subagent per sheet` must **end** before that point: the rule in force is that `## The loop`, the section after it, starts before byte 19,000 (`docs/one-shot-run-design.md`, "Where the rules sit"; `docs/verification-report.md`, static checks). Measured on 2026-12-18: `## One subagent per sheet` starts at byte 15,641 and `## The loop` at 18,953. That leaves 47 bytes. Everything this design adds before `## The loop` (the kind argument, the per-kind table, a `Kind:` line in the form, a row in the `auto` table) has to be paid for. How, in this order (my call, reordered after the second review): the rules of steps 5 and 8 that belong to one kind leave `SKILL.md` for that kind's page rules (see "What the page rules hold"), which frees room before `## The loop` instead of using it; the per-kind table replaces "What you produce", which it contains; then the text of steps 1 to 10 is tightened. "Never", the preconditions, the `auto` table and `## One subagent per sheet` never leave that part. Last resort: the bodies of step 9 (the site) and step 10 (the report) move to sections after the cut, each behind a guard like the one of step 7: the session reads the section again from disk before it does the step.
- The site template is plain Markdown with `onBrokenLinks: 'throw'`: the build is the link check. It does not see a link written as plain text.
- `.peerdoc/` is outside git. It is the same on every branch of one clone, and absent from a fresh clone.

## Approaches

1. **An option on a renamed command, with each kind's page rules in files of their own.** Picked by the user. `SKILL.md` keeps the run. Each kind has a folder with its page rules and its Critic specifications. A run reads only the folder of its kind. One copy of the run logic, and a slot for the architecture kind later.
2. **A second command, `reference-doc`, with its own copy of the run.** The existing skill is not touched. But about 300 lines are duplicated and must be kept in step by hand, and a third kind makes a third copy. Not picked.
3. **An option, with "if functional / if reference" through one skill file.** The smallest change to write, the easiest for the model to confuse, on a file of 519 lines. Dropped.

The user rejected `/peerdoc:functional-doc reference`: the name says functional. Hence the rename.

## The command

```
/peerdoc:write-doc [kind] [language] [scope] [page path] [auto]
```

- **kind**: `functional` or `reference`, as a word on its own. A path that contains the word is a path. A module or feature named `functional` or `reference` cannot be given as a scope; the same rule as for `auto` (my call).
- **No kind word**: a page path under `docs/functional/` or `docs/reference/` gives the kind (my call, changed after the review: the path is not a guess). Otherwise the kind is asked. With `auto`, the run stops: `peerdoc: stopped: no kind given`.
- **Stops**, before step 3, so that no branch is created: both kind words given; a kind word and a page path under the other kind's folder.
- **language**, **scope**, **page path**, **auto**: as today.

`doc-audit` keeps its name. It checks pages and writes none: `write-doc` and `doc-audit` read as a pair.

## What each kind writes

| | functional | reference |
|---|---|---|
| Branch | `peerdoc/functional-doc` | `peerdoc/reference-doc` |
| Pages | `docs/functional/<module>/<feature>.md` | `docs/reference/<module>/<page>.md` |
| Map | `docs/functional/README.md` | `docs/reference/README.md` |
| Shared behaviour | a cross-cutting sheet, as today | `docs/reference/conventions.md`, when there is any |
| Open questions | `docs/functional/open-questions.md` | `docs/reference/open-questions.md` |
| Anomalies (not in the site) | `docs/functional-anomalies.md` | `docs/reference-anomalies.md` |
| Site | `docs-site/` | `docs-reference-site/` |
| Working files | `.peerdoc/` as today | `.peerdoc/reference/` |
| Commit messages | `docs(functional): …` | `docs(reference): …` |
| Kind marker | none, as today | `<!-- peerdoc:reference -->` on line 2 of every file under `docs/reference/` |

The functional column is today's, unchanged: a project already documented resumes as it is. The asymmetry of the working files is the price (my call). Moving `.peerdoc/<id>-plan.md` would lose the Decision Logs, which hold the findings already rejected.

Each kind is a separate run on its own branch. A project can have both. The site of each kind renders only its folder. The readers are not the same people.

**The kind marker** (my call, after the review). `docs/reference/` is a common place for hand-written pages. Every file a reference run writes there (pages, map, conventions, open questions) has `<!-- peerdoc:reference -->` on its line 2, right under the title, as `doc-audit` marks `docs/audit.md`. Precondition 6 reads line 2 (`sed -n 2p`): a file under `docs/reference/` without the marker is foreign, and the run stops. This needs no inventory, so it holds on a fresh clone.

The kind marker never moves. For `reference`, the not-approved marker goes on line 3, never on line 2; when the page is approved later, only the not-approved marker, its sentence and the ` (unverified)` flag are removed. After each subagent answer for a reference file, the session also checks that line 2 is the kind marker, on the file of the answer and on `docs/reference/open-questions.md` whenever that file exists: with subagents it is the page's subagent that writes and commits it (step 7, item 3). A missing marker stops the run at once, instead of failing precondition 6 on the next run. Inline, the session makes the same two checks before each commit. The three places of `SKILL.md` that say this for a sheet today are in the table of "The run".

## The shared inventory

`.peerdoc/inventory.md` serves both kinds.

```
functional: French fr
reference: English en

| module | feature | functional sheet | reference page | entry points | surface |
```

- One language line per kind that has run. Each kind keeps its own language: the business readers and the client developers need not read the same one.
- `entry points`: as today, for the functional sheets. `surface`: the elements of the reference page: endpoints (`POST /orders`), methods (`OrderService.Create`), symbols (`orders.Create`), commands, messages, keys.
- A run updates its own columns and keeps every other row and column as it is. A scoped run inventories its scope and keeps the other rows, as today.
- An inventory in today's form (one language line, four columns) is read as a functional inventory, and rewritten in the new form at the next setup (step 6b).
- **One row per page** (changed after the review). A row with `—` as its functional sheet has none, and a functional run skips it. That covers a row only a reference run needs (a health check) and the second and later parts of a split feature. The same in the other direction: a row with `—` as its reference page has no public surface (a scheduled task, a cross-cutting sheet on technical failures), and a reference run skips it. An empty cell means "not written yet"; `—` means "none".
- **An element marked `(missing)`** in a `surface` cell is known to be absent from its page: see "A page that meets an element the inventory does not have".
- **Step 5 adds the mark too** (added after the review of the plan). A later run's inventory that finds an element the code exposes, and that the row of an existing page lacks, adds it to that row marked `(missing)`: a project gains endpoints after its pages are approved. The inventory answer carries the mark, and the session writes it at step 6b.
- **Two things in the inventory decide whether an approved reference page is looped again**, beside what git says: a `(missing)` element in its row, and, for the conventions page, a kind of surface its cell lacks. Both are lost with `.peerdoc/` on a fresh clone: the page then counts as approved, as git says, until a review finds the element again. Only the session removes a mark or adds a kind to the conventions cell, and only after it has verified an `approved` answer (or, for the conventions cell, `kept unapproved` as well) or made the commit itself. A subagent never does: a failed pass or a dropped round limit can then never mark as done what is not. A subagent may add a mark, as "The run" says: that can only cause a loop, never skip one.
- **A reference page is known by its path**, `<module>/<page>`, where `<page>` is `<feature>` or `<feature>-<part>`. Everything that is per feature for a functional sheet is per page here: `<id>` in the working files (`<module>-<page>`), `{{FEATURE}}` in the specification, the heading in the anomalies file and in the open questions (`## <module> / <page>`), the state of the page.

**How a reference run splits the surface:**

1. If the inventory has modules and features, start from them. Each element goes to the feature that owns it.
2. If there is no inventory, look for the other kind's pages: in the working tree, then on the local branch `peerdoc/<other kind>-doc`, then on a remote-tracking branch of that name, whatever the remote is called (`git for-each-ref --format='%(refname:short)' "refs/remotes/*/peerdoc/<other kind>-doc"`). Read the split from the first found, read-only (`git ls-tree`, `git show`), without checking anything out. Several remotes have the branch: ask which; in `auto`, a stop. When a subagent does step 5 it cannot ask: it answers with the names of those branches and no table. The session, in `auto`, stops as for any inventory answer without its table; interactive, it asks, then starts the inventory subagent again with one more line in the form, `Split from: <branch>`. The same holds for a functional run that finds reference pages: it reads the modules and features from the page paths and leaves out `README.md`, `open-questions.md`, `conventions.md` and every `types.md` (my call).
3. If there is nothing, build the modules and features with the same rules as a functional run (step 5), so that a later functional run finds the split already made and keeps it.
4. **Each element is documented once.** When two features use it, the page of the feature that owns it documents it; the other page names it and links to that page if it exists.
5. **Surface with no feature** (a health check, metrics, a version endpoint) gets a page of its own in its module.
6. **Types that several pages use** (GraphQL types, shared message or schema types) get a page of their own in their module, `<module>/types.md`, with its row (my call).
7. **A page too large for one Critic pass is split**: `<module>/<feature>-<part>.md`, one row per part, each with its own elements. A first threshold: more than 15 elements (my call; to adjust from the measurements).

"As far as possible" means the code wins: the split follows the features, and gives way where the surface does not fit them.

## The run

`SKILL.md` keeps "The run" and its ten steps for both kinds. What changes:

- **Order at the start** (changed after the review). Preconditions 1 to 5. Then the kind: from the argument, from the page path, or asked; in `auto`, a stop. Then precondition 6, which reads the folders of the kind. Then step 2, the language.
- **Precondition 6** for `reference`: `docs-reference-site/`, if it exists, reads `../docs/reference`; every file under `docs/reference/` has the kind marker on line 2. For `functional`: as today.
- **Step 2.** The language comes from the existing pages of the kind, then from the argument, then from the kind's line in the inventory, then it is asked. An argument is never overridden by the inventory, which is untracked and may be stale. The `auto` table's Language row says the same; none of the three: stop.
- **Step 3**: the kind's branch, created from the current `HEAD` as today. A run started while the other kind's branch is the current one stops and asks, in both directions: the new branch would carry the other kind's commits (my call; in `auto`, a stop, added to the Branch row of the `auto` table).
- **Step 5** keeps what both kinds share: list the entry points, group them into features and features into modules, start from an existing inventory, the kebab-case names and their collisions, how to explore, who does the step in `auto`. A reference run with nothing to start from builds its split with these. What one kind adds leaves `SKILL.md` for its page rules: which features get a functional sheet; how a reference run splits the surface. The kind's page rules are read before this step, inline and by every subagent, whatever its role.
- **Step 6b** creates `.peerdoc/reference/` (`mkdir -p`) before it empties the run log there. For `reference`, the run log, the `*-spec.md` and `*-plan.md` files and `reviews/` are under `.peerdoc/reference/`; `.peerdoc/inventory.md` stays where it is for both kinds.
- **Step 6a**: the checkpoint shows the pages and, for `reference`, the conventions page and any split. Duration: no measurement yet. The checkpoint says so and gives the functional range as the only data.
- **Step 7**: the kind's page rules and spec. For `reference`, the conventions page goes first when it is part of the run (see "The conventions page"). The form's `Feature:` line and the commit message name the page, not the feature (`<module> / <page>`, `docs(reference): <page>`), so that the parts of a split feature do not collide. The form's `Entry points:` line is the page's row as `.peerdoc/inventory.md` has it at the moment the subagent is started, with the `(missing)` elements as plain elements of the page: they are what this loop is for. For the conventions page, the line gives the kinds of surface the page must cover after this run, not the ones the cell holds.
- **A page that meets an element the inventory does not have** (rewritten after the second review). The review of a reference page can report an element that the page's code exposes and that is on no page (see the specifications). The Builder checks it in the code, then:

  | The element belongs to | The Builder |
  |---|---|
  | this page | puts it on the page and in the row's `surface` cell |
  | a row whose page is not written yet | adds it to that row's `surface` cell |
  | a row whose page exists | adds it to that row's `surface` cell, marked `(missing)` |
  | no row | adds a row for it, with no page yet |

  In the last three cases the finding is recorded as rejected in the Decision Log, with that reason, and the element is added to `## Owned elsewhere` in the plan, so that the next round does not report it again. With subagents, the page's subagent makes these edits to `.peerdoc/inventory.md`: it is the one exception to "the inventory is not yours" in "If you are a subagent". The session reads the file again after each answer. A new row inside the scope joins the list of pages to write.

  **A page whose row holds a `(missing)` element is not looped again by this run** (my call; the reviewer asked): a run would otherwise reopen pages it has approved, with no bound a human agreed to. The report of step 10 lists these elements with their pages. The next run in whose scope the page is loops it again, like a page not approved. The session removes the mark when it has verified that the page is approved, and not before: a pass that fails, or a page dropped or kept unapproved, leaves it.
- **Step 8**: the kind's map spec.
- **Step 9**: the kind's site folder, and every placeholder of the template (see "The site").
- **Step 10**: the paths of the kind (anomalies file, site folder, its `github-pages.yml`). For `reference`, the `(missing)` elements and their pages, read from `.peerdoc/inventory.md` at that moment, not from memory, as the verdicts are read from the run log. The rule to paste, for `reference`: "If this change alters the public surface described in `docs/reference/`, update the affected page in the same change." When the other kind's site exists, in the tree or on the other kind's branch, the report says that both would compete for the repository's one GitHub Pages site.
- **The subagent form** gets a line `Kind: <functional | reference>`. The opening line says to read `SKILL.md` and the page rules of that kind.
- **`auto`**: one more row, "Kind: argument or page path; neither: stop". The row on foreign files names the folders of the kind.

**Shared sections that hold a functional rule today**, and what becomes of each:

| Where today | What it says | Becomes |
|---|---|---|
| "The loop", after item 5 (`SKILL.md:314`) | when you fix a sheet: the "Error cases" rule, "Where an item goes", the box | moves to `functional/page-rules.md`, "When you fix a sheet". `SKILL.md` says: the kind's page rules apply to every round |
| "Running it again" (`SKILL.md:332`) | a sheet looped again is first put in the form of "The sheet" (tables, box) | moves to `functional/page-rules.md`. `SKILL.md` says: put it in the form of the kind's page rules first |
| Step 5 (`SKILL.md:127-128`) | every feature with a business or regulatory rule gets a sheet; one cross-cutting sheet for technical failures | moves to `functional/page-rules.md`. The list of entry points and the grouping stay: both kinds use them |
| Step 8 (`SKILL.md:168`) | the map holds an interaction diagram and a glossary of business terms | the content of the map moves to each kind's page rules. `SKILL.md` keeps: links only to pages that exist, the loop, the commit, when to bring it up to date, never dropped, the peerdoc line |
| "The loop", item 2 (`SKILL.md:286-296`) | the plan has `## Entry points`, `## Source areas`, `## Decision Log` | the layout of the plan moves to each kind's page rules. `SKILL.md` keeps: the plan exists, and its `## Decision Log` is never rewritten |
| "The loop", a sheet kept unapproved (`SKILL.md:318`) | the not-approved marker goes on the line right after the title | for `reference`: on line 3, under the kind marker |
| "Running it again" (`SKILL.md:333`) | on a later approval, remove the marker | names the not-approved marker; the kind marker stays |
| The checks after an answer (`SKILL.md:264-266`) | "with no marker" | "with no `<!-- peerdoc:not-approved -->`"; for a reference file, line 2 is the kind marker |
| "Running it again" (`SKILL.md:329-330`), the `auto` row on a scope whose sheets are all approved (`SKILL.md:62`), the states of the inventory answer (`SKILL.md:519`) | a committed sheet with no marker is approved, and a later run skips it | for `reference`, an approved page whose row has a `(missing)` element, and an approved conventions page whose cell lacks a kind of surface of the run, are "to loop again", not skipped; the inventory answer gives that state |
| "Open questions" (`SKILL.md:470`) | for the business: the deductions and the "why" with no source | who it is for and what goes in it move to each kind's page rules. `SKILL.md` keeps: one section per page, written after approval, not reviewed |
| "If you are a subagent" (`SKILL.md:499`, `:519`) | the `sheet` role does not do "the inventory"; the inventory answer is a table of four columns | the `sheet` role does not do step 5, and edits `.peerdoc/inventory.md` only as "The run" says for a reference page; the answer has the six columns |
| "Anomalies", the commit hash (`SKILL.md:463`) | excludes `docs/functional`, `docs/functional-anomalies.md`, `docs-site` | excludes those and `docs/reference`, `docs/reference-anomalies.md`, `docs-reference-site` |
| "Never", step 7's re-read path, the `test -f` of the plugin root, the `unchanged` check, the `inventory` role | the branch `peerdoc/functional-doc`, the path `skills/functional-doc/`, `docs/functional/README.md` | the kind's branch and paths; `skills/write-doc/` |

Everything else in the run is unchanged for both kinds: the loop, the round limit, the not-approved marker, running it again, the no-commit fallback, the answer and the checks of a subagent.

## What the page rules hold

`<kind>/page-rules.md` is read before step 5 by the session and by every subagent. It holds everything one kind says that the other does not:

| | `functional/page-rules.md` | `reference/page-rules.md` |
|---|---|---|
| Inventory | which features get a sheet; the cross-cutting sheet | "How a reference run splits the surface"; "The public surface" |
| Where to look | "Where rules live" | "Where the surface lives" |
| The page | "The sheet", "Where an item goes", the tables, the box | the base frame, the table per surface, the rules of the page; the conventions page |
| Fixing and looping again | "When you fix a sheet"; the form to restore before a new loop | the same two, in its own terms |
| The plan | `## Entry points`, `## Source areas`, `## Decision Log` | `## Elements`, `## Source areas`, `## Owned elsewhere`, `## Decision Log`; for the conventions page `## Surface kinds`, `## Source areas`, `## Decision Log` |
| The map | overview, modules with links, interaction diagram, glossary | see `reference/map-spec.md` below |
| Open questions | for the business: deductions, a "why" with no source | for the maintainers: see "Anomalies and open questions" |

A reference page's subagent builds `## Owned elsewhere` by reading `.peerdoc/inventory.md`: the elements of the other rows that live in its source areas.

## The public surface

Every way something outside the project calls into it, or receives data from it. One rule decides, not a list: if a client written by someone else can depend on it, it is surface. Kinds met in practice:

| Surface | One section per | Inputs | Outputs and errors |
|---|---|---|---|
| HTTP API | route (method and path), admin and authenticated ones included | parameters, headers, body | statuses, bodies |
| gRPC | method of a service | request message | response message, status codes and details |
| GraphQL | query, mutation, subscription | arguments | fields with nullability, errors |
| WebSocket, server-sent events | channel or event | messages accepted | messages sent, close codes |
| Messages and events (queues, topics, webhooks sent) | message consumed or produced | payload consumed | payload produced, retries and dead letters the caller can see |
| Library | exported function, type, constant | parameters | returns, errors, panics, exceptions |
| Command-line tool | command | arguments, options, standard input | standard output and its formats, exit codes |
| Caller's configuration | key or environment variable | type, default, accepted values | what it changes, as the caller sees it |

- Code a language keeps private (a Go `internal/` package, a symbol not exported) is not surface.
- **`reference/page-rules.md` stays small** (after the review): one base frame, the HTTP one below, and this table of what differs per surface. Not eight full frames: every subagent pays for the file. A surface the table does not name gets the base pattern: inputs with types, required, defaults and constraints; outputs; errors; authentication; an example.
- A command-line tool's commands are also entry points of the functional sheets. The two do not overlap: the functional sheet says what the user achieves and the business rules; the reference page gives the exact options, formats and exit codes (my call: under "all public surface", the command line counts).
- **Configuration is surface only when the caller sets it** (my call, narrowed after the review): the configuration file and environment variables of a command-line tool the user runs, the options of a library. The deployment configuration of a service is not surface: database addresses, internal hosts, pool sizes, the names of secret variables. It is how the service is wired, and it would be published.

## The reference page

```markdown
# Create and list orders
<!-- peerdoc:reference -->

One or two sentences: what this part of the API is for, as the code shows it.

## POST /orders

Creates an order for the authenticated customer.

Authentication: bearer token with the scope `orders:write` (see [Conventions](../conventions.md)).

**Parameters**

| Name | In | Type | Required | Default | Constraints |
|---|---|---|---|---|---|

**Request body** (`application/json`)

| Field | Type | Required | Default | Constraints |
|---|---|---|---|---|
| `items[].quantity` | integer | yes | | 1 to 99 |

**Responses**

| Status | When | Body |
|---|---|---|

**Errors**

| Status | When | Body or code |
|---|---|---|

**Example**

(a request and its response, in code blocks; values illustrative, shape from the code)
```

This is the base frame. A library page has the same shape, one section per exported function or type: `## <name>`, the signature in a code block, one sentence, then **Parameters**, **Returns**, **Errors** (or panics, or exceptions, in the language's terms), **Example**. A type lists its exported fields and methods.

Rules, in `reference/page-rules.md`:

- **Exact, not plain.** Names, types, formats, patterns, limits and defaults as the code has them. Code is allowed: signatures, examples, field names. Nested fields are written as paths (`items[].quantity`).
- **The surface only.** No database, no internal service, no description of how a handler does its work. Behaviour is stated when the caller can see it: a side effect visible through the API, idempotency, an ordering of results.
- **One element, one place.** A page names the elements owned by another page and does not repeat them. It links to that page if it exists. If it does not exist yet, the element is named in plain text with the feature that owns it, and stays so: a later run does not restore the link. A page looped again gets the links to the pages that exist by then.
- **Shared behaviour goes to the conventions page**, when there is one. A page links to it and does not restate it. An element that departs from a convention says so on its own page.
- **An example for each callable** (a route, a method, a function, a command). None is required for a constant or a plain type.
- **A declared contract is a source, not the truth.** A `.proto` file, a GraphQL schema, an OpenAPI file already in the project: the page says what the code does. Where the code departs from the contract, the page says so in one line, as an anomaly the caller can see, and the mechanism goes to the anomalies file.
- **Fidelity, messages, intent, secrets, deductions**: as for a functional sheet.
- **A placeholder in angle brackets outside a code block is wrapped in backticks** (`` `<id>` ``, `` `List<T>` ``), or it vanishes when rendered. The rule is in both kinds' page rules: reference pages are full of them.
- **No collapsed box, no Rights or Thresholds tables, no six sections.** Those are functional rules.
- A table with no rows is left out. A section for an element with no input says so in one line.

Where the surface lives (replaces "Where rules live"): route tables and routers, handlers, middleware, request schemas and validators, serializers and response types, error mappers, the package's exports, `.proto` files and service implementations, GraphQL schemas and resolvers, socket and event handlers, producers and consumers with their message schemas, argument parsers, and for a tool or a library the loaders of its configuration.

## The conventions page

`docs/reference/conventions.md` holds what many elements share, so that pages do not repeat it:

| Surface | What it may hold |
|---|---|
| A server (HTTP, gRPC, GraphQL, sockets) | authentication, the error envelope, pagination, rate limits, versioning, content types, the base path if the code gives one |
| A command-line tool | global options, where the configuration is looked up, exit codes common to all commands, output conventions |
| A library | shared error types, cancellation and timeouts, safety for concurrent use |

- **It exists only when the code has such shared behaviour.** The inventory decides, and the checkpoint shows it. No empty page.
- **It is a row of the inventory like any page**: module `—`, feature `conventions`, its `surface` cell names the kinds of surface it covers (`HTTP, CLI`). So its state, a later run, and `conventions.md` given as a page path all work as for a page. `<id>` is `conventions`; the heading in the anomalies file and the open questions is `## conventions`; the commit is `docs(reference): conventions`; with subagents, `Role: sheet` and `Feature: conventions`.
- **It has its own specification**, `reference/conventions-spec.md`: the page specification excludes what this page contains. The loop takes that file, and no other, when the page is `docs/reference/conventions.md`; its placeholders are `{{LANGUAGE}}` and `{{SURFACE_KINDS}}`.
- **It states rules as general, and does not list the exceptions.** One sentence at its top says that an element's own page tells where it departs. An exception is the element's page's to state, and a missing one is a defect of that page. A list of exceptions here would be noise on a large API, and could not be complete in a scoped run.
- **When a run loops it** (my call; the reviewer asked):

  | The run | The conventions page |
  |---|---|
  | no scope, or a module or feature scope | looped first when it is missing, not approved, or its cell lacks a kind of surface that a page of this run has, even if it was approved |
  | a page path other than its own | not touched. A page that needs it names the convention in plain text, as for any page that does not exist |
  | its own path | looped, like any page named |

- **Its `surface` cell changes only when the page is committed**, approved or kept unapproved, and the session changes it: after it has verified the subagent's answer, or after its own commit when it writes inline or keeps the page unapproved itself at a round limit. A cell updated at step 6b, before a loop that then fails, would claim a kind the committed page does not cover, and the next run would skip it. Until then the kinds to cover travel in the form (see step 7) and in `{{SURFACE_KINDS}}`.
- The map must link it when it exists.

## The Critic's specifications for `reference`

All three carry over from the functional specification, in their own terms: the scope clause (read the file in full from the working tree, ignore the other files of the snapshot; the anomalies are those under `## {{FEATURE}}`, or `## conventions`, in `docs/reference-anomalies.md`, a heading that may end with ` (unverified)`), `{{LANGUAGE}}`, a deduction marked as one, "links to other pages are not checked", the anomalies file "not meant to be exhaustive", and the two sentences "this overrides the general review criteria you were given". Without those last ones peerloop's general criteria block on code smells (`docs/design.md`). Each says that `<!-- peerdoc:reference -->` on line 2 is expected and not under review. In all three, **an intent with no named source is blocking**, as in the functional specifications: a "why", or a statement about who uses the surface.

`reference/page-spec.md`, blocking:

1. **Fidelity.** A statement the code contradicts: a type, a requirement, a default, a constraint, a status or error code, a field name.
2. **Completeness of each element.** Every element of the plan is on the page. For each one, every input and output the code accepts or produces is on the page, and so is every error it can answer with a form of its own, and what it requires of the caller: authentication, a scope or a role, or that it needs none. An element that departs from a convention of the conventions page says so. Not expected: a generic failure handled the same way for every element; it belongs to the conventions page.
3. **Completeness of the page** (moved here from the map, after the review). The plan has three lists: `## Elements` (this page's), `## Source areas`, `## Owned elsewhere` (the elements the inventory gives to another page and that live in the same source areas). An element that the source areas expose, that belongs to this feature, and that is in neither list is a defect. This is the only check on the inventory, and it is made where the code is being read anyway.
4. **Examples.** An example the code would refuse, or would answer differently in shape.
5. **Secrets and deployment wiring.** A copied secret value. And, for a service: the address of a data store, an internal host, the name of a variable that holds one of its secrets. The page may be published. What the caller sets is not concerned: the token variable of a command-line tool is surface.
6. **Anomalies file.** Each entry for this page is real and has `path:line` evidence.

Remarks, never blocking: a description of how the code works inside, the order of sections, the form of the tables, wording, a missing example.

`reference/conventions-spec.md`, blocking: fidelity, meaning a convention the shared code does not implement as stated; secrets and deployment wiring, as above; an intent with no source; the anomalies entries. Not a defect: an element that departs from a convention. That is checked on the element's page.

`reference/map-spec.md`, blocking: every existing page is linked; no link to a page that does not exist; the conventions page is linked when it exists; nothing contradicted. The map holds: one paragraph on what the project exposes and through which kinds of surface, how a client reaches it when the code says so (a base path, an import path, a command name), the modules with links to their pages, the link to the conventions page, the peerdoc line. No glossary and no interaction diagram (my call). `open-questions.md` is neither required nor checked.

## Anomalies and open questions

`docs/reference-anomalies.md`: as for functional, outside the site. An endpoint that answers 500 to a bad input, a field accepted and ignored, a contract the code departs from.

`docs/reference/open-questions.md`: what the code cannot tell a client, written for the project's maintainers to answer: what is promised to stay stable, limits enforced outside the code (a gateway), whether a behaviour that looks accidental is meant. It is rendered in the site, like the functional one (my call: a client is better off knowing that a point is not settled).

## The site

The template stays one folder. Its placeholders, every one substituted at step 9 **for both kinds** when the template is copied:

| File | Placeholder | functional | reference |
|---|---|---|---|
| `docusaurus.config.js` | `__PROJECT_NAME__`, `__LOCALE__` | as today | as today |
| `docusaurus.config.js`, the comment of line 1 and `docs.path` | `__DOCS_PATH__` | `../docs/functional` | `../docs/reference` |
| `github-pages.yml`, `name:` | `__WORKFLOW_NAME__` | `Functional documentation` | `Reference documentation` |
| `github-pages.yml`, `paths:` (two entries), `working-directory:`, the upload `path:` | `__DOCS_DIR__`, `__SITE_DIR__` | `docs/functional`, `docs-site` | `docs/reference`, `docs-reference-site` |

`__PROJECT_NAME__` and `__LOCALE__` are replaced by the JSON encoding of the value, quotes included, as today. The four others are replaced by the plain text of the table, with no quotes added: `__DOCS_PATH__` already sits inside quotes in `docusaurus.config.js`, and the others are plain YAML values.

An existing `docs-site/` is not touched: it already has its values written in. `package.json` keeps its name in both.

## Files

- `skills/functional-doc/` becomes `skills/write-doc/` (`git mv`).
- `skills/write-doc/SKILL.md`: the run, for both kinds. Out of it: "The sheet" with "Where an item goes", the tables and the box, "Where rules live", and every functional rule of the table in "The run". Into it: the kind, the per-kind table, and the kind's paths wherever a functional path is written today.
- `skills/write-doc/functional/`: `page-rules.md` (what left `SKILL.md`: see "What the page rules hold"), `page-spec.md` (today's `sheet-spec.md`, renamed so that the loop names one file per kind, the conventions page apart; my call), `map-spec.md`. The texts are unchanged apart from the paths and file names in their maintainer notes, the one of "Where an item goes" (`SKILL.md:367`) included.
- `skills/write-doc/reference/`: `page-rules.md`, `page-spec.md`, `conventions-spec.md`, `map-spec.md`. New.
- `skills/write-doc/site/`: the placeholders above.
- `skills/doc-audit/SKILL.md`, step 2: names the new command. A directory leaves out the files under `docs/reference/` whose line 2 is `<!-- peerdoc:reference -->`, and only those: a hand-written page there is audited like any page. `skills/doc-audit/page-spec.md`: the path in its maintainer note.
- `README.md`: describes `/peerdoc:write-doc` and its two kinds, what each produces, the unattended command with a kind, "Keeping it current" with `/peerdoc:write-doc <kind> <page path>`, the known limit on links for both kinds, and `functional` and `reference` beside `auto` as words that cannot be a scope. No mention of the old name.
- `.claude-plugin/plugin.json`: the description.
- `docs/design.md`: a dated note pointing here.
- `docs/verification-report.md`: the checks below.

## Check before done

Static:

1. **Compaction.** Bytes of the new `SKILL.md` before `## The loop`: under 19,000. If step 9 or 10 moved after the cut, its guard is in the run.
2. **Functional texts unchanged.** `functional/page-spec.md` and `functional/map-spec.md` against today's files: only the maintainer notes differ. `functional/page-rules.md` against `SKILL.md` of today: every sentence of it comes from there, from the sections and the rows of the table in "The run"; only the maintainer notes and the headings that hold the moved rules are new.
3. **Manifests and placeholders.** `claude plugin validate`. `grep -o '{{[^}]*}}'` over the five specification files: only the agreed placeholders. After a site is created for each kind: no `__[A-Z_]*__` left in `docs-site/` or `docs-reference-site/`.

With the stand-in `peerloop`, no code sent anywhere:

4. **Functional, as before.** Checks 1 to 3 of `docs/one-shot-run-design.md` (stops, failed pass, round limit) under `/peerdoc:write-doc functional`. A project with an inventory in today's form: it is converted, and the run resumes on `peerdoc/functional-doc`. A fresh functional site is built from the template with its placeholders.
5. **The new stops and paths**, each on a fresh copy: `auto` with no kind; both kind words; a kind word against a page path of the other kind; a page path alone gives the kind; a reference run started on `peerdoc/functional-doc`, and the reverse; a file without the marker under `docs/reference/`; no inventory and functional sheets on a local branch, then on a remote-tracking branch only: the split is reused; a feature of more than 15 elements: one row, one heading and one set of working files per part; the reference site is built.
6. **The markers.** A reference page that reaches the round limit: line 2 is still the kind marker, line 3 the not-approved marker, the site builds, and the next run passes precondition 6. A subagent answer for a page whose line 2 is not the kind marker: the session stops. A page with an open question, written by a subagent: `docs/reference/open-questions.md` has the kind marker on line 2, and the session stops when it does not.
7. **`doc-audit` on a mixed folder.** `docs/reference/` holds a marked page and a hand-written one: only the marked one is left out.
8. **An element the inventory does not have.** The stand-in reports an element that belongs to another row, in each of the three cases of the table: the inventory is edited as the table says, the session reads it again, a new row in the scope is written in the same run, a `(missing)` element is in the report and its page is looped again by the next run. In that next run, a pass that fails, then a round limit: the mark is still in the inventory; it goes only when the page is approved.
9. **The conventions page.** A second kind of surface (a command line after an approved HTTP API): the page is looped again, first. The form names both kinds while the cell still names one. The same with a pass that fails: its `surface` cell has not changed. A run on one page path, with no conventions page: none is written.

With the real Critic, on public code:

10. **Known errors.** A reference page of an HTTP API, approved, then committed with three false statements: a wrong type, a field marked required that is optional, a status left out. Looped again by its path. Expected: round 1 asks for changes and names the three. This is the check of the claim in "Intent"; `doc-audit` has the same (`docs/verification-report.md`, check 11).
11. **Reference on an HTTP API**, one module, `auto`. Expected: the conventions page first; pages at the functional paths; no element on two pages; the marker on line 2. Measured: minutes and rounds per page, and the size of the inventory answer in the session.
12. **Reference on a library**, one package, the same. Expected as well: no conventions page if the library shares nothing, or one with library content.
13. **Reference on a declared contract**, gRPC or GraphQL, one service, the same.
14. **Both kinds in one project**: a reference run after a functional run reuses its split, and keeps the functional rows of the inventory.

## Left to the builder

- The wording of every new rule and spec.
- The test projects of checks 10 to 14: public code only, since it is sent to the Critic's service.
- How the stand-in `peerloop` is reused.
- How the text before `## The loop` is tightened, within the constraint.

## Not verified

- Whether the Critic checks a table of 20 fields as well as it checks a business rule. Check 10 gives one data point.
- Whether the split threshold of 15 elements fits a pass.
- The duration of a reference page.
- The surfaces that no check runs: WebSocket, messages and events, command line, caller's configuration, and whichever of gRPC and GraphQL check 13 does not take.
- Surface that the inventory misses and that sits in code no page covers: nothing finds it.
- Whether "belongs to this feature" in the page's completeness check is judged the same way by the Critic and the Builder when one file exposes the elements of many features (a shared router).
- The size of the session's context when the inventory of a large project lists every element.

## Review log

2026-12-18, the user: "HTTP API is an example, all public surface should be documented". gRPC, GraphQL, WebSocket, messages and the command line were non-goals; they are now surface. One rule decides what is surface, with a table of the kinds met.

2026-12-18, builder check by a subagent: five questions, settled as my calls. Three of the five answers did not survive the external review below: one row per feature, the map's check of the whole inventory, the restoring of links.

2026-12-18, external review asked by the user (Antigravity, Gemini 4 Neon High; it could read the repository, not run commands): 5 high findings, 9 medium, 5 low, 4 preferences. Each was checked against the repository. All 19 findings held at least in part and are taken:

- **Compaction (high).** The design named the wrong heading: it is `## The loop` that must start before byte 19,000. Measured: 18,953. The constraint and check 1 are corrected. The fallback that moved `## One subagent per sheet` above the run is dropped; steps 9 and 10 may move behind a guard instead.
- **Split features (high).** One row per feature left the parts with one anomalies heading, one set of working files and one state. Now one row per page, and everything per page.
- **The map's check of the inventory (high).** It ran after the pages, in a subagent that may not touch one. Moved to each page's review, with the lists of the plan. What it no longer covers is a non-goal and is listed under "Not verified".
- **Order of the kind and precondition 6 (high).** The kind is resolved after preconditions 1 to 5.
- **Restoring links (high).** No mechanism existed. The known limit of functional runs is accepted for both kinds.
- **Functional rules in shared sections; the branch guard and the fresh clone; the conventions page; the foreign-file test and the types page; the language order; the clauses of the specs and the content of the map; the site placeholders; the checks** (medium): each has its paragraph or table above.
- **Configuration (medium, security).** Narrowed to what the caller sets. A service's deployment configuration is out.
- **Low**: the page rules are read before step 5; the hardcoded paths are listed; "and the Critic" is dropped from approach 3; the edge cases of the arguments are stated; the rule to paste covers the whole surface; the open questions have an audience; contract drift takes one line on the page; the page rules stay one frame and a table.
- **Preferences taken**: one spec file name for both kinds; an example only for callables; a page path gives the kind. Not taken: a templated package name for the site.

Also corrected, found while checking: the design said a functional inventory covers the whole project whatever the scope. It does not: a scoped run inventories its scope and keeps the other rows. The reference run does the same.

2026-12-18, second external review, pasted by the user: 3 blocking findings, 4 important, 5 minor, one suggestion, two questions, four checks to add. Each was checked against `SKILL.md`. All hold and are taken, one of them in part:

- **The not-approved marker would have displaced the kind marker (blocking).** `SKILL.md:318` puts it on the line after the title, which is line 2. The three places that say so are now in the table of "The run", and the session checks line 2 after each answer.
- **Functional rules still in shared sections (blocking).** Five more than the first review found: step 5, step 8, the plan of the loop, the open questions, the subagent section. They are in the table, and "What the page rules hold" says where each goes. Taken in part on step 5: the list of entry points stays shared, configuration keys included. It is what features are grouped from, for both kinds, and it sits in an untracked file; what a reference page may publish is ruled by "The public surface" and by the page specification.
- **An element that belongs to an existing row; where `## Owned elsewhere` comes from (blocking).** The paragraph is now a table of four cases, and the page's subagent builds the list from the inventory.
- **Important**: deployment wiring is blocking in the page specification, and what an element requires of the caller is part of its completeness; the conventions page has its dispatch, its scope rules, a cell updated only on commit, and no list of exceptions; `doc-audit` leaves out reference files by their marker, not by folder; a reference run skips a row with `—` as its reference page; the remote-tracking branch is found whatever the remote is called.
- **Minor**: how each placeholder is substituted; `.peerdoc/reference/` is created; the `auto` rows; the form and the commit name the page; the README's reserved words; check 2; an intent with no source is blocking in the three specifications; the scope clause names the anomalies file and the marker.
- **The suggestion** is taken as the first way to make room before `## The loop`: the per-kind rules of steps 5 and 8 leave `SKILL.md`.
- **The two questions**, answered as my calls, for the user to confirm: an approved page found to lack an element is not looped again by the same run, it is reported and looped by the next one; a run on one page path does not write or loop the conventions page.
- **The checks** are added as 3 and 6 to 9.

2026-12-18, third external review, pasted by the user: 1 blocking finding, 2 important, 1 minor, one suggestion, two additions to the checks. All hold against `SKILL.md` and are taken:

- **The conventions subagent would not have known the new kind of surface (blocking).** Its cell is updated only on commit, and the form read the cell. The form now carries the kinds to cover.
- **The `(missing)` mark could be removed before the page was approved; nothing made a run loop such a page; the report relied on memory (important).** The mark goes only on a verified approval; the skip rules and the inventory answer know the state; step 10 reads the inventory.
- **The marker of `open-questions.md` was checked only when the session wrote it (important).** It is checked after every answer.
- **Several remotes, when a subagent does step 5 (minor).** It answers with their names; the session asks and starts it again.
- **The suggestion** is taken as a rule: the session alone changes the two inventory states that decide a loop, and only after a verified answer or its own commit.
- The reviewer found the two calls of the second review sound.

2026-12-18, the user approved the design ("approved, go ahead"), the two calls of the second review included: an approved page found to lack an element is not reopened by the same run; a run on one page path leaves the conventions page alone.

2026-12-18, while planning (`docs/write-doc-plan.md`), three additions, none of which changes a decision: checks 11 to 13 run on a fixture written for the bench, which has every kind of surface and planted defects, and no real public project is measured (the user's decision, the same day); step 7 gets a guard for an inline run that no longer has the page rules in front of it; the table of "A page that meets an element the inventory does not have" also applies to an element the Builder meets itself while writing.

2026-12-18, external review of the plan, pasted by the user: 2 blocking findings, 4 important, 5 minor, one suggestion, one question. All checked against the bench and `SKILL.md`; ten taken, one not needed. Fixed in the plan: the bench script copied the wrong project for the new kinds, and a checkout left the site's files untracked; the case of the missing element could be decided before the review spoke, so its expectations now hold on every path and the bench records which path fired; the stop on the marker of `open-questions.md` has its case; paths and commit messages that the place-by-place table had left functional; the planted errors sit in one section; the fixture's catalog is one feature. Not needed: the additions of the plan were already in this log (the entry "while planning").

One finding changed this design: nothing said what step 5 does when a later run finds a new element on a feature whose page is approved. It now adds the `(missing)` mark ("The shared inventory"). The reviewer's question (hide the planted routes, or accept that they may be found early) is answered by that rule: found early or late, the inventory ends the same.
