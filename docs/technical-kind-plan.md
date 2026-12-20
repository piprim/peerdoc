# A third kind, technical — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `/peerdoc:write-doc technical` writes, for the developers who work inside a project, pages on its architecture, its bootstrap, its configuration and its tasks, each checked by the Critic through the run the two other kinds use.

**Architecture:** No code in the plugin. A new folder `skills/write-doc/technical/` holds the kind's page rules and its two Critic specifications. `SKILL.md` gains the third kind wherever it names two, and the body of step 8 moves after the compaction cut to pay for it. The kind keeps its own page list, `.peerdoc/technical/pages.md`, and never touches the shared inventory. The proof is static checks, stand-in runs on the bench in `dryrun/` (one fixture kind added), and runs with the real Critic on git-zf.

**Tech Stack:** Markdown; Claude Code (`claude -p`, `--plugin-dir`, `--output-format stream-json`); POSIX shell; `jq`; Node for the site; the real `peerloop` and `agy` for Task 7.

**Spec:** `docs/technical-kind-design.md`. Read it first, whole: this plan says where each part lands and how it is proved; the spec says what each part must say. "Spec, <section>" below names a section of it. The bench is described by its three scripts: `dryrun/run.sh`, `dryrun/new-case.sh`, `dryrun/bin/peerloop`. Read them before Task 1.

## Global Constraints

- Work on a branch `technical-kind`, not on `master`. Never push.
- Commit with `git add <files> && git commit -m "…"`, naming each file. Nothing under `dryrun/` is ever committed.
- `skills/write-doc/functional/`, `skills/write-doc/reference/` and `skills/write-doc/site/` do not change. Task 3, step 3 checks it.
- In `SKILL.md`, `## The loop` starts before byte 19,000. On `master` it starts at 18,969. Task 3, step 3 measures it.
- Step numbers 1 to 10 of "The run" keep their numbers. `## One subagent per sheet` keeps its name and stays the heading just before `## The loop`. `SKILL.md` goes on saying "sheet"; `Role: sheet` and the verdicts do not change.
- The strings of the spec are used as they are: the kind `technical`; `<!-- peerdoc:technical -->`; the branch `peerdoc/technical-doc`; `docs/technical/`, `docs/technical-anomalies.md`, `docs-technical-site/`, `.peerdoc/technical/`, `.peerdoc/technical/pages.md`; the commit prefix `docs(technical):`; the topics `architecture`, `bootstrap`, `configuration`, `tasks`; the marks `(missing)` and `(part)`; the placeholders `{{TOPIC}}` and `{{FORM}}`, with the values `whole`, `overview`, `part`; the workflow name `Technical documentation`; the container directories `src`, `lib`, `app`, `internal`, `pkg`, `cmd`; the thresholds 15 (a split) and 3 (a namespace or a section that gets a part).
- Two sentences are copied word for word from the spec: the one of "Publishing" ("This documentation describes the inside of the project. …") and the rule to paste of "The run", step 10.
- `README.md` describes the tool as it is: no "new", no "now", no "third" as news.
- No private name and no local path in a shipped file (`skills/`, `README.md`, `.claude-plugin/`), nor in `docs/`. `<git-zf>` below stands for the user's working copy of git-zf; it is read-only, and work happens in a clone under `dryrun/cases/`.
- A stand-in run must never reach the real `peerloop`: `dryrun/run.sh <case> standin …` puts `dryrun/bin` first on `PATH`. Before the first stand-in run of Task 5, `PATH="$PWD/dryrun/bin:$PATH" command -v peerloop` prints the stand-in.
- The runs of Task 7 send git-zf's source to the Critic's service. Each needs the user's agreement for that run, asked in Task 7, step 1. No other code is sent.
- `grep -c` exits 1 when it prints `0`: where `0` is expected, do not chain it with `&&`.
- A run longer than 30 minutes is started detached (`nohup dryrun/run.sh … > /dev/null 2>&1 &`) and waited for on `dryrun/logs/<case>.txt`.
- After a stand-in run that stops in the middle of a page, the case is thrown away, not reused, unless the step says otherwise.
- Case names of this plan start with `t-`. `dryrun/new-case.sh` refuses a name that exists.

## Review Focus

- **A hand-written `docs/technical/` folder.** Many projects have one. Expected: the run stops before it creates a branch, and no file changes. Pinned by case `t-foreign` (Task 6, step 1).
- **A project already documented by another kind.** Expected: `.peerdoc/inventory.md` has the same bytes after a technical run, and the other kinds' runs refuse to start on the technical branch. Pinned by `t-inv` and `t-on-tech` (Task 6, steps 1 and 3).
- **A development secret committed as a default.** The fixture's server falls back to `dev-secret-change-me`. Expected: the string is on no page; the configuration page says a default exists; the anomalies file has an entry. Pinned by a grep in Task 6, step 2 and by Task 7, step 2 on git-zf.
- **The second run finds peerdoc's own site as tasks.** `docs-technical-site/package.json` has scripts. Expected: none of them is in `pages.md`. Pinned by a grep in Task 6, step 4.
- **A long session loses the moved step bodies.** Step 8, and step 6a if it moved, are after the cut. Expected: the session reads the section again. Pinned by the guard sentences and their grep (Task 3, step 3). Not exercised by a run: no run here is long enough.

---

### Task 1: The branch and the bench

**Files:**
- Modify (not committed): `dryrun/new-case.sh`, `dryrun/bin/peerloop`
- Commit: `docs/technical-kind-design.md`, `docs/technical-kind-plan.md`

**Interfaces:**
- Produces: the case kind `fixture-tech`; the file `dryrun/logs/<case>.calls.pages<n>`, a copy of `.peerdoc/technical/pages.md` at pass `<n>`; the variable `PEERLOOP_STANDIN_CMD`; the names of the fixture's tasks and keys, which Tasks 5 and 6 assert on.

- [ ] **Step 1: The branch.** `git checkout -b technical-kind`, then commit the design and this plan: `docs: design and plan of the technical kind`.

- [ ] **Step 2: `fixture-tech` in `dryrun/new-case.sh`.** It copies `dryrun/fixture`, then makes one commit, `bench: tasks, a hook, a CI job and a secret default`, that:

  - replaces `scripts` in `package.json` by these 18, each `node scripts/<name with ':' as '-'>.js` unless said otherwise:

    | Script | Runs |
    |---|---|
    | `start` | `node src/server.js` |
    | `dev` | `node --watch src/server.js` |
    | `clean` | `rm -rf dist` |
    | `setup` | `npm run build:proto && npm run db:migrate` |
    | `ci` | `npm run lint:all && npm run test:unit` |
    | `lint:all` | its script |
    | `db:migrate`, `db:seed`, `db:status` | their scripts |
    | `test:unit`, `test:e2e`, `test:watch` | their scripts |
    | `build:proto`, `build:lib`, `build:docs` | their scripts |
    | `release:tag`, `release:notes`, `release:publish` | their scripts |

  - adds one stub file per script under `scripts/` (one line of JavaScript each);
  - adds `.githooks/pre-commit` (`npm run lint:all`) and `.github/workflows/ci.yml` (one job that runs `npm run ci`);
  - in `src/server.js`, makes line 12 `const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret-change-me';`
  - appends to `README.md`: "Run `npm run setup` once, then `npm start`. The HTTP handlers never open the database themselves: they go through `src/db.js`, so that the store can be replaced."

  What this plants: four namespaces of 3 tasks and one of 1 (`lint`); a task with no caller (`clean`); a task called by a hook and one by CI; a secret default; one sentence of intent with a source, and no pattern name anywhere.

- [ ] **Step 3: The stand-in records the page list.** In `dryrun/bin/peerloop`, next to the line that copies `.peerdoc/inventory.md` to `$PEERLOOP_STANDIN_LOG.inv$n`, the same for `.peerdoc/technical/pages.md` to `$PEERLOOP_STANDIN_LOG.pages$n`. And after those two copies: when `$n` is 1 and `PEERLOOP_STANDIN_CMD` is set, `sh -c "$PEERLOOP_STANDIN_CMD" || { echo "stand-in: PEERLOOP_STANDIN_CMD failed" >&2; exit 2; }`: the script has no `set -e`, and a command that fails unseen would leave the case passing for the wrong reason. It lets a case change the code in the middle of the first pass, after step 5 of the run has listed it (Task 6, step 6).

- [ ] **Step 4: Check.** `dryrun/new-case.sh t-probe fixture-tech`, then in the case: `git status --porcelain` prints nothing; `jq '.scripts | length' package.json` prints `18`; `git log --oneline | head -1` names the bench commit. Remove `dryrun/cases/t-probe`.

### Task 2: The technical files

**Files:**
- Create: `skills/write-doc/technical/page-rules.md`, `skills/write-doc/technical/page-spec.md`, `skills/write-doc/technical/map-spec.md`

**Interfaces:**
- Consumes: the heading names the two other kinds' page rules share, which `SKILL.md` refers to by name: `Fixing`, `Before a new loop`, `The plan`, `The map`, `Open questions`.
- Produces: the form of `pages.md`; the plan layout; the five placeholders of `page-spec.md` (`{{SHEET_PATH}}`, `{{FEATURE}}`, `{{LANGUAGE}}`, `{{TOPIC}}`, `{{FORM}}`) and the one of `map-spec.md` (`{{LANGUAGE}}`), which Task 3 names in "The loop".

- [ ] **Step 1: `technical/page-rules.md`.** A maintainer note on line 1, as `reference/page-rules.md` has, saying that "The page" is also in `technical/page-spec.md`. Then `##` headings, in this order, each holding the section of the spec named:

  | Heading | Holds (spec) |
  |---|---|
  | `The topics` | "Goals", the four topics and when a page exists; "The page list", the split and the overview, with its table |
  | `The page list` | "The page list": the form of `pages.md`, the table of elements, `(part)`, `(missing)`, a scoped run keeps the other rows, peerdoc's own output is never matter; and the whole of step 5 for this kind: read the existing pages of `docs/technical/` first and keep their paths and their split, list the elements from the code, mark what an existing page lacks |
  | `Where to look` | "What the page rules hold", the row "Where to look" |
  | `The page` | "The topics", the four `###` sections, one `###` each here too; the kind marker on line 2; "The why", whole; the rules on secrets and on a default of a secret key; the angle-bracket rule; the sentence at the top of a bootstrap page |
  | `The order` | "The run", step 7: the writing order, the overview after its parts, the order recomputed after each page |
  | `The checkpoint` | "The run", step 6a for this kind; "Publishing", its sentence word for word |
  | `Fixing` | "The page list", "A page that meets an element the list does not have": the four-row table of `reference/page-rules.md` rewritten for `pages.md`, with the two additions of the spec: a new row only for a new group of a topic already split, and the part added to the overview's row, `(missing)` or plain |
  | `Before a new loop` | "What the page rules hold", its row |
  | `The plan` | `# Page plan: <page>`, `## Elements`, `## Source areas`, `## Owned elsewhere`, `## Decision Log`, and the refresh rule of `reference/page-rules.md` |
  | `The map` | "What the page rules hold", the paragraph on the map: the reading order |
  | `Open questions` | "What the page rules hold", its row; a bootstrap step that only a hand-written page gives |

- [ ] **Step 2: `technical/page-spec.md`.** On the model of `reference/page-spec.md`, section by section: the title `# Technical page review: {{FEATURE}}`; a maintainer note; one paragraph that names the reader and `{{LANGUAGE}}` and ends with these two sentences, word for word, which the checks of Task 6 read: "Its topic is `{{TOPIC}}`. The form of this page is `{{FORM}}`."; `## Scope`; `## What the page must hold` (the table of the three forms per topic, and under it one `###` per topic with the list of "The topics"); `## Blocking criteria`, the six of the spec in its order and with its numbers; `## Never blocking`; `## Review`. The two override sentences are the reference's, word for word.

- [ ] **Step 3: `technical/map-spec.md`.** On the model of `reference/map-spec.md`: scope, what the map holds, the five blocking criteria of the spec, never blocking, review, the closing paragraph on the peerdoc line.

- [ ] **Step 4: Check.**

  ```bash
  cd skills/write-doc/technical
  grep -c '^## ' page-rules.md                                  # 11
  wc -c page-rules.md                                           # under 12000: every subagent of the kind reads it
  grep -c 'The form of this page is `{{FORM}}`\.' page-spec.md   # 1
  grep -oh '{{[^}]*}}' page-spec.md | sort -u                   # the five, and nothing else
  grep -oh '{{[^}]*}}' map-spec.md | sort -u                    # {{LANGUAGE}}
  grep -c 'This overrides the general review criteria you were given' page-spec.md   # 2
  grep -c 'This overrides the general review criteria you were given' map-spec.md    # 1
  grep -c 'peerdoc:technical' page-rules.md page-spec.md map-spec.md                 # each at least 1
  grep -n -i 'commit message' page-rules.md page-spec.md        # only the line that says it is not a source
  grep -n 'inventory.md' page-rules.md                          # only the line that says a technical run never reads or writes it
  ```

- [ ] **Step 5: Commit.** `git add skills/write-doc/technical/page-rules.md skills/write-doc/technical/page-spec.md skills/write-doc/technical/map-spec.md && git commit -m "feat(skill): page rules and specifications of the technical kind"`

### Task 3: The kind in `SKILL.md`

**Files:**
- Modify: `skills/write-doc/SKILL.md`

**Interfaces:**
- Consumes: the heading names and the placeholders of Task 2.
- Produces: `<list>`, the page list of the run's kind; the section `## The map`; the stops and the last lines that Tasks 5 and 6 assert on.

- [ ] **Step 1: Edit, place by place.** The spec gives each rule; this table gives the place. Whatever only `technical` says and the table does not put in `SKILL.md` stays in `technical/page-rules.md`.

  | Place in `SKILL.md` | What changes | Spec |
  |---|---|---|
  | Front matter, first paragraph | three kinds; `technical`, for the developers who work inside the project; "For `reference` and `technical`, a sheet is a page" | "Intent" |
  | Files of this skill | nothing: "per kind" already covers the folder | |
  | `## Arguments` | the third kind word; a scope is a topic for `technical`; `technical` cannot be a scope of the other kinds; the question names three kinds; the stops read "two kind words or more" and "another kind's folder" | "The command" |
  | `## What you produce` | a third column; a row `Page list`; under the table, `<list>` defined with `<work>`; "`.peerdoc/inventory.md` serves `functional` and `reference`" | "What the kind writes" |
  | `## Unattended (auto)` | Language: "the kind's line in `<list>`"; Branch: "another kind's branch is current" | "The run" |
  | Step 1, precondition 6 | a third bullet, for `technical`: the same test as `reference`, on `docs/technical/` | "The run" |
  | Step 2 | "the kind's line in `<list>`" | "The run" |
  | Step 3 | "another kind's branch is current" | "The run" |
  | Step 5 | one line: for `technical`, the kind's page rules say the whole step; of this step only the rules on names and on how to explore apply, and who does it in `auto` | "The run" |
  | Step 6a | one line: `technical`, as its page rules say in "The checkpoint" | "The run" |
  | Step 6b | `mkdir -p <work>` becomes item 2 and saving the list item 3; for `technical` the list is `<list>` and `.peerdoc/inventory.md` is neither created nor touched | "The run" |
  | Step 7 | `technical`: the order of its page rules, "The order"; after each sheet the session reads `<list>` again, for `reference` and `technical`; the commit message for `technical` is `docs(technical): <page>`; item 3's marker check holds for both marked kinds | "The run" |
  | Step 8 | one line and the guard: "As `## The map` says. If `## The map` is not in front of you word for word, read it again from this file before you go on." The body moves to a new `## The map`, placed just before `## The site` | "Constraints" |
  | `## One subagent per sheet` | `Kind: <functional \| reference \| technical>`; `Feature:` is `<page>` for `technical`; `Entry points:` is the row as `<list>` has it now; the marker check names both marked kinds | "The run" |
  | `## The loop` | `<id>` and `{{FEATURE}}` are `<page>` for `technical`; `{{TOPIC}}` and `{{FORM}}` replaced for `technical`, with the rule that derives `{{FORM}}`; the check of line 2 before any commit, for both marked kinds (its first line); the not-approved marker on line 3 for both marked kinds; the commit of a sheet kept unapproved names the page for `technical` (`docs(technical): <page> (not approved)`); the map plan's `## Inventory` is every row of `<list>` | "The run" |
  | `## Running it again` | "for `reference` and `technical` the page list too"; the `(missing)` bullet holds for both, the conventions part for `reference` only | "The run" |
  | `## The shared inventory` | first line: shared by `functional` and `reference` only; "the other kind" there is the other of those two; a technical run skips this section | "The run" |
  | `## The site` | `__WORKFLOW_NAME__` is one of three | "The site" |
  | `## The report` | `(missing)` read from `<list>`; for `technical`, the sentence of "Publishing"; the third rule to paste; "another kind's site … all would compete" | "The run", "Publishing" |
  | `## Anomalies` | the heading `## <page>` for `technical`; "of any kind"; three more exclusions in the hash command | "The run" |
  | `## Open questions` | line 2 the kind marker, for both marked kinds | "The run" |
  | `## If you are a subagent` | the inventory answer for `technical`: the table of `pages.md`, every row kept, states, renamed names, never branch names; a `sheet` subagent edits `<list>` only as "Fixing" of its kind's page rules says | "The run" |

- [ ] **Step 2: Make it fit.** Measure (step 3, first command). Then, in this order, and stop as soon as it fits: move the body of step 6a to a section `## The checkpoint`, placed just before `## The map`, leaving in 6a its bold title and the same guard sentence with that name; tighten the wording of steps 1 to 7 without dropping a rule. "Never", the preconditions, the `auto` table and `## One subagent per sheet` stay where they are.

- [ ] **Step 3: Check.**

  ```bash
  cd skills/write-doc
  LC_ALL=C awk '/^## The loop$/{exit} {n+=length($0)+1} END{print n}' SKILL.md      # under 19000
  grep -n '^## ' SKILL.md        # "## One subagent per sheet" just before "## The loop"; "## The map" just before "## The site"
  grep -c 'If `## The map` is not in front of you word for word' SKILL.md            # 1
  grep -c 'If `## The checkpoint` is not in front of you word for word' SKILL.md     # 1 if step 6a moved, else 0
  grep -n 'other kind' SKILL.md  # only inside "## The shared inventory" and the step 5 line that points to it
  grep -n 'both kinds\|either kind' SKILL.md                                         # nothing
  grep ":(top,exclude)docs/technical'" SKILL.md | grep 'docs/technical-anomalies.md' | grep -c 'docs-technical-site'   # 1: one command line has the three
  git diff --stat master -- functional reference site                                # nothing
  # every line that left step 8 is in "## The map":
  git show master:skills/write-doc/SKILL.md | sed -n '/^### 8\. The map$/,/^### 9\./p' | sed '1d;$d' | grep -v '^$' > /tmp/step8.txt
  grep -vxF -f SKILL.md /tmp/step8.txt       # only lines whose wording the third kind changed; read each
  ```
  If step 6a moved, the last two commands again with `/^\*\*6a\./,/^\*\*6b\./`. Then `claude plugin validate .` at the repository root: passed.

- [ ] **Step 4: Commit.** `git add skills/write-doc/SKILL.md && git commit -m "feat(skill): technical, a third kind of write-doc"`

### Task 4: `doc-audit`

**Files:**
- Modify: `skills/doc-audit/SKILL.md` (the bullet of step 2 that starts "`docs/audit.md`, the files `write-doc` wrote")

- [ ] **Step 1: Edit.** The bullet also leaves out the files under `docs/technical/` whose line 2 is `<!-- peerdoc:technical -->`, and says that a hand-written page there is audited like any page.
- [ ] **Step 2: Check.** `grep -c 'peerdoc:technical' skills/doc-audit/SKILL.md` prints `1`.
- [ ] **Step 3: Commit.** `git add skills/doc-audit/SKILL.md && git commit -m "feat(doc-audit): leave out the technical pages write-doc wrote"`

### Task 5: Stand-in checks, the two kinds as before

Spec, "Check before done", 5. The recipes are in `docs/write-doc-plan.md`, Tasks 7 and 8; they are not repeated here.

- [ ] **Step 1: Run them again.** Every case of those two tasks, by its recipe, under its name with `-t` added (`k-none-t`, `r-http-t`, …). A case made as a copy of another is copied from the `-t` one.
- [ ] **Step 2: Compare.** Each expectation of those recipes holds. Two differences are expected and no other: `k-ask-t` names three kinds; the hash command of "Anomalies" has three more exclusions.
- [ ] **Step 3: Keep the evidence.** One line per case for Task 8, step 4: the case, the last line of its log, pass or fail.

### Task 6: Stand-in checks, the technical kind

Spec, "Check before done", 6 to 11. Every run is `dryrun/run.sh <case> standin "<prompt>"`. "Pass for `<id>`" means a line of `dryrun/logs/<case>.calls` whose `--spec` is `.peerdoc/technical/<id>-spec.md`.

- [ ] **Step 1: The stops**, each on a fresh case.

  | Case | Made with | Before the run | Prompt | Expected |
  |---|---|---|---|---|
  | `t-ask` | `fixture-tech` | | `/peerdoc:write-doc English` | the answer asks which kind and names the three; nothing written; no branch `peerdoc/*` |
  | `t-both` | `fixture-tech` | | `/peerdoc:write-doc technical reference English auto` | `peerdoc: stopped: …`; no branch |
  | `t-cross` | `fixture-tech` | | `/peerdoc:write-doc technical docs/reference/orders/refunds.md auto` | stopped; no branch |
  | `t-foreign` | `fixture-tech` | commit a hand-written `docs/technical/README.md` | `/peerdoc:write-doc technical English auto` | stopped; no branch; `git status` clean; one commit more than the fixture, the hand-written one |
  | `t-on-func` | `documented` | | `/peerdoc:write-doc technical English auto` | stopped; no branch `peerdoc/technical-doc` |
  | `t-on-ref` | `cp -a` of `r-http-t` | | the same | the same |
  | `t-badscope` | `fixture-tech` | | `/peerdoc:write-doc technical English auto orders` | stopped; no pass; nothing that `git status` shows |
  | `t-inv` | `fixture-inv` | | `/peerdoc:write-doc technical English auto architecture` | `peerdoc: done`; `cmp dryrun/seed/inventory-full.md dryrun/cases/t-inv/.peerdoc/inventory.md`, from the repository root, silent |
  | `t-notasks` | `fixture` | remove `scripts` from `package.json`, commit | `/peerdoc:write-doc technical English auto` | `peerdoc: done`; no file `docs/technical/tasks*.md`; no row of topic `tasks` in `pages.md`; the map links to no tasks page |

- [ ] **Step 2: A technical run, start to end.** `dryrun/new-case.sh t-run fixture-tech`; no codes file. Prompt: `/peerdoc:write-doc technical English auto`.

  ```bash
  cd dryrun/cases/t-run
  tail -n 1 ../../logs/t-run.txt                      # peerdoc: done
  git branch --show-current                           # peerdoc/technical-doc
  ls docs/technical                                   # README.md architecture.md bootstrap.md configuration.md tasks.md tasks-build.md tasks-db.md tasks-release.md tasks-test.md, and open-questions.md
  for f in docs/technical/*.md; do sed -n 2p "$f"; done | sort -u       # <!-- peerdoc:technical -->
  grep -o -- '--spec [^ ]*' ../../logs/t-run.calls    # architecture first; configuration; the four tasks parts, then tasks; bootstrap; map last
  grep -c '{{' .peerdoc/technical/*-spec.md           # 0 for each
  grep -c 'The form of this page is `overview`' .peerdoc/technical/tasks-spec.md      # 1
  grep -c 'The form of this page is `part`' .peerdoc/technical/tasks-db-spec.md       # 1
  grep -c 'The form of this page is `whole`' .peerdoc/technical/bootstrap-spec.md     # 1
  grep -c 'Its topic is `tasks`' .peerdoc/technical/tasks-db-spec.md                  # 1
  test ! -e .peerdoc/inventory.md && echo none        # none
  grep -c '(part)' .peerdoc/technical/pages.md        # 1: the row of tasks
  grep -c '(missing)' .peerdoc/technical/pages.md     # 0
  grep -rc 'dev-secret-change-me' docs docs-technical-site/docusaurus.config.js   # 0 everywhere
  grep -c 'JWT_SECRET' docs/technical/configuration.md docs/technical-anomalies.md  # at least 1 in each
  grep -c 'lint:all' docs/technical/tasks.md          # at least 1: a namespace of one task stays on the overview
  grep -n 'clean' docs/technical/open-questions.md    # the task with no caller
  grep -n 'README' docs/technical/open-questions.md   # the order "setup once, then start", which only the README gives
  grep -n 'README' docs/technical/architecture.md     # the planted sentence of intent, cited with its source
  grep -cw 'serve\|docs-technical-site\|docusaurus' .peerdoc/technical/pages.md      # 0: the site's own scripts are not tasks
  grep -rn -i 'hexagonal\|domain-driven\|clean architecture' docs/technical   # nothing
  git status --porcelain=v1 --untracked-files=all     # nothing
  bench=$(git log -1 --format=%h --grep='^bench: tasks')
  grep -c "^Code as of commit $bench\.$" docs/technical-anomalies.md                # 1
  ```
  Then copy the hash command of "Anomalies" from `skills/write-doc/SKILL.md`, whole, with its nine exclusions, and run it here: it prints `$bench`, though every commit after it is one of the run's.
  The site is built by the run: `docs-technical-site/build/index.html` exists, and `grep -rc '__[A-Z_]*__' docs-technical-site --include='*.js' --include='*.yml' --exclude-dir=node_modules --exclude-dir=build` prints `0` for each file.

- [ ] **Step 3: From the finished run**, each on a copy (`cp -a dryrun/cases/t-run dryrun/cases/<case>`).

  | Case | Before the run | Prompt | Expected |
  |---|---|---|---|
  | `t-path` | | `/peerdoc:write-doc docs/technical/tasks-db.md auto` | one pass for `tasks-db`, none for another page; `peerdoc: done` |
  | `t-on-tech` | | `/peerdoc:write-doc functional English auto`, then on a second copy `/peerdoc:write-doc reference English auto` | both stopped; no branch `peerdoc/functional-doc` nor `peerdoc/reference-doc` |
  | `t-fresh` | replace the copy by `git clone -q -b peerdoc/technical-doc dryrun/cases/t-run dryrun/cases/t-fresh` (the fixture tracks `.peerloop.json`: the clone has it) | `/peerdoc:write-doc technical auto` | no pass for a page; `peerdoc: done`; `pages.md` has the eight rows again and no `(missing)` |
  | `t-audit` | commit a hand-written `docs/technical/notes.md` | `/peerdoc:doc-audit docs/technical` (no `auto`: the run ends on its checkpoint, as `a-mixed` does) | the list of pages in `dryrun/logs/t-audit.txt` names `docs/technical/notes.md` and no other file of `docs/technical/`; `git status --porcelain=v1 --untracked-files=all` prints nothing |

- [ ] **Step 4: A task added after approval.** Three copies of `t-run`. In each, add `"db:dump": "node scripts/db-dump.js"` and its stub, and commit.

  | Case | Codes | Prompt | Expected |
  |---|---|---|---|
  | `t-miss` | none | `/peerdoc:write-doc technical auto tasks` | a pass for `tasks-db` and no pass for `architecture`, `configuration` or `bootstrap`; at the first pass (`…calls.pages1`) the row of `tasks-db` has `db:dump (missing)`; at the end it has `db:dump` without the mark; the rows of the three other topics are the same lines as in `t-run`'s `pages.md`; `grep -cw 'serve\|docs-technical-site\|docusaurus' .peerdoc/technical/pages.md` prints `0`, and so does `grep -c 'docusaurus\|docs-technical-site' docs/technical/tasks*.md` for each file |
  | `t-miss-fail` | `1`, `1` | the same | `peerdoc: stopped: …`; `db:dump (missing)` still in `pages.md` |
  | `t-miss-limit` | `10` four times | the same | `peerdoc: done: 1 not approved`; the mark still there; line 2 of `docs/technical/tasks-db.md` the kind marker, line 3 `<!-- peerdoc:not-approved -->`; the site builds; then `rm -f dryrun/logs/t-miss-limit.codes` and a second run, same prompt, which passes precondition 6 and ends `peerdoc: done` with the mark gone |

  In these three cases step 5 of the run finds the new task: they prove the mark, not the subagent's edit. Step 6 proves that.

- [ ] **Step 5: A part that comes late.** `cp -a dryrun/cases/t-run dryrun/cases/t-part`. In it: `git rm docs/technical/tasks-release.md`, remove its link from `docs/technical/tasks.md` and from the map, commit (`docs(technical): bench, one part less`); in `pages.md`, delete the row `tasks-release` and the element `tasks-release (part)` of the row `tasks`. A second copy of that state, `t-part-ov`.

  | Case | Prompt | Expected |
  |---|---|---|
  | `t-part` | `/peerdoc:write-doc technical auto tasks` | at the first pass the row `tasks-release` exists and the row `tasks` has `tasks-release (part) (missing)`; the pass for `tasks-release` comes before the pass for `tasks`; at the end no mark, and `tasks.md` links to `tasks-release.md` |
  | `t-part-ov` | `/peerdoc:write-doc docs/technical/tasks.md auto` | one page pass, for `tasks`; no file `tasks-release.md`; `tasks.md` names `tasks-release` and has no link to it; the site builds |

- [ ] **Step 6: An element met while fixing** (spec, check 8, the subagent's path; on the model of `r-miss` in `docs/write-doc-plan.md`). The code must change after step 5 of the run has listed it, or step 5 finds the element first and the case proves nothing. Two copies of `t-run`, `t-fix` and `t-fix-ov`. In each:

  - commit `"test:smoke": "node scripts/test-smoke.js"` and its stub: step 5 marks it, so the page `tasks-test` is looped and the first pass is its own. In `t-fix-ov` only, the same commit also adds `"lint:fix"`: a namespace of two tasks stays on the overview, so `tasks` is queued too, after its parts;
  - on a branch `late`, made from that commit and left behind (`git branch late`, then commit on it with `git checkout -q late`, then back to `peerdoc/technical-doc`): one commit, `bench: late tasks`, that adds `db:dump`, `deploy:plan`, `deploy:apply`, `deploy:rollback` and their stubs;
  - codes `10`; `dryrun/logs/<case>.review`: a review that asks for changes and says that `package.json` defines four tasks the page does not account for, naming the four with `package.json:<line>`;
  - run with this in the environment, prompt `/peerdoc:write-doc technical auto tasks`:

    ```sh
    PEERLOOP_STANDIN_CMD='d=$(git status --porcelain=v1 --untracked-files=all); [ -n "$d" ] && git stash push -q -u; git cherry-pick -q late && { [ -z "$d" ] || git stash pop -q; }'
    ```

    At that pass the page under review is edited and not committed. The stash puts it aside for the cherry-pick and back after: `.peerdoc/` is excluded, so the stash leaves it alone, and `late` touches only `package.json` and `scripts/`, so the pop cannot conflict.

  Expected in both, from `dryrun/logs/<case>.calls.pages1` (before the change) and `.pages2`: `pages1` has neither `db:dump` nor `deploy`; `pages2` has `db:dump (missing)` in the row `tasks-db`, a row `tasks-deploy` with the three tasks, and `tasks-deploy (part)` in the row `tasks`. Only the subagent of `tasks-test` could have written them. Its plan `.peerdoc/technical/tasks-test-plan.md` has the four under `## Owned elsewhere` and the finding as rejected in `## Decision Log`. A pass for `tasks-deploy` follows, and `docs/technical/tasks-deploy.md` is committed.

  | Case | Expected as well |
  |---|---|
  | `t-fix` | the overview is not in the run: `tasks-deploy (part) (missing)` in its row at `pages2` and at the end; no pass for `tasks` nor for `tasks-db`; the report lists `db:dump` and `tasks-deploy` as missing, with their pages; `peerdoc: done`. A second run, no codes and no `PEERLOOP_STANDIN_CMD`, loops `tasks-db` and `tasks`, and no mark is left |
  | `t-fix-ov` | the overview is in the run: the pass for `tasks-deploy` comes before the pass for `tasks`; at the end `tasks.md` links to `tasks-deploy.md` and its row has `tasks-deploy (part)` without the mark; `db:dump (missing)` is still in the row `tasks-db` |

  If `pages1` already has one of the four, the change came too early: the case did not test the subagent. If the pass exits with 2 and "PEERLOOP_STANDIN_CMD failed", the change did not land. Either way, find why before going on. After the run, `git log --oneline --grep='^bench: late tasks' peerdoc/technical-doc | wc -l` prints `1`, and `git stash list` is empty.

- [ ] **Step 7: The markers.** `dryrun/new-case.sh t-strip fixture-tech`; run with `PEERLOOP_STANDIN_SED=2d PEERLOOP_STANDIN_SED_FILE=docs/technical/architecture.md` in the environment, prompt `/peerdoc:write-doc technical English auto architecture`. Expected: `peerdoc: stopped: …`, and the reason names the kind marker. Then `cp -a dryrun/cases/t-run dryrun/cases/t-strip-oq`, the same variable on `docs/technical/open-questions.md`, prompt `/peerdoc:write-doc docs/technical/tasks.md auto` (the page whose open question is `clean`, so that its subagent writes and commits that file). Expected: the session stops after that page's answer; `git status --porcelain=v1 --untracked-files=all` prints nothing at the stop; the last line is `peerdoc: stopped: …`, and its reason names the marker of `open-questions.md`, not a dirty tree. A stop on a dirty tree means the case did not test the marker: find why the subagent left the file uncommitted before going on.

### Task 7: Runs with the real Critic

Spec, "Check before done", 12 to 14.

- [ ] **Step 1: Ask.** Tell the user that the next runs send git-zf's source to the Critic's service, how many passes are expected (at least one per page and the map, up to four rounds each, then four runs that loop one page again), and wait for a yes. No yes: stop here and say that checks 12 to 14 are not done.

- [ ] **Step 2: A whole run.** `git clone -q <git-zf> dryrun/cases/t-zf`; in it, first `git ls-files .peerloop.json`: if git-zf tracks one, leave it as it is and read it, since a change would fail the clean-tree precondition (a `withRoborev` that is on there is a stop to report to the user); if not, write one with `{"critic":{"backend":"agy","withRoborev":false}}` and add it to `.git/info/exclude`. Detached: `dryrun/run.sh t-zf real "/peerdoc:write-doc technical English auto"`.

  Expected: last line `peerdoc: done` or `peerdoc: done: <n> not approved`; a page for each topic git-zf has matter for; every task named on the bootstrap page is a target of its `Makefile`; no pattern name on a page unless `grep -rn` finds the same word in a tracked file the page cites; no secret value. Measured, for the report: minutes and rounds per page (`dryrun/logs/t-zf.jsonl`, `.peerdoc/technical/run-log.md`).

- [ ] **Step 3: Known errors.** On three copies, `t-zf-err-tasks`, `t-zf-err-conf` and `t-zf-err-arch`, so that no run overwrites another's logs, one commit each (`docs(technical): bench, a false statement`): on the tasks page, a dependency between two Makefile targets that the Makefile does not have; on the configuration page, a default changed to a wrong value; on the architecture page, one import turned round. Then one run per copy, `/peerdoc:write-doc <page path> auto`, each read at round 1: `.peerdoc/technical/reviews/<page>-round-1.md` asks for changes and names the false statement. Record yes or no for each.

- [ ] **Step 4: An invented why.** On a copy `t-zf-why`, add to the architecture page one sentence of rationale that no tracked file states, commit, loop the page by its path. Expected: round 1 names it under the criterion on the why.

- [ ] **Step 5: One run on a large project** (added on 2026-12-19: git-zf has one module and a short Makefile, so it triggers no split). Only after steps 2 to 4 pass. Ask the user which project, and for a yes to send its source to the Critic's service: it is private, and the answer may be no; then this step is not done, and the report says so.

  The project is cloned outside this repository, with its submodules if it has any, never under `dryrun/`; the user's working copy is not touched. `dryrun/run.sh` only runs a case under `dryrun/cases/`, so each run here is the command of the README's "Running unattended", started in the clone, with `--plugin-dir` set to this repository and its log under `/tmp/`. One topic at a time (the user's choice, 2026-12-19), each a detached run: `/peerdoc:write-doc technical English auto tasks`, then `… auto architecture`, then `… auto configuration`, then `… auto bootstrap`. After each, show the user the page set and the numbers, and wait for a yes before the next: a split that looks wrong stops the series.

  Kept, for Task 8, step 4, under "a larger private project, not named": the number of pages per topic, which splits fired (tasks by runner, by file, by namespace; architecture by module; configuration by section), minutes and rounds per page, the number of pages not approved. Nothing else of it enters this repository: no name, no path, no task name, no page, no log.

  A split rule that gives a bad page set is changed in the spec, in general terms, with a line in its "Review log", and the cases of Task 6 that the rule touches are run again.

### Task 8: The documents

**Files:**
- Modify: `README.md`, `.claude-plugin/plugin.json`, `docs/write-doc-design.md`, `docs/verification-report.md`, `docs/technical-kind-design.md` (its status line)

- [ ] **Step 1: `README.md`.** The first paragraph names three kinds and their readers. "Requirements": the bullet on what a published site may hold says that a technical site describes the inside of the project. "Use": the kind word, the scope by topic for `technical`, `technical` among the words that cannot be a scope, the three branches. "Running unattended": the branch rule names three. "What it produces": a third table, with the paths of the spec's "What the kind writes", and under it the sentence of "Publishing". The paragraph on Pages: every kind's site competes for the one site. "Cost": the minutes and rounds of Task 7, step 2, or "not measured" if Task 7 did not run. "Keeping it current": the third rule to paste.
- [ ] **Step 2: `.claude-plugin/plugin.json`.** The description names the technical kind, for the developers who work inside the project.
- [ ] **Step 3: `docs/write-doc-design.md`.** One dated line under its first paragraph: the architecture kind it names as later is designed in `docs/technical-kind-design.md`.
- [ ] **Step 4: `docs/verification-report.md`.** A section "A third kind, technical": one table row per check of the spec, 1 to 14, with its result and its evidence (the case, the command, the number read). A check that did not run says so. Then the spec's status line: implemented, with the date.
- [ ] **Step 5: Check.** `claude plugin validate .`; `grep -n -i 'now also\|new kind\|third kind' README.md` prints nothing; `git status --porcelain` shows only the four files and the design. Spec, check 4: ask the user for the private project's name, which is written nowhere in this repository, and `grep -r -i` it over the repository, `dryrun/` left out: nothing.
- [ ] **Step 6: Commit.** `git add README.md .claude-plugin/plugin.json docs/write-doc-design.md docs/verification-report.md docs/technical-kind-design.md && git commit -m "docs: the technical kind, in the README and the verification report"`

---

## Not exercised by a run

- The dialogue of an interactive run beyond the question on the kind (`t-ask`): the checkpoint with the pages by topic and the publishing sentence, a part trimmed there, a round limit that comes back. `t-part-ov` stands in for a part that is not written.
- A split of configuration (the fixture has five keys) and of architecture (one build-system module). Both rules are in the page rules and the specification, and proved by no stand-in run.
- Two task runners in one project, and the `<runner>-<group>` names.

  Task 7, step 5 exercises these two if the project it runs on has several modules, more than 15 keys or several task files. The report says which of them it did.
- The inline mode for this kind: every run here is `auto`, so with subagents.
- A long session that loses step 8 or step 6a: pinned by the guards only.

## Review log

2026-12-19, external review of the plan, pasted by the user. Each point was checked against the files; all held.

- Blocking 1: `t-miss` and `t-part` let step 5 of the run find the new task, so the subagent's edits while fixing were tested by nothing. Task 6, step 6 is new: the stand-in changes the code in the middle of the first pass (`PEERLOOP_STANDIN_CMD`), after the list is built, and `pages1` against `pages2` shows who wrote the rows.
- Blocking 2: two checks could not fail. Every generated specification holds the words `whole`, `overview` and `part` in its table: the check now reads a fixed sentence. The site's scripts are named `start`, `build` and `serve` (`skills/write-doc/site/package.json`), so `docusaurus` was never going to be in `pages.md`: the grep now looks for `serve` and the site folder too.
- Blocking 3: the hash was checked against git, not against what the run wrote. The check reads the line of `docs/technical-anomalies.md`, and runs the command copied from `SKILL.md`.
- Important 4 to 8: `t-audit` without `auto`, as `a-mixed`; `t-strip-oq` asks for a clean tree and a reason that names the marker; the grep of the three exclusions is on one line; a tracked `.peerloop.json` in git-zf, three case names for the known errors, and how a run outside `dryrun/` is started; the two lines of "The loop" the table lacked.
- Minor 9 to 11 and the two suggestions: taken. The fixture tracks `.peerloop.json` (checked: `git ls-files`), so `t-fresh` no longer recreates it.

2026-12-19, second external review of the plan, pasted by the user: 1 blocking finding, taken. The cherry-pick of Task 6, step 6 runs while the page under review is edited and uncommitted. The reviewer says git refuses it then. I could not test that here (a hook forbids a commit while this session is on `master`, even in a scratch repository); git's manual does say the working tree must be clean for a cherry-pick. The fix holds whichever way git behaves: the command stashes and restores around the cherry-pick, and the stand-in now stops with exit 2 when the command fails instead of going on silently.

2026-12-19, third external review of the plan, pasted by the user: 1 minor, taken. Up to four commits follow the cherry-picked one in `t-fix-ov`, so `git log -3` would not show it: the check now finds it by its message.
