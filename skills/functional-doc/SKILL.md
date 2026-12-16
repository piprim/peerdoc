---
name: functional-doc
description: Use when asked to write or refresh functional (business) documentation of the current project for product teams, with every sheet checked against the code by an independent read-only critic (peerloop).
---

# Functional documentation, checked against the code

You write functional documentation of the current project for product and business readers. You are the Builder. The Critic is another model, run read-only by the `peerloop` CLI: it checks each sheet against the code, and you fix the sheet until the Critic approves it.

The documentation says only what the code does. What the code cannot tell is asked, never invented.

Files that come with this skill, in `${CLAUDE_PLUGIN_ROOT}/skills/functional-doc/`:

- `sheet-spec.md`: the specification given to the Critic for a feature sheet;
- `map-spec.md`: the specification given to the Critic for the map (`README.md`);
- `site/`: the template of the Docusaurus site.

## Arguments

All optional, in any order:

- a language, by name or tag, to write the documentation in;
- a scope, one module or one feature, to limit the run;
- the path of an existing sheet, to send it through the loop again whatever its state;
- the word `auto` on its own: nobody is there; the inventory as built, and the code sent to the Critic's service, are accepted. See "Unattended (auto)". The scope limits the run; without one, a sheet path limits it to that sheet. A path that contains the word is a path.

## What you produce

In the documented project:

```
docs/functional/README.md              the map: overview, modules with links, interaction diagram, glossary, peerdoc mention
docs/functional/<module>/<feature>.md  one sheet per feature
docs/functional/open-questions.md      for the business: what the code cannot tell
docs/functional-anomalies.md           for developers: anomalies with path:line evidence. Not in the site.
docs-site/                             Docusaurus site that renders docs/functional/
.peerdoc/                              working files, excluded from git
```

These names are fixed. Module and feature names in paths are ASCII kebab-case whatever the documentation language; titles and contents are in the documentation language. Links between pages are relative `.md` links.

## Never

- Never merge, never push, never commit anywhere but on the `peerdoc/functional-doc` branch.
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
| Language | from the existing sheets, or the argument; neither: stop |
| Checkpoint | skipped (6a), not the setup (6b). Every missing or unapproved sheet in the scope is written |
| A scope or a sheet path that matches nothing | stop, at step 5; the branch of step 3 stays. All its sheets approved: none is written; steps 8 to 10 still run |
| Inline or subagents | subagents, from step 5. No tool to start one: inline, and the report says so. The call is refused: stop, say which permission is missing |
| Round limit | the sheet (or the map) is kept unapproved as "The loop" says, and committed |
| A failed pass | exit 1: the same round once more, no edit before it, once per sheet; if it fails again, or any other code: stop |
| The branch exists and is not current | stop; never switch |
| Foreign files in `docs/functional/` or `docs-site/` | stop |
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

Steps 1 to 5 write nothing, in the project or in `.git/`, apart from creating the branch in step 3. A run that stops there leaves no trace.

### 1. Preconditions

Stop, and say which one failed, unless all of these hold:

1. The directory is a git repository with at least one commit, and it is the root of that repository (`git rev-parse --show-toplevel`). Every path below is relative to it; if you are in a sub-directory, stop and say so.
2. `peerloop` and `agy` are on `PATH` (`command -v peerloop agy`). If `peerloop` is missing, say that the peerloop CLI must be installed on `PATH`, and that the peerloop plugin alone does not provide it.
3. The working tree is clean. Check with exactly `git status --porcelain=v1 --untracked-files=all`, so that the user's git configuration cannot hide untracked files. It must print nothing.
4. The effective `critic.withRoborev` is not `true`. Read `.peerloop.json` at the project root: if it has the key `critic.withRoborev`, that value decides, and `false` is a valid value. Otherwise read `~/.config/peerloop/config.json`. Otherwise it is `false`. With it on, the Critic would not check the sheet against its specification.
5. git has an author identity for commits: `git var GIT_AUTHOR_IDENT` succeeds. If it fails, stop and ask the human to configure one (`git config user.name`, `git config user.email`). Never take an identity from the history, and never pass one on the command line. Not needed in the no-commit fallback.
6. Nothing foreign is in the way. Stop, list the files and ask the human what to do if:
   - `docs-site/` exists and its `docusaurus.config.js` is missing or does not read `../docs/functional`;
   - `docs/functional/` holds any file that is neither `README.md`, `open-questions.md`, nor a `<module>/<feature>.md` sheet. A file at that depth counts as a sheet if `.peerdoc/inventory.md` lists it, if `README.md` links to it, or if it has the six sections below. A mix of sheets and foreign files also stops.

   Never overwrite such files.

If the human forbids commits, see "No-commit fallback" before going on.

### 2. Language

If `docs/functional/` already has sheets, keep their language. Otherwise use the argument, or ask once. Derive the matching locale tag for the site (`fr`, `en`, `pt-BR`).

### 3. Branch

All work happens on the branch `peerdoc/functional-doc`:

- it is the current branch: resume;
- it does not exist: create it from the current `HEAD` (`git checkout -b peerdoc/functional-doc`);
- it exists and is not the current branch: stop and ask the human whether to switch to it and resume, or to delete or rename it first. Do not switch on your own.

### 4. Identify the project

Name and technical stacks, from the manifests and the README.

### 5. Inventory

List the entry points before writing anything: routes and pages (public ones included), commands and options, scheduled tasks, configuration keys, API endpoints. A project without screens has entry points too.

Group them into features, and features into modules.

- Every feature that carries a business or regulatory rule gets a sheet, even a cross-cutting one.
- Technical failures that are handled the same way everywhere (service unavailable, network error, expired session) get one cross-cutting sheet, if the project has such handling.
- If `.peerdoc/inventory.md` exists, start from it. If sheets already exist, read them first and keep their paths, so that a feature is not documented twice under a new name.
- Turn names into ASCII kebab-case for paths: transliterate accents and other scripts, replace spaces. If two features end up with the same path, give them distinct names now.
- Explore with whatever the project already uses to navigate code (an index, a graph), or by reading.
- In `auto`, a subagent does this step (`Role: inventory`, see "One subagent per sheet"), and the session holds only its answer.
- Interactive: on a large project, the session may delegate the reading to a subagent the same way.

See "Where rules live" for where to look.

### 6. Checkpoint

**6a. Checkpoint (not in `auto`).** Show the human:

- the list of sheets to write, by module, with their paths, and the sheets that already exist with their state (approved, not approved);
- any name you changed to avoid a collision;
- a rough duration: between 10 and 40 minutes per sheet (6 to 15 measured on a small command-line tool, about 40 on one feature of a web application). If earlier runs of this project gave you a duration, use it instead;
- the reminder that the Critic sends the code it reads to an outside service.

Then ask how to write the sheets: **inline** (you write each one, they see the work; do a long list in batches of one module per session: git records which sheets are done) or with **subagents** (a fresh agent per sheet, see "One subagent per sheet"; the session stays small). Recommend subagents above 5 sheets. With no tool to start a subagent, or in the no-commit fallback, do not ask: the run is inline; give the advice on batches.

Wait for their agreement. They may trim the list.

**6b. Setup (once the run goes on, before step 7).** Then, and only then, start writing:

1. Add `.peerdoc/` to the file given by `git rev-parse --git-path info/exclude`, if that line is not already there.
2. Save the inventory in `.peerdoc/inventory.md`: on the first line the documentation language and the locale tag, then a table `module | feature | sheet path | entry points`. It holds every feature, not only those of this run: if the file exists, update it and keep the rows that are not part of this run.
3. Empty `.peerdoc/run-log.md`, or create it empty: a run does not report the sheets of an earlier one.

### 7. Each sheet

One sheet at a time, never two in parallel. With subagents, one subagent does items 1 to 3 for each sheet: see "One subagent per sheet". If that section is not in front of you word for word (a long session may have lost it), read it again from `${CLAUDE_PLUGIN_ROOT}/skills/functional-doc/SKILL.md` before you start the next subagent. Inline, you do them yourself:

1. Write the sheet (see "The sheet") and its entries in `docs/functional-anomalies.md` (see "Anomalies").
2. Take them through the loop (see "The loop").
3. On approval, write the feature's section in `docs/functional/open-questions.md` (see "Open questions"), then commit: `git add` the sheet, and the anomalies file and `open-questions.md` if they exist, naming each file, never `git add -A`; message `docs(functional): <feature>`.

In the anomalies file and in `open-questions.md` a feature has one section. Add it the first time, replace it when the sheet is looped again. Never duplicate it.

### 8. The map

Write `docs/functional/README.md` in the documentation language: an overview, the modules with links to their sheets, a diagram of the interactions between modules, a glossary of the business terms.

End it with this line, translated into the documentation language, in italics: "Generated with [peerdoc](https://github.com/piprim/peerdoc). Each sheet is checked against the code by an independent reader; a sheet that was not approved says so at its top." An existing map that lacks the line gets it the next time its text changes, not before.

- It links only to sheets that exist. A feature of the inventory with no sheet yet is listed as planned, without a link, or left out.
- Take it through the loop with `map-spec.md`, then commit it (`docs(functional): map`).
- In every run that added or changed a sheet, and whenever it is missing, carries the marker or does not list every existing sheet, bring it up to date. Loop it again only if its text changed (`git status --porcelain=v1 -- docs/functional/README.md` prints a line) or it carries the marker.
- The map is never dropped. If it hits the round limit and the human keeps it, it is committed like a sheet kept unapproved, with the same marker and sentence.
- With subagents, a subagent does this step (`Role: map`, see "One subagent per sheet").

### 9. The site

1. If `docs-site/` is absent, copy `${CLAUDE_PLUGIN_ROOT}/skills/functional-doc/site/` to `docs-site/` (including its `.gitignore`). In `docs-site/docusaurus.config.js`, replace each `__PROJECT_NAME__` and each `__LOCALE__` with the JSON encoding of the value, quotes included: `"My project"`, `"fr"`. The JSON encoding keeps a quote or a backslash in a name from breaking the file.
2. If `docs-site/node_modules` is missing, install, inside `docs-site/`: `npm ci` when `package-lock.json` exists, `npm install` otherwise.
3. Build: `npm run build` inside `docs-site/`. The build is the link check: a broken link fails it. Fix the documentation, not the configuration. A fix that only repairs a link does not need the loop: commit the files you changed, by name (`docs(functional): fix links`).
4. If `docs-site/` has new or changed files (`git status --porcelain=v1 --untracked-files=all -- docs-site`), commit them, lockfile included: `docs(functional): site`. Nothing generated is committed; the template's `.gitignore` sees to it.

The template holds `github-pages.yml`, a workflow that publishes the site to GitHub Pages. It is inactive in `docs-site/`. Never copy it to `.github/workflows/` and never change the repository's Pages settings yourself: publishing is the human's decision. Mention it in the report.

If Node is missing, or the install fails (no network), delete `docs-site/node_modules` if the install left one, keep the template and the Markdown, commit the template, say why the build was skipped, and print the commands to run by hand.

### 10. Report

Tell the human:

- the sheets approved and the sheets not approved;
- the remarks left by approving reviews and not applied, sheet by sheet, with the path of each review;
- the number of anomalies, with the warning that `docs/functional-anomalies.md` may hold security findings and should be read before the branch is pushed;
- that "approved" means one independent reader found nothing left, not that the sheets are free of errors;
- how to look at the site: `cd docs-site && npm run start`;
- how to publish it on GitHub Pages, if the human wants to: copy `docs-site/github-pages.yml` to `.github/workflows/` and choose "GitHub Actions" as the source in the repository's Pages settings; a Pages site is public on most plans, even for a private repository;
- this rule, to paste into the specification of any later change or into the project's agent instructions. It only holds while `critic.withRoborev` is off:

  > If this change alters behaviour described in `docs/functional/`, update the affected sheet in the same change.

With subagents, build the report from `.peerdoc/run-log.md`: the verdicts, and the remark lines with the path of each review.

At the end of a run that was not stopped by an error, `git status --porcelain=v1 --untracked-files=all` prints nothing.

In `auto`, the report is followed by the last line (see "Unattended (auto)").

## One subagent per sheet

For the session.

**One at a time**: wait for each answer. While one works, touch nothing in the working tree.

**The plugin root** is an absolute path. If it still starts with `$`, resolve it in the shell. Before the first subagent: `test -f "<plugin root>/skills/functional-doc/SKILL.md"`; if it fails, stop.

**The form.** Values only; leave out the bracketed lines that do not apply:

```text
Plugin root: ${CLAUDE_PLUGIN_ROOT}
Read skills/functional-doc/SKILL.md under that root, all of it, then do what its section "If you are a subagent" says.
Role: <sheet | map | inventory>
Language: <language>
Mode: <interactive | auto>
[Sheet: <sheet path>]
[Feature: <module> / <feature>]
[Entry points: <the inventory row>]
[State: <missing | not approved | to loop again>]
[Scope: <the scope argument | the whole project>]
[First: <apply the review <path> | edit nothing before the pass>]
[Next round: <n>]
[Rounds allowed: <k>]
```

`Sheet`, `Feature`, `Entry points`, `State` for a sheet; `Scope` for the inventory; none for the map; the last three for a take-over.

**The answer** of a sheet or the map, nothing more. For the map, `sheet: docs/functional/README.md`; `unchanged` is for the map only:

```text
sheet: docs/functional/<module>/<feature>.md
verdict: approved | kept unapproved | round limit | failed | unchanged
rounds: <n, the number of the last round run>
commit: <hash> | none
review: <path of the last review> | none
remarks: none
note: <one line: the error, or nothing>
```

Remarks of an approving review: under `remarks:`, one indented line each, `note:` last:

```text
remarks:
  - <one remark, in one line>
  - <another>
note:
```

With subagents, never read a review.

**Checks.** After each answer, with git, before anything else:

| Verdict | Must hold |
|---|---|
| `approved` | the tree is clean (step 1, item 3); `commit` is `HEAD`; the sheet is in `HEAD`, with no `<!-- peerdoc:not-approved -->`; the `review` file exists. `commit: none` only for a sheet already committed and not changed |
| `kept unapproved` | the same, except that the sheet has the marker |
| `unchanged` | the tree is clean; `docs/functional/README.md` is committed, with no marker; `commit: none`, `review: none` |
| `round limit` | not in `auto`; the `review` file exists (the tree is dirty) |
| `failed`, no answer, another form, a line above that does not hold | stop |

An inventory answer without its table: stop. A stop: no next sheet, no map, no site. Say which sheet, show the error or mismatch, say the tree may be dirty.

**Next.**

- `round limit` (interactive only): ask the human. "Go on": a new subagent, the same form with `First: apply the review <path>`, `Next round: <n+1>`, `Rounds allowed: 4` (up to 4 more rounds). "Drop" or "keep unapproved": do it yourself, with the commands of "The loop". The map is never dropped.
- `failed`: stop. Interactive, once the cause is fixed: a new subagent with `First: edit nothing before the pass`, `Next round: <n>` (the same round), `Rounds allowed:` that of the failed form (4 if none), less the rounds it completed.

**The run log.** `.peerdoc/run-log.md`: each answer that passes the checks: one entry per sheet, its last outcome, and one for the map. Replace it when you drop the sheet (`verdict: dropped`) or keep it.

## The loop

For one sheet, with `<id>` standing for `<module>-<feature>`:

1. **Specification.** Copy `${CLAUDE_PLUGIN_ROOT}/skills/functional-doc/sheet-spec.md` to `.peerdoc/<id>-spec.md`, replacing `{{SHEET_PATH}}`, `{{FEATURE}}` and `{{LANGUAGE}}`. `{{FEATURE}}` is the exact text of the feature's heading in the anomalies file, `<module> / <feature>`, so that two modules with a feature of the same name cannot be confused.
2. **Plan.** Write `.peerdoc/<id>-plan.md`:

   ```markdown
   # Sheet plan: <feature>

   ## Entry points
   - ...

   ## Source areas
   - path/to/area

   ## Decision Log
   ```

   If the file exists, refresh the first two sections and keep `## Decision Log` as it is: it holds the findings already rejected, with their reasons.
3. **Critic pass**, starting at round 1:

   ```sh
   PEERLOOP_TIMEOUT_SECONDS="${PEERLOOP_TIMEOUT_SECONDS:-1800}" peerloop critic code \
     --spec .peerdoc/<id>-spec.md --plan .peerdoc/<id>-plan.md --round <n> \
     --out .peerdoc/reviews/<id>-round-<n>.md
   ```

   A pass can take more than ten minutes. Run it in the background or with the longest timeout you have. **Edit no file until it exits**: any change to the working tree during a pass fails it.
4. **Read the exit code.**
   - `0`: approved. From this point change nothing in the sheet or in its anomalies entries: what is committed is exactly what the Critic read. An approving review may still carry remarks; do not apply them, not even an anomaly it mentions. List them in the final report, with the path of the review, so that the human can ask for the sheet to be looped again.
   - `10`: changes required. Read the review. Check each finding in the code before you apply it. Fix the sheet and the anomalies entries. Record each finding you reject, with its reason, under `## Decision Log` in the plan. Run the next round.
   - Any other code (`1` runtime failure, `2` usage or configuration, `130` interrupted): this is neither a round nor a verdict. Stop, show the human the error, and do not mark the sheet as not approved. The sheet stays uncommitted: say so, and say that the working tree is now dirty. Once the cause is fixed, run the same round again in this session. A new run would refuse to start on the dirty tree: before one, the human commits these files or removes them.
5. **Round limit.** After 4 rounds without approval, stop and ask the human: go on, drop this attempt, or keep the sheet unapproved. To drop: if the sheet was already committed, restore it and the anomalies file from `HEAD` (`git checkout HEAD -- <files>`); otherwise delete it and its anomalies entries, and delete the anomalies file if nothing else is left in it.

When you fix a sheet, do not let it turn into a bug report: the "Error cases" rule of "The sheet" applies to every round. An item you add goes where "Where an item goes" puts it. If a review asks for a box item that is missing, check it in the code and put it in the box: another round runs anyway.

**A sheet kept unapproved** is committed, so that nothing uncommitted leaks into the next sheet's review:

- put the marker `<!-- peerdoc:not-approved -->` on the line right after the sheet's `# Title` line. Never before the title, and never inside YAML front matter if the sheet has one: the site would lose the page title;
- under the title, add one sentence in italics, in the documentation language, meaning: "This sheet has not been approved by the independent review; it may contain errors.";
- add ` (unverified)` to the heading of its section in the anomalies file;
- `git add` the sheet and the anomalies file, by name, and commit with the message `docs(functional): <feature> (not approved)`.

**The map** goes through the same loop with `<id>` = `map`: `.peerdoc/map-spec.md` is `map-spec.md` with `{{LANGUAGE}}` replaced, and `.peerdoc/map-plan.md` has the sections `## Existing sheets` (paths), `## Inventory` (every feature, with or without a sheet) and `## Decision Log`. The first two are refreshed in every run; the Decision Log is kept.

## Running it again

There is no state file: git is the state.

- A committed sheet is approved, unless it carries the marker `<!-- peerdoc:not-approved -->`.
- A later run skips the approved sheets, and writes the missing ones and the unapproved ones.
- A sheet named as argument goes through the loop again whatever its state.
- A sheet that goes through the loop again, named as argument or unapproved, is first put in the form of "The sheet" (tables, box), before round 1: the Critic will not ask for it. Not when the same round is run again after a failed pass: the sheet is not touched then.
- When an unapproved sheet is approved in a later run, remove the marker, the sentence under the title and the ` (unverified)` flag in the anomalies file.

## No-commit fallback

If the human forbids commits, stay on the current branch and leave everything uncommitted: no commit step of this skill applies, a sheet kept unapproved gets its marker but is not committed, and on a later run the clean-tree precondition is waived for the documentation files, with the human's agreement. The scope clause of the specification keeps each review to its sheet. Tell the human the limits:

- every earlier sheet is embedded again in each snapshot, and past 1 MiB of untracked content the later files are only listed, not shown, to the Critic;
- nothing tells approved sheets apart afterwards: running again is manual.

## The sheet

Written for product and business readers, in the documentation language: no code, no SQL, no implementation jargon. Six sections, in this order, titles translated:

1. **What it does.** 2 to 5 sentences: the behaviour and the rules it guarantees.
2. **How it works.** The journey from end to end, then the Rights and Thresholds tables when the feature has such rules.
3. **Data and life cycles.** The business entities and their states.
4. **Interactions with the rest of the system.**
5. **Business error cases.** A table: the case, the rule not met, what the user actually sees. Box cases in a table of the same shape, inside the box.
6. **User entry points.**

Rules:

- **Fidelity.** State only what the code confirms. Mark a deduction you cannot verify as a deduction.
- **Rules at the interface.** They are part of the behaviour: a disabled button, a required field, a limit, a block shown under a condition, an option refused. Read the screens, commands and handlers, not only the services. Each sits where the rule it enforces sits (see "Where an item goes").
- **Messages.** Cite a message only if it is really shown: its condition can be true and its text exists. A failure that shows nothing is written as such and marked as an anomaly: one line in the sheet, the mechanism in the anomalies file.
- **Intent.** A "why", or who uses the feature, needs a named source (README, specification, ticket, commit message). Without one, it becomes an open question.
- **Level of detail.** See "Where an item goes" below. Not character-level input patterns, technical field names, internal delays, or cases that need data the application cannot produce itself: the box is not a place for them either.
- **Error cases.** Section 5 lists what a user meets through their own input or action in normal use. Generic technical failures (service unavailable, network error, expired session) stay out, unless the feature handles them in a way of its own. An anomaly the user can see takes one line, without code references. Section 5 lists the refusals of what is not a box item; the refusals of box items are box items.
- **Diagrams.** Text carries the rules; Mermaid diagrams carry flow, data and states. Draw a diagram only where it shows something: no state diagram for an object without states. Every diagram has a bold title line just above it. None inside a box.
- A section with nothing to say says so in one line.
- Wrap a placeholder in angle brackets in backticks (`` `<name>` ``), or it vanishes when rendered.

### Where an item goes

<!-- This test is also in sheet-spec.md, "Level of detail". Keep both in step. -->

One test per rule, read in the code: what does the check look at? Take the first that fits.

| The check looks at | The item goes | 
|---|---|
| 1. Who is acting (a role, an access right) | the **Rights** table, in "How it works" |
| 2. The state of the thing (closed, locked, already approved) | "Data and life cycles" |
| 3. A quantity (an amount, a count, a duration, a size) compared with a limit at which what happens next changes: another step, another result, another requirement (an approval threshold, a tier limit) | the **Thresholds** table, in "How it works" |
| 4. Only what was typed or given in this action, to refuse it for its size, its format, or its combination with the other inputs of the same action | the **box** |
| 5. Anything else (an input the action cannot proceed without, stored data, a configuration setting, an optional input that changes the journey) | the text of the section it belongs to |

How the test applies:

- **The test is per rule, not per screen element.** A disabled button, a block shown under a condition, a required field, a refused option: each sits where the rule it enforces sits. A button that enforces several rules does not move them.
- **The value typed changes nothing.** A value refused because of who is acting is a right; because of the state, a state; for its size or format alone, a box item.
- **An error case and a message sit with the rule they belong to.** Section 5 keeps the refusals of everything that is not a box item, with what the user sees; the refusals of box items are box items.

Also box items, outside the test. "Box item" means row 4 and these three, everywhere in this skill:

- the full list of fields and options;
- what is shown by default when nothing is asked: a page size, a sort order;
- a clash that exists only because two actions overlapped (the record changed since it was opened), as a rule and as an error case. A lasting state, even set by someone else, is row 2.

Always in the visible text, whatever rule it belongs to: an anomaly the user can see (a failure that shows nothing, a rule announced with no effect). It keeps its one line, and its absence from the sheet stays a defect.

When you hesitate between the box and the visible text, pick the visible text.

The Critic does not ask for a box item that is missing: writing the ones you find is your job alone.

### The tables

In "How it works", after the journey and before the box. Each has a bold label on its own line, translated, and exists only when the feature has such a rule: no empty table, no "none" line.

```markdown
**Rights**

| Who | May | Condition |
|---|---|---|
| Any member | create an order | |
| An administrator | make an order public | |

**Thresholds**

| Threshold | What changes |
|---|---|
| Amount above 10 000 | the order waits for an approval, and a justification is required |
```

- The tables say the rule. Section 5 says what the user sees when it is broken.
- The journey may name a threshold in one clause where it changes the path; the table carries the rest.
- A bold label, not a heading: the outline stays six sections.

### The box

```markdown
<details markdown="1">
<summary>Details</summary>

- The reference accepts at most 40 characters.

</details>
```

- At most one box per section, at its end; none when there is nothing for it. Section 1 never has one.
- The box opens with `<details markdown="1">`, exactly. Sites built on Python-Markdown (MkDocs, Zensical) render the Markdown inside the block only with that attribute; other renderers ignore it.
- Four blank lines, all required: one before the opening tag, one after the summary line, one before `</details>`, one after `</details>` (not needed at the end of the file). Without them the Markdown inside may not render, a table may swallow a tag, or the next `##` heading shows as raw text.
- The summary is the one word "Details", translated, the same in every section.
- A box holds text, lists and tables. No Mermaid diagram and no Markdown heading. To group items, use a bold label on its own line.
- In section 5, box cases go in a table of the same shape as the main one, inside the box.
- A section with only box items says so in one line, then holds the box.
- The box is part of the sheet: every rule above applies inside it.

## Anomalies

An anomaly is a defect of the code met while documenting: a failure with no message, a rule announced on screen that has no effect, dead code, a handler wired to no route, a security finding.

- An anomaly the user can see is in the sheet, in one line.
- Every anomaly, visible or not, is written in `docs/functional-anomalies.md`, with its evidence. That includes the ones the Critic reports, once you have checked them in the code.
- The file is outside `docs/functional/` on purpose: it must not be rendered into a site that may be published.

Layout:

```markdown
# Anomalies found while documenting

Code as of commit <hash>.

## <module> / <feature>

- <one-line description> — <path>:<line>
```

The hash is the latest commit that touches anything but the documentation:

```sh
git log -1 --format=%h -- ':/' ':(top,exclude)docs/functional' ':(top,exclude)docs/functional-anomalies.md' ':(top,exclude)docs-site'
```

If that prints nothing, use `git rev-parse --short HEAD`.

## Open questions

`docs/functional/open-questions.md` lists, for the business, what the code cannot tell. When a sheet is approved, write under `## <module> / <feature>` its passages marked as deductions and the "why" questions that found no source, as questions. It is written after approval and is not reviewed.

## Where rules live

| Layer | Where to look |
|---|---|
| Interface | templates and views, form definitions, validators, route guards |
| Command line | argument parsers, option validation, help texts |
| API | handlers, middleware, request schemas |
| Domain | services, entities, policies |
| Data | constraints, migrations, triggers |
| Scheduled work | job definitions, queues, cron entries |
| Configuration | defaults, feature flags, environment variables |
| Messages | translation files, error catalogues |

A rule often lives in more than one layer, and the layers may disagree. The sheet says what the user gets; the disagreement is an anomaly.

<!-- Maintainer note: preconditions 1 to 4, and the lines of "Never" on peerloop, on secrets and on running the project's code, are also in skills/doc-audit/SKILL.md. Keep both in step. -->

## If you are a subagent

This section is for an agent started by the session that runs this skill, with a form whose first line is `Plugin root:`. The session itself skips it.

- `${CLAUDE_PLUGIN_ROOT}` is not set for you. Wherever this file uses it, read the plugin root of your form.
- Every rule of this skill applies to you. You do one thing, named by `Role:`, yourself, and nothing else. No subagent of your own. The branch is already the right one.
- You run no command of the documented project, not even an installed one or its `--help`. The only `peerloop` command you run is the Critic pass of "The loop".

| Role | You do | You do not |
|---|---|---|
| `sheet` | items 1 to 3 of step 7, for the sheet of your form | the preconditions, the inventory, the checkpoint, another sheet, the map, the site, the report |
| `map` | step 8 | a sheet, the site, the report |
| `inventory` | step 5, with "Where rules live". You write nothing, in the project or in `.git/` | anything else |

**Sheet and map.** Never answer while a Critic pass is running: wait for it to exit, by whatever your harness offers. An answer given earlier may kill the pass.

Where this skill says to ask the human, or to show them an error, do this instead, by `Mode:`:

| | `interactive` | `auto` |
|---|---|---|
| 4 rounds without approval | leave the file as it is; answer `round limit` | keep it unapproved as "The loop" says and commit it (the map: `docs(functional): map (not approved)`); answer `kept unapproved` |
| A pass exits with 1 | answer `failed` | run the same round once more, once in all; if it fails again, answer `failed` |
| A pass exits with a code other than 0, 10 or 1 | answer `failed` | answer `failed` |

After a failed pass, edit nothing until a pass has exited with 0 or 10. After a failed pass, `rounds:` is the round of that pass.

A form with `First:`, `Next round:` and `Rounds allowed:` hands you a file in the middle of its loop: do what `First:` says, start at that round, and read "4 rounds" above as the rounds allowed.

A map that needs no change and carries no marker is not looped: answer `unchanged`. A map that carries the marker is looped again, like a sheet not approved.

**Your answer.** For a sheet or the map: the form of "One subagent per sheet", "The answer", and nothing more. For the inventory: the table `module | feature | sheet path | entry points`, with every feature and the rows of an existing `.peerdoc/inventory.md` kept; for each sheet path, its state (missing, approved, not approved); the names you changed to avoid a collision.
