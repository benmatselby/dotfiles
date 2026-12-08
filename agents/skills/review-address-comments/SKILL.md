---
name: bms:review-address-comments
description: Work through review findings one at a time (from a local review-code file), agree a fix, apply it, and commit. Source-agnostic baseline; never pushes or touches GitHub.
---

# Address Review

Walk through review findings one at a time: agree a fix with the user, apply it, commit. This is the baseline loop. Wrappers (e.g. `bms:review-resolve-pr-comments`) add source-specific steps around it.

## Arguments

- `<review-file>` (optional): path to a review file, typically the `[repo]-[session]-review-code.txt` saved by `bms:review-code`.

If omitted:

- Use the most recently modified `*-review-code.txt` in the current directory.
- If none exists, ask the user for a path.

A caller (another skill) may instead supply the findings directly. In that case, skip file parsing.

## Finding shape

Each finding has:

- A number or id
- Problem, with `file_path:line_number`
- Why it matters
- Suggested fix

## Workflow

### 1. Load findings

- Read the review file in full.
- Parse the numbered findings.
- Skip any already marked `[ADDRESSED ...]`.
- If none remain, report "No open findings" and exit.

### 2. Present one finding

- File and location
- The concern
- The reviewer's suggestion
- Your recommended solution

Work **one at a time** unless the user asks to batch.

### 3. Agree the approach

Confirm with the user before changing anything. Never apply speculatively. If they disagree with a finding, mark it `[SKIPPED]` in the file and move on.

### 4. Apply the fix

Make the agreed change. Let the user verify if they want before committing.

### 5. Commit

- Stage only the files changed for this finding.
- One commit per finding.
- Do **not** push.
- We want logically atomic commits, so you should rebase the fix into the commit it is resolving.

### 6. Mark handled

Append `[ADDRESSED <short-sha>]` to the finding in the review file so re-runs skip it. Skip this step if the findings were supplied by a caller rather than a file.

### 7. Report

- Which finding was addressed and how
- The commit message

Then repeat from step 2 for the next finding.

## Notes for wrappers

- Anything after the commit (push, resolving threads, replies) belongs to the caller.
- Callers should run their post-commit steps before moving to the next finding.
