---
name: bms:review-submit-github
description: Submit the findings from a bms:review-code file as comments on a GitHub PR. Every comment is prefixed with [AI generated {model}].
---

# Review Submit GitHub

Post the findings from a `bms:review-code` file to a GitHub PR using the `gh` CLI.

## Arguments

- `<PR-URL>` (optional): defaults to the current branch's PR (`gh pr view --json url -q .url`), else ask.
- `<review-file>` (optional): defaults to the newest `*-review-code.txt` in the current directory, else ask.

## Rules

- Every comment, including the review summary, starts with `[AI generated {model}]`, where `{model}` is the model you are running as (e.g. `Sonnet 5.5`). Never leave the placeholder in.
- Event is always `COMMENT`. Never approve or request changes.
- Please be brief and concise, the author can always ask clarifying questions if they need to.
- Confirm the full list of comments with the user before posting.

## Workflow

1. Read the review file. Skip findings marked `[ADDRESSED]`, `[SKIPPED]` or `[POSTED]`.
2. Get the PR's `<owner>/<repo>`, number and head SHA (`gh pr view <PR-URL> --json number,headRefOid`) and diff (`gh pr diff <PR-URL>`).
3. Turn each finding into a comment: `[AI generated {model}] <problem, why it matters, suggestion>`. Use an inline comment (`path`, `line`, `side: "RIGHT"`) if the line is in the diff, otherwise put it in the review body with its `file:line`.
4. Show the comments to the user and wait for approval.
5. Post as one review:

   ```bash
   gh api repos/<owner>/<repo>/pulls/<number>/reviews --method POST --input <payload.json>
   ```

   Payload: `{"commit_id": "<sha>", "event": "COMMENT", "body": "[AI generated {model}] <summary>", "comments": [...]}`. If an inline comment is rejected, move it to the body and retry.
6. Append `[POSTED <PR-URL>]` to each posted finding in the review file and report the review URL.
