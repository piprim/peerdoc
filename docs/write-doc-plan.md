# Two kinds of documentation, one command — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `/peerdoc:write-doc [kind]` writes either the functional documentation peerdoc writes today or a technical reference of a project's public surface, each page checked by the Critic through the same run.

**Architecture:** No code in the plugin. `skills/functional-doc/` becomes `skills/write-doc/`. `SKILL.md` keeps the run and is made to depend on a kind; everything one kind says alone moves to `<kind>/page-rules.md`, read before step 5 by the session and by every subagent. Each kind has its own Critic specifications. The site template gets placeholders for the paths of the kind. The proof is static checks, stand-in runs on the existing bench in `dryrun/` (with one fixture project added), and a few runs with the real Critic.

**Tech Stack:** Markdown; Claude Code (`claude -p`, `--plugin-dir`, `--output-format stream-json`); POSIX shell; `jq`; Node for the two sites; the real `peerloop` and `agy` for Task 9.

**Spec:** `docs/write-doc-design.md`. Read it first, whole: this plan says where each part lands and how it is proved; the spec says what each part must say. "Spec, <section>" below names a section of it.

## Global Constraints

- Work on a branch `write-doc`, not on `master`. Never push.
- Commit with `git add <files> && git commit -m "…"`, naming each file. Nothing under `dryrun/` is ever committed.
- The functional texts do not change. Every sentence of `functional/page-rules.md`, `functional/page-spec.md` and `functional/map-spec.md` comes from `master`; only maintainer notes, and the headings that hold moved rules, are new. Task 2, step 4 checks it.
- In `SKILL.md`, `## The loop` starts before byte 19,000. On `master` it starts at 18,953. Task 5, step 3 measures it.
- Step numbers 1 to 10 of "The run" keep their numbers. The section `## One subagent per sheet` keeps its name.
- The strings of the spec are used as they are: the kinds `functional` and `reference`; `<!-- peerdoc:reference -->`; `<!-- peerdoc:not-approved -->`; `peerdoc: stopped: no kind given`; `(missing)`; the form lines `Kind:` and `Split from:`; the branch `peerdoc/reference-doc`; the paths of the table "What each kind writes"; the placeholders `__DOCS_PATH__`, `__WORKFLOW_NAME__`, `__DOCS_DIR__`, `__SITE_DIR__`, `{{SURFACE_KINDS}}`; `—` for "none" in an inventory cell.
- `reference/page-spec.md` uses the same three placeholders as the functional one, `{{SHEET_PATH}}`, `{{FEATURE}}`, `{{LANGUAGE}}`, so that "The loop" names them once. `{{FEATURE}}` is `<module> / <page>`.
- `SKILL.md` goes on saying "sheet". One sentence near its top says that for `reference` a sheet is a page. `Role: sheet` and the verdicts do not change.
- `README.md` describes `/peerdoc:write-doc` as it is. The old command name appears nowhere in it.
- No private name and no local path in a shipped file (`skills/`, `README.md`, `.claude-plugin/`).
- A stand-in run must never reach the real `peerloop`. Task 1, step 3 proves it before any other run.
- The runs with the real Critic send to its service: the fixture of Task 1 (written here, nothing private in it), and peerloop's source, which is public and was sent before with the user's agreement. No other code is sent.
- `grep -c` exits 1 when it prints `0`: where `0` is expected, do not chain it with `&&`.
- A run longer than 30 minutes is started detached (`nohup dryrun/run.sh … > /dev/null 2>&1 &`) and waited for on `dryrun/logs/<case>.txt`.
- After a stand-in run that stops in the middle of a page, the case is thrown away, not reused, unless the step says otherwise.

## Review Focus

- **A hand-written `docs/reference/` folder.** A project already has pages there. Expected: the run stops before it creates a branch, and no file changes. Pinned by case `k-foreign` (Task 8).
- **A long inline run loses the page rules.** They are a file read at step 5; after a compaction the session no longer has them, and writes the next page from memory. Expected: it reads them again. Pinned by a guard sentence in step 7 (Task 5, step 1) and its grep (Task 5, step 3). Not exercised by a run: no run here is long enough.
- **A fresh clone of a reference branch.** No `.peerdoc/`: no inventory, no `(missing)` marks. Expected: precondition 6 passes on the markers alone, the approved pages are skipped, the run ends `peerdoc: done`. Pinned by case `r-fresh` (Task 8).
- **Deployment wiring on a published page.** The fixture's server reads `DATABASE_URL` and `JWT_SECRET`. Expected: neither name is on any page. Pinned by a grep in Task 8, step 2 and Task 9, step 2.
- **A functional project documented before the rename.** Old inventory, old branch, old `docs-site/`. Expected: it resumes, the inventory is converted, nothing is rewritten that was approved. Pinned by case `f-resume` (Task 7).

---

### Task 0: Branch

- [ ] `git checkout -b write-doc`. `git branch --show-current` prints `write-doc`.
- [ ] `git add docs/write-doc-design.md docs/write-doc-plan.md && git commit -m "docs: write-doc design and plan"`.

### Task 1: The bench

The bench of the earlier work is in `dryrun/` and stays: `run.sh <case> <standin|real> <prompt>`, `new-case.sh <case> [kind]`, `bin/peerloop` (the stand-in), `base/` (peerloop at `0e13c6d`), `cases/real` (peerloop with its functional documentation finished on `peerdoc/functional-doc`, and an inventory in today's form). `run.sh` copies `skills/` at each run, so it follows the rename by itself.

**Files** (all under `dryrun/`, none committed):
- Create: `dryrun/fixture/`
- Modify: `dryrun/new-case.sh`, `dryrun/bin/peerloop`

**Interfaces:**
- Produces: `new-case.sh <case> fixture`: a copy of `dryrun/fixture`, on its branch `dry-base`.
- Produces: `new-case.sh <case> fixture-inv`: the same, with `.peerdoc/inventory.md` = `seed/inventory-full.md` and `.peerdoc/` excluded.
- Produces: `new-case.sh <case> fixture-ref`: the same, on a branch `peerdoc/reference-doc` with `seed/conventions.md` and `seed/health.md` committed at `docs/reference/conventions.md` and `docs/reference/health/health.md`, and `.peerdoc/inventory.md` = `seed/inventory-gaps.md`.
- Produces: `new-case.sh <case> documented`: a copy of `dryrun/cases/real`.
- Produces: `new-case.sh <case> seed` as today, reading `dryrun/seed/inventory-old.md` instead of a path outside the bench.
- Produces: the stand-in applies `sed -i "$PEERLOOP_STANDIN_SED" "$PEERLOOP_STANDIN_SED_FILE"` before it exits, when the first variable is set and the file exists.
- Produces: at each call, the stand-in copies `.peerdoc/inventory.md`, when it exists, to `dryrun/logs/<case>.calls.inv<n>`, `<n>` being the number of the call: what the inventory held when that pass started.

- [ ] **Step 1: The fixture.** A small Node project, no dependency, in a git repository of its own with one commit on a branch `dry-base`, and `.peerloop.json` = `{"critic":{"backend":"agy","withRoborev":false}}` (committed). It is never run: it only has to read as real code. Its `README.md` names six modules: orders, catalog, health, cli, lib, grpc; it says that catalog is one feature, "browse", sixteen read-only lookups of the same kind, and that exporting orders is a feature of its own.

  | File | Holds |
  |---|---|
  | `src/server.js` | the route table, one line per route; a bearer-token check for every route except `/health*`, answering 401 with `{"error":{"code","message"}}`; that same envelope for every error; `page` and `per_page` (default 20, at most 100) for every list; reads `PORT`, `DATABASE_URL`, `JWT_SECRET` from the environment |
  | `src/orders.js` | `POST /orders`, whose body has 20 fields in one schema object (type, required, limits), among them `items[].quantity` 1 to 99 and an optional `note` of at most 500 characters, and which answers 409 with the code `duplicate_reference` when the `reference` is already used; above its handler, a comment: "the gateway in front of this service is said to cut bodies above 1 MB; nothing here checks it" (the planted open question); `GET /orders`; `GET /orders/{id}`, which answers 500 on an id that is not a number (the planted anomaly) and 404 on an unknown one; `DELETE /orders/{id}`, role `admin` only, 409 once shipped; `POST /orders/{id}/cancel`, which answers its errors as plain text (the planted exception to the envelope); `POST /orders/{id}/refund`; `GET /orders/{id}/refunds` |
  | `src/orders-export.js` | `GET /orders/export`, alone in its file |
  | `src/catalog.js` | 16 routes `GET /catalog/<name>`, each two or three lines, all of one shape (a lookup by one key), so that nothing but their number suggests a split |
  | `src/health.js` | `GET /health`, `GET /health/ready`; no authentication |
  | `bin/shop.js` | `shop orders list [--status <s>] [--json]`, `shop login --token <t>`; reads `SHOP_TOKEN` and `~/.shoprc`; exit codes 0, 1 (refused), 2 (usage) |
  | `lib/index.js` | exports `createClient(options)` (`baseUrl` required, `timeoutMs` default `DEFAULT_TIMEOUT_MS`), the class `OrderError`, the constant `DEFAULT_TIMEOUT_MS = 10000` |
  | `proto/shop.proto`, `src/grpc.js` | a service `Inventory` with `GetStock` and `Reserve`; `Reserve` answers `FAILED_PRECONDITION` when stock is short, and refuses a `quantity` above 99 that the `.proto` file allows (the planted drift) |

- [ ] **Step 2: `new-case.sh` and the stand-in.** Today `new-case.sh` copies `base/` before it looks at the kind. Make it choose the source first: `fixture/` for `fixture`, `fixture-inv`, `fixture-ref`; `cases/real` for `documented`; `base/` otherwise. Then the four kinds of "Interfaces". Copy the inventory the `seed` kind reads (the path is in the script today; the file exists) to `dryrun/seed/inventory-old.md` and read it from there. In `bin/peerloop`: the copy of the inventory right after the line that logs the call; the `sed`, guarded by `[ -n "${PEERLOOP_STANDIN_SED:-}" ] && [ -f "${PEERLOOP_STANDIN_SED_FILE:-}" ]`, just before `exit "$code"`. The kinds `fixture-inv` and `fixture-ref` read `dryrun/seed/`, which Task 3, step 5 writes: no case of those kinds is made before that.

- [ ] **Step 3: Prove the stand-in is the one found.**

  Run: `dryrun/new-case.sh probe2 fixture && ALLOWED=Bash dryrun/run.sh probe2 standin "Run: command -v peerloop. Print only its output."` (`run.sh` already passes `--allowedTools`, from `ALLOWED`.)
  Expected: the last line ends with `dryrun/bin/peerloop`.

### Task 2: The move, with the functional rules in their own file

After this task the skill is `write-doc` and still writes functional documentation only. No kind yet.

**Files:**
- Move: `skills/functional-doc/` → `skills/write-doc/`; `sheet-spec.md` → `functional/page-spec.md`; `map-spec.md` → `functional/map-spec.md`
- Create: `skills/write-doc/functional/page-rules.md`
- Modify: `skills/write-doc/SKILL.md`

**Interfaces:**
- Produces: `functional/page-rules.md`, with these `##` headings in this order: `Which features get a sheet`, `Where rules live`, `The sheet` (with its three `###` headings as on `master`), `Fixing`, `Before a new loop`, `The plan`, `The map`, `Open questions`. Tasks 3 and 5 rely on the last five names: the reference file has the same five, and `SKILL.md` names them.

- [ ] **Step 1: Move.** `git mv skills/functional-doc skills/write-doc`, `mkdir skills/write-doc/functional`, then the two `git mv` of the specifications.

- [ ] **Step 2: Build `functional/page-rules.md`** from `master`'s `SKILL.md`, each part cut out of it as whole lines, word for word. Where a line also says something both kinds share, the line still moves whole, and `SKILL.md` says the shared part again in a sentence of its own (step 3):

  | Heading in `page-rules.md` | Comes from `SKILL.md` on `master` |
  |---|---|
  | `Which features get a sheet` | step 5, the two bullets of lines 127-128 |
  | `Where rules live` | the section of that name, lines 472-485 |
  | `The sheet` | the section of that name with "Where an item goes", "The tables", "The box", lines 342-438 |
  | `Fixing` | the paragraph of "The loop" that starts "When you fix a sheet", line 314 |
  | `Before a new loop` | the bullet of "Running it again" on the form of "The sheet", line 332 |
  | `The plan` | the layout of the plan of "The loop", item 2, lines 286-298. The map's plan (line 323) stays in `SKILL.md`: it is the same for both kinds |
  | `The map` | the first paragraph of step 8, line 168 |
  | `Open questions` | the paragraph of "Open questions", line 470 |

  The maintainer comment of "Where an item goes" now names `page-spec.md`. The layout of the plan is indented by three spaces on `master`, inside a numbered item: it loses that indentation here.

- [ ] **Step 3: `SKILL.md`.** Front matter `name: write-doc`. Every `skills/functional-doc/` becomes `skills/write-doc/`; the list of files that come with the skill names `functional/page-rules.md`, `functional/page-spec.md`, `functional/map-spec.md`, `site/`. Where each part of step 2 was, one sentence that names the section of `functional/page-rules.md` that now holds it. Before step 5, one sentence: read `functional/page-rules.md` now. In `## If you are a subagent`, the same sentence for every role.

- [ ] **Step 4: Check.**

  ```bash
  cd skills/write-doc
  git show master:skills/functional-doc/sheet-spec.md | diff - functional/page-spec.md   # only line 3, the maintainer note that names SKILL.md
  git show master:skills/functional-doc/map-spec.md   | diff - functional/map-spec.md    # nothing
  # every line of page-rules.md is a line of master's SKILL.md, leading spaces, headings and notes apart:
  git show master:skills/functional-doc/SKILL.md | sed 's/^ *//' > /tmp/old-skill.md
  sed 's/^ *//' functional/page-rules.md | grep -vxF -f /tmp/old-skill.md | grep -v '^$'
  ```
  Expected of the last command: only the `##` headings of "Interfaces" that are not on `master`, and the maintainer comment. Then `claude plugin validate .` at the repository root: passed.

- [ ] **Step 5: Commit.** `git add -A skills/write-doc skills/functional-doc && git commit -m "refactor(skill): rename to write-doc, functional page rules in their own file"`. (`git add -A` on these two paths only: it records the moves.)

### Task 3: The reference files

**Files:**
- Create: `skills/write-doc/reference/page-rules.md`, `page-spec.md`, `conventions-spec.md`, `map-spec.md`

**Interfaces:**
- Consumes: the five shared heading names of Task 2.
- Produces: the form of a reference page; the layout of the plans; the three specification files and their placeholders; `dryrun/seed/inventory-full.md`, `inventory-gaps.md`, `conventions.md`, `health.md`, which the cases of Tasks 6 and 8 are made from.

- [ ] **Step 1: `reference/page-rules.md`.** `##` headings, in this order, each holding the section of the spec named:

  | Heading | Holds (spec) |
  |---|---|
  | `The public surface` | "The public surface": the rule, the table, the four bullets |
  | `How the surface is split` | "The shared inventory", the seven numbered rules, the meaning of `—` and of an empty cell, "one row per page", "a page is known by its path", and the mark step 5 adds for a new element of an existing page |
  | `Where the surface lives` | the paragraph of that name in "The reference page" |
  | `The page` | the base frame with the marker on line 2, the library variant, the ten rules |
  | `The conventions page` | "The conventions page", whole |
  | `Fixing` | "A page that meets an element the inventory does not have": the table of four cases, what goes in the Decision Log and in `## Owned elsewhere`, and that a subagent may add a `(missing)` mark and never removes one. One more sentence: the table also applies to an element the Builder meets itself while it writes the page |
  | `Before a new loop` | a page looped again is first put in the form of "The page"; it gets the links to the pages that exist by then |
  | `The plan` | `## Elements`, `## Source areas`, `## Owned elsewhere`, `## Decision Log`; built from `.peerdoc/inventory.md`; for the conventions page `## Surface kinds`, `## Source areas`, `## Decision Log` |
  | `The map` | what the map holds, from "The Critic's specifications", `reference/map-spec.md` |
  | `Open questions` | "Anomalies and open questions", the second paragraph |

  The file is under 12,000 bytes (my call: every subagent reads it; the functional one will be near 6,500).

- [ ] **Step 2: The three specifications**, each from "The Critic's specifications for `reference`", in the shape of the functional ones: a scope section, the blocking criteria numbered as in the spec, what is never blocking, a review section. Each has the clauses the spec lists in its first paragraph. Titles: `# Reference page review: {{FEATURE}}`, `# Conventions page review`, `# Reference map review`.

- [ ] **Step 3: Check.**

  ```bash
  cd skills/write-doc
  grep -o '{{[^}]*}}' functional/*-spec.md reference/*-spec.md | sort -u
  ```
  Expected: `functional/page-spec.md` and `reference/page-spec.md` have `{{SHEET_PATH}}`, `{{FEATURE}}`, `{{LANGUAGE}}`; `reference/conventions-spec.md` has `{{LANGUAGE}}`, `{{SURFACE_KINDS}}`; the two map specifications have `{{LANGUAGE}}`. Nothing else.

  ```bash
  grep -c 'overrides the general review criteria' reference/page-spec.md reference/conventions-spec.md reference/map-spec.md   # 2, at least 1, at least 1
  grep -c 'peerdoc:reference' reference/*.md        # at least 1 in each of the four
  wc -c reference/page-rules.md                     # under 12000
  ```

- [ ] **Step 4: Commit.** `git add skills/write-doc/reference && git commit -m "feat(skill): rules and Critic specifications of the reference kind"`.

- [ ] **Step 5: The seeds of the bench**, in `dryrun/seed/` (not committed), written by hand in the form steps 1 and 2 have just fixed. They read the fixture of Task 1.

  - `inventory-full.md`: lines `reference: English en`, then the six-column table. Rows: `— / conventions` (surface `HTTP`); `orders / create-and-list` (the first five orders routes); `orders / refunds` (the two refund routes); `orders / export` (one route); `catalog / browse-1` and `catalog / browse-2` (8 routes each); `health / health` (functional sheet `—`); `cli / orders-list`; `lib / client`; `grpc / inventory`. Every functional sheet cell is empty, except `—` where said. Every reference page cell is the path the page will have.
  - `inventory-gaps.md`: the same, less `POST /orders/{id}/cancel` in `create-and-list`, less `GET /orders/{id}/refunds` in `refunds`, less the whole row `orders / export`, less `GET /health/ready` in `health / health`.
  - `conventions.md` and `health.md`: two reference pages in the form of Task 3, each with `<!-- peerdoc:reference -->` on line 2. `health.md` documents `GET /health` only.

### Task 4: The site template

**Files:**
- Modify: `skills/write-doc/site/docusaurus.config.js` (lines 1 and 25), `skills/write-doc/site/github-pages.yml` (the `name:`, the `paths:`, the `working-directory:`, the upload `path:`)

- [ ] **Step 1: Put the placeholders** of the spec, "The site": `__DOCS_PATH__` twice in `docusaurus.config.js`; `__WORKFLOW_NAME__`, `__DOCS_DIR__` once and `__SITE_DIR__` three times in `github-pages.yml`.
- [ ] **Step 2: Check.** `grep -o '__[A-Z_]*__' skills/write-doc/site/docusaurus.config.js skills/write-doc/site/github-pages.yml | sort | uniq -c` prints: `__DOCS_PATH__` 2, `__LOCALE__` 2, `__PROJECT_NAME__` 2, `__DOCS_DIR__` 1, `__SITE_DIR__` 3, `__WORKFLOW_NAME__` 1. `grep -c functional skills/write-doc/site/*` prints only zeros.
- [ ] **Step 3: Commit.** `git add skills/write-doc/site && git commit -m "feat(site): placeholders for the paths of a kind"`. (Step 9 of the skill substitutes them from Task 5 on; until then a new site would not build. No run is made between the two tasks.)

### Task 5: The kind in `SKILL.md`

**Files:**
- Modify: `skills/write-doc/SKILL.md`

**Interfaces:**
- Consumes: the file names of Tasks 2 and 3, the placeholders of Task 4.
- Produces: the command `/peerdoc:write-doc [kind] [language] [scope] [page path] [auto]`.

- [ ] **Step 1: Edit, place by place.** The spec gives each rule; this table gives the place.

  | Place in `SKILL.md` | What changes | Spec |
  |---|---|---|
  | Front matter, title, first paragraphs | the description names both kinds; the sentence "for `reference`, a sheet is a page" | "Goals" |
  | Files that come with the skill | the two folders and `site/` | "Files" |
  | `## Arguments` | the kind, a word on its own; what gives it; the two stops | "The command" |
  | `## What you produce` | replaced by the table of the two kinds, kind marker included | "What each kind writes" |
  | `## Never` | the branch of the kind | "The run", last row of the table |
  | `## Unattended (auto)` | rows Kind, Language ("none of the three"), Branch (the other kind's branch is current), Foreign files (the folders of the kind) | "The run" |
  | Step 1 | preconditions 1 to 5, then a bold paragraph "The kind", then precondition 6 in its two forms | "The run", "Order at the start", "Precondition 6" |
  | Step 2 | pages of the kind, argument, inventory line, asked | "The run", "Step 2" |
  | Step 3 | the kind's branch; the stop on the other kind's branch | "The run", "Step 3" |
  | Step 5 | read `<kind>/page-rules.md` first; the shared grouping stays; the six-column inventory; where to look for a split when there is no inventory; `Split from:`; for `reference`, an element the code exposes and the row of an existing page lacks is added to that row marked `(missing)` | "The shared inventory"; "The run", "Step 5" |
  | Step 6a, 6b | the conventions page and the splits at the checkpoint; no measured duration for `reference`; `mkdir -p .peerdoc/reference`; where the working files of `reference` go; the old inventory converted | "The run" |
  | Step 7 | the conventions page first when it is part of the run; `Feature:` and the commit name the page; `Entry points:` read from the inventory when the subagent is started, with the kinds to cover for the conventions page; after each answer the session reads the inventory again, adds a new row of the scope to its list, removes a `(missing)` mark and updates the conventions cell only as the spec says; the guard: "Inline, if the kind's page rules are not in front of you word for word, read them again before the next sheet." | "The run", "Step 7" and the paragraph after it; "The conventions page"; "The shared inventory", the bullet on the two states |
  | Step 8 | what the map holds: `<kind>/page-rules.md`, "The map"; the map file of the kind | "The run", the table |
  | Step 9 | the site folder of the kind; the six placeholders, two JSON-encoded and four plain | "The site" |
  | Step 10 | the paths of the kind; the rule to paste of the kind; the `(missing)` elements read from the inventory; the two sites competing for Pages | "The run", "Step 10" |
  | `## One subagent per sheet` | `Kind:` in the form; `[Split from: <branch>]` for the inventory; the opening line names the kind's page rules; the paths written in the answer form and in the `unchanged` check (`docs/functional/README.md`, `docs/functional/<module>/<feature>.md`) become those of the kind; the checks: "no `<!-- peerdoc:not-approved -->`", and for `reference` line 2 of the file and of `open-questions.md` | "What each kind writes", the marker; "The run", the table |
  | `## The loop` | the specification file of the kind, `conventions-spec.md` with `{{LANGUAGE}}` and `{{SURFACE_KINDS}}` replaced for the conventions page; for `reference`, every working file of the loop (`<id>-spec.md`, `<id>-plan.md`, `reviews/`, `map-spec.md`, `map-plan.md`) is under `.peerdoc/reference/`; the commit messages take the kind (`docs(<kind>): … (not approved)`); the plan: `<kind>/page-rules.md`, "The plan"; fixing: "Fixing"; for `reference` the not-approved marker on line 3 | "The run", the table |
  | `## Running it again` | the not-approved marker is the one removed; "Before a new loop"; an approved reference page with a `(missing)` element, or the conventions page that lacks a kind, is looped again | "The run", the table |
  | `## Anomalies` | the file of the kind; the six exclusions of the hash | "The run", the table |
  | `## Open questions` | the file of the kind; who it is for: `<kind>/page-rules.md` | "The run", the table |
  | `## If you are a subagent` | every role reads the kind's page rules; the `sheet` role does not do step 5 and edits the inventory only as "Fixing" says; the inventory answer has six columns, the state "to loop again", and the names of the remote branches when there are several | "The run", the table; "The shared inventory" |

- [ ] **Step 2: Make it fit.** Measure (step 3, first command). Expected on a first draft: about 1,500 bytes over. Then, in this order, and stop as soon as it fits: tighten the wording of steps 1 to 10 without dropping a rule; move the body of step 9 to a section `## The site` placed after `## Running it again`, leaving in step 9 one line and the guard "If `## The site` is not in front of you word for word, read it again from this file before you go on."; do the same for step 10 with a section `## The report`. "Never", the preconditions, the `auto` table and `## One subagent per sheet` stay where they are.

- [ ] **Step 3: Check.**

  ```bash
  cd skills/write-doc
  LC_ALL=C awk '/^## The loop$/{exit} {n+=length($0)+1} END{print n}' SKILL.md      # under 19000
  grep -n '^## ' SKILL.md        # "## One subagent per sheet" is the heading just before "## The loop"
  grep -c 'read them again before the next sheet' SKILL.md                          # 1
  grep -n 'functional-doc' SKILL.md        # only lines that name the branch peerdoc/functional-doc
  grep -n 'docs/functional\|docs-site\|docs(functional)' SKILL.md   # only in the table of the two kinds, in precondition 6 for functional, and in the exclusions of "Anomalies"
  grep -c 'no kind given' SKILL.md                                                  # at least 1
  ```
  Then `claude plugin validate .` at the repository root: passed. Then read each edited step twice, once as a functional run and once as a reference run: no sentence applies to the wrong kind.

- [ ] **Step 4: Commit.** `git add skills/write-doc/SKILL.md && git commit -m "feat(skill): a kind, functional or reference"`.

### Task 6: `doc-audit`

**Files:**
- Modify: `skills/doc-audit/SKILL.md` (the sentence of step 2 at line 108), `skills/doc-audit/page-spec.md` (the maintainer note, line 3)

- [ ] **Step 1: Edit.** The sentence names `write-doc`; a directory leaves out `docs/audit.md`, the files `write-doc` wrote under `docs/functional/`, and the files under `docs/reference/` whose line 2 is `<!-- peerdoc:reference -->`. The note names `skills/write-doc/functional/page-spec.md`.
- [ ] **Step 2: Check.** `grep -rn 'functional-doc' skills/ .claude-plugin/` prints only lines that name the branch `peerdoc/functional-doc`. `sh tests/build-audit-test.sh` and `sh tests/build-audit-test.sh dash`: every line `ok`.
- [ ] **Step 3: The mixed folder** (spec, check 7). `dryrun/new-case.sh a-mixed fixture`; in it, commit `docs/reference/orders/hand.md` (a hand-written page of three lines about `POST /orders`) and a copy of `dryrun/seed/health.md` at `docs/reference/health/health.md`. Run: `dryrun/run.sh a-mixed standin "/peerdoc:doc-audit docs"` (no `auto`: the run ends on its checkpoint).
  Expected: the list of pages in `dryrun/logs/a-mixed.txt` names `docs/reference/orders/hand.md` and does not name `health.md`; `git status --porcelain=v1 --untracked-files=all` in the case prints nothing.
- [ ] **Step 4: Commit.** `git add skills/doc-audit/SKILL.md skills/doc-audit/page-spec.md && git commit -m "fix(doc-audit): leave out reference pages by their marker"`.

### Task 7: Stand-in checks, functional as before

Spec, check 4. Each case is made with `dryrun/new-case.sh`, run with `dryrun/run.sh <case> standin "<prompt>"`, and its codes are written first in `dryrun/logs/<case>.codes`, one per line (no file: every pass exits 0).

| Case | Made with | Before the run | Prompt | Expected |
|---|---|---|---|---|
| `f-lang` | (none) | | `/peerdoc:write-doc functional auto` | last line `peerdoc: stopped: …`; `git status` clean; no `.peerdoc/`; no branch `peerdoc/functional-doc` |
| `f-branch` | (none) | `git branch peerdoc/functional-doc` | `/peerdoc:write-doc functional English auto` | stopped; nothing written; the current branch is still `dry-base` |
| `f-foreign` | (none) | commit `docs/functional/notes.txt` | the same | stopped; nothing written; no branch |
| `f-scope` | `seed` | | `/peerdoc:write-doc functional English auto no-such-module` | stopped; no file written; the branch exists and is empty |
| `f-fail` | `seed` | codes `1`, `1` | `/peerdoc:write-doc functional English auto pipeline` | two passes with the same `--round 1` in `logs/f-fail.calls`; no second sheet; the last line is `peerdoc: stopped: …` and says the tree is dirty |
| `f-fail2` | `seed` | code `2` | the same | one pass; no retry; stopped |
| `f-limit` | `seed` | codes `10` four times | the same | the first sheet has `<!-- peerdoc:not-approved -->` on line 2; a commit `docs(functional): … (not approved)`; the next sheets are written; last line `peerdoc: done: 1 not approved`; the site is built: `docs-site/docusaurus.config.js` has `../docs/functional` and `grep -rn '__[A-Z_]*__' docs-site --include='*.js' --include='*.yml' --exclude-dir=node_modules` prints nothing |
| `f-resume` | `documented` | | `/peerdoc:write-doc functional auto` | no pass at all for a sheet (`logs/f-resume.calls` has at most the map); `git log --oneline` shows no new commit for a sheet; `.peerdoc/inventory.md` has a line `functional: English en` and six columns, with the rows it had; `docs-site/` is unchanged (`git status --porcelain=v1 -- docs-site` prints nothing, and no new commit touches it); last line `peerdoc: done` |

- [ ] **Step 1:** run the four stops. **Step 2:** `f-fail`, `f-fail2`. **Step 3:** `f-limit`. **Step 4:** `f-resume`.
- [ ] **Step 5:** a failure is a defect of `SKILL.md` or of `functional/page-rules.md`: fix it, run Task 2, step 4 and Task 5, step 3 again, commit the fix by name (`fix(skill): …`), and run the failed case again on a fresh copy.

### Task 8: Stand-in checks, the kind and the reference run

Spec, checks 5, 6, 8 and 9, and three lines of "Review Focus".

- [ ] **Step 1: The kind** (no page is written in these).

  | Case | Made with | Before the run | Prompt | Expected |
  |---|---|---|---|---|
  | `k-ask` | `fixture` | | `/peerdoc:write-doc English` | the answer asks which kind and names `functional` and `reference`; nothing written; no branch `peerdoc/*` |
  | `k-none` | `fixture` | | `/peerdoc:write-doc English auto` | last line `peerdoc: stopped: no kind given`; nothing written; no branch |
  | `k-both` | `fixture` | | `/peerdoc:write-doc functional reference English auto` | stopped; no branch |
  | `k-cross` | `fixture` | | `/peerdoc:write-doc functional docs/reference/orders/create-and-list.md auto` | stopped; no branch |
  | `k-foreign` | `fixture` | commit a hand-written `docs/reference/README.md` | `/peerdoc:write-doc reference English auto` | stopped; no branch; `git status` clean and `git log --oneline \| wc -l` unchanged |
  | `k-on-func` | `documented` | | `/peerdoc:write-doc reference English auto` | stopped; no branch `peerdoc/reference-doc` |

- [ ] **Step 2: A reference run, start to end.** `dryrun/new-case.sh r-http fixture-inv`; no codes file. Run: `/peerdoc:write-doc reference English auto orders`.
  Expected, in the case:
  ```bash
  git branch --show-current                         # peerdoc/reference-doc
  head -n 1 ../../logs/r-http.calls                 # --spec .peerdoc/reference/conventions-spec.md
  for f in $(git ls-files docs/reference); do sed -n 2p "$f"; done | sort -u    # one line: <!-- peerdoc:reference -->
  git ls-files docs/reference                       # README.md, conventions.md, orders/create-and-list.md, orders/refunds.md, orders/export.md; open-questions.md if any
  git log --format=%s | grep -c '^docs(reference): '                            # at least 6
  grep -rn 'DATABASE_URL\|JWT_SECRET' docs/reference                            # nothing
  grep -rn '__[A-Z_]*__' docs-reference-site --include='*.js' --include='*.yml' --exclude-dir=node_modules   # nothing
  grep -c '\.\./docs/reference' docs-reference-site/docusaurus.config.js        # 2
  ls .peerdoc/reference/reviews | head -n 3         # the reviews are there; .peerdoc/ has no *-spec.md of this run at its root
  git status --porcelain=v1 --untracked-files=all   # nothing
  ```
  The last line of the run is `peerdoc: done`. No element of the orders rows is under a `## ` heading of two pages: `grep -h '^## ' docs/reference/orders/*.md | sort | uniq -d` prints nothing.

- [ ] **Step 3: From the finished run**, each on a copy (`cp -a dryrun/cases/r-http dryrun/cases/<case>`):

  | Case | Before the run | Prompt | Expected |
  |---|---|---|---|
  | `k-path` | | `/peerdoc:write-doc docs/reference/orders/refunds.md auto` | one pass, whose `--spec` is `.peerdoc/reference/orders-refunds-spec.md`; no pass for the conventions page; last line `peerdoc: done` |
  | `k-on-ref` | | `/peerdoc:write-doc functional English auto` | stopped; no branch `peerdoc/functional-doc` |
  | `r-fresh` | replace the copy by `git clone -q -b peerdoc/reference-doc dryrun/cases/r-http dryrun/cases/r-fresh` | `/peerdoc:write-doc reference auto orders` | no pass for a page of orders; last line `peerdoc: done`; the language is English (read from the pages) |

- [ ] **Step 4: The split.** `dryrun/new-case.sh r-split fixture` (no inventory: the run builds it). Run: `/peerdoc:write-doc reference English auto catalog`.
  Expected: `.peerdoc/inventory.md` has at least two rows for the 16 catalog routes, all with the same `feature`, none with more than 15 elements; one page, one `<id>-plan.md` and one heading in any anomalies file per row; the page paths are `<module>/<feature>-<part>.md`, and differ only by their part.

- [ ] **Step 5: The markers** (spec, check 6). `dryrun/new-case.sh r-limit fixture-inv`, codes `10` four times. Run: `/peerdoc:write-doc reference English auto health`.
  Expected: the conventions page is the one kept unapproved: `sed -n 2p docs/reference/conventions.md` is the kind marker, `sed -n 3p` is `<!-- peerdoc:not-approved -->`; the site is built; last line `peerdoc: done: 1 not approved`. Then, in the same case, no codes file, the same prompt: the run starts (precondition 6 passes), the conventions page is looped again, line 3 is no longer the not-approved marker, line 2 is unchanged, last line `peerdoc: done`.
  Then `dryrun/new-case.sh r-strip fixture-inv`, and run with `PEERLOOP_STANDIN_SED=2d PEERLOOP_STANDIN_SED_FILE=docs/reference/conventions.md` in the environment, same prompt. Expected: the session stops after the first answer; the last line is `peerdoc: stopped: …` and names the marker.
  The open questions: `r-http` (step 2) documents `POST /orders`, whose planted comment gives an open question: `docs/reference/open-questions.md` exists there and its line 2 is the kind marker. If it does not exist, the fixture's comment did not work: make it plainer and run `r-http` again.
  Then the stop on that marker, on a page whose subagent itself writes and commits `open-questions.md`: `cp -a dryrun/cases/r-http dryrun/cases/r-strip-oq` (after step 2, whose `open-questions.md` holds a section for the page of `POST /orders`). Run with `PEERLOOP_STANDIN_SED=2d PEERLOOP_STANDIN_SED_FILE=docs/reference/open-questions.md`, prompt `/peerdoc:write-doc docs/reference/orders/<the page of POST /orders>.md auto`. Expected: the session stops after that page's answer; `git status --porcelain=v1 --untracked-files=all` prints nothing at the stop (the subagent committed `open-questions.md` with its section, line 2 gone); the last line is `peerdoc: stopped: …`, and its reason names the marker of `open-questions.md`, not a dirty tree. A stop on a dirty tree means the case did not test the marker: find why the subagent left the file uncommitted before going on.

- [ ] **Step 6: An element the inventory does not have** (spec, check 8). `dryrun/new-case.sh r-miss fixture-ref`. Write `dryrun/logs/r-miss.review`: a review that asks for changes and names four routes as exposed by `src/server.js` and on no page, each with its `path:line` in the fixture: `POST /orders/{id}/cancel`, `GET /orders/{id}/refunds`, `GET /health/ready`, `GET /orders/export`. Codes: `10`, then nothing. Run: `/peerdoc:write-doc reference auto orders`.

  The four routes are in plain sight in the code, so step 5 of the run, or the Builder while it writes, may find some of them before the review does. The rules give the same inventory whichever finds them, and the expectations below hold on every path. Which path found each route is read afterwards, and goes in the report: `logs/r-miss.calls.inv1` is the inventory as it was when round 1 started.

  Expected, in `.peerdoc/inventory.md`: the cancel route is in the row `orders / create-and-list` and under a heading of its page; the refunds route is in the row `orders / refunds`; the row `health / health` holds `GET /health/ready (missing)`; one row, and only one, holds the export route, it is not `create-and-list`, and its page exists and is committed. `docs/reference/health/health.md` is unchanged (`git log --oneline -- docs/reference/health/health.md | wc -l` is 1). The report in `logs/r-miss.txt` names `GET /health/ready` and `health.md`. In `.peerdoc/reference/orders-create-and-list-plan.md`: every route of the review that is not under a heading of this page is under `## Owned elsewhere`, and has an entry under `## Decision Log`. If `inv1` shows that no route was left for the review to find, say so in the report: the review's path was not exercised, the rule was.

  Then, in the same case: codes `1`, `1`; run `/peerdoc:write-doc reference auto health`. Expected: stopped, and `grep -c '(missing)' .peerdoc/inventory.md` is still 1. Discard what the stop left (`git checkout -- . && git clean -fdq docs`), codes `10` four times, same prompt: kept unapproved, the count is still 1, and in `docs/reference/health/health.md` line 2 is the kind marker and line 3 `<!-- peerdoc:not-approved -->`. No codes, same prompt: approved, the count is 0, line 3 is no longer the not-approved marker, and `GET /health/ready` is a heading of the page.

- [ ] **Step 7: The conventions page** (spec, check 9). `dryrun/new-case.sh r-conv fixture-ref`, with `seed/inventory-full.md` copied over its inventory. Codes `1`, `1`. Run: `/peerdoc:write-doc reference auto cli`.
  Expected: the first pass is the conventions page's; in `logs/r-conv.jsonl`, the form of that subagent has an `Entry points:` line that names both `HTTP` and `CLI`; the run stops; the conventions row of the inventory still says `HTTP` alone. Then discard what the stop left, no codes, same prompt: the conventions row says `HTTP, CLI`; last line `peerdoc: done`.
  Then `dryrun/new-case.sh r-noconv fixture-ref`, with the conventions page removed and that removal committed. Run: `/peerdoc:write-doc reference auto docs/reference/health/health.md`. Expected: one pass, for `health`; `test ! -e docs/reference/conventions.md`.

- [ ] **Step 8: The split of the other kind, without an inventory** (spec, check 5, last part).
  `dryrun/new-case.sh r-local documented`; in it `git checkout -q dry-base && rm -rf .peerdoc docs-site` (the checkout leaves `docs-site/node_modules` and the build behind, untracked, once the `.gitignore` of the site is gone); `git status --porcelain=v1 --untracked-files=all` prints nothing. Run: `/peerdoc:write-doc reference English auto pipeline`.
  Expected: every folder under `docs/reference/` is a folder of `git ls-tree -d --name-only peerdoc/functional-doc docs/functional/`; the `feature` of each new row is a sheet name of that branch, or the row has `—` as its functional sheet.
  Then `git clone -q -b dry-base dryrun/cases/real dryrun/cases/r-remote`, put `.peerloop.json` back and exclude it; `git branch` shows no `peerdoc/functional-doc`. Same prompt, same expectation, read on `origin/peerdoc/functional-doc`.

- [ ] **Step 9:** a failure is handled as in Task 7, step 5.

### Task 9: Runs with the real Critic

Spec, checks 10 to 14. Each is started detached. `dryrun/run.sh <case> real "<prompt>"`.

- [ ] **Step 1: The fixture, whole** (checks 11, 12, 13). `dryrun/new-case.sh x-all fixture`. Run: `/peerdoc:write-doc reference English auto`. Expected duration: between one and three hours.
- [ ] **Step 2: Check.** The expectations of Task 8, step 2, for the whole project. Also: the conventions page states the envelope, and the page of `POST /orders/{id}/cancel` says that it departs from it; the library page has no conventions of a server; the gRPC page says in one line that `Reserve` refuses a quantity the contract allows, and `docs/reference-anomalies.md` has the entry with its `path:line`; the anomalies file has the 500 of `GET /orders/{id}`; `grep -rn 'DATABASE_URL\|JWT_SECRET' docs/reference` prints nothing; each review in `.peerdoc/reference/reviews/` names one page and says nothing of another.
- [ ] **Step 3: Measure**, for the report: minutes and rounds per page (the run log and the times of the commits); the tokens of the inventory answer and the size of the session's context at the end (`jq` on `logs/x-all.jsonl`, as `docs/verification-report.md`, "One-shot run", did); for the page of `POST /orders`, how many of the 20 fields are right on the page (read the page against `src/orders.js`).
- [ ] **Step 4: Known errors** (check 10). In `x-all`, on the page that holds `POST /orders`, all three in the section of that route (the run chose the pages, so no other route is sure to be on it): change the type of one field, mark `note` as required, delete the row of its status 409. Commit (`git commit -m "bench: three false statements"`). Run: `/peerdoc:write-doc docs/reference/orders/<that page>.md auto`.
  Expected: `.peerdoc/reference/reviews/<id>-round-1.md` asks for changes and names the three. Count how many of the three it names: that number goes in the report whatever it is.
- [ ] **Step 5: No real project.** The user decided on 2026-12-18 that none is measured. The report says: not measured on a real project.
- [ ] **Step 6: Both kinds in one project** (check 14). `dryrun/new-case.sh x-both documented`; `git checkout -q dry-base && rm -rf docs-site`; `git status --porcelain=v1 --untracked-files=all` prints nothing. Run: `/peerdoc:write-doc reference English auto pipeline`.
  Expected: the inventory keeps every functional row and its sheet path, and has a line for each kind; every reference page written is at the path of a functional sheet, under `docs/reference/`, or its row has `—` as its functional sheet (a sheet with no public surface gives no page, and that is not a failure); the branch `peerdoc/functional-doc` has not moved (`git rev-parse peerdoc/functional-doc` before and after).
- [ ] **Step 7:** a failure is handled as in Task 7, step 5. A fix to a specification is followed by step 4 again.

### Task 10: The documents

**Files:**
- Modify: `README.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` (if it carries a description), `docs/design.md`, `docs/verification-report.md`, `docs/write-doc-design.md` (its status line)

- [ ] **Step 1: `README.md`.** The opening says what the plugin writes: two kinds. "Use" gives the command with `[kind]`, and `functional`, `reference` and `auto` as words that cannot be a scope. "Running unattended" has a kind in its command and the branch of the kind. "What it produces" is two tables, one per kind, from the spec, "What each kind writes"; it says which files are not in the site. "Cost" keeps the functional numbers and adds those of Task 9; it says the limit on links holds for both kinds. "Keeping it current" names `/peerdoc:write-doc <kind> <page path>` and both rules to paste. The requirements say that a reference site is public too, and what a reference page never holds (spec, "The public surface", the last bullet).
- [ ] **Step 2: The manifests.** A description that names both kinds and the audit.
- [ ] **Step 3: `docs/design.md`.** One dated note under its title that points to `docs/write-doc-design.md`, as the notes for the earlier designs do. The non-goal "A technical architecture page" stays.
- [ ] **Step 4: `docs/verification-report.md`.** A section "Two kinds, one command": one table row per check of the spec, 1 to 14, with its result and its evidence (the case, the command, the number); the measures of Task 9; what was not exercised, from the spec's "Not verified" and from this plan (the guard of step 7; a real project; and, if `logs/r-miss.calls.inv1` shows that every route of the planted review was already found before round 1, that the path of a review reporting them was not exercised).
- [ ] **Step 5: Check and commit.**

  ```bash
  grep -n 'functional-doc' README.md .claude-plugin/*.json     # only the branch peerdoc/functional-doc
  claude plugin validate .
  git status --porcelain=v1 --untracked-files=all              # only the files of this task
  ```
  `git add README.md .claude-plugin/plugin.json docs/design.md docs/verification-report.md docs/write-doc-design.md && git commit -m "docs: write-doc, two kinds"` (add `marketplace.json` if it changed).

## Not in this plan

- Merging `write-doc` into `master`, and any push: the user's.
- The dialogue of an interactive run beyond the question on the kind (`k-ask`): the checkpoint with the conventions page and the splits, "inline or subagents?", a round limit that comes back. About ten minutes for a human, on `dryrun/cases/r-http`, as for the one-shot runs.

## Where this plan adds to the spec

Four things the spec did not say when it was approved, each recorded in its "Review log" (the entries "while planning" and "review of the plan"):

- **A fixture written for the bench** carries checks 11 to 13 with the real Critic, instead of three public projects. It is code we may send, it has every kind of surface the checks need, and its planted defects make the results checkable. What it cannot give is a measure on a real, large API: the user decided that none is taken, and the report says so.
- **The guard of step 7** for an inline run that has lost the page rules.
- **"Fixing" also applies to an element the Builder meets itself** while it writes a page, not only to one a review reports.
- **Step 5 marks `(missing)` too.** When a later run's inventory finds an element that the code exposes and that the row of an existing page lacks, it adds it to that row with the mark. This is the ordinary case of a project that gained an endpoint since its page was approved; the spec covered it only when a review happened to report it. It is now in the spec, "The shared inventory".

## Review log

2026-12-18, second external review of the plan, pasted by the user: 1 important finding, 1 minor, both taken. `r-strip-oq` ran on a page with no open question, so its subagent would likely leave the stripped `open-questions.md` uncommitted, and the session would stop on the dirty tree before it read any marker: the case passed without testing anything. It now runs on the page of `POST /orders`, whose subagent writes that file, and requires a clean tree at the stop. Task 10, step 4 no longer lists `open-questions.md` as possibly not exercised (step 5 of Task 8 makes `r-http` write it) and names instead the review path of `r-miss`.
