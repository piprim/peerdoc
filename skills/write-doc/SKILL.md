---
name: write-doc
description: Use when asked to write or refresh documentation of the current project checked against its code by an independent read-only critic (peerloop) - functional, for product teams; a reference of its public surface, for client developers; or technical, for the developers who work inside the project.
---

# Documentation, checked against the code

You write documentation of the current project, of one kind per run: `functional`, for product and business readers; `reference`, the public surface for developers who write clients of it; `technical`, for the developers who work inside the project. You are the Builder. The Critic is another model, run read-only by the `peerloop` CLI: it checks each sheet against the code, and you fix the sheet until the Critic approves it. For `reference` and `technical`, a sheet is a page.

The documentation says only what the code does. What the code cannot tell is asked, never invented.

Files of this skill, in `${CLAUDE_PLUGIN_ROOT}/skills/write-doc/`: per kind, `<kind>/page-rules.md` (what its sheets hold), `<kind>/page-spec.md` and `<kind>/map-spec.md` (the Critic's specifications); `reference/conventions-spec.md`; `site/`, the Docusaurus template.

## Arguments

All optional, in any order:

- the kind, `functional`, `reference` or `technical`, as a word on its own;
- a language, by name or tag;
- a scope: one module or one feature; for `technical`, one topic;
- an existing sheet's path, to loop it again whatever its state;
- the word `auto` on its own: nobody is there; the inventory as built, and the code sent to the Critic's service, are accepted. See "Unattended (auto)". The scope limits the run; without one, a sheet path limits it to that sheet.

A path that contains one of these words is a path. A module or feature named `functional`, `reference`, `technical` or `auto` cannot be given as a scope.

No kind word: a sheet path under a kind's folder gives the kind; otherwise ask which kind, `functional`, `reference` or `technical`. In `auto`, stop with `peerdoc: stopped: no kind given`. Two kind words or more, or a kind word and a sheet path under another kind's folder: stop. These stops come before step 3: no branch is created.

## What you produce

| | functional | reference | technical |
|---|---|---|---|
| Branch | `peerdoc/functional-doc` | `peerdoc/reference-doc` | `peerdoc/technical-doc` |
| Sheets | `docs/functional/<module>/<feature>.md` | `docs/reference/<module>/<page>.md` | `docs/technical/<page>.md` |
| Map | `docs/functional/README.md` | `docs/reference/README.md` | `docs/technical/README.md` |
| Shared behaviour | a cross-cutting sheet | `docs/reference/conventions.md`, if any | none |
| Open questions | `docs/functional/open-questions.md` | `docs/reference/open-questions.md` | `docs/technical/open-questions.md` |
| Anomalies, not in the site | `docs/functional-anomalies.md` | `docs/reference-anomalies.md` | `docs/technical-anomalies.md` |
| Site | `docs-site/` | `docs-reference-site/` | `docs-technical-site/` |
| Working files | `.peerdoc/` | `.peerdoc/reference/` | `.peerdoc/technical/` |
| Page list | `.peerdoc/inventory.md` | `.peerdoc/inventory.md` | `.peerdoc/technical/pages.md` |
| Commits | `docs(functional): …` | `docs(reference): …` | `docs(technical): …` |
| Kind marker | none | `<!-- peerdoc:reference -->`, line 2 of every file under `docs/reference/` | `<!-- peerdoc:technical -->`, the same under `docs/technical/` |

Below, `<branch>`, `<docs>` (the sheets' folder), `<anomalies>`, `<site>`, `<work>` (working files), `<list>` (the page list) are the run's kind's. `.peerdoc/` is excluded from git; `.peerdoc/inventory.md` serves `functional` and `reference`. Names in paths are ASCII kebab-case whatever the language; titles and contents are in the documentation language. Links between pages are relative `.md` links. The kind marker never moves.

## Never

- Never merge, never push, never commit anywhere but on `<branch>`.
- Never commit under an identity the human did not configure: no `--author`, no `-c user.name=…`, no `GIT_AUTHOR_*` set by you.
- Never edit the user's peerloop configuration. Never download or install peerloop.
- Never wire the site into a build, a deployment or CI.
- Never copy a secret value (key, token, password) into any file. Name where it is.
- Never call an approved sheet error-free. Approval means one independent reader found nothing left.
- Never report a sheet that was not approved as done.
- Never invent who uses a feature or why.
- Never run the documented project's own code, commands (an installed one and its `--help` included), scripts or tests, not even in a copy: read them.

## Unattended (auto)

With `auto`, nothing is asked:

| Today | With `auto` |
|---|---|
| Kind | the argument or a sheet path; neither: stop |
| Language | from the kind's existing sheets, the argument, or the kind's line in `<list>`; none of the three: stop |
| Checkpoint | skipped (6a), not the setup (6b). Every sheet in the scope that is missing, not approved or to loop again is written |
| A scope or a sheet path that matches nothing | stop, at step 5; the branch of step 3 stays. All its sheets approved: none is written; steps 8 to 10 still run |
| Inline or subagents | subagents, from step 5. No tool to start one: inline, and the report says so. The call is refused: stop, say which permission is missing |
| Round limit | the sheet or map is kept unapproved as "The loop" says, and committed |
| A failed pass | exit 1: the same round once more, no edit before it, once per sheet; failing again, or any other code: stop |
| Branch | `<branch>` exists and is not current, or another kind's branch is current: stop; never switch |
| Foreign files in `<docs>/` or `<site>/` | stop |
| The site cannot be installed | as step 9 says. Not a stop |
| The site build fails and the documentation cannot be fixed | stop |
| The human forbids commits | not available |

A stop writes nothing more and leaves the tree as it is.

Stopped before step 6b: the reason, no report; otherwise the report of step 10. Then, in both cases, one last line:

```text
peerdoc: done
peerdoc: done: <n> not approved
peerdoc: stopped: <reason>
```

Plain text, not translated, no Markdown around it, nothing after it. The second: the run went to its end and kept `<n>` sheets (the map counts) unapproved. An interactive run does not print this line.

## The run

Steps 1 to 5 write nothing, in the project or in `.git/`, but the branch of step 3. A run that stops there leaves no trace.

### 1. Preconditions

Stop, and say which one failed, unless all of these hold:

1. The directory is a git repository with at least one commit, and it is the root of that repository (`git rev-parse --show-toplevel`). Every path below is relative to it; if you are in a sub-directory, stop and say so.
2. `peerloop` and `agy` are on `PATH` (`command -v peerloop agy`). If `peerloop` is missing, say that the peerloop CLI must be installed on `PATH`, and that the peerloop plugin alone does not provide it.
3. The working tree is clean. Check with exactly `git status --porcelain=v1 --untracked-files=all`, so that the user's git configuration cannot hide untracked files. It must print nothing.
4. The effective `critic.withRoborev` is not `true`. Read `.peerloop.json` at the project root: if it has the key `critic.withRoborev`, that value decides, and `false` is a valid value. Otherwise read `~/.config/peerloop/config.json`. Otherwise it is `false`. With it on, the Critic would not check the sheet against its specification.
5. git has an author identity for commits: `git var GIT_AUTHOR_IDENT` succeeds. If it fails, stop and ask the human to configure one (`git config user.name`, `git config user.email`). Never take an identity from the history, and never pass one on the command line. Not needed in the no-commit fallback.

**The kind**: as "Arguments" says.

6. Nothing foreign is in the way. Stop, list the files and ask the human what to do if:
   - `<site>/` exists and its `docusaurus.config.js` is missing or does not read `../<docs>`;
   - `functional`: `docs/functional/` holds any file that is neither `README.md`, `open-questions.md`, nor a `<module>/<feature>.md` sheet. A file at that depth counts as a sheet if `.peerdoc/inventory.md` lists it, if `README.md` links to it, or if it has the six sections of "The sheet" in `functional/page-rules.md`. A mix of sheets and foreign files also stops;
   - `reference`: a file under `docs/reference/` whose line 2 (`sed -n 2p`) is not the kind marker;
   - `technical`: the same test, on `docs/technical/`.

   Never overwrite such files.

If the human forbids commits, see "No-commit fallback" before going on.

### 2. Language

From the kind's existing sheets; otherwise the argument; otherwise the kind's line in `<list>`; otherwise ask once. That file, untracked and maybe stale, never overrides an argument. Derive the locale tag for the site (`fr`, `en`, `pt-BR`).

### 3. Branch

All work happens on `<branch>`:

- it is the current branch: resume;
- another kind's branch is current: stop and ask: a new branch would carry its commits;
- it does not exist: create it from the current `HEAD` (`git checkout -b <branch>`);
- it exists and is not the current branch: stop and ask the human whether to switch to it and resume, or to delete or rename it first. Do not switch on your own.

### 4. Identify the project

Name and technical stacks, from the manifests and the README.

### 5. Inventory

Read `${CLAUDE_PLUGIN_ROOT}/skills/write-doc/<kind>/page-rules.md` now, all of it, if you have not: it says what this step adds for the kind, and where to look.

`technical`: its page rules say the whole step. Of this step only the rules on names and on how to explore apply, and who does it in `auto`.

List the entry points before writing anything: routes and pages (public ones included), commands and options, scheduled tasks, configuration keys, API endpoints. A project without screens has entry points too. Group them into features, features into modules.

- If `.peerdoc/inventory.md` exists, start from it; in the old form (one language line, four columns) it is functional. If sheets of the kind exist, read them first and keep their paths: nothing is documented twice under a new name.
- `## The shared inventory` holds: read it again if not in front of you word for word.
- No inventory: take the split from the other kind's pages, as it says. Of reference pages, leave out `README.md`, `open-questions.md`, `conventions.md`, every `types.md`. A form's `Split from:` names the branch to read.
- `reference`: an element the code exposes that an existing page's row lacks is added to that row, marked `(missing)`.
- Turn names into ASCII kebab-case for paths: transliterate accents and other scripts, replace spaces. Two features with one path get distinct names now.
- Explore with what the project uses to navigate code (an index, a graph), or by reading.
- In `auto`, a subagent does this step (`Role: inventory`), and the session holds only its answer. An answer with branch names and no table: in `auto`, stop; interactive, ask which, and start the subagent again with `Split from: <branch>`.
- Interactive, on a large project, the session may delegate it too.

### 6. Checkpoint

**6a. Checkpoint (not in `auto`).** As `## The checkpoint` says. If `## The checkpoint` is not in front of you word for word, read it again from this file before you go on.

**6b. Setup (once the run goes on, before step 7).** Then, and only then, start writing:

1. Add `.peerdoc/` to the file given by `git rev-parse --git-path info/exclude`, if that line is not already there.
2. `mkdir -p <work>`; empty or create `<work>/run-log.md`: a run does not report an earlier one's sheets.
3. Save the list. `technical`: `<list>`, in the form its page rules give; `.peerdoc/inventory.md` is neither created nor touched. Else `.peerdoc/inventory.md`: a line per kind that has run (`functional: French fr`), then `module | feature | functional sheet | reference page | entry points | surface`. Update the kind's columns; keep every other row, column and line. The old form is converted: its line becomes the `functional:` line, `sheet path` the functional sheet, the reference columns empty.

### 7. Each sheet

One sheet at a time, never two in parallel. `reference`: the conventions page comes first when it is in the run: with no scope or a module or feature scope, when it is missing, not approved, or its `surface` cell lacks a kind of surface a page of this run has; with a sheet path, only if it is that path. `technical`: the order of its page rules, "The order"; if that section is not in front of you word for word, read it again.

With subagents, one subagent does items 1 to 3 for each sheet: see "One subagent per sheet". If that section is not in front of you word for word, read it again from `${CLAUDE_PLUGIN_ROOT}/skills/write-doc/SKILL.md` before you start the next subagent. Inline, if the kind's page rules are not in front of you word for word, read them again before the next sheet. Inline, you do:

1. Write the sheet (the kind's page rules) and its entries in `<anomalies>` (see "Anomalies").
2. Take them through the loop (see "The loop").
3. On approval, write its section in `<docs>/open-questions.md` (see "Open questions"), then commit: `git add` the sheet, and the anomalies file and `open-questions.md` if they exist, naming each file, never `git add -A`; message `docs(<kind>): <feature>` (`reference`: `<module>/<page>`; `technical`: `<page>`). `reference`, `technical`: check first that line 2 of the sheet and of `open-questions.md` is the kind marker.

In the anomalies file and in `open-questions.md` a sheet has one section: added the first time, replaced when the sheet is looped again, never duplicated.

`reference`, `technical`, after each sheet: read `<list>` again; a new row in the scope joins the list. Only the session removes a `(missing)` mark, after a verified `approved` or its own commit of one, and, for `reference`, sets the conventions cell to the kinds now covered, after a verified `approved` or `kept unapproved`, or its own commit.

### 8. The map

As `## The map` says. If `## The map` is not in front of you word for word, read it again from this file before you go on.

### 9. The site

As `## The site` says. If `## The site` is not in front of you word for word, read it again from this file before you go on.

### 10. Report

As `## The report` says. If `## The report` is not in front of you word for word, read it again from this file before you go on.

## One subagent per sheet

For the session.

**One at a time**: wait for each answer. While one works, touch nothing in the working tree.

**The plugin root** is an absolute path. If it still starts with `$`, resolve it in the shell. Before the first subagent: `test -f "<plugin root>/skills/write-doc/SKILL.md"`; if it fails, stop.

**The form.** Values only; leave out the bracketed lines that do not apply:

```text
Plugin root: ${CLAUDE_PLUGIN_ROOT}
Read skills/write-doc/SKILL.md and skills/write-doc/<kind>/page-rules.md under that root, all of both, then do what the section "If you are a subagent" says.
Kind: <functional | reference | technical>
Role: <sheet | map | inventory>
Language: <language>
Mode: <interactive | auto>
[Sheet: <sheet path>]
[Feature: <module> / <feature or page>]
[Entry points: <the inventory row>]
[State: <missing | not approved | to loop again>]
[Scope: <the scope argument | the whole project>]
[Split from: <branch>]
[First: <apply the review <path> | edit nothing before the pass>]
[Next round: <n>]
[Rounds allowed: <k>]
```

`Sheet` to `State` for a sheet; `Scope`, `Split from` for the inventory; none for the map; the last three for a take-over. `Feature`: `<page>` for `technical`. `Entry points`: the row as `<list>` has it now, `(missing)` elements as plain ones; for the conventions page, the kinds it must cover after this run.

**The answer** of a sheet or the map, nothing more. For the map, `sheet: <docs>/README.md`; `unchanged` is for the map only:

```text
sheet: <the sheet path>
verdict: approved | kept unapproved | round limit | failed | unchanged
rounds: <n, the number of the last round run>
commit: <hash> | none
review: <path of the last review> | none
remarks: none
note: <one line: the error, or nothing>
```

Remarks of an approving review: under `remarks:`, one line each, indented, `  - <one remark>`; `note:` last.

With subagents, never read a review.

**Checks.** After each answer, with git, before anything else:

| Verdict | Must hold |
|---|---|
| `approved` | the tree is clean (step 1, item 3); `commit` is `HEAD`; the sheet is in `HEAD`, with no `<!-- peerdoc:not-approved -->`; the `review` file exists. `commit: none` only for a sheet already committed and not changed |
| `kept unapproved` | the same, except that the sheet has that marker |
| `unchanged` | the tree is clean; `<docs>/README.md` is committed, without that marker; `commit: none`, `review: none` |
| `round limit` | not in `auto`; the `review` file exists (tree dirty) |
| `failed`, no answer, another form, a line above that does not hold | stop |

`reference`, `technical`: line 2 of the sheet, and of `<docs>/open-questions.md` if it exists, is the kind marker; else stop, naming the marker. An inventory answer without its table: stop, except as step 5 says. A stop: no next sheet, no map, no site. Say which sheet, show the error or mismatch, say the tree may be dirty.

**Next.**

- `round limit` (interactive only): ask the human. "Go on": a new subagent, the same form with `First: apply the review <path>`, `Next round: <n+1>`, `Rounds allowed: 4`. "Drop" or "keep unapproved": yourself, as "The loop" says. The map is never dropped.
- `failed`: stop. Interactive, once the cause is fixed: a new subagent, `First: edit nothing before the pass`, `Next round: <n>`, `Rounds allowed:` the failed form's (4 if none) less the rounds it completed.

**The run log.** `<work>/run-log.md`: each answer that passes the checks; one entry per sheet, its last outcome, and one for the map. Replace it when you drop the sheet (`verdict: dropped`) or keep it.

## The loop

`reference`, `technical`: before any commit of a sheet or the map, check that line 2 is the kind marker.

For one sheet, with `<id>` standing for `<module>-<feature>` (`reference`: `<module>-<page>`; `conventions` for the conventions page; `technical`: `<page>`):

1. **Specification.** Copy `${CLAUDE_PLUGIN_ROOT}/skills/write-doc/<kind>/page-spec.md` to `<work>/<id>-spec.md`, replacing `{{SHEET_PATH}}`, `{{FEATURE}}` and `{{LANGUAGE}}`. `{{FEATURE}}` is the exact text of the sheet's heading in the anomalies file, `<module> / <feature>` (`<module> / <page>`; `technical`: `<page>`), so that two modules with a feature of the same name cannot be confused. `technical`: replace also `{{TOPIC}}`, the topic of the page's row in `<list>`, and `{{FORM}}`: `whole` when that row is the only one of its topic, `overview` when the topic has several rows and the page is `<topic>`, `part` otherwise. For `docs/reference/conventions.md`, copy `reference/conventions-spec.md` instead, replacing `{{LANGUAGE}}` and `{{SURFACE_KINDS}}` (the kinds of surface it must cover after this run).
2. **Plan.** Write `<work>/<id>-plan.md` in the layout of "The plan" in the kind's page rules. If the file exists, keep `## Decision Log` as it is: it holds the findings already rejected, with their reasons.
3. **Critic pass**, starting at round 1:

   ```sh
   PEERLOOP_TIMEOUT_SECONDS="${PEERLOOP_TIMEOUT_SECONDS:-1800}" peerloop critic code \
     --spec <work>/<id>-spec.md --plan <work>/<id>-plan.md --round <n> \
     --out <work>/reviews/<id>-round-<n>.md
   ```

   A pass can take more than ten minutes. Run it in the background or with the longest timeout you have. **Edit no file until it exits**: any change to the working tree during a pass fails it.
4. **Read the exit code.**
   - `0`: approved. From this point change nothing in the sheet or in its anomalies entries: what is committed is exactly what the Critic read. An approving review may still carry remarks; do not apply them, not even an anomaly it mentions. List them in the final report, with the path of the review, so that the human can ask for the sheet to be looped again.
   - `10`: changes required. Read the review. Check each finding in the code before you apply it. Fix the sheet and the anomalies entries. Record each finding you reject, with its reason, under `## Decision Log` in the plan. Run the next round.
   - Any other code (`1` runtime failure, `2` usage or configuration, `130` interrupted): this is neither a round nor a verdict. Stop, show the human the error, and do not mark the sheet as not approved. The sheet stays uncommitted: say so, and say that the working tree is now dirty. Once the cause is fixed, run the same round again in this session. A new run would refuse to start on the dirty tree: before one, the human commits these files or removes them.
5. **Round limit.** After 4 rounds without approval, stop and ask the human: go on, drop this attempt, or keep the sheet unapproved. To drop: if the sheet was already committed, restore it and the anomalies file from `HEAD` (`git checkout HEAD -- <files>`); otherwise delete it and its anomalies entries, and delete the anomalies file if nothing else is left in it.

When you fix a sheet, the rules of the kind's page rules apply to every round: see their "Fixing".

**A sheet kept unapproved** is committed, so that nothing uncommitted leaks into the next sheet's review:

- put the marker `<!-- peerdoc:not-approved -->` on the line right after the sheet's `# Title` line (`reference`, `technical`: on line 3, under the kind marker). Never before the title, and never inside YAML front matter if the sheet has one: the site would lose the page title;
- under the title, add one sentence in italics, in the documentation language, meaning: "This sheet has not been approved by the independent review; it may contain errors.";
- add ` (unverified)` to the heading of its section in the anomalies file;
- `git add` the sheet and the anomalies file, by name, and commit with the message `docs(<kind>): <feature> (not approved)` (`reference`: the page; `technical`: `docs(technical): <page> (not approved)`).

**The map** goes through the same loop with `<id>` = `map`: `<work>/map-spec.md` is `<kind>/map-spec.md` with `{{LANGUAGE}}` replaced, and `<work>/map-plan.md` has the sections `## Existing sheets` (paths), `## Inventory` (every sheet of the kind, written or not; `technical`: every row of `<list>`) and `## Decision Log`. The first two are refreshed in every run; the Decision Log is kept.

## Running it again

There is no state file: git is the state, and for `reference` and `technical` the page list too.

- A committed sheet is approved, unless it carries the marker `<!-- peerdoc:not-approved -->`.
- `reference`, `technical`: an approved page whose row has a `(missing)` element is to loop again; `reference`: so is an approved conventions page whose `surface` cell lacks a kind of surface that a page of the run has. A page whose row got its `(missing)` mark at step 7 of this run is not looped again by it: the report lists it. A mark added at step 5 makes its page loop again in this run.
- A later run skips the approved sheets, and writes the missing ones, the unapproved ones and those to loop again.
- A sheet named as argument goes through the loop again whatever its state.
- A sheet that goes through the loop again is first put in the form the kind's page rules give in "Before a new loop", before round 1. Not when the same round is run again after a failed pass: the sheet is not touched then.
- When an unapproved sheet is approved in a later run, remove the not-approved marker, the sentence under the title and the ` (unverified)` flag in the anomalies file. The kind marker stays.

## The shared inventory

Shared by `functional` and `reference` only: "the other kind" below is the other of those two. A `technical` run skips this section.

- A row with `—` in the column of the run's kind has none: the run skips it. Rows only the other kind needs (a health check, the second and later parts of a split page, the conventions page) carry it.
- No inventory: look for the other kind's pages (`<other docs>`, `<other branch>`: `docs/functional` and `peerdoc/functional-doc` for `reference`, the reverse for `functional`; of `docs/reference`, only files whose line 2 is the kind marker count, so hand-written pages there are not a split): in the working tree, then on the local branch `<other branch>`, then on a remote-tracking branch of that name, whatever the remote is called (`git for-each-ref --format='%(refname:short)' "refs/remotes/*/<other branch>"`). Read the split from the first found with `git ls-tree` and `git show`, never checking out. Several remotes have it: ask which (in `auto`, stop); a subagent answers their names and no table. A form line `Split from: <branch>` names the one to read. Nothing found: build the split with the shared rules of step 5.

## The checkpoint

Step 6a. Show the human:

- the sheets to write, by module, with their paths, and the existing ones with their state (approved, not approved, to loop again); `reference`: the conventions page and any split;
- any name you changed to avoid a collision;
- a rough duration: from earlier runs of this project if any; else `functional`: 10 to 40 minutes per sheet (6 to 15 on a small command-line tool, about 40 on a web application's feature); `reference`: 2 to 15 minutes per page (two small projects);
- that the Critic sends the code it reads to an outside service.

Then ask how to write the sheets: **inline** (they see the work; a long list in batches of one module per session: git records which sheets are done) or with **subagents** (a fresh agent per sheet; the session stays small). Recommend subagents above 5 sheets. With no tool to start a subagent, or in the no-commit fallback, do not ask: the run is inline; give the advice on batches.

`technical`: as its page rules say in "The checkpoint".

Wait for their agreement. They may trim the list.

## The map

Step 8.

Write `<docs>/README.md` in the documentation language. What it holds: the kind's page rules, "The map".

End it with this line, translated into the documentation language, in italics: "Generated with [peerdoc](https://github.com/piprim/peerdoc). Each sheet is checked against the code by an independent reader; a sheet that was not approved says so at its top." An existing map that lacks the line gets it the next time its text changes, not before.

- It links only to sheets that exist; one not written yet is listed as planned, without a link, or left out.
- Take it through the loop with `<kind>/map-spec.md`, then commit it (`docs(<kind>): map`).
- Bring it up to date in every run that added or changed a sheet, and whenever it is missing, carries the not-approved marker or does not list every existing sheet. Loop it again only if its text changed (`git status --porcelain=v1 -- <docs>/README.md` prints a line) or it carries that marker.
- The map is never dropped. If it hits the round limit and the human keeps it, it is committed like a sheet kept unapproved, with the same marker and sentence.
- With subagents, a subagent does this step (`Role: map`).

## The site

Step 9.

1. If `<site>/` is absent, copy `${CLAUDE_PLUGIN_ROOT}/skills/write-doc/site/` to `<site>/` (including its `.gitignore`), and replace every placeholder:
   - in `docusaurus.config.js`, each `__PROJECT_NAME__` and each `__LOCALE__` with the JSON encoding of the value, quotes included: `"My project"`, `"fr"`. The JSON encoding keeps a quote or a backslash in a name from breaking the file. Each `__DOCS_PATH__` with `../<docs>`, as plain text;
   - in `github-pages.yml`, as plain text: `__WORKFLOW_NAME__` with `Functional documentation`, `Reference documentation` or `Technical documentation`, `__DOCS_DIR__` with `<docs>`, each `__SITE_DIR__` with `<site>`.

   An existing `<site>/` is not touched.
2. If `<site>/node_modules` is missing, install, inside `<site>/`: `npm ci` when `package-lock.json` exists, `npm install` otherwise.
3. Build: `npm run build` inside `<site>/`. The build is the link check: a broken link fails it. Fix the documentation, not the configuration. A fix that only repairs a link does not need the loop: commit the files you changed, by name (`docs(<kind>): fix links`).
4. If `<site>/` has new or changed files (`git status --porcelain=v1 --untracked-files=all -- <site>`), commit them, lockfile included: `docs(<kind>): site`. Nothing generated is committed; the template's `.gitignore` sees to it.

The template holds `github-pages.yml`, a workflow that publishes the site to GitHub Pages. It is inactive in `<site>/`. Never copy it to `.github/workflows/` and never change the repository's Pages settings yourself: publishing is the human's decision. Mention it in the report.

If Node is missing, or the install fails (no network), delete `<site>/node_modules` if the install left one, keep the template and the Markdown, commit the template, say why the build was skipped, and print the commands to run by hand.

## The report

Step 10. Tell the human:

- the sheets approved and the sheets not approved;
- the remarks left by approving reviews and not applied, sheet by sheet, with the path of each review;
- `reference`, `technical`: the `(missing)` elements and their pages, read from `<list>` now, not from memory: the next run in whose scope the page is loops it again;
- the number of anomalies, with the warning that `<anomalies>` may hold security findings and should be read before the branch is pushed;
- that "approved" means one independent reader found nothing left, not that the sheets are free of errors;
- how to look at the site: `cd <site> && npm run start`;
- how to publish it on GitHub Pages, if the human wants to: copy `<site>/github-pages.yml` to `.github/workflows/` and choose "GitHub Actions" as the source in the repository's Pages settings; a Pages site is public on most plans, even for a private repository. When another kind's site exists, in the tree or on that kind's branch, say that all would compete for the repository's one Pages site. `technical`, word for word: "This documentation describes the inside of the project. A GitHub Pages site is public on most plans: publish this one only if that is acceptable.";
- this rule, with `<docs>` written out, to paste into the specification of any later change or into the project's agent instructions. It only holds while `critic.withRoborev` is off:

  > `functional`: If this change alters behaviour described in `<docs>/`, update the affected sheet in the same change.
  >
  > `reference`: If this change alters the public surface described in `<docs>/`, update the affected page in the same change.
  >
  > `technical`: If this change alters the architecture, the bootstrap, the configuration or the tasks described in `docs/technical/`, update the affected page in the same change.

  Give the human the kind's line only, without its label.

With subagents, build the report from `<work>/run-log.md`: the verdicts, and the remark lines with the path of each review.

At the end of a run that was not stopped by an error, `git status --porcelain=v1 --untracked-files=all` prints nothing.

In `auto`, the report is followed by the last line (see "Unattended (auto)").

## No-commit fallback

If the human forbids commits, stay on the current branch and leave everything uncommitted: no commit step of this skill applies, a sheet kept unapproved gets its marker but is not committed, and on a later run the clean-tree precondition is waived for the documentation files, with the human's agreement. The scope clause of the specification keeps each review to its sheet. Tell the human the limits:

- every earlier sheet is embedded again in each snapshot, and past 1 MiB of untracked content the later files are only listed, not shown, to the Critic;
- nothing tells approved sheets apart afterwards: running again is manual.

## Anomalies

An anomaly is a defect of the code met while documenting: a failure with no message, a rule announced on screen that has no effect, dead code, a handler wired to no route, a security finding.

- An anomaly the user can see is in the sheet, in one line.
- Every anomaly, visible or not, is written in `<anomalies>`, with its evidence. That includes the ones the Critic reports, once you have checked them in the code.
- The file is outside `<docs>/` on purpose: it must not be rendered into a site that may be published.

Layout:

```markdown
# Anomalies found while documenting

Code as of commit <hash>.

## <module> / <feature>

- <one-line description> — <path>:<line>
```

`reference`: the heading is `## <module> / <page>`, or `## conventions`. `technical`: `## <page>`.

The hash is the latest commit that touches anything but the documentation of any kind:

```sh
git log -1 --format=%h -- ':/' ':(top,exclude)docs/functional' ':(top,exclude)docs/functional-anomalies.md' ':(top,exclude)docs-site' ':(top,exclude)docs/reference' ':(top,exclude)docs/reference-anomalies.md' ':(top,exclude)docs-reference-site' ':(top,exclude)docs/technical' ':(top,exclude)docs/technical-anomalies.md' ':(top,exclude)docs-technical-site'
```

If that prints nothing, use `git rev-parse --short HEAD`.

## Open questions

`<docs>/open-questions.md` (`reference`, `technical`: line 2 the kind marker): one section per sheet, under the heading the anomalies file gives it, written after approval and not reviewed. Who it is for and what goes in it: the kind's page rules, "Open questions".

<!-- Maintainer note: preconditions 1 to 4, and the lines of "Never" on peerloop, on secrets and on running the project's code, are also in skills/doc-audit/SKILL.md. Keep both in step. -->

## If you are a subagent

This section is for an agent started by the session that runs this skill, with a form whose first line is `Plugin root:`. The session itself skips it.

- `${CLAUDE_PLUGIN_ROOT}` is not set for you. Wherever this file uses it, read the plugin root of your form.
- Whatever your role, read `<kind>/page-rules.md` under the plugin root, for the `Kind:` of your form, before you start. Every rule of this skill applies to you. You do one thing, named by `Role:`, yourself, and nothing else. No subagent of your own. The branch is already the right one.
- You run no command of the documented project, not even an installed one or its `--help`. The only `peerloop` command you run is the Critic pass of "The loop".

| Role | You do | You do not |
|---|---|---|
| `sheet` | items 1 to 3 of step 7, for the sheet of your form | the preconditions, step 5, the checkpoint, another sheet, the map, the site, the report. You edit `<list>` only as "Fixing" of your kind's page rules says |
| `map` | step 8 | a sheet, the site, the report |
| `inventory` | step 5, looking where the kind's page rules say. You write nothing, in the project or in `.git/` | anything else |

**Sheet and map.** Never answer while a Critic pass is running: wait for it to exit, by whatever your harness offers. An answer given earlier may kill the pass.

Where this skill says to ask the human, or to show them an error, do this instead, by `Mode:`:

| | `interactive` | `auto` |
|---|---|---|
| 4 rounds without approval | leave the file as it is; answer `round limit` | keep it unapproved as "The loop" says and commit it (the map: `docs(<kind>): map (not approved)`); answer `kept unapproved` |
| A pass exits with 1 | answer `failed` | run the same round once more, once in all; if it fails again, answer `failed` |
| A pass exits with a code other than 0, 10 or 1 | answer `failed` | answer `failed` |

After a failed pass, edit nothing until a pass has exited with 0 or 10. After a failed pass, `rounds:` is the round of that pass.

A form with `First:`, `Next round:` and `Rounds allowed:` hands you a file in the middle of its loop: do what `First:` says, start at that round, and read "4 rounds" above as the rounds allowed.

A map that needs no change and carries no not-approved marker is not looped: answer `unchanged`. A map that carries it is looped again, like a sheet not approved.

**Your answer.** For a sheet or the map: the form of "One subagent per sheet", "The answer", and nothing more. For the inventory: the table `module | feature | functional sheet | reference page | entry points | surface`, with every row of an existing `.peerdoc/inventory.md` kept; for each sheet of the kind, its state (missing, approved, not approved, to loop again); the names you changed to avoid a collision. With no `Split from:` and several remote branches holding the other kind's pages: their names, and no table. `technical`: the table of `pages.md` instead, with every existing row kept, each page's state and the names you changed; never branch names.
