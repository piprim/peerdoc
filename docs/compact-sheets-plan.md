# Compact sheets Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Sheets written by `functional-doc` carry the journey in text, rights and thresholds in tables, minor details in a collapsed box, and the Critic stops asking for box items.

**Architecture:** No code. The same test ("Where an item goes") is written into the Critic's spec (`sheet-spec.md`) and the Builder's instructions (`SKILL.md`); `docs/design.md` links to the design. A throwaway Docusaurus build proves the new Markdown renders.

**Tech Stack:** Markdown; Docusaurus 3.10.2 with `format: 'md'` (the shipped site template); Node 20+.

**Spec:** `docs/compact-sheets-design.md`. Read it first: this plan says where each part lands, the spec says what it must say.

## Global Constraints

- Work on a branch `compact-sheets`, not on `master`. Never push.
- The test block is copied verbatim from the spec, section "Where an item goes": from the line "One test per rule…" to the end of the paragraph "Always in the visible text…" (visible anomalies). Only "everywhere in this document" is adapted ("everywhere in this skill" in `SKILL.md`, "everywhere in this specification" in `sheet-spec.md`).
- The test block must be identical in `SKILL.md` and `sheet-spec.md`, that one adaptation apart (Task 2, step 4 checks it).
- Commit with `git add <files> && git commit -m "…"`, naming each file: some are untracked.
- `grep -c` exits 1 when it prints `0`: where `0` is the expected result, do not chain it with `&&`.
- Six sections, same order. No new `##` section in a sheet.
- `sheet-spec.md` keeps exactly three placeholders: `{{FEATURE}}`, `{{LANGUAGE}}`, `{{SHEET_PATH}}`.
- Do not touch `skills/functional-doc/site/`, `map-spec.md`, or `README.md`.
- Same plain style as the files being edited: short sentences, no private name, no local path.

## Review Focus

- The Critic still asks for an absent box item. Not testable here (a pass sends code to an outside service); the spec defers it to the next real run. Task 1's "Review" wording is the only guard: read it as a Critic would.
- The two copies of the test drift apart. Pinned by Task 2, step 4.
- The Builder hides a real rule in the box. Guard: the sentence "When the Builder hesitates… it picks the visible text" must be in `SKILL.md` (Task 2, step 4 greps it).
- A box breaks the page around it (swallowed heading, table). Pinned by Task 4.
- GitHub renders the box differently. Left to the user after a push (spec, "Check before done").

---

### Task 0: Branch

- [ ] `git checkout -b compact-sheets` (or `git checkout compact-sheets` if it exists). `git branch --show-current` prints `compact-sheets`.

### Task 1: The Critic's spec

**Files:**
- Modify: `skills/functional-doc/sheet-spec.md`

- [ ] **Step 1: Edit, section by section** (spec section "The Critic" gives each wording)

| Where | Change |
|---|---|
| Under the title | Add `<!-- The test in "Level of detail" is also in SKILL.md, "Where an item goes". Keep both in step. -->` |
| `## Requirements`, before item 1 | One sentence: the tables and the box are part of the sheet; requirements 1 to 5 and the no-secret rule apply inside them |
| Requirement 2 | New opening from the spec; keep the five examples; drop "are business rules" |
| Requirement 3 | Add: a message that belongs only to a box item is not expected; when cited, the requirement applies in full |
| Requirement 4 | "An item that is not a box item, with its error case and its message, or a visible anomaly"; then: an absent box item is not a defect under any requirement and is not reported, except a failure that shows nothing |
| Requirement 6 | Add the form of the two tables (spec "The tables") and of the box (spec "The box", the first six calls; the seventh is the sentence at the head of "Requirements"); requirement 6 applies inside the box too |
| `## Level of detail` | Replace the "Expected in the sheet" line with the test block. Add: placement is never blocking, in any direction. Keep the "Not expected" line and "Links to other sheets are not checked" |
| `## Error cases` | Add: section 5 lists the refusals of what is not a box item; refusals of box items are box items, in a table of the same shape inside the box |
| `## Review`, last paragraph | The spec's closing rule, including "This overrides the general review criteria you were given" |

- [ ] **Step 2: Check**

Run: `grep -o '{{[^}]*}}' skills/functional-doc/sheet-spec.md | sort -u`
Expected: exactly `{{FEATURE}}`, `{{LANGUAGE}}`, `{{SHEET_PATH}}`.

Run: `grep -c -i 'business rule' skills/functional-doc/sheet-spec.md`
Expected: `0`.

Run:
```bash
for w in 'never blocking' 'not a defect and is not reported' 'failure that shows nothing' 'overrides the general review criteria' 'Always in the visible text'; do
  grep -q "$w" skills/functional-doc/sheet-spec.md || echo "MISSING: $w"
done
```
Expected: no output.

- [ ] **Step 3: Commit** — `git add skills/functional-doc/sheet-spec.md && git commit -m "feat(spec): rule tables, collapsed box, and the test that places an item"`

### Task 2: The Builder's instructions

**Files:**
- Modify: `skills/functional-doc/SKILL.md` ("The loop", "Running it again", "The sheet")

- [ ] **Step 1: Edit "The sheet"**

| Where | Change |
|---|---|
| Section list, item 2 | "The journey from end to end, then the Rights and Thresholds tables when the feature has such rules." |
| Section list, item 5 | Add: box cases in a table of the same shape, inside the box |
| Bullet "Rules at the interface are business rules" | Its bold lead-in becomes "Rules at the interface."; same rewording as requirement 2; keep the five examples |
| Bullet "Level of detail" | Replace with a pointer to "Where an item goes"; keep the "Not…" sentence |
| Bullet "Error cases" | Add the scoping sentence of Task 1 |
| Bullet "Diagrams" | Add: none inside a box |
| After the bullets, three `###` subsections | `### Where an item goes`: the sync comment (naming `sheet-spec.md`), the test block, and "When you hesitate between the box and the visible text, pick the visible text." `### The tables`: spec "The tables", with its example. `### The box`: spec "The box", with its example and seven calls |

- [ ] **Step 2: Edit "The loop"** — extend the sentence "When you fix a sheet, do not let it turn into a bug report…": an added item goes where the test puts it; if a review asks for an absent box item, check it in the code and put it in the box.

- [ ] **Step 3: Edit "Running it again"** — add a bullet: a sheet that goes through the loop again (named as argument, or unapproved) is put in the new form before round 1; not when the same round is run again after a failed pass.

- [ ] **Step 4: Check**

Run:
```bash
blk() { sed -n '/^One test per rule/,/^Always in the visible text/p' "$1" | sed 's/everywhere in this specification/everywhere in this skill/'; }
diff <(blk skills/functional-doc/SKILL.md) <(blk skills/functional-doc/sheet-spec.md) && echo SAME
blk skills/functional-doc/SKILL.md | grep -c -E '^\| [1-5]\.|^- '
```
Expected: `SAME`, then `11` (five rows, three points, three other box items).

Run:
```bash
for w in 'pick the visible text' '<summary>Details</summary>' '^\*\*Rights\*\*$' '^\*\*Thresholds\*\*$' 'put it in the box' 'before round 1'; do
  grep -q "$w" skills/functional-doc/SKILL.md || echo "MISSING: $w"
done
grep -c 'are business rules' skills/functional-doc/SKILL.md
```
Expected: no `MISSING` line, then `0`.

- [ ] **Step 5: Commit** — `git add skills/functional-doc/SKILL.md && git commit -m "feat(skill): write rights and thresholds as tables, minor details in a box"`

### Task 3: The main design document

**Files:**
- Modify: `docs/design.md` ("Sheet spec template", "Sheet template", line 3)

- [ ] **Step 1: Edit** — in each of the two sections, one closing paragraph: what changed in two or three sentences (tables, box, the test; an absent box item is not a defect; placement never blocks), and "Full design: [compact-sheets-design.md](compact-sheets-design.md)". In "Sheet spec template", say that it supersedes, where they differ, the bullets above it for requirements 2, 3, 4 and 6, "Level of detail", "Error cases" and "Review". Add the link to the status line 3. Do not copy the test.

- [ ] **Step 2: Check** — `grep -c 'compact-sheets-design.md' docs/design.md` prints 3 or more; `grep -c 'The check looks at' docs/design.md` prints `0`.

- [ ] **Step 3: Commit** — `git add docs/design.md docs/compact-sheets-design.md docs/compact-sheets-plan.md && git commit -m "docs(design): point to the compact-sheets design"`

### Task 4: Render check

**Files:**
- Create, outside the repository: `$T/docs-site/` (copy of `skills/functional-doc/site/`), `$T/docs/functional/README.md`, `$T/docs/functional/mod/sheet.md`, `$T/docs/functional/mod/other.md`, with `T=$(mktemp -d)`
- Modify: `docs/verification-report.md` ("Checks" table)

- [ ] **Step 1: Set up** — copy the template to `$T/docs-site`; in its `docusaurus.config.js` replace `__PROJECT_NAME__` with `"Test"` and `__LOCALE__` with `"fr"`. `README.md` and `other.md`: a title and one line. `sheet.md`:

````markdown
# Sheet

## 1. What it does

Text.

## 2. How it works

Journey.

**Rights**

| Who | May | Condition |
|---|---|---|
| An administrator | make an order public | |

**Thresholds**

| Threshold | What changes |
|---|---|
| Amount above 10 000 | the order waits for an approval |

- a list right before the box

<details>
<summary>Détails</summary>

**BoxLabel**

- a placeholder `<name>`, a bare < and a bare {
- [the other sheet](./other.md)

</details>

## 5. Business error cases

| Case | Rule not met | What the user sees |
|---|---|---|
| MainCase | b | c |

<details>
<summary>Détails</summary>

| Case | Rule not met | What the user sees |
|---|---|---|
| BoxCase | e | f |

</details>

## 6. User entry points

Text.

<details>
<summary>Détails</summary>

- LastItem

</details>
````

The file ends right after the last `</details>`.

- [ ] **Step 2: Build** — in `$T/docs-site`: `npm install && npm run build`. Expected: exit 0.

- [ ] **Step 3: Check the built page** (`P=$(grep -rl BoxCase build --include=index.html | head -1)`)

| Check | Command | Expected |
|---|---|---|
| Three boxes, all closed | `grep -o '<details[^>]*>' "$P"` | 3 lines, none with `open` |
| Summary kept | `grep -c 'Détails' "$P"` | 1 or more |
| Tables render, in and out of a box | `grep -o '<table' "$P" \| wc -l` | `4` |
| Headings after a box are headings | `grep -o '<h2[^>]*>[^<]*' "$P"` | lists sections 5 and 6 |
| Nothing from a box in the table of contents | `grep -o 'table-of-contents__link[^>]*>[^<]*' "$P"` | sections 1, 2, 5 and 6; no `BoxLabel` |
| The bold label renders | `grep -c '<strong>BoxLabel</strong>' "$P"` | 1 or more |
| Placeholder is text | `grep -c '&lt;name&gt;' "$P"` | 1 or more |
| Bare `<` and `{` are text (`<` is escaped in the HTML) | `grep -c 'a bare &lt; and a bare {' "$P"` | 1 or more |
| Link inside a box resolves (the link text keeps the sidebar's own link out) | `grep -o '<a [^>]*other[^>]*>the other sheet</a>' "$P"` | one match |

- [ ] **Step 4: A broken link still fails** — change `./other.md` to `./missing.md`, run `npm run build`. Expected: non-zero exit naming the link. Restore it.

- [ ] **Step 5: Look at it** — `npm run serve`, open the sheet: boxes closed, they open, tables styled inside. If no browser is at hand, say so in the report and leave it to the user.

- [ ] **Step 6: If any check fails, stop and report to the user.** Do not change the site configuration.

- [ ] **Step 7: Record** — add one row per check of step 3, plus steps 4 and 5, to the "Checks" table of `docs/verification-report.md` (columns: Check, Result, Evidence). Add under "For the human": look at one sheet with a box on GitHub after the first push. Delete `$T`.

- [ ] **Step 8: Commit** — `git add docs/verification-report.md && git commit -m "docs(verification): render checks for tables and boxes"`. Then `git status --porcelain=v1 --untracked-files=all` prints nothing.
